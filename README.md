# wee-skills

Four skills that take a coding agent from a request to an issue, and from an issue to a reviewed pull request. The session you talk to plans the work and answers for the result. A subagent writes the code. Three independent reviewers try to break it. The pull request tells its reviewer where to look.

The skills work in Claude Code, Codex and Cursor. They name no language, framework or build tool: each project's own instruction file says what its rules and checks are.

## The skills

| Skill | What it does | Starts |
|---|---|---|
| `create-issue` | Writes an issue that a later session can finish from the issue alone: why, what to do, what to read first, acceptance criteria that can be checked. Looks for a duplicate first, asks before it splits work that is too large, and replies with the link and the criteria. | On its own, when you ask for an issue or a ticket |
| `work-on-issue` | Runs the whole task: read the issue, branch, brief an implementer, read its diff, update the docs if needed, get a review, open the pull request, hand off. It uses the next two. | On its own, when you tell the agent to work on an issue |
| `review-diff` | Starts three reviewers that have not seen your reasoning, one angle each: break the intent, rules and names, tests and storage. Then applies what they find, in at most two fix rounds. | Only when you call it |
| `open-pr` | Writes the description (why, where to spend the review, how it was verified), pushes, opens the pull request, and ends with a handoff reply. | Only when you call it |

Each can be used alone. `work-on-issue` finds `review-diff` and `open-pr` as folders beside its own, so keep the folders side by side.

An issue that `create-issue` wrote has the parts `work-on-issue` reads: "Done when" for the acceptance criteria, "Touches" for where the work ends, "Depends on" for what must be finished first.

## What they expect from a project

- Git, an issue tracker and pull requests. The GitHub commands are in a `github.md` beside the skills that need them. On another host the agent uses the tool its session has.
- An instruction file the agent loads (`AGENTS.md`, `CLAUDE.md` or the like) that says how code and tests are written here and which commands check a change: format, lint, tests.
- An issue that says when it is done. If it does not, the agent writes the acceptance criteria itself and states them in the pull request.

The skills bring their own templates for an issue and for a pull request description, and use them also where the project has its own. In everything else a project's rules win over these files.

## Which skills load on their own

`create-issue` and `work-on-issue` add their one-line description to every conversation, and the agent starts them when your request fits. You can also call them by name.

`review-diff` and `open-pr` add nothing to a conversation and run only when you call them, or when `work-on-issue` reads them. Two settings do that:

- `disable-model-invocation: true` in their `SKILL.md`, read by Claude Code and Cursor.
- `agents/openai.yaml` in their folder with `allow_implicit_invocation: false`, read by Codex.

To call a skill by name:

| Tool | Installed as a plugin | Installed as files |
|---|---|---|
| Claude Code | `/wee-skills:review-diff` | `/review-diff` |
| Cursor | Type `/` and pick the skill | `/review-diff` |
| Codex | `$review-diff`, or pick it from `/skills` | The same |

## Which model does what

The session you talk to plans, reads the diff and writes the pull request, on whatever model you gave it. It picks the models of its subagents by three rules, where the tool lets an agent choose:

| Your session runs on | Implementer | Reviewers and other subagents |
|---|---|---|
| A frontier-class model (Fable, Astra or an equivalent) | Higher tier | Higher tier |
| A higher-tier model (Opus, Sol or an equivalent) | Mid tier | The same model |
| A mid-tier model (Sonnet, Terra or an equivalent) or below | Mid tier | The same model |

Every subagent runs at the session's own effort. No subagent runs on a frontier-class model unless you say so.

## Install as a plugin

A plugin is tied to your account, so it also reaches cloud sessions, which never see the files on your computer.

**Claude Code**

```
/plugin install wee-skills --marketplace wee-kit/wee-skills
```

Before version 2.1.275, run `/plugin marketplace add wee-kit/wee-skills` and then `/plugin install wee-skills@wee-kit`.

For cloud sessions, add the repository on claude.ai under Customize, Plugins: choose Add, then Add marketplace, then add the plugin, and start a new session. A repository listed in a project's settings is not enough there.

**Codex**

```
codex plugin marketplace add wee-kit/wee-skills
```

Then run `/plugins` and install `wee-skills`. Codex cloud uses the plugins that are installed and enabled for your account.

**Cursor**

In Customize, import the repository from GitHub and install `wee-skills`. Cloud agents load the plugins installed for your account and team.

The plugin is tested in Claude Code. It is not tested in Codex and Cursor yet: neither documents a plugin that sits at the root of its own marketplace repository, as this one does.

## Install as files

Copy the folders under `skills/` into a skills folder your tool reads:

| Tool | For one project | For all your projects |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `.agents/skills/` or `.cursor/skills/` | `~/.agents/skills/` or `~/.cursor/skills/` |

Files committed to a project come with every clone, so they work in cloud sessions too. Files in your home folder do not.

`~/.agents/skills/` serves Codex and Cursor at once. Claude Code needs its own copy. Cursor also reads Claude Code's folders, so with a copy in each it lists every skill twice.

```
git clone https://github.com/wee-kit/wee-skills
cp -r wee-skills/skills/* ~/.claude/skills/
cp -r wee-skills/skills/* ~/.agents/skills/
```

## Limits

- Subagents and model choice differ between tools. Where a tool has no subagents, the skills tell the agent to do the implementer's and the reviewers' work itself, and to say in the pull request that the review was not independent.
- A single skill folder cannot be uploaded to claude.ai or the Skills API as it is: both refuse the `disable-model-invocation` key.
- Codex's documentation does not say what it does with a frontmatter key it does not know. If it refuses `disable-model-invocation`, delete that line from the copy you install for Codex; `agents/openai.yaml` already keeps the skill manual there.
