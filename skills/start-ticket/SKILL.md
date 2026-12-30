---
name: start-ticket
description: Syncs the local repository with origin, switches to or creates the branch for a Jira or GitHub ticket, moves a ticket on a new branch to the in-progress status of its board, and gives a short summary of the ticket. Use when the user starts a new chat on a ticket, types "/start-ticket FACS-899" or a ticket URL, or says "sync with remote, switch to <ticket>, and explain it".
---

# Start a ticket

## Shared writing standard

Before you write user-facing prose or artifact prose, read and apply
[the shared ASD-STE100 skill](../asd-ste100/SKILL.md). Preserve this skill's required output contract.

If the shared skill or profile is unavailable, state that limit in the response.
This notice is the only exception to an exact-output rule.
Then apply ASD-STE100 as closely as possible from the available context.

Name the session after the ticket, sync with origin, put the session on the ticket branch, and explain the ticket. Do that work and nothing else: make no code edits, run no build, and create no worktree. The one tracker write is the status move in step 7, and only for a new branch. Do not offer or start a code review. The user decides the next step.

## Input

A ticket reference and an optional branch name, for example `/start-ticket FACS-899` or `/start-ticket https://github.com/<owner>/<repo>/issues/123 my-branch`.

Find the tracker from the form of the reference:

| Reference | Tracker | Fetch |
|---|---|---|
| Jira URL, or a key that matches `[A-Z][A-Z0-9]+-\d+` when the tracker contract does not name GitHub | Jira | The Jira/Atlassian MCP tools or connector. Take the site from the URL when one is given. Otherwise get the cloudId from the accessible-resources lookup. Never hard-code a site. |
| GitHub issue URL, `#123`, or a key that matches `[A-Z][A-Z0-9]+-\d+` when the tracker contract names GitHub | GitHub | The `gh` CLI: `gh issue view <number> [--repo <owner>/<repo>]` |
| Bare number, or unclear form | From the tracker contract | Find the contract with [the contract lookup](../setup-bb-skills/references/contract-lookup.md). If no contract is found, ask the user. |

For a key that matches `[A-Z][A-Z0-9]+-\d+`, find the tracker contract with [the contract lookup](../setup-bb-skills/references/contract-lookup.md):

- When the contract names GitHub, the key is a GitHub issue. The issue number is the digits after the `-`: `HW-20` is issue #20. Accept any letter prefix that matches the pattern.
- When the contract names Jira, or no contract is found, the key is a Jira key.

## Steps

1. **Name the session.** Do this step only when a tool that renames the current session is available, such as `set_session_title` in the Claude desktop app. Otherwise go to step 2, and do not read the title file.

   Find the title of the repository with [the session titles reference](../setup-bb-skills/references/session-titles.md), and replace `{key}` with the ticket key, as that reference defines it: the full Jira key, such as `BIL-20`, or the GitHub issue number without `#`, such as `20`.

   - **Missing or malformed:** stop before step 2, so that nothing changes. Say which result you found, and for a malformed file, what is wrong. Ask the user to choose: run `setup-bb-skills`, or continue with the bare key this one time. When the user chooses setup, stop this skill; the user starts the ticket again after setup. When the user chooses to continue, rename the current session to the bare key, such as `BIL-20` or `20`, and go to step 2. Never create or repair the file.
   - **A title:** rename the current session to it. When the rename is declined or fails, keep the current title, and continue.
2. **Check the working tree.** Run `git status --porcelain`. If it shows changes, stop before any checkout. List the changed files and ask the user how to proceed. Never move, stash, or discard uncommitted work without the user's choice.
3. **Sync the default branch.**

   ```bash
   git fetch origin --prune
   git symbolic-ref --short refs/remotes/origin/HEAD   # e.g. origin/main
   git checkout <default>
   git merge --ff-only origin/<default>
   ```

   If `origin/HEAD` is not set, use `main`, and say so. If the fast-forward fails, stop and report.
