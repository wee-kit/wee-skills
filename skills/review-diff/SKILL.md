---
name: review-diff
description: Gets an independent review of the current branch's diff from readers who do not know your reasoning, then applies what they find. Three reviewers, one angle each, then up to two more rounds on the fixes. Invoke it by hand before a pull request is opened, after a fix round, or to review any branch.
disable-model-invocation: true
---

# Review the diff

The author cannot see their own blind spots. A review counts only when the reader did not see your reasoning. Give each reviewer the things listed below and nothing else. Do not tell them what you think is right or what you already checked.

Words used here: **the base branch** is the branch the pull request will target. **Acceptance criteria** are the issue's lines that say when it is done. **The checks** are the project's format, lint and test commands.

## Before you start anyone

- Fetch the base branch from the remote. Reviewers compare against the remote's copy: a local base branch can be behind, and then the diff shows work that is already merged.
- Copy the acceptance criteria, word for word. They are the intent the diff is judged against. They are the issue's words, not your reasoning. If there is no issue, use the user's request, word for word.

## Reviewers

Start three subagents in parallel, each with one angle. A change with no code (docs, configuration) gets one reviewer with angle B. If your tool can limit a subagent to read-only tools, do so.

Reviewers run on your own model and at your own effort, where the tool lets you set them. One exception: if you run on a frontier-class model (Fable, Astra or an equivalent), they run one tier lower, on a higher-tier model (Opus, Sol or an equivalent). No reviewer runs on a frontier-class model unless the user said so. If the tool does not let you choose a model, leave the choice to the tool.

Each prompt has exactly these:

1. As its first line: `Read <absolute path of this folder>/reviewer.md before anything else.`
2. The diff command: `git diff <remote>/<base branch>...HEAD`.
3. Where the issue is, if there is one.
4. The intent: the acceptance criteria.
5. The angle (below).
6. The checklist: `<absolute path of this folder>/checklist.md`, and the project's own reviewer checklist if it has one.
7. The author's list of mutations (what was broken, which test failed), or that there is none. It is the one thing you say about what was already checked.

Angles:

- **A. Break the intent.** Try to make the change fail each acceptance criterion, with real inputs run against the real code: an input the change should refuse and accepts, the same data in another order giving another output, a case the issue names that the diff does not cover. Then the edges of what the diff handles: empty, huge, listed twice, the item itself, an item that belongs to someone else, and for text LF and CRLF, a byte-order mark and control characters. A round trip of everything that is saved: save it, load it, compare.
- **B. Rules and names.** The project's instructions for code and tests, rule by rule. Names, where each new file and each new function lives (go through them one by one, and look at what each caller passes), one home per rule, closed sets as types and not free text, text forms that do not read back, public items with no caller, errors that tell what to do. Claims in commit messages and comments, and every place the diff departs from the issue's text. The lines the diff adds to documentation: would the page's reader act on each?
- **C. Tests and storage fit.** Can each test fail? Break the code and see, with your own mutations for every branch, sort key and tie-break the diff adds. The author has run the mutations they listed, so do not run those again. Read the list for a class of bug it leaves out, and run a listed mutation only when the test it names looks as if it could not fail that way. Does each random test's generator draw every value of the closed sets it uses? Only when the diff touches storage, a wire format or a migration: is anything saved that cannot be loaded back, and does it work on every database and platform the project supports, with several processes at once, and with the previous release still running? Otherwise say that part does not apply.

If your tool has no subagents, do the three passes yourself, one after another, each the way `reviewer.md` says. A later round is then one more pass of your own, on the fixes. Write each pass's findings into a list before you fix anything, and read the diff fresh each time. The reader still knows your reasoning, so say in the pull request body that the review was done by the author alone.

## What comes back

Each reviewer returns a list. Every finding has a severity, a file and line, a failing example with the probe that shows it (test code or a command, so that you can run it again), and the smallest fix. `reviewer.md` says what each severity means. Do not lower one because another layer would stop the input, and do not close a blocker about an acceptance criterion with a comment. If you disagree with it, the pull request says it is part of the issue, not that it closes it, and your final reply says why. A finding without a probe is a guess: ask for the probe or drop it.

## What you do with it

The review runs in rounds, three at most. The first round is the reviewers above, on the whole diff. Each later round is one reviewer, on the fixes of the round before it. So the fixes of the first and the second round are each reviewed by the round after them. The fixes of the third round are not reviewed, because there is no fourth round. A round whose fixes changed only comments and documentation pages is the last: point 3 says what you do with them.

In every round you fix every blocker and should-fix. What comes after the fix depends on the round:

- **Rounds 1 and 2:** the next round reviews the fixes, unless they changed only comments and documentation pages (point 3).
- **Round 3:** no round reviews them. Fix each finding with the smallest change that closes it, and run the reviewer's probes again (point 2). Then say in the pull request body and in your final reply that the fixes of the third round were not reviewed, with their commits.

1. If the round found nothing that you fix, the review is over: go to point 4. Otherwise fix it, apart from the task's commits: one commit for the code fixes of the round, not one for each finding, and one for the documentation fixes if there are any. A finding about behaviour gets a test, made from the reviewer's probe. A documentation sentence of yours that promises more than the code does is fixed by saying less, not by adding the exception to the page, unless its reader meets the exception in normal use.
2. Run the reviewers' probes again on the fix commit, once. Run the probes and the tests the fixes can break, not all the checks. A probe that still fails gets one more fix, in a commit of its own. If it fails after that, stop fixing that finding: it stays open, and you say so in the pull request body and in your final reply. Then go on to point 3.
3. After the third round, start no round: go to point 4. After the first and the second, if everything committed since this round's review changed only comments and documentation pages, do not start a round for it: it cannot break the code. Read each changed line once more against its finding, and go to point 4. A line of code, a test, a message the program prints, a comment that a tool reads, and a text file that a program or an agent reads are none of these. If the commits changed any of those, start the next round. Run one reviewer on the fixes only (`git diff <commit before these fixes>..HEAD`), with the angle that had the most findings in the first round. It looks for what the fixes broke, and whether their own tests can fail. Then go back to point 1 with what it found.
4. A blocker about an acceptance criterion that is still open when the review is over means the pull request is part of the issue, not that it closes it.
5. Findings you did not apply go into the pull request body under "How it was verified" and into your final reply, with the reason, one line each: nits, findings you disagree with, and findings your fix did not close. Do not drop one silently.
6. Problems the reviewers list as not caused by this diff are yours to sort. Fix one here only if it is in the files the task touches and small next to the task, and only in the first or the second round, in a commit of its own. Otherwise propose it as a follow-up in your final reply, or name it there under "also noticed". Do not open issues for them.
7. Check the author's mutation list against what the reviewers found. A mutation a reviewer says survives means the test cannot fail: fix the test with that round's fixes (point 1).

There is no fourth round. No reviewer reads the fixes of the third round, and the pull request says so. Whatever is still open goes to the owner, not into another round.

## Keep

The reviewers' reports are evidence. Summarize them in the pull request's "How it was verified" part: how many rounds ran, what each found, what you applied, what is still open, and the commits of the third round's fixes, if there are any, as not reviewed. Do not paste them whole.
