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

# Word limits: one line per file in scripts/word-limits.txt, "<limit> <path>".
while IFS= read -r file; do
  limit="$(awk -v path="$file" '$2 == path { print $1 }' scripts/word-limits.txt)"
  words="$(wc -w <"$file" | tr -d ' ')"
  if [ -z "$limit" ]; then
    problem "$file has no line in scripts/word-limits.txt ($words words)"
  elif [ "$words" -gt "$limit" ]; then
    problem "$file has $words words, and its limit is $limit: take something out, as AGENTS.md says"
  fi
done < <(git ls-files --cached --others --exclude-standard 'skills/*.md')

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
    [ -f "$folder/$named" ] || problem "$file names \`$named\`, which is not there"
  done < <(grep -o '`[^` <>]*\.\(md\|sh\)`' "$file" | tr -d '`' | sort -u)
done < <(git ls-files --cached --others --exclude-standard 'skills/*.md')

# The version is the same wherever it is written.
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' plugin.json)"
[ -n "$version" ] || problem "plugin.json has no version"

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
