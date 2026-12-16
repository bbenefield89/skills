# Config

The config is user-scoped: `~/.claude/ignite-release/config.json`
(`%USERPROFILE%\.claude\ignite-release\config.json` on Windows). It holds the email addresses, so
that no address is in this public repo.

```json
{
  "version": 1,
  "repo_root": "C:\\repos",
  "output_dir": "C:\\Users\\<you>\\OneDrive - CorroHealth\\Desktop",
  "sender_email": "you@example.com",
  "cab_bcc": ["enterprise-cab-alias@example.com"],
  "team_bcc": ["teammate1@example.com", "teammate2@example.com"]
}
```

| Key | Meaning |
|---|---|
| `repo_root` | The folder that holds the local clones in [repos.md](repos.md). |
| `output_dir` | Where the `.eml` drafts go. Default: the user's OneDrive Desktop. |
| `sender_email` | The To line and the `from` of each email. |
| `cab_bcc` | The enterprise CAB alias. |
| `team_bcc` | The whole team. |

## First run

When the file is missing:

1. Ask for each value, one question at a time. Offer defaults: `C:\repos` for `repo_root`, the
   OneDrive Desktop for `output_dir`, and `git config user.email` for `sender_email`.
2. For the BCC lists, the recipient table on the Confluence page
   [Deployment](https://corrocomplete.atlassian.net/wiki/spaces/FSI/pages/1431830529/Deployment)
   is a starting point. It is out of date. Remove people who have left, such as Tom Duke, and ask
   the user to add newer team members.
3. Show the file content, and write it only on a yes. Then say where it is.

When the user says "reconfigure ignite-release", run the first-run questions again with the current
values as defaults. Never write an address from the config into this repo, the artifact, or a tool
call other than the email payload.
