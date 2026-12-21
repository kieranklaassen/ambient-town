# The way a stroke is played

A stroke of a sound with notes loops with the piece, and by itself it plays
the same notes every time the loop comes by. It can be played a way: one of
the library's named ways of playing a sound's notes. A way writes a few
passes of notes from the sound's own, two to eight of them that differ, and
the stroke then plays those different passes in an order, a place of the
order for each pass of its lane, round and round. A phrase laid once does
not say the same thing every time.

The model is `pages/live/stroke-ways.ts`, the audio of a pass is
`audio/way-takes.ts`, and the engine's part is the table of ways in live-mix
(`docs/factory.md` there, "A way of playing a sound", and
`docs/ways-generated.md`) and `Clip.turns` (`docs/score.md` there).

## What a way is

- **A named rule from the library's table** (`WAYS`): twenty of them in six
  families (One at a time, Counting, Growth, Trades, Held, Hits and voices).
  The names, the families and the words that say what each does are the
  library's, and are shown as they are.
- **It reads the notes the stroke plays without it.** A stroke on a variant
  or held on one chord keeps that, and the way plays those notes
  (`wayBaseAudio`). Under a variant the way is asked of the variant without
  its touch, and the touch is put on each pass afterwards: touch tunes each
  note a few cents off, and a way that read those would count passes that
  differ by cents alone.
- **It has something to play, or it is not offered.** A way gives two to
  eight different passes on a sound's notes, or fewer than two, in which
  case it has nothing to play there and is not listed for that stroke
  (`waysOffered`). Which ways a stroke is offered follows from its notes: a
  held chord is offered other ways than a beat.
- **A held note is lent a chord.** A way deals a chord, and a drone has
  none. So the library reads a held sound of one note or two with notes of
  its key lent to it above the note it stands on: the third, the fifth and
  the octave, where the sound does not hold them, until three notes are
  above it (`lentNotes` in live-mix, `docs/factory.md` there). The six ways
  that play a held chord then play it. The lent notes sound only in a pass
  of a way: with None the stroke is as written. `waysListed` says how many
  were lent (`lent`), the line over the list in the bottom bar says it in
  words, and `list_stroke_ways` answers it as `lent`.
- **The pip on a sound's row** in the sound list says that a stroke of the
  sound can be played a way (`soundCanMove`, `stroke-pass-marks.ts`: one
  way or more has two different passes on the sound as written). For an
  agent it is `takesWay` in `list_sounds`.
- **How far** is one amount, 0 to 100, and each way says in its own words
  what it means there. A way is listed at its own amount. With a way on,
  the amounts among 0, 25, 50, 75 and 100 at which it has two different
  passes or more are cells, and neighbouring amounts that give the same
  passes are one cell (`wayFarCells`).
- **Its seed** is the piece's seed at the moment the way is set, kept on the
  stroke. A later change of the piece's seed changes no stroke.
- **The audio of a pass** is a sample of its own, rendered from a recipe as
  a variant is. Its url is the url of the audio the stroke plays without the
  way, then the way, its seed, How far and the number of the pass
  (`factory:<sound>~<seed>~<amounts>@<way>@<seed>@<far>@<pass>`, or
  `made:<id>@...` for a generated sound), and its sample id is worked out
  from that url, so a pass is the same pass wherever the piece is opened.
  The pass whose notes are the notes as written is the stroke's own audio
  under another id and is not rendered a second time (`strokeAudio`).

## The order of the passes

A stroke with a way plays one place of its order's list for each counted
pass of its lane, and the list comes round. A pass is one time round the
stroke's lane: the piece's loop, or the sound's own length where Repeats
gave it one. Passes are counted from Stop, so which of the different passes
sounds on a pass is the same every time, a jump to a pass lands on its
place, and an export of several passes has them in it.

- **In turn**: the way's own order, round and round.
- **Dealt**: every different pass once before any comes twice, in an order
  drawn anew each time round, and never the same one twice running.
