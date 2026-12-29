---
name: address-feedback
description: Use when the user answers your handoff, or reviews a pull request or other finished work of yours, in the chat, with changes they want, questions, or both ("rename X, drop follow-up 2, and why did you choose Y?"). Answers the questions first and changes nothing, lists each request and decision in a numbered plan, and waits for the user's go. Applies the plan at once only when the message leaves nothing open. Not for a review that arrives as an event of the pull request.
---

# Address feedback

The user has read your handoff, the pull request and the docs changes. Now they tell you what they want changed and ask what they want to know. An answer takes a minute, and the changes can take an hour. An answer can also change what they ask for. So the answers come first, and the changes wait until nothing is open. Then everything is applied in one round.

The project's rules for code and tests are in its own instructions. Where they and this file disagree, the project's instructions win.

The other skills of this set sit beside this one: `../work-on-issue/SKILL.md`, `../open-pr/SKILL.md` and `../create-issue/SKILL.md`, seen from this file's folder. They cannot be called by name. Where a step names one, read that part of the file and follow it.

Words used here:

- **A request** is something the user wants done: a change to the code, the tests, the docs or the pull request description, or something in the tracker, such as a follow-up to open as an issue.
- **A decision** is the user's word on something you left to them: a decision of yours that they keep or reverse, a follow-up that they take or drop.
- **A question** is something the user wants to know before they decide.
- **The plan** is the numbered list of what you will do when the user says go.
- **Open** is what stands between the message and the work: a question that has no answer yet, or a request that step 1 calls open.

## 1. Sort the message

Read the whole message before you do anything. Put each part of it in one of three: a request or a decision, a question, or a remark that asks for nothing.

- The form does not decide. "Can you rename it to X?" is a request. "Why not X?" and "Shouldn't this be X?" are questions: the user wants the reason before they decide.
- A request with a condition that you can check yourself ("rename it, unless something outside the crate uses it") is a request. Check the condition. It is a question only if the check leaves the choice to the user.
- If you cannot tell a request from a question, it is a question. A wait costs the user one message. A change they did not want costs a round of work.

A request is open in two cases:

- **You cannot apply it as it is written.** You do not know what it means, or it contradicts another request.
- **It has a cost the user probably did not see.** It breaks an acceptance criterion, it reverses a decision that the project records, or it breaks something that works now. Say which, and let the user confirm it.

A request that you would only have done another way is not open. It is the user's call. If you have a reason against it that they may not know, give it in one line in the plan, and apply the request anyway when they say go.

## 2. If nothing is open: apply

The message has no question and no open request. Tell the user in a line or two what you will change. Then go to step 4. Do not wait for a go.

## 3. If something is open: answer and wait

Change nothing: no edit to a file, no commit, no push, nothing in the tracker or on the pull request, and no subagent that prepares a change. You may read the code, run a test and try an input, and you should: an answer that you checked is worth more than one from memory.

Reply in this order. Leave out a part that has nothing in it.

1. **Answers.** Each question in the user's order: the question in a few words, then the answer. The first sentence is the answer itself. Then what it rests on: a file and a line, a test, a command and its result. If you do not know, say so, and say what would find it out. Do not defend your work. If the question shows that something is wrong or could be better, say so plainly, and add the change to the plan as a proposal.
2. **Open on my side.** Each open request: what is unclear or what it costs, the choices you see, and the one you would take. Write it so that the user can answer with a word.
3. **The plan.** Each request and each decision in one line, as you understood it: what will change, and where. The user reads it to catch a misunderstanding before the work, so do not copy their words: say what you will do. Mark each line that is not settled:
   - *proposal*: a change that you propose, from an answer. The user did not ask for it.
   - *waits*: a line that depends on an open request, with what it waits for.
4. **The last line** says what a go will do, and names the proposals among it: "Say go, and I apply 1 to 4 and my proposal 6. 5 waits for your answer on the error text."

Then end the turn.

