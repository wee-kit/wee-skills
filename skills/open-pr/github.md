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
