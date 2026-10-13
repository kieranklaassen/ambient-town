# Select several strokes, and merge them

With the Select tool, Shift and a click adds a stroke to the selection. With
two or more selected, **Merge** makes one stroke of them: they are rendered
to one piece of audio, the audio is kept as a take, and one stroke of that
take stands where they were, sounding as they did. It is Ableton Live's
Consolidate, for a field where a selection can hold strokes of any sounds at
any height.

## Selecting several

- **Shift and a click** on a stroke, with the Select tool, puts it in the
  selection or takes it out again. Nothing is taken hold of: a drag that
  starts with Shift moves no stroke.
- A click without Shift is one stroke again. Shift and a click on the open
  field leaves the selection as it is (without Shift it lets go of it and
  moves the playhead).
- **Mod+A** selects every stroke on the field.
- A right-click on one of the strokes selected keeps them all, and the menu
  is then about all of them; the stroke that was pressed is the one picked
  last from then on. On a stroke outside the selection it selects that one,
  as before.
- A finger has no Shift, so a touch screen has no way to add to a selection
  by hand yet. The agent's `select_stroke` takes `add`.

Every stroke selected is drawn selected. One of them is the stroke picked
last (`stroke-selection.ts`): the handles are on it, and Again and the
toolbar's row are still about that one stroke. If it leaves the field (an
undo, the eraser) while others are still selected, the one picked before it
takes its place. What is about all of them:

| | With several selected |
|---|---|
| **Mute** (0) | Mutes them all, or unmutes them all, going by the stroke picked last |
| **Reverse** (R) | Turns each of them round |
| **Delete** | Takes them all off the field |
| **Quantize** (Mod+U), in a piece read by BPM | Puts each of them on the grid (`docs/bpm-mode.md`) |
| **Split** (Mod+E) | Cuts each of them the playhead lies on (`docs/split.md`) |
| **Merge** (Mod+J) | Makes one stroke of them |
| **Copy**, **Cut**, **Paste** (Mod+C, Mod+X, Mod+V) | Copies or cuts them all; pasted, they lie as far from each other as they did (`docs/select-part.md`) |
| **Duplicate** (Mod+D) | Lays them all down again after the last of them |
| **← →** and a drag on one of them | Nudges or moves them together; with the copy key held, copies of them |

Each is one step of undo. The stroke's menu says how many it is about
("Delete 3 strokes").

## Merge

**Merge** is in the right-click menu of a stroke, between Split and Delete,
on **Mod+J**, in Find (Mod+K, "Merge the selected strokes into one"), and the
agent's `merge_strokes`. With one stroke selected the row is dimmed and says
how to select another.

The strokes that were merged go. The new stroke is selected, runs from the
start of the first to the end of the last, and plays a take called
**Merged 1** (then 2, and so on), which is listed with the other takes and
kept as they are. The whole of it is one undo step, and undo puts the
strokes back exactly. A muted stroke in the selection is not heard, so it is
not merged: it stays where it is.

Undo takes the merge off the field and leaves its take in Takes, as it
leaves a recorded take whose stroke is undone: the list of takes is the
browser's, not a part of the piece's history, and redo needs the audio to
put the merged stroke back. A take no stroke plays can be deleted from
Takes, by hand or with the agent's `delete_take`.

A merge is rendered where the engine is: a station's remote has none, and
says where a merge is made.

While the render is out the status line says a merge is under way, and the
piece can still be played and edited. When the render is back the merge is
worked out again from the piece as it then stands, and written only if it
comes to what was rendered. If it does not (one of the strokes changed or
went under an undo, another hand or a pass of Age; a level line was drawn
on their sound; their channel was merged or split; Depth was turned),
nothing is written and the merge says so; no take is made of it. A merge
that lands while something is in hand, such as a drag of another stroke, is
still an undo step of its own.

### What stays live and what is in the audio

A stroke sounds like three things in a row: its own audio (which part of the
sound, its level, its fades, backwards or not), its place on the field (how
far back it is: quieter, duller, to a side, into the room) and the channel of
the mix it plays through (level, pan, effects). The first is always in the
merged audio. For the other two there is one rule: **what the parts share
stays live, and what they do not share is printed into the audio.**

| | The parts share it | They do not |
|---|---|---|
| **The place** | One line of the field (the same top row and size), or Depth is at 0: the merged stroke sits on that line and can be moved back and forth as before | Each part's place is in the audio, the room it rang in too, and the merged stroke sits in front, where a place does nothing |
| **The channel** | One channel: the take joins it, so its level, pan and effects stay on the mixer and can still be turned | Each part is rendered through its own channel, and the take has a channel of its own with nothing set |

A place is also printed where keeping it live would not do to the merged
audio what it did to the parts: when a printed channel has effects or a pan
(they came after the place, and would now come before it), and when the parts
are a mix of one-channel and two-channel audio off the middle (the engine
pans the two by different laws).

Where something that rings is printed (the room, a reverb, a delay), the take
runs on past the last stroke for as long as it rings, and the merged stroke
is that much longer than its parts were.

### Cross-fades

The field cross-fades strokes that share a row where they overlap, and a
merge keeps every one of them:

- The fades the parts had, from each other or from a neighbour that is not
  merged (a muted one too), are in the audio.
