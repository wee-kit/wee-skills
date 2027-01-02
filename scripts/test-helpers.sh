#!/usr/bin/env bash
# Tests the helper scripts of skills/shared/scripts in a repository that it makes and deletes.

set -u

helpers="$(cd "$(dirname "$0")/../skills/shared/scripts" && pwd)"
work_folder="$(mktemp -d "${TMPDIR:-/tmp}/test-helpers.XXXXXX")"
trap 'rm -rf "$work_folder"' EXIT
failures=0

expect() {
  local name="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    echo "ok: $name"
  else
    echo "FAILED: $name: expected '$expected', got '$actual'"
    failures=$((failures + 1))
  fi
}

repository="$work_folder/repository"
mkdir -p "$repository/source" "$repository/cache"
cd "$repository" || exit 1
git init -q .
git config user.email test@example.com
git config user.name test
printf 'value=1\n' >source/code.txt
printf 'cache/\n' >.gitignore
printf 'built\n' >cache/object
chmod 640 source/code.txt
git add source/code.txt .gitignore
git commit -q -m first
printf 'value=2\n' >source/code.txt
git commit -q -am second

# try-break
export TMPDIR="$work_folder/temporary"
mkdir "$TMPDIR"
printf 'value=broken\n' >"$work_folder/broken.txt"
bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- grep -q 'value=2' source/code.txt >"$work_folder/out" 2>&1
expect "try-break: a failing command is caught, status 0" 0 $?
expect "try-break: says caught" 1 "$(grep -c '^try-break: caught' "$work_folder/out")"
expect "try-break: the file is put back" "value=2" "$(cat source/code.txt)"
expect "try-break: the tree is clean afterwards" "" "$(git status --porcelain)"
expect "try-break: the file keeps its mode" "640" "$(stat -c %a source/code.txt 2>/dev/null || stat -f %Lp source/code.txt)"

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- grep -q 'value=' source/code.txt >"$work_folder/out" 2>&1
expect "try-break: a passing command survives, status 1" 1 $?
expect "try-break: the command ran on the break" "value=2" "$(cat source/code.txt)"

bash "$helpers/try-break.sh" --limit 1 --swap source/code.txt "$work_folder/broken.txt" -- sleep 30 >"$work_folder/out" 2>&1
expect "try-break: a hanging command times out, status 2" 2 $?
expect "try-break: the file is put back after a timeout" "value=2" "$(cat source/code.txt)"

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- cat >"$work_folder/out" 2>&1
expect "try-break: the command gets no input and does not wait for one" 1 $?

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt source/code.txt -- true >"$work_folder/out" 2>&1
expect "try-break: a copy that breaks nothing is refused" 64 $?

bash "$helpers/try-break.sh" --swap source/code.txt "$work_folder/broken.txt" -- true >"$work_folder/out" 2>&1
expect "try-break: no limit is refused" 64 $?

# A build tool that compares times must see the file as newer than what was built from the break.
touch -t 202001010000 source/code.txt
bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- touch "$work_folder/built-from-break" >/dev/null 2>&1
if [ source/code.txt -ot "$work_folder/built-from-break" ]; then newer=no; else newer=yes; fi
expect "try-break: the file that is put back is not older than a build from the break" yes "$newer"
git checkout -q source/code.txt

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- bash -c 'echo from-the-command; exit 1' >"$work_folder/out" 2>&1
expect "try-break: the command's output reaches the caller" 1 "$(grep -c '^from-the-command$' "$work_folder/out")"
expect "try-break: the result is the last line" "try-break: caught" "$(tail -n 1 "$work_folder/out" | cut -c1-17)"

printf 'other=1\n' >source/other.txt
printf 'other=broken\n' >"$work_folder/other-broken.txt"
bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" --swap source/other.txt "$work_folder/other-broken.txt" -- bash -c 'grep -q broken source/code.txt && grep -q broken source/other.txt' >"$work_folder/out" 2>&1
expect "try-break: two swaps are both in place for the command" 1 $?
expect "try-break: two swaps are both put back" "value=2 other=1" "$(cat source/code.txt) $(cat source/other.txt)"
rm source/other.txt

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" --swap ./source/code.txt "$work_folder/other-broken.txt" -- true >"$work_folder/out" 2>&1
expect "try-break: one file given twice is refused" 64 $?
expect "try-break: the refused run changes nothing" "value=2" "$(cat source/code.txt)"

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- bash -c 'exit 124' >"$work_folder/out" 2>&1
expect "try-break: a command that exits with 124 by itself did not time out" 0 $?

bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- no-such-test-runner >"$work_folder/out" 2>&1
expect "try-break: a command that is not there could not run, status 3" 3 $?

