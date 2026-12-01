---
name: create-ticket
description: Creates a lightweight tracker ticket with a plain-language title, a What, Why, and Done body that leaves the solution to the developer, configured classifications, relevant labels, release grouping, project position, and ticket dependencies. Use when an idea needs an initial ticket before grilling or specification.
disable-model-invocation: true
---

# Create Ticket

## Shared writing standard

Before you write user-facing prose or artifact prose, read and apply
[the shared ASD-STE100 skill](../asd-ste100/SKILL.md). Preserve this skill's required output contract.

If the shared skill or profile is unavailable, state that limit in the response.
This notice is the only exception to an exact-output rule.
Then apply ASD-STE100 as closely as possible from the available context.

Create the lightweight ticket that starts the workflow. Set its release grouping and project position, and reconcile relevant ticket dependencies.

## Preconditions

Find the tracker contract with [the contract lookup](../setup-bb-skills/references/contract-lookup.md). Its Tracker contract section is the tracker contract. Follow its rules and its project rules. If the contract is absent, incomplete, or contradicts the tracker, stop and direct the user to `$setup-bb-skills`.

Resolve the tracker target from the contract and current repository. If the target is ambiguous, ask before continuing.

For GitHub Issues, also read the board document that the same index row names, usually `docs/process/project-board.md`, for milestone, Project, Status, and ordering rules. A repository that has not migrated points to the legacy `docs/agents/github-project.md` instead.

## Draft

Use the conversation and repository vocabulary to write:

- a concrete, easy-to-scan title with no corporate phrasing;
- a What of one or two sentences: the behavior or capability that should exist after the work, as the user, player, or system sees it. Write it with "should", for example "After each win, the player should see each reward that they got.";
- a Why of one or two sentences: the problem or value that makes the change necessary;
- a Done list of one to four observable outcomes. A reviewer can check each outcome without reading the code.

The body is exactly:

```markdown
## What

<One or two sentences about what should be true after the work.>

## Why

<One or two sentences.>

## Done

- <Observable outcome.>
```

The ticket states the problem and the result. The developer selects the solution. Write the title, What, and Done as behavior and outcomes. Keep implementation out of them: files, classes, functions, scenes, data structures, libraries, patterns, algorithms, architecture, and implementation steps.

Include a solution or implementation constraint only when the user explicitly tells you to put it in the ticket. An approach that the user mentions in passing is not such an instruction. Leave it out of the body and list it in the preview as an omitted approach.

Before the preview, check each section against the context. When you cannot write a section without a guess, ask the user about that gap. Ask all of these questions in one round. Write each section that the context supports without a question.

If the contract's new-ticket rule still requires a TL;DR body, or describes What as the current behavior without "should", use this body and the What guidance above. Tell the user to run `$setup-bb-skills` to update the rule.

Search for an existing equivalent ticket before proposing a new one. Ask whether to reuse a plausible duplicate.

## Classifications and release

Apply the configured ticket classification and needs-details state.

Inspect available labels and their descriptions in the target repository.
Select existing labels that match the ticket's purpose and affected area.
Examples include `bug`, `enhancement`, `documentation`, and component labels when those labels exist and fit.
Use exact repository label names and meanings, including relevant user-requested labels.
Retain required classification and needs-details labels. If no additional label fits, use only the required labels.
Report any unavailable user-requested labels in the preview.

For a Jira tracker whose project rules map repositories to labels, apply exactly one repository label:

- Select the repository that the ticket's work applies to. Start from the current repository's `origin` remote, normalized as in [the contract lookup](../setup-bb-skills/references/contract-lookup.md#normalize-a-remote). When the conversation says that the work applies to a different mapped repository, use that repository.
- When no mapped repository matches, or the repository is unclear, ask the user which repository the work applies to.
- A ticket applies to one repository. When the work spans more than one mapped repository, stop and ask the user for direction.
- Apply the label that the project rules map to the selected repository when that label exists in the tracker. Otherwise report it as unavailable in the preview.

For GitHub Issues, release grouping means the milestone that represents the development phase.

If the user supplied a release grouping, use it without a separate selection question. Omit release grouping only when the contract says it is not used.

Otherwise infer the release grouping from two facts: what the grouping represents and what the ticket does.

- Read the name and description of each available release grouping. If a grouping has no written meaning, assume one and state it in the preview.
- Select the grouping whose meaning matches the ticket's work. Example: a ticket for a final production asset belongs in a late phase, even while the project is in a prototype phase.
- Base the selection on that match only. The active grouping and the groupings of earlier tickets are not evidence.
- When you create more than one ticket, select a grouping for each ticket separately.

Ask the user to confirm the selection. If no fit is defensible, ask the user to choose.

Do not create missing classifications, labels, or release groupings. Direct configuration problems to `$setup-bb-skills`.

## Ticket dependencies

Read every existing ticket in the selected release grouping whose Project Status is not `Done`, including `In Progress` tickets.
Inspect each ticket's scope, available acceptance criteria, and current blocking relationships.
Identify prerequisites for the new ticket, existing tickets that require the new ticket, and existing relationships affected by its scope.

Use the contract's configured blocking mechanism. For GitHub Issues, use native `blocked by` / `blocking` relationships.
Keep Project Status separate from dependencies. Preserve existing Project Status values.

Propose additions for missing prerequisites and removals or replacements for dependencies that the new context shows are obsolete.
Limit changes to the new ticket and reviewed unfinished tickets in its release grouping.
Preserve valid and unrelated relationships, including dependencies outside that release grouping. Keep the resulting dependency graph acyclic.

Treat a blocker as work that must finish before the dependent ticket can proceed.
An earlier TODO position alone does not establish a dependency. Creating a new ticket does not complete a prerequisite.
A ticket remains blocked while any unfinished prerequisite remains.

## Project position

Inspect the existing tickets in the project's TODO column within the selected release grouping.
If the user specified where the new ticket belongs, use that position.
Otherwise infer its position from the reviewed dependencies and intended work order.

## Approval and creation

Preview:

- tracker target;
- title and complete body;
- each omitted approach;
- ticket classification;
- needs-details state;
- complete label set and the reason for each additional label;
- repository label and the repository that it comes from, when the project rules map repository labels;
- release grouping, the reason for it, and each assumed grouping meaning;
- intended position in the project's TODO column;
- every proposed blocker addition, removal, or replacement, with affected ticket identifiers, dependency direction, and a reason.

Wait for explicit approval of the ticket and all proposed dependency changes in the same preview.
Then:

1. Create the ticket with the approved classifications, labels, and release grouping.
2. Ensure the ticket belongs to the configured project and its TODO column.
3. Move the ticket to the approved position.
4. Apply the approved blocker additions, removals, and replacements.
5. Read back each affected ticket's native relationships and remaining unfinished blockers, plus the new ticket's neighboring TODO tickets.
6. Read back the ticket's labels, including the repository label, and verify every confirmed value. Report each ticket's resulting blocking state.

Create no specification or child tasks. On a partial failure, do not delete the ticket; report what succeeded and what remains.
