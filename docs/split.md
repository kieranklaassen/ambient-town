# Split a stroke

**Split** cuts a stroke at a place on the timeline, as Split (Mod+E) cuts a
clip in Ableton Live. Nothing is taken off the stroke: the pieces lie end to
end and each plays the part of the sound it had, at the level it had. It is
what comes before moving, deleting, muting, reversing, fading or levelling a
part of a stroke by itself. What a cut changes in the sound by itself is
under [What is heard](#what-is-heard).

## Where it is

| | Cuts |
|---|---|
| **Mod+E** | At the playhead |
| A right-click on a stroke, **Split here** | Under the pointer, or the finger that rested there |
| Find (Mod+K), **Split strokes at the playhead** | At the playhead |
| The agent's `split_strokes` | At the second it names |

The playhead goes where the ruler is clicked, off the grid, and a click on
the ruler leaves the selection as it is. With no stroke selected the arrow
keys move it a step of the grid.

**Split here** goes to the nearest line of the grid in a piece read by BPM,
as a trim does, and cuts right under the pointer with Cmd held on a Mac (Alt
elsewhere) as the menu is asked for, with the snap off, or where the nearest
line is not inside the stroke. A piece read by time draws no grid, and the
cut is under the pointer. A menu opened from Chords on the selected stroke's
row, which has no place on the stroke, has **Split at the playhead**.

## What is cut

By what is selected, as Mute and Delete go:

- **With strokes selected**, those of them the place lies on. The others
  under it are left alone.
- **With none selected**, every stroke the place lies on, whatever its sound
  and its row: the playhead crosses the whole field.
- **Split here** is about the stroke that was pressed, and with several
  selected about each of them that lies under that place.

A stroke that was selected gives its place in the selection to the part
after the cut. So the next cut further on finds its stroke selected, and a
sound can be cut up as it plays; Delete then takes off what was cut away. A
stroke that was not selected is not selected for having been cut.

Nothing is cut when no stroke lies there, when the place is within 50 ms of
a stroke's end (the shortest a stroke can be), or while the stroke's sound
is still loading. A line that passes says which, and nothing goes on the
history. A cut is one step of undo, however many strokes it went through.

## The pieces

The first piece keeps the stroke's id, and so its place in the order the
field draws in; the others are new strokes. Each has the stroke's sound, its
rows, its level, its variant and chords, its mute and how it is left to
chance. The fade in stays on the first piece and the fade out on the last,
and the new edges are square. A level line is cut where the stroke is: each
piece has the part that lay over it, with the level that played at the cut.
Between two points that is over the line as it is drawn: the picture joins
two points with a straight line in dB and the engine moves the level between
them in a straight line in gain (`automationHeardAt`), so halfway from −28 dB
to −4 dB plays at −9.5 dB, not −16 dB. With the drawn level at the cut both
pieces would be turned down, by several dB; with the level that played, the
line of each piece bends at the cut and its sound does not.

A stroke longer than its sound repeats it, and a stroke repeats its sound
from where it enters it. So one cut **inside a repeat** comes out as three
pieces: up to the cut, the rest of that repeat, and the repeats after it. Left
as one piece, what follows the cut would start over from the cut and no
longer from the top of the sound. Cut **on a repeat** it is two, and a cut
within 50 ms before a repeat is made on the repeat. The line that passes
says so when there are three.

## What is heard

- **The join, for 5 ms.** The engine lets every stroke in and out by itself.
  One that stops partway through its sound runs on for 5 ms past its end,
  fading, so it does not click; one that enters partway starts at full
  level. Where a cut falls partway through a sound the piece before it so
  runs on under the piece after it, and for those 5 ms the two are up to
  twice as loud as the stroke was. Measured, below. An engine that joins two
  such pieces is in live-mix #181 (`joinClips`) and is not what the app has
  yet. A cut on a repeat of a sound made to loop has no such join, and none
  is measured there.
- **A fade the cut falls inside.** A fade is a stroke's own, counted from
  its end: the piece keeps as much of it as fits, which is a shorter fade
  that reaches the full level at the cut, and the piece after it starts
  square. The line that passes says so.
- **A cross-fade the cut falls inside.** A cross-fade is not kept with a
  stroke: it is made from how two strokes on a row overlap. The pieces
  overlap their neighbours otherwise than the stroke did where the cut is
  inside an overlap, so a cross-fade there is made again, as long as the
  piece, and a stroke that lay inside a longer one, with no cross-fade,
  fades into the pieces of the longer one when that alone is cut through.
  The line says so. A cut clear of every overlap changes none.
- **A level line, by a hair.** The level at the cut is the one that played.
  For the 20 ms after it the level is read off the drawn line of the piece
  that follows, which is a little under it, and the level then goes straight
  to that piece's next point: 58 dB under the stroke in the case measured.
- **A stroke left to chance.** Which passes a stroke sounds on is drawn from
  the seed by its id, so the pieces are drawn each by itself from then on.
  The line says so.
- **A later change of tempo.** The pieces stay on their beats. Those of a
  sound that keeps time stretch with it and still lie end to end in the
  sound; those of a sound that does not are each as long in seconds as they
  were, and no longer follow on from each other.
- **The last 50 ms.** Where the repeats after the cut would be shorter than
  the shortest stroke, they stay with the piece before them, which comes
  round to the cut for them and not to the top of the sound.

## Measured

`/mnt/project-files/ambient-live/split/check.mjs` (the project's shared
folder) exports a piece as a 24 bit wav with strokes whole, again with them
cut, and again with the cuts undone, in headless Chromium, and takes one
file from the other. Nothing was listened to. On the engine the app has
(live-mix d42d3f0), 13 October 2026:

- With the cuts undone the file is the first file, to the sample. Where two
  strokes cross-fade on a row it can be a step of the file's 24 bits off in
  places, 158 dB under full scale, which is the rounding of the file.
- The level of the whole file moves by 0.02 dB at the most, in every case
  but the two the line that passes speaks of.
- What is left when one file is taken from the other is the 5 ms at each
  join. Its largest sample is between −15 and −31 dBFS across a drone, a
  bell, a piano, a pad played backwards, a stroke entered partway, strokes
  at the front and the back of the field, with an EQ and a compressor on
  the channel, and a sound that repeats cut inside a repeat, forwards and
  backwards. Over the whole file it is 28 to 49 dB under the sound.
- A sound that repeats, cut on a repeat: 136 dB under the sound, which is
  the rounding of the file. So is a loop that keeps time, cut inside a
  repeat, in the one case measured: 131 dB under.
- A cut inside a cross-fade of two strokes on a row: 0.46 dB louder and 11 dB
  under the sound. A cut inside a 4 s fade in: 0.46 dB louder and 16 dB
  under. Both are said by the line that passes.
- With the engine of live-mix #181 and its `joinClips` on, the same cuts
  leave 117 to 163 dB under full scale, the rounding of the file, but for
  two. The level line, above: 58 dB under the sound. And a cut that falls
  between two frames of the audio (the file has 44,100 a second): the piece
  after it then starts a part of a frame from where the stroke had it, as a
  stroke moved there would, which left 45 dB under the sound at 0.3 of a
  frame and 58 dB under at 0.06 of one. A cut on a frame leaves the
  rounding. The cuts inside a fade and inside a cross-fade stay as they are
  above: those change what is played, and are said.

## In the code

- `splitClip` in `pages/live/timeline-clips.ts` cuts one stroke.
- `pages/live/stroke-split.ts` has what a cut is about, the selection after
  it, where Split here lands and what is said: pure, and shared by the page
  and the agent.
- The page's part is `splitStrokes` in `pages/live/index.tsx`; the menu's
  row is in `stroke-menu.tsx`, and `timeline.tsx` says where on the timeline
  a menu was asked for.
- A cut adds no word to a saved piece: the pieces are strokes like any
  other.
- `automationHeardAt` in `timeline-clips.ts` is the level a line plays at
  between two points; only Split reads a line by it. Trim and Erase cut a
  line at the level it is drawn at, as they did.
