# Performance, the night of 26 November 2026

A measured run of about twelve hours over the app, its engine and the three
repositories beside them. The rule for keeping a change: it measures faster,
nothing a person sees changes, and nothing a person hears changes.

Everything here was measured in headless Chromium in a container with four
shared cores. That browser paints in software, and its audio thread has no
real-time priority. The figures compare two builds on one machine. They are
not what a laptop reads, nobody listened to anything, and nothing was tried on
a Mac.

## The result

The build before the night (`44050ac`, engine `78db7d6`) against the build
after it (`c9f4947`, engine `7b62f92`), run in turns on a quiet machine with
`script/perf`. Where a cell has two figures they are two runs.
The piece is the dense one of `piece.mjs`: 32 strokes, 20 devices.

| What | Before | After |
| --- | --- | --- |
| Playing: main thread busy | 67.6, 72.6 % | 51.3, 45.1 % |
| Playing: audio thread busy | 95.2, 95.4 % | 54.4, 53.8 % |
| Playing: mean of an audio block | 3,327, 3,460 µs | 1,581, 1,570 µs |
| Playing: 99th of 100 audio blocks | 5,800, 5,138 µs | 3,446, 3,424 µs |
| Playing: frames a second | 51.5, 48.2 | 59.5, 59.8 |
| Playing: frames longer than 33 ms | 9, 29 | 0, 0 |
| Dropouts counted in the whole run | 37,080, 36,845 | 507, 360 |
| First visit: factory sounds ready after | 60, 54 s | 20, 20 s |
| First visit: mean of an audio block | 3,312, 3,615 µs | 1,642, 1,616 µs |
| At rest: main thread busy | 40.2, 41.3 % | 16.5, 15.3 % |
| At rest: layout and style a second | 217, 219 ms | 15.6, 13.7 ms |
| At rest: audio thread busy | 19.0, 19.4 % | 21.0, 20.7 %, and 16.4 % once mended (below) |
| Open: ready | 1,056 ms | 884 ms (medians of 5 cold opens) |
| Open: answers | 1,084 ms | 1,044 ms |
| Open: script time | 462 ms | 350 ms |
| Open: script, gzip | 4,431 kB | 4,438 kB |
| Memory: page's heap with audio on | 48.5 MB | 48.5 MB |
| Memory: renderer while playing | 1,209 MB | 847 MB (one run each) |

