---
title: The Stroke Shows the Pass That Sounds - Plan
type: feat
date: 2026-10-14
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# The Stroke Shows the Pass That Sounds - Plan

**Target repos:** `kieranklaassen/live-mix` (the engine and its React kit) for U1 and U2, `kieranklaassen/ambient-live` (this repo) for U3 to U6. Each unit names its repo once, and its paths are relative to that repo.

## Goal Capsule

- Objective: a person looking at the paint field can tell, without a legend, which strokes are recordings, which are sounds that play the same on every pass, and which play differently from pass to pass, and for the last kind which pass is sounding now and which comes next. An agent reading the field is told the same.
- Means: three presentational props on the kit's `Stroke` fed from the turns a stroke's clip takes (KTD1, KTD3).
- Authority: this plan's Requirements, then the design board "Stroke Pass Marks" (https://claude.ai/artifact/C6GJm6jDALHHBZrQAoqx5W) for the look, then the code as it stands for everything a stroke already draws.
- Stop conditions: a `Stroke` given none of the new props cannot be kept to the DOM it has now; the class cannot be read from `Clip.turns` without saving something new in a piece; a settled decision turns out not to work.
- Execution profile: two pull requests. The engine's merges first and by itself. The app's moves the engine pin, so it is held for a deploy rehearsal and merges only on that rehearsal's word, after the pin move of the "ways of playing" work.
- Nobody can see a real screen or hear anything in this environment. Every claim about the look is a measurement of headless Chromium with a fallback font.

---

## Product Contract

### Summary

A stroke says what it is. A recording draws one wave and no pips. A sound the app plays from notes draws one pip when it plays the same on every pass. A sound whose passes differ draws the wave of the pass its lane is on, one pip for each different pass with the sounding one lit, and the next different pass as a thin line behind the wave. The sound list shows a pip beside the kind glyph of a sound that can move. The stroke's info text and the agent's stroke tools say the same in words.

### Problem Frame

A stroke that takes chords in turn draws the wave of the chord it starts on for as long as the piece plays, and says where it is only in a tag ("F 2/4"). Nothing on the field tells a file from a factory sound, or a stroke that will change from one that will not. Two pieces of work in progress will make far more strokes change from pass to pass (ways of playing, and a pass strip with Stay), so the field needs a mark that is read from what a stroke plays and not from which menu was used.

### Key Decisions

- **The mark is pips and waves, never the ring.** The ring already means the brush colour. (session-settled: user-approved — chosen over colouring or animating the ring: the ring is taken.) Governs R1, R2, R3, R4.
- **The class is worked out from what differs between passes, not from a setting.** A mark tied to a setting promises change that often does not happen. (session-settled: user-approved — chosen over marking a stroke as moving whenever Vary or chords are set: a varied stroke often plays its sound as listed.) Governs R5, R6, R7.
- **The built look is the design board's.** (session-settled: user-directed — chosen over floating dots or pips on the upper edge: only the lower edge collides with nothing else a stroke draws.) Governs R8, R9, R10.
- **Nothing new is saved.** The class and the sounding pass are read from `Clip.turns` each time. (session-settled: user-approved — chosen over a new paint word: two sibling pieces of work own the ways of playing and Stay, and this must sit on top of theirs.) Governs R16.

### Requirements

**The three kinds**

- R1. A stroke of a recording (a file, a take, a sound made in the app) draws one wave and no pips, as it does today.
- R2. A stroke of a sound played from notes that plays the same on every pass draws one wave and one pip.
- R3. A stroke whose passes differ draws the wave of the pass its lane is on and one pip for each different pass, with the pip of the sounding pass lit.
- R4. A stroke whose passes differ draws the wave of the next different pass as a thin line behind its wave.

**What counts as different**

- R5. Two turns of a stroke are the same pass when their audio plays the same notes, touch left out. Where the notes of either are not known, they are the same pass when they are the same audio. Different passes are numbered in the order they first come.
- R6. The pass that sounds is the turn the engine plays on the counted pass of the stroke's lane. The next is the first later turn, coming round to the start, that is a different pass. A stroke with one different pass has no next.
- R7. A sound is played from notes when it is a factory sound or a variant of one, told by its id, so it holds before a pack's sounds have arrived.

**The look**

