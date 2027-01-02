---
name: review-diff
description: Gets an independent review of the current branch's diff from readers who do not know your reasoning, then applies what they find. Three reviewers, one angle each, then up to three more rounds, each of which checks the fixes of the round before. Invoke it by hand before a pull request is opened, or to review any branch.
disable-model-invocation: true
---

# Review the diff

The author cannot see their own blind spots. A review counts only when the reader did not see your reasoning. Give each reviewer the things listed below and nothing else. Do not tell them what you think is right or what you already checked.

Words used here: **the base branch** is the branch the pull request will target. **Acceptance criteria** are the issue's lines that say when it is done. **The checks** are the project's format, lint and test commands. **Text** is comments and documentation pages. A line of code, a test, a message the program prints, a comment that a tool reads, and a text file that a program or an agent reads, such as configuration or a prompt, are **code**. **A change of a few lines** adds or changes at most 10 lines of code, tests not counted, and adds no file, no type and no public function.

## Before you start anyone

- Fetch the base branch from the remote. Reviewers compare against the remote's copy: a local base branch can be behind, and then the diff shows work that is already merged.
- Copy the acceptance criteria, word for word. They are the intent the diff is judged against. They are the issue's words, not your reasoning. If there is no issue, use the user's request, word for word.

## Reviewers

Start three subagents in parallel, each with one angle. Two kinds of change get one reviewer:

- A change that is only text: angle B.
- A code change of a few lines: the angle for a change of a few lines, the last one under "Angles" below.

If your tool can limit a subagent to read-only tools, do so.

Reviewers run on your own model and at your own effort, where the tool lets you set them. One exception: if you run on a frontier-class model (Fable, Astra or an equivalent), they run one tier lower, on a higher-tier model (Opus, Sol or an equivalent). No reviewer runs on a frontier-class model unless the user said so. If the tool does not let you choose a model, leave the choice to the tool.

Each prompt has exactly these:

1. As its first line: `Read <absolute path of this folder>/reviewer.md before anything else.`
2. The diff command: `git diff <remote>/<base branch>...HEAD`.
3. Where the issue is, if there is one.
4. The intent: the acceptance criteria.
5. The angle (below): A, B or C, or the one for a change of a few lines.
6. The checklist: `<absolute path of this folder>/checklist.md`, and the project's own reviewer checklist if it has one.
7. The author's list of mutations (what was broken and which tests failed), or that there is none. It holds one break for the new tests and none for the acceptance criteria: those are angle C's. It is the one thing you say about what was already checked.

Angles:

- **A. Break the intent.** Try to make the change fail each acceptance criterion, with real inputs run against the real code: an input the change should refuse and accepts, the same data in another order giving another output, a case the issue names that the diff does not cover. Then the edges of what the diff handles: empty, huge, listed twice, the item itself, an item that belongs to someone else, and for text LF and CRLF, a byte-order mark and control characters. A round trip of everything that is saved: save it, load it, compare. Your sections of the checklist: "Values and text", "Rules the code enforces", "Order and ties".
- **B. Rules and names.** The project's instructions for code and tests, rule by rule, and the shared code conventions that `reviewer.md` names, apart from a rule that the project contradicts. Names, where each new file and each new function lives (go through them one by one, and look at what each caller passes), one home per rule, closed sets checked on the way in and not passed on as free text, text forms that do not read back, public items with no caller, errors that tell what to do. Claims in commit messages and comments, and every place the diff departs from the issue's text. The lines the diff adds to documentation: would the page's reader act on each? Your sections of the checklist: "Rules and names", "Messages and claims", "Documentation".
- **C. Tests and storage fit.** Can each test fail? Break the code and see, with your own mutations for every branch, sort key and tie-break the diff adds, and for each class of bug that the author's list leaves out. Then each acceptance criterion that a change to the code can break: break it, and see whether a test fails. Nobody did this before you: the author's list has a break for each new test and none for a criterion. `reviewer.md` says when a listed mutation is run again. Does each random test's generator draw every value of the closed sets it uses? Only when the diff touches storage, a wire format or a migration: is anything saved that cannot be loaded back, and does it work on every database and platform the project supports, with several processes at once, and with the previous release still running? Otherwise say that part does not apply. Your sections of the checklist: "Tests", "Storage and deployment".
- **A change of a few lines** has one angle, cut down to what the diff changes. For each thing the diff changes in what the code does when it runs: an input that shows the change and one at its edge, run against the real code, one run through each caller that the change can affect, and one mutation of it, to see a test fail. For each line the diff adds or changes: the project's rules and the shared conventions that `reviewer.md` names, its name and its place, and what the comments and the commit message claim. Only when the diff touches storage, a wire format or a migration: is anything saved that cannot be loaded back, and does it work on every database and platform the project supports, with several processes at once, and with the previous release still running? Probe what the diff changes and what calls it, and nothing else. Use only the lines of the checklists that the diff gives something to work on, and name in a line the kinds of check you left out. Where the diff changes nothing that the code does when it runs, such as a change that only makes the linter pass, the check that it was made for is the probe: run it on the base branch and on the diff. Then say whether any test now checks less than it did.

