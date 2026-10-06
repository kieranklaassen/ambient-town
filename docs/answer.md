# Answer the piece

A short call sounds, then the same length is left empty for an answer, round
after round. Keep keeps what was played in answer, without the call. Nothing
is scored: there is no right answer.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel: the **Answer** cell of its mode cells (`docs/sing.md` says how the
panel is laid out).

- **The switch** (Off, On) starts and stops the rounds. Each round is the
  call and then as long again of room for the answer.
- **Key** makes the call by rule from the piece's key and the chord that
  sounds now: the notes of that chord, walked in one of six shapes, another
  each round (`audio/answer.ts`). With no chord playing it is the key's own
  chord. It is played on a second copy of the instrument under the keys.
- **Stroke** lifts the call from the selected stroke: its sound from where
  the stroke begins in it, for the length of the call or of the stroke,
  whichever is shorter. It is played forwards, a little under its own level.
- **The three length cells** set how long the call and the room are: 2, 4 or
  8 beats, shown in seconds at the piece's tempo (1 s, 2 s and 4 s at 120).
  4 beats at first. A change is heard from the next round.
- **Lead** makes the notes answered on the keys the next call, so a phrase
  goes back and forth as it changes. It takes keys, not the live input, and
  works with the call from the key. An answer with no key in it leaves the
  call as it was. Off at first.
- **Keep** lays what was played in answer on the field: takes of the keys
  and of the live input, `Answer 1`, with their strokes where they were
  played. Answer is switched off first. One undo step.

Under the cells the round is drawn, the call in the left half and the room
in the right, with a line where it is now. On the field the room for the
answer is marked at the playhead, as long as the call was, for as long as
the answer has the floor.

## What it stands on

No device of its own. The call from the key goes through
`LiveEngine.callVoice()`: a second copy of the instrument under the keys,
on the settings it has now, straight into the master (the plain sine that
auditions sounds stands in where the instrument cannot be had twice, as a
hosted plug-in cannot). The call from a stroke is the decoded sound played
once into the master (`playCallSound`). Because the call never goes through
the Keys channel, Keep's buffers (`docs/keep.md`) hold the answer alone, and
Keep here is the ordinary Keep of the keys and the live input under another
name. While the timeline runs it keeps only what lies where an answer had
the floor; with the timeline standing still, all that was played.

The rounds run on timers against the audio clock, free of the loop: a call
starts when Answer is switched on, wherever the playhead is.

## What is and is not saved

A kept answer is a take and a stroke like any other. The piece carries
nothing new: not the call, the rounds or the mark on the field. Where the
call comes from, its length and Lead are remembered in the browser
(`ambient-live.answer`).

An agent has `answer_piece` and `keep_answer`.

## What was checked

Unit tests beside each module, and a headless run on the built app
(`answer-check.mjs` with the project's files, 38 checks): the call sounded
on a note of the key's chord and was silent in the room after it; the room
was marked on the field and gone during the next call; a note played in the
room was kept as `Answer 1`, no longer than the room, where the room was,
and played back as that note and not the call; with Lead a note from outside
the key's chords came back as the next call; a call was lifted from a
selected stroke with the timeline standing still; the stored piece was the
same before and during the rounds.

Not checked: nobody has listened to it or played with it. The instrument was
the plain sine. Whether six shapes on three chord notes make calls worth
answering is a question for ears. The live input as the answer, and a chord
playing while it calls, were not run. Timers can be late by some
milliseconds on a busy page; that was not measured.
