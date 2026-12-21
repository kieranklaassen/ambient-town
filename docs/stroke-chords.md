# Chords on a stroke

A stroke of a factory sound loops with the piece, and by itself it plays one
chord for as long as it is there. It can be given chords of its own: a list
of the key's chords and how many passes each lasts. Then it takes them in
turn, the first for its first passes, the next for the ones after, round and
round, so a pad laid once is a progression. One chord in the list is the
sound moved to that chord and held there.

The model is `pages/live/stroke-chords.ts`; the engine's part is
`Clip.turns` in live-mix (`docs/score.md` there).

## What a chord is

- **Steps along the key from the chord the sound is written on.** 0 is its
  own, 2 a third up, 3 a fourth up, −2 a third down, −3 a fourth down, 1 and
  −1 a step. The library moves the sound's notes that far along the white
  keys before the piece's key is put on it (`varySound`'s `chord`), so every
  chord is one of the key's and nothing else about the sound changes.
- **Which chords a sound can take** is the library's to say
  (`chordMoves`): never the chord on the seventh of the key, and none that
  takes the sound out of its range. A sound made of another sound's audio has
  none, a sound played on a kit (Drum Kit, Glitch Kit, Club Kit) has none,
  since its keys are drums, and neither has anything that is not a factory sound: a
  made sound, a file and a take are audio with no notes to move. The menu
  and the agent say which of these it is (`chordsRefusal`). A pulse on a
  pitched instrument keeps time and takes chords like any sound of notes:
  each chord's audio follows the tempo with it (`docs/loops-in-time.md`).
- **A chord a stroke is on already may stay.** A stroke can be on a chord
  its sound is not offered: a piece saved when the library offered that
  sound others, or the chord a variant drew. Where the library still plays
  the sound there when the chord is said (`chordPlays`), the stroke keeps
  it: its menu names it in its turn (the Info text says it is not among the
  chords offered, and no chord below is lit for that turn), and its turns
  can be changed around it, by the menu and by `set_stroke_chords` alike
  (`strokesGivenChords`). The rule is the stroke's, not the turn's: the chord
  may move to another of its turns, and once none of its turns is on it the
  stroke is not given it again. A stroke that is not on it is refused it.
  Where the library cannot put the sound on the chord, said it would be the
  sound's own chord under another name. A stroke that came on such a chord
  (a piece written by hand, the chord some seeds draw for a variant) stays
  on it, and its turn names it, until that turn is put on a chord the sound
  is offered; an ask that would leave it there beside other changes is
  refused with the chords the sound can take.
- **Its name** is the chord the library says the sound is written on
  (`soundDegree`), moved that many steps, in the key the piece plays it in:
  "Am", "F", "G" (`chordNameOf`).
- **Its audio** is a variant of the stroke's sound (`docs/preloading.md`,
  "Variants of a factory sound"): the variant the stroke varies by, with the
  chord said in place of the one its seed would draw. It has a sample id of
  its own (`variantOnChord`: the fifth place of a variant's id says the
  chord) and a `factory:<sound>~<seed>~<amounts>~<steps>` url, and is
  rendered, stored and re-rendered on a key change like any variant. A piece
  holds 32 of them between all its strokes (`MAX_CHORD_SOUNDS`); two strokes
  on the same chord of the same variant share one.

## When it changes

A chord lasts whole passes. A pass is one time round the stroke's lane: the
piece's loop, or the sound's own length where Repeats gave it one. Passes are
counted from Stop. Which chord sounds is read from the counted pass and
nothing else (`steps[floor(pass / every) % steps.length]`), so pass 9 plays
the same chord every time, a jump to a pass lands on its chord, and an export
of several passes has the changes in it (`unrollPasses` in
`audio/bounce.ts` lays each pass out on the source of that pass).

The chord does not change inside one pass. For a progression inside the
loop, lay several strokes and hold each on its chord.

The stroke shows where it is: a tag with the chord of the pass that is
playing and its turn ("F 2/4"), and its passes themselves
(`stroke-pass-marks.ts`). The wave it draws is the wave of the pass that sounds,
the next pass that plays something else stands behind it as a thin line, and
on its lower edge is a pip for each different pass, the lit one the pass that
sounds. A chord that comes twice in the turns is one pip, and so are two
chords the sound plays the same notes on: the pips count what differs, never
what is set. Past eight different passes there are eight pips, and the lit
one says how far round it is. A stroke of a factory sound that takes no
chords has one pip, for it plays the same every pass; a stroke of a file, a
take or a made sound has none, for a recording has nothing to play another
way. A stroke played a way (`docs/stroke-ways.md`) has a pip for each
different pass its order names, a generated sound's stroke too while it has
the way. A stroke that stays on a pass (`docs/stroke-passes.md`) has one pip
while it stays, and the wave of that pass: it plays the same every pass. In
the sound list, the row under the pointer or the keyboard has a pip after
its name where strokes of the sound can be played a way (`soundCanMove`): the
pip promises that the Way part of Randomize has a way to pick for a stroke
of it.

