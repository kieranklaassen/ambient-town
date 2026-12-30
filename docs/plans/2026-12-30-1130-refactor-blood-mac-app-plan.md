---
title: The Mac app in Blood, with its sound in KKF - Plan
type: refactor
date: 2026-12-30
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# The Mac app in Blood, with its sound in KKF - Plan

## Goal Capsule

- **Objective:** A person opens Ambient Town on a Mac and does with it everything they do today, on the same pieces, and it sounds the same.
- **Means:** The app is one native program in Blood, every instrument and effect in it is compiled from KKF, and no React, web page or Electron is left in it (KTD1, KTD2).
- **Authority:** Kieran's words, then the Product Contract, then the KTDs, then a unit.
- **Stop when:** a part can only be built with a language other than Blood or KKF, or KKF code or compiled sounds from a private repository would land in this public one. Bring the choice to Kieran.
- **Execution:** Twelve units, each built in a thread of its own on a branch of its own (`kkf-blood-<unit>`). The integrating thread merges them into `kkf-blood`. Merging `kkf-blood` into `main` and releasing wait for Kieran.

## Product Contract

### Summary

Today's Mac app is an Electron window on a React page, with an engine in WebAssembly and a plug-in host in C++. This plan replaces all of that for the Mac with one Blood program that plays KKF sounds. The website stays as it is.

### Problem Frame

Kieran wrote his own sound language, KKF, and his app cannot use it. The app also carries four languages and a browser to do work that Blood can do alone.

### Requirements

- R1. A piece saved by today's app opens in the new one, and a piece saved by the new one opens in today's. Nothing a file holds is lost, including what the new app does not understand.
- R2. Every instrument and effect sounds as its original does, and takes no more processor time, in silence and on music.
- R3. A device that KKF does not have yet is kept in the piece, stays silent, and says so in the app.
- R4. Each action in `app/frontend/agent/coverage.ts` works in the new app, or stands in the list of what is missing with its reason.
- R5. The app has Pro UI's look and controls, with the nine colour schemes.
- R6. Each control has an info entry, and each action has an agent tool.
- R7. A gesture is one step of undo.
- R8. The audio thread never waits, takes no lock and asks for no memory. A change to the piece makes no click.
- R9. A sound whose terms are non-commercial is marked `personal` in the catalog, and a build meant for others leaves it out.
- R10. No private KKF source and no library compiled from it is committed here.
- R11. The account's sign-in is kept in the Mac's keychain and is never shown to the agent or written to a log.

### Scope Boundaries

- The Rails site, its web player, the Square and the radio stay in React.
- Phones and tablets are not part of this.
- Merging, signing and publishing the app are not part of this.

## Planning Contract

### Key Technical Decisions

- KTD1. **Blood's own `ui` package draws the window.** A first window with four knobs and live sound ran as a 1.6 MB program at 2 to 7 % of one processor on a Mac with macOS 27.
- KTD2. **Each KKF sound is compiled to a library of its own.** A KKF sound keeps its whole state in memory the caller hands it, so one library serves any number of copies. This is how several sounds play live. KKF compiles to C and Clang compiles that, which Kieran has accepted.
- KTD3. **One window, one owner.** `app/main.blood` alone changes the piece and speaks to the engine. A part sees `Town` and asks with an `Ask`. A hand, the agent and a station ask for the same things.
- KTD4. **The piece's JSON stays as it is.** `score` names every field and operation as today's file does, and keeps what it does not read as JSON values.
- KTD5. **Network requests go through the Mac's own network code, called from Blood.** Blood's own TLS says it is not for production.
- KTD6. **Visuals are fragment shaders that Blood's `shader` package turns into Metal.** They are written in WGSL, since a graphics card takes no Blood. The unit proves one picture before it moves the rest, and Kieran decides on the language.
- KTD7. **Plug-ins are hosted from Blood through their C interfaces.** Audio Units have one in macOS. VST3 is called through its tables of functions. The unit proves one Audio Unit before the rest.

### The seams between units

Each unit keeps these names. A unit that needs one changed asks the integrating thread.

```blood
// engine, called by app only
Engine.new(rate: f64) -> Engine
Engine.show(mut e, score: Score, catalog: Catalog)      // brings what plays to this piece, with no click
Engine.give(mut e, source: str, move frames: Frames)     // a recording the piece names
Engine.play(mut e, from: f64); Engine.stop(mut e); Engine.seek(mut e, sec: f64); Engine.at(e) -> f64
Engine.note_on(mut e, track: str, key: u8, force: f32); Engine.note_off(mut e, track: str, key: u8)
Engine.hear(mut e, move frames: Frames)                  // a row of the browser, beside the piece
Engine.levels(e, mut into: Map<str, Level>)
Engine.bounce(e, score: Score, from: f64, to: f64) -> Frames

// piece, called by app only
History.does / undo / redo                               // as in piece/piece.blood

// library, called by app only
sound(url: str) -> Frames                                // a recording from a pack, a file or the piece's own zip
```

