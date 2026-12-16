# Phase 1: preview (read-only)

Nothing changes in this phase. Do not ask for approval to read.

## 1. Refresh every repo

For each repo in [repos.md](repos.md):

```bash
git -C <repo> fetch origin --tags
git -C <repo> fetch origin main
```

Compare against `origin/main`, never local `main`. Local refs and tags can be stale. If a fetch
fails, mark that repo as an unknown in the preview and continue with the other repos.

## 2. Find each production base from evidence

Do not assume that the newest local tag is in production.

1. Read the FACS versions with the repo's prefix. Find the newest **released** version and read the
   tag from its description, for example `[FSI] Bridger 2.1` with description `v2.19.0`.
2. Check that the tag exists: `git -C <repo> rev-parse --verify "<tag>^{commit}"`.
3. Compare with the newest `vX.Y.Z` tag. If they differ, believe the released Jira version, and
   name the difference in the preview. Example: the handover note said FSI was on v2.18.0, but Jira
   showed that v2.19.0 had shipped since.
4. Look for hotfix tags (a Z bump) newer than the base. A hotfix that shipped since the last release
   limits the cut (see the rules below).

Record each base as `<tag> · <short sha>` with the evidence in one sentence.

## 3. List the tickets since the base

Use the method from `C:\repos\Fsi\.claude\skills\next-release-candidate\SKILL.md` in every repo:

```bash
base=$(git -C <repo> merge-base <tag> origin/main)
git -C <repo> log $base..origin/main --reverse --format="%H%x09%cI%x09%s"
```

- Take the first `FACS-\d+` in each subject (case-insensitive, upper-case the key).
- Keep the first landing of each ticket. Skip commits with no key, and count them.
- Then read each ticket's current status and summary from Jira in one JQL call.

## 4. Propose a cut for each repo

A cut is one commit on origin/main. Every ticket at or below it ships. Apply these rules:

- Every ticket at or below the cut must be in Deploy to Production or Done. The highest safe cut is
  the last ready ticket before the first ticket that is not ready.
- Tickets above the cut, for example in Ready for QA or Code Review Pass, wait for the next release.
- A hotfix released since the last release: the cut must be at or above its merge back into main.
  Otherwise the hotfix is lost.
- A ticket key that appears in two repos ties those releases together. Both parts must be ready
  before either repo can ship past it.
- Must-ship tickets: the user may name tickets that must ship, for example FACS-1187. For each one,
  say whether the cut can include it. If not, name each ticket that stands in the way and its status.
- A merge that changes only non-prod config, for example non-prod Terraform, is shipped by the cut
  but can stay out of the Jira release. Flag it here, and decide in Phase 2.

Also read the Fix Versions of the tickets. Flag a ticket whose Fix Version looks wrong, for example
a Done ticket on a version that was released months ago.

## 5. Propose a version for each repo

From KT 03 section 3.4, `X.Y.Z`:

- **Y** is a standard release. It is the default.
- **X** is a breaking change. "Breaking" means that a real consumer breaks. This is a judgement
  call: give the consumer and the reason, and ask the user.
- **Z** is a hotfix. This skill does not prepare hotfixes, but it reads hotfix tags.

Give a one-line reason for each version.

## 6. Find the Jira release versions

Find the unreleased FACS versions for each product and their release dates. Match them by the name
pattern `[<PRODUCT>] <sprint> <n>.<m>`. If a version is missing, show the expected name in the
preview as "not created yet". Phase 2 stops on a missing version. Never create one.

## 7. Publish the preview artifact

Fill [the template](../assets/release-preview-template.html). Copy it to scratch space, replace the
`__TITLE__` and `__DESCRIPTION__` placeholders, and replace `__RELEASE_DATA__` with one JSON object
in this shape. Escape `</` as `<\/` inside the JSON.

```json
{
  "headline": "FACS-1187 passed QA, so FSI is clear to ship on Thursday",
  "lede": "Two or three sentences: the verdict, what blocks, what waits.",
  "snapshot": "Read-only snapshot from Jira and git, taken 16 December 2026. Nothing was changed.",
  "figures": [{"value": "0", "label": "tickets blocking the cuts"}],
  "repos": [{
    "name": "Fsi", "sub": "FSI API, Interface, Orchestration",
    "base": "v2.19.0 · 4612ed59", "evidence": "Jira “[FSI] Bridger 2.1”, released 10 Dec.",
    "version": "v2.20.0", "versionNote": "proposed", "why": "Y bump. Nothing breaks for consumers.",
    "jira": "[FSI] Bridger 2.2, release date 17 Dec", "cut": "FACS-1187", "highlight": ["FACS-1187"],
    "tickets": [{"key": "FACS-1187", "status": "Deploy to Production", "merged": "2026-12-15",
                 "summary": "Fix chart failures on a partial Condition date", "isNew": false}]
  }],
  "blockers": {"title": "Nothing blocks the cuts", "body": "One paragraph.",
               "moveUp": ["FSI: FACS-1149 needs QA."]},
  "changes": {"title": "Since 15 December", "items": ["FACS-1187 moved to Deploy to Production."]},
  "ties": "Cross-repo ties and hotfixes, one paragraph.",
  "unknowns": ["FACS-1298 is Done, but its Fix Version looks wrong."]
}
```

- `tickets` are in landing order, oldest first. Set `cut` to null for a repo with no release.
- `versionNote` is `proposed`, `no release`, or `not deployed alone` (Ccs.Sdk).
- `changes` is optional. Use it when an earlier preview from this release exists in the
  conversation, and list only what changed since it.
- Keep summaries to the Jira title, shortened. No PHI.

Publish it as a private artifact with the `Artifact` tool (icon `train`). On a re-run in the same
conversation, publish the same file path again so the URL stays the same.

## 8. Ask for approval

Give the artifact link and a short table: repo, base, cut, version, Jira version. Then ask one
question: approve the cuts and versions, or change them. Re-publish after each change. Phase 2
starts only after an explicit yes.
