# Measuring the app's speed

The scripts here open the built app in headless Chromium, play one fixed, dense piece in it and print figures, so two builds can be compared on one machine.

```sh
npm run standalone
npm run desktop:install        # once: Playwright comes from desktop/
node script/perf/bench.mjs
node script/perf/bench.mjs --nodes   # adds the audio thread's time by node type
node script/perf/modes.mjs           # each layout and each gesture
node script/perf/load.mjs            # opening the page, and its memory
node script/perf/profile.mjs         # the main thread's script time by function
```

| Script | What it is |
| --- | --- |
| `bench.mjs` | The piece playing and at rest: the audio thread, the main thread, React and the frames, and how long the page took to open. Prints one JSON object. |
| `modes.mjs` | The main thread and the frames in each way the app can be laid out and under each thing a hand does to it. Prints one JSON object with a set of figures for each. |
| `load.mjs` | The page opened from nothing several times, and what it holds in memory over one long visit. Prints one JSON object. |
| `profile.mjs` | Where the main thread's script time goes, function by function. Prints text. |
| `samples.mjs` | The Samples list with every pack in it: the wheel down it, to its end and back, and a search typed with every row drawn. Prints one JSON object. |
| `ask-again.mjs` | A sound asked for a second time while the render lanes are taken: how long until it is there, and how many sounds were there before it. Prints one JSON object. |
| `bare-frames.mjs` | A check, not a figure: no frame zoomed in is left without its ruler marks or a stroke undrawn. |
| `zoom-place.mjs` | A check: a zoom keeps the place it is made at. |
| `gestures.mjs` | The gestures: what `modes.mjs` watches and `profile.mjs` can do while it profiles. |
| `watch.mjs` | Watches a page for some seconds: Chromium's trace of it, React's commits and the frames. Also waits for the sounds to be ready and for the loop to come round. |
| `trace.mjs` | Reads the trace: the audio thread's blocks, the main thread's tasks and the work of each frame. |
| `rig.mjs` | Serves the build and opens it in the browser. |
| `piece.mjs` | The piece. |

The first eight are run. The others are what those are made of, and read nothing from the environment but what `rig.mjs` does.

## What they are told

| Variable | Read by | What it says |
| --- | --- | --- |
| `PERF_DIST` | all, through `rig.mjs` | The build to open. Without it, `standalone/dist`. |
| `PLAYWRIGHT` | all, through `rig.mjs` | A package directory that has `playwright-core` or `@playwright/test`. Without it, `desktop/`. |
| `CHROMIUM` | all, through `rig.mjs` | The browser. Without it, the newest `chromium-*` under `PLAYWRIGHT_BROWSERS_PATH` where that is set, and otherwise Playwright's own. |
| `PERF_SECONDS` | `bench.mjs` (10), `modes.mjs` (8), `profile.mjs` (8) | How long each part is watched. |
| `PERF_SETTLE_MS` | `bench.mjs` (12000) | How long the piece plays before it is first watched, and how long it has been stopped before it is watched at rest. |
| `PERF_BUFFER` | `bench.mjs` | The buffer the app asks its output for: `min`, which the app starts with, `256`, `512`, `1024` or `2048` (Settings, Audio). |
| `--nodes` | `bench.mjs` | An argument, not a variable: one more watch with an event for every node of every block, for `play_audio_by_node_type`. |
| `PERF_ONLY` | `modes.mjs` | The layouts and gestures to watch, by name, with commas between: `PERF_ONLY=mix,zoom_wheel,pinch`. Without it, all of them. |
| `PERF_DISPLAYS` | `modes.mjs` | The effects the `displays` part adds, by device id with commas between. Without it, `ambient-comp,parametric-eq,tremolo`. |
| `PERF_BARS` | `modes.mjs`, `profile.mjs` | A long piece: the same strokes at the start of this many bars, to 256. Without it, 16. |
| `PERF_REST` | `modes.mjs`, `profile.mjs` | `1` stops the piece first: everything loaded and nothing playing. |
| `PERF_SCALE` | `modes.mjs`, `profile.mjs` | Device pixels to a CSS pixel. `2` is a high-density screen, where the browser layers the page differently. Without it, 1. |
| `PERF_SHOTS` | `modes.mjs` | A folder that is there already, for a picture of each layout as it was watched. |
| `PERF_LOADS` | `load.mjs` (5) | How many times the page is opened from nothing. |
| `PERF_PLAY_SECONDS` | `load.mjs` (120) | How long the piece plays between the two readings of memory that the growth is taken from. |
| `PERF_GESTURE` | `profile.mjs` | One gesture of `gestures.mjs` to do while the profile is taken. |
| `PERF_LAYOUT` | `profile.mjs` | A JSON object for `set_layout` before the profile: `PERF_LAYOUT='{"focus":true}'`. |
| `PERF_TOP` | `profile.mjs` (45) | How many functions each list has. |