chmod 640 source/code.txt
bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- rm source/code.txt >"$work_folder/out" 2>&1
expect "try-break: a file that the command deleted is put back" "value=2" "$(cat source/code.txt)"
expect "try-break: and it has its mode again" "640" "$(stat -c %a source/code.txt 2>/dev/null || stat -f %Lp source/code.txt)"

bash "$helpers/try-break.sh" --limit 30 --swap source/code.txt "$work_folder/broken.txt" -- sleep 20 >"$work_folder/out" 2>&1 &
script=$!
sleep 3
expect "try-break: the break is in place while the command runs" "value=broken" "$(cat source/code.txt)"
SECONDS=0
kill -TERM "$script"
wait "$script"
expect "try-break: the file is put back when the script is interrupted" "value=2" "$(cat source/code.txt)"
expect "try-break: an interrupt ends the script at once" yes "$([ "$SECONDS" -lt 10 ] && echo yes || echo no)"

# A tool that keeps what it built until the file's time, in whole seconds, or its size changes,
# as an interpreter's cache does. The break has the size of the original.
cat >"$work_folder/cached-grep" <<'TOOL'
#!/usr/bin/env bash
key="$(stat -c '%Y %s' "$1" 2>/dev/null || stat -f '%m %z' "$1")"
if [ "$key" != "$(cat "$3.key" 2>/dev/null)" ]; then
  cp "$1" "$3.built"
  echo "$key" >"$3.key"
fi
grep -q "$2" "$3.built"
TOOL
printf 'value=9\n' >"$work_folder/same-size.txt"
bash "$work_folder/cached-grep" source/code.txt value=2 "$work_folder/cache"
bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/same-size.txt" -- bash "$work_folder/cached-grep" source/code.txt value=2 "$work_folder/cache" >"$work_folder/out" 2>&1
expect "try-break: a tool that built the file a moment ago builds the break" 0 $?
bash "$work_folder/cached-grep" source/code.txt value=2 "$work_folder/cache"
expect "try-break: and builds the file that is put back, not the break again" 0 $?

# try-break without the timeout command
mkdir "$work_folder/bin"
for tool in bash cat cp cmp mktemp rm sleep grep dirname basename touch; do
  # Looked up in the system's folders, so that a wrapper earlier in PATH is not linked.
  ln -s "$(PATH=/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin type -P "$tool")" "$work_folder/bin/$tool"
done
PATH="$work_folder/bin" bash "$helpers/try-break.sh" --limit 1 --swap source/code.txt "$work_folder/broken.txt" -- sleep 30 >"$work_folder/out" 2>&1
expect "try-break: times out without the timeout command, status 2" 2 $?
PATH="$work_folder/bin" bash "$helpers/try-break.sh" --limit 5 --swap source/code.txt "$work_folder/broken.txt" -- grep -q 'value=2' source/code.txt >"$work_folder/out" 2>&1
expect "try-break: catches without the timeout command, status 0" 0 $?
expect "try-break: the file is put back without the timeout command" "value=2" "$(cat source/code.txt)"
SECONDS=0
# Read through a pipe, which stays open for as long as anything that the command started runs.
output="$(PATH="$work_folder/bin" bash "$helpers/try-break.sh" --limit 1 --swap source/code.txt "$work_folder/broken.txt" -- bash -c 'sleep 8; echo late' 2>&1)"
expect "try-break: without the timeout command, the limit stops what the command started" yes "$([ "$SECONDS" -lt 7 ] && echo yes || echo no)"
expect "try-break: no run leaves its backup folder behind" "" "$(ls "$TMPDIR")"