- R8. Pips are bars 4 px wide and 3 px high on the lower edge, from the left end inside the round cap, in the stroke's ink, the unlit ones at 40 %. They narrow to 3 px and then 2 px wide before they go. A stroke shows all its pips or none, and none when it is under 14 px high, or under 18 px high where it shows its name, whose tag would lie over them.
- R9. A stroke with more than eight different passes draws eight pips, and lights the one at the sounding pass's share of the eight.
- R10. The next pass's line is 1 px of ink at 50 %, behind the halo, on strokes 30 px high and up.
- R11. The marks take no pointer and are no controls. They are faint with a stroke that is muted or sits the pass out. The wave changes with a cut, with no animation.
- R12. A stroke given none of the new facts renders the same DOM as before this work. Ghosts of proposals, a dragged sample, a take being recorded and a played section not yet kept are given none.

**Before the audio is in**

- R13. The sounding wave falls back as it does today: the first turn's wave, then the sound's own. The next line is drawn only once the next pass's own wave is in. Pips need no audio.

**In words**

- R14. The info text of a stroke with one pip says it plays the same every pass. The text of a stroke whose passes differ says how many different passes it has, that the lit pip is the one sounding, and that the thin line is the next. A recording's text gains nothing.
- R15. A row of the sound list shows one pip beside the kind glyph of a sound that can move, which today is one whose stroke can be given chords to take in turn. The row's info text names the pip.
- R16. Nothing new is kept in a piece, in a clip, on a station's line or in a proposal. Playback, export and what a saved piece carries are unchanged.
- R17. Every tool that describes a stroke says the same as the field: nothing for a recording, a count of one for a sound that plays the same every pass, and for one whose passes differ the count, which is sounding and which is next, numbered from 1 as the pips stand. A proposal says the count alone. The tools that describe a sound mark one that can move. No tool is added and no direct tool's text grows.

**Cost**

- R18. A stroke renders again only when what it shows changes: not as the playhead moves, and not on a pass that leaves it on the same turn.

### Acceptance Examples

- AE1. Covers R3, R5, R6. A stroke with chords `[0, 2, 0, 3]` changing every 2 passes has four turns and three different passes. On counted pass 0 the first pip is lit and the next is the second. On pass 4 the first pip is lit again and the next is the third. On pass 6 the third is lit and the next is the first. Its chord tag still counts turns ("3/4" on pass 4).
- AE2. Covers R2, R5. A stroke with two chords where the library cannot put the sound on the second plays two audio ids with the same notes. It has one pip and no next line.
- AE3. Covers R1, R7. A take has no pips. A factory sound laid with Vary at 0 has one pip, before and after its pack arrives.
- AE4. Covers R8. A moving stroke 80 px high and 60 px long has no room between its round caps for its pips, and draws none. Its info text and `list_strokes` still say its passes differ.
- AE5. Covers R13. With the audio not started, a stroke with chords draws its sound's own wave, its pips, and no next line.

### Scope Boundaries

- The marks read `Clip.turns` as it is written today, for chords by pass. The ways of playing and Stay are other work. This plan gives each of them one function to change (KTD4).
- A made or generated sound has notes in its recipe and gets no pip here. Widening R7 belongs with the work that lets such a sound be played another way.
- The kind glyph also stands in the brush readout, the device strip and the perform deck. Only the sound list gets the pip.
- Considered and not built: a kept answer for the wave paths of each turn, so the frame a lane comes round builds no path. A turn changes once a pass and a zoom step already builds every stroke's paths. A measurement showing a dropped frame at the wrap would change the call.
- Considered and not built: slicing a turn's wave by that audio's own length. Every turn of a clip has its sound's length today, and the ways of playing keep it so by their own rule. Turns of unequal length would change the call.
- Considered and not built: pips at a smaller size for tall, short strokes (AE4). The board shows them going, and the words still tell the class.

### Sources

