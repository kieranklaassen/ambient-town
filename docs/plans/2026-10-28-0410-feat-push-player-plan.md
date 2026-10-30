---
title: Ambient Town on a Standalone Push 3 - Plan
type: feat
date: 2026-10-28
topic: push-player
execution: not started
---

# Ambient Town on a Standalone Push 3 - Plan

**Target repos:** `ambient-live` (this repository) and `live-mix` (the engine). A path that starts with `live-mix/` is in that repository; every other path is in this one.

**Status:** a plan to keep, so we know it can be done. Nothing in it is built, and nothing has run on a Push. Kieran asked for it to be written down on 28 October in the project thread "Run Ambient Town on a standalone Push 3".

## Goal

A standalone Push 3, with no computer beside it, plays Ambient Town pieces. A button chord swaps Live for a small Ambient Town player and back. The player is native code: no browser, no React, no Electron. Its pieces are the `.ambient` files saved in the Mac app, sent over Wi-Fi. The pads, the eight encoders and the 960×160 screen are its whole face, as they are when the Mac app drives a Push today.

What it is not: the paint canvas, the agent window and the account stay in the Mac app and the browser. On the Push a piece is played, performed and shaped, not painted from nothing.

## Two ways that need no new code

These come first, because both are built and neither has met a real Push.

1. **Controller mode, over the cable.** The Push in controller mode, its USB-C into the Mac. The app's Push support (`docs/push.md`) has the pads, the encoders, the screen, the Field and the Perform pages.
2. **Standalone, beside the Mac app, over Wi-Fi.** Push 2.4 (Live 12.4, May 2026) sends and receives Link Audio on a standalone unit. The desktop app already shares its tempo over Link, sends its master as the channel **Main** from **Ambient Town**, and takes a Link channel as its live input (`docs/link.md`).

Trying these on his Push tells us how the pads, colours and screen really behave, which the player then reuses.

## What the Push is

From Ableton's specs and from people who have looked inside (sources at the end), not from our own look:

- Intel Core i3-1115G4 (x86_64), 8 GB of memory, a 256 GB disk.
- "AbletonOS": an appliance Linux (Yocto-like), kernel 5.15 with real-time patches, glibc 2.35, no package manager. Xorg runs, with parts of XFCE.
- Ableton's own page on the device, `http://push.local/ssh`, takes an SSH key. One logs in as `ableton` (home `/data`), and root takes a key too.
- At boot `/etc/init.d/push3` starts `push3-launcher`, which starts Live from `/opt/push3/Live`. A second process, `/opt/push3/Push3 --faceless`, drives the hardware: pads, buttons, encoders and the screen, through a USB co-processor. Live holds the sound card (ALSA).
- Live ignores SIGTERM and stops on SIGINT (`pkill -INT -f /opt/push3/Live`).
- Community hacks run beside Live from `/data`, and must be taken off before every firmware update.

## What we already have

- **Most of the sound is C++.** `live-mix/cpp/devices` has 158 devices behind one flat C interface (`live-mix/cpp/common/device_api.h`: `device_init`, `device_set_param`, the in and out buffers, `device_process`). Today they are compiled to WASM. The same sources compile for x86_64 Linux. The app's own instrument core (`engine/`) keeps the same rules and already has native tests (`script/test-engine`).
- **A native host that builds on Linux.** `live-mix/native/host` is a JUCE 9 program with Ableton Link 4.1 and Link Audio, already built for Linux. It is a starting point for the player's audio, MIDI and Link.
- **The Push protocol, written once.** `live-mix/src/core/control/push/` (`PushDevice.ts`, `display.ts`) has the MIDI messages, the LED palette and the screen's frame format. `app/frontend/push/` (about 11,000 lines with tests) has what each button, page and pad means.
- **The piece's file.** `.ambient` is a zip (`docs/session-files.md`) with the arrangement and its audio.

## What has to be written

**1. The player (C++, in `live-mix/native/`).** It reads a `.ambient` file and plays it the way the page does:

