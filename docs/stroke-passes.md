# The passes of a stroke, and Stay

A stroke can play differently from pass to pass: it takes chords in turn
(`docs/stroke-chords.md`), it is played a way that has it play different
passes in an order (`docs/stroke-ways.md`), and it is left to chance
(README, "Seed and passes"). All are read from the counted pass of the
stroke's lane and the piece's seed, so what pass 9 plays is known before it
sounds. The stroke's
menu shows it: the passes the stroke is coming to, each to be heard at a
press, and **Stay**, which keeps the stroke on the one that sounds right.

The model is `pages/live/stroke-passes.ts`. Nothing in live-mix changed for
it: the engine plays what a clip names, and a stroke that stays is written
as a clip that names one audio.

## What a pass plays

`strokeOnPass(stroke, pass, seed)` answers for one counted pass of the
stroke's lane (0 is the first since Stop):

- **the audio**, as a sample id: the stroke's sound, its variant, that put
  on the chord of the pass, or the pass of its way that the place of its
  order names (`strokeAudioOnPass`);
- **whether it sounds**: false on a pass a stroke left to chance sits out
  (`strokeSounds`, the question the scheduler asks);
- **the chord**, as steps from its sound's own, where the stroke has chords;
- **which of its different passes**, numbered as its pips stand, where the
  stroke is played a way. A pass the stroke sits out by chance still uses
  up its place of the list.

A pass is one time round the stroke's lane: the piece's loop, or the sound's
own length where Repeats gave it one. Lanes of unequal length are on
different passes at the same moment, so the passes shown are the stroke's
lane's own (`soundPasses`), and "the pass that sounds" is the one under the
playhead.

## The cells

`passCells(stroke, from, seed)` lays the coming passes out as the menu shows
them, from the pass the lane is on:

- Passes in a row that play the same are **one cell**: a chord that lasts
  four passes is a cell of four ("5–8 F"), and passes a stroke sits out in a
  row are one cell whatever chord they would have been on.
- A stroke that only takes chords in turn shows **each turn once**: the turn
  it is in from where it is, then the others. So does a stroke played a
  way, whose turns are the places of its order: a place held for four
  passes is a cell of four, and two places in a row on the same one of its
  different passes are one cell.
- A stroke left to chance is looked at **64 passes ahead** at the most, and
  there are **eight cells** at the most.
- A stroke that plays the same on every pass (a file, a take or a made sound
  with no chance; a factory sound with no chords to take in turn, no way
  and no chance) has **one cell**, "every pass".

A cell says its passes as the screen numbers them, from 1, and what the
stroke plays there: the chord's name in the key of the piece ("Am"), which
of its different passes for a stroke played a way ("third"), "plays" for a
stroke with neither, "sits out". Its Info text says the same in a sentence,
with the chord as steps from the sound's own ("a third up from the chord
its sound is written on"). A way's different passes are numbered as the
stroke's pips stand (`stroke-pass-marks.ts`): in the order its list first
comes to them, so "third" is the third pip. Under In turn that is the order
the way writes them in; an order that deals them out has them in the order
it deals.

## In the menu

The **Passes** part is at the foot of the stroke's menu
(`stroke-menu.tsx`), under Chords: a right-click on a stroke, a finger held
on it, Chords on the selected stroke's row, or Find. It is one row there until
a press opens it, and then it stays open for the next menu.

- **A press on a cell** picks it and plays that pass once beside the piece:
  the audio of the pass alone, at the preview volume, from where the stroke
  enters its sound. A cell that sits out can be picked and has nothing to
  hear. The piece goes on playing as it was.
- **Stay** keeps the stroke on the picked cell. With no cell pressed the
  picked cell is the pass that sounds now, or what the stroke stays on. Stay
  is lit while the stroke stays on the picked cell, and a press then lets
  the stroke move again. It is held, with the reason, for a cell that sits
  out and for a stroke that plays the same on every pass.
- What a stroke left to chance stays on is not always among the passes it
  is coming to. With no cell pressed, **Stay is lit all the same**, no cell
  is, and a press lets the stroke move.
- The cells move on as the piece does, and the pick stays with its cell
  while any of it is still to come. The keys stay on the cell in the same
  place.
- On a remote the pass is heard on the main station, and what stops a sound
  that is auditioned stops it there. A pass the stroke cannot be kept on is
  said on the remote, as it is where the station plays.

**Find** has "Stay: keep the selected stroke on the pass that sounds, or let
it move", which is Stay on the pass under the playhead. There is no key for
it.

## What Stay does

