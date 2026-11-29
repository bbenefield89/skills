# Session titles

`~/.agents/bb-skills/session-titles.json` gives the session title that `start-ticket` sets for a ticket in each repository. `setup-bb-skills` writes the file. `start-ticket` only reads it.

The file is always user-scoped, also when the tracker contract has repository scope. A session title is a preference of the user, not a convention of the team.

`~` is the user's home folder: `$HOME` on macOS and Linux, `%USERPROFILE%` on Windows.

## Format

```json
{
  "titles": [
    { "remote": "dev.azure.com/contoso/billing/billing-api", "title": "[BAPI] {key}" },
    { "remote": "github.com/octocat/hello-world", "title": "HW-{key}" },
    { "remote": "dev.azure.com/contoso/*", "title": "{key}" }
  ]
}
```

- `remote` is a pattern for a normalized remote. It has the same form as a `remote` in `index.json`.
- `title` is the session title. It must contain `{key}` one time. `{key}` alone gives the bare key.
- `{key}` is the ticket key:
  - For a Jira issue, `{key}` is the full Jira key, such as `BIL-20`. The key already contains the project acronym.
  - For a GitHub issue, `{key}` is the issue number without `#`. Issue #20 gives `20`.

| Tracker | Ticket | Title | Result |
| --- | --- | --- | --- |
| Jira | `BIL-20` | `[BAPI] {key}` | `[BAPI] BIL-20` |
| Jira | `BIL-20` | `{key}` | `BIL-20` |
| GitHub | #20 | `HW-{key}` | `HW-20` |
| GitHub | #20 | `{key}` | `20` |

## Find the title of a repository

1. Read the file. When it does not exist, the result is **missing**.
2. When the file is not valid JSON, has no `titles` array, or has an entry without a `remote` string or without a `title` string that contains `{key}`, the result is **malformed**.
3. Run `git remote get-url origin`. Normalize the URL, and compare it with each pattern, as [the contract lookup](contract-lookup.md) states.
4. The **first** entry that matches gives the title. Put a specific pattern above a wider pattern. When no entry matches, or the repository has no `origin` remote, the title is `{key}`.
