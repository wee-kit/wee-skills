---
name: address-feedback
description: Use when the user answers your handoff, or reviews a pull request or other work that you handed over as finished, in the chat, with changes they want, questions, or both ("rename X, drop follow-up 2, and why did you choose Y?"). Answers the questions first and waits for the user's go while anything is open. Not for a review that arrives as an event of the pull request.
---

# Address feedback

The user has read your handoff, the pull request and the docs changes. Now they tell you what they want changed and ask what they want to know. An answer takes a minute, and the changes can take an hour. An answer can also change what they ask for. So the answers come first, and the changes wait until nothing is open. Then everything is applied in one round.

This file is for work that you handed over as finished: a handoff, or another task that you reported as done. A correction in the middle of a task is not feedback on finished work: do what the user says there, without this file.

The project's rules are in its own instructions. They win over this file on how code and tests are written, which commands check a change, and how a commit is named. The order of this file, with its wait for the user's go, and its "Do not" list hold in every project. If the project's instructions contradict one of those, follow this file and say so in your reply. For how code is written, read and follow `../shared/code-conventions.md`, seen from this file's folder.

The other skills of this set sit beside this one: `../work-on-issue/SKILL.md`, `../review-diff/SKILL.md`, `../open-pr/SKILL.md` and `../create-issue/SKILL.md`, seen from this file's folder. Where a step names one, read that part of the file and follow it.

Words used here:

- **A request** is something the user wants done: a change to the code, the tests, the docs or the pull request description, or something in the tracker, such as a follow-up to open as an issue.
- **A decision** is the user's word on something you left to them: a decision of yours that they keep or reverse, a follow-up that they take or drop.
- **A question** is something the user wants to know before they decide.
- **The plan** is the numbered list of what you will do when the user says go.

## 1. Sort the message

Read the whole message before you do anything. Put each part of it in one of three: a request or a decision, a question, or a remark that asks for nothing.

- The form does not decide. "Can you rename it to X?" is a request. "Why not X?" and "Shouldn't this be X?" are questions: the user wants the reason before they decide.
- A request with a condition that you can check yourself ("rename it, unless something outside the crate uses it") is a request. Check the condition. It is a question only if the check leaves the choice to the user.
- If you cannot tell a request from a question, it is a question. A wait costs the user one message. A change they did not want costs a round of work.

A question is open until you have answered it. A request or a decision is open in two cases:

- **You cannot apply it as it is written.** You do not know what it means, it names something that is not there, or it contradicts another one.
- **It has a cost the user probably did not see.** It breaks an acceptance criterion, it reverses a decision that the project recorded before this pull request, or it breaks something that works now. Say which, and let the user confirm it. A decision that your handoff named is not such a cost: the user read it there, with what it costs, and may reverse it with a word.

A message that tells you to wait, or says that more is coming ("don't start yet", "let me read the page again first"), sets a hold. A hold on lines that the message names ("go, but not 4 yet") covers only those lines. Every other hold covers everything.

- A hold is in force until the user next says go, in a later message. No other message ends it, also not one that leaves nothing open.
- While a hold covers everything, the message is handled as step 3 says, also when nothing in it is open: put its requests into the plan and wait.
- A hold on named lines keeps only those lines back. The rest of the plan goes on as if there were no hold.
- A hold does not make a line open. The go that ends it applies the line.
- If the message that sets a hold on everything also says go, the go wins, and there is no hold.

A request that you would only have done another way is not open. It is the user's call. If you have a reason against it that they may not know, give it in one line with the plan, and apply the request anyway.

## 2. If nothing is open: apply

The message has no question, nothing in it is open, and no hold covers everything. Write the plan, as point 3 of step 3 says, and send it to the user before you start. Then go to step 4, without the lines that are held. Do not wait for a go.

## 3. If something is open, or a hold covers everything: answer and wait

