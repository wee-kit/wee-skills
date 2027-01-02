# wee-skills

Skills that let coding agents carry a piece of work from a ticket to a pull request that is ready for your review. They work in Claude Code, Codex and Cursor, with any language and any stack.

## Why

Once a project is designed, most of what follows is routine: write the ticket, plan the change, write the code and its tests, review it, update the docs, describe the pull request. These skills hand that routine to agents and keep you for the two things that need you: deciding what to build, and reviewing the result.

- **You say what you want, an agent writes the ticket.** It finds the docs and the code the work needs, and writes acceptance criteria that can be checked.
- **Agents do the work without stopping to ask.** One session plans the change and answers for the result. A subagent writes the code and its tests. Three reviewers that have not seen the author's reasoning try to break it, and what they find is fixed. When a question comes up that the ticket does not settle, the agent decides and keeps going, and the handoff tells you what it chose and what it costs if that is wrong.
- **You review one pull request, and it is ready for that.** It has already been reviewed. Its description tells you in a few lines how the product changed: what is new, and what behaves differently. Then it lists the places in the code to read with care, each with a link, why it is there and what to check: what is risky, what is not straightforward, and what is hard to fix later. The agent's last message starts with what needs you: what is not done, what it decided, what it proposes next.
- **Your questions are answered before your changes are made.** You answer the handoff with what you want changed and what you want to know, in one message. The agent answers first and waits for your go, so you do not sit through an hour of fixes to learn why it chose something.

Three skills start from what you say. The other two run inside them.

| You say | What starts | What the agents do |
|---|---|---|
| "Break this design into tickets", or "Create a ticket for …" | `create-issue` | Write tickets that a session can work from alone, in the order to work on them. |
| "Work on #42", or "Work on the next ticket" | `work-on-issue` | Plan, implement, test and update the docs. Then it runs `review-diff`, where three reviewers check the change and what they find is fixed, and `open-pr`, which opens the pull request and hands off to you. After that it watches the pull request and fixes failed checks and review comments. |
| "Rename X, drop follow-up 2, and why did you choose Y?", after a handoff | `address-feedback` | Answer your questions and change nothing, list what you asked for as a numbered plan, and wait for your go. A message that leaves nothing open is applied at once. |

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

**Tickets.** For a breakdown, `create-issue` writes one ticket per outcome, each small enough for one pull request, and links each to the tickets it waits for. It replies with the tickets in the order to work on them, or for a single ticket with its link and its acceptance criteria. If a single ticket looks like several, it proposes the split and waits for your answer.

**The work.** Where you name no ticket, `work-on-issue` chooses one, tells you which and why, and starts. It names the session after the issue, such as `[#42] Rate limit the login endpoint`, where your tool lets a session rename itself. It tells you in a few lines that it takes the ticket and what the outcome will be, does the work, and ends with a pull request and a handoff. In between it [writes only progress lines of a few words](skills/shared/ground-rules.md), which you can pass over, unless the ticket has to wait for another one or the work cannot go on without you.

**The handoff.** It is short, because you may have ten of them to read. After the pull request's link and a line on whether the session goes on watching it, two lines say what a person can do now and how the work stands. Then comes [one list of what needs your judgement](skills/open-pr/handoff-template.md), and each point starts with the reason it is there: something is not done, a decision is hard to change later, changes what users see, departs from the ticket or was a close call, the agent proposes a follow-up, or docs elsewhere are now outdated. Each point is three sentences at most. Where the agent is unsure whether a point needs you, it lists it. Smaller decisions are one line of titles, and what the agent fixed beyond the ticket is in the pull request only, unless it came out larger than the skills allow. The last line says how to answer.

**Your answer.** Send the changes you want, your decisions and your questions in one message. `address-feedback` starts when you answer a handoff in the chat, or review other finished work of the agent there:

```
Rename the setting to login_rate_limit and open follow-up 2 as a ticket. Why is the limit per address and not per account?
```

It replies with the answers, then the plan with a number on each line, then what a go will apply. A plan line can also be a change the agent proposes because your question showed a problem. Answer with "go", "go without 3", or more changes and questions. A bare "ok" is not a go: the agent asks once more. When nothing still waits for your answer, and your message has no question and no request that is unclear, contradicts another one or has a cost you may not have seen, the agent applies it without asking, and ends with a short reply headed `Applied`. Changes to the code are reviewed before they are pushed, apart from a rewording of a few lines, which the reply quotes for you to read. A commit runs only the checks that it can affect. Say "don't start yet" if more is coming.

**Review and merge.** Review the pull request. What you ask for in a review, and a check that fails, the agent fixes by itself where its tool delivers the pull request's events. It asks you first when a request is unclear or goes beyond the ticket. Merge it, and take the next ticket.

`review-diff` and `open-pr` run inside `work-on-issue`, and `address-feedback` uses them too. They add nothing to a conversation until they are called, and you can call them alone: `review-diff` to get a branch reviewed, `open-pr` to open a pull request for it.

