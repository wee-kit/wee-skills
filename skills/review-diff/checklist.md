# Reviewer checklist

Each line is a kind of defect that independent reviewers found on real pull requests. They hold for any language. Show each one before you report it: with a real input where it is about behaviour, with the line itself where it is about a name, a place or a sentence. A project can keep a checklist of its own for the kinds of defect its reviews find: read that one too.

Each heading names the angle that works through its lines. Work through the lines under the headings of your angle. Report a defect of another heading when you meet it, but do not go looking for it, apart from what the text of your angle names itself: where three reviewers run, another one has that angle. From a checklist that names no angles, take the lines that fit yours. The angle for a change of a few lines has no headings of its own: it says which lines to use.

## Values and text (angle A)

- A value that is saved but cannot be loaded back, or loads as a different value. Parse the saved text of every accepted input again: it must give the same value. Try a byte-order mark after a line break, not only at the start.
- Text the code accepts and a later step refuses or drops: NUL and other control characters, Unicode line separators. A rule that holds inside a line but not at its ends.
- A value whose text form is prose that no parser reads back. Whoever stores or sends it will store the prose. The stored text of a closed set has one home, next to its type or its list.
- A limit checked at the wrong time. A stored value over a limit that was lowered later must still be readable. Check the limit on write, not on read.
- A setting of zero or an empty value that makes an error message give advice that cannot work.

## Rules the code enforces (angle A)

- An undo or a restore that skips the rule the original operation enforced, such as a cap or a limit.
- An input another layer is meant to keep out (the database, the caller) that this code accepts and shows as valid: an item that belongs to another owner, an item that refers to itself. The code holds its own rule, or a comment says it does not check.
- Checks in the wrong order: the cheap error comes first, and the caller learns the real problem one retry later.

## Rules and names (angle B)

- A rule written in two places: a constant, a phrase, a status test, a copy of a test helper. Search before you accept a new one.
- A second shape for a thing that already has a type, or a type that only translates another.
- A name that hides its unit or says the wrong thing: `length` for a count of characters, a helper named for one thing that returns another.

## Messages and claims (angle B)

- An error message with the wrong advice for its case, advice that cannot work, or no advice at all.
- A message or a comment that promises more than the code does.
- A claim in a commit message or the pull request body that is wrong: "no caller yet" for something that has one, "no test removed" when one was.

## Order and ties (angle A)

- A winner picked by input order or by the alphabet when one key comes with two values. Reverse the input and compare the outputs. Then give two values of the same class and reverse again.

## Tests (angle C)

- A tie-break or a rank that no test exercises: the tests never pair two values of the same class, so dropping the last part of the sort key fails nothing.
- A test that repeats what the compiler or the type checker guarantees.
- A random test that checks properties only and has no model of the output, or whose generator never puts a value at the position that matters. Break the code and see whether it fails.
- A random test whose generator never draws some values of a closed set, or gives every item the same ID, so that a branch of its model never runs.
- An acceptance criterion that no test guards. Change the code so that the criterion no longer holds, and run the tests of that code: one of them must fail.
- A class of bug with no listed mutation. A mutation the author listed whose test looks as if it could not fail that way: run that one, and report it if the test passes.

## Storage and deployment (angle C)

- A change that is safe only with one process, or only on one of the databases the project supports: a whole-row write with no condition on the current state, a count and an insert without a lock, a query with no explicit order, a timestamp with more precision than the store keeps, a reference stored as text and not as an ID.

## Documentation (angle B)

Where the project keeps documentation, read `../shared/documentation.md`, seen from this file's folder. It says when a page must change and what a page holds.

- A documentation page in the repository that the diff makes false, or something a reader can now observe that no page states. Search the documentation for each public name the diff adds, renames or removes.
- A sentence the diff adds to a page that the page should not hold: its reader cannot observe it or would not act on it. Read the lines the diff adds to the documentation, and name for each such sentence the home it should have: a comment at the code or a test.
- A page that promises more than the code does, in a sentence the diff added. The smallest fix says less.
