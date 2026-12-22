# wee-skills

Skills that let coding agents carry a piece of work from a ticket to a pull request that is ready for your review. They work in Claude Code, Codex and Cursor, with any language and any stack.

## Why

Once a project is designed, most of what follows is routine: write the ticket, plan the change, write the code and its tests, review it, update the docs, describe the pull request. These skills hand that routine to agents and keep you for the two things that need you: deciding what to build, and reviewing the result.

- **You say what you want, an agent writes the ticket.** It finds the docs and the code the work needs, and writes acceptance criteria that can be checked.
- **Agents do the work without stopping to ask.** One session plans the change and answers for the result. A subagent writes the code and its tests. Three reviewers that have not seen the author's reasoning try to break it, and what they find is fixed. When a question comes up that the ticket does not settle, the agent decides, tells you at once, and keeps going.
- **You review one pull request, and it is ready for that.** It has already been reviewed. Its description tells you where to spend your attention: what is risky, what needs your judgement, what is safe to skim. The agent's last message starts with what needs you: what is not done, what it decided, what it proposes next.

| Step | Who | Skill |
|---|---|---|
| Say what you want | You | |
| Write the ticket | An agent | `create-issue` |
| Plan, implement, test, update the docs | An agent and its implementer | `work-on-issue` |
| Review, and fix what the review finds | Three reviewer agents | `review-diff` |
| Open the pull request and hand off | An agent | `open-pr` |
| Review and merge | You | |

The aim is the most autonomy for the least input. After the design, your input is a sentence per ticket and a review per pull request.

It can go one step further. Add an automation that starts a session on the next ticket when a pull request merges (ChatGPT Dot or Claude Duet, for example), and a list of tickets becomes a queue that works through itself, with you as its reviewer.

## Install

Install it as a plugin. A plugin is tied to your account, so it also reaches cloud sessions, which never see the files on your computer.

**Claude Code**

```
/plugin install wee-skills --marketplace wee-kit/wee-skills
```

Before version 2.1.275, run `/plugin marketplace add wee-kit/wee-skills` and then `/plugin install wee-skills@wee-kit`. For cloud sessions, add the repository on claude.ai under Customize, Plugins: choose Add, then Add marketplace, then add the plugin.

**Codex**

```
codex plugin marketplace add wee-kit/wee-skills
```

Then run `/plugins` and install `wee-skills`.

**Cursor**

In Customize, import the repository from GitHub and install `wee-skills`.

**Without a plugin**

Copy the folders under `skills/` into a skills folder your tool reads, and keep them side by side:

| Tool | For one project | For all your projects |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `.agents/skills/` or `.cursor/skills/` | `~/.agents/skills/` or `~/.cursor/skills/` |

Folders committed to a project come with every clone, so they work in cloud sessions. Folders in your home folder do not.

## Use

Two skills start on their own when your request fits. Say it in your own words:

```
Create a ticket for rate limiting on the login endpoint.
```

```
Work on #42.
```

`create-issue` replies with the ticket's link and its acceptance criteria. `work-on-issue` tells you what it understood, does the work, and ends with a pull request and a handoff.

The other two run inside `work-on-issue`. They add nothing to a conversation until they are called, and you can call them alone: `review-diff` to get a branch reviewed, `open-pr` to open a pull request for it.

| Tool | Installed as a plugin | Installed as files |
|---|---|---|
| Claude Code | `/wee-skills:review-diff` | `/review-diff` |
| Cursor | Type `/` and pick the skill | `/review-diff` |
| Codex | `$review-diff`, or pick it from `/skills` | The same |

## Good to know

- **Your project's instruction file does half the work.** The skills name no language and no tool. They read how code and tests are written, and which commands check a change, from the file your agent loads (`AGENTS.md`, `CLAUDE.md` or the like). The better that file, the better the result. A project also needs git, an issue tracker and pull requests.
- **Agents never merge.** You do. They also open no issues you did not ask for: follow-ups are proposed in the handoff, and you decide which become tickets.
- **A ticket takes several agents.** One implementer and three reviewers run beside the session you talk to. The implementer runs one tier below your session's model, and never below a mid-tier model such as Sonnet or Terra. Reviewers run on your session's model, and never on a frontier-class model such as Fable or Astra unless you say so. All run at your session's effort.
- **Tickets and pull request descriptions follow the skills' own templates,** also in a project that has its own.
- **Docs in the repository are updated in the same pull request.** Docs that live elsewhere, such as a wiki, are not touched. The handoff lists what became outdated there.
- **GitHub is the host with commands spelled out.** On another host the agent uses whatever tool its session has.
- **Tested in Claude Code so far.** The Codex and Cursor parts are written from their documentation and have not been run yet. If one of them does not load the plugin, install the folders as files.
