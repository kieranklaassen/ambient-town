# CPU and memory

The status bar has a **CPU** cell, right of the **Key Map** and **MIDI Map** switches: a short scale and the load as a figure, both quiet until the load is high. A click opens a panel: the load with its bar, what helps while the sound is short of time, what each device takes, and the memory. In the menu of a small screen the cell is wider and shows the memory too, as **RAM**. In a window under 960 px of a piece read by BPM the cell and the switches left of it are in the top bar, behind **More** (`docs/bpm-mode.md`). What the cell can show depends on where the app runs, because a browser tells a page very little about the machine. Every figure is either measured or shown as missing; none is estimated.

## What "CPU" means here

The figure is the audio engine's load, not the computer's: the share of real time the engine needs to make the sound. At 100 % it has no time left and the output drops out. A machine with eight idle cores can still drop out, because the audio runs on one thread.

The engine's instruments and effects are WASM devices in audio worklets. Each marks, in memory it shares with a worker, when it is at work; the worker looks at that mark a few hundred times a second, at random moments, and the share of looks that find a device at work is the share of time it takes (live-mix, `src/core/load.ts`). The cell shows the mean of the last three seconds, the panel also the busiest second of the last ten, and each kind of device's part.

Not in the figure: the browser's own audio nodes (sample playback of the strokes, gains, filters, the room on the master). No page can time those. A session of many strokes and few effects reads lower than it costs.

A hosted plug-in's own work happens in the plug-in host's process, not on the engine's audio thread. Its row under Devices is the bridge to it; what the plug-in costs is the **Plug-in host** row under Processor.

## Which figure is real where

| | Desktop app | Signed-in app (Rails) | Static build (GitHub Pages) | Try-it page (in a frame) |
| --- | --- | --- | --- | --- |
| Engine load, total and by device | measured | measured | not available | not available |
| What CPU shows instead | | | the computer's pressure, four steps | `n/a` |
| Dropouts | counted | counted in a current Chrome or Edge | counted in a current Chrome or Edge | counted in a current Chrome or Edge |
| Memory in the cell | the system's figure for the app and its plug-in host | what the page can count | what the page can count | what the page can count |
| The app's processor use | measured, per process | not available | not available | not available |
| The computer's memory and processor | measured | not available | not available | not available |

Why:

- **Engine load** needs shared memory, which a page has only when it is cross-origin isolated. The desktop app and the Rails app send those headers (`desktop/main.mjs`, `config/initializers/cross_origin_isolation.rb`); a static host such as GitHub Pages cannot.
- **Pressure** is the browser's Compute Pressure reading of the whole computer's processor: `low`, `fair`, `high` or `full`. It is not the engine's load, and the cell's tooltip and the panel's entry in the info view say so. A page in a frame on another site may not ask for it, so the try-it page shows `n/a`. Chromium only.
- **Dropouts** are the browser's own count of the moments the output ran dry (`AudioContext.playbackStats`). The desktop app's Chromium (152) has it, and so does a Chrome or Edge of that age; Chromium 141 did not, and Firefox and Safari do not. Where it is missing the panel says `not counted`. The cell turns red for three seconds when one happens.
- **Memory**: a tab cannot see its own size. It counts what it holds: decoded sounds, the devices' memory (each WASM device has a fixed block, 4 to 32 MB), and the script heap where the browser tells (Chromium). Chromium's heap figure takes in the decoded sounds as well, so they are taken out of it and a sound is counted once. What it cannot count: the browser's own share, decoded audio the page no longer references, the picture. The desktop app asks the system for the real size of every process of the app, and of the plug-in host.

## Reading it

- The cell's bar is the load; it turns amber from 50 % and red from 80 %. Removing or bypassing the devices at the top of the panel's list is what brings it down, and the panel says so while the bar is amber or red. Where the output ran dry with time to spare it names the larger Buffer instead.
- Where a page can only be told how busy the computer is, the bar is cut in four, one part for each step the browser knows.
- Load counts devices that run, whether or not they are heard. A removed effect stops costing time once it is gone.
- In the status bar, and behind More of the top bar, it is as wide whatever it says, and does not give way. In the menu of a small screen, where it shows CPU and RAM, the RAM half goes first where the row is too narrow, then the cell.

## For an agent

`get_performance` returns the same figures, with `null` where the page cannot measure and `notes` saying why.

## What has been checked, and what has not

- The load figure was checked against a known load in headless Chromium: the same device modules run in a worker at the audio thread's pace, timed with the worker's clock, agree with the sampled figure (live-mix `browser-tests/specs/engine-load.spec.ts`).
- The desktop figures were read in the real Electron shell on Linux, and its test asks for them with the plug-in host running (`desktop/test/desktop.test.mjs`, `desktop/test/usage.test.mjs`).
- Not checked: a Mac (the plug-in host's process is read with `ps` there, tested only on its output format), Windows (the host's process is not read there), a session heavy enough to drop out on real hardware, and Firefox or Safari (no pressure, no heap figure; the load needs the isolated pages there too).
