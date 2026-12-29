# GitHub

Commands for `work-on-issue` and `open-pr` when the host is GitHub and the session has the `gh` command-line tool.

`gh pr create` and `gh issue view` use GitHub's GraphQL API, which some sandboxes refuse. The commands below use `gh api` (REST), which works in both. Type `{owner}/{repo}` literally: `gh api` fills both in from the git remote.

## Links into the diff

A line of "Where to spend your review" ends with a link like this:

```
[the name the reader looks for](PR_FILES#diff-HASHRLINE)
```

- `HASH` is the SHA-256 of the file's path from the repository root: `printf %s 'PATH' | sha256sum | cut -d' ' -f1`.
- `LINE` is the line number in the new version of the file (`grep -n`). Leave `RLINE` out to link the whole file, as for code that was only removed.
- Write `PR_FILES` as it is. It is filled in once the pull request has a number.

## Push and open

```
git push -u origin HEAD
gh api -X POST repos/{owner}/{repo}/pulls -f title='TITLE' -f head=BRANCH -f base=BASE_BRANCH -F body=@BODY_FILE --jq '.number, .html_url'
```

The pull request now has a number, so its links can be filled in. Replace `PR_FILES` in the body file with the address of the pull request's "Files changed" page, and send the body again:

```
sed -i 's#PR_FILES#HTML_URL/files#g' BODY_FILE
gh api -X PATCH repos/{owner}/{repo}/pulls/PR_NUMBER -F body=@BODY_FILE --jq .html_url
```

## Closing the issue

`Closes #N` in the body closes the issue when the pull request merges. Use `Part of #N` when an acceptance criterion is not met.

GitHub closes the issue only on a merge into the default branch. A stacked pull request still closes it if it targets the default branch by then: GitHub retargets it when the pull request below is merged and its branch deleted.

## Milestone

If the issue has a milestone, set it on the pull request:

```
gh api repos/{owner}/{repo}/issues/N --jq .milestone.number
gh api -X PATCH repos/{owner}/{repo}/issues/PR_NUMBER -F milestone=NUMBER
```

## Reading and commenting on an issue

```
gh api repos/{owner}/{repo}/issues/N
gh api repos/{owner}/{repo}/issues/N/comments
gh api -X POST repos/{owner}/{repo}/issues/N/comments -f body='TEXT'
```

## The branch of another issue

The open pull requests that name issue N, each with its branch and the branch it targets:

```
gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select(.body // "" | test("#N\\b")) | "\(.number) \(.head.ref) \(.base.ref)"'
```

If there is none, look for a branch whose name starts with the issue's number:

```
gh api 'repos/{owner}/{repo}/git/matching-refs/heads/N-' --jq '.[].ref | sub("^refs/heads/"; "")'
```

If there is none either, read the issue's comments for one that names a branch, and check that the branch exists:

```
gh api repos/{owner}/{repo}/branches/BRANCH --jq .name
```

A stacked pull request is opened like any other, with the other issue's branch as `base`.

## Waiting for the branch of another issue

A script for the background. It checks every 5 minutes and ends when issue N is closed or an open pull request names it:

```
until [ "$(gh api repos/{owner}/{repo}/issues/N --jq .state)" = closed ] || gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select(.body // "" | test("#N\\b")) | .head.ref' | grep -q .; do sleep 300; done
```

Run it from the repository's folder, so that `gh api` can fill in `{owner}/{repo}`. When it ends, read the issue and its pull request again: the commands above give the branch.

## After the pull request is open

For a session that watches the pull request. GitHub does not send its events to a session by itself: the session's tool has to deliver them.

The checks of the last commit, each with its result and the address of its output:

```
gh api repos/{owner}/{repo}/commits/SHA/check-runs --jq '.check_runs[] | "\(.name) \(.conclusion) \(.details_url)"'
```

The output of a failed job of GitHub Actions. `JOB_ID` is the number at the end of its address:

```
gh api repos/{owner}/{repo}/actions/jobs/JOB_ID/logs
```

The reviews, the comments on lines of the diff, and the comments on the pull request as a whole:

```
gh api 'repos/{owner}/{repo}/pulls/PR_NUMBER/reviews?per_page=100' --jq '.[] | "\(.id) \(.user.login) \(.state) \(.body)"'
gh api 'repos/{owner}/{repo}/pulls/PR_NUMBER/comments?per_page=100' --jq '.[] | "\(.id) \(.user.login) \(.path):\(.line) \(.body)"'
gh api 'repos/{owner}/{repo}/issues/PR_NUMBER/comments?per_page=100' --jq '.[] | "\(.id) \(.user.login) \(.body)"'
```

An answer to a comment on a line of the diff:

```
gh api -X POST repos/{owner}/{repo}/pulls/PR_NUMBER/comments/COMMENT_ID/replies -f body='TEXT'
```

Whether the pull request is merged or closed, and whether it still merges into its base branch (`dirty` means it does not):

```
gh api repos/{owner}/{repo}/pulls/PR_NUMBER --jq '.state, .merged, .mergeable_state'
```

## Issue state

GitHub can hold an issue's state in three places: the issue's own status, a label, or the "Status" field of a project. Look in this order and use the first one the repository has. Never make a new label or a new status.

### The issue's own status

A repository with issue statuses shows one on each issue, such as `Backlog`. Read it:

```
gh api repos/{owner}/{repo}/issues/N --jq '.status.name // "none"'
```

If this prints a name, such as `Backlog`, the repository has statuses, and this is where the state lives. If it prints `none`, go on to the labels.

Set it. GitHub accepts `Draft`, `Backlog`, `Todo`, `In progress` and `In review` for an open issue:

```
gh api -X PATCH repos/{owner}/{repo}/issues/N -f status='In progress' --jq '.status.name // "none"'
```

The command prints the status the issue has now. If that is not the one you set, the change was not saved.

Never set `Done`, `Not planned` or `Duplicate`: they close the issue. An issue that a merge closes shows `Done` by itself.

### Labels

Only labels the repository already has:

```
gh api 'repos/{owner}/{repo}/labels?per_page=100' --jq '.[].name'
gh api -X POST repos/{owner}/{repo}/issues/N/labels -f 'labels[]=NEW_LABEL'
gh api -X DELETE repos/{owner}/{repo}/issues/N/labels/OLD_LABEL
gh api repos/{owner}/{repo}/issues/N --jq '[.labels[].name] | join(", ")'
```

In the `DELETE` command, write a space in the label's name as `%20`. The last command shows the labels the issue has now.

### The "Status" field of a project

It can only be changed through GraphQL, with the `gh project` commands and a token that has the `project` scope. A sandbox that refuses GraphQL refuses these: then you could not move the issue, and you say so.

```
gh project list --owner OWNER --format json --jq '.projects[] | "\(.number) \(.id) \(.title)"'
gh project field-list PROJECT_NUMBER --owner OWNER --format json --jq '.fields[] | select(.name == "Status") | .id, (.options[] | "\(.id) \(.name)")'
gh project item-list PROJECT_NUMBER --owner OWNER --limit 500 --format json --jq '.items[] | select(.content.number == N) | .id'
gh project item-edit --project-id PROJECT_ID --id ITEM_ID --field-id FIELD_ID --single-select-option-id OPTION_ID
```
