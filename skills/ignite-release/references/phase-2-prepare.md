# Phase 2: preparation

Every change in this phase asks first. Show the exact change, wait for an explicit yes, make the
change, read it back, and record the result for the step log. Ask one question at a time.

"The release" below means the tickets at or below the approved cuts, minus the tickets that the user
agrees to leave out.

## 1. Code freeze

Ask the user whether a code freeze is in effect. If one is, stop and ask how to continue.

## 2. Jira release versions

For each product that releases, confirm that the version:

- exists, with the name from Phase 1, for example `[FSI] Bridger 2.2`;
- is unreleased;
- has the release date set. The CAB email uses this date.

If a version is missing, or has no release date, stop. Ask the user to have Archangela Dias create
it or set the date. Never create or release a version. Check that the description holds the
approved tag. If it does not, tell the user, because only the product owner can edit it.

## 3. Pre-deployment checklist, for each ticket

The checklist comes from the Confluence page
[Deployment](https://corrocomplete.atlassian.net/wiki/spaces/FSI/pages/1431830529/Deployment).
Read all the tickets with one JQL call in view `full`. Show one table: ticket, then one column for
each check, with a mark for pass or the gap.

1. The status is Deploy to Production or Done.
2. The issue type is not Research, and the ticket is not a clone (no "clones" link and no
   "CLONE -" title).
3. The assignee is the original developer: the author of the merged PR. Compare by name.
4. CAB Risk and CAB Impact are set.
5. QA Completed By and QA Completed Date are set.
6. Approved By and Approval Date are set.
7. The Release Note Summary is set, and a general audience can read it. The email goes to everyone.

Then take the gaps one at a time. For each gap, offer the choices. Known norms to offer:

- **Approved By and Approval Date** have not been set in recent releases. Offer to accept the gap
  for the whole release as one choice.
- **The release ticket** (for example FACS-1292 "Bridger 2.2 release") only tracks time. Leave it
  out completely: no Fix Version and no field edits. Suggest a rollback line for the email instead
  (Phase 3).
- **A non-prod config ticket** (for example FACS-1249, non-prod Terraform) can stay out of the Jira
  release.
- **Missing QA fields**: offer to derive them with the `cab` skill, `--qa-completed`, after a preview.
- **A technical Release Note Summary**: offer a plain rewrite. Write it to Jira only on a yes.

A ticket that fails check 1 stops the skill (see the stop conditions in SKILL.md).

## 4. Fix Versions

Show one table: ticket → version, for every ticket in the release. Get one yes for the table. Then
set `fixVersions` to the version **id** with `editJiraIssue`, one call per ticket. Confirm with
JQL: `fixVersion in ("[FSI] Bridger 2.2", ...)`. The result must equal the table, with no extra
ticket. Report each difference.

## 5. CAB

Show each ticket's CAB Risk and CAB Impact with a one-line reason. Offer two choices: keep them, or
run the `cab` skill in analysis mode on the tickets (the ticket keys, with no `--risk` and no
`--impact` flag). The `cab` skill shows its own suggestion and asks before it writes. Check that it
did not pick up a ticket outside the release. Override a rating when the ticket text shows it is
wrong.

Then find the CAB route for the release from the highest ratings:

| Ratings | Route |
|---|---|
| High risk or high impact | CAB must approve before the release. |
| Medium risk | It goes to CAB before the release. |
| Medium impact with low risk, or low impact | Email CAB a notice, then release 24 hours later. |

CAB meets every other Thursday. If the release needs CAB and no CAB meeting is near, decide with the
user whether to request an ad hoc CAB. It needs 24 hours' notice. If yes, the CAB email must say
"Requesting ad hoc meeting for <date>". Record the decision for Phase 3.

## 6. Re-check and tag

Do this the day before the release.

1. Fetch every releasing repo again (`git fetch origin --tags`, `git fetch origin main`).
2. Read the statuses again. Every ticket at or below each cut must still be in Deploy to Production
   or Done. If one is not, stop.
3. For each releasing repo, check:
   - The cut commit is on origin/main: `git -C <repo> merge-base --is-ancestor <sha> origin/main`.
     If not, stop.
   - The tag does not exist: `git -C <repo> rev-parse -q --verify refs/tags/rc/vX.Y.Z` and
     `git -C <repo> ls-remote --tags origin rc/vX.Y.Z` both return nothing. If either returns a
     line, stop.
   - The PR number comes from the cut commit subject (`Merged PR NNNN:`). If the subject has none,
     ask the user.
4. Show the exact commands for all repos, as one batch:

   ```bash
   git -C <repo_root>\Fsi tag -a rc/v2.20.0 <cut sha> -m "Release candidate v2.20.0 ([FSI] Bridger 2.2, cut at FACS-1187 merge, PR 5258)"
   git -C <repo_root>\Fsi push origin rc/v2.20.0
   ```

5. On a yes, run them. Push only the one tag. Never `git push --tags`.
6. Verify each tag: `git -C <repo> ls-remote --tags origin rc/vX.Y.Z`. The `^{}` line must equal the
   cut SHA. If it does not, stop and report. Do not delete or move the tag.

rc tags are permanent. Never delete or move one. The prod pipelines deploy whatever the tag points
to.