If your tool has no subagents, do the three passes yourself, one after another, or the one pass of a change of a few lines, each the way `reviewer.md` says. A later round is then one more pass of your own, on the fixes, for the three things that "In a later round" of `reviewer.md` names. Write each pass's findings into a list before you fix anything, and read the diff fresh each time. The reader still knows your reasoning, so say in the pull request body that the review was done by the author alone.

## What comes back

Each reviewer returns a list. Every finding has a severity, a file and line, its evidence and the smallest fix. `reviewer.md` says what each severity means, and what the evidence of each kind of finding is.

For a finding about behaviour, the evidence is a failing example with the probe that shows it: test code or a command, so that you can run it again. Without a probe it is a guess. Ask the reviewer for the probe, if your tool lets you continue a subagent. If it does not, do not apply the finding, and list it with those you did not apply.

A reviewer also lists each probe that it could not run or could not finish inside a time limit, with the command and what stopped it. What such a probe would have shown is not checked. Do not start the reviewer again for it. If it was the only evidence that an acceptance criterion is met, or that a fix closed its finding, run it yourself. If you cannot either, the criterion is not shown to be met, or the finding is still open: the pull request says so, and does not say that it closes the issue on a criterion that nothing shows. Name each such probe in the pull request, as "When the review is over" says.

Do not lower a severity because another layer would stop the input, and do not close a blocker about an acceptance criterion with a comment.

You may leave a blocker or a should-fix unapplied because you disagree with it only when you can show that it is wrong: with a run of your own that contradicts it, or with what its fix would break: a rule of the project, an acceptance criterion, or what the user asked for in their own words. That you would have written it another way, or that the input is unlikely, shows nothing: fix the finding. A finding that you showed to be wrong goes to the owner with what you showed. If it is a blocker about an acceptance criterion, the pull request still says that it is part of the issue, not that it closes it, and your final reply says why.

## What you do with it

The review runs in rounds, four at most. The first round is the reviewers above, on the whole diff. Each later round is one reviewer that checks the fixes of the round before it, and nothing else ("Later rounds" below). The review is over when a round leaves you no code to fix.

What you fix depends on the round. A finding that you showed to be wrong, as "What comes back" says, is left out in every round:

- **Rounds 1 and 2:** every blocker and should-fix.
- **Round 3:** every blocker. A should-fix only if its fix changes nothing but text. Every other finding goes to the owner.
- **Round 4:** nothing. It runs only when the fixes of the third round changed code, and it says whether they hold. Everything it finds goes to the owner. One thing you still do: where it shows that a fix of the third round broke something, take that fix out again, in a commit of its own, and say that its blocker is open.

Each round goes in this order:

