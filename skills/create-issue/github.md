# GitHub

Commands for `create-issue` when the tracker is GitHub and the session has the `gh` command-line tool.

`gh issue create` and `gh issue list` use GitHub's GraphQL API, which some sandboxes refuse. The commands below use `gh api` (REST), which works in both. Type `{owner}/{repo}` literally: `gh api` fills both in from the git remote.

## Look for an issue about the same thing

```
gh api 'repos/{owner}/{repo}/issues?state=all&per_page=100' --jq '.[] | select(.pull_request | not) | "\(.number) \(.state) \(.title)"'
```

The list also holds pull requests; the `select` leaves them out. Read an issue and its comments with:

```
gh api repos/{owner}/{repo}/issues/N
gh api repos/{owner}/{repo}/issues/N/comments
```

## What this tracker uses

```
gh api repos/{owner}/{repo}/labels --jq '.[].name'
gh api repos/{owner}/{repo}/milestones --jq '.[] | "\(.number) \(.title)"'
```

## Links

- A document or a file: `https://github.com/OWNER/REPO/blob/BRANCH/PATH#heading-in-lowercase-with-dashes`.
- A line that must not move: press `y` on the file's page for a link pinned to the commit, or build it with the commit's SHA in place of the branch.
- Another issue: `#N`. In "Depends on", write one per line, so that each shows its title and state.

## Create

```
gh api -X POST repos/{owner}/{repo}/issues -f title='TITLE' -F body=@BODY_FILE --jq '.number, .html_url'
```

Add `-f 'labels[]=NAME'` once per label, and `-F milestone=NUMBER` for a milestone.

## Add to an existing issue

```
gh api -X POST repos/{owner}/{repo}/issues/N/comments -F body=@BODY_FILE
```
