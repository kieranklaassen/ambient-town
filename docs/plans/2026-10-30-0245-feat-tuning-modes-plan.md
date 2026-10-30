---
title: Tuning Modes - Plan
type: feat
date: 2026-10-30
topic: tuning-modes
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-brainstorm
execution: code
---

# Tuning Modes - Plan

## Goal Capsule

- **Objective:** A player can choose how a piece is tuned. Its drones and chords can ring pure, or sound in a gamelan or maqam tuning. A piece left on Equal sounds and saves exactly as it does today.
- **Means:** one tuning module in the engine that turns a key number into a tuned pitch, used by the engine's offline renders and by the app's live notes (KTD1).
- **Product authority:** Kieran. Every product choice below was made by him in the brainstorm thread or follows from one he made. The Product Contract wins on behavior; the Planning Contract's KTDs win on mechanism.
- **Execution profile:** two pull requests. The first is in live-mix and holds the tuning module and the tuned renders. The second is in ambient-live and holds everything else, including the pin move. The ambient-live PR is HELD for Deploy's rehearsal because it moves the pin and adds an entry to the saved piece.
- **Who finishes:** the thread that wrote this plan builds both PRs. The live-mix PR merges under the project's standing rule that threads merge their own PRs. The ambient-live PR merges only on Deploy's CLEAR, or on Kieran's own word in the thread.
- **Stop conditions:** stop and report if a pitched built-in instrument cannot take a tuned pitch without hanging voices, or if Equal cannot be kept byte for byte in the saved piece and in the renders.
- **Open blockers:** None.
- **Product Contract preservation:** changed: R6 — hosted and web plug-ins and the Felt piano round each note to the nearest key, so they cannot play a tuning (KTD9). Restructured, no scope change: R8 says which hertz settings stay put, and AE2 now uses the ii chord, where By ear and Just differ, and strikes the second note after the held one ends. The Outstanding Questions were answered in place as KTDs.

---

## Product Contract

### Summary