- A stroke that stays, and had a fade from a part, keeps it: the fade is
  written into the stroke as its own, so it does not come in or leave harder
  for the part having gone. Only the end a part faded is written; a
  cross-fade with another stroke that stays is still the field's to give.
- The merged stroke must get no new fade, so it sits only where it
  cross-fades with nothing: on its parts' line when that is clear; otherwise
  the place is printed and it goes in front, two rows tall or one; in a flat
  field, on any row that is open.

Two cases cannot be made the same as the parts, and both say so, in the
status line and in the agent's answer:

- **Set back.** The place is printed and the front of the field is taken
  where the merged stroke would sit. It goes on the first clear line behind
  the front with its level made up, and sounds a little further off than its
  parts did. Move it to the top row when there is room.
- **Lies over.** No line is open at all. It lies over another stroke and
  cross-fades with it. Move one of them to hear it as it was.

### What a merged stroke no longer is

It is audio, as a kept take is, and holds what its parts play on the first
pass:

- It no longer follows the tempo or the key. Parts that kept time or were
  transposed are in it as they sounded when it was made.
- A part left to chance is always in it, and a part that took chords in
  turn is on the chord it starts on.
- A level line drawn on a part is in the audio. A sound has one level lane
  for all its strokes, so a line drawn on another stroke of the same sound
  is in it too, where that stroke lies over a part.
- An effect that moves by itself (a chorus, an LFO) and is printed is caught
  at whatever phase the render had, not the one that was playing.
- A tail that runs past the end of the loop is cut there, with a fade of at
  most two seconds. A stroke cannot overhang the loop's end.
- Realign, on a merged take, gives it a lane of its own as it does for any
  take.

## Agent

`select_stroke` takes `add: true` to add a stroke to the selection, and
`merge_strokes` takes `strokeIds` (two or more) and answers with the merged
stroke, `place` (`kept` or `printed`), `channel` (`joined` or `printed`),
`leftMuted` when muted strokes were left, and `setBack` or `liesOver` with
the sentence above when the merge is not quite its parts. It needs the audio
started. The matrix is in `docs/agent-native.md`.

## Where it is in the code

| | |
|---|---|
| `pages/live/stroke-selection.ts` | The strokes selected: one picked last, and the others |
| `pages/live/stroke-merge.ts` | What a merge is: which strokes, what stays live, where the merged stroke sits, the operations on the mixer |
| `audio/merge-render.ts` | The render: the parts alone, through as much of the mix as is printed |
| `pages/live/use-stroke-merge.ts` | The page's merge: render, take, one commit; nothing written when the strokes changed meanwhile |
| `pages/live/timeline.tsx` | Shift and a press; a right-click that keeps the selection |
| `pages/live/stroke-menu.tsx` | The Merge row, and the rows that say how many strokes they are about |

## How it was checked

No one has listened to it. It was measured in a headless Chromium on the
built app (`script/perf/rig.mjs`), at 44.1 kHz: for each case the piece is
exported with the parts, the strokes are merged, the piece is exported again,
and the two files are compared; then the merge is undone and a third export
is compared with the first. The master limiter is off and Vary is at 0 for
the measurement, so that the two exports can be subtracted.

Twenty-four cases. In twenty-two the merged stroke is meant to sound as its
parts, and does:

| | Level over the strokes' span | Largest difference, under the parts |
|---|---|---|
| Place kept (12 cases: one line, gaps, a flat field, two sounds, an EQ and a compressor on the channel, a neighbour on the line, a muted stroke selected, a stroke that wraps the loop) | 0.00 dB in each | 48 to 53 dB under |
| Place printed (8 cases: two lines, two sizes, two sounds, a fader and a pan, half depth, a compressor on one, a neighbour across the end, the second front row taken) | 0.00 dB in each | 54 to 67 dB under |
| A level line (2 cases: drawn on a part; drawn on a stroke of the sound that is not merged and lies over a part) | 0.00 and 0.01 dB | 41 dB under |

Undo gives back the first file exactly in every case (no difference at all
in twenty, 147 dB down and lower in the others).

The difference that is left with a kept place is two things, neither a
level. The engine plays a stroke through an open low-pass that delays it by
about two hundredths of a sample (half a microsecond), and a merged take has
been through it once more than its parts. And the engine lets a stroke go
over 5 ms at its end, so the take holds 5 ms more than the stroke shows and
is let go on it; over those 5 ms the last of a ringing sound is faded twice,
28 dB or more under what is ringing there.

With a level line the difference is larger, though the level is the same.
The likely reason, which was not isolated: the line is in the take's audio,
so it comes before the stroke's place on the field, where the piece has it
on the sound's fader, after the place and the room.

The other two cases are the ones that say they differ:

| | Level | Difference, under the parts |
|---|---|---|
| Set back (in front, both rows taken) | +0.5 dB | 15 dB under |
| Lies over (nowhere open) | 0.3 dB down | 24 dB under |

Not checked:

- By ear, any of it.
- A one-channel sound in the browser. Every factory sound is two channels,
  so the rules for one channel are covered by the unit tests alone.
- A hosted plug-in on a channel that is printed.
- Age on while a merge renders: a pass that comes round during the render
  moves the strokes, and the merge then says the strokes changed.
- A touch screen: there is no way to select several by hand there yet.

The script and its output are kept with the project's files
(`ambient-live/stroke-merge/check.mjs`, `check-output.txt`).
