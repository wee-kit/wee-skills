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

# Instruction files of a project that uses the skills. They are named, not shipped.
NOT_IN_THIS_REPOSITORY = {"AGENTS.md", "CLAUDE.md"}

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
HEADING_IN_SAME_FILE = re.compile(r'"([A-Z][^"\n]+)" (?:above|below)|go to "([^"\n]+)"')
STEPS_OF_FILE = re.compile(rf"\bsteps? ((?:\d+(?:, | and )?)+) of `({PATH})`")
STEP_IN_SAME_FILE = re.compile(r"\b(?:step|point) (\d+)\b(?! of)")
POINT_OF_HEADING = re.compile(rf'\bpoint (\d+) of "([^"\n]+)" in `({PATH})`')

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


def has_step(text, number):
    """A step is a heading that starts with its number, or an item of a numbered list."""
    numbered = re.compile(rf"(?:#+ )?{number}\. ")
    return any(numbered.match(line) for line in lines_outside_code_blocks(text))


def has_point_under(text, heading, number):
    under_heading = False
    for line in lines_outside_code_blocks(text):
        if line.startswith("#"):
            under_heading = line.lstrip("#").strip() == heading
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
    for after_hash in re.findall(r"#([^\\\"'\n]{1,12})", raw):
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
            report(f"{path}: `{name}` does not exist, seen from {folder or '.'}")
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
    for number in STEP_IN_SAME_FILE.findall(text):
        if not has_step(text, number):
            report(f"{path}: no step or point {number} in this file")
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
    for description in descriptions:
        for name in skill_names:
            if name not in description:
                report(f"The plugin's description does not name the skill {name}")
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
