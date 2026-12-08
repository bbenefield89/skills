# Examples

Most of these use a ticket named "Prevent a Drop while the claw is above the prize chute" in a Godot game. The pair about defending your own idea comes from a Cebuano language-learning app, and the pair about sealing your own answers comes from a lighting ticket for the same claw-machine game. The bad turns and the reaction to the user's ideas come from real runs. The code walk, the check-in, the reveal, and the talk outside the ticket were written to show the shape, so their code names and table rows are illustrative. All of them leave out the status line that starts each reply.

## Bad: a form instead of a conversation

The first message said "I've already done step 1", then showed a "Step 2: check the reading" header with a paragraph, and then a "Step 3: your ideas" header with a numbered list of three questions.

The user said: "This is already failing. Why am I viewing a finished step 1 and then you're presenting me with step 2 and 3?"

Fix: show no steps. Say one thing and wait.

## Good: opening

After preparing quietly:

> I read the ticket as: the player can't start a Drop while the claw is over the prize chute, but they can still move the claw there, and the claw still goes back there after each attempt. Is that how you read it too?

User: "Correct."

## Good: a short code walk

> Quick tour of where this lands. `ClawRig` (the node that moves the claw and runs the Drop) starts a Drop from `start_drop()`, and nothing checks the claw's position first. The chute is `PrizeChute` (a scene with a `CollisionShape3D` that catches prizes), and it doesn't know about the claw at all. One surprise: the HUD's Drop button calls `start_drop()` directly, not through the input map. Want me to go deeper on any of that?

## Good: reaction to the user's ideas

The agent asked, "How are you picturing solving it?" The user offered three ideas: a vertical Area3D above the chute, a Marker3D, and a calculation of the chute area. The agent said that two of them matched its own options and that its first pick had been the calculation. It gave the strengths and costs of each idea. The area is visible and resizable in the editor, and it fits the existing sensor areas, but it needs a new node and the right collision layers. A marker is only a point, so it is a weaker version of the calculation. Then it said the user's area beat its own first pick and asked:

> What do you think? Do you see anything I missed?

## Bad: no answer of your own

On the lighting ticket, the agent asked where the claw machine is. The user answered: an arcade, maybe a claw-machine arcade, with other noise, indoor lighting, and people walking around. The agent replied, "I like that. It's the place where a claw machine naturally lives, and it answers the lighting question for us," and built on it.

The user asked: "What was your idea before I answered?"

The agent said it had held back so it wouldn't steer the user, but it hadn't formed a real idea of where the machine lives, so there was nothing hidden. It had leaned toward evening on an earlier question, which the user never answered, and it hadn't opened the concept image that the ticket points to. Its agreement told the user nothing, because nothing of the agent's went into the decision.

Fix: before the question goes out, seal your answers in the notes file:

```markdown
## Sealed: where the claw machine is
- A quiet arcade corner after hours. (Lean.)
- A plain studio backdrop, no setting.
```

## Good: the reveal

The same move as the reaction above, with the answers sealed first and laid out as a table. After the user answers with the busy arcade:

> Before you answered, I had two ideas and leaned toward the first.
>
> | Idea | Pros | Cons |
> |---|---|---|
> | **Yours:** a busy arcade with people walking by | Light comes from things you can name; the scene feels alive | More background to draw on mobile web; motion behind the glass can pull focus from the stuffies |
> | **Mine (my lean):** a quiet arcade corner after hours | Same named light sources, calmer; the machine is the brightest thing in view | Less life; can read as empty or lonely |
> | **Mine:** a plain studio backdrop, no setting | Cheapest; matches a product-shot look | Nothing explains the colored lights; feels like a menu, not a place |
> | **Mix:** your busy arcade, kept dim and blurred behind the machine | Keeps your life and motion, keeps focus on the prizes | Needs care so the blur still reads as people |
>
> I'd go with the mix. Which way are you leaning?

## Bad: agreeing before weighing

In the language app, the agent had proposed keeping `meaning` as the one English meaning the app shows and adding `alt_meanings` for other accepted answers. The user suggested one list instead: `"meanings": ["Philippines", "The Philippines"]`.

The agent replied, "That works, and I think it's cleaner than what I suggested." In the same message, it pointed out that the results sheet, listen-and-pick, and match pairs each show one meaning, so with one list the first one is shown and the order matters. The user weighed that against main plus alternatives and asked which was better. The agent then recommended main plus alternatives, its original idea, without saying it had changed its mind. The user had to find the flaw and make the agent's case for it.

Fix: weigh the two before you agree. When yours still wins, say so once, with the reason, and let the user decide.

> One list is simpler, and every accepted answer sits in one place. The catch is that the results sheet, listen-and-pick, and match pairs each show a single meaning, so the list needs a "first one is shown" rule that nothing in the data states. With `meaning` plus `alt_meanings`, the data says which one is shown. I still lean that way for that reason, but it's your call. Which way do you want to go?

## Bad: a menu instead of a question

> **Question:** Should the HUD hide the Drop button over the chute?
> - **A** - Hide it.
> - **B** - Disable it and grey it out.
>
> ➡️ **Recommended:** B

The user picked B without thinking about it, and nothing of theirs went into the decision.

Fix: give the tension first and ask for their take.

> When the claw is over the chute, the Drop button can't do anything. What do you want the player to see there?

## Bad: made-up labels

The agent said, "I suggest this: I note the line as a draft rule for our review at the end, and we go on with the run."

The user said: "Okay what? Line, draft rule, speak clearly."

Fix:

> Let's come back to that one later. I've added it to the open points.

## Good: check-in

> Where we are. Still open:
> - What the player sees when Drop isn't available.
> - Whether the claw can start a Drop while it's moving into the chute area.
>
> Decided without asking since last time:
> - `ChuteSensor` uses the `sensors` collision layer, like the other sensor areas.
> - The check lives in `ClawRig.start_drop()`, since `ClawRig` already refuses a Drop during a reset.
>
> Where do you want to go next?

## Good: talk outside the ticket

User: "Greyed out sounds right. Also, the prize counter resets every time the game restarts. Shouldn't that be saved?"

> Greyed out it is: the Drop button dims while the claw is over the chute and comes back the moment the claw leaves. I've noted it.
>
> ↪ Outside #182: the counter lives in `PrizeTally` (the node that counts won prizes) and only keeps the count in memory, so it starts at zero on each launch. The game has no save file yet, so saving it starts with where that file lives and what else goes in it.
>
> Next is whether the claw can start a Drop while it's still moving into the chute area. What do you picture there?

The user answers the Drop question and goes back and forth on the save file for two more turns, and every part about the save file opens with the same label. When that talk winds down:

> ↪ Outside #182: that save file is a bigger piece than this ticket. Do you want to widen #182 to take in saving the counter, which changes what the ticket asks for, or keep it as a follow-up for later? I lean toward a follow-up, since the Drop fix doesn't need it.

## Good: handoff shape (shortened)

> SP-182 handoff: Prevent a Drop while the claw is above the prize chute
>
> Agreed reading: ...
>
> Decision 1: How the game knows the claw is over the chute
> - Chosen: a vertical Area3D above the prize chute that detects the claw. (Your idea.)
> - Why it won: ...
> - Costs: ...
> - Rejected: a Marker3D (your idea), because ... Calculating the chute area (my first pick), because ...
>
> Decided without asking:
> - ...
>
> Ownership rules: ...
>
> Open risks: ...
>
> Checks: ...
>
> Follow-ups: saving the prize counter between launches. Run `create-ticket` for it when you're ready.
>
> Next step: run `ticket-to-tasks`.
