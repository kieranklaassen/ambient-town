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
- **Execution:** Fourteen units, each built in a thread of its own on a branch of its own (`kkf-blood-<folder>`). The integrating thread owns `mac/app`, `mac/desk`, `mac/workspace.blood` and `mac/package.lock`, and merges the branches into `kkf-blood`. Merging `kkf-blood` into `main` and releasing wait for Kieran.

## Product Contract

### Summary

Today's Mac app is an Electron window on a React page, with an engine in WebAssembly and a plug-in host in C++. This plan replaces all of that for the Mac with one Blood program that plays KKF sounds. The website stays as it is.

### Problem Frame

Kieran wrote his own sound language, KKF, and his app cannot use it. The app also carries four languages and a browser to do work that Blood can do alone.

### Requirements

- R1. A piece saved by today's app opens in the new one, and a piece saved by the new one opens in today's. Nothing a file holds is lost, including what the new app does not understand.
- R2. Every instrument and effect sounds as its original does, and takes no more processor time, in silence and on music.
- R3. A device that KKF does not have yet is kept in the piece, stays silent, and says so in the app.
- R4. Each action in `app/frontend/agent/coverage.ts` has one part that answers for it in that part's `COVERAGE.md`, and works there or says what is missing. Kieran sees that list and decides what may stay missing.
- R5. The app has Pro UI's look and controls, with the nine colour schemes.
- R6. Each control has an info entry, and each action has an agent tool.
- R7. A gesture is one step of undo.
- R8. The audio thread never waits, takes no lock and asks for no memory. A change to the piece makes no click.
- R9. A sound whose terms are non-commercial is marked `personal` in the catalog, and a build meant for others leaves it out.
- R10. No private KKF source and no library compiled from it is committed here.
- R11. The account's sign-in and every API key are kept in the Mac's keychain and are never shown to the agent or written to a log.
- R12. An agent outside the app reaches it only from the same Mac and only with a key of the bridge's own, which is not the account's. A call without it changes nothing.

### Scope Boundaries

- The Rails site, its web player, the Square and the radio stay in React.
- Phones and tablets are not part of this.
- Merging, signing and publishing the app are not part of this.

## Planning Contract

### Key Technical Decisions

- KTD1. **Blood's own `ui` package draws the window.** A first window with four knobs and live sound ran as a 1.6 MB program at 2 to 7 % of one processor on a Mac with macOS 27.
- KTD2. **Each KKF sound is compiled to a library of its own.** A KKF sound keeps its whole state in memory the caller hands it, so one library serves any number of copies. This is how several sounds play live. KKF compiles to C and Clang compiles that, which Kieran has accepted.
- KTD3. **One owner of the piece.** `app/main.blood` alone changes the piece and speaks to the engine. A part sees `Town` and asks with an `Ask`. A hand, the agent and a station ask for the same things. Each ask has a number, and its answer says whether it was done. While one part's hand moves, what another part asks waits.
- KTD4. **The piece's JSON stays as it is.** `score` names every field and operation as today's file does, and keeps what it does not read as JSON values.
- KTD5. **Network requests go through the Mac's own network code, called from Blood.** Blood's own TLS says it is not for production.
- KTD6. **Visuals are fragment shaders in WGSL, on this branch.** Blood's `shader` package turns WGSL into Metal's language but runs nothing, and takes no textures. The unit first draws one style behind the real field and bends an earlier layer, and says what that took. The other styles follow, and the ones Blood's package cannot handle are listed for Kieran.
- KTD7. **A plug-in runs in a program of its own, written in Blood.** It is called through its C interface: Audio Units have one in macOS, and VST3 is called through its tables of functions. The engine and that program share one piece of memory (`sound/link.blood`), and the engine never waits, so a plug-in answers a fixed number of frames late, 512 for now: the Mac asks for several blocks at once, so one block is too short. The unit proves one Audio Unit and one VST3 through that memory, and kills the helper while it plays, before the rest.
- KTD8. **A part never waits on the window's thread.** It gives a bench of jobs and results, which `main` runs on a thread of its own, and looks for the result with `cmds.after`. `mac/README.md` says how.

### The seams between units

Each unit keeps these names. A unit that needs one changed asks the integrating thread.

The code holds them, and each one compiles today even where it does nothing yet:

- `engine/engine.blood`: everything the app asks of the engine.
- `desk/desk.blood`: `Town`, `Ask`, `Answer`, the tabs and the sheets, with the part that draws each.
- `piece/piece.blood`: `History`.
- `score/score.blood`: `Document`, the open piece with every file inside it.
- `sound/catalog.blood`: what is known of each sound, down to which KKF knob is which.
- `sound/link.blood`: the memory shared with a plug-in.

The library also offers `town.library.sound(url: str, piece: Document) -> Frames`, which the app calls to feed the engine.