- The ideation page, idea 4: `/mnt/project-files/ambient-live/ideation/2026-10-14-note-generators-ideation.html`.
- The design board: https://claude.ai/artifact/C6GJm6jDALHHBZrQAoqx5W.
- `docs/stroke-chords.md`: which chord sounds on a pass, and the tag.
- `docs/preloading.md`, "Variants of a factory sound": when a variant's wave is in.
- `docs/info-view.md`: what an entry may say and how long it may be.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The engine answers "which different source" with the host's own test of sameness.** Two functions join `src/core/clips/turns.ts`: one gives, for each turn, which of the different sources it plays and how many there are, and one gives the next turn that plays another. Both take an optional key function over a source id, and compare ids when it is left out. The engine knows nothing of notes, so the app passes a key that is the audio's notes (R5). Instantiates the second Key Decision for R5 and R6. (session-settled: user-approved — chosen over marking a stroke as moving whenever Vary or chords are set: a varied stroke often plays its sound as listed.)
- KTD2. **`Stroke` stays presentational.** It takes `turns` (how many different passes: left out for a recording, 1 for a sound that plays the same), `turn` (the lit one, from 0) and `next` (the peaks of the next pass). It never sees a clip, a pass or a sample. Each new prop is destructured, so none reaches the root as an attribute. Instantiates the first Key Decision for R1 to R4. (session-settled: user-approved — chosen over colouring or animating the ring: the ring is taken.)
- KTD3. **The board's numbers live in `stroke-math.ts` as one pure function.** It gives the pips' rectangles for a count, a lit index, a width and a height, or none. The first pip starts 3 px past where the round cap is 2 px above the lower edge, so "too short" is measured between the caps (R8). The next line is the outline `strokeWavePaths` already builds, from other peaks, in a `useMemo` of its own, so a pip that moves builds no path. Instantiates the third Key Decision for R8 to R10. (session-settled: user-directed — chosen over floating dots or pips on the upper edge: only the lower edge collides with nothing else a stroke draws.)
- KTD4. **One pure module in the app is read by the field, the info text and the agent.** `pages/live/stroke-pass-marks.ts` gives a stroke's round (its different passes) and what it shows on a counted pass. It reads the turns from one function, `strokeTurns(region)`, lifted out of `regionToClip`, which then calls it. The ways-of-playing work changes that function and the marks follow. The Stay work changes the one place in the module that asks which turn a pass is on. Instantiates the fourth Key Decision for R16. (session-settled: user-approved — chosen over a new paint word: two sibling pieces of work own the ways of playing and Stay.)
- KTD5. **Two memos, and primitives to each stroke.** The round of every stroke is worked out when the strokes or the packs change. What each shows is worked out when a lane's pass moves, from the `lanePasses` text that `sittingOut` and `chordTags` already read. The field hands each `TimelineClip` numbers and the peaks objects `sampleInfo` already holds, so the `memo` on `TimelineClip` holds for a stroke whose turn did not change (R18).
- KTD6. **The notes of an audio id are kept once known.** `variantNotes` runs the variation and writes a text on every call. The module keeps the answer per id and never keeps a null, so a pack that arrives later is read then.
- KTD7. **The agent reads it in the answer, under one key that explains itself.** `describeIn` adds `differentPasses`, an object with `count` and, for a stroke whose passes differ, `sounding` and `next`. The key is absent for a recording. No description changes: the direct tools' text has 79 characters left and `list_strokes` is one of them.
- KTD8. **The pin is the head of the engine's `main` at the moment the pull request is named for the rehearsal, and stays unpushed until then.** That commit holds the merge of U1 and U2 and is never behind the commit ambient-live's `main` pins at that moment. A pin is never a branch commit, and the engine's `main` can move under a pin move that was proved. Where ambient-live's `main` already pins a commit that holds the merge, the three pin lines stay as they are.

### High-Level Technical Design

```mermaid
flowchart TB
  R[stroke on the field] --> T[strokeTurns: the turns its clip takes]
  T --> N[notes key per audio id, kept once known]
  N --> D[round: which different pass each turn is, and how many]
  P[lanePasses text: a lane's counted pass] --> S
  D --> S[shown on this pass: count, lit, the next's number, sounding audio, next audio]
  S --> F[Timeline: peaks of the sounding audio and of the next, by id]
  F --> C[TimelineClip: slices both to one pass]
  C --> K[Stroke: turns, turn, next]
  D --> I[strokeNotes: the info sentence]
  S --> A[describeIn: differentPasses]
```

The round is made when strokes or packs change. Everything under "shown on this pass" is made when a lane's pass moves.

### Assumptions

