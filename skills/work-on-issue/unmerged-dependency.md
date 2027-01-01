# An issue that depends on one that is not merged

For `SKILL.md` in this folder, when an issue that yours depends on is not merged yet. The steps that this file names by number are steps of that file.

Your work then needs code that the default branch does not have. Find that issue's open pull request: one that says it closes the issue or is part of it, one whose branch starts with the issue's number, or one whose branch a comment on the issue names. A pull request that only mentions the issue is not it.

- **It has an open pull request.** Build on its branch. That branch is your base branch: you make your branch from it, and your pull request will target it and show only your own work (a stacked pull request). Tell the user in a line which issue is not merged and which branch you build on. Do not wait for an answer. Never commit to that branch: a problem you find in it goes in your final reply.
- **It has none.** You cannot start yet. A branch with no pull request is work that is not finished: do not build on it. Do not ask: wait for the pull request, and start by yourself as soon as it is open.
  - Watch for it in the first of these ways that your tool has:
    1. Events that the tool delivers to this session, such as a subscription to the repository's new pull requests.
    2. A script that runs in the background, checks every 5 minutes and ends when the pull request is open, so that its end wakes this session. It must keep running after the turn ends. If the tool stops it before that, start it again. For GitHub, "Waiting for the pull request of another issue" in `../shared/github.md` has the script.
    3. A check that you make yourself, every 30 minutes: a schedule, or a one-time check that sets the next one where the tool allows no schedule that short.
  - The rule against timers in step 9 is about your own pull request, not about this wait. This wait ends by itself when the pull request is open. A watch on your own pull request has no end that you control.
  - Tell the user in a line or two which issue you wait for and how you watch. Then end the turn. If your tool has none of the three, say so and stop.
  - A check that finds no pull request yet tells the user nothing new. Write nothing for it. Where the turn cannot end without a reply, the reply is one line, such as "Still waiting for #41."
  - When the pull request is open, or the issue was merged in the meantime, end the script or the timer, and tell the user in a line that the work starts now, and on which branch. Then read the issue again and go on from here.
  - Until you start, do not move the issue and do not comment that you started.
- **Several are not merged.** If their branches are stacked on each other, build on the top one. If they are not, ask the user which one to build on: a branch has one base. If one of them has no pull request yet, wait for it first.
