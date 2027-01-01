# wee-skills

Skills that let coding agents carry a piece of work from a ticket to a pull request that is ready for your review. They work in Claude Code, Codex and Cursor, with any language and any stack.

## Why

Once a project is designed, most of what follows is routine: write the ticket, plan the change, write the code and its tests, review it, update the docs, describe the pull request. These skills hand that routine to agents and keep you for the two things that need you: deciding what to build, and reviewing the result.

- **You say what you want, an agent writes the ticket.** It finds the docs and the code the work needs, and writes acceptance criteria that can be checked.
- **Agents do the work without stopping to ask.** One session plans the change and answers for the result. A subagent writes the code and its tests. Three reviewers that have not seen the author's reasoning try to break it, and what they find is fixed. When a question comes up that the ticket does not settle, the agent decides, tells you at once, and keeps going.
- **You review one pull request, and it is ready for that.** It has already been reviewed. Its description tells you where to spend your attention: what is risky, what needs your judgement, what is safe to skim. The agent's last message starts with what needs you: what is not done, what it decided, what it proposes next.
- **Your questions are answered before your changes are made.** You answer the handoff with what you want changed and what you want to know, in one message. The agent answers first and waits for your go, so you do not sit through an hour of fixes to learn why it chose something.

Three skills start from what you say. The other two run inside them.

| You say | What starts | What the agents do |
|---|---|---|
| "Break this design into tickets", or "Create a ticket for …" | `create-issue` | Write tickets that a session can work from alone, in the order to work on them. |
| "Work on #42", or "Work on the next ticket" | `work-on-issue` | Plan, implement, test and update the docs. Then it runs `review-diff`, where three reviewers check the change and what they find is fixed, and `open-pr`, which opens the pull request and hands off to you. After that it watches the pull request and fixes failed checks and review comments. |
| "Rename X, drop follow-up 2, and why did you choose Y?", after a handoff | `address-feedback` | Answer your questions and change nothing, list what you asked for as a numbered plan, and wait for your go. A message that leaves nothing open is applied at once. |

The usual way to work:

1. **Design.** Write down what you want to build, alone or with an agent.
2. **Break it down.** Ask for the design to be broken into tickets. `create-issue` writes one ticket per outcome, each small enough for one pull request, and links each to the tickets it waits for.
3. **Work on a ticket.** Tell an agent to work on one. It ends with a pull request and a handoff.
4. **Read the handoff.** It is not a summary of what was done. It starts with what needs you: what is not finished, each decision the agent took for you and how to undo it, the follow-ups it proposes, and the docs elsewhere that are now outdated. Some of that is in no other place.
5. **Answer it.** Send the changes you want, your decisions and your questions in one message. Read the answers and the plan, and say go.
6. **Review and merge.** Review the pull request. What you ask for in a review, and a check that fails, the agent fixes by itself where its tool delivers the pull request's events. Merge it, and take the next ticket.

The aim is the most autonomy for the least input. After the design, your input is a sentence per ticket, and an answer to the handoff and a review per pull request.

It can go one step further. Add an automation that starts a session with "Work on the next ticket" when a pull request merges (ChatGPT Dot or Claude Duet, for example), and a list of tickets becomes a queue that works through itself, with you as its reviewer.

## Install

Install it as a plugin. Where you install it decides which sessions see it. A plugin installed with a command lives on your computer, and a cloud session never sees your computer: it takes its plugins from your account or your workspace.

**Claude Code**

On your computer:

```
/plugin install wee-skills --marketplace wee-kit/wee-skills
```

Before version 2.1.275, run `/plugin marketplace add wee-kit/wee-skills` and then `/plugin install wee-skills@wee-kit`.

For cloud sessions, add the repository on claude.ai under Customize, Plugins: choose Add, then Add marketplace, then add the plugin, and start a new session.

**Codex**

On your computer:

```
codex plugin marketplace add wee-kit/wee-skills
codex plugin add wee-skills@wee-kit
```

Codex cloud does not see that install. Cloning this repository in an environment's install script does not make it load the skills either. For cloud tasks there are two ways:

- A workspace admin imports the repository as a marketplace, under Admin, Plugins, Add, Import marketplace. Then install `wee-skills` in the Plugins tab and start a new cloud chat.
- Without an admin, commit the folders under `skills/` into the project's `.agents/skills/`, as described below. Codex cloud loads the skills a repository carries.

