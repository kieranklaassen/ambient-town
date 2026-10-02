# Ambient Live, the desktop app

The instrument in its own window, with VST3 and Audio Unit plug-ins in the
device chains. A browser tab cannot load a plug-in, so this is the only place
they work; the web version and the standalone page keep the built-in devices.

It is two programs. An Electron window shows the same page as
`npm run standalone` builds. Beside it runs the plug-in host from
`@kieranklaassen/live-mix` (`native/host` there, a JUCE 9 program), which
scans the plug-ins on the machine, loads them and opens their own windows.
The page streams audio to the host and back; `docs/native.md` in live-mix
explains how.

## Build and run

You need Node 22, CMake and a C++ compiler: on a Mac that is Xcode's command
line tools (`xcode-select --install`) and `brew install cmake ninja`. On
Linux, the packages are listed in live-mix's `native/host/README.md`.

From the repository root:

```bash
npm ci                    # the page's dependencies, live-mix among them
npm run desktop:install   # Electron, into desktop/node_modules
npm run desktop:host      # the plug-in host, into desktop/build/host
npm run desktop           # build the page and open the app
```

`desktop:host` fetches JUCE 9.0.2 the first time (or uses `~/JUCE` when it is
that version) and compiles for a few minutes. It only needs running again
when the live-mix version in `package.json` changes.

## Using plug-ins

1. The device strip at the bottom has a **Plug-ins** tab: the host's state,
   what it found, and **Scan**. The first launch scans by itself; **Rescan
   all** looks again at plug-ins that failed before.
2. Audio starts with the app. Open **Master**, **Sound** or **Input** and
   choose a plug-in under **Plug-ins** in **Add effect…**. Plug-in instruments are in
   the instrument list on **Instrument**.
3. A plug-in shows its first parameters as knobs. **Edit** opens the
   plug-in's own window; what you change there shows on the knobs and can be
   undone.
4. **Export** renders through the same plug-ins.

**Buffer** on the Plug-ins tab is how much sound is held between the page and
the host. Auto follows the audio device; raise it if a plug-in crackles. It
adds that much latency to the channel the plug-in is on, and takes effect for
plug-ins added afterwards.

## Ableton Push

The app gives the page MIDI with sysex and the USB device of an Ableton Push
2 or 3, so a Push works here with its display: **Connect Push** and then
**Connect screen** in the Push block of the Keys channel. There is no USB
chooser as in a browser; the Push that is plugged in is taken, and no other
USB device is handed to the page. Quit Ableton Live first. `docs/push.md`
has what every control does.

## An agent from outside

The app runs the outside-agent bridge, so Claude Code or Codex in a terminal
can use the app's tools while it is open. **Settings**, **Outside agent** has
the line to run once for each (`claude mcp add …`, `codex mcp add …`) and
names the agents that are connected; **Off** shuts them out. What an agent
proposes shows on the field as ghost strokes: paint over one to keep it,
erase it to drop it. `docs/outside-agent.md` has the rest.

The bridge listens on 127.0.0.1, port 47447 (`AMBIENT_LIVE_BRIDGE_PORT` names
another). If `npm run bridge` already has the port, the app uses that one.

## What is saved

A plug-in on the instrument, a sound or the master is part of the
arrangement, with its parameters and its own internal state (a loaded sample,
a program that is not expressed in its parameters): it is there on the next
launch as it was left. The state is read when the plug-in is added, after a
change made in its window, when the window closes, every few seconds while
the window is open, and once more when the app is closed. Keeping it is not
an undo step; undo takes back knobs, not what was done inside the plug-in's
window. The input's effects are not in the arrangement, hosted or built in.

A plug-in whose state is very large (a sampler with its samples inside) may
not fit in the browser storage the arrangement is kept in. The arrangement is
then saved with that plug-in's parameters only, and the console says so.

An arrangement opened where one of its plug-ins is missing (the web version,
another machine) keeps the plug-in's place, settings and state. An effect
passes the sound through unchanged; an instrument plays nothing, and the
instrument list shows it by name until another is picked.

Two rough edges: on the very first launch audio starts before the scan has
finished, which leaves an arrangement's plug-ins as pass-through stand-ins
until the app is opened again; and if the host stops, the app has to be restarted to
get plug-ins back.

## CPU and memory

The header's CPU and RAM cell shows more here than in a browser tab. The
engine's load is measured (the app is cross-origin isolated), dropouts are
counted, and the shell answers the page with what the system holds for the
app's processes and for the plug-in host, and how much of a core each takes
(`usage.mjs`; the host's process is read from `/proc` on Linux and with `ps`
on macOS). A plug-in's own work is in the plug-in host's row, not in the
engine's load. `docs/performance-meter.md` has the rest.

## What has been checked, and where

`npm --prefix desktop test` drives the real window: scan, a plug-in on the
master with sound through it, its editor, a plug-in instrument, export
through both, the CPU and memory figures, a restart, and a launch without
the host. It uses the two small
plug-ins live-mix builds for its own tests (build the host with
`--test-plugins` for that) and runs in CI on Linux.

Not checked anywhere yet: this app on a Mac, and a Push on it (the test
only sees that the page has WebUSB and the Push block). The host's macOS build and an
Apple Audio Unit are covered by live-mix's CI, but the Electron window,
plug-in editor windows on a real desktop, and commercial plug-ins such as
ValhallaVintageVerb have only been reasoned about, not run.

## Settings

| Variable                   | What it does                                                    |
| -------------------------- | --------------------------------------------------------------- |
| `AMBIENT_LIVE_PLUGIN_HOST` | A host binary or build directory other than `desktop/build/host` |
| `AMBIENT_LIVE_SITE`        | A built page other than `standalone/dist`                       |

The app runs from this checkout. There is no packaged `.app`, signing or
notarisation yet.
