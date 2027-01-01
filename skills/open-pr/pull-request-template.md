## What changes

<!-- How the product changed, for a person who never opens the code. Keep it short: every line is
something that such a person could notice. How the code works inside, a refactor and a move stay out.

Start with one sentence: what a person can do now that they could not before, or what stops going
wrong. For a change that nobody outside the code can notice, say what it is for.
Then the lists below, one line per item. Delete "New" if the pull request adds nothing. -->

**New**
<!-- Each thing that a user, an operator or a client of the API can now see or use: a command, an
endpoint, a setting, a message, a page. What it is and what it does, in one line. -->

**Different**
<!-- Each behaviour that was there before and differs now: what it did before, and what it does
now. If there is none, write "Nothing that existed behaves differently." under this heading. -->

**Beyond the issue**
<!-- Delete this heading if you fixed nothing that the issue did not name. Otherwise one line per
problem: what it was, and its commit, so that the owner can revert it. -->

<!-- Last, on a line of its own, whether the pull request closes the issue or is part of it. -->

## Where to spend your review

<!-- The places where a person's attention is worth more than what the tests and the reviewers
already gave. One numbered list, with no groups. Nothing that is safe to skip is listed: what is
not here needs no more than a normal read.

An item qualifies only if both hold:
- It is a judgement that the tests and the reviewers could not settle, or something that nothing
  verified: a product question you decided, a trade-off you took, a place where you departed from
  the issue, a name or a home for a type that you were unsure of, a branch that no test reaches.
- It is costly to change after the merge, or it changes what a user sees.
Code that is new and tested is not an item. Neither is a fact about how the code works.

Each item has three sentences at most:
1. A question in bold that the reviewer can answer with yes or no.
2. What you chose, and what goes wrong if that was the wrong choice. If you cannot say what goes
   wrong, it is not an item.
3. A link to that place in this pull request's diff, with the name as its text.

One decision is one item, also when it shows at several places of the diff: link the place that
matters most. List every item that qualifies. There is no limit, and no number to reach.
Order the items by what a wrong choice costs after the merge, the most costly first: what is
stored or sent and what other programs call, then what the product does, then speed and cost, then
names.

If nothing qualifies, write one line: that nothing here needs more than a normal read, and why. -->

## How it was verified

<!-- Commands run, with results. A check that could not run here, or that fails the same way on
the base branch: the command, what it printed, and why it is not this branch.
The list of mutations: what you broke, which test failed, and for each acceptance criterion the
break that a test caught, or that no change to the code can break it.
Also what you probed beyond the tests (empty input, other line endings, huge input) with a
throwaway example you then deleted.
One line on what else uses the code you changed, and whether it still works.
Then the independent review: how many rounds ran, what each found, what you applied, each
finding you did not apply with the reason, each probe that a reviewer could not run or finish
with what stopped it, and each commit of fixes to the code that no reviewer read.
Last, the documentation: the pages this pull request changes, each page outside the repository
that is now outdated with what on it is no longer true, or "no docs change" and why. -->
