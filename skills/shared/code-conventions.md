# Code conventions

The rules for code that hold in any language, for the skills of this set that write code or review it. They are the default: follow each of them, also in a project that has rules of its own. Where the project contradicts one of these rules, the project wins on that point, and the other rules still hold. A rule of the project that only adds to one of these does not switch it off: follow both. If the project wants a comment on every public function, write one, and the rules under Comments still say what goes in it.

The project speaks through its instructions, the settings of its linter, the conventions of its language and the way the code around yours is consistently written. Where these disagree, its instructions come first. The names below show what a name says, not how it is spelled.

Write plain code, not clever code. When a case is covered neither here nor by the project, choose the form that is easiest to read.

## Names

- Name a thing so that it makes sense without its module or its type: `OutlineEntry`, not `Entry`. Say what the value is, not one of its values: `status`, not `active`. Do not use a word that fits anything, such as `Manager`, in a name.
- Say when a field or a parameter holds an ID, a list, a map or an index: `document_id`, `restored_section_ids`, `documents_by_id`, `operation_index`. The exception is `id` on the thing it identifies.

## Comments

Write a comment for the next reader of the code. It is not a record of what you learned while you wrote it. Most names need no comment.

- Do not say what the name, the type or the signature already says: no "The name of the settings file" on `SETTINGS_FILE_NAME`.
- Length is not the test: a comment takes as many lines as it needs. Each sentence is tested. Would a careful reader of this code be worse off without it? If not, cut the sentence. This holds for a comment on a public item, on a file and inside a function.
- A comment on a function or a type says what the thing is, and what a caller cannot see in the signature: a rule the code does not check and the caller must hold to, an order it relies on, a unit, or a value that must never be shown, as in "A database URL can carry a password, so the text form of this type leaves it out."
- Say nothing about what other code does: how the caller loads the value, what the function that receives it does with it. That is said once, at that code. What the caller must hold to, because this code does not check it, is not other code: say it.
- Inside a function, comment only to say why, not what.
- A test's name says what it checks. Comment in a test only what the name cannot say, such as why this input.
- A rule that a page of the project's documentation states is held by a test and is not repeated in a comment: the comment points to the page. A rule or an edge case that is too small for a page is held by its test, and the comment keeps only the reason for it.
- Why one piece of code has its shape is said in a comment at that code, not on a page. So is a decision that does not go on a page, at the code that enforces it: "Where a decision is recorded" in `documentation.md` in this folder says which decisions go on a page. A rule that code in more than one place must hold to, such as the order of locks, is stated once: on a page if the project has one for the people who change its code, otherwise in a comment at one of those places. The other comments point to it.

**Why:** a comment is neither compiled nor tested, so a long one goes out of date and nothing fails. And a reader who meets ten lines of comment skips the one that matters.

## One home per rule

Before you add a constant, a helper or a rule such as "is this order paid", search for an existing one. A rule needed in two places is one function, next to the type it is about. Do not add a second type that only translates another.

## Closed sets

A value from a closed set, such as a status, a scope or a kind, is checked against the set once, on the way in. After that it is never passed on as free text.

- Where the language has a type for such a set, use it: an enum, a union of literal values, or a named type with its constants. Where that type does not check a value by itself, as a union in TypeScript or a named string in Go does not, add the check on the way in.
- Where the language has no such type, keep one list of the values and one function that checks a value against it. Code that compares a value uses the names from that list and does not write the text again.
- The text that a value is stored or sent as has one home, next to the type or the list.

A set is closed only if the project alone decides what is in it. The codes of an outside API and the names of plugins are not closed: others can add to them. You can still name the values that the code acts on, but keep a value that you do not know as it is, so that it can be passed on and written back.

A closed set can still grow with a later version of the program. Where an older version may read what a newer one wrote, a value that it does not know must not make the rest unreadable, and must not be overwritten.

What is written can always be read back. This holds for every value that is stored or sent, from a closed set or not.

## Errors

Whoever reads an error message, a person or an agent, acts on it as it is. So it says what was wrong and what to do instead:

```
Bad:  limit exceeded
Good: The project has 50 of 50 notes. Archive a note that is no longer true first.
```

An error about a closed set lists the accepted values.

## Dependencies

Before you add a dependency, check whether one that the project already has does the job.