- **Mostly stays**: stays on one of the different passes for a few turns,
  then moves to the one beside it, and finds its way back. It names the
  passes its walk reaches, two at the least.
- **Grows**: the first of the different passes, then the first two, then
  the first three, until all of them have played.

**Holds** is how many passes of the lane a place of the list lasts: 1, 2, 4
or 8 in the menu, and up to 64 for an agent.

The list is worked out from the stroke's word alone (`wayPlaces`: the
library's `takeOrder` over the count and the round the way gave, 48
places), and is laid as the clip's turns with Holds as how long each lasts.
A list longer than a clip's turns can hold (64) is refused, not cut.

A stroke that sits a pass out by chance still uses up that place of the
list.

## Setting it

- **The Way part of a stroke's menu** (`stroke-menu.tsx`; a right-click on
  the stroke, or a finger resting on it), after Chords. Its row says the way
  that is on, and a press opens it. **None** stands
  first: the stroke plays as written, and it is lit when no way is on.
  **Another way** beside it sets the next of the listed ways, in an order
  drawn from the piece's seed and never the way that is on, so pressing it
  again and again goes through every listed way. Under them each family
  that has a way to list is a line with its name, and each way a row of its
  own; its Info text is the library's words for it. With a way on, the part
  also has **How far**, **Order** and **Holds**. Its last row, **Every way,
  drawn**, selects the stroke and opens its sound in the bottom bar.
- **The Way part of Randomize in the bottom bar** (`randomize-way.tsx`, in
  `randomize-block.tsx`), at the head of the selected stroke's sound chain:
  a double-click on a stroke opens it. It has None, Another way, How far,
  Order and Holds as the menu has them (both read one draft of what was
  asked, `use-way-draft.ts`), and it lists **every way of the table**,
  whatever the sound (`waysListed`), in the order that answers what can be
  pressed (`waysByPress`). The ways that have two different passes or more
  on the stroke are what the list opens on, under a heading that counts them
  ("15 ways fit"): each is a row to press, with its name, its picture and at
  its end how many different passes it has. **None** stands still over them
  and is lit when no way is on. The ways that have none are behind one line
  that counts them ("5 do not fit, and why"). A press on it opens them, fainter, in
  groups under what each lacks in a few words ("Needs a phrase", "Needs a
  held chord"). A row's tooltip has the whole sentence, and its Info text the
  library's words for the way and the reason. For a stroke with no notes for
  a way at all (audio, chords in turn) the one reason is said over the list,
  and every way is behind that line. Where it is the sound that no way can
  play (audio, a kit's hits or a sound made of another sound's audio, which
  have no notes of their own, or notes no way has two passes on), the words
  say so and add that a sound with a pip on its row in the list of sounds can
  be played a way.
- **The way that is on stays in sight.** A press on a way gives its
  settings the room over the list, and in a low bar the list is then a row
  or two tall. The list scrolls as far as it takes for the row that is on
  to be whole in what is left (`row-in-view.ts`), also where an agent set
  the way; scrolled by hand afterwards, it is left where it was put.
- **Each row has a picture** (`way-pictures.ts`, `way-picture.tsx`): the
  way's first passes side by side, up to four, each a small roll of its
  notes with time left to right and pitch upward, in the colour the sound
  has on the field. A note in the whole of the colour is one the way wrote or
  moved, a faint one a written note the pass leaves out, the others are the
  notes as written. A way that only leaves notes out writes none of its own, so
  there the notes as written are in the whole colour, and the Info text over the
  list says so. A way the stroke can be given
  is drawn on the stroke's own notes (`waysPlayedHere`, at the way's own
  How far and the seed a way set now would keep), so the picture is what a
  press would lay; a held way is drawn on a few notes written for the list
  (a chord of four held notes, a phrase of six with two rests, a run of
  eight, one hit), the first of them it can play, with no colour. Over the
  list the stroke's own way is drawn larger, a picture for each of its
  different passes as its pips stand, and the one that sounds is lit. With no
  way on, the notes as written are drawn there, and a row pointed at is drawn
  there in their place.
