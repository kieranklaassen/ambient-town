---
title: Play a Stroke's Sound a Way - Plan
type: feat
date: 2026-10-14
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Play a Stroke's Sound a Way - Plan

## Goal Capsule

- **Objective:** A person, or the agent, can pick one of the engine's named ways of playing for a stroke, and from then on the stroke plays different passes of its sound in an order they chose. The piece saves, reopens, exports and plays in the public player with that kept, Merge prints such a stroke on the pass it starts on, and a piece in which no stroke has a way is exactly what it was.
- **Means:** Each pass of a way is baked as a recipe and rendered as a variant is today (KTD1), and one paint word on the stroke is enough to lay the clip's turns on any station (KTD2).
- **Authority:** the owner's messages, then the Key Decisions marked session-settled, then the project's standing rules (R29), then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are picks the owner has not confirmed, and a word from the owner outranks them.
- **Stop conditions:** stop and report if a piece that existed before no longer renders sample for sample or is no longer written byte for byte, if the engine commit to pin is not on `live-mix` main, if the direct tools pass 70,000 bytes, if #464 is not on main when U8 is done (report and wait: U9 is never cut), or if the passes module on main lacks a function U9 names and no rule of R17 to R19 can be met without a second model of passes.
- **Execution profile:** one pull request in `ambient-live` (#467, branch `claude/project-thread-rapy9o`), units in order, every check run locally because GitHub Actions starts no jobs on this repository.
- **Who finishes:** the pull request is held for the deploy rehearsal because it moves the engine's pin and changes what a saved piece carries. It merges only when the rehearsal clears its head. Listening is the owner's: nobody has heard any way.

---

## Product Contract

### Summary

A stroke's menu gets a Way part. It lists the engine's ways of playing that have something to play on the stroke's sound, grouped by family, and beside the chosen way it offers How far, Order and Holds. A stroke with a way plays the way's different passes, a place of the order's list for each counted pass of its lane. The choice is one word in the stroke's paint; the audio of each pass is worked out again wherever the piece is opened. The agent gets two found tools for the same two actions.

### Problem Frame

A stroke plays the same audio on every pass unless it has chords in turn or sits out by chance. Vary changes a sound once, at a seed, and the result is again one fixed thing. The engine now has twenty named ways of playing a sound's notes (`live-mix` #187), each giving two to eight passes that differ in their notes, and four orders to play them in. Nothing in the app can ask for them, show them or keep them.

### Key Decisions

- **Ways are a catalogue of named ways a person sees and picks.** (session-settled: user-directed — chosen over one deeper randomiser with more amounts under Vary: the owner asked for about twenty named generators as a concept he can see around the sample.) Governs R1, R2, R5, R31.
- **Every kept idea of the ideation is built now.** (session-settled: user-directed — chosen over refining one idea at a time: the owner said to implement all of them, in parallel.) Governs R1 to R28, R31.
- **A way is set on a stroke after it is laid, and a new stroke has none.** It follows chords, which are on ask. Governs R1, R23.
- **Chords in turn or a way, never both on one stroke.** A clip has one turns list, and a list that multiplies chords by passes passes every cap. Governs R11.
- **The way plays the stroke's sound as the stroke has it.** A stroke on a variant or on one chord keeps that, and the way plays those notes. Governs R10.
- **The paint word keeps what the way gave when it was set.** A station that has not got the sound's notes yet, or never will, can still lay the same turns. Governs R20, R24, R26.
- **On screen a way's takes are "different passes".** The word "take" already means a recording in the app. Governs R17, R29.

### Requirements

**The Way part of a stroke's menu**

- R1. A stroke's menu has a Way part after Chords. It lists every way the engine offers for the stroke's sound as the stroke has it, at that way's own How far. Each family with a way to list is a line with the engine's name for it, in the engine's order, and under it each way is a row of its own with its name whole. A way with fewer than two different passes there is not listed. A cell named None stands first, plays the stroke as written, and is lit when no way is on.
- R2. Picking a way sets it with How far at the way's own amount, Order "In turn" and Holds 1, unless the stroke already has a way, in which case Order and Holds stay and How far goes to the new way's own amount.
- R3. With a way on, the part shows How far as cells. The cells are the amounts among 0, 25, 50, 75 and 100 at which the way has two or more different passes, with neighbouring amounts that give the same passes shown as one cell at the lower amount. The cell that holds the stroke's amount is lit. With fewer than two cells the row is not shown.
- R4. With a way on, the part shows Order as four cells (In turn, Dealt, Mostly stays, Grows) and Holds as four cells (1, 2, 4, 8 passes).
- R5. Every cell of the part has info text of one to three plain sentences. A way's cell carries the engine's words for it, the How far row the way's own words for How far, an Order cell one sentence the app writes for that order, and a Holds cell one sentence. No new key is added.
- R6. In place of the list the part shows one sentence where no way can be picked: the sound has no notes (a file, a recording, a merged stroke, a sound made by hand), no way has two passes on it, its notes have not arrived yet, the stroke has chords in turn (R11), or the station is a remote and the sound is a generated one, where the sentence points to the main station (R24). Where the stroke has a way, the part always shows None and the stroke's own way as a lit cell, in these states and where that way now has fewer than two different passes; the lit cell's info text then says the way has nothing different to play on the sound as it is now.
- R7. Find has a command that opens the selected stroke's menu with the Way part scrolled into view and the keyboard on the part's lit cell, so the arrow keys go on from there. Where the part is a sentence the keyboard stays on the menu. The command is offered when exactly one stroke is selected.
- R8. The part is about the menu's stroke alone, whatever else is selected.
- R31. Beside None stands a cell named Another way. It sets the next of the listed ways in an order drawn from the piece's seed, never the way that is on, so pressing it again and again goes through every listed way. It sets what picking that way sets (R2).

**Passes and their order**

- R9. A stroke with a way plays one place of its order's list for each counted pass of its lane, each place held for Holds passes, and the list comes round. In turn, Dealt and Grows name every different pass the way has; Mostly stays names the passes its walk reaches, two at the least.
- R10. The way reads the notes of the stroke's sound as the stroke has it: its variant and its one chord come first. The pass that equals those notes is that audio itself and is not rendered a second time.
- R11. A stroke has chords in turn or a way. On a stroke with more than one chord the Way part is the sentence of R6. On a stroke with a way, a second chord and Random chords are refused with a sentence that names the way: the Chords part's plus cell and Random are held with it, and the chords tool answers with it. The toolbar's Chords cell stays as it is, since it only opens the menu. One chord and a way go together.
- R12. A way's seed is the piece's seed at the moment it is set, kept on the stroke. A later change of the piece's seed changes no stroke. Order and How far changes keep the seed.
- R13. Again on a stroke with a way, and a change of its one chord, keep the way and count its passes anew on the new notes. If fewer than two remain, the way is taken off in the same undo step and a passing line says so.
- R14. A press that sets or changes a way renders what it needs first and then makes one undo step. A newer press on the same stroke replaces an older one, which leaves no step. If a render fails, or the stroke was changed while its passes were made, nothing is set and a passing line says which.
- R15. A piece holds at most 48 passes of ways, counted from the strokes' paint: the passes of each different set (the same audio, way, seed and How far count once however many strokes share them). Setting a way, moving How far, Again and a chord change on a stroke with a way are refused with a sentence when they would pass 48. Paste, duplicate, split, undo, redo and opening a piece are never refused.
- R16. An order's list holds 64 turns at most. The app asks the engine for 48 places and refuses with a sentence rather than cut a list that is longer.

**What a stroke with a way shows**

- R17. A stroke with a way carries a tag with the way's name beside its other tags, and its sentence in the info view names the way. Its different passes show as the pips, the sounding pass, the pass cells and Stay do for any moving stroke, by those features' own rules.
- R18. Stay on a stroke with a way keeps one pass. A change of Order or Holds keeps the same pass sounding where the new list names it. A change of way or of How far, or of Order to a list that does not name that pass, brings the stay inside the new list. Taking the way off a stroke that nothing else moves ends the stay.
- R19. A stroke that sits out a pass by chance still uses up that place of the list.

**Saved, shared and paired**

- R20. A stroke's way is one word in its paint: the way's id, its seed, How far, Order, Holds, and the count and round the way gave when it was set. No pass of a way is saved as a source, and the saved clip names what it names today. A piece in which no stroke has a way is written byte for byte as before.
- R21. A build from before this change opens the piece, plays each stroke as written, exports it and saves it. Its save drops the word and says nothing.
- R22. A way id this build does not know reads as no way. An unknown order reads as In turn, How far outside 0 to 100 is brought inside, Holds under 1 reads as 1, a seed that is no whole number is rounded. A paint with chords in turn and a way keeps the chords.
- R23. Edits that copy a stroke (move, resize, crop, split, duplicate, paste, loop) carry its way. Everything that makes a new stroke gives none.
- R24. Two paired stations of this build show and play the same passes. A press on a remote station is carried out on the main station, and the remote shows the main station's refusal as a sentence. A remote lists ways itself only for a factory sound it has the notes of. Stations of an older build do not pair with this one.
- R25. Export, bounce and Merge are refused with their existing sentence while a pass of a way is still being made, and read the passes that are rendered otherwise. A change of key or tempo makes the passes again as it makes variants again.
- R26. The public player lays the same turns from the word and renders the passes as it renders variants, including a sound whose pack arrives after the piece.

**Sounds**

- R27. Factory sounds, their variants and generated sounds can be played a way. A generated sound is read in its own key. A sound made by hand, a sound made from another sound's audio, a file and a recording have no way, and the Way part says why.

**The agent**

- R28. Two found tools carry the two actions: one lists the ways a stroke can be played with each way's pass count, and for a stroke with no way to offer says why; one sets a stroke's way (by name, or the next one as Another way does), How far, Order, Holds and seed, in part or whole, and clears it. They refuse with the sentences the menu shows. Every tool that answers with a stroke says its way. Each has its coverage row, its station route and its place in the generated agent page, and nothing is added to the direct tools.

**Words and docs**

- R29. Nothing is named after a product, brand, maker, artist, album or track. Code, comments, docs, tests, copy and tool descriptions never describe the app by comparison with another program. Words a person reads have no em-dash. No file names a model. Copy and tool words never use the bare word "take" for a pass of a way.
- R30. `docs/stroke-ways.md` describes the feature in the manner of `docs/stroke-chords.md` and ends with what nobody has heard. The pages on chords, passes, sharing, stations, the player and generated sounds each get the sentence that concerns them.

### Scope Boundaries

- A piece with no way, and every sound, variant, chord and render that exists today, stay as they are. `varySound`, `generateSound` and the engine are not changed by this work.
- The names and words of the twenty ways and the six families are the engine's table and are shown as they are.
- No control is added outside the stroke's menu and Find.

### Deferred to Follow-Up Work

- A way chosen before painting, beside Vary.
- Chords in turn together with a way on one stroke.
- A control that draws a way's seed again.
- Hearing a way before picking it.
- A way for a sound made by hand.
- Ways shown in the sound list, and a remote station's own list of ways for a generated sound.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **A pass is a baked recipe, variant first, touch last.** The way is asked of the variant without its touch, and the touch is put on each pass afterwards: `varySound(playSound(varySound(sound, { ...variation, touch: 0 }), { way, seed, far, take }), { seed, touch })`. `waysFor` and `wayTakes` are asked of the same touch-less variant. A variant's touch tunes each note a few cents off and the engine tells pitches apart by the cent, so a way asked of the touched notes loses the note the sound stands on and counts passes that differ by cents only. Each recipe is kept under an id of its own and run as an ordinary `sound` render job, as `variantSample` does in `app/frontend/audio/factory-sounds.ts`. The engine's `playAndVarySound` and the `plays` render option are not used by the app: they decide a way before a variant, which is the engine's rule for a host that renders in one call. Serves R10.
- KTD2. **The word carries `takes` and `round`.** `meta.paint.way` is `{ id, seed, far, order, holds, takes, round }` with `far` a whole number 0 to 100. The turn list is then a pure function of the word: `takeOrder(order, { takes, round }, { length: 48, seed })` gives the places, Holds is laid as the turns' `every`. No station, player or open needs the sound's notes to lay turns. A count that has gone stale (a generated sound made again in another key) is harmless: the engine wraps a pass number past the last, and a way that now refuses renders the sound itself. Serves R9, R16, R20, R24, R26.
- KTD3. **A pass has a url that says everything and a number hashed from it.** Every pass has one, the pass that equals the stroke's sound included, so no id depends on the notes. The url is the base audio's url, one mark no other url form uses, then way id, seed, How far and pass number. The sample id is a hash of that url into the free range 4,000,000,000 up to 1e15, kept in a registry that is filled by the derivation and from a score's sources on `snap` and `replace`. Two urls on one number is refused with a sentence. Nothing is packed into the variant id. `readFactoryUrl` keeps rejecting a url with extra parts, so the pass url has a reader of its own that strips its part and hands the rest on. Serves R20, R24.
- KTD4. **One function answers "what is this audio id".** About ten places pair `strokeAudioIds` with `variantOf` and `variantUrl` and fall back to the plain sound for any other id. They go through one resolver from a stroke and an audio id to `{ url, recipe }` that knows a factory sound, a variant, a generated sound and a pass of a way. For a pass whose recipe has the notes of the stroke's own audio the resolver answers with that audio's own recipe and render job, so the render is read back or joined and never made a second time (R10). A pass id that fell through to the plain sound would play the sound as listed with no error, so no site keeps its own pairing. Serves R24, R25, R26.
- KTD5. **The model is one pure module.** `app/frontend/pages/live/stroke-ways.ts` holds `cleanWay`, the ways and How far cells of a stroke, the turn list, `strokesGivenWay`, the count for R15 and every sentence. The menu, the page, the tools and the remote's own check call it; none of them works a rule out again. It follows `stroke-chords.ts` and `strokesGivenChords`.
- KTD6. **The count for the cap is read from the words.** The sum of `takes` over the distinct `(base audio id, way id, seed, far)` among the strokes' words. The count is the word's `takes` whatever the order, so a change of Order is never refused. It needs no notes and no render, so every station and the agent agree. Serves R15.
- KTD7. **The seam with passes and pips is the per-turn audio list.** `strokeAudioIds(stroke)` and the length of a turn become the single answer for a stroke with chords or with a way. `strokeTurns` wraps it, `withVariantsHeld` calls `strokeTurns`, the pass at a place indexes it, and "does this stroke move" asks whether the list names more than one audio. U9 names each function it reads. Serves R17, R18.
- KTD8. **`STATION_COMPAT` rises by one above what main has when U9 lands.** The held form gains a paint word and turns that name pass sources, which an older station would play as the listed sound. Serves R24.
- KTD9. **A generated sound goes through an adapter.** `MadeSound` keeps `notes` at the top and the engine reads `{ phrase: { notes }, durationSec, skipSec, loopCrossfadeSec }`. The adapter maps in and out, passes `key: generated.key`, and the pass is rendered as a `made` job. A sound without `generated`, or with `source !== null`, is refused in `stroke-ways.ts`. Serves R27.
- KTD10. **The app writes the four order sentences.** The engine's `TAKE_ORDERS` words say "take", and so does its refusal for a way whose passes all come out the same: the app writes its own sentence for each. The ways' own words say "turn" and are used as they are, and the engine's other refusals are wrapped as they are. A tool's answer counts a way's passes in a field named `passes`. Code calls a pass of a way `wayTake` so it cannot be read as a recording beside `isTakeSampleId`. Serves R5, R29.
- KTD11. **The main station counts again only on an edit that changes the base audio.** Setting a way, How far, Again and the one chord call `wayTakes` and write a fresh `takes` and `round`. Order, Holds, Stay, key and tempo do not. Serves R13.

### High-Level Technical Design

A press, from the menu, Find or a tool:

```mermaid
flowchart TB
  P[Press: way, How far, Order, Holds or None] --> RM{Remote station?}
  RM -- yes --> PR[Pure refusal on the remote]
  PR -- refused --> S1[Sentence shown, nothing sent]
  PR -- ok --> SEND[Tool by name to the main station]
  SEND --> M
  RM -- no --> M[strokesGivenWay: next strokes or a refusal]
  M -- refusal --> S2[Passing line or tool answer, no step]
  M -- next --> RENDER[Render every pass the new list names]
  RENDER -- failed --> S3[Line: a pass could not be made, no step]
  RENDER -- done --> G{Newest ask, same piece, stroke as when asked?}
  G -- no --> DROP[Dropped, no step]
  G -- yes --> C[One arrangement.commit]
  C --> L[Tag, pips and pass cells follow the new turns]
```

From the word to what plays, on every station and at open:

```mermaid
flowchart TB
  W[meta.paint.way on the saved clip] --> CL[cleanWay: unknown id or chords in turn gives no way]
  CL --> T[Turn list: takeOrder over takes and round, 48 places]
  T --> IDS[Pass ids: hash of base url and way part, for every pass]
  IDS --> SRC[withVariantsHeld: sources by url, clip turns with every = Holds]
  SRC --> RES[One resolver: id to url and recipe, the stroke's own job where the notes are the same]
  RES --> FAC[Factory or variant base: sound job]
  RES --> GEN[Generated base: made job through the adapter]
  FAC --> PLAY[Live engine, export, bounce, Merge, player]
  GEN --> PLAY
  PLAY --> SAVE[withVariantsSaved: turns and pass sources dropped, word kept]
```

### Assumptions

These are picks no one has confirmed. Each is a default the owner can change with a word.

- A stroke has chords in turn or a way, not both (R11).
- 48 passes of ways in a piece, with no limit per sound (R15). That is six strokes on ways of eight passes, or twenty-four on ways of two.
- Nothing trims a way to four: In turn, Dealt and Grows play every pass a way has, Mostly stays the ones its walk reaches (R9).
- A way is a row of its own in the menu, not a cell among others in its family's row (R1).
- Another way goes through the listed ways in an order drawn from the piece's seed (R31). The ideation kept a pick by lot inside the catalogue, and with hearing a way first deferred it is the short route through twenty ways.
- How far is a row of up to five cells, not a dial (R3).
- A way's seed is fixed when it is set and nothing draws it again (R12).
- A way is offered at its own How far only: a way that has passes at another amount but not at its own is not listed (R1).
- On a remote station a generated sound's Way part is a sentence pointing to the main station (R24).
- The word on screen is "different passes" and a pass's number is the one the pips give it (R17).
- Generated sounds are in this change as their own unit (R27).

### Sequencing

U1 to U8 stand on main as it is (it holds #465, Pass strip and Stay, since 6e17004) and touch the passes files as little as they can. U9 is fitted last, on a main that also holds #464 (the sounding pass and pips), and U10 closes. The merge queue puts #464 before this change: its engine half is on `live-mix` main already (#188) and it moves the pin itself, so the line in its plan about merging after this work's pin move no longer holds. U9 is never cut and never brings a copy of a sibling's module.

---

## Implementation Units

| Unit | Title | Key files | Depends on |
|---|---|---|---|
| U1 | Engine pin | `package.json`, `package-lock.json` | none |
| U2 | Pass identity and recipe | `app/frontend/audio/way-takes.ts`, `app/frontend/audio/factory-sounds.ts` | U1 |
| U3 | The model | `app/frontend/pages/live/stroke-ways.ts` | U2 |
| U4 | Stroke, paint, held and saved forms | `timeline-model.ts`, `arrangement.ts`, `stroke-chords.ts`, `regions-to-clips.ts`, `saved-variants.ts` | U3 |
| U5 | Readers of a stroke's audio | `index.tsx`, `bounce.ts`, `player/piece.ts`, `families.ts`, `remote-sounds.ts`, `use-generate.ts` | U4 |
| U6 | The agent's tools | `app/frontend/agent/tools/strokes.ts`, `coverage.ts`, `station-routes.ts`, `docs/agent-native.md` | U5 |
| U7 | Generated sounds | `app/frontend/audio/way-takes.ts`, `made-sounds.ts`, `made-render.ts`, `generating.ts` | U5 |
| U8 | The menu's Way part, Find and the page | `stroke-menu.tsx`, `index.tsx`, `stroke-variants.ts`, `use-palette-commands.ts`, `timeline-clip.tsx` | U6 |
| U9 | Passes, Stay, pips and the stations' number | `stroke-passes.ts`, `stroke-chords.ts`, `station/compat.ts` | U8, #464 on main |
| U10 | Docs and the rehearsal's notes | `docs/stroke-ways.md` and six pages | U9 |

### U1. Engine pin

- **Goal:** The app builds against the `live-mix` main commit that holds #187.
- **Requirements:** the Scope Boundaries' first line.
- **Dependencies:** `live-mix` #187 merged.
- **Files:** `package.json`, `package-lock.json`.
- **Approach:** Replace the development pin (`f65c9cbe`) with the merge commit's full sha, install with npm so the lockfile follows, and take main's own pin moves first when merging main in. One commit holds only these two files.
- **Patterns to follow:** the pin commits of #463 on main.
- **Test scenarios:** the whole suite passes with no test changed; the tests that hold renders to what they were pass unchanged (`arrangement.test.ts` near line 4328, `saved-variants.test.ts` near line 34, and `app/frontend/test/field-stroke-as-it-was.ts` once #464 is on main).
- **Verification:** `npm run check`, `npm test` and `npm run standalone` are clean before any other unit starts.

### U2. Pass identity and recipe

- **Goal:** A pass of a way on a factory sound or a variant has an id, a url and a recipe, and one resolver knows every kind of audio a stroke can name.
- **Requirements:** R10, R20, R24.
- **Dependencies:** U1.
- **Files:** `app/frontend/audio/way-takes.ts` (new), `app/frontend/audio/way-takes.test.ts` (new), `app/frontend/audio/factory-sounds.ts`, `app/frontend/audio/factory-sounds.test.ts`.
- **Approach:** KTD1, KTD3 and KTD4. `factory-sounds.ts` gains only what the new module must reach (the base sample by id, and a hook so `factorySoundFromUrl` hands a pass url to the new reader). The hash is fixed and written out in the module, so two builds agree on a number.
- **Patterns to follow:** `variantSample`, `variantUrl`, `readFactoryUrl` and `factorySoundFromUrl` in `app/frontend/audio/factory-sounds.ts`.
- **Test scenarios:**
  - A pass url is read back to its base url, way, seed, How far and pass number; a url with a broken part is read as nothing.
  - `readFactoryUrl` still rejects a variant url with a fourth part.
  - The same url gives the same number on every call, inside 4e9 to 1e15, and never in a variant's or a recording's range.
  - Two different urls forced onto one number are refused.
  - The pass whose recipe has the notes of the stroke's own audio has an id of its own, and the resolver answers it with that audio's recipe and render job: one render, two ids.
  - Over every bank sound and every way that has passes there: the recipes of a way's passes all differ in their notes.
  - Over every bank sound varied at the default Vary amounts for several seeds: no pass leaves a moment that holds the lowest note without it, and the passes of a listed way differ by more than cents.
  - The resolver answers a plain factory id, a variant id and a pass id with the right url and recipe, and answers an unknown number with nothing instead of the plain sound.
- **Verification:** the new tests pass and `factory-sounds.test.ts` passes unchanged apart from the new cases.

### U3. The model

- **Goal:** Every rule of a way on a stroke is one pure function.
- **Requirements:** R1 to R3, R6, R9, R11 to R13, R15, R16, R22, R31.
- **Dependencies:** U2.
- **Files:** `app/frontend/pages/live/stroke-ways.ts` (new), `app/frontend/pages/live/stroke-ways.test.ts` (new).
- **Approach:** KTD5, KTD6, KTD10, KTD11. `cleanWay` reads a raw word leniently. `strokesGivenWay(strokes, ids, ask, sounds)` returns the next strokes or a refusal with its sentence, and carries Order and Holds across a change of way as R2 says. The engine's bare refusals are wrapped with the stroke's and the way's name, apart from the one KTD10 replaces.
- **Patterns to follow:** `strokesGivenChords`, `chordsRefusal` and `chordSoundsRefusal` in `app/frontend/pages/live/stroke-chords.ts`.
- **Test scenarios:**
  - For every order, pass counts 2 to 8 and rounds of 1 to 16 entries: the list is at most 64 and is the same on a second call. In turn, Dealt and Grows name every pass; Mostly stays names two or more.
  - A list longer than 64 is refused and never cut.
  - Another way: from no way and from each listed way it gives a listed way that is not the one on, and as many presses as there are listed ways visit each once.
  - `cleanWay`: an unknown id gives no way; an unknown order gives In turn; How far of -5 and 140 give 0 and 100; Holds of 0 gives 1; a seed of 3.6 gives 4; a word beside chords in turn gives no way.
  - How far cells: a way whose passes are the same at 25 and 50 shows one cell at 25; a way with one cell shows no row.
  - Picking a way on a stroke with none sets In turn and Holds 1; on a stroke with a way keeps both and moves How far to the new way's own.
  - A stroke with two chords is refused with the chords sentence; a second chord on a stroke with a way is refused with the way sentence; one chord passes.
  - The count: two strokes sharing audio, way, seed and How far count once; a muted stroke counts; a setting that would reach 49 is refused and one that reaches 48 is taken.
  - Again that leaves one pass takes the way off and says so in the result.
  - Each sentence is free of the bare word "take" and of an em-dash.
- **Verification:** the module imports nothing from React or the page.

### U4. Stroke, paint, held and saved forms

- **Goal:** A stroke carries its way through the document, the held score and a save, and a piece without one is unchanged.
- **Requirements:** R9, R20 to R23.
- **Dependencies:** U3.
- **Files:** `app/frontend/pages/live/timeline-model.ts`, `app/frontend/pages/live/arrangement.ts`, `app/frontend/pages/live/stroke-chords.ts`, `app/frontend/pages/live/regions-to-clips.ts`, `app/frontend/pages/live/saved-variants.ts`, their tests, `app/frontend/test/earlier-build.ts`.
- **Approach:** `way?` on `SampleRegion` beside `chords?`; `paintOf`, `strokeOf`, `paintMeta`, `strokeClip` and `sameStroke` learn the word; `strokeAudioIds` returns the turn list's audio for a stroke with a way (KTD7); `regionToClip` lays turns with `every` from Holds; `withVariantsHeld` makes a source for each pass id by its url and `withVariantsSaved` drops turns and pass sources and keeps the word. A held clip's `sourceId` is then a pass, so `variantOfClip` and the save read the variant and the one chord under it from the pass source's url through the reader of KTD3; held paint gains no word for it. The saved clip is on its sound even where the piece has no source for it.
- **Patterns to follow:** how `chords` travels through the same functions; the held and saved split in `saved-variants.ts`.
- **Test scenarios:**
  - A piece with no way is written byte for byte as before (the existing tests stay as they are).
  - A stroke with a way comes back through a save exactly as it was: same word, same turns, same sources.
  - A stroke on a variant with a way reads back from the held document with the same variant, and its saved clip carries the variant's paint word as before.
  - A pack sound held before its pack has arrived lays the same turns as after.
  - The saved form has no turns and no source that is a pass.
  - Opened by the earlier build's reader: the stroke plays its sound, and a save from there has no `way`.
  - A paint with chords in turn and a way is held with the chords and no way.
  - Split, duplicate and paste carry the word; a painted, recorded or merged stroke has none.
  - Two strokes with the same audio, way, seed and How far name the same sources.
  - `sameStroke` tells two strokes apart that differ only in Order.
- **Verification:** `arrangement.test.ts` and `saved-variants.test.ts` pass with their byte-for-byte cases untouched.

### U5. Readers of a stroke's audio

- **Goal:** Every place that turns a stroke's audio id into a url or a render goes through the resolver.
- **Requirements:** R24 to R26.
- **Dependencies:** U4.
- **Files:** `app/frontend/pages/live/index.tsx` (`pieceVariants`, `sampleUrl`, `strokeAudioReady`), `app/frontend/pages/live/arrangement.ts` (the amendment near line 3035), `app/frontend/audio/bounce.ts` (`playedVariants`), `app/frontend/player/piece.ts`, `app/frontend/audio/families.ts`, `app/frontend/pages/live/remote-sounds.ts` (`originOf`), `app/frontend/pages/live/use-generate.ts`, `app/frontend/agent/tools/strokes.ts` (`variantsRendered`), and their tests.
- **Approach:** KTD4. Passes are rendered in the order of their first places. The export, bounce and Merge refusals read "is any audio of this stroke still being made" from the same list. A failed pass is what a failed variant is today: the stroke's first audio in a file, silence live.
- **Patterns to follow:** how each site treats a variant id today.
- **Test scenarios:**
  - Opening a piece with a way renders each pass once and plays the listed turns.
  - A key change and a tempo change render each pass again and the turns stay.
  - Export while a pass renders is refused with the existing sentence; with all rendered, the file's passes differ where the turns do.
  - Merge of a stroke with a way prints the audio of its first place.
  - The player lays the same turns from the same saved piece, and renders passes of a pack sound after the pack arrives.
  - A follower station resolves a pass id from the score's source url with an empty registry.
  - `originOf` names a pass's kind and never null.
- **Verification:** `rg -n "variantOf\(.*\).*variantUrl|variantUrl\(" app/frontend` shows no pairing outside `factory-sounds.ts`, `way-takes.ts` and the resolver.

### U6. The agent's tools

- **Goal:** The agent can list a stroke's ways and set or clear one, and sees a stroke's way in every answer about strokes.
- **Requirements:** R28, R24, R11, R13, R15, R31.
- **Dependencies:** U5.
- **Files:** `app/frontend/agent/tools/strokes.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/agent/tools/finding.test.ts`, `app/frontend/agent/tools/every-tool.test.ts`, `app/frontend/agent/station-routes.test.ts`, `docs/agent-native.md`.
- **Approach:** `list_stroke_ways` (title "List the ways a stroke can be played", read only) and `set_stroke_way` (title "Set the way strokes are played"; `way`, `far` 0 to 1 kept to hundredths, `order`, `holds` 1 to 64, `seed`; `way: "none"` alone clears). Both are routed to the main station whole: a route is chosen by a tool's name and arguments, and a stroke's id does not say what kind its sound is. `way: "another"` does what Another way does (R31). A stroke's answer gains `way: { way, name, seed, far, order, holdsPasses, passes }` in `describeIn`. `vary_strokes` and `set_stroke_chords` go through the model for a stroke with a way: a fresh count (KTD11), the cap of R15, the way taken off under two passes (R13), a second chord and `random` refused (R11). Strokes the call did not change come back under `unchanged` with why, and a call that changes nothing makes no undo step. `DIRECT_TOOLS`, `STROKE_ID`, `STROKE_FIELDS` and `SOUND_ID` are not touched. The agent page is regenerated with `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts`.
- **Patterns to follow:** `set_stroke_chords` and `variantsRendered` in `app/frontend/agent/tools/strokes.ts`.
- **Test scenarios:**
  - Listing a file's stroke answers no families and why; a stroke with two chords answers that its chords hold the part.
  - Listing gives each way's pass count, and says where a round does not lead back into its first pass.
  - Setting a way renders, commits once and answers the stroke with its way; undo takes it off in one step.
  - `far`, `order` or `holds` alone on a stroke with no way are under `unchanged`.
  - `way: "none"` on a stroke with none is `unchanged` and makes no step.
  - At the cap the stroke is under `unchanged` with the sentence of R15.
  - The stroke changed while its passes rendered is under `unchanged` with why.
  - With no audio engine the way is taken and the answer adds the existing line that nothing sounds.
  - `vary_strokes` on a stroke with a way answers the stroke with a fresh count; one that leaves a single pass takes the way off; one at the cap is under `unchanged`.
  - `set_stroke_chords` with two steps or `random` on a stroke with a way is under `unchanged` with the way sentence.
  - The coverage words find both tools, each title is at most 50 characters, `app/frontend/agent/window-tools.test.ts` still measures under 70,000 bytes, and the welcome copy's count of tools (`welcome-copy.test.ts`) still holds.
- **Verification:** `git diff --stat docs/agent-native.md` shows only generated lines.

### U7. Generated sounds

- **Goal:** A generated sound can be played a way, in its own key.
- **Requirements:** R27, R25.
- **Dependencies:** U5.
- **Files:** `app/frontend/audio/way-takes.ts`, `app/frontend/audio/way-takes.test.ts`, `app/frontend/audio/made-sounds.ts`, `app/frontend/audio/made-render.ts`, `app/frontend/agent/tools/generating.ts`, `app/frontend/agent/tools/making.ts`, `app/frontend/pages/live/stroke-ways.ts`.
- **Approach:** KTD9. The adapter copies back `durationSec`, `skipSec` and `loopCrossfadeSec` as the engine returns them. Wherever a made sound's audio is replaced under its id (`followKey` on a key move, and `renderToKeep` for `generate_sound` with `soundId` and for `update_sound`), the passes strokes play of it are made again from the recipe as kept, with the word unchanged (KTD2). A sound that is no longer generated plays itself on every pass.
- **Patterns to follow:** `recipeInKey` in `app/frontend/audio/generated-sounds.ts`; `followKey` in `app/frontend/agent/tools/generating.ts`.
- **Test scenarios:**
  - For a generated sound of each kind the generator makes: a way's passes differ, and the pass that equals the sound is answered with the sound's own render.
  - A generated sound in a key away from the white keys moves its notes along that key.
  - A sound made by hand, and one with `source !== null`, are refused with their sentences.
  - After a key move the passes are rendered again and the stroke's turns are the same list.
  - After `update_sound`, and after `generate_sound` with `soundId`, on a sound with a way: no loaded pass is of the old notes.
  - A word whose count is now too high still renders: the pass past the last is the first.
- **Verification:** the unit can be reverted alone and U2 to U6 still pass.

### U8. The menu's Way part, Find and the page

- **Goal:** A person can set, change and clear a stroke's way.
- **Requirements:** R1 to R8, R11, R13 to R15, R17, R24, R31.
- **Dependencies:** U6.
- **Files:** `app/frontend/pages/live/stroke-menu.tsx`, `app/frontend/pages/live/index.tsx` (`giveWay`, `varyAgain`, `giveChords`, `giveRandomChords`, the passing line, the tag), `app/frontend/pages/live/stroke-variants.ts`, `app/frontend/pages/live/use-remote-presses.ts`, `app/frontend/pages/live/timeline-clip.tsx` (the stroke's sentence), `app/frontend/pages/live/use-palette-commands.ts`, `app/frontend/agent/station-routes.ts` (the `FIND` row), `app/frontend/test/stroke-menu-ways.test.tsx` (new), `app/frontend/test/stroke-menu.test.tsx`, `app/frontend/test/stroke-menu-loop.test.tsx`, `app/frontend/test/stroke-menu-merge.test.tsx`, `app/frontend/test/stroke-menu-split.test.tsx`, `app/frontend/test/command-palette.test.tsx`, `app/frontend/test/time-in-find.test.tsx`.
- **Approach:** The part is built from `MenuSection`, `MenuCells`, `MenuCell` and `MenuNote`: a family is a `MenuNote` line and each way a cell as wide as the menu. The menu takes the model's answer as props and holds no rule. Again and the chord presses of the page go through the model for a stroke with a way, and their guards compare the way. On a remote `giveWay` waits for the call's answer, ends the ask so the menu goes back to what the stroke has, and says in passing the reason of a stroke the answer lists as unchanged. When a press is committed, replaced or dropped, the audio of every pass of a way that no stroke of the piece names is forgotten from the engine (`forgetSample`) and read back from the render store when a stroke names it again. `giveWay` copies the page's stroke-change shape: remote first, render, check the piece and the stroke are as when asked, one commit, one line. New required props are added to every test that renders the menu. Per-frame values stay outside React.
- **Patterns to follow:** the Chords section of `stroke-menu.tsx`; `giveChords` in `index.tsx`.
- **Test scenarios:**
  - The part lists only ways with passes, each a row under its family's line, None first and lit with no way on, Another way beside it.
  - Each of the five sentences of R6 shows in its state, with no cells when the stroke has no way.
  - A stroke whose way is not among those listed shows None and its own way lit, with the info text of R6.
  - With a way on, the Chords part's plus cell and Random are held with the way's sentence and the chord cells still move the one chord.
  - Again on a stroke with a way commits the new variant and the recounted word in one undo step; Again that leaves one pass takes the way off and shows its line; Again at the cap is refused with the sentence of R15.
  - Each listed way pressed in turn on one stroke leaves only the last way's passes loaded, and an undo to an earlier way plays its passes again.
  - A way on: How far cells per R3 with one lit, four Order cells, four Holds cells; a Holds the menu does not offer lights none.
  - `undescribedControls(container)` is empty, and every way's info text is within 300 characters.
  - Two presses in a row: the first leaves no undo step.
  - A failed render leaves the stroke as it was and shows its line.
  - On a remote: a refused press shows the sentence and sends nothing; an accepted one sends `set_stroke_way`; one the main station answers as unchanged shows its reason and leaves no cell lit that the stroke did not take.
  - Find's command shows with one stroke selected, not with none or two, and the lit cell of the Way part has the focus once the menu is placed.
  - At 390 pixels wide with touch, the part scrolls inside the menu, no way's name is cut, and a press on a way picks it.
- **Verification:** the headless walk in the Verification Contract.

### U9. Passes, Stay, pips and the stations' number

- **Goal:** A stroke with a way shows and holds its passes through the features that already do that for chords, with no second model.
- **Requirements:** R17 to R19, R24.
- **Dependencies:** U8; #464 on main (#465 is).
- **Files:** `app/frontend/pages/live/stroke-passes.ts`, `app/frontend/pages/live/stroke-chords.ts`, `app/frontend/pages/live/regions-to-clips.ts`, `app/frontend/pages/live/saved-variants.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/agent/tools/strokes.ts`, `app/frontend/agent/tools/sounds.ts`, `app/frontend/station/compat.ts`, `app/frontend/station/compat.test.ts`, their tests.
- **Approach:** KTD7 and KTD8. What this unit reads and changes, by name, as #464's branch and main have them today:
  - from #464: `strokeTurns` (returns the way's turns, `every` from Holds), `passKey` (a pass id's key is its notes through the resolver), `playedFromNotes` and `soundCanMove` (widened to a generated sound and to a way), `roundOnPass`, `differentPasses` in the tools' answers.
  - from #465: `takesTurns` and `strokeMoves` (true where the list names more than one audio), `stayOf`, `stayPass` (the round is the list's length times Holds), `strokeAudioOnPass` (indexes the list), `PassPlays` (a field beside `step` for a pass of a way), `passCells`, `cellPlays` and the lines beside it, `stayRefusal`, `playsAsWhenAsked` (compares the way too), `strokesGivenStay`, `withVariantsHeld` (rebuilds in the order way, chords, stay).
  - `STATION_COMPAT` becomes one above main's number, in the line form the Mac build reads, and `compat.test.ts` gains a fixture stroke with the word.
  - Stay under a change of way follows R18 inside `strokesGivenWay`.
- **Patterns to follow:** `withChords` moving `stay` in `stroke-chords.ts` on #465; the fixture in `compat.test.ts`.
- **Test scenarios:**
  - A stroke with a way of four passes In turn shows four pips, and the lit one follows the list; under Mostly stays the pips count the passes the list names.
  - Stay on a pass, then Order to a list that does not name it: the stay is inside the new list.
  - The pass cells name each pass by number, and a held place shows as one cell per the strip's rule.
  - Stay on pass 3, then Order to Dealt: the same audio sounds and the clip names one source and no turns.
  - Stay, then another way: the stay is inside the new list.
  - Stay, then None on a stroke with full chance and no chords: no stay is left.
  - A way changed while Stay's audio renders: the stay is not taken.
  - A stroke at chance 0.5 uses up a place of the list on a pass it sits out.
  - `compat.test.ts`: a station of the number before does not pair, and the fingerprint covers the word.
  - A generated sound with a way has pips; one without has none.
- **Verification:** `rg -n "chords.steps.length" app/frontend/pages/live/stroke-passes.ts` shows no round worked out from chords alone.

### U10. Docs and the rehearsal's notes

- **Goal:** The feature is described where a person and the next thread will look.
- **Requirements:** R30, R29.
- **Dependencies:** U9.
- **Files:** `docs/stroke-ways.md` (new), `docs/stroke-chords.md`, `docs/stroke-passes.md`, `docs/sharing.md`, `docs/stations.md`, `docs/player.md`, `docs/generated-sounds.md`.
- **Approach:** The page says what a way is, the part's states, the orders, the cap, what is saved, what an older build drops, what a remote does, that a stroke on a variant or on one chord keeps it whole and the way plays those notes (R10), that a pass sat out still uses its place, and ends with "What nobody has heard". The pull request's body carries the Rehearsal and Rollback section below.
- **Patterns to follow:** `docs/stroke-chords.md`.
- **Test scenarios:** none: prose only. `rg -n "—" docs/stroke-ways.md` is empty, and no page names a product or compares the app with another program.
- **Verification:** every R that a person can meet has a sentence in `docs/stroke-ways.md`.

---

## Verification Contract

- `npm run check` (types and lint) clean.
- `npm test`, whole, passing. The byte-for-byte and sample-for-sample tests pass with their expectations unchanged.
- `npm run standalone` builds.
- `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` leaves no diff after U6.
- `npx vitest run app/frontend/agent/window-tools.test.ts` passes with the direct tools under 70,000 bytes.
- A headless Chromium walk of the built page, with `ambient-live.vary` = `0`, `ambient-live.start` = `plain` and `ambient-live.focus` = `off` in localStorage:
  - paint a factory phrase, open its menu, pick a way, and read the stroke's tag and pips;
  - render the piece twice and compare: the two files are the same, and they differ from the render with None;
  - save, reload, and compare the held turns before and after;
  - open the saved piece in the public player's page and compare its turns;
  - the same piece with None is byte for byte the piece saved before the way was set;
  - at 390 pixels wide with touch: the menu's Way part scrolls and picks;
  - once more with Vary at its default: a stroke on a variant takes a way, and its passes differ in the render.
- An older reader (`app/frontend/test/earlier-build.ts`) opens a piece with a way, plays it as written and saves it without the word.

---

## Definition of Done

- Every unit's tests and its Verification line pass, and the Verification Contract is clean on the final head.
- R1 to R31 each trace to a passing test or a line of the walk.
- A piece with no way is written and rendered as on main.
- No abandoned attempt is left in the diff: no unused export, no second pairing of `variantOf` with `variantUrl`, no copy of a sibling's function.
- The pin in `package.json` is a commit on `live-mix` main.
- The pull request's body says what was not applied from review, and carries the section below.
- Nothing in the diff claims how a way sounds.

---

## Rehearsal and Rollback

What a rehearsal should try, on the head as an upgrade from the live build and back:

- Sign in, open a piece saved by the live build, play it, export it: the file is the same as the live build's.
- Set a way on a stroke, save, reload: the stroke plays the same list.
- Roll back to the live build with that piece saved: it opens, the stroke plays its sound as written, and nothing errors. Save there, upgrade again: the way is gone and the piece is otherwise whole.
- Pair two stations of the new build: a way set on one shows on the other. Pair a new station with the live build's: it is told to reload and does not pair.
- Open the piece in the public player.
- The server boots and no migration runs: the change is in the page and the engine pin only.

What is lost:

- A rollback loses each stroke's way the first time the older build saves the piece. Until that save the word is still in the file.
- A Mac app built before this change no longer pairs with the site once `STATION_COMPAT` rises, until a new build of the app is made. Standing alone it plays a piece with ways as written.
- The engine pin moves with this change. Rolling back moves it back; no saved piece depends on the newer engine except through a way.
