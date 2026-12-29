#!/usr/bin/env python3
"""Checks that the skills hold together: front matter, references between files, manifests.

Run from the repository root: python3 scripts/check.py. Needs PyYAML.
"""
import glob
import json
import os
import re
import sys

import yaml

# Files of a project that uses the skills. They are named, not shipped. An example path that a
# skill gives in backticks goes here too.
NOT_IN_THIS_REPOSITORY = {"AGENTS.md", "CLAUDE.md"}

COUNT_WORDS = ["Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten"]

# Each file that carries the plugin's description, with the way to its entries.
DESCRIPTION_SOURCES = [
    ("plugin.json", lambda manifest: [manifest["description"]]),
    (".claude-plugin/plugin.json", lambda manifest: [manifest["description"]]),
    (".cursor-plugin/plugin.json", lambda manifest: [manifest["description"]]),
    (".claude-plugin/marketplace.json", lambda manifest: [p["description"] for p in manifest["plugins"]]),
    (".cursor-plugin/marketplace.json", lambda manifest: [p["description"] for p in manifest["plugins"]]),
]
OTHER_MANIFESTS = [".agents/plugins/marketplace.json"]

PATH = r"[\w\-./]+\.md"
FILE_REFERENCE = re.compile(rf"`({PATH})`|<absolute path of this folder>/({PATH})")
HEADING_IN_FILE = re.compile(rf'"([^"\n]+)" (?:in|of) `({PATH})`')
HEADING_IN_SAME_FILE = re.compile(r'"([A-Z][^"\n]+)" (?:above|below|says)|go to "([^"\n]+)"')
NUMBERS = r"(\d+(?:(?:, | and )\d+)*)"
STEPS_OF_FILE = re.compile(rf"\b[Ss]teps? {NUMBERS} of `({PATH})`")
# "its step 3" is a step of the file that the same line names last before it.
ITS_STEP = re.compile(rf"\bits [Ss]teps? {NUMBERS}")
STEPS_IN_SAME_FILE = re.compile(rf"(?<!its )\b([Ss]tep|[Pp]oint)s? {NUMBERS}\b(?!(?:, | and )\d)(?! of [`\"])")
POINT_OF_STEP = re.compile(r"\b[Pp]oint (\d+) of step (\d+)\b(?! of `)")
POINT_OF_HEADING = re.compile(rf'\b[Pp]oint (\d+) of "([^"\n]+)" in `({PATH})`')

errors = []


def report(message):
    if message not in errors:
        errors.append(message)


def read(path):
    with open(path) as file:
        return file.read()


def lines_outside_code_blocks(text):
    in_code_block = False
    for line in text.splitlines():
        if line.startswith("```"):
            in_code_block = not in_code_block
        elif not in_code_block:
            yield line


def headings_of(text):
    return [line.lstrip("#").strip() for line in lines_outside_code_blocks(text) if line.startswith("#")]


def has_point(text, number):
    """A point is an item of a numbered list."""
    return any(re.match(rf"\s*{number}\. ", line) for line in lines_outside_code_blocks(text))


def has_step(text, number):
    """A step is a heading that starts with its number. In a file with no such headings, it is a point."""
    numbered_headings = [line for line in lines_outside_code_blocks(text) if re.match(r"#+ \d+\. ", line)]
    if not numbered_headings:
        return has_point(text, number)
    return any(re.match(rf"#+ {number}\. ", line) for line in numbered_headings)


def has_point_under(text, heading, number, heading_is_step=False):
    under_heading = False
    for line in lines_outside_code_blocks(text):
        if line.startswith("#"):
            title = line.lstrip("#").strip()
            under_heading = title.startswith(f"{heading}. ") if heading_is_step else title == heading
        elif under_heading and line.startswith(f"{number}. "):
            return True
    return False


def check_front_matter(path):
    text = read(path)
    parts = text.split("\n---\n", 1)
    if not text.startswith("---\n") or len(parts) < 2:
        report(f"{path}: no front matter")
        return
    raw = parts[0][4:]
    try:
        fields = yaml.safe_load(raw)
    except yaml.YAMLError as error:
        report(f"{path}: the front matter is not valid YAML: {error}")
        return
    if not isinstance(fields, dict):
        report(f"{path}: the front matter has no fields")
        return
    folder = os.path.basename(os.path.dirname(path))
    if fields.get("name") != folder:
        report(f"{path}: name is {fields.get('name')!r}, the folder is {folder!r}")
    description = fields.get("description")
    if not isinstance(description, str) or not description.strip():
        report(f"{path}: no description")
        return
    # A " #" in an unquoted value starts a YAML comment and cuts the value there. So the text
    # after each "#" of the front matter must be in a value that the parser returned.
    values = " ".join(str(value) for value in fields.values())
    without_comment_lines = "\n".join(line for line in raw.splitlines() if not line.lstrip().startswith("#"))
    for after_hash in re.findall(r"#([^\\\"'\n]{1,12})", without_comment_lines):
        if after_hash not in values:
            report(
                f'{path}: the front matter is cut off at "#{after_hash}": YAML reads " #" as the '
                f"start of a comment. Put the value in double quotes."
            )


