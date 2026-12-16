# Repos, products and Jira facts

## Repos

The local clones are under `repo_root` from the config (default `C:\repos`).

| Repo | Product | Jira version prefix | Email file tag | Notes |
|---|---|---|---|---|
| `Fsi` | FSI (Fsi.Api, Orchestration, Fsi.Interface) | `[FSI]` | `FSI` | |
| `Fsi.Config.Api` | CAPI | `[CAPI]` | `CAPI` | Often ships with the Hub. |
| `Fsi.Implementation.UI` | IGNiTE Hub | `[IHUB]` | `HUB` | |
| `JwksManager` | JWKS updater | `[JWKS]` | `JWKS` | Local tags were stale in past runs. Always fetch. |
| `Ccs.Sdk` | Internal NuGet SDK | none | none | Not deployed on its own. See below. |

Each repo is versioned on its own. A repo with no merges since production has no release.

## Ccs.Sdk

The repo has no git tags. The pipeline versions the package `2.2.<build counter>`, so the build
counter is visible only in the pipeline. To report it:

1. Find the SDK version that FSI pins on origin/main:
   `git -C <repo_root>\Fsi grep -h 'Include="Ccs.Sdk.Core" Version' origin/main -- Fsi.Api/Fsi.Api.csproj`
2. Do the same at the proposed FSI cut commit. If the pin changes between the FSI base and the cut,
   say which SDK version ships with FSI.
3. List the Ccs.Sdk merges since the commit that produced the pinned version, if you can find it
   from the history. If you cannot, list the recent merges and mark the mapping as an unknown.

The SDK ships only through the repos that pin it. It gets no Jira version, no rc tag and no email.

## Jira

- Site: `corrocomplete.atlassian.net`, cloud ID `f1dfcd28-8b1b-4aa4-a12e-b0e253cc07aa`, project
  `FACS`. All products share the FACS project and the `FACS-\d+` keys.
- Release version names: `[<PRODUCT>] <sprint> <n>.<m>`, for example `[FSI] Bridger 2.2`. The version
  description holds the git tag, for example `v2.20.0`. The name is a label. The tag in the
  description is what counts.
- Sprints are named after Star Wars characters in alphabetical order. The first release of a sprint
  is `<n>.0`, then `<n>.1`, and so on.
- Archangela Dias creates and releases the versions. Developers do not have the project
  administrator right, and the Jira MCP cannot create or release a version.
- Ready statuses: **Deploy to Production** and **Done**. Typical not-ready statuses above a cut:
  Ready for QA, Code Review Pass, Code Review, In Progress.

### Custom fields

| Field | ID |
|---|---|
| Release Note Summary | `customfield_10143` |
| CAB Risk | `customfield_10056` |
| CAB Impact | `customfield_10955` |
| QA Completed By | `customfield_11025` |
| QA Completed Date | `customfield_10726` |
| Approved By | `customfield_11024` |
| Approval Date | `customfield_10727` |

Retrieval tip: `searchJiraIssuesUsingJql` with view `full` returns custom fields under
`fields.customFields`, keyed by display name, each holding `{id, value}`. One JQL call with
`key in (...)` reads a whole release.

## Git conventions

- Production tags: `vX.Y.Z`. Release candidate tags: `rc/vX.Y.Z`, annotated, created the day before
  the release on the exact cut commit. The prod pipelines deploy whatever the rc tag points to.
- Merge commit subjects look like `Merged PR 5195: FACS-1153: <title>`. The PR number for the rc tag
  message comes from this subject.
- Existing rc tag messages, for the format:
  - `Release candidate v2.19.0 ([FSI] Bridger 2.1, cut at FACS-1153 merge, PR 5195)`
  - `Release candidate v1.4.0 ([CAPI] Bridger 2.0, cut at FACS-1183 merge, PR 5138)`
