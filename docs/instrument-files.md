# Instrument files

Open an instrument that came as a file, and write one of yours out as a
file. Two kinds are read and written: **SFZ** (an `.sfz` text file) and
**`.dspreset`** (an XML file), each with its samples as audio files beside
it. No other instrument format is read: not a sampler's own library files,
not a SoundFont, not a packed or protected instrument.

## Opening one

In the browser, **Presets**, the row **Instrument file** at the head of the
list:

- **Open files** opens the file picker: pick the `.sfz` or `.dspreset` file
  **together with its samples**. A browser hands over only the files that
  are picked, so the instrument file alone has nothing to play.
- **Folder** opens a folder picker: pick the folder that holds the
  instrument file and its samples, subfolders included. With several
  instrument files in it, the first by name is opened.

The file is read, each sample it names is found among what was picked (by
its path from the instrument file, else by the end of its path, else by its
name alone) and decoded, and the result becomes a made instrument: in **Your
instruments** and under the keys, its sounds one take under Takes
(`docs/made-instruments.md`). It is named for the file; a name that is taken
gets a number.

A note then says, in sentences:

- **What was opened**: its keys, its size, its zones.
- **What the file asks for that is not played here**, each by the name the
  file uses and how many places it is in: filters, envelopes beyond attack
  and release, LFOs, effects, a `.dspreset`'s own panel and knobs, and the
  like. The rest of the file plays. What is played: key and velocity
  ranges, the root key, tuning, pitch tracking, volume and pan, start, end
  and loop points, round robins, and one attack and one release for the
  whole instrument.
- **Samples that were not among the files picked**, or that could not be
  decoded. Their zones are left out.
- **That it did not fit**, when it needs more sample memory than the Zone
  Sampler has (61 MB, 512 zones, 512 sounds). Nothing is loaded then, and
  the note has **Load less**: a press loads it thinned until it fits, in
  this order, stopping as soon as it does: stereo folded to mono, one take
  of each round robin, one velocity layer, every other sampled key. The
  keys left out play the nearest one that is kept, and the note says what
  was left out.

**×** puts the note away. Samples are decoded at the rate the engine runs
at; start, end and loop points are moved with them. They are read from WAV
and FLAC headers, so a sample of another kind with loop points may have
them a little off, and the note says so.

Only files this app wrote, and ones written for its checks, have been
opened so far: no instrument made by another tool has been tried.

## Writing one out

With an instrument's row picked under **Presets**, **Made**, the **sfz** and
**dsp** cells at the foot of the list write it as an `.sfz` or a
`.dspreset` file, each sound as it is edited now
(`docs/made-instruments.md`, Edit sounds). Either way the downloads
get one zip, named for the instrument, holding a folder with the instrument
file and `samples/` with each sound as a WAV file. Nothing is sent
anywhere. The note says what was written and anything the format could not
hold. The Zone Sampler's knobs (tune, attack, release, tone) are the
piece's, not the instrument's, and are not written.

## For an agent

`export_instrument` writes one out, by id or name, as `sfz` or `dspreset`.
`import_instrument` reports what the last opening or export said, loads
less of an instrument that waits (`loadLess`), and puts the note away
(`dismiss`). Picking the files is the person's: a browser shows its file
picker only to them.

## On a remote

A remote station has no engine and no library of its own: the cells are
not there, and both tools are refused.

## In the Mac app

The same cells. The Mac app's pickers are the system's own, and **Folder**
hands over a folder of this Mac whole, so an instrument that lives in a
folder with its samples opens in one pick. An export is saved as any file the Mac
app hands over is: the system asks where the zip goes.

## Where it lives

- `app/frontend/audio/instrument-files.ts`: finding the instrument file and
  its samples, the plain-words report, laying out and writing.
- `app/frontend/pages/live/use-instrument-files.ts`: the page's side.
- The readers and writers themselves (`parseSfz`, `parseDspreset`,
  `writeSfz`, `writeDspreset`) and the thinning (`planZoneLoad`) are the
  engine library's.
- Checked by `instrument-files.test.ts`, `use-instrument-files.test.ts` and,
  in the built app, `record-modes/instrument-files-check.mjs`.
