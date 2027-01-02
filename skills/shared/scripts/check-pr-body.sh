#!/usr/bin/env bash
# Checks a pull request description against the form of pull-request-template.md.

usage() {
  cat <<'USAGE'
Usage: check-pr-body.sh [--opened] <body file>

Fails, with one line for each problem, when the description:
  - still holds a placeholder comment of the template (<!-- ... -->)
  - lacks one of the template's three headings, or has them in another order
  - has a heading, or one of the labels "New", "Different" and "Beyond the issue", with
    nothing under it
  - with --opened: still holds PR_FILES, which is replaced once the pull request has a number

It checks the form only. Whether each line is true is yours to check.
USAGE
}

opened=0
body_file=""
while [ $# -gt 0 ]; do
  case "$1" in
    --opened)
      opened=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      body_file="$1"
      shift
      ;;
  esac
done

if [ -z "$body_file" ]; then
  usage >&2
  exit 64
fi
if [ ! -f "$body_file" ]; then
  echo "check-pr-body: no such file: $body_file" >&2
  exit 64
fi

awk -v opened="$opened" '
  function is_label(text) {
    return text == "**New**" || text == "**Different**" || text == "**Beyond the issue**"
  }
  function close_label() {
    if (label != "" && !label_has_content) {
      problem("nothing under " label " (line " label_line "): fill it in or delete it")
    }
    label = ""
  }
  function close_heading() {
    if (heading != "" && !heading_has_content) {
      problem("nothing under \"" heading "\" (line " heading_line ")")
    }
    heading = ""
  }
  function problem(text) {
    print "check-pr-body: " text
    problems++
  }
  BEGIN {
    required[1] = "## What changes"
    required[2] = "## Where to spend your review"
    required[3] = "## How it was verified"
    next_required = 1
  }
  {
    line = $0
    sub(/[ \t\r]+$/, "", line)
    if (index(line, "<!--") > 0) {
      problem("a placeholder comment is left on line " NR)
    }
    if (opened == 1 && index(line, "PR_FILES") > 0) {
      problem("PR_FILES is left on line " NR ": replace it with the address of the files page")
    }
    if (line ~ /^## /) {
      close_label()
      close_heading()
      heading = line
      heading_line = NR
      heading_has_content = 0
      if (next_required <= 3 && line == required[next_required]) {
        next_required++
      }
      next
    }
    if (is_label(line)) {
      close_label()
      label = line
      label_line = NR
      label_has_content = 0
      heading_has_content = 1
      next
    }
    if (line != "") {
      heading_has_content = 1
      label_has_content = 1
    }
  }
  END {
    close_label()
    close_heading()
    if (next_required <= 3) {
      problem("the heading \"" required[next_required] "\" is missing or out of order")
    }
    exit problems > 0 ? 1 : 0
  }
' "$body_file"
