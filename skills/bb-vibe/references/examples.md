# Examples

These use a new mobile game named Stacker: tap to drop a sliding block on the tower, the overhang is cut off, and a full miss ends the run. Nothing is built yet; there is a pastel mockup. The bad round comes from a real run. The good turns were written to show the shape, and they leave out the status line that starts each reply.

## Bad: a questionnaire instead of a conversation

The first message gave one line on the project, then eight numbered questions at once, each with a recommended answer: the reference game ("Should Stacker feel like Stack?"), the view, the orientation, perfect drops, how the block moves, the run length in seconds and blocks, the look, and the music.

The user said: "Not a fan."

What went wrong:

- Eight things in one turn, so the user can only skim and say yes.
- Every question carried the agent's answer, so the agent set the character of the game and the user approved it.
- Some were the agent's own decisions. The mockup already settled the look, so the agent should have made it and reported it at a check-in.
- The run length came as numbers before the user had said what a run should feel like.

Fix: confirm the reading, then take one open point and ask it open.

## Good: opening

After reading the pitch and the mockup quietly:

> Nothing's built for Stacker yet, so I'm going from the rule (tap to drop, the overhang gets cut off, a full miss ends it) and your pastel mockup. Is that the game you have in mind, or has it moved on since?

User: "That's it."

## Bad: a feeling in the abstract

> Picture someone on the bus playing it. When they tap and the block lands on the tower, what should that moment feel like to them?

The user said: "I'm not sure how to answer questions like these. It should feel like the block landed?"

Fix: ask about what the player sees and hears, anchored to games that do it differently.

## Good: the first open point, asked concretely

> **Question:** When a block lands in Stacker, what do you want to see and hear: one of these, a mix, or something else?
>
> **Options:**
> - **Stack:** a soft click, the overhang drops off clean, and nothing else moves.
> - **Tower Bloxx:** the block thuds down and the whole tower wobbles.
> - **Suika Game:** the piece lands with a squishy bounce.
> - **Something new, a tune:** each block lands with a note, and the notes of a run build into a tune.

## Bad: the question buried under the options

The agent listed four options first and asked the question in the last line, so the user read every option before knowing what they were choosing.

Fix: the **Question** line first, then the **Options**.

## Bad: only copies

Every option named an existing game, so each choice was a pick between games, and the design differed from them only where the user brought an idea.

The user said: "This kind of guides us to copying everything. I don't mind the skill bringing up existing games, but I'd like some original ideas too."

Fix: put at least one original idea beside the references in every question.

## Good: the reveal after the user answers

Before asking the first open point above, the agent sealed its answers in the notes file:

```markdown
## Sealed: what a landing looks and sounds like
- The tune, from the options. (Lean.)
- Not in the options: the cut edge glows for a moment, so you see how close you were.
```

User: "Stack, but I want it to feel a bit heavier when it lands."

> Before you answered, I had two ideas and leaned toward the first.
>
> | Idea | Pros | Cons |
> |---|---|---|
> | **Yours:** Stack's clean landing, but heavier | Keeps the calm rhythm; the tap gets more punch | A big landing can slow the rhythm when you're stacking fast |
> | **Mine (my lean):** each landing plays a note, and a run builds a tune | No other stacking game does it; a good run sounds good | Lost with the sound off, which is common on a bus; the notes can grate if they're not tuned well |
> | **Mine:** the cut edge glows for a moment | You see how close you were, even with the sound off | Adds light to a pastel look that's calm now |
> | **Mix:** your heavy landing, with the note riding on the thud | Punch and the tune together | Two things to tune, and it may be too much for every tap |
>
> I'd go with yours, kept quick: a short thud and a tiny squash, over in about a tenth of a second, so it feels heavy without slowing you down. The tune can come back as its own point later. Which way are you leaning?

## Good: talk outside the landing

The agreed scope is how a landing looks and sounds. After the reveal above, the user says: "Yours, kept quick. Also, I keep thinking the background should change as the tower gets taller."

> Quick and heavy it is: a short thud and a tiny squash, over in about a tenth of a second. I've noted it.
>
> ↪ Outside the landing: your mockup has one pastel background now, so the change could be a slow shift as the tower climbs, from a pale morning blue near the ground to a dusk pink up high. That would also give you a sense of height without a counter on screen.

The reply then asks the next open point about the landing, in the Question and Options shape. The user talks about the background for two more turns, and every part about it opens with the same label. When that talk winds down:

> ↪ Outside the landing: the shifting background is a bigger piece than the landing. Do you want to widen this session to take it in, or keep it for later as its own `/bb-vibe` run? I lean toward later, since it doesn't change how a landing feels.

## Good: check-in

> Where we are. Still open:
> - What happens when you land a drop almost perfectly.
> - How fast it gets harder.
>
> Decided without asking since last time:
> - Portrait, and a tap anywhere drops the block, since it's a one-thumb phone game.
> - The look matches your mockup, with the tower stepping straight up, since the cut rule means nothing can lean.
>
> Where do you want to go next?
