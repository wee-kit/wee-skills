#!/usr/bin/env bash
# Checks the repository: every skill file is within its word limit, every file that a skill
# names is there, and the helper scripts pass their tests.

set -u
cd "$(dirname "$0")/.." || exit 1
problems=0

problem() {
  echo "check: $1"
  problems=$((problems + 1))
}

skill_files="$(git ls-files --cached --others --exclude-standard 'skills/*.md')"
if [ -z "$skill_files" ]; then
  echo "check: git lists no skill file here: run this in a clone of the repository"
  exit 1
fi

# Word limits: one line per file in scripts/word-limits.txt, "<limit> <path>".
while IFS= read -r file; do
  limit="$(awk -v path="$file" '$2 == path { print $1 }' scripts/word-limits.txt)"
  words="$(wc -w <"$file" | tr -d ' ')"
  if [ -z "$limit" ]; then
    problem "$file has no line in scripts/word-limits.txt ($words words)"
  elif [ "$words" -gt "$limit" ]; then
    problem "$file has $words words, and its limit is $limit: take something out, as AGENTS.md says"
  fi
done <<<"$skill_files"

while read -r limit file; do
  [ -z "$file" ] || [ -f "$file" ] || problem "scripts/word-limits.txt names $file, which is not there"
done <scripts/word-limits.txt

# Every .md and .sh file that a skill names in backticks is there, seen from the naming file's folder.
while IFS= read -r file; do
  folder="$(dirname "$file")"
  while IFS= read -r named; do
    case "$named" in
      AGENTS.md | CLAUDE.md) continue ;;
    esac
    # A helper script is named by its file name alone.
    [ -f "$folder/$named" ] || [ -f "skills/shared/scripts/$named" ] ||
      problem "$file names \`$named\`, which is not there"
  done < <(grep -o '`[^` <>]*\.\(md\|sh\)`' "$file" | tr -d '`' | sort -u)
done <<<"$skill_files"

grep -q '"version": *"[0-9]' plugin.json || problem "plugin.json has no version"

for script in skills/shared/scripts/*.sh scripts/*.sh; do
  bash -n "$script" || problem "$script does not parse"
done

if ! bash scripts/test-helpers.sh >/dev/null 2>&1; then
  problem "the helper scripts fail their tests: run bash scripts/test-helpers.sh"
fi

if [ "$problems" -gt 0 ]; then
  echo "$problems problem(s)"
  exit 1
fi
echo "all checks passed"
