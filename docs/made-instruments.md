# Made instruments

An instrument of your own: a name, a map of zones over the keys, and the
sounds those zones play. It is kept in your library beside your made
sounds and takes, and a piece that plays it says so by name.

One is made in three ways, each in its own page: by playing notes into the
live input (`docs/sample-instrument.md`), by pulling the notes out of a
recording (`docs/pull-instrument.md`), or by opening an instrument file
(`docs/instrument-files.md`). Whichever made it, it plays through the
library's **Zone Sampler**: 48 voices, at most 512 zones and 512 sounds,
and 61 MB of sample memory (sixteen million samples).

## Where it is

In the browser's **Presets**, in the same list as the app's own presets:
the first rows under **Made**, at the head of the list, ahead of the
presets made in the app. Each row is one instrument, with how many keys
were sampled and the memory it takes. It is a row like any other: the
search finds it, the star keeps it under Starred, and what it is loaded on
is said on it.

- **The play cell** at the left of the row, or **Audition** at the foot of
  the list, plays it beside the piece without loading it: its sampled keys
  one after the other, lowest first (of many, eight spread from the lowest
  to the highest), through the Zone Sampler, with its sounds as they are
  edited now.
- A double press on the row, Return, or **Load onto Keys** puts it under
  the keys, in place of the instrument there. It is one undo step.
- **×** at the end of the row deletes it for good (on a touch screen it is
  pressed twice). Its recording stays under Takes, and a line under the
  list says so. The one this piece plays is not deleted: the line says to
  pick another instrument for the keys first. A saved piece that plays it
  carries a copy of it and puts it back when it is opened.
- With its row picked, the foot of the list has **Edit sounds**, **Rename**,
  and **sfz** and **dsp** (`docs/instrument-files.md`). A piece finds an
  instrument by its id, so a new name loses nothing.
- **Instrument file**, the row at the head of the list, opens an `.sfz` or a
  `.dspreset` file (`docs/instrument-files.md`).

## Edit sounds

**Edit sounds** opens the sounds of an instrument in a window: a list of
them at the left, and the picked one as a wave, as it was made.

- **Drag an end** of the wave to set where the sound starts or stops. What
  is left out is dimmed. A double-click puts that end back.
- **Drag a top corner** along the top edge to fade it in or out. The line
  over the wave is how loud it plays from its start to its end. The two
  fades never overlap: one stops where the other begins. A double-click
  takes the fade away.
- **Start**, **End**, **Fade in**, **Fade out** set the same in seconds, to a
  thousandth, and **Level** sets the sound's level beside the others, from
  -24 to +12 dB.
- **Hear** plays the picked sound once as it is edited, at the pitch it was
  recorded at.
- **Fades to all** gives every sound of the instrument the picked sound's
  fades. **Reset** puts the picked sound back as it was made, **Reset all**
  every sound.
- **1×, 4×, 16×** zoom the wave. **Close**, Esc or a press on the dimmed
  page shuts the window; an edit is kept as it is made. The focus goes back
  to what the window was opened from (the Edit sounds cell), unless something
  else has taken it meanwhile.

The window is 960 px wide where there is room, and its foot is then one row.
In a narrower one, under 932 px, the foot is two rows: the five figures
across the first, what plays and the cells in the second, so what plays is
said whole and no cell stands in a row alone. Under 522 px (a phone) the
title has a row of its own over the zooms and Close, the sounds lie over the
wave three at a time, what plays is said in a row of its own under the wave,
and the figures and cells wrap under it, so none is past the window's edge
(`.al-sounds` in `application.css`, by the window's own width).

An edit is a few numbers on the sound in the instrument's recipe (`edit`:
`start`, `end`, `fadeIn`, `fadeOut` in frames of the take, and `gainDb`).
**The recording is never changed**, so every edit can be put back. A trim
hands the Zone Sampler the shorter sound, so a trimmed instrument takes
less of its memory; a fade is a straight line written into a copy of the
sound as it is handed over; the level is added to the level of the sound's
zones. A zone's own start, end and loop are moved with a trimmed start,
and a loop the trim cuts into is let go.

**An edit is the instrument's, not one piece's.** The instrument is one
thing, by its id, wherever it is played:

- The open piece, if it plays the instrument, plays it as edited at once:
  the Zone Sampler is handed the sounds again.
- A piece exported or published afterwards is rendered with the edit.
- Another saved piece that plays the instrument plays it as edited the next
  time it is opened here, since it finds the instrument in the library.
