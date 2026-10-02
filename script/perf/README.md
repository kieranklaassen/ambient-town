# Measuring the app's speed

`bench.mjs` plays one fixed, dense piece in the built app in headless Chromium and prints the figures as JSON, so two builds can be compared on one machine.

```sh
npm run standalone
npm run desktop:install        # once: Playwright comes from desktop/
node script/perf/bench.mjs
node script/perf/bench.mjs --nodes   # adds the audio thread's time by node type
```

`PLAYWRIGHT` names another package directory that has `playwright-core` or `@playwright/test`; `CHROMIUM` names the browser; `PERF_DIST` another build; `PERF_SECONDS` how long each part is watched (10).

## What it reads

| Figure | What it is |
| --- | --- |
| `ready_ms`, `audio_start_ms` | From asking for the page to the app answering, and from the first click to sound. |
| `open_transfer_kb`, `entry_script_kb` | What the page loads before it answers, and the size of its one script. |
| `play_audio_percent` | The share of real time the audio thread needs for the whole graph while the piece plays. At 100 the output drops out. |
| `play_audio_block_p99_us` | The slowest blocks. A block has 2,902 µs at 44.1 kHz; over that is a dropout. |
| `play_main_percent` | How busy the page's main thread is while the piece plays: script, layout and paint. |
| `play_react_commits_per_s` | How often React puts a render on the page. |
| `rest_*` | The same with the piece stopped and everything still loaded. |
| `engine_load_percent` | The engine's own figure (the header's CPU cell): the WASM devices alone. |

The audio thread's figure comes from Chromium's trace of each render block, so it has the browser's own nodes in it (sample playback, gains, filters, the rooms' convolvers). The header's CPU cell cannot see those (`docs/performance-meter.md`); on the piece here they are about three quarters of the audio thread's work.

## What it is not

Headless Chromium paints in software, and its audio thread has no real-time priority on a shared machine. The figures say whether one build is faster than another on the machine that ran both. They are not what a laptop reads: expect a laptop to be several times faster on every line.

A run is a run of the piece only when `strokes` is 32, `sounding` is 1 and `page_errors` is 0.

The piece is in `piece.mjs`. Change it and earlier figures no longer compare.
