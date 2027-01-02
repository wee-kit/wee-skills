# GitHub: issues

Commands for the skills of this set that find, choose or create issues on GitHub, or that need the pull request of another issue. `github.md` in this folder has the commands for one issue and its pull request, and "Issue state" there reads and sets an issue's state.

`gh pr create`, `gh issue create`, `gh issue view` and `gh issue list` use GitHub's GraphQL API, which some sandboxes refuse. The commands below use `gh api` (REST), which works in both. Type `{owner}/{repo}` literally: `gh api` fills both in from the git remote.

A command that lists something returns one page, of 100 at most. Where the repository has more, ask for the next page with `&page=2`, or with `-f page=2` in a search.

## Finding an issue

The issues that have some words, in the whole tracker. Add `is:open` to the query for open issues only:

```
gh api -X GET search/issues -f q="repo:$(gh api repos/{owner}/{repo} --jq .full_name) is:issue WORDS" -f per_page=100 --jq '.items[] | "\(.number) \(.state) \(.title)"'
```

The most recent issues, to see the labels and the naming this tracker uses. The list also holds pull requests; the `select` leaves them out:

```
gh api 'repos/{owner}/{repo}/issues?state=all&per_page=100' --jq '.[] | select(.pull_request | not) | "\(.number) \(.state) \(.title) [\([.labels[].name] | join(", "))]"'
```

## Choosing the next issue

The open issues, oldest first, each with its status, labels, milestone, assignees and type:

```
gh api 'repos/{owner}/{repo}/issues?state=open&sort=created&direction=asc&per_page=100' --jq '.[] | select(.pull_request | not) | "\(.number) \(.title) status=\(.status.name // "none") [\([.labels[].name] | join(", "))] milestone=\(.milestone.title // "none") assigned=\([.assignees[].login] | join(",")) type=\(.type.name // "none")"'
```

"Issue state" in `github.md` reads an issue's state, and "The pull request of another issue" below says whether it has an open pull request.

What an issue waits for is in the "Depends on" part of its text, and in GitHub's own links where the repository uses them. The issues that block issue N, and the issues under a parent issue N in their order:

```
gh api repos/{owner}/{repo}/issues/N --jq .body
gh api repos/{owner}/{repo}/issues/N/dependencies/blocked_by --jq '.[] | "\(.number) \(.state) \(.title)"'
gh api repos/{owner}/{repo}/issues/N/sub_issues --jq '.[] | "\(.number) \(.state) \(.title)"'
```

The milestones with their due dates:

```
gh api 'repos/{owner}/{repo}/milestones?per_page=100' --jq '.[] | "\(.number) \(.due_on // "no date") \(.title)"'
```

The claim. The first command prints the ID of your comment. The second lists the comments in the order they were made, so that you see whether another claim stands before yours. The third takes your comment back:

```
gh api -X POST repos/{owner}/{repo}/issues/N/comments -f body='TEXT' --jq .id
gh api 'repos/{owner}/{repo}/issues/N/comments?per_page=100' --jq '.[] | "\(.id) \(.created_at) \(.user.login) \(.body)"'
gh api -X DELETE repos/{owner}/{repo}/issues/comments/COMMENT_ID
```

## Creating an issue

The labels and the milestones the tracker has:

```
gh api 'repos/{owner}/{repo}/labels?per_page=100' --jq '.[].name'
gh api 'repos/{owner}/{repo}/milestones?per_page=100' --jq '.[] | "\(.number) \(.title)"'
```

Links in the body:

- A document or a file: `https://github.com/OWNER/REPO/blob/BRANCH/PATH#heading-in-lowercase-with-dashes`.
- A line that must not move: press `y` on the file's page for a link pinned to the commit, or build it with the commit's SHA in place of the branch.
- Another issue: `#N`. In "Depends on", write one per line, so that each shows its title and state.

Create it. Add `-f 'labels[]=NAME'` once per label, and `-F milestone=NUMBER` for a milestone:

```
gh api -X POST repos/{owner}/{repo}/issues -f title='TITLE' -F body=@BODY_FILE --jq '.number, .html_url'
```

## The pull request of another issue

The open pull requests for issue N, each with its branch and the branch it targets. One is for the issue when its description says that it closes the issue or is part of it, or when its branch starts with the issue's number. One that only mentions `#N` is left out:

```
gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select((.body // "" | test("(close[sd]?|fix(e[sd])?|resolve[sd]?|part of) #N\\b"; "i")) or (.head.ref | startswith("N-"))) | "\(.number) \(.head.ref) \(.base.ref)"'
```

If there is none, read the issue's comments for one that names a branch, and look for an open pull request from that branch:

```
gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select(.head.ref == "BRANCH") | "\(.number) \(.head.ref) \(.base.ref)"'
```

A stacked pull request is opened like any other, with the other issue's branch as `base`.

## Waiting for the pull request of another issue

A script for the background. It checks every 5 minutes and ends when issue N is closed or has an open pull request, by the first test above:

```
until [ "$(gh api repos/{owner}/{repo}/issues/N --jq .state)" = closed ] || gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select((.body // "" | test("(close[sd]?|fix(e[sd])?|resolve[sd]?|part of) #N\\b"; "i")) or (.head.ref | startswith("N-"))) | .head.ref' | grep -q .; do sleep 300; done
```

Run it from the repository's folder, so that `gh api` can fill in `{owner}/{repo}`. When it ends, read the issue and its pull request again: the commands above give the branch.