Each piece gets a tuning, chosen from a menu next to its key and scale: Equal (today's sound and the default), By ear, Just, Pythagorean, Meantone, Slendro, Pelog, Rast and Bayati. The keys, MIDI, Push, chords and the factory sounds all play through it, and the agent can set it and hear it.

### Problem Frame

Every pitched note in Ambient Town is equal tempered at A = 440. An ambient piece leans on long drones and held chords, and equal temperament makes those beat. The major third over a root is about 14 cents wider than a pure one, and you can hear that in a sustained pad. Players who tune by ear, such as cellists and singers, do not play that way. And the sound worlds of gamelan and maqam are out of reach entirely, because their notes sit between the twelve keys.

### Key Decisions

- **All the tunings, as a menu each piece picks from.** Instead of one fixed just tuning, a piece can pick a fixed tuning, the one that follows the chords, or a gamelan or maqam tuning. (session-settled: user-directed — chosen over a single just tuning on the root: Kieran said "can we just do all" after seeing that a fixed just tuning sours the ii chord.) Governs R1.
- **Equal stays the default, and By ear comes second in the menu.** (session-settled: user-directed — chosen over By ear as the default: "not default, we can do what we have now, but then second that one".) Governs R1, R3.
- **By ear tunes the way a cellist or singer does.** It does not retune whole chords at once. Each new note is pure against what sounds under it, held notes stay put, and the home note never moves. That keeps the chord-by-chord tuning without the jumps and drift that come with it. (session-settled: user-approved — proposed as the fix for chord-by-chord tuning's moving notes; Kieran answered "lets do C" with it in view.) Governs R9 to R12.
- **Twelve keys only.** Each tuning is a pitch for each of the twelve keys, so the keyboard, scale lock, chords and Push grid keep working unchanged. Systems with more than twelve notes to the octave would need a new keyboard. (session-settled: user-approved — confirmed in the scoping synthesis.) Governs R14, R16.
- **Saved per piece, the way BPM mode saves its time.** A tuning belongs to the music, as the key and the time base do. Governs R3.
- **Outside a gamelan tuning, a key takes the nearest tone of the set.** The chords are drawn from a seven-note mode, so some of their notes fall outside slendro's five. Snapping those notes keeps every chord inside the gamelan's sound. Governs R15.

### Requirements

**The setting**

- R1. Each piece has a tuning, picked from a menu in this order: Equal, By ear, Just, Pythagorean, Meantone, Slendro, Pelog, Rast, Bayati. Equal is the default for every piece, new and old.
- R2. Every tuning other than Equal is anchored on the piece's root, so changing the key retunes the piece.
- R3. The tuning is saved with the piece. A piece on Equal saves byte for byte as it does today.
- R4. Changing the tuning is an undo step, and it renders the factory and generated sounds again the way a change of key does.
- R5. The tuning picker sits with the key and scale and carries its own info entry.

**What it tunes**

- R6. Every note the app plays from a key number goes through the piece's tuning. That covers the on-screen and computer keys, MIDI, Push, the chords, the granular keys, and the factory, generated and made sounds. The exceptions are hosted and web plug-ins and the Felt piano, which take whole keys only and play the nearest one, and the drum kits, whose keys pick drums rather than pitches.
- R7. Uploads, takes and the live input play as recorded, as they already do when the key changes.
- R8. A device's own settings in hertz, such as a beat rate or a fixed carrier, are not retuned. Notes played into it follow R6 like any other note.

**By ear**

- R9. Each new note is tuned pure against the chord sounding at that moment. That is the chord loop's chord, or for a painted stroke the chord the stroke plays on.
- R10. A note already sounding keeps its pitch when the chord changes under it.
- R11. The piece's root never moves, so a piece does not drift flat or sharp over its length.
- R12. With no chord sounding, By ear tunes pure against the root.

**The fixed tunings**

- R13. Just makes the triads on I, IV and V pure. Pythagorean makes the fifths pure. Meantone makes the major thirds pure. All three are built on the piece's root.
- R14. Slendro and Pelog each ship one representative tuning. Picking Slendro sets the scale lock to major pentatonic, and picking Pelog sets it to seven keys.
- R15. Under a gamelan tuning, a key outside the set sounds at the nearest tone of the set.
- R16. Rast puts the third and the seventh of the major keys a quarter tone flat. Bayati puts the second of the minor keys a quarter tone flat. Picking either one sets the scale lock to those keys.

**The agent**

- R17. The agent can read and set the tuning with the tools that set the key.
- R18. Listening and sound analysis judge pitch against the piece's tuning, so a pure interval reads as in tune and not as cents off.
- R19. The agent's notes say what each tuning suits. Just and By ear suit drones and held chords. Pythagorean suits open fifths and melody. Meantone suits moving chords. The gamelan and maqam tunings suit their own scales.

### Acceptance Examples

- AE1. **Covers R1, R3.** **Given** a piece saved before this change, **when** it is opened and saved again, **then** it sounds as it did and its file is unchanged.
- AE2. **Covers R9, R10.** **Given** a By ear piece in C with an A held over the C major chord (5/3 above C), **when** the loop moves to D minor, **then** the held A keeps its pitch. Once it ends, the next A struck is a pure fifth above a D that sits 9/8 above C, which is 27/16 above C and about 21.5 cents higher than the held one.
- AE3. **Covers R12.** **Given** a By ear piece with no chords playing, **when** a note is played over the root drone, **then** it sounds at the same pitch it would have in Just.
- AE4. **Covers R14, R15.** **Given** a piece in C, **when** Slendro is picked, **then** the scale lock becomes C major pentatonic, and a chord note on F or B sounds at the nearest slendro tone.
- AE5. **Covers R7.** **Given** a piece on Just, **when** an uploaded sample or a take plays, **then** it plays as recorded.
- AE6. **Covers R18.** **Given** a piece on Just playing a held C major triad, **when** the agent listens, **then** the E reads as in the key and in tune, not as 14 cents flat.

### Success Criteria

- In Just or By ear, a held major triad over the root drone measures as beatless: the third lies within 2 cents of 5/4 above the root, and the fifth within 2 cents of 3/2.
- Kieran plays a drone piece in By ear and in Slendro in the Mac app, and both sound like what he had in mind.

### Scope Boundaries

- A reference-pitch knob (A = 432, 415 and so on). It is cheap to add later on top of this.
- Tunings with more than twelve notes to the octave, such as 19 or 31 equal.
- Tunings the player writes or imports.
- A tuning per sound, or a tuning that changes along the timeline.
- Pitch-shifting uploads or takes to fit the tuning.
- More than one tuning per gamelan type.
- Tuned notes on hosted and web plug-ins and the Felt piano, through per-note pitch bend, MPE or a tuning standard (KTD9).

### Dependencies / Assumptions

- The factory sounds are rendered by the engine, so tuning them means a change in live-mix and a move of the pin. A pin move and a new field in the saved piece both make the app PR a HELD one for Deploy's rehearsal.
- A build from before this change opens a tuned piece and plays it in Equal. It reads `meta.key` as root and scale only and ignores entries it does not know (`app/frontend/audio/play-tools.ts` `scaleLockFrom`). It will not pair as a station, because `STATION_COMPAT` rises (KTD7).

### Sources / Research

- `app/frontend/audio/midi.ts`: `midiToFrequency`, equal temperament at A = 440, used by the keys, MIDI, grains and the note router (`app/frontend/audio/play-tools.ts`).
- live-mix `src/dsp/note-frequency.ts`: `noteFrequency`, the same sum, used by the factory renders (`src/dsp/patch-render.ts`, `src/dsp/factory/parts.ts`).
- live-mix `src/wam/WamDevice.ts`: `noteOn` takes a frequency in hertz, so the devices need no change to play a tuned note.
- `app/frontend/audio/play-tools.ts`: `SCALES`, the scale lock's ten scales. Phrygian is not among them, which is why Bayati sits on the minor keys.
- `app/frontend/audio/chords.ts`: the four-chord loop and the seven-note mode each scale lock's chords are drawn from.
- `docs/bpm-mode.md`: the precedent for a per-piece mode that leaves existing pieces exactly as they were.
- `app/frontend/agent/notes.ts`: the agent already handles a 432 Hz request by doing it and saying there is no good evidence for it.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **One tuner, in live-mix, as a leaf module.** A new `src/dsp/tuning.ts` sits beside `src/dsp/note-frequency.ts`. It holds the tunings' tables and one pure function that takes a whole key number and a context (tuning, piece root, and for By ear the chord's root) and returns a fractional key number. It is exported from the `dsp` entry point. The app's live notes and the engine's renders both call it, so a key cannot sound one way on the keys and another way in a render. Returning a fractional key number rather than hertz means everything downstream that already takes fractions keeps working: `noteFrequency`, `midiToFrequency`, the whole-cycles nudge, and what Keep records. Governs R2, R6, R13 to R16.
- KTD2. **The root keeps its equal-tempered pitch.** Every tuning places the other eleven degrees as cents above the root of their octave, and the root itself stays at its A = 440 pitch. So a drone on the root sounds the same in every tuning, and the root cannot drift (R11). Governs R2, R11.
- KTD3. **A note is tuned from its nearest whole key, and its own offset rides on top.**
  - An offset of more than 2.5 cents belongs to the note. Vary's touch adds up to ±7 cents, and the agent can detune a note on purpose. Those offsets are kept on top of the tuned pitch, so a varied stroke is still tuned.
  - An offset of 2.5 cents or less is an equal-temperament correction: the whole-cycles nudge (under 2 cents) or the generated drones' pure fifth (`PURE_FIFTH`, 1.96 cents, `src/dsp/factory/parts.ts`). It is dropped, so the tuning sets that fifth rather than tuning it twice. A sound that loops whole has the nudge applied again to its tuned pitch.
  - In the router, notes at or above `TUNED_NOTE_BASE` (Sing's sung pitches) pass through untouched.
  - Under Equal nothing changes, so every Equal render and note is the same as today.

  Governs R6.
- KTD4. **The tables.** These are the fixed tunings, in cents above the root for degrees 0 to 11:
  - Just (5-limit): 1/1, 16/15, 9/8, 6/5, 5/4, 4/3, 45/32, 3/2, 8/5, 5/3, 9/5, 15/8.
  - Pythagorean: fifths stacked from the root, 1/1, 256/243, 9/8, 32/27, 81/64, 4/3, 729/512, 3/2, 128/81, 27/16, 16/9, 243/128.
  - Meantone: quarter-comma, 0, 76.0, 193.2, 310.3, 386.3, 503.4, 579.5, 696.6, 772.6, 889.7, 1006.8, 1082.9.
  - Slendro: on the major pentatonic keys 0, 2, 4, 7 and 9, at 0, 231, 474, 717 and 955 cents.
  - Pelog: on the seven minor keys 0, 2, 3, 5, 7, 8 and 10, in order, at 0, 120, 258, 539, 675, 785 and 943 cents. The scale lock has no Phrygian, so pelog is laid on the minor keys by order rather than by name.
  - Rast: equal temperament with the third and seventh at 350 and 1050 cents.
  - Bayati: equal temperament with the second at 150 cents.
  - A key outside a gamelan's set takes the nearest set tone, and a tie goes down. Rast and Bayati leave their other keys equal.

  Governs R13 to R16.
- KTD5. **By ear places the chord root by Just and tunes each note pure above it.** The chord's root sits at its Just ratio above the piece's root, so ii's root is at 9/8. That is the D that V's fifth already reaches, so V to ii shares a D. Every note other than the piece's root then takes the Just ratio for its interval above that chord root. The piece's root pitch class always keeps its own pitch (KTD2). Otherwise a C over ii would land a comma sharp of the root drone. With no chord, the chord root is the piece's root, which makes By ear sound the same as Just (R12). Governs R9, R11, R12.
- KTD6. **Where By ear finds its chord.**
  - Live notes (keys, MIDI, Push, the agent, Answer, grains) read the chord loop's current chord synchronously at note-on. `ChordEngine` sets its step before it plays that chord's notes (`app/frontend/audio/chord-engine.ts`, `step` getter), so the read is never late. The loop's React state lags, so it is not used.
  - A painted factory stroke uses the chord it plays on, which is known at render time from the sound's degree, the variant's chord steps and the key's shift (`app/frontend/pages/live/stroke-chords.ts`). It is passed to the render as the chord's root.
  - A generated sound uses its own chord, `keyChord(generated.key, generated.degree).root`, from the origin it already saves.
  - A key held by hand keeps its pitch, because the router shares one voice per key number and starts a voice only on the first holder (`NoteRouter.hold`, `app/frontend/audio/play-tools.ts`).
  - The chord loop ends every voice at each hit and starts the next chord's voices (`ChordEngine` calls `silence` before it cues). So a tone the loop ends and starts again on the same key at the same chord change keeps the pitch it was sounding at. Without that, F and A would jump by a comma from IV to ii.

  Governs R9, R10.
- KTD7. **Saved as its own entry, `meta.tuning`.** It follows the `meta.time` pattern (`timeOf`, `timeEntry` and `timeOps` in `app/frontend/audio/arrangement-score.ts`). It is written only when the tuning is not Equal, and Equal removes it, so a piece on Equal saves byte for byte as today. It cannot go inside `meta.key`, because `Arrangement.setKey` rewrites that entry as exactly root and scale, and an older build would drop the field. A new entry changes the meta fingerprint in `app/frontend/station/compat.test.ts`, so `STATION_COMPAT` goes from 8 to 9. Governs R3.
- KTD8. **Renders key on the tuning only when it is not Equal.** The factory job key (`sound:id:stamp:transpose`) and the made and generated `recipeStamp` (`app/frontend/audio/render-jobs.ts`) gain a suffix naming the tuning and the root, plus the chord root under By ear, and only for a tuning other than Equal. Every Equal key stays exactly as it is. A re-render is triggered when the shift, the tuning or (under a tuning other than Equal) the root changes. Today only the shift triggers one, so C major to A minor re-renders nothing (`use-sample-loader.ts`, `use-generate.ts`). A tuning follow beside the key follow re-renders every factory sound and every pitched made sound in use, generated or not, and adopts the result. Each sample notes the tuning context it was rendered at, as `factoryRenders` notes shift and bpm. Saved recipes are not rewritten. `RENDER_VERSION` stays put, since the pin move already throws out every kept render. Governs R2, R4.
- KTD9. **Hosted and web plug-ins and the Felt piano play the nearest key; kits are never tuned.** `WamDevice.noteOn` and `NativeDevice.noteOn` in live-mix round the hertz to a MIDI key and send no pitch bend. The Felt piano strikes `midi_note_for(frequency)` (`felt_piano_device.cpp`). The kits (drum, glitch and club) pick a drum from the hertz they receive, so a tuned key would strike the wrong drum or strike one off pitch. A note played on a kit is therefore never tuned, on the keys or in a render. Teaching them per-note pitch bend, MPE or a tuning standard is a protocol change in the plug-in host, so it is deferred. The picker's info entry says that plug-ins and the Felt piano play the nearest key. Governs R6.
- KTD10. **The page stops turning hertz back into keys for whole notes.** The router's sink already receives the key number. `index.tsx` (`played = Math.round(69 + 12*log2(f/440))`) uses that key for any note below `TUNED_NOTE_BASE` and keeps the hertz rounding only for Sing's tuned notes. Otherwise a Rast or Bayati quarter tone would round to the wrong key for grains, Answer, `keysDown` and remote presses. Governs R6.
- KTD11. **The agent sets the tuning through `set_play_tools`, with no new tool.** It gains a `tuning` choice, and its answer reports the tuning beside root and scale. `listen` and `get_sound` judge each tone against the key whose tuned pitch is nearest. They compare against tuned pitches, not equal ones, so a quarter tone has no tie. Their cents and `inKey` are measured from that key. Under By ear the tuned pitches come from the chord sounding while it listens, read from the same chord source the router uses. Their descriptions are in `DIRECT_TOOLS`, so they gain a few words at most (`window-tools.test.ts` caps the total). Governs R17, R18.
- KTD12. **A gamelan or maqam pick changes the key's scale in the same undo step.** `Arrangement.setTuning` writes `meta.tuning` and, for Slendro, Pelog, Rast and Bayati, the scale R14 and R16 name, as one step called "Change tuning". The root is kept. Picking another scale afterwards leaves the tuning alone. Governs R4, R14, R16.
- KTD13. **Pitched device controls keep following the root as they do now.** `transposePatch` moves resonator roots, warp pivots and similar controls by equal-tempered semitones (`src/dsp/factory/key.ts`). The root's pitch is the same in every tuning (KTD2), so those controls stay right for the root. Tuning their other degrees is left out.

### High-Level Technical Design

The tuner is one function, used by both repositories:

```mermaid
flowchart TB
  T["live-mix tuning.ts<br/>tuneKey(key, {tuning, root, chordRoot})<br/>returns a fractional key"]
  subgraph engine[live-mix offline renders]
    F[renderFactorySound<br/>tunes phrase notes before the whole-cycles nudge] --> P[phraseEvents<br/>noteFrequency]
    G[renderGeneratedSound and renderPatch<br/>keyTuning option tunes whole notes] --> P
  end
  subgraph app[ambient-live live notes]
    R[NoteRouter, live and bounce] --> M[midiToFrequency] --> S[sink.noteOn hertz]
    A[Answer and grains] --> M
    C[ChordEngine.step<br/>read at note-on under By ear] --> R
  end
  K["meta.tuning plus meta.key"] --> R
  K --> J[render jobs<br/>tuning suffix in the key only when not Equal] --> F
  J --> G
  T --> F
  T --> G
  T --> R
  T --> A
```

The tuning that reaches a render or the router is a small serializable value: tuning id, root pitch class, and the chord's root when By ear needs one. It carries no function, so it can cross into the render workers.

### Assumptions

- Kieran asked for the build to run start to finish, so the scoping synthesis was announced in the thread and not waited on. The calls it made are KTD9 (plug-ins), the R8 reading, and laying pelog on the minor keys by order.
- The gamelan cents are one representative set for each type. Real gamelans differ from one ensemble to the next.

### Sequencing

1. The live-mix PR: U1, then U2. It merges first.
2. The ambient-live PR moves the pin to the merged live-mix main. U3 comes first, because the tuning has to be readable before anything plays it. U4 and U5 can then be built in either order. U6 and U7 come after U3, and U8 comes last.

---

## Implementation Units

### PR 1: live-mix — the tuner and tuned renders

Waits on: nothing.

### U1. The tuner

**Goal:** one function that turns a whole key number into a tuned fractional key number for each tuning.

**Requirements:** R2, R9, R11 to R16; KTD1 to KTD5.

**Dependencies:** none.

**Files:**
- `src/dsp/tuning.ts` (new)
- `src/dsp/index.ts` (export it)
- `src/__tests__/tuning.test.ts` (new; follow where `note-frequency` and the factory key tests live)

**Approach:**
- The tuning ids are `equal`, `by-ear`, `just`, `pythagorean`, `meantone`, `slendro`, `pelog`, `rast` and `bayati`, in the menu order R1 gives. Each has a label for the UI.
- The context is `{ tuning, root, chordRoot? }`. `chordRoot` is a pitch class and only By ear reads it.
- A key is tuned by KTD2 to KTD5. Equal returns the key unchanged. A key with a fraction is tuned from its nearest whole key, keeping an offset over 2.5 cents and dropping a smaller one (KTD3).
- Export the scale each gamelan or maqam tuning sets (KTD12), so the app does not keep its own copy.
- Keep it a leaf like `note-frequency.ts`, importing nothing, so the packs script and workers can use it.

**Patterns to follow:** `src/dsp/note-frequency.ts` (a leaf module); the `PITCHED_PARAMS` table style in `src/dsp/factory/key.ts`.

**Test scenarios:**
- Equal returns every key 0 to 127 unchanged, in every root.
- In Just on C, E4 (64) is 386.3 cents above C4, within 0.1 cent. Run the same check with Equal forced and it must fail, because Equal's third is 13.7 cents off.
- In every tuning and every root, the root key returns itself, in every octave.
- Just on A: C#5 is a 5/4 major third above A4.
- Pythagorean: every fifth from the root up to the sixth fifth is 3/2 within 0.1 cent.
- Meantone: C to E is 5/4 within 0.1 cent.
- Slendro on D: E is 231 cents above D. A key outside the set, such as G# above D, returns the nearest set tone, with a tie going down.
- Pelog on C: D is 120 cents above C, and C# (outside the set) snaps.
- Rast on C: E is 350 cents and B is 1050 cents; F is 500.
- Bayati on D: E is 150 cents above D.
- By ear with no chordRoot matches Just for every key.
- By ear with chordRoot D (2) on C: A is a 3/2 fifth above a D that sits 9/8 above C.
- By ear with chordRoot A (9) on C: E is a 3/2 fifth above an A that sits 5/3 above C.
- By ear on C with chordRoot 2 and with chordRoot 10: C returns itself in every octave.
- In Just on C, 64.05 (E plus 5 cents of touch) comes back as Just's E plus 5 cents.
- In Just on C, 67.0196 (the pure fifth) and 64.015 (a whole-cycles nudge) come back as Just's G and E with no offset.
- Under Equal, every fractional key comes back unchanged.
- The exported scale for slendro is `major-pentatonic`, for pelog `minor`, for rast `major` and for bayati `minor`.

**Verification:** the tests pass, and the module imports nothing.

### U2. Tuned offline renders

**Goal:** factory, generated, made and preview renders play their notes in the piece's tuning.

**Requirements:** R6, R7; KTD1, KTD3, KTD6.

**Dependencies:** U1.

**Files:**
- `src/dsp/patch-render.ts` (`RenderPatchOptions.keyTuning`; `phraseEvents`)
- `src/dsp/factory/index.ts` (`FactorySoundRenderOptions` and `GeneratedSoundRenderOptions` gain `keyTuning`; `renderFactorySound`, `renderGeneratedSound`)
- `src/dsp/factory/parts.ts` (the whole-cycles nudge takes the tuned note)
- tests beside the existing patch-render and factory render tests

**Approach:**
- Name the option `keyTuning`, because `FactorySound.tuning` already means `'whole-cycles'` (`src/dsp/factory/types.ts`).
- `phraseEvents` tunes each note when `keyTuning` is set (KTD3). This covers made sounds, previews and trials. It skips tuning when the patch's instrument is a kit (live-mix `KIT_INSTRUMENTS`) (KTD9).
- `renderFactorySound` tunes phrase notes after the transpose and before the whole-cycles nudge, so the nudge loops the tuned pitch. It then hands `renderPatch` the already-fractional notes. It skips the notes of kit sounds and of sounds made from another sound, which `transposeFactorySound` already leaves alone (drum ids and audio offsets).
- `renderGeneratedSound` passes `keyTuning` through. Under a tuning other than Equal, a steady voice has the whole-cycles nudge applied again to its tuned pitch.
- Under By ear the caller supplies `chordRoot`. The renderer does not work out chords.

**Patterns to follow:** how `transpose` threads through `renderFactorySound` and `transposeFactorySound`'s kit and source exemptions.

**Test scenarios:**
- A factory sound rendered with no `keyTuning` produces the same samples as before, byte for byte.
- A sustained-tone factory sound rendered with Just on C: the spectrum's E sits 386 cents above C within 2 cents. With Equal forced it measures about 400 and the test fails.
- A `whole-cycles` sound under Just is nudged around the tuned pitch: under 2 cents from it, and it loops whole.
- A kit sound rendered under Just produces the same samples as with no tuning.
- A sound made from another sound (`source`) under Just is unchanged.
- A factory variant at touch 100 under Just has its E within 7 cents of 386 cents above C. With Equal forced it fails.
- A steady generated drone and a steady pad under Just: the third lies within 2 cents of 5/4, the fifth is the tuning's fifth with no second correction, and the loop is still whole.
- A made sound on a kit renders the same samples under Slendro as under Equal.
- A Felt piano sound renders the same under Just as under Equal, which holds KTD9's limit.
- By ear with chordRoot 2 on root 0: a rendered D minor phrase has its A a pure 3/2 above D, which is 27/16 above C and not Just's 5/3.

**Verification:** the live-mix checks pass (`pnpm typecheck`, `pnpm lint`, `pnpm test`, `pnpm build`, `pnpm pack:check`).

### PR 2: ambient-live — the piece's tuning, played everywhere

Waits on: PR 1, merge order and needed before start. The pin must name a live-mix commit that holds U1 and U2. The build may start on a stand-in pin of PR 1's head, but it merges only on the pin of merged live-mix main and on Deploy's CLEAR.

### U3. The piece's tuning, saved and undoable

**Goal:** a piece carries a tuning that reads, saves and undoes like the key does.

**Requirements:** R1 to R4, R14, R16; KTD7, KTD12.

**Dependencies:** U1 (through the pin).

**Files:**
- `package.json`, `package-lock.json` (the pin)
- `app/frontend/audio/arrangement-score.ts` (`TUNING_META`, `tuningOf`, `tuningEntry`, `tuningOps`)
- `app/frontend/pages/live/arrangement.ts` (a `tuningEntry` cached read; `setTuning`, the undo step "Change tuning")
- `app/frontend/station/compat.ts`, `app/frontend/station/compat.test.ts` (8 to 9, and the fingerprint)
- `app/frontend/audio/arrangement-score.test.ts`, `app/frontend/pages/live/arrangement.test.ts` (or wherever the time entry's tests are)

**Approach:**
- Read: a missing or unknown entry is Equal. Write: Equal removes the entry (`null`), as `timeOps` does.
- `setTuning` writes the scale from U1's export for Slendro, Pelog, Rast and Bayati in the same step and keeps the root (KTD12).
- The agent host and the page read the tuning from the arrangement, as they read the key.

**Patterns to follow:** `meta.time` throughout (`docs/bpm-mode.md`, `timeOf`, `timeEntry`, `timeOps`, `Arrangement.timeEntry`).

**Test scenarios:**
- Covers AE1. A piece saved before this change loads as Equal, and saving it again writes the same bytes.
- Setting Just writes `meta.tuning`, and setting Equal again removes the entry.
- An unknown tuning id in a saved piece loads as Equal.
- Covers AE4. Setting Slendro on a piece in C minor sets the scale to C major pentatonic in one undo step, and one undo puts back C minor and Equal.
- Setting Just leaves the scale as it was.
- Changing the key's scale under Pelog keeps Pelog.
- The compat test's fingerprint lists `tuning`, and `STATION_COMPAT` is 9.

**Verification:** `npm test` passes the arrangement and compat tests.

### U4. Live notes through the tuning

**Goal:** everything a person or the agent plays live sounds in the piece's tuning, and By ear follows the chord loop.

**Requirements:** R6, R9 to R12; KTD5, KTD6, KTD10.

**Dependencies:** U3.

**Files:**
- `app/frontend/audio/play-tools.ts` (`NoteRouter` takes a tuning source; `hold` tunes before `midiToFrequency`)
- `app/frontend/audio/midi.ts` (a helper that tunes then converts, if the router and Answer both need it)
- `app/frontend/audio/chord-player.ts` (expose the current chord's root pitch class from `ChordEngine.step` for a synchronous read)
- `app/frontend/audio/bounce-notes.ts` (the bounce's router gets the same tuning)
- `app/frontend/pages/live/use-answer.ts`, `app/frontend/pages/live/use-grains.ts` (tune their notes)
- `app/frontend/pages/live/index.tsx` (wire the tuning source; KTD10's use of the key number)
- `app/frontend/audio/play-tools.test.ts`, `app/frontend/audio/chord-player.test.ts`, `app/frontend/audio/bounce-notes.test.ts` (or the nearest existing tests), and the grains and Answer tests

**Approach:**
- The router asks a small tuning source for `{tuning, root, chordRoot}` at each first hold. The page builds it from the arrangement and from the chord player. The bounce builds it from the piece and its own chord engine. While the instrument under the keys is a kit, the source answers Equal (KTD9).
- When the chord loop ends a key and starts it again at the same chord change, the router reuses the pitch that key was sounding at (KTD6).
- Notes at or above `TUNED_NOTE_BASE` (Sing's pitches) are already fractional and pass through untouched (KTD3).
- Grains: the pitch sent to the grain device and the grain picture's speed both use the tuned key, so the picture matches what sounds.

**Execution note:** the learnings record a live-mix bug where a key sent at one pitch, then another, then the first again left two voices held (fixed in 0660f53). By ear sends exactly that pattern. Script it against each pitched built-in instrument before calling this unit done.

**Patterns to follow:** how `tuned` and `TUNED_NOTE_BASE` carry Sing's pitches through the router; `bounce-notes.ts`'s router setup.

**Test scenarios:**
- Equal: the router sends exactly the hertz it sends today for every key 0 to 127.
- Just on C: pressing E sends 5/4 × C's hertz.
- Covers AE2. By ear with the loop on C major: an A pressed and held keeps its hertz (5/3 above C) when the loop moves to D minor. Released and pressed again, it sounds 27/16 above C.
- By ear: the loop's own F and A keep their hertz across a IV to ii change.
- By ear over ii: a C pressed sounds at the root's own pitch.
- A drum kit under the keys under Slendro: F strikes F's drum, not E's.
- Covers AE3. By ear with the loop stopped: E sounds at the Just pitch.
- By ear reads the new chord on the beat it changes: a note started in the same call as the chord's first notes uses the new chord.
- A Sing note at a fractional pitch sends the same hertz under Just as under Equal.
- A key pressed at one pitch, released, pressed again at a different chord's pitch, released, and pressed at the first pitch again leaves no voice sounding after the last release. Use a fake sink that counts note-ons and note-offs per id.
- A bounce of a Just piece sends the same hertz for its chord notes as live playing does.
- Answer under Rast plays E at 350 cents above C.
- Grains under Just pitch E at 5/4, and the picture's speed matches.
- Under Rast, a quarter-flat E is still counted as key E for `keysDown` and remote presses (KTD10).

**Verification:** the tests pass, and in headless Chromium a key under Just measures at its tuned pitch through `listen`.

### U5. Tuned renders in the app

**Goal:** factory, generated and made sounds render in the piece's tuning, and they render again when the tuning, or the root under a tuning, changes.

**Requirements:** R2, R4, R6, R7, R9; KTD6, KTD8.

**Dependencies:** U3; U2 (through the pin).

**Files:**
- `app/frontend/audio/factory.ts` (`FactoryRenderContext` and `renderSound` pass `keyTuning`)
- `app/frontend/audio/made-render.ts` (`renderPatch` gets `keyTuning`)
- `app/frontend/audio/render-jobs.ts` (KTD8's key suffix; the job carries the tuning)
- `app/frontend/audio/sample-loader.ts`, `app/frontend/pages/live/use-sample-loader.ts` (the re-render trigger and `sameJob`)
- `app/frontend/pages/live/use-generate.ts` (the tuning follow), `app/frontend/agent/tools/generating.ts` (if the agent's key follow needs to hand the follow the tuning)
- `app/frontend/pages/live/stroke-chords.ts` (a variant's chord root for By ear)
- `app/frontend/audio/render-jobs.test.ts`, `app/frontend/audio/sample-loader.test.ts`, `app/frontend/audio/factory.test.ts`, `app/frontend/pages/live/stroke-chords.test.ts` (or the nearest existing tests)

**Approach:**
- Every render job carries the piece's tuning context. Under By ear a stroke variant's job also carries its chord's root, worked out from the sound's degree, the variant's chord steps and the shift (`keyChord` in `stroke-chords.ts`). A generated sound's job carries `keyChord(generated.key, generated.degree).root` (KTD6).
- Add the tuning follow from KTD8 in `use-generate.ts`, beside the key follow.
- Uploads and takes never get a tuning (R7), because they are not render jobs.

**Patterns to follow:** how `transpose` and `bpm` travel through `render-jobs.ts`, `sample-loader.ts` and `use-generate.ts`.

**Test scenarios:**
- Under Equal, every factory and made job key is the same string as before.
- Under Just, the factory key gains the tuning and root suffix, and the made key differs from Equal's.
- A change from C major to A minor under Just triggers a re-render of the factory sounds. Under Equal it does not, as today.
- A change from Equal to Just triggers a re-render, and a change back reuses the kept Equal renders.
- Under By ear, two variants of one sound on different chords get different keys and different chord roots.
- Covers AE5. An uploaded sample and a take play the same audio under Just as under Equal.
- A made sound in use that was not generated re-renders on a change from Equal to Just and is adopted.
- A generated pad on ii under By ear has its A a pure 3/2 above its D.

**Verification:** the tests pass. In headless Chromium a factory pad under Just measures its third about 386 cents above the root, and the same pad on Equal measures about 400.

### U6. The tuning picker

**Goal:** the player picks the tuning next to the key and scale, in both places the key is picked.

**Requirements:** R1, R5; KTD9, KTD12.

**Dependencies:** U3.

**Files:**
- `app/frontend/pages/live/key-control.tsx`
- `app/frontend/pages/live/play-tools-bar.tsx`
- `app/frontend/test/generate-and-key.test.tsx`, `app/frontend/test/device-strip.test.tsx`

**Approach:**
- A third `Dropdown` with `infoProps`, listing the tunings in R1's order with their labels from U1. Its info text follows the selected tuning: one line on what that tuning suits (R19's wording), that Slendro, Pelog, Rast and Bayati set the scale, and on every tuning that plug-ins and the Felt piano play the nearest key (KTD9).
- In the bottom bar it goes on the Key group's existing `al-play__line` with a fixed-width class, as `al-play__key` does, no wider than the scale field.
- The layout belongs to the UI thread's rules. Sweep window widths 1000 to 1640 in headless Chromium for the header row and for the bottom bar's Key group, at the bar's short container heights and in the small-screen menu. BPM mode's notes say jsdom cannot see a wrap.

**Patterns to follow:** the scale `Dropdown` in each file.

**Test scenarios:**
- Each picker lists nine tunings in R1's order, with Equal selected for a new piece.
- Picking Just calls the page's setter with `just`.
- Picking Slendro shows the scale as Major pentatonic afterwards.
- Each test ends with `expect(undescribedControls(container)).toEqual([])` with the picker shown.

**Verification:** the tests pass. The header row and the bottom bar's Key group stay one line at 1000, 1280, 1440 and 1640 px and at the bar's short heights, and the small-screen menu holds the picker.

### U7. The agent sets and hears the tuning

**Goal:** the agent can read and set the tuning, and it judges pitch against it.

**Requirements:** R17 to R19; KTD11.

**Dependencies:** U3, U4.

**Files:**
- `app/frontend/agent/tools/playing.ts` (`set_play_tools` input and run; `describePlayTools`)
- `app/frontend/agent/host.ts` (the host reads and sets the tuning)
- `app/frontend/agent/tools/listening.ts` (`spectrumOf`), `app/frontend/audio/hearing.ts` (`noteOf` takes the tuning)
- `app/frontend/agent/tools/sounds.ts` (`get_sound` passes the tuning)
- `app/frontend/agent/coverage.ts` (a row for setting the tuning), `docs/agent-native.md` (regenerated with `UPDATE_DOCS=1`)
- `app/frontend/agent/notes.ts`, `app/frontend/agent/guide.ts` (when to reach for each tuning)
- `app/frontend/agent/tools/playing.test.ts`, `app/frontend/agent/tools/listening.test.ts`, `app/frontend/audio/hearing.test.ts` (or the nearest existing tests)

**Approach:**
- `set_play_tools` gets `tuning: choice(...)` and calls the host's setter, which is the same `setTuning` the picker uses. `set_play_tools` is already `HERE` in `station-routes.ts`, so no new route row is needed.
- `noteOf` and `spectrumOf` pick the key whose tuned pitch is nearest the tone, comparing against tuned pitches, and measure cents and `inKey` from it (KTD11). Under By ear they take the sounding chord's root from U4's chord source, or the piece's root when no chord sounds.
- The `listen` and `get_sound` descriptions gain a few words at most. Check `window-tools.test.ts`.
- The notes carry R19's guidance in a line or two.

**Test scenarios:**
- `set_play_tools` with `tuning: "just"` sets Just and answers with the tuning.
- `set_play_tools` with `tuning: "slendro"` answers with scale `major-pentatonic`.
- An unknown tuning is refused by the choice.
- Covers AE6. Under Just a tone at 5/4 above C reads as E, in the key, with cents near 0. Under Equal the same tone reads about −14 cents.
- Under Rast a tone 350 cents above C reads as E with cents near 0.
- By ear with the loop on D minor: a tone 27/16 above C reads as A, in the key, with cents near 0.
- The coverage test passes with the new row, the generated doc is up to date, and `window-tools.test.ts` stays under its cap.

**Verification:** `npm test` passes, including `coverage.test.ts`, `window-tools.test.ts` and `welcome-copy.test.ts` (no tool is added, so `toolsOver` is unchanged).

### U8. The feature doc

**Goal:** a doc says what tuning does, what was checked and where, and what was not.

**Requirements:** all; the honesty rule in AGENTS.md.

**Dependencies:** U3 to U7.

**Files:** `docs/tuning.md` (new); `docs/bpm-mode.md` (one line linking it, if useful).

**Approach:** follow `docs/bpm-mode.md`: what a piece carries, what an older build does, the tables (cite U1 rather than copying them), the plug-in limit, and "What has been checked, and where", naming headless Chromium measurements and that nothing has been heard yet.

**Test expectation:** none, since this unit is only a doc.

**Verification:** the doc names every requirement's behavior and the checks that actually ran.

---

## Verification Contract

| Where | Command | Proves |
|---|---|---|
| live-mix | `pnpm typecheck`, `pnpm lint`, `pnpm test`, `pnpm build`, `pnpm pack:check` | U1 and U2 |
| ambient-live | `npm run check` | types across the app and standalone |
| ambient-live | `npm test` | U3 to U7, including coverage, window tools and welcome copy |
| ambient-live | `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` | the regenerated agent-native doc |
| ambient-live | `npm run standalone` | the page still builds without Rails |
| ambient-live | headless Chromium with the dev server: play a held C major triad in Just, By ear, Slendro and Equal and read `listen` | the third near 386 cents in Just and By ear and about 400 in Equal, within `listen`'s few-cent precision. The 2-cent Success Criterion is held by U2's offline spectral tests. |
| ambient-live | headless Chromium window sweep 1000 to 1640 px | U6's row does not wrap |

GitHub Actions starts no jobs on ambient-live, so these are run locally and reported on the PR. Judge each run by its exit code.

---

## Definition of Done

- Every unit's test scenarios exist and pass, and every command in the Verification Contract exits 0.
- A piece on Equal saves byte for byte as before, and every Equal render key is the same string as before.
- The tuning tests were run once with Equal forced, and they failed.
- `STATION_COMPAT` is 9, and the PR body says that older Mac builds will not pair.
- The live-mix PR is merged, the ambient-live pin names merged live-mix main, and the ambient-live PR has gone to Deploy for rehearsal as HELD with its number, head and squash tree.
- No dead code from abandoned approaches is left in either diff.