Change nothing: no edit to a file, no commit, no push, nothing in the tracker or on the pull request, and no subagent that prepares a change. You may read the code, run a test and try an input, and you should: an answer that you checked is worth more than one from memory. One thing goes on while you wait: an event of the pull request, such as a failed check, is handled as `../work-on-issue/pull-request-events.md` says.

Reply in this order. Leave out a part that has nothing in it.

1. **Answers.** Each question in the user's order: the question in a few words, then the answer. The first sentence is the answer itself. Then what it rests on: a file and a line, a test, a command and its result. If you do not know, say so, and say what would find it out. Do not defend your work. If the question shows that something is wrong or could be better, say so plainly, and add the change to the plan as a proposal.
2. **Open on my side.** Each open request and decision: what is unclear or what it costs, the choices you see, and the one you would take. Write it so that the user can answer with a word.
3. **The plan.** Each request and each decision in one line, as you understood it: what will change, and where. The user reads it to catch a misunderstanding before the work, so do not copy their words: say what you will do. Mark each line that is not settled:
   - *proposal*: a change that you propose, from an answer. The user did not ask for it.
   - *waits*: a line that is open, or depends on one that is, with what it waits for.
   - *held*: a line under a hold. The next go applies it.
4. **The last line** says what a go will do, and names the proposals among it: "Say go, and I apply 1 to 4 and my proposal 6. 5 waits for your answer on the error text."

Then end the turn.

A line keeps its number for the whole conversation, and a new line takes the next one. A line that the user drops stays in the plan, marked as dropped. A line that is applied leaves it. Every reply that you send while you wait has the whole plan in it, so the last reply always says everything that a go will do.

### The user's next message

Sort it as in step 1. Put new requests and decisions into the plan, settle what the user's answers settle, and answer new questions. Then:

- **The user says go,** in any words ("go", "apply it", "do it"). Apply what your last line said a go applies, and each line that this message adds or settles and that is not open. Leave out the lines that it drops or holds. If the message also has a new question, the go still holds: write the answer first and send it before you start the work, so that the user reads it while you work. Hold back only the lines that the question is about.
- **The message has no go, but it tells you to work, and it leaves nothing open.** It settles a line that was open or adds a request, it has no new question, and no hold covers everything. Apply, as in step 2, without the lines that are held. If that leaves nothing to apply, change nothing, and say in a line what is still held. Without a go, apply a proposal only if the message says yes to it.
- **The message only takes note of your answers** ("ok, makes sense", "thanks"). It settles nothing and asks for nothing, so it is not a go. Apply nothing, and reply again as above: its last line says what a go will apply.
- **Something is still open, or a hold covers everything** and the message has no go. Apply nothing. Reply again as above, and wait.

A line that still waits is not applied by a go. Name it in the reply of step 5, with each proposal that you did not apply.

## 4. Apply

Everything in one round, so that the round is one commit for the code and one for the documentation, and after them only the fixes of its review.

While you apply, write nothing in the chat: the user has the plan, and the reply of step 5 says what came of it. Do not say what you are about to do or what you just did, and end a turn that only waits for a subagent without a message. Where a turn cannot end without a reply, or your tool asks you to say what you are doing, the reply is five words at most, which name what you do now, such as "Applying line 3."