What the coming passes play is in the stroke's menu, under Chords, each to
be heard at a press, and **Stay** there keeps the stroke on the chord of one
pass until it is pressed again (`docs/stroke-passes.md`). The tag of a
stroke that stays reads the chord and "stays".

## Setting them

- **A right-click on a stroke** opens its menu (`stroke-menu.tsx`):
  Reverse, Mute, Delete, Sound (Clean audio and Pull instrument for the
  stroke's whole sound; `sound-rows.tsx`), Randomize (Vary again, Vary and how
  often the stroke sounds; `randomize.tsx`), Chords, Way
  (`docs/stroke-ways.md`), and Passes
  (`docs/stroke-passes.md`). Randomize, Chords, Way and Passes are a row each
  that says its state: a press opens one, and what was open stays open for the
  next menu. On a touch screen a
  finger that rests on the stroke for half a second opens it too, wherever a
  finger takes hold of strokes: with the Select tool, or with any tool once a
  pen has been seen and Pencil is lit (`docs/pencil.md`). The row of turns
  says the chords in order; a press on one picks it, and a press on a chord of the key puts that
  turn there. `+` adds a turn, `−` takes the picked one away, Every sets how
  many passes each lasts (1, 2, 4 or 8; four until somebody says otherwise),
  Random draws four chords nobody chose, starting on the sound's own, and
  Reset takes the chords off. The menu stays open while they are set, and
  each press is one undo step.
- **Chords on the selected stroke's row** of the toolbar opens the same
  menu, as does **Find**, "Chords of the selected stroke". There is no key
  for it.
- **An agent** uses `set_stroke_chords` (`strokeIds`, `steps`, `every`,
  `random`), and `list_strokes` says each stroke's chords, their names and
  the one of the pass that is playing. It says the pips too, as
  `differentPasses`: how many different passes the stroke has (`count`) and,
  where there is more than one, which sounds and which is next (`sounding`
  and `next`, counted from 1 as the pips stand). A stroke of a recording has
  no `differentPasses`; a stroke played a way has them for its way's passes. `list_sounds` marks a sound whose strokes can take
  chords in turn with `passesCanDiffer`, and one whose strokes can be played
  a way, which is the pip on its row, with `takesWay`.
- **Vary again** (the V key, `vary_strokes`) gives the stroke another variant and
  keeps its chords: the new variant is played on each of them.
- **A stroke that is played a way** (`docs/stroke-ways.md`) has a way or
  chords in turn, never both: a clip has one list of turns. Its `+` and
  Random are held with a sentence that names the way, and
  `set_stroke_chords` answers with it. It can still be put on one chord: the
  way then plays the notes of that chord, with its different passes counted
  anew there, and is taken off in the same undo step where fewer than two
  are left.

The audio of every chord is rendered before the stroke takes the chords, so
a stroke that is sounding plays what it had until then.

The menu's shell is `context-menu.tsx`: one right-click menu for the app.
Another thing gets a menu by rendering `ContextMenu` at the pointer and
filling it with `MenuItem`, `MenuSection`, `MenuCells`, `MenuCell` and
`MenuNote`; every row and cell carries its own Info text.

## In a saved piece

While a piece is open, the stroke's clip names the audio of its first chord,
its `turns` name the audio of each, and each has a source. None of that is
saved (`saved-variants.ts`): the clip is written on its sound, without
turns, with its chords in its paint (`chords: { steps, every }`) beside the
variant it varies by, and the chords' sources are left out. Opening the piece
makes the turns and the sources again from the paint.

So a build from before there were chords reads a piece it can play, export
and save: it ignores the word and plays the stroke on the one chord its
sound, or its variant, is on, pass after pass. A piece that build saves
again comes back without chords: it writes each stroke's paint anew, with
the words it knows. A piece with no chords is written as it always was.

A stroke kept on one pass says so beside its chords (`stay`), and is saved
with its chords all the same (`docs/stroke-passes.md`).

## What nobody has heard

Everything here is measured, not listened to: which source a pass plays,
that the audio of two chords differs, that an export of several passes has
the change in it. Whether a pad moving to the chord a fourth up sounds like
music is for an ear.
