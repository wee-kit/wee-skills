---
name: create-issue
description: Use when the user asks you to create, file or write up an issue or a ticket for a piece of work or a bug, or to break a design document or a project into issues. Writes an issue that a later session can finish from the issue and the repository alone, with what to read first and acceptance criteria that can be checked, then replies with its link and the criteria.
---

# Create an issue

An issue is a brief for someone who was not in this conversation: a person, or an agent session that starts from the issue alone. Everything they need is in the issue or in something it links to. Nothing they need lives only in chat.

One issue is one outcome, small enough for one branch and one pull request.

Create an issue only when the user asked for one. A problem you noticed yourself is something you propose in your reply, not something you file.

**The tracker** is where the project's issues live. Use the command-line tool or the connector your session has for it. For GitHub, `../shared/github.md`, seen from this file's folder, has the commands.

## 1. Understand what is asked

- Tell the user in a line or two the outcome you understood: what a person can do, what stops going wrong, or what will be known, once the issue is closed. Then go on. Do not wait for an answer. An outcome that needs a paragraph may be several outcomes (step 3).
- If the request plainly allows two readings, and a result that one accepts the other would reject, ask the user which is meant before you go on. If the readings differ only in wording or in detail, choose one and name it in your reply as an assumption.
- For a bug, get the facts: what was done, what happened, what should have happened, and where (version, commit, environment). Reproduce it if that is cheap, and say in the issue whether you did.

## 2. Look before you write

- Search the tracker for an open or a recently closed issue about the same thing. If there is one, do not create a second. Tell the user, and offer to add what is new as a comment on it.
- Find the documentation pages that describe the behaviour this changes, and the code where the change will land. The issue links both.
- Look at two or three recent issues for the labels, the milestones and the naming this tracker uses, and follow them.

## 3. Size it

An issue ends in one pull request that a reviewer can read in one sitting, or in one answer, for an investigation or a proof of concept. If the work has parts that can each be merged on their own, it is probably several issues.

The user decides that, not you. If you think the work should be split, create nothing. Reply with your reason and the list: each issue's title, its outcome, and which issues it waits for. Then wait for the answer.

- If the user agrees, create the issues in the order of their dependencies, so that each can link the ones it depends on.
- If the user wants one issue, write one issue.

### When the user asks for a breakdown

When the user asks you to break a design document or a project into issues, the split is already decided. Do not ask whether to split.

1. Read the whole document before you write any issue.
2. List the issues first: one outcome each, small enough for one pull request, and for each the issues it waits for. What others wait for comes early. Prefer slices that can be worked on at the same time.
3. Check the list against the document. Every part of it is in an issue, or on a list of what you left out and why.
4. Write and create the issues in the order of their dependencies, each by steps 4 and 5, so that each links the ones it depends on. Every issue stands alone: it links the part of the document it comes from under "Read first", and never sends the reader to another issue for its context.
5. Group the issues the way this tracker groups work: a milestone, a parent issue or a label.

## 4. Write it

The issue follows `issue-template.md` in this folder, with its sections in order. Use it also when the project has a template of its own. If the project's instructions ask for that one, still use this one, and say so in your reply. Read it now; do not write it from memory. Delete a section that has nothing under it, except "Done when".

- **Title.** The outcome, not the activity: "Refresh tokens expire after 30 days", not "Work on token expiry".
- **What to do.** What must be true afterwards, and the constraints that are already decided. It is not a design: the session that takes the issue plans how. Name a solution only where one is already decided, and say where that decision is recorded.
- **Read first.** Link a document by its path and heading, and code by its path and the name of the function or type. A line number goes stale with the next commit; if you need one, use a link pinned to a commit. When a linked page is long, quote the one sentence that matters. Check that every link opens.
- **Touches.** The files or folders you expect to change. They tell the session that takes the issue where its work ends.

### Acceptance criteria

The "Done when" lines decide when the work is finished and what its review is judged against. They matter more than the rest of the issue.

- Each line states one fact that someone can check without asking you: an input and its result, a command and its output, a sentence a documentation page must now state.
- Say what must be refused, not only what must work: the bad input, and what the error tells the caller to do.
- If a documentation page in the repository describes the behaviour, one line names the page that must change. A page that lives elsewhere, such as a wiki, is not a criterion: name it under "Read first".
- No line says "works correctly", "is handled", "is tested" or "the code is clean". Those hold for every issue and check nothing.
- No line is a step of the implementation, unless the step itself is required.
- As many lines as the outcome needs. A long list is fine when its lines are of one kind: the questions a proof of concept must answer, the cases of one rule. Lines that describe different outcomes are the sign of several issues (step 3).

### Open questions

- A question whose answer changes the acceptance criteria: ask the user now, before you create the issue. This includes a request with two readings that would accept different results (step 1). Ask all such questions at once.
- A question the session that does the work can settle: list it under "Open questions", with the answer you would suggest.

### What stays out

No secrets, tokens, personal data or customer data. In a public tracker, nothing that is not already public.

## 5. Create it

Create the issue with the title and the body. If you create it with a shell command, write the body to a file outside the repository and pass the file, never a quoted argument: the backticks, `$` signs and line breaks of a description break shell quoting.

Set the labels and the milestone the way this tracker uses them. Do not assign anyone unless the user asked.

Then read the created issue once: the formatting holds and the links open.

## 6. Reply

For one issue, reply to the user with:

- the issue's link and title;
- the acceptance criteria, word for word;
- each thing you assumed that the user did not say;
- the open questions you left in the issue;
- what you left out of scope, and any related issue you found.

For a breakdown, reply with the issues in the order to work on them: each one's link, its title and what it waits for. Say which can be worked on at the same time, and what in the document you left out and why. The acceptance criteria are in the issues: do not repeat them all.

Then stop. Do not start the work unless the user asks.
