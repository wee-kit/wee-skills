---
name: open-pr
description: Writes the pull request description so a reviewer knows where to look, pushes the branch, opens the pull request and ends with a handoff reply. Invoke it by hand to open a pull request for the current branch.
disable-model-invocation: true
---

# Open the pull request

The reviewer has not followed your work, and may read every source line but not the tests. The description tells them how the product changed, and where their attention is worth most. The handoff tells the author what was done and what needs their judgement.

Read `../shared/ground-rules.md` and `../shared/tools.md`, seen from this file's folder, if you have not yet.

## 1. The description

The description follows `pull-request-template.md` in this folder, with every section in its order. Read it now: do not write it from memory. Use it also when the project has a template of its own.

- **Search first** for the callers of everything that the diff changes. Then "What changes" can name every behaviour that differs from the base branch, and "How it was verified" can say what else uses the changed code.
- **Write for a person who has not read the code:** plain words, with a link where the reader should look.
- **"Where to spend your review" names places in the code.** It is not a tour of the diff: put each candidate to the test that the template gives, and leave out what fails it. It asks the reviewer to decide nothing: your decisions are in the handoff.
- **Each of its items starts with a link to the place in the diff,** with the name as the link's text. For GitHub, `diff-link.sh` prints the link's address, as "Links into the diff" in `../shared/github.md` says. On a host that cannot link into a diff, give the file and the name.
- **The pull request closes the issue only when every acceptance criterion is met.** Otherwise it says that it is part of the issue.
- **Follow-ups and the account of each decision are not in the body.** They are in the handoff.
- **If no independent review was run,** "How it was verified" says so.

Then run `check-pr-body.sh` on the body file, as "Helper scripts" in the ground rules says. It finds a placeholder comment that is left, a heading with nothing under it and a section that is missing.

## 2. Push and open

Run the checks as "Before a push" below says. Then push the branch and open the pull request against the base branch. If the issue has a milestone, set it on the pull request. `../shared/github.md` has the commands for GitHub.

If the pull request is for an issue, move the issue to the state that means it waits for review, such as "In review", as `../shared/tracker.md` says. If the tracker has no such state, leave the issue as it is. If it has one and you could not move the issue, it is a "Not done" point of the handoff, with the command that was refused.

## 3. The handoff

End with the handoff, as `handoff-template.md` in this folder lays it out. Read it now: do not write it from memory.

Then stop. Do not wait for CI: a result that comes later reaches a session that watches the pull request. When the user answers, read `../address-feedback/SKILL.md` and follow it.

## Before a push

This holds for every push to the branch, the first one and each later one.

- **Each check has passed by the push,** in every setup: on the last commit, or on an earlier commit of the branch when nothing that the check reads, builds or runs has changed since. Do not run a check again that such a pass covers, whether it passed in a hook or in a run of your own, and do not report a check that you did not run again.
- **What a commit can affect.** A commit that changes only documentation pages needs the checks of the documentation and the tests that read those pages, not the whole test suite. A commit that rewords a text which is built into the program needs the tests of the part that holds the text, once, not in every setup that differs only in the storage. A commit that takes the base branch into yours can affect every check. Where you cannot tell what a check reads, run it.
- **A check stops the push only when the branch makes it fail.** One that cannot run in this session, because a service or a tool is not there, or that fails the same way on the base branch, does not stop it. Show which of the two it is: the command and what it printed, on the branch, and for a failure also on the base branch. The pull request says so under "How it was verified", and the handoff as a "Not done" point. Change no code to get around such a check. Where it sits in a hook, so that nothing can be committed, that work cannot be pushed: "If you cannot finish" in `../work-on-issue/SKILL.md` says what to do.
- **Unfinished work that you push to hand it over** is pushed also when a check fails, as that same part says.