## What a watch reads

`watch.mjs` traces the page for the seconds it is given, or for as long as a gesture takes, and answers with these. `bench.mjs` prints them three times, as `first_…` (a first visit, while every factory sound is still being made ready in the background), `play_…` (once they are ready) and `rest_…` (the piece stopped and everything still loaded). `modes.mjs` prints them once for each layout and gesture, under its name.

| Figure | What it is |
| --- | --- |
| `audio_percent` | The share of real time the audio thread needs for the whole graph. At 100 the output drops out. |
| `audio_block_mean_us`, `audio_block_p99_us`, `audio_block_max_us` | What a block takes: the mean, the slowest in a hundred, the slowest. A block has 2,902 µs at 44.1 kHz; over that is a dropout. |
| `main_percent` | How busy the page's main thread is: the share of the watched time it was inside a task, whatever the task did. |
| `main_long_tasks`, `main_longest_task_ms` | How many tasks took more than 50 ms, and the longest. |
| `main_script_ms_per_s` | Milliseconds a second under the page's script: functions called, scripts evaluated, timers, frame callbacks and idle callbacks. |
| `main_layout_ms_per_s` | Milliseconds a second in style and layout. |
| `main_paint_ms_per_s` | Milliseconds a second in paint: pre-paint, paint and the making of layers. |
| `frame_work_mean_ms`, `frame_work_p50_ms`, `frame_work_p95_ms`, `frame_work_max_ms` | The main thread's work for one frame: the mean, the middle frame, the slowest in twenty, the slowest. See below. |
| `frames_over_8ms_percent`, `frames_over_16ms_percent` | The share of frames whose work was over 8.3 ms, which is all a frame has at 120 Hz, and over 16.7 ms, which is all it has at 60 Hz. |
| `react_commits_per_s` | How often React puts a render on the page. |
| `frames_per_s` | Frames a second, counted by a frame callback in the page. Headless Chromium draws 60 at most. |
| `frame_gap_p95_ms`, `frame_gap_worst_ms` | The time from one frame to the next: the slowest in twenty, and the slowest. |
| `frames_over_33ms` | How many frames came more than 33.4 ms after the one before: at least one frame of 60 Hz was missed. A count, not a share. |
| `zoom_steps_per_s`, `zoom_step_gap_p50_ms`, `zoom_step_gap_p95_ms` | Of the gestures that zoom only: how many frames a second painted the loop at another zoom than the frame before, and the time from one such frame to the next, the middle one and the slowest in twenty. See below. |

The three `main_…_ms_per_s` figures overlap. A timer is counted and so is the function it calls, and layout that script asks for in the middle of its work is under script and under layout both. Together they can come to more than the thread's whole time: compare each with itself in another build, and take `main_percent` for the whole.

### The work of a frame

The main thread makes a frame in one task: the frame callbacks, then style, layout and paint. Until the next frame it runs whatever else is asked of it: input, timers, messages. A frame's work here is how long the thread was inside a task from the start of one frame to the start of the next, so the frame's own task and all that came after it.

