#!/usr/bin/env bash
# Puts a break into the code, runs one command under a time limit, and puts the code back.

usage() {
  cat <<'USAGE'
Usage: try-break.sh --limit <seconds> --swap <file> <broken copy> [--swap <file> <broken copy>]... -- <command>...

Write the broken version of each file to a copy outside the tree first. The script puts each
copy in place of its file, runs the command with no input and under the time limit, and then
puts the files back as they were, also when the command fails, hangs or is interrupted.

It prints the command's output, then one line, and exits with the status in brackets:
  try-break: caught         the command failed                      [0]
  try-break: survived       the command passed                      [1]
  try-break: timed out      the command reached the limit           [2]
  try-break: could not run  the command was not found or not run    [3]

"caught" says only that the command failed. Read its output: each test that the break is for
must have failed, and not the build, and not because no test was chosen. So do not cut the
output off at its start (`| head`): the result is its last line.

The script waits a second before the break and a second before it puts the files back, so
that a tool which keeps what it built by the file's time builds again both times.

Limits: a break that needs a new file is made by hand. If your tool kills the script outright,
the break stays in the tree: look with `git status` afterwards.
USAGE
}

fail() {
  echo "try-break: $1" >&2
  exit "${2:-64}"
}

limit=""
files=()
broken_copies=()
while [ $# -gt 0 ]; do
  case "$1" in
    --limit)
      [ $# -ge 2 ] || fail "--limit needs a number of seconds"
      limit="$2"
      shift 2
      ;;
    --swap)
      [ $# -ge 3 ] || fail "--swap needs a file and its broken copy"
      files+=("$2")
      broken_copies+=("$3")
      shift 3
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    *)
      fail "unknown argument: $1 (see --help)"
      ;;
  esac
done

case "$limit" in
  '' | *[!0-9]* | 0) fail "give a time limit: --limit <seconds>, a whole number above 0" ;;
esac
[ "${#files[@]}" -gt 0 ] || fail "give a break: --swap <file> <broken copy>"
[ $# -gt 0 ] || fail "give the command to run after --"

# The file's path without links and dots, to tell when two swaps name one file.
real_path() {
  local folder
  folder="$(cd "$(dirname "$1")" && pwd -P)" || return 1
  echo "$folder/$(basename "$1")"
}

seen_paths=""
for index in "${!files[@]}"; do
  file="${files[$index]}"
  broken_copy="${broken_copies[$index]}"
  [ -f "$file" ] || fail "no such file: $file"
  [ -f "$broken_copy" ] || fail "no such broken copy: $broken_copy"
  if cmp -s "$file" "$broken_copy"; then
    fail "the broken copy is the same as $file: nothing would be broken"
  fi
  path="$(real_path "$file")" || fail "cannot find the folder of $file"
  case "$seen_paths" in
    *"|$path|"*) fail "$file is given twice: one --swap for each file" ;;
  esac
  seen_paths="$seen_paths|$path|"
done

backup_folder="$(mktemp -d "${TMPDIR:-/tmp}/try-break.XXXXXX")" || fail "cannot make a backup folder" 70
swapped_count=0
child=""
watcher=""
own_group=0

stop_child() {
  [ -n "$child" ] || return 0
  if [ "$own_group" -eq 1 ]; then
    kill -"$1" -- -"$child" 2>/dev/null
  else
    kill -"$1" "$child" 2>/dev/null
  fi
}

restore() {
  local index restore_failed=0
  stop_child TERM
  [ -n "$watcher" ] && kill -TERM -- -"$watcher" 2>/dev/null
  for ((index = 0; index < swapped_count; index++)); do
    # Writing into the file keeps its mode. Where the command deleted the file, the copy
    # brings the mode back. Either way the file gets the current time.
    if [ -f "${files[$index]}" ]; then
      cat "$backup_folder/$index" >"${files[$index]}" || restore_failed=1
    else
      cp -p "$backup_folder/$index" "${files[$index]}" && touch "${files[$index]}" || restore_failed=1
    fi
  done
  if [ "$restore_failed" -eq 1 ]; then
    echo "try-break: could not put every file back. The originals are in $backup_folder" >&2
    exit 70
  fi
  rm -rf "$backup_folder"
}
trap restore EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
# A reader that closes the output early must not stop the script before the files are back.
trap '' PIPE

for index in "${!files[@]}"; do
  cp -p "${files[$index]}" "$backup_folder/$index" || fail "cannot back up ${files[$index]}" 70
done

# A new second, so that the break is newer than anything that was built before it.
sleep 1
for index in "${!files[@]}"; do
  swapped_count=$((index + 1))
  cat "${broken_copies[$index]}" >"${files[$index]}" || fail "cannot write ${files[$index]}" 70
done

timeout_command=""
if command -v timeout >/dev/null 2>&1; then
  timeout_command="timeout"
elif command -v gtimeout >/dev/null 2>&1; then
  timeout_command="gtimeout"
fi

SECONDS=0
if [ -n "$timeout_command" ]; then
  "$timeout_command" -k 10 "$limit" "$@" </dev/null &
  child=$!
else
  # Without `timeout`, the command and the watcher each get a process group of their own, so
  # that the limit stops all that the command started, and nothing of the watcher stays.
  set -m
  "$@" </dev/null &
  child=$!
  (
    sleep "$limit"
    : >"$backup_folder/timed-out"
    kill -TERM -- -"$child" 2>/dev/null
    sleep 10
    kill -KILL -- -"$child" 2>/dev/null
  ) >/dev/null 2>&1 &
  watcher=$!
  set +m
  own_group=1
fi

wait "$child"
status=$?
child=""
elapsed=$SECONDS

# A new second, so that the files that are put back are newer than what was built from the break.
sleep 1

# `timeout` exits with 124 at the limit, and with 137 when it had to kill the command. A
# command can exit with these by itself, so the time that passed decides.
if [ -e "$backup_folder/timed-out" ] || { [ -n "$timeout_command" ] && [ "$elapsed" -ge "$limit" ] && { [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; }; }; then
  echo "try-break: timed out after ${limit}s"
  exit 2
fi
case "$status" in
  0)
    echo "try-break: survived (the command passed)"
    exit 1
    ;;
  126 | 127)
    echo "try-break: could not run the command (status $status): nothing was tested"
    exit 3
    ;;
esac
echo "try-break: caught (the command failed with status $status)"
exit 0
