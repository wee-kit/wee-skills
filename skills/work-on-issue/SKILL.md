---
name: work-on-issue
description: "Use when the user tells you to work on, implement or fix an issue or a ticket, such as 'work on #42', or to take the next one ('work on the next ticket'). Takes one issue from reading to an opened pull request and a handoff reply. Also use it when an event of that pull request, such as a failed check or a review, wakes the session."
---

# Work on an issue

One issue is one branch and one pull request. You own the design and the result. An implementer writes the code, reviewers who did not see your reasoning try to break it, and the owner merges. Nothing the next session needs lives only in chat.

Read `../shared/ground-rules.md` and `../shared/tools.md` now, seen from this file's folder. They hold the words used here, the rules for every step, and what to do where your tool lacks something. Where a step says to run another skill of this set, read its file and follow it: not every one can be called by name.

## Read when it applies

| When | Read |
|---|---|
| The user names no issue ("work on the next ticket") | `next-issue.md`, before step 1 |
| An issue that yours depends on is not merged | `unmerged-dependency.md`, in step 2 |
| You name the data shape, write code or read a diff | `../shared/code-conventions.md` |
| The project has documentation | `../shared/documentation.md`, in step 5 |
| You move an issue to another state | `../shared/tracker.md` |
| The host or the tracker is GitHub | `../shared/github.md`, for the commands |
| You look for the pull request of another issue on GitHub | `../shared/github-issues.md` |
| An event of the pull request wakes the session | `pull-request-events.md`, each time |
| The user answers the handoff in the chat | `../address-feedback/SKILL.md` |

## What you write in the chat

The user runs several sessions at once, and reads a message only when it tells them something they need. From the first step to the handoff you write three messages:

1. **The start** (step 1): that you take the issue, and what the outcome will be. No run goes without it.
2. **A dependency** (step 2): one line when you build on the branch of another issue. When the work has to wait for another issue, that it waits, and later that it starts.
3. **The handoff** (step 8).

A message without which the work cannot go on is still written: a question that these rules have you ask, what you found where they have you stop and wait, and the report of work that you cannot finish. A message from the user gets its answer. Everything else is a progress line.

## 1. Read

- **The issue and all its comments.** If it has no acceptance criteria, write them from its text, and state them in the pull request as yours.
- **Name the session** `[<the issue's number or key>] <the issue's title>`, such as `[#42] Rate limit the login endpoint` or `[APP-15] Add refresh token rotation`, with the number as the tracker shows it. If the name must be shorter, cut the title, never the number.
- **Work that has already started.** If the issue's state or an agent's comment says that work on it has started, and you did not claim it yourself a moment ago, tell the user what you found: the state, the comment, the branch or the pull request. Wait for their word. If they tell you to go on with that work, check out its branch, read its commits and the comment that the earlier session left, and go on at the step where it stopped, with its pull request.
- **The start message,** now, before you read anything else: the issue holds all that it needs. It is four lines at most. The first says that you take the issue, with its number and its title. Then the outcome in your own words: what a person can do, or what stops going wrong, once the pull request is merged. No plan, no files, and no wait for an answer. If you chose the issue yourself, it is already written: `next-issue.md` has you write it at the claim.
- **What the issue names:** its documents and what they point to, as far as the task needs them, and the issues it depends on. Note each one that is not merged.
- **The documentation pages that describe what the issue changes,** where the project keeps documentation. Search it for the names in the issue. What those pages state is part of the task, like an acceptance criterion, and goes into the brief.

## 2. Branch

- **An issue that yours depends on is not merged:** read `unmerged-dependency.md` now. It says which branch you build on, and how you wait without asking.
- **Look for the start message** before you make the branch. If your only words so far are progress lines, write it now.
- **Make the branch** from the base branch, updated from the remote. Name it the way the project's instructions say. If they say nothing: the issue's number or key, then two or three words that say what the work is, in lower case and joined with `-`, such as `42-rate-limit-login` or `app-15-refresh-token-rotation`.
- **Turn on the project's hooks,** the way its instructions say.
- **Move the issue** to the state that means work has started, unless you claimed it when you chose it. The state tells a second session not to start the same work. Comment that you started, with the branch name, only where the issue does not show that state: the tracker has none, or you could not move the issue to it. If you could not, go on: it is a "Not done" point of the handoff, with the command that was refused.

## 3. Product questions

A product question that the issue and the project's documents do not settle is yours to decide. Decide it with your best judgement and keep going. Do not ask, and do not write it in the chat now. Keep the question, what you chose, the alternative and what it costs if you are wrong: the handoff needs them.

From here on, every decision that you take, about the product or not, is recorded in the same pull request as the code, as "Where a decision is recorded" in `../shared/documentation.md` says.

## 4. Implement and test

An implementer subagent writes the code. You write it yourself only when the whole change that the issue needs is a change of a few lines.