A stroke that stays plays what the kept pass plays **on every pass, and
sounds on every pass**: a stroke left to chance no longer sits passes out
while it stays. Its chords and its chance are kept, and it has them again
when it is let move.

- Only a pass the stroke **sounds on** can be kept.
- The stroke says that it stays: its tag reads the chord and "stays" ("F
  stays"), which of its different passes for a stroke played a way ("the
  third stays"), or "stays" alone for a stroke with neither; it is never
  drawn faint; its Info text says so. A stroke that has pips has one pip
  while it stays and draws the wave of the kept pass, where it had a pip for
  each different pass (`docs/stroke-chords.md`, `stroke-pass-marks.ts`).
- **Vary again** keeps Stay (the new variant is played on the kept chord), and so
  do a move, a split, a copy and a duplicate. Other chords keep the stroke
  on the same turn of the new list, however long each chord now lasts (its
  last turn where the list is shorter). A stroke that
  stops moving, its chords taken off or held on one, its way taken off and
  its chance set to every pass, no longer stays: there is no pass left to
  keep.
- Under **a way**, another Order or another Holds keeps the same one of the
  different passes sounding, wherever the new list has it. Another way,
  another How far, Vary again, and an order whose list does not name that pass
  leave the stroke on the same turn of the new list, or its last where the
  list is shorter (`withWay`). Another one chord under the way leaves the
  turn where it is.
- Each press of Stay is **one undo step**. The audio the stroke then plays
  is rendered first, so a stroke that is sounding plays what it had until
  that is there. Letting a stroke move brings back the audio of each of its
  chords, so it is asked of the piece's limit of chords of sounds
  (`MAX_CHORD_SOUNDS`), as giving chords is. The passes of a way are counted
  from the stroke's word whether it stays or moves, so Stay asks nothing of
  that limit (`MAX_WAY_PASSES`).
- An **export**, a **merge**, the **player** and **another station** play a
  staying stroke as the page does, with no rule of their own: they read
  clips, and the clip is written out for the kept pass.

## An agent

Three tools, each found with `find_tools` and run with `use_tool`:

- `list_stroke_passes` (`strokeId`): the cells as the menu has them, the
  pass the stroke's lane is on, and what the stroke stays on.
- `play_stroke_pass` (`strokeId`, `pass`): plays what the stroke plays on a
  pass, once. It needs audio, and fails for a pass the stroke sits out.
- `set_stroke_stay` (`strokeIds`, `pass`, `stay`): keeps strokes each on a
  pass of its own lane; with no `pass`, on the pass that sounds now;
  `stay: false` lets them move again. One undo step for a call.

Passes are numbered from 1 there, as on the screen. A cell of a stroke
played a way also says which of the way's different passes it is, from 1
(`differentPass`). `list_strokes` says
`stays` for a stroke that stays: what it plays, the pass where it takes
chords in turn or is played a way, and a sentence (`says`) that it sounds on
every pass, since
a stroke left to chance still tells the chance it has for when it moves. On
a remote station the two that sound or render go to the main station.

## In a saved piece

Stay is one number in the stroke's paint: `stay`, the counted pass kept,
inside one round of the stroke's chords, or of the list its way is played
in (0 for a stroke with no list to take in turn).

While a piece is open, the clip of a staying stroke is what it plays: it
names the audio of the kept pass alone, takes no `turns`, and says no
`chance`, so the engine sounds it on every pass. The chance the stroke has
when it moves waits in its paint meanwhile (`chance`, beside `stay`).

Saved (`saved-variants.ts`), it is the stroke as it moves and one word more:
the clip on its sound, its chance on the clip, its chords in its paint, and
`stay`. Opening the piece puts the clip on the kept pass again.

So a build from before there was Stay reads a piece it can play, export and
save: it ignores the word and plays the stroke as it moves, with the chance
it has. It does not keep the word: a piece that build opens and saves
comes back with every stroke moving again, so a kept pass is lost by a
save on an older build (a site rolled back, a Mac app from before this).
A piece with no Stay is written as it always was.

Two stations that pair must both know the word, since they share the piece
as it is held: the number they pair on was raised with it (`STATION_COMPAT`,
`station/compat.ts`).

## What nobody has heard

Everything here is measured, not listened to: which audio a cell plays,
that a staying stroke's clip names one source on every pass of an export,
that a saved piece reads back as it was. Whether hearing a pass alone beside
the piece is enough to choose by, and whether a kept pass sounds right pass
after pass, is for an ear.

The cells have words and no waves. The Passes part is in the stroke's menu
and does not stand open when a stroke is selected; a strip that does is a
change of looks, for a design board first.
