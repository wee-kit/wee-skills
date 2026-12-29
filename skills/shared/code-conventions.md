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
- Why one piece of code has its shape is said in a comment at that code, not on a page. So is a decision that no page records: at the code that enforces it. A rule that code in more than one place must hold to, such as the order of locks, is stated once: on a page if the project has one for the people who change its code, otherwise in a comment at one of those places. The other comments point to it.

**Why:** a comment is neither compiled nor tested, so a long one goes out of date and nothing fails. And a reader who meets ten lines of comment skips the one that matters.

## Where files live

- Split files by job, not by size.
- Put a helper in the file that already does that job. If there is none, make a new file in the folder of its concept, however small.
- Do not put a helper in a new file at the top of the source folder, next to the folders of the concepts, or in a file whose description would then need an "and". A project with no such folders keeps its helpers where its other files are.

## Where functions live

| The function | Where it goes |
|---|---|
| works on a value of one of the project's types | with that type: a method where the type can have one, otherwise a function in the type's file |
| builds one of the project's types | with that type: a constructor where the type can have one, otherwise a function in the type's file |
| works on plain text, numbers or lists, or its callers do not hold a value of the type | a free function in the module of its concept |
| is a step of a larger job, such as rendering a page or applying an edit | a free function in that job's file, even if it reads one of the project's types |

Where the language has no free functions, a free function is a static one.

## One home per rule

Before you add a constant, a helper or a rule such as "is this order paid", search for an existing one. A rule needed in two places is one function, next to the type it is about. Do not add a second type that only translates another.

## Closed sets are types

A value from a closed set, such as a status, a scope or a kind, has a type of its own, and it is parsed into that type on the way in. It is never free text. The text that it is stored or sent as has one home, next to the type.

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
