---
name: work-on-issue
description: "Use when the user tells you to work on, implement or fix an issue or a ticket, such as 'work on #42', or to take the next one ('work on the next ticket'). Takes one issue from reading to an opened pull request and a handoff reply. Also use it when an event of that pull request, such as a failed check or a review, wakes the session."
---

# Work on an issue

One issue is one branch and one pull request. This file holds the order of work. Nothing the next session needs lives only in chat.

The project's rules are in its own instructions: the instruction file your tool loads (`AGENTS.md`, `CLAUDE.md` or the like) and the documents it points to. They win over this file on how code and tests are written, which commands check a change, how a branch, a commit and a pull request title are named, how a branch is updated, and where a decision is recorded. The order of work in this file, the templates of this set and the "Do not" list at the end of this file hold in every project. If the project's instructions contradict one of those, follow this file, and name the contradiction in your final reply, so that the owner can settle it.

For how code is written, read and follow `../shared/code-conventions.md`, seen from this file's folder.

The other skills of this set sit beside this one: `../review-diff/SKILL.md`, `../open-pr/SKILL.md` and `../address-feedback/SKILL.md`, seen from this file's folder. Not every one can be called by name. Where a step says to run one, read that file and follow it. `../shared/` holds what more than one of them uses.

Words used here:

- **The tracker** is where the issue lives. **The host** is where the repository and its pull requests live. Use the command-line tool or the connector your session has for each. For GitHub, `../shared/github.md` has commands that also work where a sandbox refuses some of them.
- **The base branch** is the branch the pull request will target: the repository's default branch, or the branch of an open issue that this one depends on (step 2).
- **The issue's state** is how the tracker shows how far an issue is: a status field, a column of a board, or a label.
- **Acceptance criteria** are the issue's lines that say when it is done: "Done when", "Acceptance criteria", a checklist. If the issue has none, write them from its text before you start, and state them in the pull request as yours.
- **A change of a few lines** is what "Words used here" in `../review-diff/SKILL.md` says it is. It is the size that you write yourself, and that one reviewer checks.
- **The checks** are the commands the project runs before a merge (format, lint, tests), as its instructions, its hooks or its CI configuration name them, in every setup the instructions name for them, such as each database the project supports.

## What you write in the chat

The user runs several sessions at once and reads a message only when it tells them something they need. From the first step to the handoff, a session writes these messages and no others:

1. **The start** (step 1), as soon as you have read the issue: that you take it, and what the outcome will be. It is the first thing you write, and no run goes without it.
2. **A dependency** (step 2): one line when you build on the branch of another issue. When the work has to wait for another issue, that it waits, and later that it starts.
3. **The handoff** (step 8).

A message without which the work cannot go on is not one of them, and is still written: a question that these rules have you ask, what you found where they have you stop and wait for the user's word, and the report of work that you cannot finish. A message from the user gets its answer.

Everything else stays out of the chat. Apart from these messages, write nothing between two tool calls. Do not say what you are about to do or what you just did: not for a step, a subagent that started or came back, a check that passed, a review round, a commit or a push. Do not report what you found or decided on the way: it has a home in the pull request body or in a list of the handoff, and the user reads it there once.

Most of the work is waiting for a subagent or for a command in the background, and a turn that ends only to wait has nothing to tell. End it without a message. The same holds for a turn in which one subagent came back and others still run.

Your tool may ask you, while you work, to say what you are doing. The user of these rules asked for no such notes, so give the tool the least that it takes: five words at most, which name what you do now, such as "Reading the code." or "Waiting for the reviewers." Not what you found, not what comes next, and no second sentence. A turn that cannot end without a reply gets the same five words.

After the handoff, `pull-request-events.md` in this folder and `../address-feedback/SKILL.md` say what you write.

## Models

These rules name three tiers: a mid tier (Sonnet, Terra or an equivalent model), a higher tier (Opus, Sol or an equivalent) and the frontier class above it (Fable, Astra or an equivalent).

- **The implementer** runs one tier below you, and never below the mid tier. On a frontier-class model you give it the higher tier. On the higher tier you give it the mid tier. On the mid tier or below you give it the mid tier.
- **Reviewers and every other subagent** run on your own model, and never above the higher tier. On a frontier-class model you give them the higher tier.
- **Effort** is always your own, where the tool lets you set it.