**Cursor**

In Customize, import the repository from GitHub and install `wee-skills`. Cloud agents load the plugins installed for your account.

**Without a plugin**

Copy the folders under `skills/` into a skills folder your tool reads, and keep them side by side:

| Tool | For one project | For all your projects |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `.agents/skills/` or `.cursor/skills/` | `~/.agents/skills/` or `~/.cursor/skills/` |

Folders committed to a project come with every clone, so they work in cloud sessions. Folders in your home folder do not.

## Use

Three skills start on their own when your request fits. Say it in your own words:

```
Break docs/design.md into tickets.
```

```
Create a ticket for rate limiting on the login endpoint.
```

```
Work on #42.
```

```
Work on the next ticket.
```

`create-issue` replies with the ticket's link and its acceptance criteria, or for a breakdown with the tickets in the order to work on them. Where you name no ticket, `work-on-issue` chooses one, tells you which and why, and starts. It names the session after the issue, such as `[#42] Rate limit the login endpoint`, where your tool lets a session rename itself. It tells you what it understood, does the work, and ends with a pull request and a handoff. The handoff's second line says whether the session goes on watching the pull request. Its last line says how to answer it.

`address-feedback` starts when you answer a handoff in the chat, or review other finished work of the agent there:

```
Rename the setting to login_rate_limit and open follow-up 2 as a ticket. Why is the limit per address and not per account?
```

It replies with the answers, then the plan with a number on each line, then what a go will apply. A plan line can also be a change the agent proposes because your question showed a problem. Answer with "go", "go without 3", or more changes and questions. When your message leaves nothing open, the agent applies it without asking, and ends with a short reply headed `Applied`. Say "don't start yet" if more is coming.

The other two run inside those. They add nothing to a conversation until they are called, and you can call them alone: `review-diff` to get a branch reviewed, `open-pr` to open a pull request for it.

| Tool | Installed as a plugin | Installed as files |
|---|---|---|
| Claude Code | `/wee-skills:review-diff` | `/review-diff` |
| Cursor | Type `/` and pick the skill | `/review-diff` |
| Codex | `$review-diff`, or pick it from `/skills` | The same |

## Good to know

