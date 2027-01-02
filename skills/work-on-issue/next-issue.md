# Choosing the next issue

For `SKILL.md` in this folder, when the user names no issue. The steps that this file names by number are steps of that file.

"Work on the next ticket" leaves the choice to you. Choose and start. Do not ask which one. The start message is written here, at the claim, and not in step 1.

1. **Scope.** If the user named a group ("the next one in the 1.2 milestone", "the next bug"), only that group counts. Otherwise every open issue of the tracker does.
2. **Candidates.** An open issue is a candidate unless one of these holds:
   - Work on it has started: its state says so, a comment from an agent says so, or it has an open pull request.
   - It is assigned to someone, unless you know that this is the user.
   - Its state or a label says that it is not to be worked on yet: a draft, blocked, on hold, waiting for a decision.
   - It is not a piece of work: an issue that only groups others, a question, a discussion.
3. **Ready.** A candidate is ready when step 2 ("Branch") can start on it without waiting and without asking. Every issue it depends on is merged, or those that are not merged have open pull requests: one of them, or several that are stacked on each other. The paragraph of `unmerged-dependency.md` in this folder that begins "Your work then needs code" says which pull request is an issue's. Read what a candidate depends on from its "Depends on" part and from the tracker's links that say one issue blocks another. A link to a parent issue is not such a link.
4. **Order.** Among the ready candidates, the first of these that tells two apart decides:
   1. The tracker's own order, where it has one, in this order: a priority, then a state that means next ("Todo") before one that means later ("Backlog"), then the earlier milestone, with an issue that has none last, then the position under a parent issue or on a board.
   2. One whose dependencies are all merged comes before one that builds on an open pull request.
   3. The one that more open issues wait for.
   4. The lowest number: the issues of a breakdown are created in the order to work on them.
5. **Claim it** before you read on. A second session may choose at the same moment, and the order gives it the same issue.
   - Read the issue's state and its comments once more. If work on it has started by now, choose again without it.
   - Comment on the issue that you take it, and move it to the state that means work has started, as "Moving an issue" in `../shared/tracker.md` says.
   - Then read the comments again. If another session's comment that it takes the issue stands before yours, the issue is theirs. Take your comment back: delete it, or say in a second comment that you do not take the issue. Leave the state as it is, and choose again without that issue.
6. **Write the start message now,** right after the claim and before any other tool call: you have read the issue, and the user does not know yet which one you took. Step 1 ("Read") says what it holds. Here it takes one or two more lines: why this issue came first, and each issue that would have come before it but is not ready, with what it waits for.
7. Go on with step 1 ("Read"). Its start message is written.

If no candidate is ready, do not start one and do not wait: tell the user what each candidate waits for, and stop. If there is no candidate, say so. For GitHub, "Choosing the next issue" in `../shared/github-issues.md` has the commands.

If step 1 shows, before you made a branch, that you cannot work on the issue after all, give it back: move it to the state it had, take your comment back, and choose again without it. The start message of the issue you take then says in a line which issue you gave back and why.
