# Select a part of a stroke

A **part** is the time between two places on the timeline, on the strokes it
was dragged across: what a selection of time on clips is in Ableton Live.
With a part selected, what works on a stroke works on the part of it alone:
Copy, Cut, Paste, Delete, Duplicate, Split, Crop, Mute and Reverse, the
arrow keys, and a drag that carries it away.

The rules are one file, `app/frontend/pages/live/stroke-range.ts`, which the
page, the agent's tools and the tests all go by.

## Selecting one

With the Select tool, and a mouse or a pen:

| | Selects |
|---|---|
| A drag that starts on the open field | A box. The part of every stroke it crosses, between its two sides, on the rows from where it began to where it is let go |
| **Shift** and a drag along a stroke | A part of that stroke |
| **Shift** and a click, with a part selected | Moves the part's nearer end to the pointer; a stroke that was clicked joins it |
| **Shift+←** and **Shift+→**, with a part selected | Move its end one step of the snap, shorter or longer. Held, it walks on |
| The agent's `select_span` | The part between the two seconds it names, on the strokes it names, of the sound it names, or on every stroke that lies there |

Both ends land on the snap; Alt lets go of it for the drag (and on a Mac
Cmd, where the drag began on a stroke: from the open field Cmd sketches).
The part is tinted on each of its strokes, those strokes are the selection,
and with the loop stopped the playhead goes to where the part starts, as
Live's insert marker does: Space plays from there.

A plain drag on a stroke still moves it. In Live a clip has a title bar that
moves it and a wave under the bar that selects time; a stroke is a line of
paint with a fade knob on each corner, a level grip and no bar, so the drag
that selects begins beside the stroke, or has Shift.

A box that takes in all of every stroke it crosses selects those strokes and
no part, as a box drawn round clips selects them: what then works on them is
what works on several selected strokes (below).

A press that is let go within 6 px of where it came down is a click and
makes no part: with Shift on a stroke it adds the stroke to the selection or
lets it go, when the pointer lifts. On a Mac, Ctrl and a click is the
right-click: on a stroke of the part, or on one of several selected strokes,
it starts no drag and changes no selection, so the menu is the menu of the
part, or of those strokes. (On one stroke by itself Ctrl and a drag is a
plain move still, as it was.)

A press on the open field moves the playhead there as it always did, while
the loop plays too: a box dragged from the open field while it plays makes
the loop jump to where the box began.

An end nearer an end of a stroke than 50 ms, the shortest a stroke can be,
is that end; a stroke with less than 50 ms inside the part has no part in
it. A click, Escape, or selecting anything else lets go of the part. Escape
leaves its strokes selected. So does an undo, or an edit by the agent or
anyone else, that moves, trims or turns round one of its strokes: the part
would lie over other audio than it was made on. It is let go of for good:
a redo does not bring it back.

A finger selects no part: it has no Shift, and its drag on the open field
moves the view while zoomed in. On a touch screen the agent is the way.

## What works on it

| Key | With a part selected |
|---|---|
| **Mod+C** | Copy the part. The strokes stay whole |
| **Mod+X** | Cut: copy the part and take it off. The strokes are left with a gap |
| **Mod+V** | Paste what was copied at the playhead, on the rows it came from. The pasted part is then the part selected, and stopped the playhead goes to its end |
| **Delete** | The part goes and leaves a gap |
| **Mod+D** | Duplicate: the part again right after itself, up to the end of the piece. The copy is then the part selected, so pressed again it goes on |
| **Mod+E** | Split at both ends of the part. Nothing is taken off |
| **Mod+Shift+J** | Crop, as Live's Crop Clip: the part stays and the rest of its strokes goes. Each stroke keeps its id |
| **0** | Mute or unmute the part alone |
| **R** | Reverse the part alone: it plays the same part of its sound the other way |
| **← →** | Nudge the part one step of the snap |
| **Mod+L** | Loop the part: the loop brace goes around it and the loop is on, with every stroke left whole (`docs/loop-selection.md`) |
| **Mod+J** | Merge the part: its strokes are cut at its ends, and the pieces between them are made one stroke of one take (`docs/stroke-merge.md`). Two steps of undo, the cut and the merge. A part of one stroke is not merged: it is a stroke of its own once it is split or cropped |
| A drag from inside the part | Carries it out of its strokes: it lands where it is let go, along the loop and through the depth. With **Option** held on a Mac (Ctrl elsewhere) a copy goes and the strokes stay whole. Cmd on a Mac (Alt elsewhere) lets go of the snap |

While it is carried the field shows where it would land, as a dashed box,
and changes when it is let go: nothing moves until then, and a drag that
ends where it began changes nothing.

A right-click on a stroke of the part has the menu of the part: **Crop to
the part**, **Duplicate**, **Copy** and **Cut** are rows of their own, and
Reverse, Mute, Split and Delete are about the part. Again, how often the
stroke sounds and its chords stay the whole stroke's.

The toolbar's Mute, Reverse, Duplicate and Delete are about the part too
while one is selected, and Find (Mod+K) has "Crop to the selected part",
dimmed with no part selected.

