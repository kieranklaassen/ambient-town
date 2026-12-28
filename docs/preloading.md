# Ready before it is asked for

Nothing in the app should wait on a click. Where something takes time to
prepare (a factory sound is rendered from its recipe, a file is fetched and
decoded, a preview of a preset is rendered, a device's module is compiled),
the app prepares it before it is asked for, and keeps what it prepared.

Three things do it:

1. **Rendering is off the page's thread, several at once, and kept.** A
   factory sound, a made sound and a preview are rendered by workers, and the
   audio is kept in the browser, so the next visit reads it back instead of
   rendering it again.
2. **Everything likely is made ready in the background.** Once audio runs,
   every sound of the factory bank is rendered (or read back) and loaded
   while the machine is calm. What a list shows is rendered and kept. The
   packs' sounds are the exception: there are thousands, so one is made
   ready when the pointer or the arrow keys reach it, not before (see
   "The packs' sounds" below).
3. **What is about to be asked for goes first.** The row under the pointer,
   the rows the pointer is heading for, the rows beside it while a list is
   gone through slowly, and the rows an arrow key is walking towards.

## What was measured

Headless Chromium 141 on a four-core cloud machine, the static build, timed
inside the page from the click to the row's play cell saying it sounds.

| | Before | Now |
| --- | --- | --- |
| Play on a factory sound, first time | 115 to 1838 ms | 8 to 18 ms once it is ready (median 12) |
| The same, the page opened again | 115 to 1838 ms again | 8 to 17 ms |
| Play on a preset | 184 to 665 ms | about 20 ms after the pointer rested on its row, or once it was kept |
| Play on a chain | 141 to 299 ms | 9 to 28 ms likewise |
| All 34 factory sounds ready, first visit | never (each on first use) | 13.5 s after audio starts |
| All 34 ready, later visits | never | 0.7 to 1.0 s after audio starts |
| All 100 factory sounds rendered and kept, first visit | | 39.5 s after audio starts (the 34 took 15.8 s the same hour) |
| Play on any of the 100, later visits | | 17 to 29 ms held in memory, 27 to 67 ms read back from the store |
| All 176 rendered and kept, first visit (the bank with its 76 loops that keep time, 2026-10-10, four cores) | | 31.6 s after audio starts; 0.2 s on the next visit |
| All 244 rendered and kept, first visit (the bank with its 68 bass sounds, 2026-10-10, four cores, a slower machine that hour) | | 86.5 and 92.9 s after audio starts, about 20 s of that the bass; 0.2 s on the next visit |
| All 325 rendered and kept, first visit (the bank with the 81 sounds of the house pack, 2026-10-11, four cores, a machine shared with other work) | | 67.7 and 68.0 s after audio starts, about 10 s of that the house pack (the 244 before it took 59.9 and 64.1 s in the build without it, the same hour), and 60.0 s in a third run later that day, 8 s of it the house pack; 0.3 to 0.4 s on the next visit |

What still waits: a click on a sound in the first seconds of the very first
visit, before the background reached it. It then takes what the render takes
(0.8 to 1.3 s for the heaviest pads on that machine), less whatever head
start the pointer gave it. That machine had three render lanes, one of them
for background work; a machine with eight cores or more has six and four.

Making the sounds ready costs the page's own thread next to nothing. From
audio start until all 34 are in, three runs had 0, 0 and 1 task over 50 ms
on a first visit (the one was 50 ms) and none on a later visit. Before the
look of a sound was worked out in the worker (see below) the same three
runs had 5, 3 and 2 such tasks on a first visit, 116 to 293 ms of them, and
up to 3 on a later one. A later visit has every sound back 0.7 to 1.0 s
after audio starts (it was 1.3 to 1.8 s).

The bank went from 34 sounds to 100 on 2026-10-03 (410 s of audio to
1,006 s), and the last two rows of the table are from then: the same build
and machine, timed by `first-visit.mjs` and `play-latency.mjs` in
`/mnt/project-files/ambient-live/more-samples/`. The first visit renders two
and a half times as much and takes two and a half times as long; what a
click waits for in that time is still one render. On a later visit every
sound is back from the store. Play on fourteen rows from the top of the
list to its end, with no pointer near them first, took 17 to 29 ms for the
eight among the first sixty, which were held in memory, and 27 to 67 ms for
the six after them, which were read back from the store (the two longest
were sounds made from other sounds). All 100 were listed under the kind their
recipe names, and each of the 47 new loops was laid across a 7 bar piece and
played round: no wrap stepped more than the sound steps by itself
(`wrap-steps.mjs`, `wrap-steps.txt`).

None of it was heard: no cloud machine has ears. Not run: Firefox, Safari,
the desktop app, a real Mac.

## The parts

| File | What it is |
| --- | --- |
| `audio/render-jobs.ts` | A render written down as data, with the key that tells its audio from any other |
| `audio/render-worker.ts`, `audio/render-pool.ts` | The workers that render jobs, and the fallback to the page's thread |
| `audio/render-store.ts` | Rendered audio kept in IndexedDB, with what a list row shows of it |
| `audio/sound-look.ts` | What is drawn of a sound (waveform, kind, length), worked out where it is rendered |
| `audio/render-stamp.ts` | What a kept render was made by: thrown away when that changes |
| `audio/warmer.ts` | Who goes first: `now`, `near` or `idle` |
| `audio/renders.ts` | A job's audio, read back or rendered, through the three above |
| `audio/sample-loader.ts` | A sound into the engine, asked for or predicted, within a memory budget |
| `pages/live/warm-intent.ts`, `use-warm-intent.ts` | The prediction: pointer, arrow keys, what is on screen |
| `pages/live/use-sample-loader.ts` | The page's loader, and the factory bank made ready at start |
| `audio/factory-sounds.ts` | The factory sounds as samples: the bank at once, the packs' once fetched |
| `audio/factory-packs.ts` | The packs' presets and the packs' chains: none until fetched, all of them after |
| `pages/live/warm-devices.ts` | Device modules compiled ahead |

(All under `app/frontend/`.)

## The page's own thread

A sound is rendered by a worker and read by that worker for what is drawn of
it: its waveform, its kind, its length (`describeAudio`). The look crosses
with the audio, is kept with it in the store, and goes into the engine with
it (`SampleStore.load(id, source, known)` in live-mix), so the page's thread
never reads a rendered sound end to end. A look belongs to the very audio it
was worked out from: it is held beside that object (`withLook`,
`knownLook`), and audio that was copied or changed has none and is read as
before.

Made and generated sounds go the same way: the tools that make them
(`create_sound`, `update_sound`, `generate_sound`, the Generate row) and the
key change that makes generated sounds again render through
`host.renderMade`, which is the page's workers. A made sound's render is
named by what the render reads of its recipe, so a sound renamed or filed
under another kind is not rendered again, and a sound just made is already
kept for the next visit.

A file (Library, Local) and a take are not rendered, so no worker has read
them. Reading one on the page takes about 10 ms for every million samples:
90 ms for a minute in stereo, 280 ms for five. From `READ_ELSEWHERE_FROM`
samples (about ten seconds in stereo) the loader has it read by a worker
instead (`Renders.read`, the reader handed to `LiveEngine.loadSample` and
`adoptSample`): the file is decoded first, copied a few milliseconds at a time
(`copyForReading`), the copy is given to the worker, and the engine takes
the audio in with the look that comes back. A shorter sound is read where it
is: the trip would cost more than it spares. So is one over
`READ_ELSEWHERE_UP_TO` samples (more than eight minutes in stereo), since a
second copy of it is too much memory, and so is everything where there are
no workers. A read that fails says nothing and the sound is read on the page
as before.

Measured with three files opened from a folder (20 s, 60 s and 300 s, stereo),
as the longest gap between two frames while they load: 133 to 183 ms for the
minute and 367 to 400 ms for the five before, 33 to 100 ms and 83 to 117 ms
now. What is left for the long one is the browser handing the decoded audio
to the page, which nothing here can move.

Play on a sound sends its audio to the core's audition voice, which holds
about 43 seconds (`AUDITION_MAX_FRAMES`). Only that much is sent now: Play on
a five minute file went through all of it on the page first, 87 to 127 ms a
click, and is 17 to 55 ms now.

## Making a row predictable

A row says what it would need with one attribute. The watcher is on the
document, so a new list needs no wiring of its own:

```tsx
import { warmTarget } from './warm-intent'

<ul data-warm-list="">
  <li data-warm={warmTarget('sample', sample.id)}>…</li>
</ul>
```

`data-warm-list` goes on the element that holds the rows: its rows are each
other's neighbours, and a row scrolled out of it is not on screen. For the
arrow keys the row the list is on must carry `data-picked`,
`aria-current="true"` or `aria-selected="true"`; where a list marks both a
cursor and what is loaded, `data-picked` (the cursor) is the one followed.

The kinds there are, and who prepares them (`pages/live/index.tsx`, at
`useWarmIntent`):

| `data-warm` | Prepared by |
| --- | --- |
| `sample:<sample id>` | `preloadSample(id, url, urgency)`: the sound is loaded into the engine (a pack's sound on `near` only) |
| `preset:<preset id>` | `factory.warmPreset`: the preview is rendered |
| `chain:<chain id>` | `factory.warmChain`: the preview is rendered |
| `device-preset:<device id>:<preset name>` | the same, for an instrument on one of its own presets |
| `device:<device id>` | `warmDevice`: the module is compiled |

A new kind is a new entry in that object. A handler is told `near` (about to
be asked for) or `idle` (on screen) and must return at once.

Code that knows better than the pointer can ask directly: `preloadSample(id,
url)` before a sound is needed (a drag that has begun, a session being
opened). `sampleInfo` holds the look of every factory sound (waveform, kind,
length) from the moment audio starts on any visit after the first, before
its audio is in memory.

## How urgent

| | When | Rule |
| --- | --- | --- |
| `now` | somebody clicked and waits | takes any free lane; the newest ask first |
| `near` | pointer on it or heading for it, a neighbour, an arrow key walking to it | never the last lane; the newest prediction first; at most eight wait |
| `idle` | on screen, or a factory sound at start | never the last two lanes; only while the machine is calm; oldest first |

A thing asked for twice is prepared once, at the higher urgency. Lanes are
render workers: one fewer than the machine's cores, six at most. Calm means
no dropout since the last look and the engine under 60 % of real time
(`CALM_LOAD`), read from the same figures as the CPU cell
(`docs/performance-meter.md`). Background work therefore never takes the
audio thread's time, and stops while a heavy session plays.

## The packs' sounds

Each pack of presets also has a hundred sounds, which are its presets played
(live-mix, `docs/factory.md`). They are listed in the Factory tab after the
bank's own sounds, with a Pack bar to narrow the list to one pack. What holds
for the bank does not scale to them, so they differ in four ways:

- **Their recipes are a script of their own.** `audio/factory-sounds.ts`
  knows the bank from the first line that runs and the packs' sounds once
  `loadSoundPacks()` has fetched them, which the page asks for when it is up
  and idle, beside the packs' presets. The script the page starts with does
  not carry them. A piece may name one before it has arrived (it is saved by
  sample id and `factory:` url like any factory sound): the loader waits for
  the packs before it takes a factory name for missing
  (`factorySoundKnown`), and loads nothing for a name that is no sound.
- **None is rendered at start.** Opening the app renders and keeps the
  bank's own sounds and nothing else, as before.
- **Being on screen is not a reason to render one.** The handler for
  `sample:` passes `idle` over for a pack's sound, so scrolling through
  2,600 rows renders nothing. `near` stands: the pointer on a row, the rows
  beside it while the list is gone through, the rows an arrow key walks
  towards. So does `now`: Play, the brush, a drop, Return, a piece that uses
  it. What is rendered is kept in the store like any other render, inside
  the same budgets.
- **Its render job brings its recipe.** A `sound` job names a sound of the
  bank by id, and the worker finds it in its own copy of the bank. A worker
  never fetches the packs, so the job for a pack's sound carries the recipe
  (`soundJob` in `audio/render-jobs.ts`), and its key is made from that
  recipe. The job and the key of a bank sound are what they were, so no
  render kept before there were packs goes by another name.

The list draws its first 200 rows, or the first 100 of what a search found
(a search is one list in place of the kinds, so every row of it is made
anew, and a letter typed is answered sooner with fewer), and the rest as the
view nears them (`staged-rows.tsx`, the numbers of the preset lists), and a
factory row is
drawn again only when what it shows has changed (`SteadyRow` in
`sample-browser.tsx`): with every row drawn, one row starting to play would
otherwise draw 2,600.

Focus mode's hand deals from the bank and the made sounds only, since a deal
should play at once; a pack's sound can be put in a slot by the agent.

## The packs' chains

A pack can also have effect chains in its own idea of sound, for any
channel. They are listed in the Chains list after the bank's, with a Pack
bar under Onto to narrow the list to the factory chains or to one pack. The
bar offers the packs that have chains (`CHAIN_PACKS`, the packs whose
`chains` is above 0) with how many each holds, and keeps its choice apart
from the Presets list's (`ambient-live.chain-pack`). They are handled as the
packs' presets are, which is less than the packs' sounds need:

- **They are a script of their own.** `audio/factory-packs.ts` has them once
  `loadPackChains()` has fetched them, which the page asks for when it is up
  and idle, beside the packs' presets and sounds. The script the page starts
  with does not carry them. From then on `chainById` (`audio/factory.ts`)
  finds a pack's chain as it finds one of the bank, and so does everything
  that goes by a chain's id: the list, the handler for `chain:` above, the
  agent's `list_patches` and `load_chain`, the Push's list of chains. Where
  no pack has chains nothing is fetched.
- **No piece waits for them.** Loading a chain writes its devices into the
  piece, each with its preset and settings, and nothing of the chain's id: a
  piece that was made with a pack's chain opens and plays before the packs'
  chains have arrived, or without them. Only a star and a place in Recent go
  by the id (`chain:<id>` in the browser's storage); they show on the row
  once it is listed.
- **A preview is rendered as any chain's is.** The handler for `chain:` makes
  no difference between a pack's chain and the bank's: `near` and `idle`
  both stand, as for the packs' presets, and what is rendered is kept. Its
  render job carries the chain itself (`{ kind: 'chain', patch }`), so a
  worker never fetches the packs.
- **A fetch that failed is said, and mended by a press.** The line under the
  Pack bar reads "Fetching the packs…", then offers a press to fetch again,
  and after a press that fetched nothing with the page online says to
  reload, since a browser does not ask twice for a script that failed. The
  factory chains are listed meanwhile. A tool call of the agent asks for the
  chains too until they are here (`agent/run.ts`).

The list is the Presets list's (`patch-browser.tsx`): it draws its first 200
rows and the rest as the view nears them, searches and counts all of them,
and draws a row again only when what it shows has changed.

## The instruments' own packs

Thirty instruments have a pack of their own: twenty-five of five hundred
presets, and the five bowed strings of 250 each, in ten directions of as many
each (`FactoryPack.instrument`, `count` and `directions`, and
`FactoryPreset.direction`). They stand in the Presets list's Pack bar on the
shelf of the instruments, and inside one of them the groups and the kinds over
the list are its directions in place of the bank's categories. They are
fetched with the packs' presets, in one chunk of 3.8 MB (about 0.95 MB
gzipped) that the script the page starts with does not carry.

Measured in headless Chromium on a four-core cloud machine, on the standalone
build, with 26,912 presets listed: the chunk had arrived 1.2 seconds in and
turning the tables into presets was one task of about 180 ms; the Presets list
opened in about 250 ms; a letter typed in its search took 60 to 190 ms with
every pack listed; the page's heap was 250 to 310 MB after ten seconds. One
preset of each of the twenty-five was loaded and two keys held there: each
sounded, and nothing was logged. Not tried: a phone, the Mac app, a Push, and
an ear.

The five packs of the bowed strings came on 27 December 2026, and with them the
list holds 28,423 presets. In headless Chromium on the standalone build, each of
the five was picked in the Pack bar and listed its 250 under their ten
directions, a search found one of its presets, and that preset was loaded and
sounded with two keys held. Nothing was logged. The times above were not taken
again.

## Variants of a factory sound

With Vary above 0 in any kind, a stroke of a factory sound plays a variant of
it (`pages/live/stroke-variants.ts`): the sound's recipe played once more on
another chord, at another speed, with another pattern or another touch
(live-mix, `docs/factory.md`). A variant is a sound like any other to the
loader and the store: a sample id of its own, a `factory:<sound>~<seed>~<amounts>`
url, a `sound` render job that brings its recipe, a key made from that recipe.

- **A stroke never waits for one.** The next variant of the brush's sound is
  rendered ahead, when the brush is picked and again each time a stroke takes
  the one that was ready. A stroke laid before the next is ready takes it
  all the same, its own next variant at the amounts Vary is at: it has the
  audio a moment later, as a stroke of a sound still being read does, and
  draws its sound's wave until then. In focus mode the same is done for
  every sound of the hand, since Scatter lays all five at once and Any takes
  them in turn: five made ready, not one. Outside focus mode the hand costs
  nothing until it is dealt or thrown (from Find, by a key or by an agent);
  from then on it is made ready there too, so only a first throw made
  outside focus mode has its variants' audio a moment after its strokes.
- **What is made ready follows the piece.** Which variant is next comes
  from the ones the strokes play. When those change by an undo, strokes
  removed or another piece opened, what was made ready is looked at again,
  so the next stroke takes what the piece as it stands would.
- **A ghost and a filled sketch have theirs too.** A stroke an agent
  proposes is given its variant when it is proposed and its audio is
  rendered then, so the ghost that is kept is the stroke that was offered
  and is heard at once; the ghosts count with the strokes when the next
  variant is chosen. A sketch filled with a factory sound (the hand's, in
  focus mode, or an agent's `fill_sketch`) waits for its variant as it
  waits for the sound to be read.
- **A piece holds a pool, not one for every stroke.** Eight of one sound at
  one setting of Vary and 48 in all; past that a new stroke shares the
  variant fewest strokes play.
- **Vary again gives a stroke that is there another one.** The V key, Vary again in
  the stroke's right-click menu and under Randomize (the first block
  of its sound's chain; on a small screen the cell beside Vary and on the selected
  stroke's row), and `vary_strokes`: the
  selected stroke, or with none selected the strokes the last gesture laid,
  take the next variant of their sound after the one they play
  (`variantAgain`), in one undo step. It looks up to 24 variants on for one
  whose notes are not the ones the stroke plays now, so a press is heard,
  and takes the next whatever it plays where the sound has no other notes
  near (a single note struck once). It never gives the one the stroke
  plays, nor one another stroke plays while the piece may hold more; in a
  full piece the stroke shares another of its sound's. With Vary at 0 in
  every kind it uses the amounts the stroke's own variant has, or the ones
  Vary opens at. The audio is rendered before the stroke changes, so a
  stroke that is sounding plays what it had until then: a press on a phrase
  is heard at once, on a long pad after the second or so its render takes.
  A line that passes says what the stroke plays now.
- **Nothing is rendered for a variant no stroke took** beyond the one made
  ready ahead for the brush (and for each sound of the hand in focus mode)
  and the ones of ghosts that wait, and none at all with every kind at 0.
- **A key change renders each variant in use once more**, as it does the
  sounds of the piece.
- **A saved piece names no variant as a sound.** While a piece is open a
  stroke's clip names its variant as the audio it plays, and the variant has
  a source. Saved, the clip names its sound, as every stroke of that sound
  does, and says which variant in its paint (`variant`, the variant's sample
  id in digits); the variant has no source, and is given one again when the
  piece is opened (`pages/live/saved-variants.ts`). So a build from before
  there were variants reads a piece it can play, export and save: it ignores
  the word, plays the sound as it is listed, and a stroke it rewrites comes
  back as one of the sound as listed. A variant's own source would be a
  recording to such a build (any sample id from the first take's on), one it
  cannot find. A piece with no variant is written as it always was.
- **A stroke with chords plays a variant for each.** Chords on a stroke
  (`docs/stroke-chords.md`) are the stroke's variant, or its sound, put on
  each chord by name: audio of its own for each, rendered before the stroke
  takes the chords, 32 of them in a piece at the most, and none of them
  written into a saved piece. The stroke draws the wave of the one that
  sounds on the pass its lane is on, and the next that plays other notes as
  a thin line behind it (`stroke-pass-marks.ts`); until that audio is read it
  draws the wave of the audio it starts on, and until that its sound's, and
  no line. A stroke kept on one pass (`docs/stroke-passes.md`) plays the
  one of them that pass is on, and the piece holds that one alone for it.

Vary opens at chords 40, speed 25, pattern 50 and touch 50 (`DEFAULT_VARY`).
It opened at 10, 10, 10 and 25 until 2026-10-07, which read on the recipes
of all 2,600 factory sounds came to almost nothing: the notes of a stroke
were the very notes of the sound as listed for 92 % of drone strokes, 86 %
of pad strokes, 92 % of texture strokes, 81 % of hits and 42 % of phrases,
and a phrase that did differ moved a note or two. At the amounts it opens at
now those are 65, 52, 68, 59 and 6 %; a held sound has less to vary than a
phrase, and its touch (taken up at another moment) is the rest. Amounts
somebody set are kept as they were.

Measured in the built page on a four-core cloud machine (`vary-strokes.mjs`
beside the shared notes): thirty strokes of three sounds drawn by hand, Vary
as it came then (chords 10, speed 10, pattern 10, touch 25), gave 24 variants,
81 MB in the render store (3.4 MB each for sounds of 6 to 16 s) and 32 MB
more held by the engine. From the press to the stroke standing on the field
took 12 to 21 ms at the median, as with Vary at 0. Twelve strokes laid by
`add_strokes` came back after 2.9 s, their audio rendered first. Opened
again, the piece had every stroke on the variant it had and rendered none
twice.

## Memory

A sound loaded on a prediction alone is held on trial: predictions together
may take 256 MB where the browser reports 8 GB or more, 128 MB at 4 GB, 64 MB
below, 192 MB where it does not say (`predictedBudgetBytes`). Past that the
prediction made longest ago is let go, never a sound that was asked for or
that the piece or the brush uses. A sound that was let go is read back from
the store when it is wanted. The 100 factory sounds are 338 MB decoded at
44.1 kHz (368 MB at 48 kHz), which is more than predictions may hold: where
the browser reports 8 GB, 61 of them are held (232 MB, in the RAM cell under
Sounds) and the other 39 are rendered and kept in the store only: the last
of the list, since the bank is made ready in its own order. The 34 the bank began with were 138 MB and all held.

The 76 loops that keep time (`docs/loops-in-time.md`) are short, 2 to 8
seconds, and bring the bank to 176 sounds and 453 MB decoded at 44.1 kHz.
What is held is the same 61 (232 MB): the loops are at the end of the list,
so on such a machine they are kept in the store and read back when used.

The 68 bass sounds (201 to 268: notes of 2 to 6 seconds, held tones of 6 to
16, lines of 4 to 16) are 475 seconds of audio and bring the bank to 244 sounds
and 613 MB decoded at 44.1 kHz. They stand in the list after the first
hundred, so what is held is still the same 61. On the first visit they are
rendered about as fast for their length as the rest: in the two runs of the
table's last row the 176 sounds around them took about 68 s and the bass
about 20 s, on a machine that took twice as long over everything as the one
the row above was measured on.

The 81 sounds of the house pack (401 to 502: grooves, layers and fills on
the Club Kit of 2 to 8 seconds, single hits and booms of 2 to 7, rises and
sweeps of 2 to 16, chord riffs and bass lines of 8) are 331 seconds of audio
and bring the bank to 325 sounds, 2,151 seconds and 724 MB decoded at
44.1 kHz, which is what the store held after a first visit. They stand at the end of
the list, so what is held is the same as before: 62 sounds, 237 MB, in the
runs of the table's last row, with the page's own memory (the heap the
browser reports) at 299 to 303 MB against 298 and 300 MB without them. On
the first visit they took 8 to 10 s of the 60 to 68, after the 244 before
them. A click on the first row of the list as soon as audio ran waited one
render with them and without: 476, 711 and 779 ms against 678 and 715 ms,
and on the next visit, read back from the store, 69, 75 and 87 ms against
89 and 271 ms.

The store keeps up to 1 GB of rendered audio (`RENDER_STORE_BUDGET_BYTES`)
and drops what was used longest ago.

## The key of the piece

Factory sounds are rendered in the key of the piece, so the key is part of a
factory sound's render (`transpose` on the job, the last part of its key in
the store). Every key is its own set of 325 renders, about 724 MB: the store
holds the key used last whole and about two fifths of the one before it (it
was two thirds with 244 sounds and 613 MB), and
going back to that one reads those sounds back and renders the rest again in
the background (with 176 sounds it held both whole). A loop that keeps time is also one render
for each tempo it has been played at; at 120 it has the key it would have
had without a tempo.

When the key changes, a factory sound the piece or the brush uses is
rendered again at once, by the workers, all of them side by side
(`use-generate.ts`), and swapped under its strokes. One that was only held
ready is let go and made ready again in the new key in the background
(`SampleLoader.keyMoved`). A sound whose render the key change overtook is
rendered again before it is taken in. Generated sounds follow the key
through their recipe, which is part of their render's key already.

## When a kept render is thrown away

Every key starts with `v<RENDER_VERSION>:<live-mix commit>:<sample rate>:`.
The commit is the one `package.json` pins, written in by the build
(`vite.live-mix-ref.ts`), so moving the pin renders everything again. A
recipe is part of its own key, so a changed factory sound, preset, chain or
made sound is a different render.

**Raise `RENDER_VERSION` in `audio/render-stamp.ts` when this app's side of
a render changes what comes out** and no recipe shows it: `audio/factory.ts`,
`audio/made-render.ts`, `audio/key-gain.ts`. Otherwise a browser that has the
old audio keeps playing it.

Nothing is kept where live-mix is a checkout linked in with `npm link` (it
changes under the same commit), or in tests.

## Where it cannot

- **No worker** (the script cannot be loaded, or the page may not make one):
  the first failure switches the pool to the page's own thread for good. The
  page then renders one thing at a time and nothing in the background: only
  what is asked for and what the pointer is on, as before, and what earlier
  visits kept is still read back.
- **No storage** (a frame that is refused IndexedDB, some private windows):
  nothing is kept, and each visit renders in the background again.
- **A touch screen** has no pointer to follow: the press is the first the
  page hears of it. The background work and the kept renders still apply.

Both fallbacks were run in Chromium: with the worker's file removed from the
build, and with `indexedDB` made to throw.

## Not done

- A take is read on the page's thread at the moment it is recorded or kept
  (`use-live-recording.ts`, `use-keep.ts`): its landing is timed against the
  loop, and a worker's answer would move it. Ten seconds of it cost about
  10 ms. Read back later (a saved session, the Takes tab) it goes through a
  worker like a file.
- Play on a file plays its first 43 seconds, which is all the audition voice
  holds.
- Generated sounds follow a key change one after the other, not side by
  side.
- Library and Local files are fetched and decoded on prediction, but their
  bytes are not kept between visits.
- A saved session's sounds are loaded when it opens, not before.