The starts are the trace's `BeginMainThreadFrame` events on the page's main thread (category `disabled-by-default-devtools.timeline.frame`), and the tasks its `ThreadControllerImpl::RunTask` events (category `toplevel`). A task that runs across a start is cut there. A trace taken without the first category is read by the start of each `AnimationFrame` span (category `devtools.timeline`) instead: there are as many, each a few milliseconds earlier. The time before the first start and after the last belongs to no whole frame and is left out.

What can be checked: all the frames' work together is all the thread's work, so `frame_work_mean_ms` times `frames_per_s` is about ten times `main_percent`.

A frame with 5 ms of work still waits for the next 60th of a second here, so `frames_per_s` cannot say whether a faster screen would be kept up with: `frames_over_8ms_percent` can. Where the thread is busy all the time, a frame's work is as long as its gap.

### The steps of a zoom

Under a wheel or two fingers the thread is busy all the time, and what it paints is of two kinds: a frame with the loop at a new zoom, which is the whole field laid out and painted again, and between two of those, frames that only move the playhead and the meters. `frames_per_s` counts both, and so does the work of a frame, whose middle value falls on the one kind or the other from run to run. A build that draws a zoom step in less time paints more steps and fewer of the frames between, and can read as fewer frames a second while the zoom runs better.

So the zoom is read by `zoom_steps_per_s` and the two `zoom_step_gap_…_ms`: the frame callback notes the zoom the pane carries (`data-zoom`, read off the element, which costs no layout) and counts the frames where it is not the last frame's. The gaps come in whole frames of this browser, 16.7 ms each.

## What bench.mjs reads

| Figure | What it is |
| --- | --- |
| `ready_ms`, `audio_start_ms` | From asking for the page to the app answering, and from the first click to sound. |
| `open_requests`, `open_transfer_kb`, `entry_script_kb` | How many files the page loads before it answers and what they weigh, and the size of its one script. |
| `sounds_ready_s` | How long the app took, after the first watch, to have every sound ready. |
| `play_audio_percent` | The share of real time the audio thread needs for the whole graph while the piece plays. At 100 the output drops out. |
| `play_audio_block_p99_us` | The slowest blocks. A block has 2,902 µs at 44.1 kHz; over that is a dropout. |
| `play_main_percent` | How busy the page's main thread is while the piece plays: script, layout and paint. |
| `play_react_commits_per_s` | How often React puts a render on the page. |
| `first_*`, `rest_*` | The same on a first visit, and with the piece stopped and everything still loaded. Every figure of a watch is there for each. |
| `first_main_by_event_ms_per_s`, `play_…`, `rest_…` | The twelve kinds of work the main thread spent most on, by the trace's name for each, in milliseconds a second. They overlap as the three above do. |
| `play_audio_by_node_type` | With `--nodes`: for each type of node, how many there are in a block, and the microseconds they take in a block and in a call, less what the nodes that feed them take. |
| `engine_load_percent` | The engine's own figure (the header's CPU cell): the WASM devices alone. |
| `devices` | How many devices the engine is running. |
| `output_buffer_frames`, `output_ms` | The buffer the output device gave for what was asked, and the delay from the app to the device as the browser reports it. |
| `dropouts` | What the output lost while the piece played, as the header's panel counts it; null where the browser does not count. |
| `sample_rate`, `piece` | The rate the audio runs at, and the piece that was played. |

The audio thread's figure comes from Chromium's trace of each render block, so it has the browser's own nodes in it (sample playback, gains, filters, the rooms' convolvers). The header's CPU cell cannot see those (`docs/performance-meter.md`); on the piece here they are about two thirds of the audio thread's work.

## What modes.mjs watches

One page with the piece playing (or stopped, with `PERF_REST=1`), each layout and then each gesture watched in turn, and a second page for the gestures made with fingers. Each gesture puts back what it changed.