Each of these is one step of undo. Mute, Reverse, Crop and a carry say in a
line that passes what was done to how much of which strokes ("Muted 2 s of
"Pad"."), and every one of them says why when it did nothing.

## How a part is cut

Every edit of a part is Split's cut, made at the two ends of the part
(`docs/split.md`). So what holds for a cut holds here:

- The pieces lie end to end and each plays the part of the sound it played.
- A level line is cut at **the level that played** there, not the level as
  it is drawn between two points.
- The fade in stays on the first piece of a stroke and the fade out on the
  last; the new edges are square. A fade a cut falls inside ends at the cut.
- A stroke that repeats its sound and is cut inside a repeat comes out with
  the rest of that repeat as a piece of its own.
- For 5 ms at a cut made partway through a sound the piece before it runs
  on, fading, and the piece after it comes up under it, so the two sum to
  the stroke (`docs/split.md`).
- A stroke whose sound is still loading cannot be cut: it is left out, and
  the line that passes says so when nothing else was in the part.

Copy and a drag with the copy key make no cut in the strokes they take from.

## Where a part lands

A part that is laid somewhere (duplicated, pasted, carried) **takes the
place of what its own sound had there**, on the rows it shares: as a clip
laid in Live replaces what its track had. Strokes of other sounds, and
strokes on other rows, are left as they are and the part lies over them.

A whole stroke that is copied, pasted or moved does not do that: it lies
over what is there and cross-fades with a stroke of its sound on shared
rows, as it always did.

So a part duplicated along its own stroke leaves nothing playing twice: the
stroke up to the end of the part, the part again, and what is left of the
stroke after that.

Where the part lands the strokes that give way are cut as Split cuts, and
the line that passes says what those cuts change, as it does for the cuts
where the part was taken out. A copy cuts nothing where it came from.

## A part too short to cut

A cut within 50 ms before a repeat of a stroke's sound is made on the
repeat (`docs/split.md`), and a piece is never under 50 ms. So a part under
about 100 ms that lies across a repeat can come to nothing: no piece lies
between its two ends. Such a stroke is left as it stood, whatever the edit.
Where it was the only stroke of the part nothing is done, and the line that
passes, or the agent's refusal, says no part could be cut out there; beside
other strokes that were edited, the agent's answer names it under `leftOut`.
The same holds for a drag: one that comes to less than 50 ms of any stroke
selects no part, and with Shift on a stroke it is a click.

## Several selected strokes

With no part and several strokes selected (Shift and a click, a box round
them, Mod+A):

| | |
|---|---|
| A drag on one of them | Moves them all together; with the copy key, copies of them |
| **← →** | Nudges them all a step, by where the first of them starts |
| **Mod+C**, **Mod+X** | Copy and cut all of them |
| **Mod+V** | Pastes them at the playhead, as far from each other as they were |
| **Mod+D** | Lays them all down again after the last of them, or from the start of the piece when there is no room after it |

They go no further than keeps all of them inside the piece and the field.
One selected stroke is dragged, nudged and duplicated as it always was.

## The agent

| Tool | Does |
|---|---|
| `select_span` | Selects a part for the person: `fromSec`, `toSec`, and `strokeIds` or `soundId` to say which strokes. `get_state` and `list_strokes` name the part while it is selected (`selectedPart`) |
| `edit_span` | Edits a part by its two seconds, never by what is selected: `action` is `delete`, `duplicate`, `crop`, `split`, `mute`, `unmute`, `reverse`, `move` or `copy`; `move` and `copy` take `shiftSec` and `shiftRows`. The answer has the pieces the part now is, how far a carry went, under `tookThePlaceOf` what strokes of its sound gave up where it landed, and under `heard` what of the cuts changes the sound |

Seconds are taken as given: the snap is not applied.

## What is left out

- Cut Time, Paste Time, Delete Time and Insert Silence, which move
  everything after the part and change how long the piece is.
- A key for a fade over the part, and sliding the sound inside a stroke.
- A part with a finger.
- Copying between two windows, or to another app: the copy is kept by the
  page while it is open.

## What is measured

The rules are tested as plain functions (`stroke-range.test.ts`), the drags
and keys on the page in a simulated browser, and the tools on the agent's
test host. The drags and keys are also made with a real mouse and keyboard
in headless Chromium on a build.

In headless Chromium a piece is exported whole, a part of it is edited and
the edit undone, and one file is taken from the other (13 cases: delete,
mute, crop, reverse, copy, move, duplicate, split at both ends, with a
level line and fades, played backwards, two sounds on two lines):

- Up to the part the edited file is the whole one to the sample, in every
  case but one with a level line, where it is 126 dB under the sound.
- After the part, the engine lets a sound ring on past the end of its
  stroke, so for about 3 s the whole file still has the ring of what
  played in the part and the edited file does not. From there on the rest
  of the stroke is 50 to 85 dB under the sound away from the whole file.
- Split at both ends, with nothing taken off, is 35 dB under the sound
  away from the whole file, within 0.01 dB of its level: Split's own 5 ms
  at each join, as the engine was when this was measured. The engine joins
  such pieces since (`docs/split.md`), and this was not measured again.
- Where a part was deleted or muted the file is 22 to 39 dB down on what
  played there, in the second before the part ends: what is left is the
  ring of the stroke before it.
- Undone, every case is the first file again to the sample.

Nothing here has been heard, and nothing pressed on a Mac.
