---
name: review-diff
description: Gets an independent review of the current branch's diff from readers who do not know your reasoning, then applies what they find. Three reviewers, one angle each, then up to three more rounds, each of which checks the fixes of the round before. Invoke it by hand before a pull request is opened, or to review any branch.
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
- **B. Rules and names.** The project's instructions for code and tests, rule by rule, and the shared code conventions that `reviewer.md` names, apart from a rule that the project contradicts. Names, where each new file and each new function lives (go through them one by one, and look at what each caller passes), one home per rule, closed sets checked on the way in and not passed on as free text, text forms that do not read back, public items with no caller, errors that tell what to do. Claims in commit messages and comments, and every place the diff departs from the issue's text. The lines the diff adds to documentation: would the page's reader act on each?
- **C. Tests and storage fit.** Can each test fail? Break the code and see, with your own mutations for every branch, sort key and tie-break the diff adds. The author has run the mutations they listed, so do not run those again. Read the list for a class of bug it leaves out, and run a listed mutation only when the test it names looks as if it could not fail that way. Does each random test's generator draw every value of the closed sets it uses? Only when the diff touches storage, a wire format or a migration: is anything saved that cannot be loaded back, and does it work on every database and platform the project supports, with several processes at once, and with the previous release still running? Otherwise say that part does not apply.

If your tool has no subagents, do the three passes yourself, one after another, each the way `reviewer.md` says. A later round is then one more pass of your own, on the fixes, for the three things that "In a later round" of `reviewer.md` names. Write each pass's findings into a list before you fix anything, and read the diff fresh each time. The reader still knows your reasoning, so say in the pull request body that the review was done by the author alone.

## What comes back

Each reviewer returns a list. Every finding has a severity, a file and line, a failing example with the probe that shows it (test code or a command, so that you can run it again), and the smallest fix. `reviewer.md` says what each severity means. Do not lower one because another layer would stop the input, and do not close a blocker about an acceptance criterion with a comment. If you disagree with it, the pull request says it is part of the issue, not that it closes it, and your final reply says why. A finding without a probe is a guess: ask for the probe or drop it.

## What you do with it

The review runs in rounds, four at most. The first round is the reviewers above, on the whole diff. Each later round is one reviewer that checks the fixes of the round before it, and nothing else ("Later rounds" below). The review is over when a round leaves you no code to fix.

Text means comments and documentation pages here. A line of code, a test, a message the program prints, a comment that a tool reads, and a text file that a program or an agent reads are code.

What you fix depends on the round:

- **Rounds 1 and 2:** every blocker and should-fix.
- **Round 3:** every blocker. A should-fix only if its fix changes nothing but text. Every other finding goes to the owner (point 6).
- **Round 4:** nothing. It runs only when the fixes of the third round changed code, and it says whether they hold. Everything it finds goes to the owner.

1. Decide first which problems of point 7 you fix in this round: they count as its fixes. If the round then leaves nothing that you fix, the review is over: go to point 5. Otherwise fix it, apart from the task's commits: one commit for the code fixes of the round, not one for each finding, and one for the documentation fixes if there are any. A finding about behaviour gets a test, made from the reviewer's probe. A documentation sentence of yours that promises more than the code does is fixed by saying less, not by adding the exception to the page, unless its reader meets the exception in normal use.
2. Before the fixes are committed, the checks that the project's hook does not run pass, and whoever wrote a fix reads each comment, message and documentation line it adds or changes against the code. Each says what the code does, and no more. Most of what a later round finds is such a line.
3. Run the reviewers' probes again on the fixes, once, before you commit them. A probe that still fails gets one more fix, in the same commit. If it fails after that, stop fixing that finding, in this round and in later ones: take the failed fix out, and say in the pull request body and in your final reply that the finding is open. Then go on to point 4.
4. If the fixes changed only text, the review is over: they cannot break the code. Go to point 5. If they changed code, start the next round, as "Later rounds" says, and go back to point 1 with what it found.
5. A blocker about an acceptance criterion that is still open when the review is over means the pull request is part of the issue, not that it closes it.
6. Findings you did not apply go into the pull request body under "How it was verified" and into your final reply, with the reason, one line each: nits, findings you disagree with, findings your fix did not close, the should-fix findings of the third round that needed a change to the code, and everything the fourth round found. Do not drop one silently.
7. Problems the reviewers list as not caused by this diff are yours to sort. Fix one here only if it is in the files the task touches and small next to the task, and only in the first or the second round, in a commit of its own. Otherwise propose it as a follow-up in your final reply, or name it there under "also noticed". Do not open issues for them.
8. Check the author's mutation list against what the reviewers found. A mutation a reviewer says survives means the test cannot fail. It is a should-fix, and the round decides what you do with it, as for any other.

Every fix to the code is checked by the round after it, and there is no fifth round. Whatever is still open goes to the owner, not into another round.

## Later rounds

A later round does not review the change afresh. It checks that the fixes of the round before it hold. Start one reviewer, on the same model as the first round. Its prompt has exactly these:

1. As its first line: `Read <absolute path of this folder>/reviewer.md before anything else.`
2. That this is a later round, and the diff command for the fixes only: `git diff <commit before these fixes>..HEAD`.
3. Where the issue is, if there is one, and the intent: the acceptance criteria.
4. The findings that these fixes answer, as the reviewers wrote them, each with its probe. For a problem of point 7 that you fixed, a line on what it was.

Do not say how you fixed a finding, and do not say that you think it is closed.

## Keep

The reviewers' reports are evidence. Summarize them in the pull request's "How it was verified" part: how many rounds ran, what each found, what you applied, and what is still open. Do not paste them whole.
