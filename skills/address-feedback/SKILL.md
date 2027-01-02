---
name: address-feedback
description: Use when the user answers your handoff, or reviews a pull request or other work that you handed over as finished, in the chat, with changes they want, questions, or both ("rename X, drop follow-up 2, and why did you choose Y?"). Answers the questions first and waits for the user's go while anything is open. Not for a review that arrives as an event of the pull request.
---

# Address feedback

The user has read your handoff, the pull request and the docs changes. Now they tell you what they want changed and ask what they want to know. An answer takes a minute, the changes can take an hour, and an answer can change what they ask for. So the answers come first, the changes wait until nothing is open, and then everything is applied in one round.

This file is for work that you handed over as finished. A correction in the middle of a task is not feedback on finished work: do what the user says there, without this file.

Read `../shared/ground-rules.md` and `../shared/tools.md`, seen from this file's folder, if you have not yet. The order of this file, with its wait for the user's go, holds in every project.

## 1. Sort the message

Read the whole message before you do anything. Each part of it is one of these:

- **A request:** something the user wants done, to the code, the tests, the docs, the pull request description or the tracker.
- **A decision:** the user's word on something you left to them, such as a decision that they reverse or a follow-up that they take or drop.
- **A question:** something the user wants to know before they decide.
- **A remark** that asks for nothing.

The form does not decide. "Can you rename it to X?" is a request. "Why not X?" and "Shouldn't this be X?" are questions: the user wants the reason first. A request with a condition that you can check yourself ("rename it, unless something outside the crate uses it") is a request: check the condition. It is a question only if the check leaves the choice to the user. If you cannot tell a request from a question, it is a question: a wait costs the user one message, and a change they did not want costs a round of work.

**What is open.** A question is open until you have answered it. A request or a decision is open in two cases:

- **You cannot apply it as it is written:** you do not know what it means, it names something that is not there, or it contradicts another one.
- **It has a cost that the user probably did not see:** it breaks an acceptance criterion, it reverses a decision that the project recorded before this pull request, or it breaks something that works now. Say which, and let the user confirm it. A decision that your handoff named is not such a cost: the user read it there.

A request that you would only have done another way is not open. If you have a reason against it that the user may not know, give it in one line with the plan, and apply the request anyway.

**A hold.** A message that tells you to wait, or says that more is coming ("don't start yet"), holds everything, or only the lines that it names ("go, but not 4 yet"). A hold stays until the user next says go, in a later message. It does not make a line open: the go applies the line. A go in the same message wins over a hold on everything.

## 2. Nothing is open: apply

When the message has no question, nothing in it is open and no hold covers everything, it was the go. Send the plan, as step 3 lays it out, and go to step 4 with the lines that are not held. Do not ask for a go.

## 3. Something is open, or everything is held: answer and wait

Change nothing: no edit, no commit, no push, nothing in the tracker or on the pull request, and no subagent that prepares a change. Read the code, run a test and try an input: an answer that you checked is worth more than one from memory. An event of the pull request is still handled, as `../work-on-issue/pull-request-events.md` says.

Reply in this form, without the parts that have nothing in them, and end the turn:

```
**Answers**
<Each question in the user's order: the question in a few words, then the answer. The first
sentence is the answer itself. Then what it rests on: a file and a line, a test, a command and
its result. If you do not know, say so, and say what would find it out.>

**Open on my side**
<Each open request and decision: what is unclear or what it costs, the choices you see, and the
one you would take. The user can answer with a word.>

**The plan**
<Each request and decision in one numbered line, as you understood it: what will change, and
where. Not the user's words: they read it to catch a misunderstanding. Mark a line that is not
settled: "proposal" for a change that you propose and the user did not ask for, "waits" for a
line that is open or depends on one that is, with what it waits for, "held", "dropped".>

<What a go will do: "Say go, and I apply 1 to 4 and my proposal 6. 5 waits for your answer on
the error text.">
```

Do not defend your work in an answer. If the question shows that something is wrong or could be better, say so plainly, and add the change to the plan as a proposal.

