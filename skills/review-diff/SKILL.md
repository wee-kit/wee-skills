---
name: review-diff
description: Gets an independent review of the current branch's diff from readers who do not know your reasoning, then applies what they find. Three reviewers, one angle each, then up to three more rounds, each of which checks the fixes of the round before. Invoke it by hand before a pull request is opened, or to review any branch.
disable-model-invocation: true
---

# Review the diff

The author cannot see their own blind spots. A review counts only when the reader did not see your reasoning. So a reviewer gets the prompt below and nothing else: not what you think is right, and not what you already checked, apart from the list of mutations.

Read `../shared/ground-rules.md` and `../shared/tools.md`, seen from this file's folder, if you have not yet.

## Before you start anyone

- Fetch the base branch from the remote. Reviewers compare against the remote's copy: a local base branch can be behind, and then the diff shows work that is already merged.
- Copy the acceptance criteria, word for word. They are the intent that the diff is judged against. If there is no issue, use the user's request, word for word.

## The first round

| The change | Reviewers |
|---|---|
| Only text | One, with angle B |
| A code change of a few lines | One, with the angle for a change of a few lines |
| Anything else | Three in parallel, with angles A, B and C |

`angles.md` in this folder says what each angle covers: the reviewers read it, and you need it only where you review yourself. Each prompt is this, filled in, and nothing more:

```
Read <absolute path of this folder>/reviewer.md before anything else.
Diff: git diff <remote>/<base branch>...HEAD
Issue: <where it is, or "none">
Intent: <the acceptance criteria, word for word>
Angle: <A, B, C, or "a change of a few lines">
Checklists: <absolute path of this folder>/checklist.md <and the project's own, if it has one>
The author's mutations: <what was broken and which tests failed: a break for the new tests,
and none for the acceptance criteria. Or "none".>
```

## What comes back

Each reviewer returns findings, each with a severity, a file and line, its evidence and the smallest fix, as `reviewer.md` in this folder lays out.

- **A finding about behaviour without a probe is a guess.** Ask the reviewer for the probe. If none comes, do not apply the finding: it is one of those you did not apply.
- **A probe that a reviewer could not run or finish** shows nothing. Do not start the reviewer again for it. If it was the only evidence that an acceptance criterion is met, or that a fix closed its finding, run it yourself. If you cannot either, the criterion is not shown to be met, or the finding is still open.
- **Do not lower a severity** because another layer would stop the input, and do not close a blocker about an acceptance criterion with a comment.
- **You may leave a blocker or a should-fix unapplied only when you can show that it is wrong:** with a run of your own that contradicts it, or with what its fix would break: a rule of the project, an acceptance criterion, or what the user asked for in their own words. That you would have written it another way, or that the input is unlikely, shows nothing: fix the finding.

## The rounds

Every fix to the code is checked by the round after it. The review is over when a round leaves you no code to fix, and after the fourth round at the latest.

| Round | Who reviews | What you fix |
|---|---|---|
| 1 | The reviewers above, on the whole diff | Every blocker and should-fix |
| 2 | One reviewer, on the fixes of round 1 | Every blocker and should-fix |
| 3 | One reviewer, on the fixes of round 2 | Every blocker. A should-fix only if its fix changes nothing but text |
| 4 | One reviewer, on the fixes of round 3 | Nothing. Where it shows that a fix of round 3 broke something, take that fix out again, in a commit of its own: its blocker is open |

A finding that you showed to be wrong is left out in every round. What you do not fix goes to the owner, not into another round.

Each round goes in this order:

1. **Sort what came back.**
   - A mutation of the author's list that a reviewer says survives is a should-fix: its test cannot fail, or no test guards the criterion it breaks.
   - A problem that this diff did not cause is yours to sort. Fix it only in round 1 or 2, only as a change of a few lines in a commit of its own, and only inside a guard: step 6 of `../work-on-issue/SKILL.md` when you run this file from there, and otherwise the files that the diff changes. It then counts as a fix of the round. Otherwise it is a follow-up in your reply where it is worth an issue of its own, and left out where it is not.
   - A criterion that the reviewer of a change of a few lines names as not touched is not shown to be met. Where the diff is the whole change, it must hold without the diff: show that with a run of your own, or treat the criterion as a blocker. Where the diff is one round on top of finished work, the criterion was judged with that work.
2. **Fix.** One commit for the code fixes of the round, apart from the task's commits, and one for the fixes to documentation pages, which you write yourself. A finding about behaviour gets a test, made from the reviewer's probe. A sentence of a documentation page that promises more than the code does is fixed as `../shared/documentation.md` says.
3. **Check the fixes before they are committed.** Whoever writes the fixes does this, you or an implementer, whose brief carries the findings with their probes.
   - The checks that the fixes can affect and that the project's hook does not run pass, as "Before a push" in `../open-pr/SKILL.md` says.
   - Each comment, message and documentation line that a fix adds or changes is read against the code. It says what the code does, and no more. Most of what a later round finds is such a line.
   - Each reviewer's probe runs again on the fixes, once. A probe that still fails gets one more fix, in the same commit. If it fails after that, stop fixing that finding, in this round and in later ones: undo the fix and its test, and the finding is open.
4. **Go on or end.** If the fixes changed code, start the next round. If they changed only text, the review is over: they cannot break the code. Fixes that only reword prose count as text here, also where the prose is code because a program passes it on or an agent reads it: you read each new sentence against what it must agree with.

A later round does not review the change afresh. Its prompt is this, and nothing more. Do not say how you fixed a finding, or that you think it is closed:

```
Read <absolute path of this folder>/reviewer.md before anything else.
This is a later round.
Diff: git diff <commit before these fixes>..HEAD
Issue: <where it is, or "none">
Intent: <the acceptance criteria, word for word>
Findings that these fixes answer: <each as the reviewer wrote it, with its probe. For a problem
that this diff did not cause and that you fixed, a line on what it was.>
The fixer's mutations: <what was broken for the tests that the fixes added, and which tests
failed, or "none">
```

## When the review is over

The pull request body and your reply say what is still open. Do not drop one of these silently:

- **An open blocker about an acceptance criterion:** the pull request is part of the issue, and does not close it. The same holds for such a blocker that you showed to be wrong, and for a criterion that nothing shows to be met: the owner decides, and your reply says why.
- **Each finding that you did not apply,** with the reason, one line each, in the pull request under "How it was verified": nits, findings that you showed to be wrong, with what you showed, findings that your fix did not close, findings about behaviour that came without a probe, the should-fix findings of round 3 that needed a change to the code, and everything that round 4 found. All of them apart from the nits are also in your reply.
- **Each probe that a reviewer could not run or finish,** with the command, what stopped it, and what is not shown without it.
- **A commit of fixes that no reviewer read,** such as the one that takes a fix out after round 4.

"How it was verified" sums the review up: how many rounds ran, what each found and what you applied. Do not paste the reports.

## Without subagents

Do the passes yourself, one after another, each the way `reviewer.md` and `angles.md` in this folder say: the three angles, or the one for a change of a few lines. A later round is one more pass of your own, on the fixes. Write each pass's findings into a list before you fix anything, and read the diff fresh each time. The reader still knows your reasoning, so the pull request says that the review was done by the author alone.
