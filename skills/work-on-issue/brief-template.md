# The brief

For step 4 of `SKILL.md` in this folder. The implementer reads all that the brief names before it writes a line. So name a file only for what the implementer needs from it, not because you read it, and point at files: do not paste them.

Fill this in. Each part in angle brackets says what you write in its place. The first line stays as it is, with the path filled in. Start the implementer on the model that "Subagents and models" in `../shared/tools.md` names.

```
Read <absolute path of this folder>/implementer.md before anything else.

## Goal
<What a person can do, or what stops going wrong, once this is merged. Two lines.>

## Acceptance criteria
<The issue's lines, word for word. Mark each one that a documentation page meets, and not the
code: "met by a page that I write".>

## Data shape
<Each type, table and message, and each public function, with the file it lives in.>

## Files
<One line per file: the function or the type that the implementer needs from it, and whether
it is to change or an example to follow.>

## Tests
<The tests to write, each with what it shows.>

## Out of scope
<What a reader of the issue could expect and the implementer does not do.>

## For the checks
<What the checks need and the implementer cannot find itself, such as the address of a
database that you started. Delete this heading if there is nothing.>

## Commits
One commit. <More only if the user asked for them, or for an extra beyond the issue.>

## Findings to fix
<Each finding as the reviewer wrote it, with its probe. Delete this heading outside a fix
round of the review.>
```