| Tool | Installed as a plugin | Installed as files |
|---|---|---|
| Claude Code | `/wee-skills:review-diff` | `/review-diff` |
| Cursor | Type `/` and pick the skill | `/review-diff` |
| Codex | `$review-diff`, or pick it from `/skills` | The same |

The flow can go one step further. Add an automation that starts a session with "Work on the next ticket" when a pull request merges (ChatGPT Dot or Claude Duet, for example), and a list of tickets becomes a queue that works through itself, with you as its reviewer.

## Good to know

- **Your project's instruction file does half the work.** The skills name no language and no build tool: they read how code and tests are written, and which commands check a change, from the file your agent loads (`AGENTS.md`, `CLAUDE.md` or the like), in a project with git, an issue tracker and pull requests. Your project [wins over the skills](skills/shared/ground-rules.md) on those points, on how branches and commits are named, on where a decision is recorded, and point by point over the [code conventions](skills/shared/code-conventions.md) that the agents follow by default. The order of work, the templates and what the agents never do, such as merging, hold in every project, and the agent tells you where your file says otherwise.
- **Tickets move by themselves.** `work-on-issue` moves a ticket to "In progress" when it starts and to "In review" when the pull request is open, in [whatever way your tracker shows state](skills/shared/tracker.md), and tells you when it could not. It comments that it started only where the ticket cannot show that state, or where it chose the ticket itself. It also comments when it cannot finish, leaves a note for a later ticket on that ticket, and never closes a ticket.
- **The next ticket is chosen by a [fixed order](skills/work-on-issue/next-issue.md).** A ticket counts only when nobody has started it, it is not assigned to someone else, nothing marks it as blocked or on hold, and every ticket it depends on is merged or has an open pull request. You can narrow it ("the next one in the 1.2 milestone"), and if no ticket is ready, the agent tells you what each waits for and stops.
- **Branches are named after the ticket,** such as `42-rate-limit-login`, unless your project's instructions say how to name a branch. The agent [uses this name](skills/shared/tools.md) also where its tool gave the session a branch of its own, and falls back to that one only if the push is refused.
- **A ticket need not wait for the one before it.** If it depends on a ticket that is not merged yet, the agent builds on the branch of that ticket's open pull request and opens a stacked pull request, which you merge after the first. If there is no pull request yet, the agent [waits without asking](skills/work-on-issue/unmerged-dependency.md) and starts by itself once one is open, where its tool has a way to watch for it. It tells you in a line when it starts to wait and when the work starts.
- **The pull request is watched after the handoff,** where the tool delivers its events by itself, as Claude Code's cloud sessions do, and never on a timer: where a timer is the only way, it is not watched, and the handoff says so. A failed check, a review or a comment wakes the session, and it [fixes what its branch caused](skills/work-on-issue/pull-request-events.md), has a fix to the code reviewed, pushes, and tells you. It takes a request for a change only from you or from someone who may write to the repository.
- **A ticket takes several agents.** One implementer and three reviewers run beside the session you talk to, and [the review](skills/review-diff/SKILL.md) takes four rounds at most, with one reviewer in each later one. [Where the tool lets the session choose](skills/shared/tools.md), the implementer runs one tier below your session's model and never below a mid-tier model such as Sonnet or Terra, and reviewers run on your session's model and never on a frontier-class model such as Fable or Astra unless you say so, all at your session's effort. A change that adds or changes at most 10 lines of code, tests not counted, with no new file, type or public function, costs less: the session writes it itself, and its first review round has one reviewer.
- **Agents never merge.** You do. They also open no issues you did not ask for: follow-ups are [proposed in the handoff](skills/open-pr/handoff-template.md), and you decide which become tickets.
- **Tickets and pull request descriptions follow the skills' own templates,** also in a project that has its own: the [issue template](skills/create-issue/issue-template.md) and the [pull request template](skills/open-pr/pull-request-template.md).
- **GitHub is the host with commands spelled out,** in [`shared/github.md`](skills/shared/github.md) and [`shared/github-issues.md`](skills/shared/github-issues.md). On another host the agent uses whatever tool its session has.
- **A few steps are scripts,** in [`shared/scripts`](skills/shared/scripts): the copy of the tree that a reviewer runs its probes in, the break of the code that shows a test can fail, the link into a pull request's diff, and a check of the description's form. They need `bash`, `git` and the tools that every Unix system has, such as `awk`.
- **What your tool cannot do is in one place.** [`shared/tools.md`](skills/shared/tools.md) says what the skills do where a tool has no subagents, cannot choose a model or does not deliver a pull request's events, and holds the facts about one tool, such as how long a subagent in Claude Code may wait.
- **To change the skills,** read [AGENTS.md](AGENTS.md): what the set is for, the test that a new rule must pass, and where a rule goes. `bash scripts/check.sh` checks the word limit of each file, the files that the skills name, and the scripts.