| Layout | What is on the page |
| --- | --- |
| `mix` | The page as it opens: the mixer along the bottom (`stripView: 'mix'`). |
| `folded` | The bottom bar folded away (`barOpen: false`). |
| `chain` | The bottom bar on the device chain (`stripView: 'chain'`). |
| `perform` | The bottom bar on the perform deck (`stripView: 'perform'`). |
| `focus_hand`, `focus_perform` | Focus mode with the hand as its bar, and with the perform bar. |
| `focus_mixer` | Focus mode with the hand as its bar and the mixer shown. |
| `displays` | The device chain again, with the effects of `PERF_DISPLAYS` added to the instrument and the bar scrolled along to them: each has a display that draws on every frame while the piece plays. Read it against `chain`. `displays_in_sight` is how many displays are in the window; the effects are taken off again after. |

| Gesture | What the hand does |
| --- | --- |
| `paint` | Paints strokes of a sound across the field, one under the other, and undoes them after. `strokes_painted` is how many it made. |
| `sketch` | The same drags with the Sketch tool. |
| `hover` | Moves the pointer over the field and the mixer. |
| `number_drag` | Drags Length up and down: the number moves under the hand, and Esc puts it back before the hand lets go. |
| `zoom_wheel` | Ctrl and the wheel over the field: 45 steps in, then 45 out, sixty a second by the clock. In the piece of 16 bars that is from 1 to about its limit of 16 and back, every second and a half. |
| `pinch` | Two fingers on the open field, spread and closed without lifting: in to 16 and back out every second and a half. See below. |
| `zoom_cells` | Presses + four times and − four times, a press every 400 ms. |
| `scroll` | Zoomed in to 8 with Follow off, the wheel moves along the loop and back. |
| `follow` | Zoomed in to 8 with Follow on, nothing is touched: the loop runs past under the playhead. |
| `mixer_key` | Presses M about twice a second: the mixer shown and put away. |

The wheel (`zoom_wheel`, `scroll`) and the fingers (`pinch`) move by the clock, sixty steps a second, whether or not the page has answered the step before: two builds are given the same turns in the same time, and a page that is slow hears of several at its next frame.

### The pinch

A pinch needs a screen that is touched, so `pinch` has a page of its own: `modes.mjs` opens a second one for touch (`open({ touch: true })` in `rig.mjs`) once the first is done, with the same piece on it, the same length and the same play or rest. The app puts a touched screen in focus mode until it is told otherwise; the rig tells it, so the page is laid out as the first one is. It is still a touched screen to the app's styles (a coarse pointer, nothing that hovers), so `pinch` beside `zoom_wheel` is not the same page under another hand. Compare `pinch` with `pinch`.

The fingers are real touch input, sent to the browser as two touch points, and the app hears them as two pointers of type touch. They land together on a place with no stroke under them, 48 px apart, and spread to sixteen times that where the field has the room, the right one three times as far as the left. Where they are is by the clock, as a hand's are, and the browser is told sixty times a second whether or not the page has answered, as a screen tells it: a slow page hears of the newest place at each of its frames, and the zoom still covers the same ground in the same time. Because the place between them moves, the view is theirs after the first moves and following waits, as it does under any pinch not made exactly on the spot; following is set on again after.

`profile.mjs` opens its page for touch when `PERF_GESTURE` is `pinch`.

### What a run must show

A run is a run of the piece only when `strokes` is 32, `sounding` is 1 and `page_errors` is 0. With `PERF_REST=1`, `sounding` is 0. `modes.mjs` also prints `bpm` (120) and `bars` (16, or what `PERF_BARS` said). Where it opened a second page for the pinch, `strokes`, `bpm`, `sounding`, `bars`, `page_errors` and `errors` are the first page's and `touch_strokes` to `touch_errors` the second's: both must show it.

## What load.mjs reads

