---
name: code-brief
description: Builds a short visual brief of a code change that maps how its parts interact, answers Explain (what it does and why it was built this way), Debug (where to look first when it breaks), and Secure (the sensitive areas it touches), ends it with a three-question self-check quiz, and publishes it as an artifact. Use when the user asks for a code brief, says "brief me on this change" or "help me understand this PR", or wants to understand a branch, pull request, commit, uncommitted work, file, or system well enough to explain, debug, and secure it without asking an AI.
argument-hint: "Optional: changes | staged | unstaged | head | branch [base] | file <path> | system <name>"
---

# Code brief

Build the reader's own understanding of a change, so they can answer three questions
without asking an AI:

1. **Explain:** What does this change do, and why was it built this way?
2. **Debug:** If it breaks in production, where would you look first?
3. **Secure:** What sensitive areas does it touch, such as auth, input handling, logging,
   secrets, or personal data?

The page opens with a map of how the parts interact, answers each question, then ends with
a quiz, because answering a question yourself builds understanding better than reading an
answer. For `file` and `system` there is no change: the map highlights nothing, Explain
covers what the code does today and why, Debug covers where it fails, and Secure covers
the sensitive areas it touches.

## Boundaries

The run is read-only, except for the page. Make no code changes, post no pull request
comments or votes, and edit no tickets. Run only non-mutating Git commands, and read
tickets and pull requests without changing them.

## Steps

### 1. Resolve the scope

With no keyword, brief the change already in focus in the conversation, such as a pull
request under review or a ticket just implemented. When the conversation has none, use
`branch main` against the local `main` ref. Read [keyword scopes](references/keywords.md)
for every scope, including the default. Done when you have the concrete commits,
working-tree changes, or files to read. If a guard in that file fires, reply in one plain
sentence and stop.

### 2. Read the change

Read the diff, then enough surrounding code to draw the map and to find where the change
can fail. Trace the path from what calls the entry point, through each layer, down to the
changed code and on to the final output. Note the callers, called services, config,
logging, and error handling along the way.

Look for the ticket in the branch name, the commit messages, the pull request, and the
conversation: a key such as `PROJ-123`, or a GitHub issue such as `#123`. When you can
read it, read the ticket and any spec or plan it links to, and use them for the "why" in
Explain. Done when you can fill every part of the page, or name what stays unknown.

### 3. Build the page

Title the page with the ticket key and title when you found them. Otherwise, name the
change in a few plain words. Build these parts, in this order:

1. **Summary.** Two or three sentences: what the change does, and the problem it solves.
2. **Map.** A top-to-bottom map of how the parts interact, at a high level, so the reader
   sees where the change sits in the whole path. It reads as a call hierarchy: the
   caller, the entry point, and each layer below it, down to the changed code and the
   final output. Choose the layout that fits the code. A small change gets a small map.
   A good map shows:
   - each box with a real function, class, or component name, and one short plain line
     on what it does
   - each arrow with a short verb label, such as "sends", "queues", or "starts"
   - sibling steps side by side in the order they run, numbered, with steps that run at
     the same time stacked in one column
   - the step that holds the change expanded into a larger box, with its internal
     functions in order, down to its output
   - only the new and changed parts highlighted, each labelled "New" or "Changed", and a
     changed test file joined to the code it tests by a dashed line
   - a heavier line for each input that meets in the new code, labelled with the data it
     carries
   - one sentence above the map on how to read it, and a caption below that names what
     the drawing leaves out, such as documentation files
3. **Explain.** A flow diagram that zooms in on the data that moves through the changed
   code, with the new and changed steps marked. The map shows which parts call each
   other, and this diagram shows what the changed code does with the data, so the page
   keeps both. Under it, a table of the main changes, with the columns Change, Where, and
   Why.
4. **Debug.** A table of the most likely failure points, with the columns Failure point,
   Symptom, Where to look (a file, log, metric, or dependency), and First check.
5. **Secure.** A table of each sensitive area the change touches, with the columns Area,
   What is touched, Risk, and How the code handles it. When nothing sensitive is touched,
   write one line that says so and names the areas you checked.
6. **Quiz.** Exactly three open-ended questions, one each for Explain, Debug, and Secure.
   Each question asks one thing, so the reader knows what a full answer is. Put each
   answer in its own closed `<details>` element, so the reader tries first. Each answer is
   one to three sentences and points to the code.

Follow these rules on every part:

- Aim for a reading time of 3–5 minutes, not counting the quiz. Keep only what helps
  answer Explain, Debug, or Secure. The reader wants the shortest path to understanding,
  not completeness.
- Show before telling: diagrams for the map and the flow, tables for lists of facts, and
  one or two sentences of text only where text is clearer. A picture or a table reads
  faster than prose.
- Tie each concrete claim to the code with `path:line` or a function name, so the reader
  can check it.
- Mark what the code does not show as **Unknown** on the page, and say what would settle
  it. A confident wrong answer teaches the wrong thing.
- Describe each sensitive value by its role, for example "the client secret from the key
  vault". Keep secrets, tokens, connection strings, real personal data, and real
  identifiers off the page, because the page is hosted outside the repository.
- Copy [the theme](references/theme.css) unchanged into the page's `<style>`, and take
  every colour and font from its variables and classes. It is the dark theme of the Claude
  Code desktop app, and the user wants every brief to look like that app. The page is dark
  for every viewer, so it has no light version. Add CSS for layout only.
- Use the accent for links and for the new and changed parts of a diagram. Use the danger,
  warning, and success colours only for that meaning. Everything else stays gray.
- Draw the map and the flow diagram as inline SVG, so the page needs no diagram library
  and the HTML file fallback stays self-contained.
- Size each box to fit its longest name, because a long function name overflows a box
  sized for short ones.
- Call marked parts "highlighted" or use their label, and name no colour in the text, so
  the text is clear to a reader who cannot tell the colours apart.
- Put each diagram in its own container that scrolls sideways, so a wide diagram fits a
  phone while the page itself never scrolls sideways.

Done when all six parts are on the page, every colour on it comes from the theme, and a
last pass finds no secret or real identifier on it.

### 4. Publish the page

If an Artifact tool is available, publish the page with it, and follow that tool's own
design and publishing guidance, except on colours, fonts, and light mode. There, the
theme from step 3 wins, because that guidance asks for a new palette on each page. Use no
other design system. Otherwise, for example in Codex, write the page as one
self-contained HTML file in the OS temp directory (`$env:TEMP` on Windows, `$TMPDIR` or
`/tmp` elsewhere), named `code-brief-<label>-<short-sha>.html`. Use the branch name, the
keyword, or a slug of the path for the label. Done when you have the artifact link or the
file's full path.

## Reply

Reply in chat with only:

- the artifact link or the file's full path
- one short line each that answers Explain, Debug, and Secure
- a short list of what the page marks as unknown, or "None"