- The pip in the sound list means "a stroke of this can move", so it tells rows of one tab apart: a pad or a phrase that takes chords has it, a kit and a sound made of another's audio do not. A stroke of a kit still has its one pip, since it is played from notes and plays the same every pass. The ways-of-playing work widens the list's test with its own.
- A stroke too low or too short for its pips, or drawn as a bare place far outside the pane, says its class only in words.
- For chords the next line may show little: a pad moved a third up has nearly the same envelope, and the line sits behind the wave. The pips carry the change there. The line earns its place once passes differ by their rests and entries.
- The chord tag keeps counting turns beside pips that count different passes (AE1). The info text gives the count of different passes, so the two numbers are each explained.
- A stroke's info entry is already longer than the box `docs/info-view.md` names, before any note (the select tool's own text runs to about 460 characters on `main`). This work adds one short sentence and does not bring the entry inside the box.
- A remote station draws the marks with no change on the line: the main station already says a look for every source of the score, and every turn's audio is a source.

### Sequencing

U1 and U2 are the engine's pull request, U1 first. U3 needs that pull request merged, since the pin names its commit on `main`. U4, U5 and U6 need U3 and are independent of each other. The app's pull request merges after the pin move of the ways-of-playing work, so `strokeTurns` is lifted from `regionToClip` as it stands on ambient-live `main` then, and U3's byte-for-byte check is against that.

---

## Implementation Units

### U1. The engine says which different source a turn plays

- **Repo:** `kieranklaassen/live-mix`
- **Goal:** two pure functions beside `turnOnPass` that a host draws from (KTD1).
- **Requirements:** R5, R6.
- **Dependencies:** none.
- **Files:** `src/core/clips/turns.ts`, `src/core/clips/index.ts`, `src/core/clips/__tests__/turns.test.ts`, `src/__tests__/public-entry.test.ts`, `docs/concepts/time.md`.
- **Approach:**
  1. Add a function that walks `turns.sourceIds`, keys each id, and returns for each turn the number of its different source in order of first appearance, with the count.
  2. Add a function that takes a counted pass and returns the index of the first later turn, coming round, whose key differs from the sounding turn's, or null.
  3. Clamp and floor the pass as `turnOnPass` does, and use `turnLength` for `every`.
  4. Export both and pin the names where the entry's names are pinned.
- **Patterns to follow:** `turnOnPass` and `clipSourceOnPass` in the same file, and the sentence names of `turns.test.ts`.
- **Test scenarios:**
  - Turns `a a b a c` give three different sources, numbered 0 0 1 0 2.
  - With a key that maps `a` and `b` to one text, the same turns give two, numbered 0 0 0 0 1.
  - With `every` 4 and turns `a b c d`, passes 0 to 3 all have turn 1 as their next, and pass 12 has turn 0.
  - Turns `a a b a c` on the pass of turn 2 have turn 3 as their next, and on the pass of turn 4 have turn 0.
  - With a key that maps `a` and `b` to one text, turns `a b c` on the pass of turn 0 have turn 2 as their next, and turns `a b` have none.
  - Turns that are all one source have no next.
  - An empty list gives a count of 0 and no next, and a pass before the first or one that is no number is the first.
- **Verification:** the new tests pass and fail when either function is made to compare ids alone under a key.

### U2. The kit's stroke draws pips and the next pass

- **Repo:** `kieranklaassen/live-mix`
- **Goal:** `Stroke` draws the marks of R2 to R4 from three props, and nothing new without them (KTD2, KTD3).
- **Requirements:** R1, R2, R3, R4, R8, R9, R10, R11, R12.
- **Dependencies:** none in code. It ships in the same pull request as U1.
- **Files:** `src/react/components/Stroke.tsx`, `src/react/components/stroke-math.ts`, `src/react/components/index.ts`, `src/react/styles.css`, `src/react/__tests__/Stroke.test.tsx`, `src/react/__tests__/stroke-math.test.ts`, `src/react/__tests__/ssr.components.test.tsx`, `src/react/__tests__/entry.test.ts`, `docs/react.md`, `playground/src/video-kit.tsx`, `.changeset/a-stroke-shows-its-passes.md`.
- **Approach:**
  1. In `stroke-math.ts`, add the pip function of KTD3 with the board's numbers: bar sizes 4, 3 and 2 px wide with gaps 2, 2 and 1 px, 3 px high, the first bar 3 px past the cap's inset at a depth of 2 px, none under 14 px high or under 18 px with a name, eight at most, and the lit bar for more than eight different passes at the sounding pass's share of eight.
  2. In `Stroke.tsx`, destructure the three props. Draw the next line first in the svg, only with `turns` above 1, `next` given and a height of 30 px or more, from `strokeWavePaths` with the stroke's own repeats, phase, fades, gain and reversal, in its own memo.
  3. Draw the pips after the automation line and before the grips.
  4. Add the classes for the pips, the lit pip and the next line to `styles.css`, reading only variables the stroke already declares.
  5. Add three strokes to the playground page that shows strokes: one pip, four pips with the second lit and a next line, and one too short for its pips.
  6. Write the changeset as a patch, ending with the sentence that a stroke given none of the three is drawn as it was.
