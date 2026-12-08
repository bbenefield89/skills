# Example

A user asks for a prompt to find every caller of a deprecated API in a large repository.
The material names the API but not the directories to skip, so the skill asks one question. The user says to skip `vendor/` and `generated/`.
The task prompt names the API, the directories to search, and the directories to ignore, with the reason for each.
Its output format asks for a table of file path, line, and call form.

The response:

`````markdown
````text
<summary>
For the user. The task is in <task_prompt>.
Finds every caller of the deprecated `LegacyClient.fetch` API and lists them in one table.
</summary>

<task_prompt>
<context>…</context>
<objective>…</objective>
<scope>…</scope>
<done_when>…</done_when>
<output_format>…</output_format>
</task_prompt>
````
`````
