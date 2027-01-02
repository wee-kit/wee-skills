# Your tool

What the skills of this set need from the tool you run in, and what to do where it lacks something. The skills state one path. A fact about one tool has its home here, in that tool's section, and not in a skill.

## Subagents and models

There are three tiers of model: a mid tier (Sonnet, Terra or an equivalent), a higher tier (Opus, Sol or an equivalent) and the frontier class above it (Fable, Astra or an equivalent).

- **The implementer** runs one tier below you, and never below the mid tier.
- **Reviewers and every other subagent** run on your own model, and never above the higher tier.
- **Effort** is your own.

So no subagent runs on a frontier-class model, unless the user said so.

Each task gets a fresh subagent: a brief, a review round, a fix round. Continue one only where a step says so. Where your tool can keep a subagent from changing the repository while it still runs commands in a folder of its own, do that for reviewers.

## Where your tool lacks something

- **It cannot do a small thing that a step asks for:** choose a model or an effort, tell which model you run on, limit a subagent to reading, rename a session. Leave that to the tool and go on. Do not ask the user to do it.
- **It has no subagents.** Write the code yourself, as the end of step 4 of `../work-on-issue/SKILL.md` says, and review it yourself, as "Without subagents" in `../review-diff/SKILL.md` says.
- **It cannot continue a subagent.** Where a step sends an answer to the same subagent, start a fresh one with the same brief and your answer. Tell it if the working tree holds the unfinished work of the one before: it reads that first and keeps what fits. Where a step asks a reviewer for a missing probe, the finding stays without one.
- **It does not deliver the events of a pull request to the session.** Do not watch the pull request. The handoff says so.
- **It gave the session a branch of its own,** such as `claude/...`. Still use the name that the skills give: they are the user's instruction to push to that name. Only if that push is refused, push to the tool's branch, and comment its name on the issue, so that the branch can be found.
- **It has rules of its own for an event of a pull request.** Follow them too. Where they are stricter, they win. Whether the watch starts is not such a rule: the skill decides that.
- **Its sandbox refuses a command.** For GitHub, `github.md` in this folder has commands that also work where a sandbox refuses GitHub's GraphQL API.

## Claude Code

A section like this one holds the facts about one tool, for the session and for its subagents.

- **A subagent never waits longer than four minutes in one call,** so no `sleep` above 240 seconds. Claude Code keeps what a subagent has read ready for five minutes, and after a longer silence reads all of it again at the full price. Send a long run to the background with its output in a file, and look at the file every four minutes at most.
- **A cloud session can subscribe to a pull request's activity.** That is the way to watch a pull request there.
