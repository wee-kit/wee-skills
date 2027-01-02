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

<!-- The places in the diff that a reviewer should read with care. One numbered list, with no
groups. Nothing that is safe to skip is listed: what is not here needs no more than a normal read.

An item is a place in the code, not a decision. Do not ask the reviewer to decide anything here:
your decisions are in the handoff. The code of a decision is an item only when it qualifies as a
place.

A place qualifies if one of these holds:
- Risky: it is the part most likely to be wrong, or a mistake there costs most. A new rule, an
  edge case, a branch that no test reaches, several writers at once, something that nothing
  verified, a part that you were unsure of.
- Not straightforward: a reader does not see why it is right without help. Logic that depends on
  something elsewhere, an order that matters, a pattern that is new to this codebase, a workaround.
- Hard to fix later: what is stored or sent, a migration, what other programs call.
Code that is new, plain and tested is not an item. Neither is a data definition, a rename, a move
or a copy of an existing pattern.

Each item has these four parts, in this order, and no more:
1. The place in bold, as a link to it in this pull request's diff, with its name as the text.
2. Which of the three it is: risky, not straightforward, or hard to fix later.
3. Why, in one sentence: what the code does there that earns the label.
4. What to check there, in one sentence: what would be wrong if it is wrong.
For example:
1. **[`refresh_session`](link)** Risky. Two requests can renew the same session at once, and the
   second one wins. Check that the token of the first one stops working.

One place is one item. List every place that qualifies. There is no limit, and no number to
reach. Order them by what a mistake there costs, the most costly first.

If no place qualifies, write one line: that nothing here needs more than a normal read, and why. -->

## How it was verified

<!-- Commands run, with results. A check that could not run here, or that fails the same way on
the base branch: the command, what it printed, and why it is not this branch.
The list of mutations: what the author broke for each new test, and which tests failed. Then
what the review broke: for each acceptance criterion the break that a test caught, or that no
change to the code can break it, or that no reviewer broke it.
Also what you probed beyond the tests (empty input, other line endings, huge input) with a
throwaway example you then deleted.
One line on what else uses the code you changed, and whether it still works.
Then the independent review: how many rounds ran, what each found, what you applied, each
finding you did not apply with the reason, each probe that a reviewer could not run or finish
with what stopped it, and each commit of fixes to the code that no reviewer read.
Last, the documentation: the pages this pull request changes, each page outside the repository
that is now outdated with what on it is no longer true, or "no docs change" and why. -->