So no subagent runs on a frontier-class model, unless the user said so. If the tool does not let you choose a model, or you cannot tell which one you run on, leave the choice to the tool.

## When the user names no issue

"Work on the next ticket" leaves the choice to you. Read `next-issue.md` in this folder now and follow it: it says which issues count, which one comes first and how you claim it. Choose and start. Do not ask which one.

## 1. Read

- The issue and all its comments.
- Name the session `[<the issue's number or key>] <the issue's title>`, such as `[#42] Rate limit the login endpoint` or `[APP-15] Add refresh token rotation`, if your tool lets a session rename itself. Write the number as the tracker shows it. If the name must be shorter, cut the end of the title, never the number. If your tool has no way to do it, go on, and do not ask the user to rename it.
- If the issue is already in the state that means work has started, or in a later one such as "In review", or a comment from an agent says that it started the issue, treat the work as in progress somewhere else. The exception is an issue that you claimed yourself a moment ago, when you chose it. Tell the user what you found: the state, the comment, and the branch or the pull request if there is one. Then wait for their instruction, and do not go on before you have it. If they tell you to go on with that work, do not start again: check out its branch, read its commits and the comment that the earlier session left on the issue, and go on at the step where it stopped. A pull request that it opened is the one you go on with.
- Write the start message now, before you read anything else and before you make the branch: the issue holds all that it needs. It is four lines at most. Its first line says that you take the issue, with its number and its title. Then the outcome in your own words: what a person can do, or what stops going wrong, once the pull request is merged. Leave out the plan, the files and how you will work. Do not wait for an answer.
- The documents the issue names, and the documents those point to, as far as the task needs them. Follow a reference when what it leads to bears on the work. Do not read the whole documentation.
- The issues it depends on. Note each one that is not merged yet: step 2 says what to do about it.
- If the project keeps documentation: the pages that describe what the issue changes. Search the documentation for the names in the issue. What those pages state is part of the task, like an acceptance criterion, and goes into the brief.

## 2. Branch

### When an issue it depends on is not merged yet

Your work then needs code that the default branch does not have. Read `unmerged-dependency.md` in this folder now and follow it: it says which branch you build on, and how you wait, without asking, when that issue has no pull request yet.

### Make the branch

- Update the base branch from the remote and make a branch from it. Never commit or push while `git branch --show-current` prints the base branch.
- Name the branch the way the project's instructions say. Only if they say nothing, name it with the issue's number or key, then two or three words that say what the work is, all in lower case and joined with `-`: `42-rate-limit-login`, or `app-15-refresh-token-rotation` for the key `APP-15`.
- Use the name these rules give also when your tool gave the session a branch of its own, such as `claude/...`: this rule is the user's instruction to push to that name. Only if the push to it is refused, push to the tool's branch, and comment its name on the issue, so that the branch can still be found.
- If the project has hooks to turn on, turn them on the way its instructions say. Never skip a hook (`--no-verify`).
- Stage exact paths with `git add <path>`, never `git add -A`.
- An issue that you claimed when you chose it is already moved: skip this point. Otherwise move the issue to the state that means work has started, such as "In progress", as "Moving an issue" in `../shared/tracker.md` says. The state tells a second session not to start the same work, so do not comment that you started.
- Comment on the issue that you started, with the branch name, only when the issue does not show that state: the tracker has none, or you could not move the issue to it. If you could not, go on: it goes under "Not done" in your final reply, with the command that was refused.

## 3. Product questions

If a product question is not settled in the issue or in the project's documents, decide it with your best judgement and keep going. Do not ask, and do not write it in the chat now. It goes under "Decided" in your final reply, which step 3 of `../open-pr/SKILL.md` lays out, so keep the question, what you chose, the alternative and what it costs if you are wrong. Record the decision in the same pull request, as "Decisions and follow-ups" below says.

## 4. Implement and test

You own the design and the result. An implementer subagent writes the code, unless the whole change is a change of a few lines: the end of this step says what you do then.

