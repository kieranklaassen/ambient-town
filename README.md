# Ambient Live

A browser-based ambient music instrument-DAW. The core interaction is **painting sound onto a slow-moving visual timeline** — painting is playing: parts sound in real time under the brush, persist on the timeline, and replay on every playhead pass. Built-in ambient-native devices (granular synth, sine synth, grain/echo delays, hall reverb), day-one live audio input, and a preset-and-sample library.

Personal project. Product requirements and decisions live in [docs/plans/2026-07-21-001-feat-ambient-live-plan.md](docs/plans/2026-07-21-001-feat-ambient-live-plan.md).

## Architecture at a glance

- **Rails 8 + Inertia + React (Vite, TypeScript, Tailwind)** — application chassis: auth, presets, and the sample library's server-side source of truth.
- **`engine/`** — the portable C++ DSP core, compiled to WASM/AudioWorklet for the browser. Strictly separated: no Rails or Inertia state ever threads into the engine, and the instrument must boot without the Rails server. This separation keeps a future native shell (desktop, iPad/AUv3) open without a rewrite.
- **`app/frontend/`** — the React UI, including the paint-timeline canvas.

## Development

```bash
bin/setup   # install dependencies
bin/dev     # run Rails + Vite dev servers
```

### The arrangement: saved, undone, reversed

What is painted lives in one live-mix score document (`app/frontend/pages/live/arrangement.ts`, shape in `app/frontend/audio/arrangement-score.ts`): a stroke is a clip on its sound's track, and the engine renders from the document. The browser saves it to `localStorage` a moment after each change and loads it on the next visit, with each sound's mixer row and effects and the master's effects. Every edit on the field is one undo step (**Mod+Z**, **Mod+Shift+Z**, and the buttons in the header). Not in the document yet: the instrument and its effects, the input's effects, the master reverb and level, chords and scale.

**Reverse** (or **9**) plays the selected stroke backwards. A stroke that plays its sound once keeps the same part of it; one that repeats keeps its trim.

### Export

**Export** in the header renders the arrangement to a 24-bit WAV, faster than real time: one pass of the timeline from its start through the same mixer, effect chains and reverb, with the tail rung out and the file ending where the sound does. It runs the engine a second time on an offline context (`app/frontend/audio/bounce.ts`). The instrument is in the file for what plays it by itself: notes the latch holds sound from the start, the generated chords play from their first chord, and both are let go at the end of the pass, which is then one loop long (32 s) unless the strokes reach further. What is played by hand (keys, MIDI, the live input) is not in the file.

### Without the Rails server

```bash
npm run standalone           # static build of the instrument in standalone/dist
npm run standalone:preview   # serve it on localhost:4173
```

The standalone build swaps Inertia for a stub and the server library for a few tones synthesized in the browser, so any static host can serve it. Uploads and sign-out need the Rails app; the Local tab still loads your own files. Hosted as a Claude artifact, where the page cannot start a download itself, Export goes through the host's save prompt and arrives as a zip holding the WAV.
