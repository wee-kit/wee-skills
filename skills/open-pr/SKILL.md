---
name: open-pr
description: Writes the pull request description so a reviewer knows where to look, pushes the branch, opens the pull request and ends with a handoff reply. Invoke it by hand when the work on a branch is done and checked.
disable-model-invocation: true
---

# Open the pull request

The reviewer has not followed your work, and may read every source line but not the tests. The description tells them where to look.

Words used here: **the host** is where the repository and its pull requests live. **The base branch** is the branch the pull request targets. **Acceptance criteria** are the issue's lines that say when it is done. **The checks** are the project's format, lint and test commands.

## 1. Before you start

- An independent review has run (`../review-diff/SKILL.md`, seen from this file's folder), or the user said to skip it.
- `git branch --show-current` does not print the base branch. If it does, stop and move the commits to a branch.
- The checks pass on the last commit.

## 2. The description

Use the project's pull request template if it has one. Read it now; do not write it from memory. If the project has none, use `pull-request-template.md` in this folder.

Write the body to a file outside the repository, with every section of the template, in its order. Hand it to the host's tool as a file, never as a quoted argument: backticks, `$` and line breaks break shell quoting.

Before you write, search for the callers of everything the diff changes. Then "Why" can name every behaviour that differs from the base branch, and "How it was verified" can say in one line what else uses the changed code.

Write the description for a person who has not read the code: plain words, with a link where the reader should look. Then:

- End each line of "Where to spend your review" with a link to that place in the diff, with the name as the link text, if the host can link into a diff. `github.md` in this folder has the recipe for GitHub.
- Delete every placeholder comment, and every heading with nothing under it.
- Say that the pull request closes the issue only when every acceptance criterion is met. Otherwise say it is part of the issue.
- Under "How it was verified" give the commands with their results, the list of mutations (what you broke, which test failed), one line on what the independent review found and what you applied, and every finding you skipped, with the reason.
- "Beyond the issue" lists each problem you fixed that the issue did not name, with its commit. Follow-ups you propose and things you only noticed do not go in the body. They go in your final reply (step 4).
- The full account of each decision goes in your final reply (step 4).

The title follows the project's convention. If it has none, use `type(scope): subject`.

## 3. Push and open

Push the branch and open the pull request against the base branch, with the body file. If the issue has a milestone, set it on the pull request. `github.md` has the commands for GitHub.

## 4. The final reply

End with a reply to whoever started the session, headed `Handoff`, with these short lists:

- **Done.** What now works, each with its evidence (a test name, or a command and its result), and the pull request's address.
- **Decided.** Each decision you took: the question, what you chose, the alternative, why, and what it costs if you are wrong. Mark the product questions. Say where each is recorded and which commit to revert to undo it. A recorded decision you think should change goes here too: you did not change it.
- **Beyond the issue.** Each problem you fixed that the issue did not name: what it was, why it is a problem, and its commit.
- **Proposed follow-ups.** Each follow-up you would open, not opened: a title, why it matters, why it is not in this pull request, what you would do about it, and what that costs or risks. The owner decides which become issues.
- **Also noticed.** What you saw and neither fixed nor propose, one line each.
- **Left.** Each note you left on another issue, and each review finding you skipped, with the reason.

The reply is for the person in front of you. Everything a later session needs is already in the repository, the issues or the pull request body. Then stop. Do not merge, do not turn on auto-merge, and do not wait for CI.