- **Execution note:** before changing `Stroke.tsx`, record the markup of a plain stroke, a looping one and a faded, automated, selected one from the unchanged component, and hold the changed component to those strings.
- **Patterns to follow:** the phase change to `Stroke` (`.changeset/a-stroke-that-begins-partway.md` and its seven files), `capInset` for the round end, and the as-it-always-did test in `stroke-math.test.ts`.
- **Test scenarios:**
  - Covers AE3. A stroke with no `turns` has the markup recorded before the change, in each of the three recorded states.
  - A stroke with `turns` 1 has one pip, lit, and no next line even when `next` is given.
  - A stroke with `turns` 4 and `turn` 1 has four pips with the second lit.
  - Heights 13 and 14 px: no pips, then pips. Heights 17 and 18 px with a name: no pips, then pips. Heights 29 and 30 px with `next`: no line, then a line.
  - A stroke 40 px high narrows its eight pips from 4 px to 3 px to 2 px as it shortens, and then has none, at the widths the function's own arithmetic gives.
  - Covers AE4. A stroke 80 px high and 60 px wide with `turns` 4 has no pips.
  - Twelve different passes draw eight pips, with the first lit on pass 0 and the eighth lit on pass 11.
  - The next line's path equals the wave outline of the same stroke given the next peaks, with the stroke's phase and reversal.
  - A `turn` change alone leaves the three wave paths the same strings.
  - None of the three props appears as an attribute of the root.
- **Verification:** `pnpm check` passes. The playground page, shot in headless Chromium at 2x, matches the board's Main and Small boards for the three strokes.

### U3. The app's pin, and one module for a stroke's passes

- **Repo:** `kieranklaassen/ambient-live`
- **Goal:** the app runs on the engine that has U1 and U2, and has the pure module of KTD4 and KTD6.
- **Requirements:** R5, R6, R7, R16.
- **Dependencies:** U1 and U2 merged on the engine's `main`.
- **Files:** `package.json`, `package-lock.json`, `app/frontend/pages/live/stroke-pass-marks.ts`, `app/frontend/pages/live/stroke-pass-marks.test.ts`, `app/frontend/pages/live/regions-to-clips.ts`, `app/frontend/pages/live/regions-to-clips.test.ts`.
- **Approach:**
  1. Replace the bare sha in the three places it stands with the commit KTD8 names, remove the engine's package and install again.
  2. Lift the turns out of `regionToClip` into `strokeTurns(region)`, with `regionToClip` calling it, so its output is byte for byte what it was.
  3. In `stroke-pass-marks.ts`: whether a sound is played from notes (R7), the kept notes key (KTD6), a stroke's round, and what it shows on a counted pass: the count, the lit pass, the number of the next different pass, and the audio that sounds and the audio that is next as sample ids.
- **Execution note:** keep the pin move in the working tree and unpushed until the pull request is named for the rehearsal, and read the engine's `main` again just before (KTD8).
- **Patterns to follow:** `stroke-chords.ts` for a pure module with its header comment, and `strokeSounds` in `audio/passes.ts` as the one function the field and the agent both ask.
- **Test scenarios:**
  - Covers AE1. Chords `[0, 2, 0, 3]` every 2 on a factory sound that takes them: three different passes, and the lit and next passes of passes 0, 4 and 6 as the example says.
  - Covers AE2. Two turns whose notes are equal under different ids: one different pass. The test throws when the bank has no such sound, and a mocked stand-in covers the case whatever the bank holds.
  - Covers AE3. A take and a file are recordings. A factory sound with no chords has one pass. A factory id whose sound is not known yet still counts as played from notes, and its turns are compared by id.
  - A notes key that was null is asked again and kept once it answers.
  - `regionToClip` gives the clips it gave, for a stroke with chords, with one chord, with `every` 1 and with none.