1. **Name the data shape first:** types, tables and messages before functions, and for each public thing where it lives, by the project's rules. Look at what the callers will hold before you choose. Read the code that these decisions need, and no more: what you read stays in your context until the handoff. Private helpers and the files they need are the implementer's.
2. **Write the brief,** as `brief-template.md` in this folder lays it out.
3. **Start the implementer** with the brief.
4. **Read its whole diff:** you answer for it. The public shape is where the brief put it. Each new file and helper that its report lists is in its place by the project's rules: a misplaced one goes back with the fixes of the review. Keep its list of mutations and its checks with their results for the pull request, and do not run again what passed on that commit.
5. **If it stops,** because the brief cannot work or it met a product question, settle the matter yourself, by step 3 for a product question, and send your answer to the same implementer.
6. **A fix round of the review** goes to a fresh implementer, with the original brief and the findings, each with its probe. If you wrote the change yourself, write the brief now. A fix of a few lines you make yourself.

When you write the code yourself, follow steps 1 to 7 of `implementer.md`, apart from what its step 3 says about documentation pages: you write the pages in step 5. Keep what an implementer reports: the list of mutations, and the checks with their results. If the change grows past a few lines while you write it, finish it yourself: it then gets the three reviewers.

## 5. Docs

Where the project has documentation, decide after you have read the implementer's diff whether a page must change. `../shared/documentation.md` has the three questions that decide it, what a page holds, and the home of the rest of what you learned: a comment at the code, or a test.

- **A page in this repository:** change it in this pull request, without being asked, and yourself: a page is never the implementer's. Read each line that you added or changed against the code. Commit the pages on their own, before the review, so that the reviewers read them too. Only a page without which a check fails on the code is committed together with the code.
- **A page outside it,** such as a wiki or another repository: do not change it. It is an "Outdated docs elsewhere" point of the handoff.

The pull request says which pages changed, or that none had to and why.

## 6. Beyond the issue

You, the implementer and the reviewers will see problems that the issue does not name. What happens to each is your call: they only report. Fix one here only inside this guard. Everything else is a follow-up in the handoff, where it is worth an issue of its own.

- **Where.** Only in the files that the issue gives as the place of the work, such as its "Touches" list. A file that it only gives to read does not count. If it gives none, only in the files that the task's own commits change.
- **How much.** The extras together add no more source lines than the task's own commits, test files left out. Estimate before you start one, and start with those that matter most. One that you started is finished, also when it takes the extras past that: it is then a "Departs from the issue" point of the handoff.
- **When.** Before the review, each as its own commit after the task's commits, so that the owner can revert one. During the review only a change of a few lines, with the fixes of round 1 or 2, so that the next round checks it.
- **No new guards.** In code that this task did not write, add no guard against an input that another layer keeps out, unless an acceptance criterion asks for it. The code that the task itself adds is another matter: the review decides there.
- **Recorded decisions stand.** Do not reverse a decision that the project records. It is a "Recorded decision" point of the handoff.

The pull request names every extra.

## 7. Independent review

If you build on the branch of another issue and it got new commits, take them into yours first, the way the project updates a branch. If it was merged in the meantime, your base branch is the default branch.

Run `../review-diff/SKILL.md`. Keep what it leaves open, for the pull request and the handoff.

## 8. Pull request and handoff

Run `../open-pr/SKILL.md`. Between its step 2, which opens the pull request, and its step 3, the handoff, do step 9.

## 9. Watch the pull request

The pull request stays yours until it is merged or closed. As soon as it is open, start to watch it: a subscription to its activity, a webhook, or your tool's own way to watch a pull request. A failed check, a review or a comment then starts a new turn here. This step is the user's instruction to watch, so do not ask first.

Never watch with a timer: no schedule, no loop, no sleep. Such a watch has no end that you control. Where a timer is the only way, do not watch, unless the user asks for it.

The handoff says whether this session watches. Then end the turn, and do not wait for the first event. When an event wakes the session, read `pull-request-events.md` and follow it, each time.

## 10. When the user answers the handoff

Run `../address-feedback/SKILL.md`. Do not start on the changes first: it answers the questions, and waits for the user's go while anything is open. A review or a comment on the pull request is not such an answer: it reaches you as an event.

## If you cannot finish

Push the branch and comment on the issue: what is done, what is left, and what the next session must know. Say the same in your reply, with the branch. Leave the issue in the state it is in. Do not open a pull request for work that fails a check because of the branch.

A check that cannot run here, or that fails the same way on the base branch, does not stop the pull request: "Before a push" in `../open-pr/SKILL.md` says what to do with it. Only where such a check sits in a hook, so that nothing can be committed, the work stays uncommitted in this session: the comment and your reply name the check, what it printed, and that the work is not on the branch.

A note for a later task is a comment on that task's issue.