- An edit is not on the undo history. Reset undoes it.

Under the instrument in the device strip, a line says which made
instrument plays and how much of the 61 MB it uses, for example
`Felt: 3.2 of 61.0 MB of sample memory.` The Zone Sampler's own knobs
(tune, fine, attack, release, tone, velocity, volume) shape it, and they
are saved with the piece as any instrument's are.

## How it is kept

An instrument is a **recipe and one take**.

- The take holds every sound of the instrument back to back, as one
  recording. It is an ordinary take: listed under Takes, kept in this
  browser, saved to the account and carried in a session file as takes are.
  Deleting the take from Takes is refused while a piece that is open plays
  the instrument.
- The recipe says where each sound lies in the take and which keys and
  velocities each zone answers to. It is a few hundred bytes a zone and is
  kept in this browser (`ambient-live.instruments`), apart from the made
  sounds, so an older build open in another tab cannot write over it.

Nothing new is uploaded anywhere and the server has no new table, column
or route: the audio travels as a take, the recipe inside the saved piece.

## What a saved piece carries

Two things, and nothing else about a piece changed.

1. In the score's meta, `instrument: { id, name }`: the made instrument the
   keys play. It counts only while the keys' device is the Zone Sampler;
   picking any other instrument leaves it behind.
2. In the session's `made` list, after the made sounds, the recipe of that
   instrument: an entry with `kind: "instrument"` (`id`, `name`, `from`,
   `take`, `sounds`, `zones`, `createdAt`, and `attackSec` / `releaseSec`
   where a file set them). Its take is in `takes` with the others. Where a
   sound was edited, the sound carries `edit`, and the instrument
   `editedAt`, the time of its last edit.

A piece that plays no made instrument is saved byte for byte as before,
and so is one that plays an instrument none of whose sounds was ever
edited.

Opening a piece adds its instrument to the library here if no instrument
with that id is in it, with the edits the piece carries. One that is here
already is left as it is, its sounds' edits too: the library's copy wins,
and a piece never changes an instrument of the library. A piece can be
someone else's, shared or sent as a file, and an edit is the instrument's
for every piece here that plays it, so `editedAt` is a record of when and
decides nothing. An instrument edited on one machine therefore plays as it
is in the library of another machine that already has it.

## When the instrument is not here

A piece can name an instrument this browser does not have: it was made on
another machine and the piece came without it, it was deleted here, or the
take that holds its sounds is gone. **The piece opens all the same.** The
keys play the Zone Sampler's own three tones in its place, and the line
under the instrument says which instrument is missing and why. Nothing in
the piece is changed by this, so it plays the instrument again wherever it
is opened with it.

An instrument that is over the memory budget is not loaded in part without
being asked: the line says how much it needs. From an import, **Load less**
thins it until it fits (`docs/instrument-files.md`).

## Older and newer builds

- **This build, an older piece.** Opens exactly as before: it names no
  instrument, and nothing is added to it.
- **An older build, a piece saved now.** It opens. That build does not know
  the Zone Sampler, so it puts its plain sine under the keys, as it does for
  any instrument it does not know, and it passes over the recipe in `made`.
  The notes, strokes and everything else are whole. If that build saves the
  piece again, the save keeps `instrument` in the score's meta, while the
  recipe in `made` and the Zone Sampler go: the keys' device is the sine.
  This build then reads the piece as playing no made instrument, since the
  name counts only while the Zone Sampler is under the keys, and
  `list_instruments` answers `playing: null`. The instrument stays in the
  library of the machine that made it.
- **A build from before Edit sounds, a piece with an edited instrument.** It
  opens and plays the instrument, with every sound whole and unfaded: that
  build passes over `edit` and `editedAt`. If it has the instrument in its
  library it keeps its own copy, which has no edits.

## Other formats

SFZ and `.dspreset` are read and written (`docs/instrument-files.md`).
There is no reader for any other instrument format.

## For agents

`list_instruments`, `audition_instrument`, `load_instrument`,
`rename_instrument`, `delete_instrument` and `edit_instrument_sounds`
(trims, fades and levels in seconds, one sound or every sound, `reset`,
`hear`); `docs/agent-native.md` has each.

## In the Mac app

The same. The library is the app's own, on the app's own address, so
instruments made in a browser are not in the Mac app until a piece that
plays them is opened there, and the other way round.