- **Verification:** `npm run check` and the new tests pass. The clips of a piece with chords are the same objects' worth of JSON before and after.

### U4. The field draws the sounding pass

- **Repo:** `kieranklaassen/ambient-live`
- **Goal:** each stroke on the field is given its count, its lit pass, the sounding wave and the next (KTD5).
- **Requirements:** R1, R2, R3, R4, R12, R13, R14, R18.
- **Dependencies:** U3.
- **Files:** `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/timeline.tsx`, `app/frontend/pages/live/timeline-clip.tsx`, `app/frontend/pages/live/timeline-clip.test.ts`, `app/frontend/test/stroke-pass-marks-field.test.tsx`, `app/frontend/test/paint-toolbar.test.tsx`, `app/frontend/test/playhead.test.tsx`, `docs/stroke-chords.md`, `docs/preloading.md`, `README.md`.
- **Approach:**
  1. In `index.tsx`, beside `chordTags`: a memo of each stroke's round on the strokes and the packs' arrival, then a memo of what each shows on the `lanePasses` text, read by `passes.get(region.sampleId) ?? pass`.
  2. Pass the map to `Timeline`. `strokePeaks` takes the sounding audio and keeps its fallback (R13). The next peaks are the next audio's own or nothing.
  3. `TimelineClip` takes the count, the lit pass and the next peaks as props, slices the next peaks as it slices the wave, and hands `Stroke` the three props. It adds `data-passes` and `data-pass` beside `data-chord`.
  4. `strokeNotes` takes the count and adds the sentence of R14. The `title` gains nothing.
  5. Proposals, the dragged stroke, the take being recorded and the kept ghost are left as they are (R12).
- **Patterns to follow:** `chordTags` and `sittingOut` in `index.tsx`, and `test/seed-and-passes.test.tsx` for a `TimelineClip` rendered alone.
- **Test scenarios:**
  - Covers AE1. A field given the map for a chord stroke draws three pips with the lit one of the pass, and the wave of the sounding audio's peaks.
  - Covers AE5. With no peaks for any turn, the stroke draws its sound's wave and its pips, and no next line.
  - A next audio whose peaks arrive draws the line on the next render.
  - A stroke of a take renders the markup it rendered before this work, held against a string recorded from the unchanged component.
  - `strokeNotes` of a file is still empty. Of a factory stroke it ends with the same-every-pass sentence. Of a stroke with three different passes it names three.
  - The same-every-pass sentence is one sentence of at most 40 characters, and the differing-passes sentence one sentence of at most 100. A stroke's other notes are what they were.
  - Integration: as the playhead store moves within a pass, no stroke renders. When the pass moves on and a stroke with `every` 4 stays on its turn, that stroke does not render.
  - `undescribedControls` is empty for a field with all three kinds.
- **Verification:** the app's whole test run passes with exit code 0. In a static build in headless Chromium, a stroke given chords shows its pips, the lit pip moves when the pass is set forward, and the picture of a field of files and takes is the same as on `main`. With the audio started on a stroke of a pad given chords in turn, the same pass reads the next line's path and the sounding wave's path on each pass of the round, and the report states in how many columns the line stands at least 1 px clear of the wave.

### U5. The sound list's pip

- **Repo:** `kieranklaassen/ambient-live`
- **Goal:** a row of a sound that can move carries a pip beside its kind glyph (R15).
- **Requirements:** R15.
- **Dependencies:** U3.
- **Files:** `app/frontend/pages/live/sample-browser.tsx`, `app/frontend/entrypoints/application.css`, `app/frontend/test/sample-browser-pass-pip.test.tsx`.
- **Approach:**
  1. Add to the module of U3 whether a sound can move: it has two or more chords to stand on, kept per sound once known.
  2. After the kind glyph of such a sound, draw a 4 by 3 px mark that is hidden from the accessibility tree and takes no pointer.
  3. Add its words to the row's `marks`, so the row's info text names it.
- **Patterns to follow:** the file-tag dots of the same row and their test, `test/sample-browser-file-tags.test.tsx`.
- **Test scenarios:**
  - A factory sound that takes chords has the pip after its kind glyph, and its info text names it.
  - A factory sound played on a kit, a local file, a take and a made sound have none, and their info text is what it was.
  - `undescribedControls` is empty for the list.