- Picking a way sets it at its own How far, In turn, with each place held
  for one pass. A stroke that already has a way keeps its Order and Holds,
  and How far goes to the new way's own.
- **Find**, "Way the selected stroke is played", opens the selected stroke's
  menu on its Way part with the keyboard on the lit cell. It is offered when
  one stroke is selected. There is no key for it.
- **An agent** uses `list_stroke_ways` (the ways a stroke can be given,
  family by family, each with how many different passes it has, or why
  there is none; under `held` the ways with nothing to play on it, each
  with what it needs and why) and `set_stroke_way` (`strokeIds`, `way`, `far`, `order`,
  `holds`, `seed`; "another" for the next listed way, "none" to take it
  off). Every tool that answers with a stroke says its way.
- **Vary again** (the V key, `vary_strokes`) and **another one chord** keep the
  way and count its passes anew on the new notes (`strokesRecounted`). Where
  fewer than two are left the way is taken off in the same undo step, and a
  line says so.

The audio of every different pass is rendered before the stroke takes the
way, so a stroke that is sounding plays what it had until then, and each
press is one undo step. A newer press on the same stroke takes the place of
an older one that is still being made, which then leaves no step. Where a
pass cannot be made, or the stroke was changed while its passes were made,
nothing is set and a line says which.

Where no way can be picked the menu's part is one sentence that says why
(`waysOffered`), with the row that opens the whole list in the bottom bar
under it: the stroke is audio, it takes chords in turn, no way has
two different passes on its notes, its sound's notes have not arrived yet,
or the sound is a generated one and this station is a remote. A stroke that
has a way always has None and its own way to press, also in those states,
and where its way no longer has two different passes on the notes as they
are now the lit cell says so.

## What the stroke shows

A stroke with a way carries a tag with the way's name beside its other tags
(`timeline-clip.tsx`), its tooltip says "played" and the name, and its
sentence in the Info view names the way, how many different passes it has,
the order and how long a place lasts (`waySentence`). The heading of the Way
part in its menu says the way and the count. In Randomize in the bottom bar
the lit row of the list says both.

Its passes are the passes of any stroke that moves (`docs/stroke-passes.md`,
`stroke-passes.ts`), with no model of their own. On the field it shows them
as a stroke that takes chords in turn does (`stroke-pass-marks.ts`, which
reads the turns its clip takes): a pip on its lower edge for each different
pass its order names, the lit one the pass that sounds, the wave of that
pass, and the next different one behind it as a thin line. The pips count
the passes the list names: one that an order's list leaves out has no pip.
A stroke of a generated sound has pips while it is played a way and none
without one, as any made sound has none. While it stays on a pass it has one
pip.

