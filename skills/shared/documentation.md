# Documentation pages

What goes on a page of the project's documentation and what does not, for the skills of this set that write a page or review one. Where the project has its own rule for how much a page holds, that rule wins.

## When a page must change

One "yes" means a page must change:

1. Is a page now false? Search the documentation for every name the diff adds, renames or removes.
2. Can a user, an operator or a contributor observe something that no page states: a command, a setting, a status, an error, a default, a limit, a rule about what is accepted?
3. Was something decided that the documentation did not settle, about a rule its reader will meet?

Code that now does what a page already says needs no change, and neither does a refactoring, a test, or a fix that brings the code back to what a page says.

## What a page holds

A page takes what its reader meets in normal use: the rule, not each case of it. The rest has another home, in the same pull request:

- How the code stores or orders something inside, and why it has this shape: a comment at the code.
- An edge case that takes unusual input, and a case that follows from a rule the page already states: a test.
- The reason for a rule that the page's reader never meets: a comment at the code that enforces the rule.

For each sentence that is added to a page, name the mistake its reader makes without it. If there is none, the sentence does not go on the page. The exception is what a page needs to say what the thing is: its opening, an example, the names of its parts.

A sentence that promises more than the code does is fixed by saying less. The exception that it left out goes on the page only if the reader meets it in normal use.
