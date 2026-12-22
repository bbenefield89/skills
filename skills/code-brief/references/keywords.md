# Keyword scopes

The keyword picks what code-brief reads. Natural-language requests remain valid.
Square brackets mark an optional argument; angle brackets mark a required value.

| Keyword | Subject |
|---|---|
| *(none)* | The change in focus in the conversation, such as a pull request under review or a ticket just implemented. When there is none, `branch main` against the local `main` ref. |
| `changes` | All uncommitted changes: staged edits, unstaged edits, and untracked files. |
| `staged` | Only changes staged for the next commit. |
| `unstaged` | Edits not staged, plus untracked files. |
| `head` | Changes introduced by the latest commit at `HEAD`. |
| `branch [base]` | This branch's own commits since it left the base branch. |
| `file <path>` | What the code in that file does today. No diff. |
| `system <name>` | What a system does today across its files. No diff. |

## Rules for every scope

- Resolve references to concrete commits locally. Use local refs only: `main`, never
  `origin/main`. No fetch.
- Keep the scope the user picked. If it is empty, say so in one sentence and stop.
- Untracked files exclude ignored files unless the user explicitly includes them.
- In detached HEAD state, say so on the page. Do not invent a branch name.
- Before the first commit, `changes` and `staged` treat staged files as additions;
  `head` and `branch` have nothing to show, so say so and stop.

## The default: the change in focus

Resolve the change the conversation is about to the scope that matches it: a pull
request's source branch as `branch <its target>`, a ticket just implemented as `changes`
when its work is uncommitted, or as `branch` when it is committed. When the pull request's
branch is not checked out locally, read the pull request's diff instead, and say on the
page that the brief comes from the pull request.

## `branch [base]`

Baseline:

```
git rev-parse --abbrev-ref HEAD
git rev-parse --verify <base>
git merge-base <base> HEAD
git rev-list --count <base>..HEAD
git log --oneline <base>..HEAD
```

Guards (reply in one plain sentence, and build no page):

- the current branch is the base
- the local base ref does not exist
- there is no unique merge base

Use an explicit base exactly as given. With no base, use local `main`.

If `origin/<base>` exists locally and the local base is behind it, say on the page that
the baseline may be stale, and tell the user in the reply to run `git pull` on the local
base for a cleaner baseline.

**Isolate the ticket's own commits.** `<base>..HEAD` often includes merged-in base drift
or unrelated work. On one real branch, 7 commits showed but only 3 were the ticket, and
the drift buried the real changes. Do not describe the combined diff. Instead:

1. Find the ticket key in the branch name (a key such as `PROJ-123`, or an issue number).
2. Take the branch's own commits: those whose message carries the key. Where no key
   exists, use `git log --first-parent --no-merges <base>..HEAD`.
3. Leave every other commit's changes out of the brief.
4. Read each commit with `git show <sha>`. Use `git diff <first>^..<last>` only when the
   ticket commits are contiguous and no merge sits between them.

## Uncommitted scopes

- `changes`: inspect the index, the working tree, and untracked files.
  `git diff HEAD` alone misses untracked files. When unstaged edits cancel staged ones,
  read both layers and note the difference.
- `staged`: `git diff --cached`. Read index versions when working-tree edits differ.
- `unstaged`: `git diff`, plus untracked files.

## `head`

Compare `HEAD` with its first parent. For a merge commit, say on the page that this is the
first-parent difference. For an initial commit, compare against an empty tree.

## `file <path>` and `system <name>`

There is no diff and no commit isolation. Use the current working tree unless the user
names another version. For `system`, locate the system's files first. The three questions
describe the code as it is today (see `SKILL.md`). The page still has a map, and neither
the map nor the flow diagram marks any part as new or changed.
