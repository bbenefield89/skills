# Phase 3: CAB email drafts

Build the CAB email only. Never build the standard release email, and never send an email. The
user sends it.

## 1. Preview all the emails first

For each product that releases, read the tickets at `fixVersion = "<version>"` and show:

- the subject, from the release-notes CAB subject template, for example
  `IGNiTE CAB Production Deployment ([FSI] Bridger 2.2) 17/Dec/26`;
- the item count of each group (Enhancements, Bugs, Tasks);
- the file path: `<output_dir>\<Sprint>-<n>.<m>-<FILE TAG>-CAB.eml`, for example
  `Bridger-2.2-FSI-CAB.eml`. The file tags are in [repos.md](repos.md);
- the release date, and that it came from the Jira version;
- the ad hoc CAB line from Phase 2, if the user asked for one.

Then flag:

- each Release Note Summary that is too technical for a general audience. Bridger 2.2 had two:
  FACS-1155 and FACS-1128. Offer a plain rewrite, and write it to Jira only on a yes;
- the rollback plan, when the release ticket is left out. Suggest a line for the user to add to the
  email body, for example "Rollback: redeploy v2.19.0 (FSI), v1.4.0 (CAPI) and v1.4.0 (IGNiTE Hub).";
- an existing file at a path. Ask before you replace it.

Ask for one yes for the whole set.

## 2. Run release-notes for each product

Invoke the `release-notes` skill once for each product, with:

```text
--release "[FSI] Bridger 2.2" --project FACS --type cab
```

- Let it take the date from the Jira version. Pass `--date` only when the user gave a different date.
- Use the project's default IGNiTE branding. Do not pass `--product`. The Bridger 1.0 and 2.2
  emails used the default band.
- Tell it the output path from the preview. Its renderer is
  `~/.claude/skills/release-notes/lib/render-release-notes.py` and reads a JSON payload on stdin.
  The payload's `out_path` must be the agreed path, and `from` is `sender_email` from the config.
- `release-notes` shows its own preview. When it matches the preview that the user approved, the
  user's yes covers it. When anything differs, show the difference and ask.

After each file is written, read the renderer's result: path, size, subject and counts. A renderer
error stops this product. Report it and continue with the next product only on a yes.

The ad hoc CAB line and the rollback line are not in the renderer output. Tell the user to add them
in Outlook, above the tables.

## 3. Recipients

The renderer fills only the To line. It cannot write CC or BCC. The team's rule (KT 03 section 3.6):

- **To:** the sender (`sender_email`).
- **CC:** none.
- **BCC:** the enterprise CAB alias and the whole team (`cab_bcc` and `team_bcc` from the config).
  BCC stops reply-all storms, and BCC recipients still receive the email.

Give the BCC line ready to paste, with `; ` between addresses, in one code block.

## 4. Step log

End with this report:

```markdown
| Step | Repo or ticket | What was done | Evidence | Status |
|---|---|---|---|---|
| Preview | All repos | Published the release preview | [Release preview](<artifact url>) | Approved |
| Fix Versions | FACS-1187 | Set [FSI] Bridger 2.2 | JQL readback | Done |
| rc tag | Fsi | rc/v2.20.0 on 1a2b3c4 | ls-remote ^{} = 1a2b3c4 | Done |
| CAB email | FSI | Bridger-2.2-FSI-CAB.eml | 6 items | Written |
```

Then, in short lines:

- **CAB outcome:** the route (approval, CAB meeting, or notice and 24 hours) and the ad hoc
  decision.
- **Left before the release:** add the BCC line, the rollback line and the ad hoc line, then send
  the emails; wait for CAB where needed; run the deploy. After the deploy: the v tags, the Jira
  versions released by Archangela Dias, and the tickets moved to Done by hand. This skill does none
  of these.
- **Unknowns:** each fact that the skill could not confirm, and why.

Stop after the step log.