- **Verification:** the new test passes, and the row tests that exist pass unchanged.

### U6. The agent is told the same

- **Repo:** `kieranklaassen/ambient-live`
- **Goal:** every stroke tool's answer carries what the field draws (KTD7).
- **Requirements:** R15, R17.
- **Dependencies:** U3.
- **Files:** `app/frontend/agent/tools/strokes.ts`, `app/frontend/agent/tools/strokes.test.ts`, `app/frontend/agent/tools/proposals.ts`, `app/frontend/agent/tools/proposals.test.ts`, `app/frontend/agent/tools/sounds.ts`, `app/frontend/agent/tools/sounds.test.ts`, `app/frontend/agent/coverage.ts`, `docs/agent-native.md`, `docs/stroke-chords.md`.
- **Approach:**
  1. `describeIn` asks the module of U3 with the pass it already reads for chords and chance, and adds `differentPasses`.
  2. `describeSound` adds one key, present only when true, for a sound that can move.
  3. `describeProposal` keeps the count and drops `sounding` and `next`.
  4. Add one read row to the Painting group of the matrix for `list_strokes`, with the command's own words kept out of its `action`, and bring the chords row's note in line.
  5. Regenerate `docs/agent-native.md` with its documented command.
- **Patterns to follow:** `describeChance` and `describeChords` in the same file, and the test that holds `soundsThisPass` to the field's own function.
- **Test scenarios:**
  - A stroke of a file or a take has no `differentPasses`. A factory stroke has a count of 1 and nothing else.
  - Covers AE1. Chords `[0, 2, 0, 3]` every 2: count 3, and sounding and next 1 and 2 on pass 0, 1 and 3 on pass 4, 3 and 1 on pass 6.
  - For every stroke of a mixed field at several passes, what the tool says equals what the module gives.
  - A sound on a lane of its own length is told by that lane's pass.
  - A proposal of a factory sound says a count and neither position.
  - `list_sounds` marks a sound that takes chords and leaves a kit and a file unmarked.
  - The matrix row's own words find `list_strokes`.
- **Verification:** `app/frontend/agent` tests pass, with `window-tools.test.ts` unchanged and the direct tools' text no longer than on `main`.

---

## Verification Contract

| Where | Command | Proves |
|---|---|---|
| live-mix | `pnpm check` | typecheck, lint, every test, the build and the pack for U1 and U2 |
| live-mix | the playground's stroke page shot in headless Chromium | the three example strokes against the board |
| ambient-live | `npm run check` | the app's types on the new engine |
| ambient-live | `npm test`, reading its exit code | every unit and component test, run alone and not beside a build |
| ambient-live | `npx vitest run app/frontend/agent/window-tools.test.ts` on the head joined with `main` | the direct tools' text is under its cap |
| ambient-live | `npm run standalone` | the page builds |
| ambient-live | a headless Chromium pass over the static build | pips, the lit pip moving with the pass, and files and takes drawn as on `main` |
| ambient-live | the same pass with the audio started on a pad given chords in turn | a count of the columns where the next line stands 1 px or more clear of the sounding wave, reported beside the pips' result and not a gate |
| ambient-live | the same pass with every stroke of one lane given chords in turn, on the head and on `main` | the longest frame as the lane comes round, reported and not a gate. A frame over budget on the head alone reopens the kept-paths call |
| both | a read of every added line, with a search for the names the project's wording rule lists | no product, maker or other program is named or compared to |

GitHub Actions starts no jobs on ambient-live, so its commands are run locally and the pull request merges with its checks not run. On live-mix Actions runs `pnpm check`.

## Definition of Done

- U1 and U2 are merged on live-mix `main` with `pnpm check` green there.
- The app's pull request pins the commit KTD8 names, passes every row of the Verification Contract locally, and is merged on the deploy rehearsal's word.
- A `Stroke` given none of the new props, and a field of recordings, are shown by a test to be what they were.
- Every added test was seen to fail without its change. Each test that holds something to what it was (the plain `Stroke` markup, a take on the field, the clips of `regionToClip`, the rows without a pip) was seen to fail on a build that leaks a mark there.
- No abandoned attempt is left in either diff, and neither diff names a product or compares the app to another program.
- The reports say plainly that nothing was seen on a real screen or heard.
