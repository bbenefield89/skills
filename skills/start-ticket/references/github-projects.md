# Move a GitHub issue to in progress

A plain GitHub issue has only the open and closed states. The in-progress status is the Status field of a GitHub Projects item. Use the `gh` CLI. The token needs the `project` scope: when a call fails for scope, report "not moved: the gh token needs the project scope (gh auth refresh -s project)".

1. **Find the project item.** List the projects that hold the issue:

   ```bash
   gh issue view <number> --repo <owner>/<repo> --json projectItems
   ```

   - **No project:** report "not moved: the issue is in no project".
   - **One project:** use it.
   - **More than one project:** use the project that the tracker contract names as the Target. Find the contract with [the contract lookup](../../setup-bb-skills/references/contract-lookup.md). When no contract names one of the projects, report "not moved: the issue is in more than one project", and list the projects.
2. **Read the Status field.** Get the project number and owner, then run `gh project field-list <number> --owner <owner> --format json`. Find the single-select field named `Status`. When there is none, report "not moved: the project has no Status field".
3. **Check the current status.** Run `gh project item-list <number> --owner <owner> --format json`, and find the item of the issue and its current Status. Move the item only when the status means not started or held, such as Todo, Backlog, or Blocked, or when the status is empty. Otherwise report "not moved: already <status>".
4. **Select the option.** Select the Status option that clearly means in progress, such as "In Progress" or "Doing". When no option clearly means in progress, report "not moved: no in-progress option", and list the options.
5. **Set the status.**

   ```bash
   gh project item-edit --id <item-id> --project-id <project-id> --field-id <field-id> --single-select-option-id <option-id>
   ```

   Get the project ID from `gh project view <number> --owner <owner> --format json`. The equivalent `gh api graphql` calls are also correct. Report `<from> → <to>`.