The audio thread at rest rose, and the cause was found after these runs: a
room that had rung out was taken from the graph, and the browser went on
calling it. The engine's worklets took 246 µs a block at rest before the night,
303 µs with that fault, and 228 µs once it was mended (one run each, with the
browser's own tracing on, which adds to each call). The whole bench again, the
build before against the last one (`f35d9c5`, engine `90d6456`), one run each:
at rest the audio thread 18.2 to 16.4 %, playing 95.5 to 52.4 %, dropouts
36,799 to 351, no error on the page.

The script did not get smaller, and the heap is what it was. Both were targets
and neither moved.

### By layout and gesture

One run of each build, in turns, while the piece plays. Main thread busy, and
frames a second.

| What | Before | After |
| --- | --- | --- |
| Mix | 66.8 %, 51.2 | 50.8 %, 59.7 |
| Mixer folded | 52.3 %, 55.5 | 38.7 %, 59.9 |
| A chain open | 67.8 %, 50.9 | 62.4 %, 59.3 |
| Perform | 50.7 %, 55.2 | 26.4 %, 59.7 |
| Focus, with the mixer | 44.3 %, 59.3 | 22.6 %, 60.0 |
| Eight plate displays | 59.1 %, 58.3 | 43.9 %, 59.8 |
| Painting strokes | 74.7 %, 47.1 | 27.4 %, 57.0 |
| Sketching | 54.6 %, 55.7 | 23.4 %, 59.9 |
| The pointer over the field | 80.7 %, 41.2 | 46.1 %, 59.2 |
| Dragging a number | 63.7 %, 54.0 | 40.4 %, 59.0 |
| Follow, zoomed in | 56.0 %, 35.3 | 41.9 %, 53.5 |
| The mixer key | 74.4 %, 39.0 | 48.3 %, 52.6 |
| Zoom by the wheel, steps a second | 6.9 | 10.8 |
| Zoom by two fingers, steps a second | 5.7 | 11.0 |
| Scrolling, zoomed in | 88.5 %, 39.0 | 91.2 %, 41.4 |

Scrolling and zooming are bound by drawing in software here, so what a real
graphics card makes of them is not known. The zoom cells of that run are left
out: the build before still worked off the wheel of the part before, which
made it look as if the cells did more steps. Alone, both builds take the same
steps, with 24 long tasks before and 1 after.

## What was kept, and what it did

Where a forecast was written down it is the one in the run's log. Most were
measured first and forecast not at all. The figures are of the change alone,
at the time it was made, and do not add up.

**The page**

- A box added anywhere had the browser look at the whole page, because of
  `:has()` on the shell: 22 ms a box, now 0.1 to 0.6. Layout and style at rest
  fell from 207 to 18 ms a second.
- The Keep ghost of the oldest section was taken down and put up 14 times a
  second at rest. It stays.
- The playhead, the meters and the holds are moved by paused animations of
  the browser and not by new styles: rendering while playing 420 to 290 ms a
  second. Held to the old picture: the playhead is the same, and a meter's
  fill differs by at most 16 levels in three pixels at its edge.
- A zoom step renders the field and the zoom's cells, not the page: 63 to
  52 ms of script.
- A hover, a painted stroke and a move of the pointer draw what changed: the
  page rendered 7.8 times a second under a pointer, now 0.4.
- The list of sounds asks whether a sound has a way, not for every way:
  130 to 43 ms on a cold start.
- A patch is read in 11 ms, was 32.5.
- A keep buffer with nothing in its window is not looked through.

**The engine's audio**

- The rooms of the sounds are convolved in the engine's own kernel: the audio
  thread 95 to 71 % by itself, and the sounds ready after 28 s, was 81.
- The felt piano runs its strings four at a time: 252 to 79 µs a block.
- Devices die away without slowing down. WebAssembly does not flush the
  smallest numbers to zero, so a level that only multiplies itself down stays
  slow for seconds. The felt piano after its last note took 750 µs a block,
  now 30.
- The delay network reverb 34 to 19, the spectral drifter 48 to 20, the bloom
  reverb 72 to 30, the tine piano 56 to 30, the prepared piano 50 to 31, the
  modal bells 43.5 to 23, the drone 60 to 42, the binaural device 30 to 17.
  Fifteen spectral devices cost 12 to 38 % less, and fourteen with the shared
  oversampler 5 to 23 % less.
- A room that has rung out is not called any more (above).

**Measuring and rendering**

- A stretch of sound is measured in 300 ms of processor time, was 753, and a
  stretch of silence in 21 to 75 ms, was 478 to 671. The figures are the same
  to the last bit.
- A meter is read in 3.5 µs, was 23.

**instant_record**

- The metadata of a sync is written in one conditional statement and not read
  first: creating 3,317 to 2,411 µs of processor time, updating 3,598 to 2,788.

**Tests**

- The engine's slowest test file, 875 s that everything waited for, is ten
  files that run side by side. No test was changed.

## How far it can be trusted

- The tables are two pairs, one pair or five opens as each says. The large
  differences are many times the spread between two runs of one build. The
  small ones (answers, the plate displays, scrolling) are not certain.
- Nothing was held out: the piece the changes were chosen on is the piece the
  figures are of.
- The sound: every rebuilt device was compared with the one before, about
  17 million samples each over its own ranges of settings. None of the devices
  built with vector instructions differs. In the change that keeps devices
  quick as they die away, one sample of the felt piano differs by 3e-14, and
  Thesis by 4e-31. The factory sounds render to the same hash as before the
  night. The rooms in the engine's kernel are the same convolution in other
  arithmetic, to float noise, not to the bit.
- Checks on the engine: `pnpm check` exited 0 at `7b62f92` and at `90d6456`,
  24,710 tests in 603 files. On the app, on a fresh install at `f35d9c5`:
  types, `npm test` with 13,498 tests in 555 files, and `npm run standalone`,
  each exiting 0. At `2ee311c`, since when no Ruby changed: `bin/rubocop`, and
  `bin/rails test` with the one error of `ScreensControllerTest` that main had
  before.
- The desktop tests were not run. No file of `desktop/` changed. The plug-in
  host was not built again at the new pin (`npm run desktop:host`): a Mac build
  has to.

## What was tried and dropped

Tool bars lit by background size, plate displays drawn first in the frame,
tables as JSON, the bowed string's state in locals, drawing fewer panes while
zooming, faster actions of the Rails server (none was slow), the imprint with
vector instructions (one unit in the last place off), and the large modulated
reverb four at a time (25.5 to 26.8 µs: the same sound and no gain).

## What is left

- **Auto Mix on this engine** was tried and not merged. Types, style, the
  Rails tests and the build pass. Eight of 2,109 front-end tests fail, because
  the newer engine also brings two effects, Silent Keys and Buzzing Bridge,
  into its lists. That is a change on the page, so it is the owner's to want.
  What it would gain is the measuring.
- **Scroll and zoom** are layout and drawing now. Worth a look on a real
  graphics card before more is done.
- **205 gains a block** take more, while playing, than every other node but the
  worklets together (with the browser's tracing on). Fewer of them means
  another shape of the channel strip.
- **A bypassed effect** goes on working, by design. Letting one rest after a
  while would save its whole cost, and it would come back with an older tail.
- **The audio clock at rest** could be suspended. What that does to the first
  note is the owner's to choose.
- kkfonie's plug-ins were read and not measured, and nothing there was changed.

## The review after it

All of the night's changes were reviewed the same evening, and these faults of
the night were found and mended (engine `b74265a`).

- **The rooms' memory was never had again across lengths.** A room given back
  left its ground only to a room of the very same length. Trying the vibes and
  their amounts in a piece of twenty sounds would have filled the 1 GB after
  about fourteen changes (worked out, not seen), and then a room threw inside
  the scheduler and the playing stopped. Ground is reused now, and a full
  memory leaves a room to the browser's own node.
- **A Keep aimed at one section could keep another**: with three sections
  drawn, the moment the oldest rolled out of the window its box became the
  next section's. A box is one section's for as long as it stands.
- Audio copied from a render in a frame kept that frame alive. Auto Mix renders
  that way, on an older engine.
- Smaller: shared rooms made an impulse before anything was sent to one, the
  memory was grown about ten times for each room, and the manifests and docs
  of some devices did not say what had changed.

Forty-one devices are built with vector instructions, and the native tests
build the plain loops beside them. `scripts/vector-sound.mjs` in the engine
compares the two: the same to the last bit over 6.9 million samples each. All
166 compiled files were built again and are the committed ones, byte for byte.

In Chromium, 24 changes of vibe while the piece plays leave the rooms' memory
at 233 MB, where it stands still, and no error on the page; the engine before
took 381 MB for the same. `pnpm check` exited 0 at `b74265a` with 24,718 tests.
The app's types, its 13,505 tests and `npm run standalone` passed on a fresh
install with it. No Ruby changed, so the Rails checks were not run again.

## The run

About twelve hours from 06:15Z, stopped by its own limit. Thirty-one
experiments: 24 kept, 6 dropped, 1 left to the owner. No model was asked to
judge anything and nothing was spent on one. The log is
`ce-optimize/performance-overnight-2026-11-26/experiment-log.yaml` in the
project's shared folder.