1. Name the data shape first: types, tables and messages before functions. For each public thing you name, say where it lives, by the project's rules. Look at what the callers will hold before you choose. These are your decisions, not the implementer's. Read the code that these decisions need: the types and the functions that the change touches, and their callers. Leave to the implementer what only it needs, such as how a test helper works or the body of a function that you will name as an example. All that you read stays in your context until the handoff, and you pay for it again in every later turn. Private helpers and the files they need are the implementer's: do not plan them.
2. Write the brief: the acceptance criteria word for word, the data shape with the place of each public part, the files to touch, the tests to write, and what is out of scope. Mark each criterion that a documentation page meets, and not the code, as met by a page that you write: the implementer changes no page (step 5). Point at files; do not paste them. For each file, say what the implementer needs from it: which function or type, and whether it is to change or an example to follow. Name a file only for that, not because you read it: the implementer reads all that the brief names before it writes a line. Give it what the checks need and it cannot find itself, such as the address of a database you started. It makes one commit: ask for more only if the user asked for them, or for an extra of step 6.
3. Start a subagent. The first line of its prompt is `Read <absolute path of this folder>/implementer.md before anything else.`, then the brief. Give it the implementer's model and your own effort, as "Models" above says.
4. Read its whole diff before the review: you answer for it. Check that the public shape is where your brief put it. Judge by the project's rules each new file and each helper the implementer added itself, which its report lists: a misplaced one goes back in the fix round. Its report also gives the list of mutations (what it broke and which tests failed), which goes into the pull request, and the checks it ran with their results: do not run again what passed on that commit.
5. A fix round after review goes to a fresh implementer, with the original brief and the findings, each with its probe. If you wrote the change yourself, there is no brief yet: write one now, as point 2 says. It runs the probes again before it commits, as point 3 of "What you do with it" in `../review-diff/SKILL.md` says. A change of a few lines you make yourself.
6. If the implementer stops, because the brief cannot work or it met a product question, settle the matter yourself, by step 3 for a product question. Then send your answer to the same implementer, if your tool lets you continue one. If it does not, start a fresh one with the brief and your answer, and tell it that the working tree holds the unfinished work of the one before: it reads that first and keeps what fits.

Write the code yourself, the way steps 1 to 7 of `implementer.md` say, in two cases: the whole change that the issue needs is a change of a few lines, or your tool has no subagents. Points 2, 3 and 6 then fall away, and so do steps 8 and 9 of `implementer.md` and the sentences of its step 3 about documentation pages, which are for a subagent: you write the pages in step 5, you decide a product question by step 3, and you go on to the review and the pull request. Keep what an implementer reports: the list of mutations, and the checks you ran with their results. If the change grows past a few lines while you write it, finish it yourself: it then gets the three reviewers.

## 5. Docs

If the project has documentation, decide after you have read the implementer's diff whether any of it must change. Read `../shared/documentation.md` now. It has the three questions that decide whether a page must change, what a page holds, and the home of the rest of what you learned: a comment at the code, or a test. Put the rest there in the same pull request.

What you do then depends on where the page lives:

- **In this repository,** versioned together with the code: change it in this pull request, without being asked. Write the docs change yourself, here and in each fix round of the review: a page is never the implementer's. Before you commit it, read each line you added or changed against the code. Make it its own commit before the review, so that the reviewers read it too. The exception is a page without which a check of the project fails on the code: commit the page and the code together.
- **Outside this repository,** such as a wiki, a shared document or another repository: do not change it. List each page that is now outdated: where it is, what on it is no longer true, and what it should say. Change those pages only if the user asks.

The pull request and your final reply say which pages you changed, which pages outside the repository are now outdated, or that none had to change and why.

## 6. Beyond the issue

While you work you will see problems the issue does not name, and the implementer and the reviewers will report more. What happens to each is your call, never theirs: they only report. Fix them here, a change of a few lines yourself and a larger one through a brief to an implementer, and decide what needs deciding, inside this guard:

- **Boundary.** Only in the files the issue gives as the place of the work, such as its "Touches" list. A file that it only gives to read does not count. If it gives none, only in the files the task's own commits change. A problem anywhere else is a proposed follow-up.
- **Budget.** The extras together should add no more source lines than the task's own commits (`git diff --numstat`, test files left out). The budget decides what you start, not what you keep: before you brief an extra, estimate its size, and do not start one that would take the extras past the budget. Start with the ones that matter most. An extra that is started is finished, even if it comes out larger than you estimated: say so in your final reply. Never throw away finished, checked work to meet the budget. What you did not start is a proposed follow-up.
- **Own commits.** Each extra is its own commit after the task's commits, so that the owner can revert one. Make them before the review, so that its first round reads them whole. An extra that comes up during the review is fixed only if it is a change of a few lines, with the fixes of the first or the second round, so that the next round checks it: a later round checks a fix and does not review it afresh. A larger one, and what you find after the second round, is a proposed follow-up. One that you started as a few lines and that came out larger is still finished, as "Budget" says: name it in your final reply.
- **Not a reason to add checks.** In code that this task did not write, do not add a guard against an input that another layer keeps out (the database, the caller), unless an acceptance criterion asks for it. Name it under "also noticed" in your final reply instead. The code that the task itself adds is another matter: a reviewer reports such an input there as a should-fix, and you fix it as `../review-diff/SKILL.md` says.
- **Recorded decisions stand.** Do not reverse a decision the project already records. Say in your final reply that you think it should change, and why.

