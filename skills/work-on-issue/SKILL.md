---
name: work-on-issue
description: Use when the user tells you to work on, implement or fix an issue or a ticket ("work on #42"). Takes one issue from reading to an opened pull request and a handoff reply, and moves it through the tracker's states on the way. You plan and answer for the result, an implementer subagent writes the code, independent reviewers check it.
---

# Work on an issue

One issue is one branch and one pull request. This file holds the order of work. Nothing the next session needs lives only in chat.

The project's rules for code and tests are in its own instructions: the instruction file your tool loads (`AGENTS.md`, `CLAUDE.md` or the like) and the documents it points to. Where they and this file disagree, the project's instructions win.

The other skills of this set sit beside this one: `../review-diff/SKILL.md` and `../open-pr/SKILL.md`, seen from this file's folder. They cannot be called by name. Where a step says to run one, read that file and follow it.

Words used here:

- **The tracker** is where the issue lives. **The host** is where the repository and its pull requests live. Use the command-line tool or the connector your session has for each. For GitHub, `../open-pr/github.md` has commands that also work where a sandbox refuses some of them.
- **The base branch** is the branch the pull request will target: the repository's default branch, or the branch of an open issue that this one depends on (step 2).
- **The issue's state** is how the tracker shows how far an issue is: a status field, a column of a board, or a label.
- **Acceptance criteria** are the issue's lines that say when it is done: "Done when", "Acceptance criteria", a checklist. If the issue has none, write them from its text before you start, and state them in the pull request as yours.
- **The checks** are the commands the project runs before a merge (format, lint, tests), as its instructions, its hooks or its CI configuration name them.

## Models

These rules name three tiers: a mid tier (Sonnet, Terra or an equivalent model), a higher tier (Opus, Sol or an equivalent) and the frontier class above it (Fable, Astra or an equivalent).

- **The implementer** runs one tier below you, and never below the mid tier. On a frontier-class model you give it the higher tier. On the higher tier you give it the mid tier. On the mid tier or below you give it the mid tier.
- **Reviewers and every other subagent** run on your own model, and never above the higher tier. On a frontier-class model you give them the higher tier.
- **Effort** is always your own, where the tool lets you set it.

So no subagent runs on a frontier-class model, unless the user said so. If the tool does not let you choose a model, or you cannot tell which one you run on, leave the choice to the tool.

## 1. Read

- The issue and all its comments.
- Name the session `[<the issue's number or key>] <the issue's title>`, such as `[#42] Rate limit the login endpoint` or `[APP-15] Add refresh token rotation`, if your tool lets a session rename itself. Write the number as the tracker shows it. If the name must be shorter, cut the end of the title, never the number. If your tool has no way to do it, go on, and do not ask the user to rename it.
- If a comment says another session started this issue and its branch or pull request is still open, stop and say so.
- The documents the issue names, and the documents those point to, as far as the task needs them. Follow a reference when what it leads to bears on the work. Do not read the whole documentation.
- The issues it depends on. Note each one that is not merged yet: step 2 says what to do about it.
- If the project keeps documentation: the pages that describe what the issue changes. Search the documentation for the names in the issue. What those pages state is part of the task, like an acceptance criterion, and goes into the brief.

Before you go on, tell the user in two or three lines what you understood: the goal in your own words, and the smallest change that meets it. Then proceed. Do not wait for an answer.

## 2. Branch

### When an issue it depends on is not merged yet

Your work then needs code that the default branch does not have. Find that issue's branch: the open pull request that names the issue, or the comment on it in which a session says that it started.

- **It has a branch.** Build on it. That branch is your base branch: you make your branch from it, and your pull request will target it and show only your own work (a stacked pull request). Tell the user in a line which issue is not merged and which branch you build on. Do not wait for an answer. Never commit to that branch: a problem you find in it is a comment on its issue.
- **It has no branch.** You cannot start. Ask the user whether you should wait and start by yourself as soon as that branch exists. If they say yes, watch for it the way your tool can: a subscription to the repository's new pull requests, or a check on a schedule. If your tool can do neither, say so. When the branch exists, read the issue again and go on from here. If they say no, stop. Until you start, do not move the issue and do not comment that you started.
- **Several are not merged.** If their branches are stacked on each other, build on the top one. If they are not, ask the user which one to build on: a branch has one base.

If the branch you built on gets new commits while you work, take them into yours before the review, the way the project updates a branch. If it was merged in the meantime, your base branch is the default branch.

### Make the branch

- Update the base branch from the remote and make a branch from it. Name it the way the project's instructions say. Only if they say nothing, name it for the work: `feat/...`, `fix/...` or `docs/...`. Never commit or push while `git branch --show-current` prints the base branch.
- If the project has hooks to turn on, turn them on the way its instructions say. Never skip a hook (`--no-verify`).
- Stage exact paths with `git add <path>`, never `git add -A`.
- Comment on the issue that you started, with the branch name, so that a second session does not start the same work. If you build on another issue's branch, name that branch and its issue too.
- Move the issue to the state that means work has started, such as "In progress". Use the states this tracker already has, and do not make a new label or column. If the tracker has no such state, the comment is enough. If you cannot change the state, go on, and say so in your final reply.