A drawn part keeps `State`, `Msg`, `draw` and `on` as `mac/README.md` says. Two branches meet in only three files: `app/main.blood`, where a part adds its own services to the `provide` list, `app/package.blood` and `package.lock`. The integrating thread settles those.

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
| U1 Engine | `mac/engine`, `mac/sound/sound.blood`, `mac/sound/package.blood` | GPT-6.3 Astra | `app/frontend/audio/live-engine.ts`, live-mix `src/core` |
| U2 Sounds | `mac/tools`, `mac/sound/catalog.blood` | Gemini 4 Neon | the KKF repositories, live-mix `cpp/devices` |
| U3 Piece | `mac/piece`, `mac/score` | GPT-6.3 Astra | live-mix `src/score`, `pages/live/arrangement.ts` |
| U4 Pro UI | `mac/pro` | Gemini 4 Neon | live-mix `pro-ui`, `docs/pro-ui.md` |
| U5 Field | `mac/field` | GPT-6.3 Astra | `pages/live/timeline*`, `paint-*`, `stroke-*` |
| U6 Panels | `mac/panels` | Gemini 4 Neon | `pages/live/mixer.tsx`, `device-strip.tsx`, `settings-menu.tsx` |
| U7 Library | `mac/library` | Gemini 4 Neon | `pages/live/*browser*`, `audio/factory*`, `sample-loader.ts` |
| U8 Visuals | `mac/visuals` | GPT-6.3 Astra | `docs/visuals.md`, `pages/live/visual-*` |
| U9 Ports | `mac/ports` | GPT-6.3 Astra | `audio/midi*`, `pages/live/export-*`, `docs/link.md` |
| U10 Plug-ins | `mac/plugins`, `mac/sound/link.blood` | GPT-6.3 Astra | the plug-in host in `desktop/README.md`, live-mix `native/host` |
| U11 Cloud | `mac/cloud` | Gemini 4 Neon | `desktop/account.mjs`, `app/frontend/station`, `config/routes.rb` |
| U12 Agent | `mac/agent` | GPT-6.3 Astra | `app/frontend/agent`, `bridge/`, `desktop/agent-*.mjs` |
| U13 Takes | `mac/takes` | GPT-6.3 Astra | `docs/live-looping.md`, `keep.md`, `freeze.md`, `grains.md`, `sing.md`, `tape-reel.md`, `clean.md`, `pull-instrument.md`, `made-instruments.md` |
| U14 Play | `mac/play` | Gemini 4 Neon | `docs/note-makers.md`, `tuning.md`, `fingers.md`, `perform.md`, `markers-and-mapping.md`, `push.md`, `stroke-ways.md` |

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

- **Goal:** Sign-in, saved pieces, stations, sharing, kept exports, covers, SoundCloud and publishing against today's server, which does not change.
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

### U13. Takes

- **Goal:** Recording into the loop, Keep, the ways of recording, takes, made instruments, and the wave a sound is cleaned or pulled apart on.
- **Requirements:** R4, R5, R6, R8.
- **Files:** `mac/takes/*`.
- **Approach:** Takes and Keep first, then made instruments, then the other ways of recording. The engine records. This part names, keeps, shows and works on what came of it.
- **Test scenarios:** A take starts on the loop's beat. Keep holds the last 32 seconds with nothing armed. A merged stroke sounds as the strokes it was made of. Sung notes land on the pitches of a known recording.
- **Verification:** A take recorded from a file played into the input, next to that file.

### U14. Play

- **Goal:** Keys, chords, note makers, tunings, the glass, the ways of a stroke, performing, and mapping to keys, controllers and Push.
- **Requirements:** R4, R5, R6.
- **Files:** `mac/play/*`.
- **Approach:** A tuning turns a key into the `hz` of a note. A performance is laid over the piece with `Lay` and is never saved in it.
- **Test scenarios:** Each tuning gives today's frequencies for every key. A seed gives today's chords. A scene comes in on the next line. Reset gives the piece back as it was.
- **Verification:** The Keys and Perform tabs next to today's.

### What the integrating thread builds

The window and its menus, opening a file from Finder, the file dialogs, saving by itself, what macOS allows the app, updates, the second window for the picture, and carrying out every `Ask`. Its list is `mac/app/COVERAGE.md`.

## Verification Contract

| When | Command or check | Passes when |
|---|---|---|
| Each unit | `cd mac && blood check --all-errors && blood test` | both exit 0 |
| Each merge | `blood build town.main --release` on macOS, then a run with `town.ambient` | the window opens and nothing that worked has stopped. Once engine, sounds and piece are in, the piece plays. |
| Each drawn part | A screenshot next to today's at 1280 by 720 | the difference is named or gone |
| The sound | The same piece bounced by both apps | levels agree and Kieran has both files to hear |
| The processor | Both apps playing the same piece, and both silent | the new one takes no more |
| The end | `rg -i "react\|electron" mac` | only prose finds a match |

The checks in `AGENTS.md` still run before anything reaches `main`, because the site shares this repository.

## Definition of Done

- The Verification Contract passes on `kkf-blood`.
- Each row of the `COVERAGE.md` files says `yes`, or Kieran has agreed to what is missing.
- `desktop/` is removed only when Kieran agrees that the new app takes its place.
- Code from attempts that did not work is gone.