1. **Sort what came back.**
   - Check the author's mutation list against what the reviewers found. A mutation that a reviewer says survives means the test cannot fail, or that no test guards the acceptance criterion it breaks. It is a should-fix, and the round decides what you do with it, as for any other.
   - Problems the reviewers list as not caused by this diff are yours to sort. Fix one here only in the first or the second round, only if its fix is a change of a few lines, in a commit of its own, and only inside a guard: the next round checks the fix and does not review it afresh. If you run this file from `work-on-issue`, the guard is step 6 of `../work-on-issue/SKILL.md`, with its boundary and its budget. If you run it alone, the problem is in the files the diff changes. Otherwise propose it as a follow-up in your final reply where it is worth an issue of its own, and leave it out where it is not. Do not open issues for them. The ones you fix here count as fixes of the round.
   - An acceptance criterion that the reviewer of a change of a few lines names as not touched is not shown to be met. Where the diff is the whole change, it must hold without the diff: show that with a run of your own, or treat the criterion as a blocker. Where the diff is one round on top of finished work, the criterion was judged with that work.
   - If the round then leaves nothing that you fix, the review is over: go to "When the review is over".
2. **Fix.** Keep the fixes apart from the task's commits: one commit for the code fixes of the round, not one for each finding, and one for the fixes to documentation pages if there are any. You write those yourself: a page is not an implementer's. A finding about behaviour gets a test, made from the reviewer's probe. A documentation sentence of yours that promises more than the code does is fixed by saying less, as `../shared/documentation.md` says.
3. **Check the fixes before they are committed.** Whoever writes the fixes does this, you or an implementer. An implementer makes the commit itself, so its brief carries the findings with their probes and asks for all three:
   - Run the checks that the fixes can affect and that the project's hook does not run. "Before a push" in `../open-pr/SKILL.md` says which checks a commit can affect. They must pass.
   - Each comment and message that a fix adds or changes is read against the code. You do the same for each line of a documentation page that you changed. Each says what the code does, and no more. Most of what a later round finds is such a line.
   - The reviewers' probes run again on the fixes, once. A probe that still fails gets one more fix, in the same commit. If it fails after that, stop fixing that finding, in this round and in later ones: undo the failed fix and its test, so that neither is in the commit or in the working tree, and the finding is open.
4. **Go on or end.** If the fixes changed only text, the review is over: they cannot break the code. Fixes that only reword prose count as text here, also where the prose is code by "Words used here" because a program passes it on or an agent reads it: you read each new sentence against what it must agree with, as point 3 says. If they changed code, start the next round, as "Later rounds" says, and go back to point 1 with what it found.

Every fix to the code is checked by the round after it, and there is no fifth round. Whatever is still open goes to the owner, not into another round.

## When the review is over

- A blocker about an acceptance criterion that is still open means the pull request is part of the issue, not that it closes it.
- Findings you did not apply go into the pull request body under "How it was verified", with the reason, one line each, and all of them apart from the nits also into your final reply: nits, findings that you showed to be wrong, with what you showed, findings your fix did not close, findings about behaviour that came without a probe, the should-fix findings of the third round that needed a change to the code, and everything the fourth round found. Do not drop one silently.
- Each probe that a reviewer could not run or could not finish goes there too, with the command and what stopped it, and what is not shown without it.
- A fix that you took out after the fourth round leaves a commit that no reviewer read. Name it there too.
- The reviewers' reports are evidence. "How it was verified" sums them up: how many rounds ran, what each found and what you applied. Do not paste them whole.

## Later rounds

A later round does not review the change afresh. It checks that the fixes of the round before it hold. Start one reviewer, on the same model as the first round. Its prompt has exactly these:

1. As its first line: `Read <absolute path of this folder>/reviewer.md before anything else.`
2. That this is a later round, and the diff command for the fixes only: `git diff <commit before these fixes>..HEAD`.
3. Where the issue is, if there is one, and the intent: the acceptance criteria.
4. The findings that these fixes answer, as the reviewers wrote them, each with its probe. For a problem that this diff did not cause and that you fixed, a line on what it was.
5. The list of breaks that whoever wrote the fixes made for the tests they added: what was broken and which tests failed. Or that there is none.

Do not say how you fixed a finding, and do not say that you think it is closed. The list of breaks is the one thing you say about what was already checked.