- **Who writes it.** A change of a few lines you make yourself. "Words used here" in `../review-diff/SKILL.md` says what counts as one. A larger one goes to a fresh implementer with a brief, as step 4 of `../work-on-issue/SKILL.md` says, on the model that its "Models" section names. The brief has the lines of the plan word for word, without your reasons against them. You read the whole diff before you push: you answer for it.
- **Tests.** A change of behaviour changes its test, or gets one.
- **A decision that the user reversed.** Change the code and the place where the decision is recorded, in the same round. A record that still gives the old choice is a bug.
- **Docs.** `../shared/documentation.md` says when a page must change and what goes on it, and step 5 of `../work-on-issue/SKILL.md` what you do with a page in the repository and with one outside it.
- **The tracker.** A follow-up that the user takes becomes an issue, written and created as steps 2, 4 and 5 of `../create-issue/SKILL.md` say. Its other steps do not hold here: the user already said that they want the issue, and you do not stop after it. Its link goes into the reply of step 5. If that file would have you ask the user a question before you create the issue, treat the line as one that does not work as planned (below). A note for another issue is a comment on that issue.
- **A line that does not work as planned.** If a change turns out to be much larger than its line in the plan says, or to break something else, do not improvise. Leave that line out, finish the others, and report it.
- **Review.** A round that changed code is reviewed before the push, also when the change is a few lines of your own. Run `../review-diff/SKILL.md` on the round's commits, with these differences:
  - The reviewers' diff command is `git diff <the commit before the round>..HEAD`, not the diff against the base branch. They review what the round changed, not the whole pull request again.
  - The intent is the user's own words for what you applied, word for word, then the lines of the plan for it, without your reasons, and then the issue's acceptance criteria, which must still hold. So a reviewer can see where you misread the user. Give a criterion that the user agreed to change in its new form, and say that the user changed it.
  - Each prompt also says that the diff is one round of changes on top of finished work. A reviewer then judges the round against the user's words and the plan, and of the acceptance criteria only those that the round can affect, as step 3 of `reviewer.md` in that folder says.
  - A problem that the round did not cause is not fixed in it, also not a small one: the user's go did not cover it. It goes into the reply of step 5 as a proposal.
  - Where that file names the pull request body and your final reply, it means the pull request description and the reply of step 5.

  A round whose code is a few lines that you wrote yourself gets the one reviewer with the angle for a change of a few lines, as that file says. A round that changed only text, as that file defines text, gets no review: it cannot break the code, and where a person asked for the text, that person reads it. That file gives one reviewer to a change that is only text from the start, because nobody has read that one yet.

  A round that only rewords a few lines of prose gets no review either, also where that file counts the prose as code because a program passes it on or an agent reads it: a message, a help text, a prompt, rules for agents. Configuration is not prose, and neither is a change that adds or removes a rule. Read each new sentence against what it must agree with: the code, the documentation, and the other copy where the text lives in two places. Then quote each new sentence in the reply of step 5, so that the user reads it there.
- **Checks and push.** Run the checks and push as "Before a push" in `../open-pr/SKILL.md` says.
- **The pull request description.** Correct each line that the round made false. If the user changed an acceptance criterion, say so there, with the old and the new form. Add a line on the round's review under "How it was verified": how many rounds ran, what they found, what you applied, and each finding that you did not apply.

## 5. Reply

Head the reply `Applied`. It is not a second handoff: it says only what changed since the user's message.

1. Each line of the plan that you applied, with its number, what changed in a few words, and its commit or its link.
2. Each line that you did not apply, with the reason: a proposal with no answer, a line that waits, a line that is held, a line that did not work as planned. Then each new proposal: a problem that the review found and the round did not cause.
3. The checks you ran, with their results, and each check that you did not run again because the round could not affect it. Then the review: how many rounds ran, what they found, what you applied, and each finding that you did not apply, with the reason.

Then end the turn. The user's next message is handled the same way, from step 1.

## Without a pull request

The same order holds for any finished work that the user reviews in the chat: answer, plan, wait, apply. What step 4 says about the pull request and the tracker applies only where there is one. Commit only where the work is already committed, and push only where it is already pushed. New code is reviewed there too. Where the round is not committed, no git command shows what it changed: before the round, copy the files that it will change to a folder outside the repository, and give the reviewers of each review round a diff against that copy. Tell them that the change is not committed, so that they copy the working tree for their probes.

## Do not

- Do not apply a part of the plan while a question is open, also not the part that looks safe, unless the user said go. One round is cheaper than two, and an answer may change that part.
- Do not ask for a go when a message with requests leaves nothing open and no hold covers everything. That message was the go.
- Do not take a go as a yes to more than your last line named and the message itself adds or settles: not to a line that still waits, and not to a change that you thought of after it.
- Do not merge, and do not turn on auto-merge. The owner merges.