- Strokes into notes and passes, the tempo and the loop, chords, ways, takes and clips: this lives in TypeScript today, mostly in `live-mix/src/core` (about 31,000 lines without tests) and `app/frontend/audio`. The player needs the part a saved piece uses, not the editing.
- The mix: tracks, sends, buses and the master stages.
- The browser's own audio nodes that the engine leans on. In the TypeScript there are about 250 gains, 23 convolvers, 21 delays, 16 biquad filters, a few panners, wave shapers and compressors. Each needs a native match that sounds the same (JUCE's `dsp` module has all of them).
- Samples: decoding the sample packs and the piece's audio files.

The test that holds it: a piece rendered by the player matches the page's own render (`app/frontend/audio/bounce.ts`) within a set tolerance, piece after piece.

**2. The surface.** The pads and buttons as ALSA MIDI and the screen as USB frames, ported from the TypeScript above. Whether the pads and the screen answer to the same protocol as controller mode once `Push3 --faceless` is stopped is the largest unknown in this plan. The community display hack intercepts frames on their way to the co-processor, which hints that the screen takes the same format, but nobody has shown it.

**3. The swap.** A small watcher on the Push stops Live and its hardware process and starts the player on a button chord, and puts them back on the same chord. Three ways to start the watcher, safest first:

- From the Mac: a command over SSH, or a button in the Mac app. It needs nothing installed to start.
- From inside Live: a control-surface script in the user folder under `/data`, which Live loads by itself. It would survive firmware updates, if the standalone Push really loads user scripts. That is reported, not seen.
- A boot entry in `/etc/init.d`. It must come off before each update.

A real dual boot (a second system on its own partition or on a USB stick) is not the plan. The update system writes the partitions, and whether the Push boots an unsigned system at all is unknown.

**4. Sending pieces.** The Mac app copies `.ambient` files into `/data/ambient-town` over Wi-Fi, and the player lists them on the screen. That is a new control in the Mac app, so it keeps the rules every control keeps: a tool for the agent, its rows in `app/frontend/agent/coverage.ts` and `station-routes.ts`, and an info entry. Whether the shell stores a key to reach the Push, and where, is a choice for then. The rule that the page is never handed a secret holds.

## Steps, each one undoable

0. **Look, without changing anything.** `probe.sh` (in the project's files, `ambient-live/push3/probe.sh`) only reads. It lists the libraries on the device, what holds the sound card and the USB, the boot script, whether user control-surface scripts have a folder, and whether `/` is read-only. Kieran runs it: `ssh ableton@push.local 'sh -s' < probe.sh > push-probe.txt`.
1. **Render one piece natively, in the cloud.** Build the devices for x86_64 Linux and a bare player that renders one saved piece to a WAV, then compare it with the page's render of the same piece. Nothing touches the Push. This step says whether the core holds and how big the port of the piece player is.
2. **Sound out of the Push, started by hand.** Copy the player over SSH, stop Live, play a piece from the command line through the Push's own outputs. Reboot to get Live back.
3. **The surface.** Pads, encoders and screen from the player.
4. **The swap and the sending,** with the Mac app's new control.

Each step ends with a line in this plan that says what ran, where, and what has not been tried.

## Open questions

- Do the pads and the screen answer the controller-mode protocol once the Push's own process is stopped?
- Does a standalone Push load a control-surface script from the user folder?
- Is `/` read-only? Does an update leave `/data` alone?
- What does the player sound like next to the page? The convolvers and filters are where differences would come from.
- How long does the swap take, start to sound?

## Risks

- None of this is supported by Ableton. The SSH page could go in a firmware update, and with it steps 2 to 4.
- A hack left on during an update has frozen a Push mid-update for others. Recovery was holding the power button, and Ableton has a USB recovery.
- No session of ours ever runs anything on his Push. Kieran runs each step himself, from his own message.

## Sources

- Ableton, Push tech specs: <https://www.ableton.com/en/push/tech-specs/>
- Ableton, Push release notes (Link Audio on standalone in 2.4): <https://www.ableton.com/fr/release-notes/push-12/>
- Michael Slinn, "Push 3 Standalone Linux": <https://www.mslinn.com/av_studio/ableton-p3s-linux.html>
- push-dev-tools (SSH through `push.local/ssh`): <https://github.com/JGuzak/push-dev-tools>
- ableton-push-hack (services beside Live, the screen intercepted, the update warning): <https://github.com/itsrave/ableton-push-hack>