The page is opened `PERF_LOADS` times, each time in a new browser with nothing cached, and the middle one of each figure is printed. Then one long visit for the memory.

| Figure | What it is |
| --- | --- |
| `ready_ms`, `audio_start_ms` | From asking for the page to the app answering, and from the first click to sound, by the script's clock. `ready_ms_runs` has every open. |
| `first_paint_ms`, `dom_ready_ms`, `answers_ms` | By the page's own clock, from when it was asked for: the first thing painted, the document read and its scripts run, and the app answering. |
| `script_ms`, `layout_ms`, `main_busy_ms` | What the main thread did in that time, as the browser counts it: in script, in style and layout, and in any task at all, which is those two and the rest (reading the page, paint, collecting). The count is asked for before the page is, so it has the whole load in it. `main_busy_ms` is less than `answers_ms` by what the thread spent waiting. |
| `open_requests`, `open_kb`, `open_gzip_kb` | The files the page asked for before it answered, as they are on disk and as a server would gzip them. |
| `open_script_kb`, `open_script_gzip_kb`, `open_wasm_kb` | The scripts among them, and the WASM. |
| `memory` | Four readings, each after a collection: `audio_on` (the app has answered and audio runs), `playing` (the piece plays and every sound is ready), `playing_later` (`PERF_PLAY_SECONDS` on) and `stopped` (12 s after the piece is stopped). |
| `heap_mb`, `dom_nodes`, `listeners` | In each reading: the script's heap, the nodes in the document and the event listeners. |
| `renderer_mb`, `browser_mb` | What the page's process holds, and all the browser's processes together, from `/proc`; null where there is none. |
| `sounds_mb`, `devices_mb`, `sounds_held` | What the app itself says it holds: sounds in memory, the devices, and how many sounds. |
| `heap_growth_mb_per_min`, `renderer_growth_mb_per_min` | The growth from `playing` to `playing_later`, by the minute. A leak shows here. |
| `loads`, `page_errors` | How many opens the middle was taken of, and the errors of the long visit. |

## What profile.mjs prints

Two lists of the main thread's functions over `PERF_SECONDS`, each in milliseconds a second: `self`, the time in the function's own lines, and `with what it calls`. The names are the source's only in a build that is not minified:

```sh
npx vite build -c vite.standalone.config.ts --minify false --outDir /tmp/dist-named
PERF_DIST=/tmp/dist-named PERF_GESTURE=zoom_wheel node script/perf/profile.mjs
```

## What samples.mjs reads

The Samples list holds every pack's sounds, 2,000 of them, and is not a window onto its rows: it opens with the first 200 and draws more as the view nears them, so at its end every row is in the page. On a new piece, stopped, once the sounds are ready:

| Key | What it is |
| --- | --- |
| `as_opened` | The rows and the elements in the list as it opens. |
| `wheel_down` | The wheel down the list, 40 px a step and sixty a second, for `PERF_SECONDS` (5): the frames and the page's thread while rows are drawn ahead of it, and how many rows there are after. |
| `to_the_end` | The wheel to the end of the list, a pane at a time: how many steps and how long, and the rows and elements then. |
| `wheel_up_every_row_drawn` | The wheel back up with every row in the page. |
| `at_rest_every_row_drawn` | The page left alone with every row in it: what a long list costs when nothing is done to it. |
| `search_drone`, `search_pad` | A word typed a letter every 200 ms with every row drawn, and taken out again: for each letter, the browser's own count of the time from the key to the paint that shows it, to 8 ms. The first letter takes the most away. |

Here the wheel reads 60 frames a second going down and with every row drawn, none of them over 33 ms, and a letter 24 to 130 ms.

## bare-frames.mjs

Not a figure but a check on what the speed work leaves out: zoomed in, only the strokes and the ruler marks near the pane are made. It jumps to markers while playing, sets the scroll far away and lets the loop come round, reads the page on every frame just before it is painted, and ends with an error if a frame had no mark on the ruler in the pane or a stroke standing there undrawn.