A drawn part keeps `State`, `Msg`, `draw` and `on` as `mac/README.md` says.

### Sequencing

All units start at once from the skeleton on `kkf-blood`, which builds and runs. `pro` pushes each control as soon as it works, because `field`, `panels` and `library` use them. The first joined milestone is `standalone/public/town.ambient` playing through `engine`, `sounds` and `piece` in the skeleton's window.

### Risks

| Risk | What the plan does |
|---|---|
| 21 instruments and some effects are not in KKF | R3 keeps them in the piece. `sounds` lists each with its reason. |
| A KKF sound costs more than its original | `sounds` measures each one. A KKF change goes on a branch of its own and is described to Kieran. |
| Ableton Link and LAME are C and C++ | `ports` says what a version in Blood takes before it writes one. |
| Blood needs macOS 15, and builds for Intel only from another machine | Kieran decides whether older Macs keep today's app. |
| The app is far larger than one pass can match | R4's list is kept per unit, so what is missing is always known. |

## Implementation Units

| Unit | Folder | Built by | Starts from |
|---|---|---|---|
| U1 Engine | `mac/engine`, `mac/sound/sound.blood` | GPT-6.3 Astra | `app/frontend/audio/live-engine.ts`, live-mix `src/core` |
| U2 Sounds | `mac/tools`, `mac/sound/catalog.blood` | Gemini 4 Neon | the KKF repositories, live-mix `cpp/devices` |
| U3 Piece | `mac/piece`, `mac/score` | GPT-6.3 Astra | live-mix `src/score`, `pages/live/arrangement.ts` |
| U4 Pro UI | `mac/pro` | Gemini 4 Neon | live-mix `pro-ui`, `docs/pro-ui.md` |
| U5 Field | `mac/field` | GPT-6.3 Astra | `pages/live/timeline*`, `paint-*`, `stroke-*` |
| U6 Panels | `mac/panels` | Gemini 4 Neon | `pages/live/mixer.tsx`, `device-strip.tsx`, `settings-menu.tsx` |
| U7 Library | `mac/library` | Gemini 4 Neon | `pages/live/*browser*`, `audio/factory*`, `sample-loader.ts` |
| U8 Visuals | `mac/visuals` | GPT-6.3 Astra | `docs/visuals.md`, `pages/live/visual-*` |
| U9 Ports | `mac/ports` | GPT-6.3 Astra | `audio/midi*`, `pages/live/export-*`, `docs/link.md` |
| U10 Plug-ins | `mac/plugins` | GPT-6.3 Astra | `docs/pull-instrument.md`, live-mix `native/host` |
| U11 Cloud | `mac/cloud` | Gemini 4 Neon | `desktop/account.mjs`, `app/frontend/station`, `config/routes.rb` |
| U12 Agent | `mac/agent` | GPT-6.3 Astra | `app/frontend/agent`, `bridge/` |

### U1. Engine

- **Goal:** The piece plays: strips, clips with fades and loops, sends, groups, lanes, modulators, instruments and the master.
- **Requirements:** R2, R3, R8.
- **Files:** `mac/engine/*`, `mac/sound/sound.blood`.
- **Approach:** Build the next graph off the audio thread and hand it over whole. Use KKF's idle logic so that a silent sound costs nothing.
- **Test scenarios:** A clip starts on its sample. A loop's seam has no jump. A muted strip is silent and its send too. A knob turned during a block does not click. A piece bounced twice is the same to the bit.
- **Verification:** `town.ambient` bounced here and in today's app, compared by ear and by level.

### U2. Sounds

- **Goal:** One command turns the KKF repositories into the folder of libraries and the catalog the app reads.
- **Requirements:** R2, R3, R9, R10.
- **Files:** `mac/tools/*`, `mac/sound/catalog.blood`.
- **Approach:** A device keeps live-mix's id, and its knobs keep live-mix's keys, ranges, units and presets, so an old piece plays. Match knobs with care: some files differ in order or unit.
- **Test scenarios:** Every device live-mix has is in the catalog, with a library or with a reason for having none. A knob set to each end gives the original's value. A `personal` sound is marked.
- **Verification:** A table of each sound's difference from its original and both processor times, on music and in silence.

### U3. Piece

- **Goal:** Each operation applies as live-mix applies it, is taken back exactly, and a session is written as well as read.
- **Requirements:** R1, R7.
- **Files:** `mac/piece/*`, `mac/score/*`.
- **Approach:** Take the expected results from live-mix's own tests and code, not from this one.
- **Test scenarios:** For each operation: applied, taken back, equal to the start. One that does not fit changes nothing. Removing a track takes its lanes, routes and sends, and undo returns them. A drag of a hundred moves is one step.
- **Verification:** The same operations run through live-mix in Node and through Blood give the same JSON.

### U4. Pro UI

- **Goal:** Every Pro UI control that the app uses, with its states, in Blood.
- **Requirements:** R5, R6.
- **Files:** `mac/pro/*`.
- **Approach:** Buttons, menus, faders, meters, fields, tabs, lists, sheets, tooltips and scroll areas come first. Take measures and colours from the CSS. Each control takes an info entry.
- **Test scenarios:** A fader drag gives one `Done`. A double click resets. Keys move a focused control. Each scheme changes every colour.
- **Verification:** A page of all controls, next to the same page of the web version.

