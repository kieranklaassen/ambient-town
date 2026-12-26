# Keep: what was just played becomes paint

Play the instrument, by the computer keys, a MIDI keyboard, a Push or the
chords, or play into the live input, and what is played shows on the paint
field as it is played: the sound, with the notes drawn over it where there
are notes. Nothing is armed. If a section of it is worth having, press it and
it is a stroke, in time with the loop, and it plays back from then on.

## What is on the screen

**The field.** Each section of what was just played is drawn as a ghost: a
dashed outline with the sound's waveform faint inside it and its notes as
bars over that, higher notes higher. It is drawn where the playhead was as it
was played, on the first line of the field that is free for it, which is
where it will land. The section still being played has the brighter outline.

A ghost lasts one pass of the loop. As the playhead comes round to where it
was played, it is taken away from the front: the buffer only ever holds the
last 32 seconds.

**Pressing a section.** With the select tool, anywhere on the ghost. With any
other tool, the small corner at its top left (the field under the rest of the
ghost is still there to paint on). A take of the keys keeps the notes it was
played with beside its sound, bends and all (`docs/fingers.md`). The section
becomes a take, `Keys 1`,
`Input 2` and so on after the channel it was played on, with its stroke where
the ghost was. The other ghosts stay.

**Keep.** The cell with four corners round a dot in the transport, the key
left of **1** (`` ` ``), **Mod+Shift+C**, and
the middle or left pedal of a MIDI keyboard (controllers 66 and 67). It keeps
everything that is drawn, each section as a take of its own, in one undo
step. The cell lights when there is something to keep.

**Keep from.** The picker beside the cell says what runs into the buffer, and
the two are read as one sentence, "Keep what I played":

| | What is heard | What a Keep makes |
|---|---|---|
| What I played | Everything played by hand: the Keys row and, while the live input is on, the Input row, each in a buffer of its own. The default | Strokes on the field, where they were played, a take for each section of either |
| The keys | The instrument after its effects and level: keys, MIDI, Push, the chords, an agent's notes | Strokes on the field, where they were played |
| The mic | The live input, as takes are recorded (with or without its effects, as the Mic tab says) | Strokes on the field, where they were played |
| The sounds | All painted sound, with every stroke's place and effects | One take, made the brush. No stroke is laid: it would play over the strokes it was made from |
| The mix | Everything, as it leaves the master | One take, made the brush |

Changing it lets go of what was held of a channel it no longer listens to.
What I played and the mic both listen to the input, so its phrases stay drawn when the
picker goes from the one to the other. The choice is kept for the next visit.

## What a section is

A pause in the playing ends a section and the next note begins a new one. A
pause is two seconds with no key down (a held note, the sustain pedal and the
latch all count as down), or two seconds of silence on a channel that is not
played with notes. Ambient sounds ring long after the hands have left the
keys, which is why the notes decide and not the silence.

Where the sound of one section still rings as the next begins, the two
overlap by a fifth of a second and fade across each other there: the first
ends on the note the second begins with, the second begins a fifth of a
second before it. Kept together they lie on one line and add up to what was
played. Kept alone, each has a short fade where the other was.

Where the sound had died before the next note, the first section ends where
its sound did and the second begins on its own first sound, with no fades.

The chords' auto play has no pauses, so it is one section for as long as it
runs.

## The live input

This is Keep for audio: play into the interface with nothing recording,
and the last pass of the loop is there to keep.

- **How far back it reaches.** One pass of the loop, as for the keys: 32
  seconds unless the piece is longer or shorter, or its tempo is another. A phrase is taken away as the
  playhead comes round to where it was played.
- **When it listens.** Whenever the live input is on and Keep is set to what I
  played or the mic. Hear myself does not matter. With the input off there is
  nothing to hear, and nothing asks for the microphone: Record and the Mic
  tab open it, Keep never does.
- **What silence is.** An input is never silent: a microphone, a preamp and a
  room all hiss and hum. So silence is measured, not fixed. The quietest
  stretch heard lately is the floor, and anything less than 10 dB above it is
  silence. The floor follows the room: it drops at once when a quieter
  stretch comes, and doubles every five seconds when none does, so turning
  the preamp up does not leave one endless section. It is never taken to be
  above −40 dB, so quiet playing over a loud room is still playing; and a
  cable that sends nothing at all (digital silence, before the interface has
  woken up) is not taken for the room.
- **Where a section begins and ends.** A fiftieth of a second before the first
  sound above silence and a twentieth after the last, as for the keys. Two
  seconds of silence end a section. Because it is cut out of sound that never
  quite stops, each section fades in over a hundredth of a second and out
  over three hundredths, so no hiss starts or stops with a click.
- **In time.** A section is moved earlier by the input's round trip, exactly
  as a recorded take is (`docs/live-input-latency.md`), so it lands where it
  was heard against the loop and not where it reached the app.
- **With or without effects.** As takes are: `With effects` or `Dry` under
  A take keeps, on the Mic tab.
- **A voice that plays the Keys** (Sing, hearing a Voice with its notes on:
  Voice in the Play block of the Keys) is not held beside the notes it
  played while Keep is set to what I played: the notes are what was played, and the
  microphone is how. Keep my voice too, in Sing, holds it again, and so does
  setting Keep to Input (`docs/sing.md`).
- **While a take is being recorded** the input is not held here as well: the
  take has it, and the same playing is not offered twice. What Keep held of
  the input is let go once a take is really being recorded (a press that is
  still opening the input, or that does not start, takes nothing away), and
  it listens again from the press that ends the recording: playing that runs
  on past that press is held from there, with no wait for it to pause. The
  keys are held throughout.

## Where a section lands

- **The loop is running.** Where the playhead was as each sound was made. A
  section that ran past the end of the loop is one take with two strokes: one
  up to the end, one from the top that starts further into the take.
- **The loop is stopped.** There is no clock to place anything by, so only
  the newest section is held, and it is drawn and lands at the playhead, from
  its first sound. Move the playhead and the ghost moves with it.
- **The transport was started or the playhead moved.** What was played before
  has no place under the new clock: the buffer starts afresh from there once
  something is played. Stopping does not do this: what rings on past a stop
  belongs to what was played before it.
- **A hand on the tape, or the loop switched on or off.** Neither starts or
  moves the playhead, so nothing starts afresh: what was played stays, and
  what is played next lands where the playhead has got to, which after a
  push or a pull is not where the audio clock alone would put it. A section
  played while the tape runs fast or slow lands where it began and is as
  long as it sounded (the Keys are not on the tape).
- **New, or a saved session opened.** What was played belonged to the session
  that left: the ghosts go, a Keep that was waiting keeps nothing, and what
  still rings of it is not heard as new playing (until it has died away, a
  note is struck, or 8 seconds have passed).

A section starts a fiftieth of a second ahead of its first sound and ends a
twentieth after its last, so an attack is whole and a tail is not clipped.

## Sound that is still ringing

Keep pressed while the newest section still sounds waits for it: the cell
stays lit and the ghost's outline goes solid until the sound has died away,
and then it lands whole. The wait ends early when a note is struck (the
section ends there and fades across into what is played next), when the
transport is started or the playhead moved (it is cut there with a
half-second fade), after 8 seconds, or when the section is as long as the
loop.

## How it is built

- `app/frontend/audio/keep-plan.ts` is the rules, with no Web Audio in it:
  given how loud each stretch of the capture got, what the transport was
  doing, where the notes began anew and what has been kept already, it says
  which sections there are.
- `app/frontend/audio/keep-buffer.ts` owns a second `TakeRecorder` that never
  stops. It lets go of what rolls out of the last pass, follows the
  transport, remembers the notes, cuts sections out and tells the page what
  to draw about eight times a second.
- `LiveEngine.keepBuffer()` makes it on first use and taps it onto the
  channel `setKeepSource` names (the keys, for what I played). Notes reach it from
  `LiveEngine.noteOn` and `noteOff`, which everything that plays the
  instrument goes through.
- `LiveEngine.keepInputBuffer()` makes a second one, with a recorder of its
  own, for the live input beside the keys. It holds the input under what I played and
  under the mic alike, so pointing Keep from the one to the other keeps what it
  has heard. `use-keep.ts` asks for it once the input is on and Keep listens
  to it, and merges what the two buffers hold into one list of ghosts, each
  with the channel it is from. `holdKeepInput` keeps the input out of it
  while a take is recorded.
- A buffer told its channel is `measured` (the input) reads silence off the
  floor it keeps (`KeepBuffer.level` and `silencePeak`); the plan in
  `keep-plan.ts` is the same for both.
- `app/frontend/pages/live/use-keep.ts` turns a kept section into a take and
  its strokes, in one arrangement commit; `keep-ghost.tsx` draws a ghost.
- A kept section is a take like a recorded one: audio in IndexedDB, a sound
  under **Takes**, strokes in the arrangement. Its notes are drawn while it
  is a ghost and counted in the result, but they are not stored with the
  take: once kept it is audio.

The capture is numbered in frames on the audio clock, and the transport's pin
is on the same clock, so a frame's place on the timeline is arithmetic, with
no latency to guess for sound made in the page. The live input is moved
earlier by its round trip, as takes are (`docs/live-input-latency.md`).

## For an agent

`keep_played` keeps everything drawn, or with `at` (seconds on the loop) the
section drawn there; `from` (`keys` or `input`) says which, where both have
one at that time. `set_keep_source` picks what is listened to, and without
arguments lists the sections drawn: the channel each is from, where it would
land, how long it is, how many notes are in it. `play_notes` followed by
`keep_played` puts an agent's own playing on the timeline as audio. An agent
cannot play into the live input; it can keep what a person played into it.

## What was checked, and what was not

Checked on the built app in headless Chromium, by a script kept with the
project's files (67 checks):

- A phrase played while the loop ran, then kept: one pass later the output
  with the stroke playing lined up with the output as it was played at a lag
  of 0 frames, correlation 1.0000 (the plate reverb off and the field flat,
  so the two could be laid over each other).
- Two phrases through a long reverb, the first still ringing at −29 dB when
  the second began: two sections, kept together, lined up with what was
  played at 0 frames and 1.0000, across the join as well.
- Past the end of the loop, stopped at the playhead, the wait for a ring, the
  cut at the next note, the chords, the computer keyboard, the four channels,
  the keys, undo, a reload, New with a Keep waiting and a note ringing, and
  the tape pushed 6% for seven seconds between two phrases.

That script was written while Keep listened to the keys alone: two of its
checks still expect `keys` as the default and the old refusal text, and want
`played` and "Nothing was played" now.

The live input, with a stand-in microphone in the same headless Chromium
(`/mnt/project-files/ambient-live/live-capture/check.mjs`, 48 checks with
those for Record in `docs/live-looping.md`). The microphone played two
phrases every 16 seconds, 2.0 and 1.5 s long, over a steady hiss at −54 dB,
which is twice what counts as silence on a channel made in the page:

- Each phrase was a section of its own, four over one pass of the loop, 2.11
  and 1.60 s long (the phrase with its lead and tail). Without the measured
  floor the hiss would have made them one section 32 s long.
- A phrase on the keys between two of them was held beside them. Keep laid
  all five down in one undo step: `Keys 1`, `Input 2` to `Input 5`.
- One pass later, with the input off so only the strokes sounded, each stroke
  played what had come in 966 frames earlier than one loop on, which is the
  round trip takes are moved by there (21.9 ms, estimated), to the frame;
  correlation 0.9989, the fades at both ends being the rest. Between two
  phrases the output read 0: none of the hiss was kept.
- One section's corner kept that one and left the others; `keep_played` with
  `at` and `from: "input"` kept one by name.
- While a take was recorded nothing of the input was held, and what had been
  held was let go; with the recording over it was held again.
- With a microphone that hardly pauses (`after-record.mjs` beside it, 13
  checks): the picker taken from what I played to the mic and back kept the phrase
  drawn, from where it began; and playing that ran on past the end of a
  recording was held again a tenth of a second after the press, from the
  press on.

Not checked:

- Nothing was listened to.
- No MIDI keyboard, pedal or Push was plugged in. The pedal's press is tested
  as a function; the keyboard and Push reach the instrument by the same path
  as the notes the check played.
- No real interface played into it. The 10 dB margin, the −40 dB ceiling and
  the five seconds the floor takes to double are choices tested against a
  made-up hiss, not against a preamp's hum or a room with a fan in it. Hum
  that is louder than quiet playing would make one long section; a noise
  gate on the input's chain, with A take keeps on `With effects`, is the way round it.
- The ghost's look had no round on the design canvas, and an input's ghost
  looks like the keys' without the notes.

## Not built

- A master tape of a whole sitting. The buffer is one pass long; an hour
  wants to be written to disk as it goes.
- Keep on a Push button, and Keep as a control that can be MIDI-mapped.
- Keeping the notes with a take, so a kept section could be re-voiced.
