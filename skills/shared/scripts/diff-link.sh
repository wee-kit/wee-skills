#!/usr/bin/env bash
# Prints the link to a file, or to a line of it, in a GitHub pull request's diff.

usage() {
  cat <<'USAGE'
Usage: diff-link.sh <path> [<line>]

<path> is the file's path from the repository's root. <line> is a line number in the new
version of the file. Leave it out to link the whole file, as for code that was only removed.

Prints PR_FILES#diff-<hash>R<line>. Write PR_FILES as it is: it is replaced with the address
of the pull request's "Files changed" page once the pull request has a number.
USAGE
}

case "${1:-}" in
  -h | --help)
    usage
    exit 0
    ;;
  '')
    usage >&2
    exit 64
    ;;
esac

if [ $# -gt 2 ]; then
  echo "diff-link: give a path and at most one line, not $# arguments" >&2
  exit 64
fi

# GitHub hashes the path as git writes it, from the root and without "./".
path="${1#./}"
line="${2:-}"
case "$line" in
  *[!0-9]*)
    echo "diff-link: the line must be a number: $line" >&2
    exit 64
    ;;
esac
if [ -n "$line" ]; then
  line=$((10#$line))
  if [ "$line" -eq 0 ]; then
    echo "diff-link: lines are counted from 1" >&2
    exit 64
  fi
fi

if command -v sha256sum >/dev/null 2>&1; then
  hash="$(printf %s "$path" | sha256sum | cut -d' ' -f1)"
elif command -v shasum >/dev/null 2>&1; then
  hash="$(printf %s "$path" | shasum -a 256 | cut -d' ' -f1)"
else
  echo "diff-link: needs sha256sum or shasum" >&2
  exit 69
fi

if [ -n "$line" ]; then
  echo "PR_FILES#diff-${hash}R${line}"
else
  echo "PR_FILES#diff-${hash}"
fi