### U5. Field

- **Goal:** A person paints, moves, trims, splits, merges and automates strokes as they do today.
- **Requirements:** R4, R5, R6, R7.
- **Files:** `mac/field/*`.
- **Approach:** Draw only what is in view. Send `Moving` while a hand moves and one `Edit` when it lets go.
- **Test scenarios:** A stroke lands on the row and second under the pointer at each zoom. Escape puts a drag back. A selection moves together.
- **Verification:** `town.ambient` next to today's field, and a recording of a stroke being painted.

### U6. Panels

- **Goal:** The top bar, the mixer, chains of devices with their knobs, the perform deck, settings, Find and the status bar.
- **Requirements:** R3, R4, R5, R6.
- **Files:** `mac/panels/*`.
- **Approach:** Draw a device's panel from its catalog entry, so all of them work at once. Special panels follow.
- **Test scenarios:** Each control sends the operation today's sends. A silent device says why.
- **Verification:** Each tab next to today's.

### U7. Library

- **Goal:** Samples, presets, chains and effects are listed, searched, heard and dragged, and their audio is read.
- **Requirements:** R4, R5, R6.
- **Files:** `mac/library/*`.
- **Approach:** Read the packs as today's app names them, so a piece finds its sounds. Decoding stays off the window's thread.
- **Test scenarios:** Search finds what today's finds for ten queries. A missing pack says so. Each file format in the packs decodes to its length.
- **Verification:** The browser next to today's, scrolled through the whole list without a stall.

### U8. Visuals

- **Goal:** The pictures that move with the piece.
- **Requirements:** R4, R6.
- **Files:** `mac/visuals/*`.
- **Approach:** KTD6. Move one, report what it took, then go on.
- **Test scenarios:** A picture at one time and seed matches the original's.
- **Verification:** Stills next to the originals, and the time each frame takes.

### U9. Ports

- **Goal:** Computer keys, MIDI in, the microphone, Link, and exports to each format of today.
- **Requirements:** R4, R6, R8.
- **Files:** `mac/ports/*`.
- **Approach:** CoreMIDI and CoreAudio are called from Blood. Exports take the engine's `Frames`.
- **Test scenarios:** A held note that loses its device ends. An exported WAV reads back to the same numbers. Refused microphone access is said plainly.
- **Verification:** An export next to today's of the same piece.

### U10. Plug-ins

- **Goal:** A person's Audio Units and VST3 plug-ins play in a piece, with their own windows and saved state.
- **Requirements:** R1, R4, R8.
- **Files:** `mac/plugins/*`.
- **Approach:** KTD7. A plug-in that crashes must not take the app with it, so run it in a process of its own as today's app does.
- **Test scenarios:** A plug-in's state in a piece from today's app loads. A crashed one goes silent and says so.
- **Verification:** One of Apple's own Audio Units playing in a piece.

### U11. Cloud

- **Goal:** Sign-in, saved pieces, stations, sharing and publishing against today's server, which does not change.
- **Requirements:** R4, R6, R11.
- **Files:** `mac/cloud/*`.
- **Approach:** KTD5. Test against the Rails app run locally, never against the live site.
- **Test scenarios:** A save over a newer version is refused and nothing is lost. A lost connection keeps the save for later. Signing out clears the keychain.
- **Verification:** A piece saved here opens in the local web app, and the other way round.

### U12. Agent

- **Goal:** The talk with the agent, its tools, and the door for an agent in a terminal.
- **Requirements:** R4, R6, R11.
- **Files:** `mac/agent/*`.
- **Approach:** Tools keep today's names and shapes and end in an `Ask`. A tool for a part that is not built says so.
- **Test scenarios:** Each tool in `coverage.ts` is there or in the list of what is missing. A tool's change is one step of undo.
- **Verification:** An agent in a terminal reads the piece, adds a stroke and takes it back.

## Verification Contract

| When | Command or check | Passes when |
|---|---|---|
| Each unit | `cd mac && blood check --all-errors && blood test` | both exit 0 |
| Each merge | `blood build town.main --release` on macOS, then a run with `town.ambient` | the window opens and the piece plays |
| Each drawn part | A screenshot next to today's at 1280 by 720 | the difference is named or gone |
| The sound | The same piece bounced by both apps | levels agree and Kieran has both files to hear |
| The processor | Both apps playing the same piece, and both silent | the new one takes no more |
| The end | `rg -i "react\|electron" mac` | only prose finds a match |

The checks in `AGENTS.md` still run before anything reaches `main`, because the site shares this repository.

## Definition of Done

- The Verification Contract passes on `kkf-blood`.
- Each row of `coverage.ts` works or stands in the list of what is missing.
- `desktop/` is removed only when Kieran agrees that the new app takes its place.
- Code from attempts that did not work is gone.
