---
name: setup-bb-skills
description: Configures a repository and its issue tracker for the BB ticket publishing skills by reconciling tracker concepts and writing the tracker contract and ticket rules to the repository's docs/process/tickets.md or to a user-scoped contract in ~/.agents/bb-skills, and the start-ticket session title of the repository. Use when a repository needs setup for create-ticket, ticket-to-tasks, or start-ticket, or when its tracker conventions or session title change.
---

# Set Up BB Skills

## Shared writing standard

Before you write user-facing prose or artifact prose, read and apply
[the shared ASD-STE100 skill](../asd-ste100/SKILL.md). Preserve this skill's required output contract.

If the shared skill or profile is unavailable, state that limit in the response.
This notice is the only exception to an exact-output rule.
Then apply ASD-STE100 as closely as possible from the available context.

Configure the repository for the BB publishing skills. Read [REFERENCE.md](REFERENCE.md) completely before discovery.

## Non-negotiable approval gate

Before any local or external write:

1. Inspect the repository and tracker read-only.
2. Resolve every proposed value without inventing it.
3. Present the complete proposed configuration, every local write, and every external mutation.
4. Identify missing, inferred, conflicting, and unsupported values.
5. Wait for explicit approval.

Approval covers only the exact proposal shown. Repeat the gate when a material choice changes.

## Discovery

Inspect:

- repository instructions, `docs/process/tickets.md`, and the legacy contract `docs/agents/bb-skills.md`;
- the user contract in `~/.agents/bb-skills/` that matches the `origin` remote, by the rules in [the contract lookup](references/contract-lookup.md);
- the session title of the repository in `~/.agents/bb-skills/session-titles.json`, by the rules in [the session titles reference](references/session-titles.md);
- Git remotes and evidence of the tracker in use;
- available authenticated tracker tools or connectors, without exposing credentials;
- existing ticket, task, executor, and needs-details classifications;
- existing release grouping, parent-child, and blocking mechanisms;
- compatible existing labels, issue types, fields, statuses, relationships, and duplicates.

Ask the user to confirm the tracker and every conceptual mapping in the reference. Ask rather than assuming that a platform's common convention is wanted.

When the repository has no `docs/process/tickets.md` and no legacy contract, ask the user whether to write repository scope or user scope, as the Contract scope section of the reference states. Ask every time, and select no default.

Ask the user for the session title of the repository, in both scopes. Propose the title of the matching entry first. Then offer the title shapes for the tracker, ask for the acronyms, and accept a custom title, as the Session title section of the reference states.

## Proposal

Present:

- the exact repository and tracker target;
- the contract scope;
- the path of the contract file, and the complete skill-owned block that will be written to it, with the contract values;
- for repository scope, the `AGENTS.md` index row to add, and the legacy contract and pointer to remove;
- for user scope, the `index.json` entry to add or change, and the other patterns that name the same contract file;
- the `session-titles.json` entry to add or change;
- tracker objects to create, reuse, or change;
- unsupported native concepts and any proposed fallback;
- conflicts or legacy configuration that will be preserved.

Do not include unchanged tracker objects as proposed mutations.

## Approved execution

After approval:

1. Reconcile the confirmed tracker configuration using available capabilities.
2. Write the skill-owned block of the contract file as [REFERENCE.md](REFERENCE.md) states. Do not change text outside the block.
3. For repository scope, add the `AGENTS.md` index row. When `AGENTS.md` does not exist or has no `## Before you…` table, run `$setup-agents-md` first. For user scope, add or change the approved `index.json` entry, and write nothing in the repository.
4. Add or change the approved `session-titles.json` entry, as [REFERENCE.md](REFERENCE.md) states.
5. Remove the approved legacy contract and pointer.
6. Preserve unrelated instructions and repository configuration.
7. Verify the contract and tracker match.

Operations must be idempotent. Inspect before creating or updating. Stop on a partial failure and report exactly what changed and what remains.

## Boundaries

Do not write project rules, domain-document conventions, workflow tutorials, PR policy, task-ordering policy, or closure policy. Do not silently create, rename, delete, or reinterpret tracker configuration.