A line keeps its number for the whole conversation. A line that is applied leaves the plan. Every reply that you send while you wait has the whole plan in it, so the last reply always says everything that a go will do.

**The user's next message** is sorted as in step 1: new requests and decisions go into the plan, answers settle what they settle, and new questions are answered. Then:

| The message | What you do |
|---|---|
| Says go, in any words | Apply what your last line named, and each line that this message adds or settles and that is not open. Not a line that still waits, and not a change that you thought of afterwards. A new question in it is answered first, and only the lines that it is about are kept back. |
| Tells you to work and leaves nothing open | Apply, as in step 2. A proposal only if the message says yes to it. If nothing is left to apply, say in a line what is still held. |
| Only takes note ("ok, makes sense", "thanks") | It is not a go. Apply nothing, and reply again. |
| Leaves something open, or everything is held | Apply nothing, not even the part that looks safe: an answer may change it. Reply again, and wait. |

## 4. Apply

Everything in one round: one commit for the code and one for the documentation, and after them only the fixes of the round's review.

- **Who writes it.** A change of a few lines you make yourself, as `../shared/code-conventions.md` says how. A larger one goes to a fresh implementer with a brief, as step 4 of `../work-on-issue/SKILL.md` says. The brief has the lines of the plan word for word, without your reasons against them. You read the whole diff before you push.
- **Tests.** A change of behaviour changes its test, or gets one.
- **A decision that the user reversed.** Change the code and the place where the decision is recorded, in the same round.
- **Docs.** Step 5 of `../work-on-issue/SKILL.md` says what you do with a page.
- **A follow-up that the user takes** becomes an issue, written and created as steps 2, 4 and 5 of `../create-issue/SKILL.md` say. Its link goes into your reply. If that file would have you ask the user a question first, the line did not work as planned.
- **A line that does not work as planned,** because the change is much larger than its line says or breaks something else: do not improvise. Leave that line out, finish the others, and report it.
- **Checks and push,** as "Before a push" in `../open-pr/SKILL.md` says.
- **The pull request description.** Correct each line that the round made false. If the user changed an acceptance criterion, say so there, with the old and the new form. Add a line on the round's review under "How it was verified".

**The review of the round.** A round that changed code is reviewed before the push, by `../review-diff/SKILL.md`, with these differences:

| The round | Its review |
|---|---|
| Changed code | As that file says: three reviewers, or one for a change of a few lines |
| Changed only text | None: it cannot break the code, and the person who asked for the text reads it |
| Only rewords a few lines of prose that counts as code, such as a message, a help text or a prompt | None. Read each new sentence against what it must agree with: the code, the documentation, and the other copy where the text lives in two places. Quote each new sentence in your reply. Configuration is not prose, and neither is a change that adds or removes a rule. |

- **The diff** is `git diff <the commit before the round>..HEAD`, and each prompt says that it is one round of changes on top of finished work.
- **The intent** is the user's own words for what you applied, then the lines of the plan for it, without your reasons, then the issue's acceptance criteria, which must still hold. A criterion that the user changed is given in its new form, with a note that the user changed it.
- **A problem that the round did not cause** is not fixed in it, also not a small one: the user's go did not cover it. It is a proposal in your reply.

## 5. Reply

Head the reply `Applied`. It is not a second handoff: it says only what changed since the user's message. Then end the turn.

1. Each line of the plan that you applied, with its number, what changed in a few words, and its commit or its link.
2. Each line that you did not apply, with the reason: a proposal with no answer, a line that waits, a line that is held, a line that did not work as planned. Then each new proposal.
3. The checks you ran, with their results. Then the review: how many rounds ran, what they found, what you applied, and each finding that you did not apply, with the reason.

## Without a pull request

The same order holds for any finished work that the user reviews in the chat: answer, plan, wait, apply. Commit only where the work is already committed, and push only where it is already pushed. New code is reviewed there too. Where the round is not committed, copy the files that it will change to a folder outside the repository before the round, give the reviewers a diff against that copy, and tell them that the change is not committed.