Every extra is named in the pull request and in your final reply, and every decision you take about one is in your final reply. Step 3 of `../open-pr/SKILL.md` says what each of them needs.

## 7. Independent review

If you built on the branch of another issue and it gets new commits while you work, take them into yours before the review, the way the project updates a branch. If it was merged in the meantime, your base branch is the default branch.

Run `../review-diff/SKILL.md`. It reviews in rounds, four at most, and says what you fix in each and when the review is over. A problem beyond the issue that its reviewers report is sorted by step 6 above. Keep the list of what you did not fix, with the reason, for the pull request body and your final reply.

## 8. Pull request and handoff

Run `../open-pr/SKILL.md`. It also moves the issue to the state that means it waits for review. Between its step 2, after which the pull request is open, and its step 3, the final reply, do step 9 below.

## 9. Watch the pull request

The pull request stays yours until it is merged or closed. Start watching it as soon as it is open, without being asked, if your tool can deliver its events to this session. A failed check, a review or a comment then starts a new turn here by itself. This step is the user's instruction to watch, so do not ask first, also where your tool would have you ask. The way to watch is a subscription to the pull request's activity, a webhook, or the tool's own way to watch or auto-fix a pull request.

Never watch with a timer: no check on a schedule, no loop, no sleep. The watch has no end that you control: the pull request stays open until the owner merges or closes it. If that is the only way your tool has, do not watch. The user can still ask for it.

The second line of your final reply says that this session watches the pull request and fixes what comes up, or that it does not and why. Then end the turn. Do not wait for the first event.

When an event wakes the session, read `pull-request-events.md` in this folder and follow it, each time: it says what you do with a failed check, a review, a comment, a base branch that moved and a merge, and how a fix is reviewed and pushed.

## 10. When the user answers the handoff

The user reads the handoff, the pull request and the docs changes, and answers in the chat: changes they want, decisions on what you left to them, and questions. Run `../address-feedback/SKILL.md`. Do not start on the changes first: it answers the questions and waits for the user's go, and applies at once only a message that leaves nothing open.

This is about a message in the chat. A review or a comment on the pull request reaches you as an event, and `pull-request-events.md` says what to do with it.

## Decisions and follow-ups

These hold from step 3 on. They are not a step of their own.

- A decision is recorded as "Where a decision is recorded" in `../shared/documentation.md` says, in the same pull request as the code. Your final reply names every decision, wherever it is recorded.
- Do not open follow-up issues: the owner decides which become issues. Propose each in your final reply, not in the pull request description. Step 3 of `../open-pr/SKILL.md` says what a proposal needs, and has you search the tracker's open issues first: one that an issue already covers is not a follow-up.
- A note for a later task is a comment on that task's issue.

## If you cannot finish

Push the branch and comment on the issue: what is done, what is left, and what the next session must know. Say the same in your final reply, with the branch. Leave the issue in the state it is in. Do not open a pull request for work that fails a check because of the branch.

A check that cannot run in this session, or that fails the same way on the base branch, does not stop the pull request: "Before a push" in `../open-pr/SKILL.md` says what to do with it. Where it sends you here, because such a check sits in a hook and nothing can be committed, the work stays uncommitted in this session, and the comment and your final reply say which check it is, what it printed, and that the work is not on the branch.

## Do not

- Do not merge, and do not turn on auto-merge. The owner merges. Watching the pull request and fixing it (step 9) is neither.
- Do not close the issue or move it to a state that means done. The merge does that, or the owner.
- Do not wait for CI. Report the checks that ran before the push, with their results. A result that comes later reaches you through step 9, if the session watches the pull request.
