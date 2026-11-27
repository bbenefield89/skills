# Tracker contract lookup

The BB ticket skills read the tracker contract from one of two scopes:

- A **repository contract** is a file in the repository. The team can see it.
- A **user contract** is a file in the user's home folder. It keeps personal tooling files out of a shared repository.

Both files have the shape of [templates/tickets.md](../templates/tickets.md). Read a user contract the same way as a repository contract: its Tracker contract section is the contract, and its rules and project rules apply.

`~` is the user's home folder: `$HOME` on macOS and Linux, `%USERPROFILE%` on Windows.

## Lookup order

Use the first step that finds a contract:

1. **Repository contract.** Read `AGENTS.md`, and read the document that its index names for creating or changing a ticket, usually `docs/process/tickets.md`. A repository that has not migrated points to the legacy contract `docs/agents/bb-skills.md` instead. When the repository has one of these, use it, even when a user contract also matches.
2. **User contract.** Run `git remote get-url origin`. Normalize the URL, and match it against the entries in `~/.agents/bb-skills/index.json`, as the sections below state. Read the contract file of the matching entry. This step finds nothing when the repository has no `origin` remote, when the index does not exist, or when no entry matches.
3. **No contract.** Follow the rule of the calling skill for a missing contract. When the calling skill states no rule, stop and direct the user to `$setup-bb-skills`. Do not guess the tracker.

## index.json

```json
{
  "contracts": [
    { "remote": "dev.azure.com/corrohealth/*", "contract": "contracts/facs.md" }
  ]
}
```

- `remote` is a pattern for a normalized remote.
- `contract` is the path of the contract file, relative to `~/.agents/bb-skills/`.

## Normalize a remote

Change the URL to the form `<host>/<path>`:

1. Remove the scheme (`https://`, `http://`, or `ssh://`) and the user part up to `@`, such as `<org>@` or `git@`.
2. In the SSH form `<host>:<path>`, change the first `:` to `/`.
3. Remove a trailing `.git` and a trailing `/`.
4. Change each Azure DevOps form to `dev.azure.com/<org>/<project>/<repo>`:
   - `dev.azure.com/<org>/<project>/_git/<repo>`: remove `_git/`.
   - `ssh.dev.azure.com/v3/<org>/<project>/<repo>`: change `ssh.dev.azure.com/v3` to `dev.azure.com`.
   - `<org>.visualstudio.com/<project>/_git/<repo>`: change it to `dev.azure.com/<org>/<project>/<repo>`.
5. Change all letters to lowercase.

| Remote | Normalized |
| --- | --- |
| `https://contoso@dev.azure.com/contoso/Billing/_git/billing-api` | `dev.azure.com/contoso/billing/billing-api` |
| `git@ssh.dev.azure.com:v3/contoso/Billing/billing-api` | `dev.azure.com/contoso/billing/billing-api` |
| `https://github.com/octocat/hello-world.git` | `github.com/octocat/hello-world` |
| `git@github.com:octocat/hello-world.git` | `github.com/octocat/hello-world` |

## Match a remote

- A pattern matches when it agrees with the whole normalized remote. `*` matches any text, including `/`. Letter case has no effect.
- When one entry matches, use its contract file.
- When more than one entry matches, show the matching entries, and ask the user which contract to use.
- When the contract file of the matching entry does not exist, the contract is absent.