# scratch-tree
scratch="$(bash "$helpers/scratch-tree.sh")"
expect "scratch-tree: holds the tree of HEAD" "value=2" "$(cat "$scratch/source/code.txt")"
expect "scratch-tree: leaves out what git ignores" no "$([ -e "$scratch/cache" ] && echo yes || echo no)"
case "$scratch" in "$repository"/*) inside=yes ;; *) inside=no ;; esac
expect "scratch-tree: the folder is outside the repository" no "$inside"

scratch="$(bash "$helpers/scratch-tree.sh" --at HEAD~1)"
expect "scratch-tree: --at holds the tree of that commit" "value=1" "$(cat "$scratch/source/code.txt")"

printf 'value=3\n' >source/code.txt
printf 'new\n' >source/new.txt
scratch="$(bash "$helpers/scratch-tree.sh" --working-tree --link cache)"
expect "scratch-tree: --working-tree holds the change that is not committed" "value=3" "$(cat "$scratch/source/code.txt")"
expect "scratch-tree: --working-tree holds a new file" "new" "$(cat "$scratch/source/new.txt")"
expect "scratch-tree: --link links the path" yes "$([ -L "$scratch/cache" ] && echo yes || echo no)"
git checkout -q source/code.txt
rm source/new.txt

# The cache is newer than the commit, as a real build cache is. Without new times on the
# source files, a build tool would take the cache for current.
touch cache/object
sleep 1
scratch="$(bash "$helpers/scratch-tree.sh" --copy cache)"
expect "scratch-tree: --copy copies the path" "built" "$(cat "$scratch/cache/object")"
if [ "$scratch/source/code.txt" -nt "$scratch/cache/object" ]; then newer=yes; else newer=no; fi
expect "scratch-tree: after --copy a source file is newer than the cache" yes "$newer"

printf 'kept\n' >source/kept.txt
printf 'gone\n' >source/gone.txt
printf '#!/bin/sh\n' >source/run.sh
chmod 755 source/run.sh
mkdir export-ignored
printf 'here\n' >export-ignored/file.txt
printf '/export-ignored export-ignore\n' >.gitattributes
git add source/kept.txt source/gone.txt source/run.sh export-ignored/file.txt .gitattributes
git commit -q -m third
scratch="$(bash "$helpers/scratch-tree.sh")"
expect "scratch-tree: holds what the attributes leave out of an export" "here" "$(cat "$scratch/export-ignored/file.txt")"
expect "scratch-tree: keeps the executable bit" yes "$([ -x "$scratch/source/run.sh" ] && echo yes || echo no)"
expect "scratch-tree: leaves the repository's index alone" "" "$(git status --porcelain)"
rm source/gone.txt
scratch="$(bash "$helpers/scratch-tree.sh" --working-tree)"
expect "scratch-tree: --working-tree leaves out a deleted file" no "$([ -e "$scratch/source/gone.txt" ] && echo yes || echo no)"
expect "scratch-tree: --working-tree leaves out what git ignores" no "$([ -e "$scratch/cache" ] && echo yes || echo no)"
git checkout -q source/gone.txt

folders_before="$(ls "$TMPDIR" | wc -l)"
bash "$helpers/scratch-tree.sh" --working-tree --at HEAD~1 >/dev/null 2>&1
expect "scratch-tree: --at with --working-tree is refused" 64 $?
bash "$helpers/scratch-tree.sh" --copy ../outside >/dev/null 2>&1
expect "scratch-tree: a path that leaves the repository is refused" 64 $?
bash "$helpers/scratch-tree.sh" --link source >/dev/null 2>&1
expect "scratch-tree: a path that the tree holds is refused" 70 $?
expect "scratch-tree: the refused runs leave no folder" "$folders_before" "$(ls "$TMPDIR" | wc -l)"

mkdir "$work_folder/empty"
(
  cd "$work_folder/empty" || exit 1
  git init -q .
  git -c user.email=test@example.com -c user.name=test commit -q --allow-empty -m empty
  mkdir cache
  bash "$helpers/scratch-tree.sh" --copy cache >/dev/null 2>&1
)
expect "scratch-tree: --copy works in a repository with no file" 0 $?

bash "$helpers/scratch-tree.sh" --at no-such-commit >/dev/null 2>&1
expect "scratch-tree: a commit that is not there is refused" 64 $?
TMPDIR="$repository" bash "$helpers/scratch-tree.sh" >/dev/null 2>&1
expect "scratch-tree: a temporary folder inside the repository is refused" 64 $?
expect "scratch-tree: the refused run leaves nothing in the repository" "" "$(git status --porcelain)"

# diff-link
expect "diff-link: a line" "PR_FILES#diff-6ebdb617a8104a7756d0cf36578ab01103dc9f07e4dc6feb751296b9c402faf7R3" "$(bash "$helpers/diff-link.sh" CLAUDE.md 3)"
expect "diff-link: a whole file" "PR_FILES#diff-6ebdb617a8104a7756d0cf36578ab01103dc9f07e4dc6feb751296b9c402faf7" "$(bash "$helpers/diff-link.sh" CLAUDE.md)"
expect "diff-link: a path with ./ and a line with a zero before it give the same link" "PR_FILES#diff-6ebdb617a8104a7756d0cf36578ab01103dc9f07e4dc6feb751296b9c402faf7R3" "$(bash "$helpers/diff-link.sh" ./CLAUDE.md 03)"
bash "$helpers/diff-link.sh" CLAUDE.md 0 >/dev/null 2>&1
expect "diff-link: line 0 is refused" 64 $?
bash "$helpers/diff-link.sh" CLAUDE.md 3 4 >/dev/null 2>&1
expect "diff-link: a third argument is refused" 64 $?
bash "$helpers/diff-link.sh" CLAUDE.md three >/dev/null 2>&1
expect "diff-link: a line that is no number is refused" 64 $?

# check-pr-body
body="$work_folder/body.md"
cat >"$body" <<'BODY'
## What changes

A person can now do a thing.

**Different**
Nothing that existed behaves differently.

Closes #1.

## Where to spend your review

1. **[`name`](PR_FILES#diff-abcR1)** Risky. It does a thing. Check the other thing.

## How it was verified

- The checks passed.
BODY
bash "$helpers/check-pr-body.sh" "$body" >"$work_folder/out" 2>&1
expect "check-pr-body: a filled-in description passes" 0 $?
bash "$helpers/check-pr-body.sh" --opened "$body" >"$work_folder/out" 2>&1
expect "check-pr-body: --opened refuses PR_FILES" 1 $?
sed -e 's/^Nothing that existed.*$//' -e 's/^Closes #1.$//' "$body" >"$body.empty-label"
bash "$helpers/check-pr-body.sh" "$body.empty-label" >"$work_folder/out" 2>&1
expect "check-pr-body: a label with nothing under it fails" 1 $?
sed 's/^- The checks passed.$//' "$body" >"$body.empty-heading"
bash "$helpers/check-pr-body.sh" "$body.empty-heading" >"$work_folder/out" 2>&1
expect "check-pr-body: a heading with nothing under it fails" 1 $?
sed 's/^A person can now.*$/<!-- say it -->/' "$body" >"$body.comment"
bash "$helpers/check-pr-body.sh" "$body.comment" >"$work_folder/out" 2>&1
expect "check-pr-body: a placeholder comment fails" 1 $?
grep -v '^## Where to spend' "$body" >"$body.missing"
bash "$helpers/check-pr-body.sh" "$body.missing" >"$work_folder/out" 2>&1
expect "check-pr-body: a missing heading fails" 1 $?

sed 's/^A person can now.*$/The renderer now drops `<!-- ... -->` comments./' "$body" >"$body.shown"
bash "$helpers/check-pr-body.sh" "$body.shown" >"$work_folder/out" 2>&1
expect "check-pr-body: a comment that is shown in backticks passes" 0 $?
{
  cat "$body"
  printf '\n```\nprintf "<!-- note -->" | render\n## What changes\n```\n'
} >"$body.fence"
bash "$helpers/check-pr-body.sh" "$body.fence" >"$work_folder/out" 2>&1
expect "check-pr-body: a fenced block is not checked" 0 $?
sed 's/^A person can now.*$/something under this heading. -->/' "$body" >"$body.tail"
bash "$helpers/check-pr-body.sh" "$body.tail" >"$work_folder/out" 2>&1
expect "check-pr-body: the end of a placeholder comment fails" 1 $?
{
  grep -v '^## How it was verified' "$body"
  printf '\n```\n## How it was verified\n```\n'
} >"$body.fence-heading"
bash "$helpers/check-pr-body.sh" "$body.fence-heading" >"$work_folder/out" 2>&1
expect "check-pr-body: a heading in a fenced block does not count" 1 $?
sed -n '1,/^Closes/p' "$body" >"$body.two-missing"
bash "$helpers/check-pr-body.sh" "$body.two-missing" >"$work_folder/out" 2>&1
expect "check-pr-body: two missing headings give two lines" 2 "$(grep -c 'is missing' "$work_folder/out")"
sed 's/^Nothing that existed.*$//' "$body" >"$body.closing-line"
bash "$helpers/check-pr-body.sh" "$body.closing-line" >"$work_folder/out" 2>&1
expect "check-pr-body: a label with only the closing line under it fails" 1 $?
sed -e 's/^\*\*Different\*\*$/**Different:**/' -e 's/^Nothing that existed.*$//' "$body" >"$body.colon"
bash "$helpers/check-pr-body.sh" "$body.colon" >"$work_folder/out" 2>&1
expect "check-pr-body: a label with a colon is still a label" 1 $?
printf '\357\273\277' | cat - "$body" >"$body.bom"
bash "$helpers/check-pr-body.sh" "$body.bom" >"$work_folder/out" 2>&1
expect "check-pr-body: a byte-order mark before the first heading passes" 0 $?
bash "$helpers/check-pr-body.sh" --opend "$body" >"$work_folder/out" 2>&1
expect "check-pr-body: an option that it does not know is refused" 64 $?
awk '/^## What changes/ { print "## How it was verified"; next } /^## How it was verified/ { print "## What changes"; next } { print }' "$body" >"$body.order"
bash "$helpers/check-pr-body.sh" "$body.order" >"$work_folder/out" 2>&1
expect "check-pr-body: headings in another order fail" 1 $?

if [ "$failures" -gt 0 ]; then
  echo "$failures test(s) failed"
  exit 1
fi
echo "all helper tests passed"