def check_references(path):
    text = read(path)
    folder = os.path.dirname(path)

    def resolve(name):
        return os.path.normpath(os.path.join(folder, name))

    for in_backticks, after_folder in FILE_REFERENCE.findall(text):
        name = in_backticks or after_folder
        if name not in NOT_IN_THIS_REPOSITORY and not os.path.exists(resolve(name)):
            report(
                f"{path}: `{name}` does not exist, seen from {folder or '.'}. If it is a file of a project "
                f"that uses the skills, add it to NOT_IN_THIS_REPOSITORY in scripts/check.py."
            )
    for heading, name in HEADING_IN_FILE.findall(text):
        if os.path.exists(resolve(name)) and heading not in headings_of(read(resolve(name))):
            report(f'{path}: `{name}` has no heading "{heading}"')
    for below_or_above, go_to in HEADING_IN_SAME_FILE.findall(text):
        heading = below_or_above or go_to
        if heading not in headings_of(text):
            report(f'{path}: no heading "{heading}" in this file')
    for numbers, name in STEPS_OF_FILE.findall(text):
        if os.path.exists(resolve(name)):
            for number in re.findall(r"\d+", numbers):
                if not has_step(read(resolve(name)), number):
                    report(f"{path}: `{name}` has no step {number}")
    for line in lines_outside_code_blocks(text):
        for match in ITS_STEP.finditer(line):
            named_before = re.findall(rf"`({PATH})`", line[: match.start()])
            if named_before and os.path.exists(resolve(named_before[-1])):
                for number in re.findall(r"\d+", match.group(1)):
                    if not has_step(read(resolve(named_before[-1])), number):
                        report(f"{path}: `{named_before[-1]}` has no step {number}")
    for word, numbers in STEPS_IN_SAME_FILE.findall(text):
        for number in re.findall(r"\d+", numbers):
            if not (has_step if word.lower() == "step" else has_point)(text, number):
                report(f"{path}: no {word.lower()} {number} in this file")
    for point, step in POINT_OF_STEP.findall(text):
        if not has_point_under(text, step, point, heading_is_step=True):
            report(f"{path}: no point {point} under step {step} in this file")
    for number, heading, name in POINT_OF_HEADING.findall(text):
        if os.path.exists(resolve(name)) and not has_point_under(read(resolve(name)), heading, number):
            report(f'{path}: `{name}` has no point {number} under "{heading}"')


def check_manifests(skill_names):
    descriptions = {}
    for path, descriptions_in in DESCRIPTION_SOURCES:
        try:
            for description in descriptions_in(json.loads(read(path))):
                descriptions.setdefault(description, []).append(path)
        except (OSError, ValueError, KeyError, TypeError) as error:
            report(f"{path}: cannot read the description: {error!r}")
    if len(descriptions) > 1:
        report("The plugin's description differs between: " + "; ".join(", ".join(paths) for paths in descriptions.values()))
    for description, paths in descriptions.items():
        if not isinstance(description, str):
            report(f"{paths[0]}: the description is not text")
            continue
        for name in skill_names:
            if name not in description:
                report(f"The plugin's description does not name the skill {name}")
        count = re.match(r"(\w+) skills\b", description)
        if count and count.group(1) in COUNT_WORDS and COUNT_WORDS.index(count.group(1)) != len(skill_names):
            report(f'The plugin\'s description says "{count.group(0)}", and there are {len(skill_names)}')
    for path in OTHER_MANIFESTS:
        try:
            json.loads(read(path))
        except (OSError, ValueError) as error:
            report(f"{path}: not valid JSON: {error!r}")


skills = sorted(glob.glob("skills/*/SKILL.md"))
for skill in skills:
    check_front_matter(skill)
for page in sorted(glob.glob("skills/**/*.md", recursive=True)) + ["README.md"]:
    check_references(page)
check_manifests([os.path.basename(os.path.dirname(skill)) for skill in skills])

for error in errors:
    print(error)
if errors:
    sys.exit(1)
print("ok")
