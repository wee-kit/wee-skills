---
name: open-pr
description: Writes the pull request description so a reviewer knows where to look, pushes the branch, opens the pull request and ends with a handoff reply. Invoke it by hand to open a pull request for the current branch.
disable-model-invocation: true
---

# Open the pull request

The reviewer has not followed your work, and may read every source line but not the tests. Their attention is the scarcest thing in the whole flow. The description tells them how the product changed, and where that attention is worth most.

Words used here: **the host** is where the repository and its pull requests live. **The base branch** is the branch the pull request targets. **Acceptance criteria** are the issue's lines that say when it is done.

## 1. The description

The description follows `pull-request-template.md` in this folder, with every section in its order. Use it also when the project has a template of its own. If the project's instructions ask for that one, still use this one, and say so in your final reply. Read it now; do not write it from memory.

If you open the pull request with a shell command, write the body to a file and pass the file, never a quoted argument: the backticks, `$` signs and line breaks of a description break shell quoting. Keep the file outside the repository, so that it is never committed.

Before you write, search for the callers of everything the diff changes. Then "What changes" can name every behaviour that differs from the base branch, and "How it was verified" can say in one line what else uses the changed code.

Write the description for a person who has not read the code: plain words, with a link where the reader should look. Then:

- "Where to spend your review" names places in the code, and is not a tour of the diff. Put each candidate to the test that its placeholder gives, and leave out what fails it: a list that names everything tells the reviewer nothing. It asks the reviewer to decide nothing: your decisions are in the final reply (step 3).
- Start each of its items with a link to that place in the diff, with the name as the link text, if the host can link into a diff. If it cannot, give the file and the name. `../shared/github.md`, seen from this file's folder, has the recipe for GitHub.
- Delete every placeholder comment, and every heading with nothing under it.
- Say that the pull request closes the issue only when every acceptance criterion is met. Otherwise say it is part of the issue.
- "How it was verified" takes everything that its placeholder lists. If no independent review was run, say so.
- Follow-ups you propose, things you only noticed and the full account of each decision do not go in the body. They go in your final reply (step 3).

The title follows the project's convention. If it has none, use `type(scope): subject`.

## 2. Push and open

Run the checks as "Before a push" below says. Then push the branch and open the pull request against the base branch. If the issue has a milestone, set it on the pull request. `../shared/github.md` has the commands for GitHub.

If the pull request is for an issue, move the issue to the state that means it waits for review, such as "In review", as "Moving an issue" in `../shared/tracker.md` says. If the tracker has no such state, leave the issue as it is. If it has one and you could not move the issue to it, say so under "Not done" in the final reply, with the command that was refused.

## 3. The final reply

End with a reply to whoever started the session, headed `Handoff`. A person reads it from the top and may stop early. So what needs their attention comes first, and what they expect comes last.

Start with one line: the pull request's address, and whether it closes the issue or is only part of it.

Then these lists, in this order. Leave out a list that has nothing in it. Inside a list, the line that matters most comes first.

1. **Not done.** Each acceptance criterion that is not met, each check that fails or could not run, and each review finding you did not apply, with the reason. Each probe that a reviewer could not run or could not finish, with what is not shown without it. Each commit of fixes to the code that no reviewer read, such as the commit that takes out a fix of the third review round after the fourth. Also the issue's state, if you could not move it.
2. **Decided.** Each decision you took, product questions first: the question, what you chose, the alternative, and what it costs if you are wrong. Then explain it, in two to four full sentences: what in the work raised the question, and why you chose this over the alternative. The reader has not followed your work and does not know the code, so a title with a few labelled fragments is not enough. They should be able to agree or disagree without asking you anything. Say where each is recorded and how to undo it: the commit to revert where the decision has a commit of its own, otherwise the lines to change. A recorded decision you think should change goes here too: you did not change it.
3. **Proposed follow-ups.** Each follow-up you would open, not opened, and that no open issue already covers (search the tracker first; one that an issue covers goes under "Also noticed", with a link to the issue): a title, why it matters, why it is not in this pull request, what you would do about it, and what that costs or risks. The owner decides which become issues. Also each note you left on another issue.
4. **Beyond the issue.** Each problem you fixed that the issue did not name: what it was, why it is a problem, and its commit.
5. **Outdated docs elsewhere.** Each documentation page outside the repository that the change made outdated: where it is, what on it is no longer true, and what it should say. You did not change them.
6. **Also noticed.** What you saw and neither fixed nor propose, one line each.
7. **Done.** What now works, each with its evidence: a test name, or a command and its result.

End with one line that says how to answer: the reader can send the changes they want and their questions in one message, and you answer the questions first and apply the changes when nothing is open, or when they say go. When they do, read `../address-feedback/SKILL.md`, seen from this file's folder, and follow it.

The reply is for the person in front of you. Everything a later session needs is already in the repository, the issues or the pull request body. Then stop. Do not merge, do not turn on auto-merge, and do not wait for CI.

## Before a push

This holds for every push to the branch, the first one and each later one. There are two exceptions: a check that the branch does not make fail, which the third point is about, and unfinished work that you push to hand it over, as "If you cannot finish" in `../work-on-issue/SKILL.md` says: it is pushed also when a check fails.

- By the push, each of the project's checks (format, lint, tests) has passed, in every setup the project's instructions name for them, apart from a check of the third point. It has passed on the last commit, or on an earlier commit of the branch when no commit since then can affect it. Do not run a check again that such a pass covers, whether it passed in a hook or in a run of your own.
- A commit can affect a check that reads, builds or runs a file which the commit changes, and no other. So a commit that changes only documentation pages needs the checks of the documentation and the tests that read those pages, not the whole test suite. A commit that rewords a text which is built into the program needs the tests of the part that holds the text, once, not in every setup that differs only in the storage. A commit that takes the base branch into yours can affect every check. Where you cannot tell what a check reads, run it. Do not report a check that you did not run again: not in the pull request, and not in your reply.
- A check stops the push only when the branch makes it fail. One that cannot run in this session, because a service or a tool is not there, or that fails the same way on the base branch, does not stop it. Change no code to get around such a check, and never skip, disable or weaken it. Show which of the two it is: the command and what it printed, on the branch, and for a failure also on the base branch. The pull request says so under "How it was verified", and the final reply under "Not done". Where such a check sits in a hook, so that nothing can be committed, do not skip the hook: that work cannot be pushed, and "If you cannot finish" in `../work-on-issue/SKILL.md` says what to do.
- A check that runs for minutes writes its whole output to a file. Search the file when the check has ended: for what failed, and for the line that sums up the run. Do not filter the output as it comes. A filter that matches too much or too little hides the result, and then the check runs a second time only to be read.
- Push new commits and never rewrite what is pushed, so that whoever read it sees what changed since they looked.
