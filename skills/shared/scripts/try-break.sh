#!/usr/bin/env bash
# Puts a break into the code, runs one command under a time limit, and puts the code back.

usage() {
  cat <<'USAGE'
Usage: try-break.sh --limit <seconds> --swap <file> <broken copy> [--swap <file> <broken copy>]... -- <command>...

Write the broken version of each file to a copy outside the tree first. The script puts each
copy in place of its file, runs the command with no input and under the time limit, and then
puts the files back as they were, also when the command fails, hangs or is interrupted.

It prints the command's output, then one line, and exits with the status in brackets:
  try-break: caught     the command failed                [0]
  try-break: survived   the command passed                [1]
  try-break: timed out  the command reached the limit     [2]

"caught" says only that the command failed. Read its output: a test must have failed, not the
build. If your tool kills the script itself, the break can stay in the tree: look with
`git status` afterwards.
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

for index in "${!files[@]}"; do
  file="${files[$index]}"
  broken_copy="${broken_copies[$index]}"
  [ -f "$file" ] || fail "no such file: $file"
  [ -f "$broken_copy" ] || fail "no such broken copy: $broken_copy"
  if cmp -s "$file" "$broken_copy"; then
    fail "the broken copy is the same as $file: nothing would be broken"
  fi
done

backup_folder="$(mktemp -d "${TMPDIR:-/tmp}/try-break.XXXXXX")" || fail "cannot make a backup folder" 70
swapped_count=0
child=""
watcher=""

restore() {
  local index restore_failed=0
  [ -n "$child" ] && kill -TERM "$child" 2>/dev/null
  [ -n "$watcher" ] && kill "$watcher" 2>/dev/null
  for ((index = 0; index < swapped_count; index++)); do
    # `cat` keeps the file's mode, and gives it the current time: a build tool that compares
    # times must not take what it built from the break for current.
    if ! cat "$backup_folder/$index" >"${files[$index]}"; then
      restore_failed=1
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

for index in "${!files[@]}"; do
  cp "${files[$index]}" "$backup_folder/$index" || fail "cannot back up ${files[$index]}" 70
  swapped_count=$((index + 1))
  cat "${broken_copies[$index]}" >"${files[$index]}" || fail "cannot write ${files[$index]}" 70
done

timeout_command=""
if command -v timeout >/dev/null 2>&1; then
  timeout_command="timeout"
elif command -v gtimeout >/dev/null 2>&1; then
  timeout_command="gtimeout"
fi

if [ -n "$timeout_command" ]; then
  "$timeout_command" -k 10 "$limit" "$@" </dev/null &
  child=$!
else
  "$@" </dev/null &
  child=$!
  (
    sleep "$limit"
    : >"$backup_folder/timed-out"
    kill -TERM "$child" 2>/dev/null
    sleep 10
    kill -KILL "$child" 2>/dev/null
  ) >/dev/null 2>&1 &
  watcher=$!
fi

SECONDS=0
wait "$child"
status=$?
child=""
# `timeout` exits with 124 at the limit, and with 137 when it had to kill the command.
if [ -e "$backup_folder/timed-out" ] || [ "$status" -eq 124 ] || { [ "$status" -eq 137 ] && [ "$SECONDS" -ge "$limit" ]; }; then
  echo "try-break: timed out after ${limit}s"
  exit 2
fi
if [ "$status" -eq 0 ]; then
  echo "try-break: survived (the command passed)"
  exit 1
fi
echo "try-break: caught (the command failed with status $status)"
exit 0