The different passes are numbered as the pips stand, in the order the list
first comes to them: under In turn that is the order the way writes them in,
and an order that deals them out numbers them as it deals. The **Passes**
part of its menu has a cell for each place of the order it is coming to,
named by which of the different passes it plays ("3 third", the third pip),
and a place held for several passes is one cell. A press plays that pass once beside the piece. **Stay**
keeps the stroke on the picked one: it then plays that one audio on every
pass, its clip names one source and no turns, and its tag says which ("the
third stays"). Another Order or Holds keeps the same one sounding wherever
the new list has it; another way, another How far, Vary again, and an order
whose list does not name it leave the stroke on a turn inside the new list.
With the way taken off, a stroke that nothing else moves no longer stays.

## Chords and a way

A stroke has chords in turn or a way, never both: a clip has one list of
turns. On a stroke that takes several chords in turn the Way part is a
sentence that says so. On a stroke with a way, the cell that adds a turn
and Random are held with a sentence that names the way, and
`set_stroke_chords` answers with it. One chord and a way go together: the
way plays the notes of that chord (`docs/stroke-chords.md`).

## How many a piece holds

A piece holds 48 passes of ways between all its strokes
(`MAX_WAY_PASSES`). They are counted from the strokes' words: the passes of
each different set once, where a set is the same audio, way, seed and How
far, however many strokes share it and whatever their Order and Holds are
(`wayPassesInUse`). Setting a way, moving How far, Vary again and another chord
on a stroke with a way are refused with a sentence where they would take
the piece past that. A change of Order or Holds is never refused, and
neither is a paste, a duplicate, a split, undo, redo or opening a piece.

The live page lets go of the audio of a pass once no stroke names it (a
way was changed or taken off, a press was dropped), and reads it back from
where renders are kept when a stroke names it again. A pass that is still
being made for a press, or still on its way in, is kept until then and
looked at again (`way-pass-keeper.ts`).

## Which sounds

Factory sounds, their variants and sounds generated from a seed
(`docs/generated-sounds.md`) can be played a way. A generated sound is read
in the key it was generated in. A file, a recording and a merged stroke are
audio with no notes; a sound made by hand has notes and no key the app
knows; a sound made from another sound's audio has notes that say how far
that audio is moved. None of those is played a way, and the Way part says
which it is.

A generated sound that follows the key, or is changed, or has another
generated in its place, has its passes made again from the notes it then
has. Its strokes keep the way as it was set: setting it again counts the
passes anew.

## In a saved piece

A stroke's way is one word in its paint (`way: { id, seed, far, order,
holds, takes, round }`): the way, the seed it draws from, How far as a whole
number 0 to 100, the order, how long a place lasts, and the count and the
round the way gave when it was set. While a piece is open the stroke's clip
names the audio of its first place, its `turns` name the audio of each, and
each has a source. None of that is saved (`saved-variants.ts`): the clip is
written on its sound, without turns, and the passes' sources are left out.
Opening the piece makes the turns and the sources again from the word, with
no need of the sound's notes. A piece in which no stroke has a way is
written as it always was.

So a build from before there were ways reads a piece it can play, export
and save: it ignores the word and plays the stroke as written, pass after
pass. A piece that build saves again comes back without ways: it writes
each stroke's paint anew, with the words it knows.

A word is read with care (`cleanWay`): a way this build does not know is no
way, an order it does not know is In turn, How far is brought inside 0 to
100, Holds under 1 is 1, and a paint with chords in turn and a way keeps
the chords.

Edits that copy a stroke (a move, a resize, a crop, a split, a duplicate, a
paste, a loop) carry its way. Everything that makes a new stroke gives
none.

## Stations and the player

Two paired stations show and play the same passes: the turns are laid from
the word on each, and each renders the passes from the recipes it has. Both
must know the word, since they share the piece as it is held and an older
build would play a pass's source as the sound as listed: the number they
pair on was raised with it (`STATION_COMPAT`, `station/compat.ts`), and a
station of the number before is listed and not paired with. A
press on a remote is carried out on the main station (`set_stroke_way`), and
where the main station leaves the stroke as it was the remote shows its
reason. A remote sends the presses on one stroke's way one after the other:
a newer one waits for the answer to the one on its way and takes the place
of any that waited, so the stroke ends on what was pressed last, each press
that went a step of its own. What the remote can tell by itself is refused
there, with the same sentence, and nothing is sent. A remote keeps no made
sounds, so for a generated sound its Way part is a sentence that points to
the main station (`docs/stations.md`).

The public player lays the same turns from the word and renders the passes
as it renders variants (`docs/player.md`).

Export, bounce and Merge read the passes that are rendered, and are refused
with the sentence they have for audio that is still being made while a pass
is. A change of key or tempo makes the passes again as it makes variants
again.

## What nobody has heard

Everything here is measured, not listened to: which source a pass plays,
that the audio of two different passes differs, that an export of several
passes has the change in it, that a piece with no way is written and
rendered as before. Whether any of the twenty ways makes a phrase more
worth hearing on its fifth pass than on its first is for an ear.

The list in Randomize was looked at in pictures of a headless browser on the
standalone page: a held note, a phrase and a drone, with no way and with one,
with a row pointed at and with the ways that do not fit opened, in two themes,
and in a low bar. It was not tried in the Mac app or under a finger, and
whether a person now sees at once what can be pressed is for a person to say.
