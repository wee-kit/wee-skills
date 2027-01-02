#!/usr/bin/env bash
# Checks a pull request description against the form of pull-request-template.md.

usage() {
  cat <<'USAGE'
Usage: check-pr-body.sh [--opened] <body file>

Fails, with one line for each problem, when the description:
  - still holds a placeholder comment of the template, or a part of one (<!-- or -->)
  - lacks one of the template's three headings, or has them in another order
  - has a heading, or one of the labels "New", "Different" and "Beyond the issue", with
    nothing under it
  - with --opened: still holds PR_FILES, which is replaced once the pull request has a number

What stands in backticks or in a fenced block is not checked: it is shown, not meant.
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
    -*)
      echo "check-pr-body: unknown option: $1 (see --help)" >&2
      exit 64
      ;;
    *)
      if [ -n "$body_file" ]; then
        echo "check-pr-body: give one body file, not $body_file and $1" >&2
        exit 64
      fi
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
  function problem(text) {
    print "check-pr-body: " text
    problems++
  }
  function is_label(text) {
    return text ~ /^\*\*(New|Different|Beyond the issue):?\*\*:?$/
  }
  # A label with one line under it, after a blank line, at the very end of its section, has
  # nothing of its own: that line is the section'"'"'s closing line.
  function close_label(at_section_end) {
    if (label == "") {
      return
    }
    if (label_content_count == 0) {
      problem("nothing under " label " (line " label_line "): fill it in or delete it")
    } else if (at_section_end && label_content_count == 1 && label_blank_before_content) {
      problem("nothing under " label " (line " label_line ") but the closing line of the section: fill it in or delete it")
    }
    label = ""
  }
  function close_heading() {
    close_label(1)
    if (heading != "" && !heading_has_content) {
      problem("nothing under \"" heading "\" (line " heading_line ")")
    }
    heading = ""
  }
  function content() {
    heading_has_content = 1
    if (label != "") {
      label_content_count++
    }
  }
  BEGIN {
    required[1] = "## What changes"
    required[2] = "## Where to spend your review"
    required[3] = "## How it was verified"
  }
  {
    line = $0
    if (NR == 1) {
      sub(/^\xef\xbb\xbf/, "", line)
    }
    sub(/[ \t\r]+$/, "", line)

    # Inside a fenced block everything is an example: it counts as content and is not checked.
    if (line ~ /^[ \t]*(```|~~~)/) {
      in_fence = !in_fence
      content()
      next
    }
    if (in_fence) {
      content()
      next
    }

    # What stands in backticks is shown, not meant.
    shown = line
    gsub(/`[^`]*`/, "", shown)
    if (index(shown, "<!--") > 0 || index(shown, "-->") > 0) {
      problem("a placeholder comment is left on line " NR)
    }
    if (opened == 1 && index(shown, "PR_FILES") > 0) {
      problem("PR_FILES is left on line " NR ": replace it with the address of the files page")
    }

    if (line ~ /^## /) {
      close_heading()
      heading = line
      heading_line = NR
      heading_has_content = 0
      for (number = 1; number <= 3; number++) {
        if (line == required[number] && !(number in found_line)) {
          found_line[number] = NR
        }
      }
      next
    }
    if (is_label(line)) {
      close_label(0)
      label = line
      label_line = NR
      label_content_count = 0
      label_blank_before_content = 0
      heading_has_content = 1
      next
    }
    if (line == "") {
      if (label != "" && label_content_count == 0) {
        label_blank_before_content = 1
      }
      next
    }
    content()
  }
  END {
    close_heading()
    in_order = 1
    for (number = 1; number <= 3; number++) {
      if (!(number in found_line)) {
        problem("the heading \"" required[number] "\" is missing")
        in_order = 0
      }
    }
    if (in_order && !(found_line[1] < found_line[2] && found_line[2] < found_line[3])) {
      problem("the three headings are not in the order of the template")
    }
    exit problems > 0 ? 1 : 0
  }
' "$body_file"
