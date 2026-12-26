# GitHub

Commands for `open-pr` when the host is GitHub and the session has the `gh` command-line tool.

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

If there is none, read the issue's comments for a session that named its branch, and check that the branch exists:

```
gh api repos/{owner}/{repo}/branches/BRANCH --jq .name
```

A stacked pull request is opened like any other, with the other issue's branch as `base`.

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

A GitHub issue is only open or closed. A repository shows more with the "Status" field of a project, or with labels. Use the project's field if the issue is in a project and the commands for it work. In every other case use labels: the issue must not stay unmarked.

### Labels

Look first for a label that already means the state under another spelling, such as `in-progress`, `status: in progress` or `wip`, and use that one:

```
gh api 'repos/{owner}/{repo}/labels?per_page=100' --jq '.[].name'
```

If there is none, make it. A `422` answer means that it exists already:

```
gh api -X POST repos/{owner}/{repo}/labels -f name='in progress' -f color=FBCA04 -f description='Someone is working on this'
gh api -X POST repos/{owner}/{repo}/labels -f name='in review' -f color=0E8A16 -f description='A pull request for this waits for review'
```

Put the label on the issue. When the issue moves on, take the old label off: write a space in its name as `%20`.

```
gh api -X POST repos/{owner}/{repo}/issues/N/labels -f 'labels[]=in progress'
gh api -X DELETE 'repos/{owner}/{repo}/issues/N/labels/in%20progress'
```

Check what the issue shows now:

```
gh api repos/{owner}/{repo}/issues/N --jq '[.labels[].name] | join(", ")'
```

### The "Status" field of a project

It can only be changed through GraphQL, with the `gh project` commands and a token that has the `project` scope. A sandbox that refuses GraphQL refuses these, and so does a token without that scope: then use labels.

```
gh project list --owner OWNER --format json --jq '.projects[] | "\(.number) \(.id) \(.title)"'
gh project field-list PROJECT_NUMBER --owner OWNER --format json --jq '.fields[] | select(.name == "Status") | .id, (.options[] | "\(.id) \(.name)")'
gh project item-list PROJECT_NUMBER --owner OWNER --limit 500 --format json --jq '.items[] | select(.content.number == N) | .id'
gh project item-edit --project-id PROJECT_ID --id ITEM_ID --field-id FIELD_ID --single-select-option-id OPTION_ID
```

If the list of projects is empty, or no project holds the issue, use labels.
