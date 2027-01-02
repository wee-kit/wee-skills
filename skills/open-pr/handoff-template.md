# The handoff

For step 3 of `SKILL.md` in this folder. The reader is the author of the work, who decides whether it can go to a reviewer. They run several sessions at once, have not followed this one, and do not know the code. So the handoff says in a few lines what was done, and then everything that needs their judgement. What is neither is left out: it is in the pull request or in the repository.

When you are unsure whether a point needs the author, it does. A point too many costs them a few seconds. A point that is missing costs them a decision that they never got to take.

Fill this in. Delete each part in angle brackets that has nothing in it, with its line.

```
**Handoff**

<The pull request's address> for <the issue's number and title>. It <closes the issue | is part of the issue>.
<This session watches the pull request and fixes what comes up. | This session does not watch the pull request: why.>

<The outcome, in one line: what a person can do, or what stops going wrong, once this is merged. Plain words, no names from the code.>
<How the work stands, in one line: whether every acceptance criterion is met, which checks passed, how many rounds the review took, and whether anything below needs the reader.>

**Needs your judgement**

1. **<Label>: <what you chose, or what is not done>.** <Why, in one or two sentences.>

Also decided: <every other decision you took, each in a few words and with no reason>.

Notes: <a link to each note that you left on another issue>.

Send the changes you want and your questions in one message. I answer the questions first, and apply the changes when nothing is open, or when you say go.
```

## The list

One numbered list, with no groups and no limit. A point is on it when one of these labels fits, and it starts with that label:

- **Not done:** an acceptance criterion that is not met, or that nothing shows to be met. A check that fails or could not run. A blocker or a should-fix of the review that you did not apply. A probe that a reviewer could not run or finish, with what is not shown without it. A commit of fixes to the code that no reviewer read. The issue's state, if you could not move it. Not a nit that you did not apply, and not a run of CI that had not ended when you pushed.
- **Hard to change later:** a decision that costs more to change after the merge than now, because a client, a caller outside the repository or stored data would have to change with it.
- **Changes what users see:** a decision about what a user or a client sees or can do, which the issue and the project's documents did not settle.
- **Departs from the issue:** you did something other than what the issue's text says.
- **Against the project's instructions:** a skill of this set had you do something that the project's instructions say otherwise, such as use this set's template. The owner settles it.
- **Close call:** a decision of any kind where you were unsure between two options.
- **Recorded decision:** a decision that the project records and that you think should change. You did not change it.
- **Follow-up:** an issue that you would open, not opened. Search the tracker's open issues first: what an open issue already covers is left out.
- **Outdated docs elsewhere:** a documentation page outside the repository that the change made outdated. You did not change it.

A point is three sentences at most. The first is in bold and follows the label. The others say why:

- **For a decision:** the alternative, why you did not take it, and what it costs if you are wrong.
- **For "Not done":** the reason, and what is not shown without it.
- **For a follow-up:** why it matters, and what you would do.
- **For a page:** where it is, and what it should say.

```
1. **Hard to change later: the address of a workspace holds its slug, not its id.** The command line already takes the slug, and a slug never changes. If that is wrong, every client changes its addresses.
```

Name a thing by what it does, and write each point so that the reader can agree or disagree without asking you. Leave out where a decision is recorded and how to undo it.

"Not done" comes first. Then the decisions, the one that costs most if it is wrong first. Then the follow-ups and the pages. If no label fits anything, write "Nothing needs your judgement." in place of the list.

## What is not in it

- **A problem that you fixed beyond the issue.** The pull request names it. Only one that took the extras past what `../work-on-issue/SKILL.md` allows is a point: "Departs from the issue".
- **Something that you saw and did not fix.** It is a follow-up, or it is left out.
- **What works now, with its evidence.** The outcome says it, and the pull request shows it.
