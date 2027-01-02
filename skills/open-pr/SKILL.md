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
- Follow-ups you propose and the account of each decision do not go in the body. They go in your final reply (step 3).

The title follows the project's convention. If it has none, use `type(scope): subject`.

## 2. Push and open

Run the checks as "Before a push" below says. Then push the branch and open the pull request against the base branch. If the issue has a milestone, set it on the pull request. `../shared/github.md` has the commands for GitHub.

If the pull request is for an issue, move the issue to the state that means it waits for review, such as "In review", as "Moving an issue" in `../shared/tracker.md` says. If the tracker has no such state, leave the issue as it is. If it has one and you could not move the issue to it, say so as a "Not done" point of the final reply, with the command that was refused.

## 3. The final reply

End with a reply to whoever started the session, headed `Handoff`. Its reader is the author of the work, who decides whether it can go to a reviewer. They run several sessions at once and have not followed this one. So the reply says in a few lines what was done, and then only what needs their judgement. What is neither is left out: it is in the pull request or in the repository.

Start with one line: the pull request's address, the issue with its number and its title, and whether the pull request closes the issue or is only part of it.

**The outcome.** Two lines at most, with no heading. First what a person can do, or what stops going wrong, once the pull request is merged, in plain words and without names from the code. Then how the work stands: whether every acceptance criterion is met, which checks passed, how many rounds the review took, and whether anything below needs the reader. Do not repeat the evidence: it is in the pull request under "How it was verified".

**Needs your judgement.** One numbered list under this heading, with no groups and no limit. A point is on the list only if one of these labels fits it, and it starts with that label:

- **Not done:** an acceptance criterion that is not met. A check that fails or could not run. A blocker or a should-fix of the review that you did not apply. A probe that a reviewer could not run or could not finish, with what is not shown without it. A commit of fixes to the code that no reviewer read, such as the commit that takes out a fix of the third review round after the fourth. The issue's state, if you could not move it. Not a nit that you did not apply, and not a run of CI that had not ended when you pushed.
- **Hard to change later:** a decision that costs more to change after the merge than now, because a client, a caller outside the repository or stored data would have to change with it.
- **Changes what users see:** a decision about what a user or a client sees or can do, which the issue and the project's documents did not settle.
- **Departs from the issue:** you did something other than what the issue's text says.
- **Close call:** a decision of any kind where you were unsure between two options.
- **Recorded decision:** a decision that the project records and that you think should change. You did not change it.
- **Follow-up:** an issue that you would open, not opened. Search the tracker's open issues first: what an open issue already covers is not a follow-up, and is left out. The owner decides which become issues.
- **Outdated docs elsewhere:** a documentation page outside the repository that the change made outdated. You did not change it.

A point is three sentences at most. The first one is in bold and follows the label: what you chose, or what is not done. The others say why. For a decision: the alternative, why you did not take it, and what it costs if you are wrong. For "Not done": the reason, and what is not shown without it. For a follow-up: why it matters and what you would do. For a page: where it is and what it should say. Like this:

`1. **Hard to change later: the address of a workspace holds its slug, not its id.** The command line already takes the slug, and a slug never changes. If that is wrong, every client changes its addresses.`

The reader does not know the code, so name a thing by what it does, and write each point so that they can agree or disagree without asking you. Leave out where a decision is recorded and how to undo it: they ask if they want to know.

"Not done" comes first, then the decisions, the one that costs most if it is wrong first, then the follow-ups and the pages. If no label fits anything, write "Nothing needs your judgement." in place of the list.

**Also decided.** After the list, one line that starts with "Also decided:" and names every other decision you took, each in a few words and with no reason. The reader passes over it, and asks if a title looks wrong. Leave the line out if there is no such decision.

Three things are not in the reply. A problem that you fixed beyond the issue: the pull request names it. Something that you saw and did not fix: it is a follow-up or it is left out. What works now, with its evidence: the outcome says it, and the pull request shows it.

If you left a note on another issue, one more line links each note.

End with one line that says how to answer: the reader can send the changes they want and their questions in one message, and you answer the questions first and apply the changes when nothing is open, or when they say go. When they do, read `../address-feedback/SKILL.md`, seen from this file's folder, and follow it.

The reply is for the person in front of you. Everything a later session needs is already in the repository, the issues or the pull request body. Then stop. Do not merge, do not turn on auto-merge, and do not wait for CI.

## Before a push

This holds for every push to the branch, the first one and each later one. There are two exceptions: a check that the branch does not make fail, which the third point is about, and unfinished work that you push to hand it over, as "If you cannot finish" in `../work-on-issue/SKILL.md` says: it is pushed also when a check fails.

- By the push, each of the project's checks (format, lint, tests) has passed, in every setup the project's instructions name for them, apart from a check of the third point. It has passed on the last commit, or on an earlier commit of the branch when no commit since then can affect it. Do not run a check again that such a pass covers, whether it passed in a hook or in a run of your own.
- A commit can affect a check that reads, builds or runs a file which the commit changes, and no other. So a commit that changes only documentation pages needs the checks of the documentation and the tests that read those pages, not the whole test suite. A commit that rewords a text which is built into the program needs the tests of the part that holds the text, once, not in every setup that differs only in the storage. A commit that takes the base branch into yours can affect every check. Where you cannot tell what a check reads, run it. Do not report a check that you did not run again: not in the pull request, and not in your reply.
- A check stops the push only when the branch makes it fail. One that cannot run in this session, because a service or a tool is not there, or that fails the same way on the base branch, does not stop it. Change no code to get around such a check, and never skip, disable or weaken it. Show which of the two it is: the command and what it printed, on the branch, and for a failure also on the base branch. The pull request says so under "How it was verified", and the final reply as a "Not done" point. Where such a check sits in a hook, so that nothing can be committed, do not skip the hook: that work cannot be pushed, and "If you cannot finish" in `../work-on-issue/SKILL.md` says what to do.
- Push new commits and never rewrite what is pushed, so that whoever read it sees what changed since they looked.