```sh
PERF_DIST=<build> node script/perf/bare-frames.mjs
```

## What ask-again.mjs reads

A row of the Samples list pressed a second time because its sound has not come. Three sounds of the packs are asked for and take the three render lanes (a machine of four cores); a fourth is asked for and waits; a fifth is asked for, which makes the fourth a prediction (`warmer.ts`: what was asked for before is no longer what is waited for); the pointer goes down six rows of the list, each a newer prediction than the fourth. Then the fourth is asked for again. `there_ms_after_it_was_asked_again` is the figure, and `sounds_there_before_it` says what went ahead: three had the lanes, so four or so is the fewest.

```sh
PERF_DIST=<build> node script/perf/ask-again.mjs
```

The asks are the agent's `audition_sound`, which waits for its sound as a press of the row does; the predictions are the pointer's own. Every run is a new browser, so nothing is kept from an earlier one and every sound is rendered. The three renders that hold the lanes take about a second on this machine and the second ask comes some 300 ms in; on a machine where they are over before that, `there_before_it_was_asked_again` is true and the run is no figure.

The loader remembered how badly it had asked for a sound and raised nothing for an ask no more urgent than that, so a sound asked for again stayed the prediction a newer ask had made it, behind every newer one: 3.0 to 3.3 s and twelve sounds ahead of it over five runs, where it is 0.9 to 1.2 s and four once the second ask raises it. Raised, it is an ask again where it stood among the asks: ahead of everything predicted since, behind an ask made after it. The page asks for every sound of a piece again as each one lands, and that must not go ahead of a row pressed since.

## zoom-place.mjs

Another check, on what a faster zoom must still do: keep the place it is made at. Ctrl and the wheel keep what is under the pointer there; two fingers keep what was between them between them. On a piece of 128 s, stopped, it turns the wheel in from the whole loop to the most zoom with the pointer at three places in the pane (a step a frame, then sixty steps a second whether or not the page has answered), once more with the pointer moved to another place halfway, and spreads two fingers on a spot and while both move along. On every frame it looks up where the place has gone, and ends with an error if that was ever more than `PERF_PLACE_PX` (2) from where it should be.

```sh
PERF_DIST=<build> node script/perf/zoom-place.mjs
PERF_SCALE=2 PERF_DIST=<build> node script/perf/zoom-place.mjs   # a screen of two pixels to the point scrolls by halves
```

The scroll is whole pixels, so a place read back from it is up to half a pixel out, and a zoom makes that as many times more: sixty-six wheel steps that each read the place anew ended 42 to 69 px off it. The timeline keeps the place a step held and the next step uses it. The check knows its place the same way: read off the page once, at a zoom of 1 with nothing scrolled, and counted on from there when the pointer moves.

A zoom out is not held to it: the loop's start or end comes to the edge of the pane, and the place cannot stay.

Last it spreads two fingers on a spot while the piece plays and the view follows it, 40 px further apart a move. That is a zoom about the playhead, as under the wheel: the playhead must be in the pane on every frame and following still on. Each finger tells of its own move, one after the other; read after the first alone, the two were a hand that had moved along, and following waited. The timeline reads them once a frame.

Then the same with a stroke under each finger. The first to land takes hold of the stroke, which makes following wait as any edit does while the piece plays; the second, landing with it, makes the two a pinch and the stroke is let go as it was. Following is as it was too: taken back with the press that made it wait.

## What it is not

Headless Chromium paints in software, and its audio thread has no real-time priority on a shared machine. The figures say whether one build is faster than another on the machine that ran both. They are not what a laptop reads: expect a laptop to be several times faster on every line.

Everything here is timed by the clock, so anything else the machine is doing is in the figures. Run one script at a time, on a machine that is doing nothing else, and take a figure seriously when a second run agrees with it.

The piece is in `piece.mjs`. Change it and earlier figures no longer compare.
