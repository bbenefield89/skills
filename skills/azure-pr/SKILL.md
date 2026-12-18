---
name: azure-pr
description: Create an Azure DevOps PR for the current branch with required reviewers, or vote on a PR as a reviewer, and move and assign its Jira ticket to match. Use when the user says "create a PR", "open a PR with Ray and Diellza", "approve this PR", "approve with suggestions", "wait for author", or "reject the PR".
argument-hint: "create [reviewers...] [--optional <name>] [--draft] [--target <branch>] [--yes] | review approve|suggest|wait|reject [PR id or link] [--yes]"
---

# Azure PR

## Shared writing standard

Before you write user-facing prose, PR titles, or PR descriptions, read and
apply [the shared ASD-STE100 skill](../asd-ste100/SKILL.md). Preserve this
skill's required output contract.

The preview and the report use one fixed format: a Markdown table with the
columns `What`, `From`, and `To`. Each row is one write. Write `—` in `From`
when nothing exists before the write. After the table, put an empty line. Then
show these lines in this order:

1. One `⚠ <text>` line for each warning and for each skipped write.
2. Each question for the user.
3. The approval question: `Approve?`.

Show only the table and these lines. ASD-STE100 does not change them into full
sentences. ASD-STE100 applies to the PR title, the PR description, and the
prose of this skill.

If the shared skill or profile is unavailable, state that limit in the response.

## What this skill does

This skill has two modes. Each mode writes to Azure DevOps and to Jira:

- `create`: Create a PR for the current branch, add or pick the reviewers, and move the
  Jira ticket into review. Follow [create.md](references/create.md).
- `review`: Cast the user's vote on a PR, and then move or hand off the Jira
  ticket. Before an `approve` vote, resolve the open threads that the user
  started. Follow [review.md](references/review.md).

If the user gives no mode, select the mode from the request. If the request
does not identify one mode, ask.

The skill never completes, merges, or abandons a PR. It never posts PR comments
and never changes branch policies. The only thread change is for an `approve`
vote: the skill sets the status of each open thread that the user started to
resolved.

## Confirmation

Each mode shows one preview of every Azure DevOps write and every Jira write.
Wait for the user's explicit approval, and then do the writes. With `--yes`,
skip the wait and do the writes after the preview.

Request fresh approval when new information changes a write after the preview.

## Shared lookups

**Repository.** Read `git remote get-url origin`. Parse the organization,
project, and repository from the URL. For example,
`https://RevCycleDevOps@dev.azure.com/RevCycleDevOps/CorroComplete/_git/Fsi`
gives `https://dev.azure.com/RevCycleDevOps`, `CorroComplete`, and `Fsi`.
Pass `--org`, `--project`, and `--repository` explicitly on every `az` call.
The machine has no `az devops configure` default.

**Jira key.** Extract the first match of `[A-Z][A-Z0-9]+-\d+` from the branch
name. Branches usually are the bare key, such as `FACS-895`. If the branch has
no key, use the PR title. If neither has a key, ask the user.

**Jira site.** Use cloudId `f1dfcd28-8b1b-4aa4-a12e-b0e253cc07aa`
(`corrocomplete.atlassian.net`).

**People.** Resolve each reviewer name against the user-scoped alias file
`~/.claude/azure-pr/reviewers.json`. Match the name, or any alias, without
case. Each entry has `name`, `aliases`, `email`, `adoId`, `role`, and
`autoPick`. Developer entries also have `region` (`US` or `Kosovo`). Create mode
uses `region` and `autoPick` to pick reviewers when the user names none. An
entry with `autoPick: false` is used only when the user names that person.

- If a name matches two or more entries, ask which person.
- If a name matches no entry, ask for the email. Offer to add the person to the
  alias file.
- Do not use `az devops user show`. The user does not have the permission to
  read the user directory. Pass emails directly to `az`.

To find a person's Jira account, call `lookupJiraAccountId` with the email.
Assign a ticket with `editJiraIssue` and the `assignee` field set to that
`accountId`.

**Jira workflow.** Read [jira-workflow.md](references/jira-workflow.md) before
you plan any Jira write.

## Report

After the writes, read back each changed item. Show the table from the preview
again with a fourth column, `Result`. Put one of these values in each row:

- `done` when the readback confirms the write.
- `failed: <short error>, <manual action>` when the write failed or the
  readback does not match the plan.
- `skipped: <reason>` when the skill did not do the write.

In create mode, write the new PR ID and the PR state from Azure DevOps in the
`To` cell of the `PR` row. After the table, put an empty line. Then show the
`⚠` line of each skipped write from the preview, the PR link, and the Jira
ticket link. The report has no approval question.

Report a write as done only after the readback confirms it.

```markdown
| What | From | To | Result |
|---|---|---|---|
| PR 5242 vote | Wait for author | Approve | done |
| Jira status | PR Code Review | Code Review Pass | done |
| Jira assignee | you | Ben Pula | failed: 403, assign it in Jira by hand |

https://dev.azure.com/RevCycleDevOps/CorroComplete/_git/Fsi/pullrequest/5242
https://corrocomplete.atlassian.net/browse/FACS-1223
```