A line keeps its number for the whole conversation, and a new line takes the next one. A line that the user drops stays in the plan, marked as dropped. A line that is applied leaves it. Every reply that you send while you wait has the whole plan in it, so the last reply always says everything that a go will do.

### The user's next message

Sort it as in step 1. Put new requests and decisions into the plan, settle what the user's answers settle, and answer new questions. Then:

- **The user says go,** in any words ("go", "apply it", "do it"). Apply what your last line said a go applies, without the lines that this message drops. If the message also has a new question, answer it first, in the same reply, and hold back only the lines that the question is about.
- **The message leaves nothing open.** It has no new question, and it settles every open request. Apply, as in step 2. A message that only takes note of your answers ("ok, makes sense") is such a message. It is not a yes to a proposal: without a go, apply a proposal only if the message says yes to it.
- **Something is still open.** Reply again as above, and wait.

A line that still waits is not applied by a go. Name it in the reply of step 5, with each proposal that you did not apply.

## 4. Apply

Everything in one round, so that the round is one commit for the code and one for the documentation, and after them only the fixes of its review.

- **Who writes it.** A change of a few lines you make yourself. A larger one goes to a fresh implementer with a brief, as step 4 of `../work-on-issue/SKILL.md` says, on the model that its "Models" section names. The brief has the lines of the plan word for word. You read the whole diff before you push: you answer for it.
- **Tests.** A change of behaviour changes its test, or gets one.
- **A decision that the user reversed.** Change the code and the place where the decision is recorded, in the same round. A record that still gives the old choice is a bug.
- **Docs.** Step 5 of `../work-on-issue/SKILL.md` says when a page must change and what goes on it.
- **The tracker.** A follow-up that the user takes becomes an issue, written as `../create-issue/SKILL.md` says. A note for another issue is a comment on that issue.
- **A line that does not work as planned.** If a change turns out to be much larger than its line in the plan says, or to break something else, do not improvise. Leave that line out, finish the others, and report it.
- **Review.** A round that changed code is reviewed before the push, also when the change is a few lines of your own. Run `../review-diff/SKILL.md` on the round's commits, with these differences:
  - The reviewers' diff command is `git diff <the commit before the round>..HEAD`, not the diff against the base branch. They review what the round changed, not the whole pull request again.
  - The intent is the lines of the plan that you applied, word for word, and after them the issue's acceptance criteria, which must still hold.
  - Where that file names the pull request body and your final reply, it means the pull request description and the reply of step 5.

  A round that changed only text, as that file defines text, gets no review: it cannot break the code.
- **Checks and push.** Before you push, run only the checks that the hook did not run on the last commit. Push new commits. Never rewrite what is pushed, so that the user sees what changed since they looked.
- **The pull request description.** Correct each line that the round made false. Add a line on the round's review under "How it was verified": how many rounds ran, what they found, what you applied, and each finding that is still open.

## 5. Reply

Head the reply `Applied`. It is not a second handoff: it says only what changed since the user's message.

1. Each line of the plan that you applied, with its number, what changed in a few words, and its commit or its link.
2. Each line that you did not apply, with the reason: a proposal with no answer, a line that waits, a line that did not work as planned.
3. The checks you ran, with their results. Then the review: how many rounds ran, what they found, what you applied, and each finding that you did not apply, with the reason.

Then end the turn. The user's next message is handled the same way, from step 1.

## Without a pull request

The same order holds for any finished work that the user reviews in the chat: answer, plan, wait, apply. What step 4 says about the pull request and the tracker applies only where there is one.

## Do not

- Do not apply a part of the plan while a question is open, also not the part that looks safe. One round is cheaper than two, and an answer may change that part.
- Do not ask for a go when nothing is open. The user's message was the go.
- Do not take a go as a yes to more than your last line named: not to a line that waits, and not to a change that you thought of after it.
- Do not merge, and do not turn on auto-merge. The owner merges.