- **Your project's instruction file does half the work.** The skills name no language and no tool. They read how code and tests are written, and which commands check a change, from the file your agent loads (`AGENTS.md`, `CLAUDE.md` or the like). The better that file, the better the result. That file wins over the skills on how code and tests are written, which commands check a change and how branches and commits are named. The order of work, the templates and what the agents never do, such as merging, hold in every project: where your file says otherwise, the agent follows the skills and tells you. A project also needs git, an issue tracker and pull requests.
- **The agents follow a short set of code conventions by default:** [`skills/shared/code-conventions.md`](skills/shared/code-conventions.md). It covers names, comments, no rule written twice, no fixed set of values passed around as free text, error messages and new dependencies. Where your project contradicts one of them, in its instructions, its linter, the conventions of its language or its existing code, your project wins on that point, and the rest still holds.
- **Tickets move by themselves.** `work-on-issue` moves a ticket to "In progress" when it starts and to "In review" when the pull request is open, in whatever way your tracker shows state: a status field, a board column or a label. On GitHub it looks first at the issue's own status. It uses the states the tracker already has, and tells you when it could not move a ticket. It comments on a ticket that it started only where the ticket cannot show that state. A ticket that it chose itself also gets a comment that it took it. It never closes a ticket.
- **The next ticket is chosen by a fixed order.** A ticket counts when nobody has started it, it is not assigned to someone else, nothing marks it as a draft, blocked or on hold, it is a piece of work and not a ticket that only groups others, and every ticket it depends on is merged or has an open pull request that the agent can build on without asking. Among those, your tracker's own order decides first: a priority, then "Todo" before "Backlog", then the earlier milestone, then the position under a parent ticket. Then a ticket that needs no stacking, then the one that more tickets wait for, then the lowest number. You can narrow it: "the next one in the 1.2 milestone". The agent marks the ticket as started and comments on it before it reads on. If two sessions choose the same ticket at the same moment, the one whose comment came first keeps it, and the other chooses again. If no ticket is ready, it tells you what each waits for and stops.
- **Branches are named after the ticket.** Where your project's instructions say how to name a branch, the agent follows them. Otherwise the name is the ticket's number and two or three words, joined with `-`, such as `42-rate-limit-login`. The agent uses this name also where its tool gave the session a branch of its own, and falls back to that one only if the push is refused.
- **A ticket need not wait for the one before it.** If a ticket depends on one that is not merged yet, the agent builds on the branch of that ticket's open pull request and opens a stacked pull request, which you merge after the first. If that ticket has no pull request yet, the agent waits without asking and starts by itself once one is open. Where its tool delivers no events for that, a script in the background checks every 5 minutes. Where that is not possible either, the agent checks every 30 minutes.
- **The pull request is watched after the handoff.** The session subscribes to the pull request's events as soon as it is open. A failed check, a review or a comment wakes it, and it fixes what its branch caused, has a fix to the code reviewed, pushes, and tells you. It answers a question on the pull request and changes nothing for it. It takes a request for a change only from you or from someone who may write to the repository, and reports what anyone else asks for. It asks you first when a review would make the pull request larger than the ticket. It does this only where the tool delivers the events by itself, as Claude Code's cloud sessions do. It never checks on a timer: where a timer is the only way, the pull request is not watched, and the handoff says so.
- **Feedback in the chat waits for your go, and its code is reviewed.** A message with no question can still wait: the agent asks you back when a request is unclear, contradicts another one, or has a cost you may not have seen, such as an acceptance criterion that would no longer hold. A request it would have done another way it applies, with its reason in a line. A bare "ok" after its answers is not a go: it asks once more. A round that changes code is reviewed by `review-diff` before it is pushed, by one reviewer when the change is a few lines. A fix for a review on the pull request itself, or for a failed check, is reviewed by the same rule.
- **The review ends by itself.** `review-diff` runs four rounds at most, and usually two or three. The first is the three reviewers on the whole change. Each later one is a single reviewer that checks only the fixes of the round before: is each finding closed, and did the fix break anything. The first two rounds fix every blocker and should-fix. The third fixes only blockers, and comments and docs. A fourth runs only to check a blocker fixed in the third, and fixes nothing: a fix that it shows to have broken something is taken out again. The review is over as soon as a round leaves no code to fix, so every fix to the code made during the review is checked by a reviewer. Everything left open is in the handoff.
- **A small change gets a small review.** A change of a few lines adds or changes at most 10 lines of code, tests not counted, with no new file, type or public function. The session writes it itself, with no implementer, and it gets one reviewer, who tries only what the change touches and what calls it. Every command of a reviewer runs under a time limit, so one that hangs costs minutes and not the whole review. A probe that a reviewer could not finish is named in the pull request as not run.
- **One commit per step.** The implementer makes one commit for the ticket. The docs change, the code fixes of a review round and each fix beyond the ticket are one more commit each. Where your project's hook runs the checks on every commit, each commit takes as long as the checks, so few commits keep a ticket short. Say so if you want more.
- **Docs hold what a reader acts on.** Docs in the repository are updated in the same pull request. Docs that live elsewhere, such as a wiki, are not touched: the handoff lists what became outdated there. A page gets the rule that its reader meets, not each case of it. How the code stores something inside goes in a comment, and an edge case in a test. A decision goes on a page only when its reader meets the rule and the reason changes what they do. The reviewers also look for sentences that a page should not have.
- **A check that cannot run does not block the pull request.** Neither does one that fails the same way on the base branch. The exception is such a check in a commit hook: the agent never skips a hook, so the work stays uncommitted and it tells you. The agent changes no code to get around it, and the pull request and the handoff say which check it was, with what it printed.
- **Agents never merge.** You do. They also open no issues you did not ask for: follow-ups are proposed in the handoff, and you decide which become tickets.
- **A ticket takes several agents.** One implementer and three reviewers run beside the session you talk to. The implementer runs one tier below your session's model, and never below a mid-tier model such as Sonnet or Terra. Reviewers run on your session's model, and never on a frontier-class model such as Fable or Astra unless you say so. All run at your session's effort. A ticket of a few lines has no implementer, and one reviewer in its first round.
- **Tickets and pull request descriptions follow the skills' own templates,** also in a project that has its own.
- **GitHub is the host with commands spelled out.** On another host the agent uses whatever tool its session has.
