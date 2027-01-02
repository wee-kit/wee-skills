# Working on wee-skills

For whoever changes the skills in this repository, a person or an agent. The skills themselves are under `skills/`, and [README.md](README.md) says what they do.

## What the skills are for

When two of these pull apart, the earlier one wins:

1. **The agents verify, so that the human does not have to.** This is what the set is for. A rule that checks the work is the product.
2. **Nothing important is withheld from the author.** Quiet means no noise. It does not mean fewer facts that matter.
3. **Brevity,** in the skills and in what the human reads.

These stay as they are, whatever else changes:

- One issue is one branch and one pull request. Nothing the next session needs lives only in chat.
- The lead session owns the design and answers for the result. An implementer writes the code.
- A review counts only from readers who did not see the author's reasoning. A finding needs a probe that anyone can run again.
- A test must be able to fail: someone breaks the code and sees it.
- The agent decides and keeps going. Every decision that matters reaches the author in the handoff.
- The owner merges, closes issues and decides which follow-ups become issues.
- The project's own instructions win on how code is written. The skills hold the order of work, for any language and any tool.

## Before you add a rule

A rule goes in only when all four hold:

1. It was needed in three sessions or more, or it is right as a principle without any incident.
2. You can state it without the details of the incident that showed it.
3. Nothing else can fix it: not a script, not a template, not the project's own instructions.
4. It was tried on sessions that did not produce it.

## Where a rule goes

| What it is | Where it goes |
|---|---|
| A step that a program can do | A script in `skills/shared/scripts/`, with a test in `scripts/test-helpers.sh`. The skill names the script and does not describe the step. |
| The form of something the human reads, or of a prompt | A template, with an example |
| A fact about one tool | That tool's section in `skills/shared/tools.md` |
| What to do where a tool lacks something | "Where your tool lacks something" in the same file. The skills state one path. |
| A word, or a rule that holds in every step | `skills/shared/ground-rules.md` |
| What one project needs | That project's instructions, not these skills |
| Everything else | The one skill file whose step it belongs to |

A rule has one home. Another file that needs it points there by path, and does not restate it.

## How a rule is written

- **Start with when it applies,** then say what to do.
- **Give the principle, not each case of it.** List a case only when the principle does not decide it.
- **Give a reason only when the rule is confusing without it,** or when the agent must apply the rule to a case that it does not name. Do not retell the incident.
- **Plain, short sentences.** No word that a reader has to look up.

## Before you take a rule out

Take out a rule that is stated twice, that a script now does, or that a principle already covers. A rule that checks the work goes out only when sessions show that another check covers what it found. A rule that tells the author something goes out only when the author says they do not need it.

## Checks

Run `bash scripts/check.sh` before you commit. It checks that every skill file is within its word limit, that every file a skill names is there, and that the helper scripts pass their tests.

`scripts/word-limits.txt` holds the limit of each file. A file at its limit gets shorter before it gets a new rule. Raise a limit only in a pull request that says why.

Each pull request raises the version in `plugin.json`. A commit subject and a pull request title are `type(scope): subject`. A pull request description follows `skills/open-pr/pull-request-template.md`.
