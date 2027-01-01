## Why

<!-- What a person can do after this pull request that they could not before, and what now
behaves differently, in plain words. Then whether it closes the issue or is part of it.
Technical detail only where it cannot be said that way. -->

## Where to spend your review

<!-- Write this for a person who has not read the code. Say each point in plain words first, and
end the line with a link to that place in this pull request's diff, with the name as its text.
No lists of names, no search commands. At most five lines under a heading: if you have more,
keep the ones that matter. Group by what the reviewer should worry about, not by file. Delete a
heading that has nothing under it. -->

**Risky**
<!-- The parts most likely to be wrong: a new rule, an edge case, a branch no test reaches,
anything you were unsure of. Say why each is risky. -->

**Worth your judgement**
<!-- What the owner would want a say in: a product question you decided, a place where you
departed from the issue, a trade-off you took, a pattern that is new to this codebase. -->

**Beyond the issue**
<!-- Each problem you fixed that the issue did not name: what it was, why it is a problem, what
you decided, and its commit, so that the owner can revert one. -->

**Safe to skim**
<!-- Data definitions, renames and moves, a copy of an existing pattern, output pinned by
snapshots. Say when one commit mixes moves with changes of behaviour. -->

### Types and rules to check

<!-- Delete this subsection if the pull request adds or changes no type, constant or rule.
Otherwise one line per type or rule, answering what the reviewer should look at:
- Where it lives, and why there.
- A new file, or a new function that stands on its own: why it is not in an existing file or
  on an existing type.
- A value from a closed set (status, kind, scope): its type, or the one list it is checked against, and where the check is.
- Its rules sit next to it and are written once. Name the old copies you removed.
- Names that you were unsure about, if any.
- Public with no caller yet: say who will call it, or leave it out.
- What is stored or sent: how it reads back, and what a bad value does. -->

## How it was verified

<!-- Commands run, with results. A check that could not run here, or that fails the same way on
the base branch: the command, what it printed, and why it is not this branch.
The list of mutations: what you broke, which test failed, and for each acceptance criterion the
break that a test caught, or that no change to the code can break it.
Also what you probed beyond the tests (empty input, other line endings, huge input) with a
throwaway example you then deleted.
One line on what else uses the code you changed, and whether it still works.
Then the independent review: how many rounds ran, what each found, what you applied, each
finding you did not apply with the reason, and each commit of fixes to the code that no
reviewer read. For a change that only makes a check pass and so got no reviewer, as
`review-diff` says: that, with the check failing before the change and passing after it, and
the tests that are listed before and after.
Last, the documentation: the pages this pull request changes, each page outside the repository
that is now outdated with what on it is no longer true, or "no docs change" and why. -->
