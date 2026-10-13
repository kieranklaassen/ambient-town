# Split a stroke

**Split** cuts a stroke at a place on the timeline, as Split (Mod+E) cuts a
clip in Ableton Live. Nothing is taken off the stroke and nothing about its
sound changes: the pieces lie end to end and each plays the part of the
sound it had. A cut by itself is not heard. It is what comes before moving,
deleting, muting, reversing, fading or levelling a part of a stroke by
itself.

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
piece has the part that lay over it.

A stroke longer than its sound repeats it, and a stroke repeats its sound
from where it enters it. So one cut **inside a repeat** comes out as three
pieces: up to the cut, the rest of that repeat, and the repeats after it. Left
as one piece, what follows the cut would start over from the cut and no
longer from the top of the sound. Cut **on a repeat** it is two, and a cut
within 50 ms before a repeat is made on the repeat. The line that passes
says so when there are three.

## What is heard after all

- **A fade the cut falls inside.** A fade is a stroke's own, counted from
  its end: the piece keeps as much of it as fits, which is a shorter fade
  that reaches the full level at the cut, and the piece after it starts
  square. The line that passes says so.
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

The engine eases a voice that is cut off partway and one that enters partway
into its sound, over a few milliseconds each, and the two cross where one
piece ends and the next begins (`AudioTrack` in live-mix).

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