## 3. Product questions

If a product question is not settled in the issue or in the project's documents, decide it with your best judgement and keep going. Say so in the chat at once, in a line or two: the question and what you chose. Do not wait for an answer; the user can stop you if they disagree. Then flag it clearly in your final reply: the question, what you chose, the alternative, why, and what it costs if you are wrong. Record the decision where the project records decisions, in the same pull request.

## 4. Implement and test

You own the design and the result. An implementer subagent writes the code.

1. Name the data shape first: types, tables and messages before functions. For each public thing you name, say where it lives, by the project's rules. Look at what the callers will hold before you choose. These are your decisions, not the implementer's. Private helpers and the files they need are the implementer's: do not plan them.
2. Write the brief: the acceptance criteria word for word, the data shape with the place of each public part, the files to touch, the tests to write, and what is out of scope. Point at files; do not paste them.
3. Start a subagent. The first line of its prompt is `Read <absolute path of this folder>/implementer.md before anything else.`, then the brief. Give it the implementer's model and your own effort, as "Models" above says.
4. Read its whole diff before the review: you answer for it. Check that the public shape is where your brief put it. Judge by the project's rules each new file and each helper the implementer added itself, which its report lists: a misplaced one goes back in the fix round. Its report also gives the list of mutations (what it broke, which test failed), which goes into the pull request.
5. A fix round after review goes to a fresh implementer, with the original brief and the findings. A change of a few lines you make yourself.

If your tool has no subagents, write the code yourself, the way `implementer.md` says.

## 5. Docs

If the project has documentation, decide after you have read the implementer's diff whether any of it must change. One "yes" means it must:

1. Is a page now false? Search the documentation for every name the diff adds, renames or removes.
2. Can a user, an operator or a contributor observe something that no page states: a command, a setting, an error, a default, a limit, a rule about what is accepted?
3. Did you decide something the documentation did not settle?

Code that now does what a page already says needs no change, and neither does a refactoring, a test, or a fix that brings the code back to what a page says.

What you do then depends on where the page lives:

- **In this repository,** versioned together with the code: change it in this pull request, without being asked. Write the docs change yourself: it is not the implementer's. Make it its own commit before the review, so that the reviewers read it too.
- **Outside this repository,** such as a wiki, a shared document or another repository: do not change it. List each page that is now outdated: where it is, what on it is no longer true, and what it should say. Change those pages only if the user asks.

The pull request and your final reply say which pages you changed, which pages outside the repository are now outdated, or that none had to change and why.

## 6. Beyond the issue

While you work you will see problems the issue does not name, and the implementer and the reviewers will report more. What happens to each is your call, never theirs: they only report. Fix them here, at any size, through a brief to an implementer, and decide what needs deciding, inside this guard:

- **Boundary.** Only in the files the issue names. If it names none, only in the files the task's own commits change. A problem anywhere else is a proposed follow-up.
- **Budget.** The extras together should add no more source lines than the task's own commits (`git diff --numstat`, test files left out). The budget decides what you start, not what you keep: before you brief an extra, estimate its size, and do not start one that would take the extras past the budget. Start with the ones that matter most. An extra that is started is finished, even if it comes out larger than you estimated: say so in your final reply. Never throw away finished, checked work to meet the budget. What you did not start is a proposed follow-up.
- **Own commits.** Each extra is its own commit after the task's commits, so that the owner can revert one. Make them before the review, or in the first fix commit, so that they are reviewed. What you find after the second look is a proposed follow-up.
- **Not a reason to add checks.** Do not guard against an input that only another layer lets through (the database, the caller) unless an acceptance criterion asks for it. Name it under "also noticed" in your final reply instead.
- **Recorded decisions stand.** Do not reverse a decision the project already records. Say in your final reply that you think it should change, and why.

Every extra is named in the pull request, and every extra and every decision you take in your final reply: what it was, why it is a problem, what you decided, the alternative, and what it costs if you are wrong.

## 7. Independent review

Run `../review-diff/SKILL.md`. Fix every blocker and should-fix. List what you skip, with the reason, for the pull request body.

## 8. Pull request and handoff

Run `../open-pr/SKILL.md`. It also moves the issue to the state that means it waits for review.

## 9. Decisions and follow-ups

- A decision is recorded where the project records decisions, next to what it decides, in the same pull request as the code.
- Before you list a follow-up, search the tracker's open issues for it. If one already covers it, it is not a follow-up: name and link that issue in your final reply under "also noticed", with what you saw.
- Do not open follow-up issues. List each follow-up you would open in your final reply, not in the pull request description: a title, why it matters, why it is not in this pull request, what you would do about it, and what that costs or risks. The owner decides which become issues.
- A note for a later task is a comment on that task's issue.

## If you cannot finish

Push the branch and comment on the issue: what is done, what is left, and what the next session must know. Leave the issue in the state it is in. Do not open a pull request for work that does not pass the checks.

## Do not

- Do not merge, and do not turn on auto-merge. The owner merges.
- Do not close the issue or move it to a state that means done. The merge does that, or the owner.
- Do not wait for CI. Report the run you saw when you pushed.
