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

DESCRIPTION_SOURCES = [
    ("plugin.json", lambda manifest: manifest["description"]),
    (".claude-plugin/plugin.json", lambda manifest: manifest["description"]),
    (".cursor-plugin/plugin.json", lambda manifest: manifest["description"]),
    (".claude-plugin/marketplace.json", lambda manifest: manifest["plugins"][0]["description"]),
    (".cursor-plugin/marketplace.json", lambda manifest: manifest["plugins"][0]["description"]),
]

errors = []


def headings_of(path):
    with open(path) as file:
        return {line.lstrip("#").strip() for line in file if line.startswith("#")}


def check_front_matter(path):
    with open(path) as file:
        text = file.read()
    if not text.startswith("---\n") or text.count("\n---\n") < 1:
        errors.append(f"{path}: no front matter")
        return
    raw = text[4:].split("\n---\n", 1)[0]
    try:
        fields = yaml.safe_load(raw)
    except yaml.YAMLError as error:
        errors.append(f"{path}: the front matter is not valid YAML: {error}")
        return
    folder = os.path.basename(os.path.dirname(path))
    if fields.get("name") != folder:
        errors.append(f"{path}: name is {fields.get('name')!r}, the folder is {folder!r}")
    description = fields.get("description") or ""
    raw_line = next(line for line in raw.splitlines() if line.startswith("description:"))
    raw_value = raw_line[len("description:"):].strip()
    # A " #" in an unquoted value starts a YAML comment and cuts the description there.
    if not description.endswith(".") or len(description) < len(raw_value) - 2:
        errors.append(
            f"{path}: the description is cut off after {len(description)} of {len(raw_value)} "
            f"characters. Put the value in double quotes."
        )


def check_references(path):
    with open(path) as file:
        text = file.read()
    folder = os.path.dirname(path)
    for name in set(re.findall(r"`((?:\.\./|skills/)[\w\-./]+|[\w\-]+\.md)`", text)):
        if name in NOT_IN_THIS_REPOSITORY:
            continue
        if not os.path.exists(os.path.normpath(os.path.join(folder, name))):
            errors.append(f"{path}: `{name}` does not exist, seen from {folder or '.'}")
    for heading, name in re.findall(r'"([^"\n]+)" (?:in|of) `([\w\-./]+\.md)`', text):
        target = os.path.normpath(os.path.join(folder, name))
        if os.path.exists(target) and heading not in headings_of(target):
            errors.append(f'{path}: `{name}` has no heading "{heading}"')


def check_manifests():
    descriptions = {}
    for path, description_of in DESCRIPTION_SOURCES:
        try:
            with open(path) as file:
                descriptions[path] = description_of(json.load(file))
        except (OSError, ValueError, KeyError, IndexError) as error:
            errors.append(f"{path}: cannot read the description: {error!r}")
    if len(set(descriptions.values())) > 1:
        errors.append("The plugin's description differs between: " + ", ".join(descriptions))
    with open(".agents/plugins/marketplace.json") as file:
        json.load(file)


for skill in sorted(glob.glob("skills/*/SKILL.md")):
    check_front_matter(skill)
for page in sorted(glob.glob("skills/**/*.md", recursive=True)) + ["README.md"]:
    check_references(page)
check_manifests()

for error in errors:
    print(error)
if errors:
    sys.exit(1)
print("ok")
