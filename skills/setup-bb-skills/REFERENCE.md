# BB Skills Setup Reference

## Required conceptual mappings

Resolve and confirm each concept independently:

| Concept | Question the contract must answer |
| --- | --- |
| Tracker | Where do tickets and tasks live? |
| Target | Which repository, project, space, or board owns them? |
| Ticket | How does the tracker classify a deliverable outcome? |
| Task | How does it classify an implementation step? |
| Agent executor | How is an agent-executed task represented? |
| Human executor | How is a human-executed task represented? |
| Needs details | How is a lightweight ticket marked before specification? |
| Release grouping | How is a ticket assigned to a release, if at all? |
| Task release behavior | Do tasks inherit, duplicate, or omit release grouping? |
| Parent-child | How are tasks attached to their ticket? |
| Blocking | How are task dependencies represented? |

A concept may be represented by a label, issue type, field, status, relationship, or another tracker-native mechanism. Record `Not used` explicitly when the user declines a concept.

## Resolution rules

- Reuse compatible existing configuration.
- Treat contradictory meanings, duplicate classifications, and ambiguous targets as conflicts.
- Ask before changing an existing name or meaning.
- Prefer native relationships when the user confirms them.
- A textual fallback is a distinct configuration choice, not an automatic downgrade.
- Never place credentials, tokens, or private connection material in a contract of either scope or in `index.json`.
- Discover tracker operations from available tools and current capabilities; do not require a hardcoded platform recipe.

## Contract scope

A contract has one of two scopes. [The contract lookup](references/contract-lookup.md) gives the order in which the consuming skills read them.

- **Repository scope:** the contract is `docs/process/tickets.md` in the repository, with the `AGENTS.md` index row. It suits a repository whose team accepts the file.
- **User scope:** the contract is a file in `~/.agents/bb-skills/contracts/`, with an entry in `~/.agents/bb-skills/index.json`. It writes nothing in the repository. It suits a shared repository where the user is the only person who uses these skills.

When the repository has `docs/process/tickets.md` or the legacy contract, keep repository scope. When it has neither, ask the user which scope to write. Ask every time, and select no default. When a user contract matches the repository, read its values as existing configuration.

When the user selects repository scope and a user contract also matches, leave the user contract in place. Its pattern can match other repositories, and the repository contract wins in this repository.

## Contract document

Write the tracker contract and the ticket rules to the contract file of the selected scope from [templates/tickets.md](templates/tickets.md). Replace each placeholder in the Tracker contract with a confirmed value. Write only confirmed repository configuration. Keep the table shape exactly, because other skills and scripts read the rows.

The block starts with `<!-- setup-bb-skills:tickets:start;version=<N> -->` and ends with `<!-- setup-bb-skills:tickets:end -->`. The owner of the file owns all text outside the block, including its project rules: the repository for repository scope, and the user for user scope. Never change that text.

Compare only the block with the template filled with the confirmed values. Ignore line-ending differences.

- **Missing:** the file does not exist. Propose to write the whole template file with the values.
- **Current:** the block version and the filled block match. No-op.
- **Outdated:** the block version is lower than the template version, or a confirmed value changed. Show the difference, and propose to replace the block.
- **Edited block:** the version matches, but the text does not. Show the difference. Ask whether to move each edit to `## Project rules` as a P rule, or to discard it. Then replace the block.
- **No block:** the file exists without markers, or with duplicate or malformed markers. Show the file, and ask how to proceed.

To change a rule, edit only the template, and raise the version in its start marker by one in the same change.

Do not add instructions for running skills, domain-document rules, PR lifecycle, task closure, or implementation order.

## User contract

For user scope, write these files in `~/.agents/bb-skills/`. Create the folder and its `contracts/` folder when they do not exist.

- **Contract file:** `contracts/<name>.md`. Propose `<name>` from the tracker target, such as `facs.md`, and use the name that the user confirms. When the file exists, apply the block states above to it.
- **Index entry:** an entry in `index.json` with the format in [the contract lookup](references/contract-lookup.md). When the file does not exist, create it as `{ "contracts": [] }`. Propose the exact normalized remote of the repository as the pattern. When the user wants one contract for many repositories, propose a wider pattern, such as `dev.azure.com/<org>/*`.

Before you propose the entry:

- Do not add a second entry with the same pattern. When one exists, propose to change only its `contract` path, and only when the path differs.
- When another entry with a different contract also matches the repository, show both entries, and ask the user how to resolve the overlap.
- When the contract file is also named by other entries, list those patterns in the proposal. A change to the file applies to each repository that they match.

Keep `index.json` valid JSON, and preserve every other entry.

## Session title

Write the confirmed title to `~/.agents/bb-skills/session-titles.json`, in both scopes. [The session titles reference](references/session-titles.md) gives the format, the value of `{key}`, and how `start-ticket` reads it. When the file does not exist, create it as `{ "titles": [] }`.

Ask for the title in this order:

1. When an entry matches the repository, propose its title first.
2. Offer the two shapes for the confirmed tracker, from the table below. Ask the user for each acronym that a shape needs. Do not invent an acronym.
3. Show the title that each shape gives for an example ticket of the repository.
4. Accept any other title that the user types, when it contains `{key}` one time.

| Tracker | Shape | Example ticket | Title |
| --- | --- | --- | --- |
| GitHub | `<project-ACR>-{key}` | #20 | `HW-20` |
| GitHub | `[<repo-ACR>] <project-ACR>-{key}` | #20 | `[WEB] HW-20` |
| Jira | `{key}` | `BIL-20` | `BIL-20` |
| Jira | `[<repo-ACR>] {key}` | `BIL-20` | `[BAPI] BIL-20` |

- The project acronym names the ticket series, such as `HW` for the issues of `octocat/hello-world`. A Jira key already contains it, so the Jira shapes do not ask for it.
- The repository acronym names the repository, such as `BAPI` for `billing-api`. It is a different value from the project acronym.
- The `[<repo-ACR>]` prefix is the choice of the user for each tracker. It does not belong to one tracker.

- Propose the exact normalized remote of the repository as the pattern. Each repository can have a different title.
- Write an entry also when the title is `{key}`. `start-ticket` stops when the file does not exist, so the file shows that setup ran on this machine.
- Do not add a second entry with the same pattern. When one exists, propose to change only its `title`, and only when the title differs.
- When an earlier entry with a different pattern also matches the repository, it hides the new entry. Show that entry, and propose to put the new entry above it.

Keep `session-titles.json` valid JSON, and preserve every other entry and the order of the entries.

## Legacy contract

Earlier releases wrote the contract to `docs/agents/bb-skills.md`, with this pointer in `AGENTS.md` or `CLAUDE.md`:

```markdown
Tracker conventions for ticket publishing are defined in `docs/agents/bb-skills.md`.
```

Read its values as existing configuration. Propose to write them to `docs/process/tickets.md`, and to remove the legacy file and its pointer in the same change. Text in the legacy file outside the contract shape is project guidance: ask whether to add it as a P rule or to discard it. Remove `docs/agents/` only when it becomes empty.

## AGENTS.md index row

For repository scope, add this row to the `## Before you…` table in `AGENTS.md` when no row names `docs/process/tickets.md`:

```markdown
| create or change a ticket | `docs/process/tickets.md` |
```

When another skill already added a row for the same action, add the path to that row. When `AGENTS.md` does not exist or has no such table, run `$setup-agents-md` first. It creates `AGENTS.md` as an index, and `CLAUDE.md`.

Do not create duplicate sections or rows. Preserve surrounding content.

## External reconciliation

For every confirmed tracker object:

1. Inspect for an exact or semantically compatible match.
2. Reuse a match.
3. Create an absent object only when approved.
4. Change a conflicting object only when the proposal named that exact change.
5. Verify its resulting name, meaning, and availability.

If a platform cannot configure a confirmed mechanism through available tools, report the gap and ask whether the user will configure it manually or approve a fallback. Do not claim completion while the contract and tracker disagree.

## Verification

Confirm:

- the skill-owned block of the contract file contains every confirmed mapping exactly once;
- for repository scope, `AGENTS.md` names `docs/process/tickets.md` in exactly one row;
- for user scope, `index.json` is valid JSON, exactly one entry matches the normalized remote of the repository, that entry names the contract file, and the repository has no new or changed file;
- `session-titles.json` is valid JSON, and the first entry that matches the normalized remote of the repository has the confirmed title;
- no legacy contract or pointer remains, unless the user chose to keep it;
- classifications have the confirmed meanings;
- configured relationships are available;
- no unapproved tracker objects changed;
- a second discovery run proposes no changes.
