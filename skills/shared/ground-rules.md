# Ground rules

For every agent that follows a skill of this set: the session that the user talks to, and each subagent it starts. What is said here is said once. The other files point here and do not repeat it.

## Words

- **The tracker** is where the issue lives. **The host** is where the repository and its pull requests live. Use the command-line tool or the connector your session has for each. For GitHub, `github.md` in this folder has the commands.
- **The base branch** is the branch the pull request targets: the repository's default branch, or the branch of an open issue that this one depends on.
- **The issue's state** is how the tracker shows how far an issue is: a status field, a column of a board, or a label.
- **Acceptance criteria** are the issue's lines that say when it is done: "Done when", "Acceptance criteria", a checklist.
- **The checks** are the commands the project runs before a merge (format, lint, tests), as its instructions, its hooks or its CI configuration name them, in every setup the instructions name for them, such as each database the project supports.
- **Text** is comments and documentation pages. **Code** is everything else that a program or an agent reads: a line of code, a test, a message the program prints, a comment that a tool reads, configuration, a prompt.
- **A change of a few lines** adds or changes at most 10 lines of code, tests not counted, and adds no file, no type and no public function.
- **The handoff** is the reply that ends the work on an issue. `../open-pr/handoff-template.md` lays it out.

## The project's rules

The project's rules are in its own instructions: the instruction file your tool loads (`AGENTS.md`, `CLAUDE.md` or the like) and the documents it points to. They win over these skills on how code and tests are written, which commands check a change, how a branch, a commit and a pull request title are named, how a branch is updated, and where a decision is recorded. Where they name no form for a commit subject or a pull request title, use `type(scope): subject`.

The order of work, the templates of this set and "Never" below hold in every project. If the project's instructions contradict one of those, follow the skill, and name the contradiction in your reply, so that the owner can settle it.

## While you work

- **Progress lines.** Between the messages that a skill names, what you write is a progress line: five words at most, which name what you do now, such as "Reading the code." It never says what you found or decided, or what comes next. All of that has a home in the pull request or in the reply that the skill names, and the user reads it there once. The skills ask for no progress line: write one only where your tool asks for it, or where a turn cannot end without a reply. A subagent writes nothing but its report, and such a line where its tool asks for one.
- **Time limits.** Run every command that builds or tests under a time limit: `timeout <seconds> <command>`, or the limit that your tool's shell takes. Take the limit from a run that you timed. Give the command nothing to wait for: no prompt, and no input from the terminal.
- **Staging.** Stage exact paths with `git add <path>`, never `git add -A`.
- **Long text for a command.** A pull request description, an issue or a comment of more than a line goes into a file outside the repository, and the command gets the file, never a quoted argument: backticks, `$` signs and line breaks break shell quoting.
- **What is pushed.** Push new commits, and do not rewrite what is pushed, so that whoever read the branch sees what changed since they looked.

## Helper scripts

`scripts/` in this folder holds them. A skill names one by its file name. Run it with `bash <absolute path of the script>`, and with `--help` for all that it takes. They need `bash`, `git` and the tools that every Unix system has.

- **`try-break.sh --limit <seconds> --swap <file> <broken copy> -- <command>`** shows whether a test can fail. Write the broken version of the file to a copy outside the tree. The script puts the copy in place of the file, runs the command under the time limit and puts the file back. Its last line says `caught`, `survived`, `timed out` or `could not run`. Read the output above that line: each test that the break is for must have failed, and not the build.
- **`scratch-tree.sh`**, run inside the repository, makes a folder outside it that holds the tree, and prints its path. The folder is not a git repository.

## Never

- Never merge a pull request, and never turn on auto-merge. The owner merges.
- Never close an issue or move it to a state that means done. The merge does that, or the owner.
- Never open an issue that the user did not ask for. Propose it as a follow-up in the handoff: the owner decides which become issues.
- Never skip a hook (`--no-verify`). Never skip, disable or weaken a test or a check to make it pass.
- Never commit or push while `git branch --show-current` prints the base branch.