4. **Resolve the branch name.** Use the name the user gives. If they give none, follow the repo's pattern: read `docs/process/git.md` if it exists, and look at existing names with `git branch -a`. Jira repos usually use the bare key, such as `FACS-899`. Find matches with `git branch -a --list "*<TICKET>*"`. If no pattern is clear, ask the user once.
5. **Switch or create.** Use the one case that applies:

   | State | Command | Usual next step |
   |---|---|---|
   | Local branch exists | `git checkout <branch>`, then `git merge --ff-only origin/<branch>` if the remote branch exists | PR review |
   | Remote branch only | `git checkout -b <branch> --track origin/<branch>` | PR review or continued work |
   | Neither exists | `git checkout -b <branch> origin/<default>` | New work from the latest default branch |

   If a local branch and its remote branch have diverged, stop and report. Do not reset or rebase.
6. **Fetch the ticket** with the tool from the input table. If the tool or `gh` is not available or not authenticated, keep the git result and say that the ticket could not be fetched, and why.
7. **Move the ticket to in progress.** Do this step only in the "Neither exists" case of step 5. In the other cases, leave the status alone and report "not moved: existing branch". Do not ask for confirmation.

   - **Move only a ticket that is not started or is held.** Find this from the workflow, not from a fixed list of names. In Jira, the status category is "To Do" (such as OPEN, TODO, or BACKLOG), or the status is a blocked or on-hold status. A ticket that is in progress, in review, in QA, or done does not move: report "not moved: already <status>".
   - **Jira.** Read the transitions that the issue offers now with the Jira/Atlassian MCP tools or connector. Select the transition whose target status is in the "In Progress" category. When more than one qualifies, prefer the one named like "In Progress" or "Start Progress". When none qualifies, or the choice is still unclear, do not transition: report "not moved: <reason>" and list the available transitions. Never hard-code a status ID or a transition ID.
   - **GitHub.** Set the Status field of the issue's GitHub Projects item, as [the GitHub Projects reference](references/github-projects.md) states.
   - **A failure.** When the tool is not available, not authenticated, or the write fails, keep the git result and the summary, and report "not moved: <error>". Never stop the skill because of this step.
8. **Explain the ticket.** Write a short summary only, in the format of the [Output](#output) section. Do not invoke or turn on the `tldr` skill: it is a persistent mode, and this skill needs one short summary.

## Output

When the steps are complete, reply with this format:

```markdown
[<KEY or #N>: <short title>](<url>)

- **Problem:** <what is wrong or missing now, and its effect>
- **Work:** <what the ticket asks for>
- **Size:** <Small, Medium, or Large>, <the reason: the parts that change>
- **Catch:** <the unknown, dependency, risk, or deadline that matters most>

**Branch:** `<branch>` (<case from step 5>) · default branch `<default>` at `<short sha>`

**Status:** <from> → <to>, or not moved: <reason>
```

Example of the ticket part:

```markdown
[SHOP-42: Keep the cart after sign-in](https://<site>/browse/SHOP-42)

- **Problem:** When a guest signs in, the cart becomes empty. The guest must add each item again.
- **Work:** Merge the guest cart into the account cart at sign-in, and add the quantities of items that are in both.
- **Size:** Small. It is mostly one service (`CartService`) and unit tests.
- **Catch:** The ticket does not say what to do when an item is out of stock.
```

- Link the full first line to the ticket. Shorten a long ticket title to a few plain words.
- Write one or two short sentences for each point. Use plain words, and name a code symbol only when it helps the user find the work.
- Get each point from the ticket. The size is your estimate from the ticket text: do not search the code for it. When the ticket has too little detail for a size, write "Unclear" and the reason.
- Omit **Catch** when the ticket has none. Do not invent one.
- Give the same output for a new branch and for an existing branch, except for the status line. Stop after the status line.
