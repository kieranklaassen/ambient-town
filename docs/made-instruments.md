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

**Your instruments**, at the head of the browser's **Presets**. Each row is
one instrument, with how many keys were sampled and the memory it takes.

- A press on the row puts it under the keys, in place of the instrument
  there. It is one undo step.
- The pencil renames it. A piece finds it by its id, so a new name loses
  nothing.
- **×**, pressed twice, deletes it for good. The one this piece plays
  cannot be deleted until another instrument is under the keys.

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
   where a file set them). Its take is in `takes` with the others.

A piece that plays no made instrument is saved byte for byte as before.

Opening a piece adds its instrument to the library here if no instrument
with that id is in it. One that is here already is left as it is: the
library's copy wins.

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

## Other formats

SFZ and `.dspreset` are read and written (`docs/instrument-files.md`).
There is no reader for any other instrument format.

## For agents

`list_instruments`, `load_instrument`, `rename_instrument` and
`delete_instrument`; `docs/agent-native.md` has each.

## In the Mac app

The same. The library is the app's own, on the app's own address, so
instruments made in a browser are not in the Mac app until a piece that
plays them is opened there, and the other way round.
