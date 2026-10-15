---
title: Perform Drives the Visuals - Plan
type: feat
date: 2026-10-15
topic: perform-drives-visuals
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Perform Drives the Visuals - Plan

**Target repos:** `ambient-live` (this repository) and `live-mix` (the engine, pinned by commit in `package.json`). A path that starts with `live-mix/` is in that repository; every other path is in this one.

## Goal Capsule

**Objective:** Someone performing a piece in Ambient Town sees the picture go with the performance. When the music is taken down to a few sounds the picture thins out with it, when a filter closes over the mix it closes over the picture, and when the room opens the light rings on. They set nothing up for it.

**Means:** A mapping the app chooses itself, worked out in the engine's visuals from a plain reading of the performance and laid over the frame of the piece's visuals (KTD1, KTD2).

**Product authority:** Kieran, in the project thread. He asked for Perform to be linked to the visuals, "auto map them so you don't have to think about it".

**Stop conditions:** Stop and report if the mapping cannot be the identity for a piece that is not being performed, or if the engine change cannot stay inside the boundary `live-mix/src/visuals/__tests__/boundary.test.ts` holds.

**Who finishes and ships:** This thread. The `live-mix` PR is merged by this thread once its checks pass. The `ambient-live` PR moves the engine's pin, so it waits for the Deploy thread's rehearsal before it merges.

---

## Product Contract

### Summary

While a piece is performed, its whole picture follows the performance by a fixed mapping: how many sounds are in, the Tone dial and the Space dial each move the picture in their own way, over the same time the sound takes. One cell in the Visuals tab, **Follow**, switches this off and on. The agent can flip the switch and read what the performance is doing to the picture.

### Problem Frame

Perform and the visuals were built apart, and the picture answers a performance only in pieces. A visual as it is added has its Glow following the Energy dial, eight of the forty-one styles read Tone and two read Space, a visual linked to a stroke goes when its sound is taken out, and a cue flashes. Anything more is wired by hand, one knob to one dial. So a scene that takes most of the sounds out leaves the picture as full as it was, a closed filter leaves most styles as sharp as they were, and the Energy dial dims one visual where the sound has thinned to one voice. Kieran performs with the picture on a second screen, and wants going "more minimal or maximal" to show there without a map to build first.

What reaches the picture today also jumps where the sound glides: the rig reports where a move is heading, not how far it has come (`app/frontend/pages/live/perform.ts`, `PerformSnapshot.rides`), so a scene that comes in over four bars moves a knob that follows a dial at once.

### Key Decisions

- **The mapping is automatic, with nothing to set up.** (session-settled: user-directed — chosen over a map the player builds control by control, as Key Map and MIDI Map are: he does not want to think about it while performing.) Governs R1, R2, R3, R4, R5.
- **On unless switched off, with one switch.** A default picked for him, not confirmed. It is safe because a piece that is not being performed is drawn exactly as before (R7). Governs R9.
- **The switch is this browser's, not the piece's.** A default picked for him. The performance itself is this visit's and is not saved, and a piece's file stays as it is. Governs R9, R10.
- **The cell is called Follow.** The page already has a cell called Perform, in the status bar, which shows the deck. A second cell of that name beside Full, Screen, Section and Sync, which each show what they name, would be pressed to open the deck. A default picked for him.

### Requirements

**What the picture does**

- R1. While the link is on, the picture of the piece follows the performance as a whole. No visual, knob or control is mapped by hand for it.
- R2. **Fullness thins the picture.** Fullness says how far the piece stands between its barest and all of its painted sounds, however it got there: the Energy dial, a scene, or a hand. It is 0 with one painted sound left and 1 as composed. As it falls, the visuals that paint for the whole piece leave one after another, last drawn first, and the first of them never leaves. Every visual that stays, a linked one and one on a stretch too, shows less and stands further off, and the picture is less vivid.
- R3. **Tone is the same filter over the picture.** Down from the middle the fine detail of the picture goes and it dims. Up from the middle its broad light goes and the fine detail stays. Within the dial's rest (the same span as the sound's, `TONE_DEAD` in `app/frontend/audio/tone-stage.ts`) nothing is done.
- R4. **Space lets the light ring on.** Above the middle, what was on the screen stays a while, drifts outward and spreads. Under the middle, trails the piece already has are shortened.
- R5. **The Energy a style or a knob follows is the performance's.** With the link on it is the lower of the Energy dial and the fullness, so a scene or a hand that takes sounds out moves a visual that follows Energy as the dial would. At rest it is the dial, as today.
- R6. **The picture takes as long as the sound.** A scene's move takes the scene's morph, a sound brought in or out by hand takes the set's, a dial turned by hand is followed at once, and Reset takes half a second whether or not a scene was in play. A dial turned while sounds are still fading leaves their fade alone. With the link on, the three dials a style or a knob follows move the same way.
- R7. **A piece that is not being performed is drawn exactly as it is today.** Every dial at rest, no sound out and no scene in play: the frame is the same, value for value.
- R8. The mapping lies over every showing of the picture alike: the Visuals tab, the picture filling the window, the window of its own, and a style looked at alone.

**The switch**

- R9. The Visuals tab has one cell, **Follow**, for the link. It is on until someone switches it off, and the choice is kept in this browser. Off, the picture is drawn as before this change.
- R10. The window of its own follows the switch of the page that sends its frames. Nothing about the link is saved in the piece.
- R11. The cell carries an info entry that says what the link does and how it stands now. While the link is on and the performance is moving the picture, the cell is marked and its info says in one sentence what is moved and that Reset gives the picture back, so someone who adds a visual while the piece is thinned out can find why it does not show.

**The agent**

- R12. The agent switches the link with `show_visuals` and reads how it stands in every answer that reports what is shown.
- R13. `get_visuals` says what the performance is doing to the picture now: each move, how far, and what in the performance it comes from (the Energy dial, a scene, sounds taken out by hand, Tone, Space). It says so when nothing is performed and when the link is off. It answers the same whether or not a picture is being painted.
- R14. `get_state` names the link only while it is off. `get_perform` says that the picture follows the performance and where to read it.
- R15. The switch has its row in the agent's coverage, and the generated parts of `docs/agent-native.md` are written by the test that owns them.

**Honesty**

- R16. The docs of both repositories say what was measured, where, and what only an eye can judge.

### Acceptance Examples

- AE1. **Covers R2, R7.** Given a piece with three visuals for the whole piece and four painted sounds, when Energy is turned all the way down, then one visual shows, dimmer and further off, and when Energy is back at rest the frame equals the frame from before the turn.
- AE2. **Covers R3.** Given the same piece playing, when Tone is at 0, then the painted picture has less fine detail and less light than at rest, and when Tone is at 1 it has less broad light than at rest.
- AE3. **Covers R6.** Given a set that morphs over 2 bars at 120 bpm, when a scene that takes two of four sounds out is gone to, then a quarter of a second after the line the picture has moved less than half of the way, and four seconds after it has arrived.
- AE4. **Covers R9, R10.** Given Energy all the way down, when Follow is switched off, then the frame equals the frame the build before this change makes for the same performance, and the window of its own shows the same.
- AE5. **Covers R13.** Given Tone at 0 and the Visuals tab put away, when the agent calls `get_visuals`, then the answer names Tone as the cause of a softened, dimmed picture, and after `reset_performance` it says the picture is as the piece has it.
- AE6. **Covers R2, R5.** Given a visual with the knobs it is added with and four painted sounds, when a scene takes three of them out with the Energy dial at rest, then the visual's glow comes down as it does today with Energy turned all the way down, and it is still lit.

### Scope Boundaries

- Perform's deck, its dials and its tools are not changed. The deck gets no control for the picture.
- Nothing is saved in the piece, and `score.meta.visuals` keeps the keys it has.
- No style's own picture is changed. A style's id is saved in pieces and keeps its picture at rest.
- A knob that follows a dial keeps doing so, with the link on or off.

Considered and not built:

- **A map of which move does what, or an amount for the whole link.** The settled decision is that there is nothing to set up. A request for more or less of one move would change this.
- **A colour of its own for each scene.** Every colour turned round the wheel by an amount from the scene's place in the row. A scene already shows through the sounds it takes out and the dials it sets, the picture draws each sound in that sound's colour, and moving a scene in the row would recolour a performance. A request for scenes to look different from one another would change this.
- **A warm or cool tint from Tone.** Five styles already turn warmer as Tone rises, and a tint laid over them either doubles that or cancels it. Colour temperature is left to the styles that have one.
- **A `context.filter` blur.** The blur is a draw to a smaller canvas and back (KTD4), which every browser the app runs in does. Evidence that it shimmers on a real graphics card would change this.
- **The mapping kept in the app, with only the filter in the engine.** A new amount would then need no engine PR and no moved pin. Thinning has to know which visuals are linked or on a stretch, which a frame no longer says, and every other number of the picture is the engine's. Amounts that turn out to need many rounds by eye would change this.

#### Deferred to Follow-Up Work

- **A sound that goes out leaves the picture at the start of its morph.** `silentTracks` flips when a ride's target crosses zero, and the stroke then reads silent within a tenth of a second, while the sound takes bars to fade. So at the line of a morphed scene a visual linked to a stroke drops while the thinning glides. Mending it means handing the follower each track's ride as it glides. It is how the picture reads a stroke today and is not made worse here.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The mapping, its easing and the filter live in `live-mix/src/visuals`, fed plain numbers.** The app hands the desk a reading of the performance, or none while the link is off. The module is pure and imports nothing from `live-mix/src/core/perform`, which the boundary test forbids. One formula is then read by the picture and by the agent's tool. The cost is known and taken: a new amount is an engine PR and a moved pin.
- KTD2. **What the performance asks of the picture is written into the frame.** Thinning is a paint layer's `level` and `size`. Less vivid is the palette's `calm`. Ringing on is one more `trails` step, of which the stage already takes the longest. The Energy a style follows is the frame's `signals.energy`. Only what needs a pass over the finished picture is new: one optional `filter` field on `VisualFrame`. A frame is carried whole to the window of its own (`live-mix/src/visuals/line.ts`), so that window needs no change and the line's shape number stays.
- KTD3. **The filter is drawn on the canvas that is shown, after the finished picture is copied there and before the grain.** `live-mix/src/visuals/stage.ts` keeps `clean` for Trails. A filter drawn into it would be filtered again every frame.
- KTD4. **Blur is a draw to a smaller canvas and back, and one blurred copy serves all three parts.** Soft draws the copy over the picture at the amount asked. Spread adds it with `lighter`. Thin inverts the copy on its small canvas and draws it over the picture with `multiply` at the amount asked, so each pixel keeps its light times one less the broad light there: a 2D canvas has no composite that subtracts, and no pixel is read back. Dim is black laid over at the amount asked.
- KTD5. **The module eases what it is handed, by the time that really went by, each value by itself.** The eased values are the three dials and the two parts of fullness (KTD7). Each keeps the time constant it was given when its own target last changed: a quarter of the seconds the host says the move takes, as `MORPH_TIME_CONSTANTS` does for the sound. So a dial turned during a scene's morph does not end the morph in the picture. The first frame starts at its target, so a dial turned while no picture was painted does not glide in later. A value that has come within a small distance of its target is put there, so R7 holds after a Reset and not only before a first move.
- KTD6. **The app reads the performance off the rig's snapshot alone.** Which part of the snapshot changed since the last one says how long the move takes, tried in this order: the rides went from some to none (Reset, the only move that empties them: half a second); the scene changed (its morph, or half a second when it went to none); the rides changed (the set's morph); the dials changed (the dial's own glide). The snapshot is what a station in control mode is told by the main station, and what the rig keeps while the sound is off, so the picture follows there with no other path. A move made with a morph of its own cannot be told from outside and takes the scene's.
- KTD7. **Fullness is two shares multiplied, each counted above the one sound that never leaves.** Over the N tracks of `ladderOf(sounds)`: what the rides leave in is the sum of the rides, each held to 1, less 1, over N less 1; what Energy lets through is the sum of `energyOf`, less 1, over N less 1. Both are held between 0 and 1, and both are 1 where the ladder has fewer than two tracks. The keys do not count. So Energy all the way down is fullness 0 for any piece of two sounds or more, as a scene that leaves one sound is. The two are eased apart (KTD5), as the engine keeps two ride layers.
- KTD8. **Only the visuals that paint for the whole piece leave.** A visual linked to a stroke or on a stretch already comes and goes by itself, and `frameOf` leaves it out while it is not there. Ranked with the rest, the one that "never leaves" could be absent while the others are thinned to nothing. So the rank is over the paint visuals with no stroke and no stretch, in drawn order, which is the same from frame to frame and can be counted with no frame. Thinning is done where the frame is made, which still knows each visual.
- KTD9. **The switch is kept as the Section switch is, and read on unless stored off.** `readStoredSwitch(storage, key) ?? true` under `ambient-live.visuals-perform`. The desk's reader is made once, so the switch reaches it through the ref the hook rewrites on every render.
- KTD10. **No new agent tool.** `show_visuals` takes `perform`, `shown` reports `perform`, and `get_visuals` gains the reading. The tool count stays at 238, so `COUNTS.toolsOver` and `DIRECT_TOOLS` do not move.
- KTD11. **The agent's reading is where the picture is heading, worked out in the tool from the snapshot.** The desk only steps while something asks for frames, so the last painted frame is stale or absent for an agent. The reading and the frame come from the same function and agree once the easing has settled. The engine's part names fullness, Tone and Space. The tool adds what took the sounds out (the Energy dial, a scene, a hand), which only the snapshot says. Its count of visuals is the piece's that paint for the whole piece.
- KTD12. **The word "look" is not used for any of this, and the code says `perform`.** `set_visual_look` already means the palette and the grain. In docs it is "the performance in the picture". The tool's argument, the field of `shown`, the host's state and the storage key all say `perform`; only the cell's label is Follow.
- KTD13. **Tone's rest is a constant of the engine's module, held equal to the sound's by a test in the app.** The engine cannot import the app's `TONE_DEAD`.

### High-Level Technical Design

```mermaid
flowchart TB
  rig["PerformRig.snapshot<br/>(app, also on a remote)"] --> reading["Reading of the performance<br/>rides' share, Energy's share, seconds the move takes"]
  switch["Follow cell<br/>kept in the browser"] --> reading
  dials["The three dials<br/>(already handed to the desk)"] --> ease
  reading --> ease["Eased by real time, each value by itself<br/>(live-mix visuals)"]
  ease --> asked["What the performance asks of the picture"]
  asked --> frame["VisualFrame<br/>layers, palette, signals, trails, optional filter"]
  reading -. "same function, not eased" .-> tool["get_visuals reading"]
  frame --> stage["stage.paint<br/>filter after the copy, before the grain"]
  frame --> line["line to the window of its own"]
  line --> stage
```

What each part of the performance moves. The amounts are a first setting, to be tuned by eye, and each is owned by the pure module:

| From | Moves | At rest |
|---|---|---|
| Fullness falling | Whole-piece paint visuals leave from the last drawn, the first stays, all but the first gone at fullness 0. Level and size of every paint layer come down. Palette `calm` goes up. `signals.energy` is the lower of the dial and the fullness | Fullness 1: nothing |
| Tone under the middle | Filter: soft, dim. Grain comes down | Within the dial's rest: nothing |
| Tone over the middle | Filter: thin. Grain goes up | Within the dial's rest: nothing |
| Space over the middle | One trails step, with push. Filter: spread | 0.5: nothing |
| Space under the middle | The piece's own trails steps are shortened | 0.5: nothing |

### Assumptions

- On by default, one switch, kept in the browser, called Follow: picked for him and reported to him as picked.
- A style looked at alone is drawn with the performance over it, since it is already drawn with the piece's signals.
- A visual with the knobs it is added with is still lit at fullness 0. Its glow there is what Energy all the way down gives it today, and the mapping takes no glow off on top.

### Sequencing

The `live-mix` units are built first. Before the `live-mix` PR is merged, the app's units are built and walked headless (U8) against the pushed head of the `live-mix` branch, so a fault in the mapping found on the real page is mended in the same engine PR. Then the engine PR merges and the app's pin is put on the commit of `main` (U4). The app's work stands on the `main` that carries PR #482 (the Sync view and the pin at `b8c5264`), and does not rework what that PR changes.

---

## Implementation Units

### U1. The mapping, as a pure module of the engine's visuals

- **Goal:** One function turns a reading of the performance into what it asks of the picture, and another says it in plain values with their causes.
- **Requirements:** R2, R3, R4, R5, R7, R13
- **Dependencies:** none
- **Files:** `live-mix/src/visuals/perform.ts` (new), `live-mix/src/visuals/__tests__/perform.test.ts` (new), `live-mix/src/visuals/__tests__/boundary.test.ts`
- **Approach:** The reading is a plain shape defined in this file (KTD1): the rides' share, Energy's share and the seconds the move takes. The dials come as the desk already has them. The mapping follows the table in the design. Tone's rest is a constant of this file, exported (KTD13). The file goes into both lists of the boundary test.
- **Patterns to follow:** `live-mix/src/visuals/frame.ts` for a pure file's opening comment and constants with their units. `live-mix/src/visuals/__tests__/frame.test.ts` for builders and sentences as test names.
- **Test scenarios:**
  - A performance at rest asks nothing: every multiplier is 1, every offset 0, no trails, no filter.
  - Fullness 0 with three whole-piece visuals leaves the first at full share and the other two at none. Fullness 0.5 leaves the last drawn further out than the middle one.
  - One whole-piece visual never leaves at any fullness.
  - Fullness is the two shares multiplied: the rides' share at a half with Energy's at a half asks what fullness a quarter asks.
  - Tone at 0 asks for soft and dim and no thin. Tone at 1 asks for thin and no soft. Tone just inside the rest span asks for neither.
  - Space at 1 asks for a trails step and spread. Space at 0 asks for neither and shortens existing trails. Space at 0.5 leaves trails as they are.
  - The Energy asked for the signals is the lower of the dial and the fullness, and the dial itself at fullness 1.
  - Values outside 0 to 1 and values that are not numbers are held to the range.
  - The plain reading names the sounds that are in, Tone or Space as the cause of each move it reports, and reports nothing at rest.
- **Verification:** Removing any one row of the mapping fails a test that names that row.

### U2. The frame takes it, eased, and the desk hands it out

- **Goal:** `VisualDesk.frame` and `VisualDesk.sample` answer frames with the performance laid over them, moving over the time the host says.
- **Requirements:** R1, R2, R5, R6, R7, R8
- **Dependencies:** U1
- **Files:** `live-mix/src/visuals/perform.ts`, `live-mix/src/visuals/frame.ts`, `live-mix/src/visuals/desk.ts`, `live-mix/src/visuals/index.ts`, `live-mix/src/visuals/__tests__/perform.test.ts`, `live-mix/src/visuals/__tests__/desk.test.ts`, `live-mix/src/visuals/__tests__/frame.test.ts`, `live-mix/src/visuals/__tests__/line.test.ts`, `live-mix/src/__tests__/public-entry.test.ts`
- **Approach:**
  1. `DeskReading` gains one optional field for the reading. Absent or null, the desk does what it does today.
  2. The desk eases the reading and the three dials (KTD5), hands the eased dials to the follower in place of the raw ones, with Energy as R5 has it, and lays what is asked over the frame it makes.
  3. `VisualFrame` gains the optional `filter` (KTD2). The receiver's first dark frame and `sampleFrame` keep working without it.
  4. `frameOf` takes what is asked as an optional last argument and thins there, by the rank of KTD8.
  5. New exports are pinned in the public-entry test.
- **Patterns to follow:** `VisualFollower.step` in `live-mix/src/visuals/follow.ts` for easing by `went`, the time that really passed. `desk.test.ts` for `reading(more)` and `deskOf(first)`.
- **Test scenarios:**
  - Covers AE1. With no reading handed, and with a reading at rest, the frame equals today's frame for the same piece, layer for layer, palette, grain and signals included, and has no `filter`.
  - Covers AE3. A change of the rides' share with 4 seconds for the move has gone less than half of the way after 0.25 seconds and is there after 4.
  - A change with 0.08 seconds for the move is there within a tenth of a second.
  - A dial's move made during a ride's move of 4 seconds leaves the rides' share where its own easing has it.
  - The first frame after the desk is made stands at its target, whatever the reading.
  - Stepping the same reading at 60 frames a second, at 5, and with one gap of ten seconds ends at the same values.
  - After a move back to rest, the frame equals the frame at rest exactly, not nearly.
  - With a reading, the dials in the frame's signals are the eased ones. Without one, they are the raw ones as today.
  - A piece whose first drawn visual is linked to a silent stroke, with a whole-piece visual after it, at fullness 0, still has the whole-piece visual in its frame.
  - A linked visual and one on a stretch are never thinned out, and have their level and size brought down with the rest.
  - Covers AE6. A visual with the knobs it is added with, at fullness 0 with the Energy dial at rest, has the glow it has today at Energy 0, and a level above nothing.
  - `sample` lays the filter over the one style it shows.
  - A frame with a `filter` survives the line: sent and received, the field is the same.
- **Verification:** The existing exact-layer tests of `frame.test.ts` and `desk.test.ts` pass unchanged.

### U3. The stage draws the filter, and the engine's docs say so

- **Goal:** A frame's `filter` shows in every picture painted through `stage.paint`, and never compounds.
- **Requirements:** R3, R4, R8, R16
- **Dependencies:** U2
- **Files:** `live-mix/src/visuals/stage.ts`, `live-mix/browser-tests/specs/visuals.spec.ts`, `live-mix/browser-tests/harness/visuals.ts`, `live-mix/docs/visuals.md`, `live-mix/README.md`, `live-mix/.changeset/the-picture-follows-the-performance.md` (new)
- **Approach:** The stage step is as plain as it can be (KTD3, KTD4). Every number it uses comes from the frame. Canvases are made inside `createStage()`, never when the module loads. The changeset is a patch: every addition is optional.
- **Execution note:** The stage has no Node test. Prove each part of the filter in the browser spec by painting the same frame with and without it and holding the two pictures against each other.
- **Patterns to follow:** `grainOver` in `stage.ts` for work laid over the shown copy. `look()` and `measure()` in `live-mix/browser-tests/harness/visuals.ts`. `live-mix/.changeset/visuals-in-step-with-the-sound.md` for the changeset's form.
- **Test scenarios:**
  - A frame with no `filter` paints the same picture as before the change.
  - Soft: the painted picture has less difference between neighbouring pixels than the same frame without it.
  - Thin: the painted picture has less mean light than the same frame without it, and is still lit somewhere.
  - Dim: the mean light is lower by about the amount asked.
  - Spread: the mean light is not lower than without it.
  - Painting the same filtered frame thirty times with Trails on gives the same mean light on the thirtieth as on the fifth, within a small margin: it does not compound.
  - The frame the desk makes for a visual with the knobs it is added with, at fullness 0 with Tone at 0, is still lit somewhere.
- **Verification:** `live-mix/docs/visuals.md` has the new field in "What a host hands the desk" and in "Painting", and its "What is checked, and what is not" says what ran here and that no graphics card has drawn it.

### U4. The app's engine is the one that has it

- **Goal:** `ambient-live` builds against the merged `live-mix` commit.
- **Requirements:** R1
- **Dependencies:** U3, then U8's walk against the branch's head, then the engine PR merged to `live-mix` main
- **Files:** `package.json`, `package-lock.json`
- **Approach:** The pin moves in a commit of its own that names the `live-mix` commit and PR. While the app's units are built it stands on the pushed head of the engine's branch; the commit that ships names the commit of `main`. `npm run desktop:host` is run again, as the rule for a moved pin asks.
- **Test expectation:** none -- a pin and its lockfile. The whole suite running against the new engine is the proof.
- **Verification:** `npm run check` and `npm test` pass on the final pin.

### U5. The page reads the performance and hands it to the desk

- **Goal:** The desk is handed the reading of the performance whenever the link is on, on the main station, with the sound off, and on a station in control mode.
- **Requirements:** R1, R2, R6, R9, R10
- **Dependencies:** U3 (against the branch's head)
- **Files:** `app/frontend/pages/live/perform-picture.ts` (new), `app/frontend/pages/live/perform-picture.test.ts` (new), `app/frontend/pages/live/use-visuals.ts`, `app/frontend/pages/live/visuals-control.ts`, `app/frontend/pages/live/index.tsx`
- **Approach:** A pure file works the reading out of a snapshot, the one before it and the piece's ladder (KTD6, KTD7), and says what took the sounds out for the tool (KTD11). The hook keeps the switch (KTD9), puts it where the desk's reader finds it, and hands null for the reading while it is off. `VisualsControl` gains the switch, its setter, and the plain reading the cell shows (R11).
- **Patterns to follow:** `silentTracks` and `soundCells` in `app/frontend/pages/live/perform-view.ts` for reading a snapshot. The Section switch in `use-visuals.ts` for storage. `app/frontend/pages/live/perform-view.test.ts` for a snapshot built by hand.
- **Test scenarios:**
  - A snapshot as composed reads both shares 1.
  - Four sounds with two ridden out read a rides' share of a third. The same four with Energy at 0 read an Energy's share of 0. The keys ridden out change nothing.
  - A piece with one painted sound, or none, reads both shares 1 at any Energy.
  - A ride above 1 counts as 1.
  - Going to a scene reads the seconds of its own morph at the piece's tempo. A scene with no morph of its own reads the set's.
  - A snapshot whose rides changed and whose scene did not reads the set's morph. One whose dials alone changed reads the dial's glide.
  - Reset reads half a second with a scene in play, and with two sounds ridden out by hand and no scene in play. A hand that brings the last sound back in leaves its ride listed and reads the set's morph.
  - The same snapshot twice reads no new move.
  - What took the sounds out reads as the Energy dial, the scene by its name, a hand, or more than one of them.
  - The engine's rest span for Tone equals `TONE_DEAD`.
  - The switch reads on with nothing stored, off once stored off, and on again once stored on.
- **Verification:** With the switch off the desk is handed no reading, so the frame is the one the build before this change makes.

### U6. The Follow cell

- **Goal:** A person switches the link in the Visuals tab and reads there what it does and what it is doing now.
- **Requirements:** R9, R11
- **Dependencies:** U5
- **Files:** `app/frontend/pages/live/visual-browser.tsx`, `app/frontend/test/visual-browser.test.tsx`, `app/frontend/test/visual-lane.test.tsx`
- **Approach:** One more cell at the end of the row under the picture, pressed while the link is on. Its info entry says how the link stands, and while the performance moves the picture it adds one sentence from the plain reading and the way back, all within the 300 characters the tab's test holds entries to. In that state the cell carries the dot the status bar's Perform cell carries. The control literals the two test files build by hand gain the new members.
- **Patterns to follow:** The Section and Sync cells in `visual-browser.tsx`, the Sync switch's test in `app/frontend/test/visual-browser.test.tsx`, and the dot of the Perform cell in `app/frontend/pages/live/status-bar.tsx`.
- **Test scenarios:**
  - The cell is pressed when the tab opens, and its info says the picture follows the performance.
  - A press switches it off, the control hears it, and the info says the picture is as its visuals were set.
  - With the link on and a reading that moves the picture, the cell carries the dot and its info names what is moved and Reset. The entry is within 300 characters at its longest.
  - `undescribedControls(container)` is empty in all three states.
  - The row's other four cells are still there and still described.
- **Verification:** At the browser pane's narrowest the five cells fit in one row and the words before them are cut, not wrapped.

### U7. The agent flips it and reads it

- **Goal:** Whatever the cell does and whatever the eye sees of the performance in the picture, the agent has.
- **Requirements:** R12, R13, R14, R15
- **Dependencies:** U5
- **Files:** `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`, `app/frontend/agent/tools/visuals.ts`, `app/frontend/agent/tools/visuals.test.ts`, `app/frontend/agent/tools/finding.test.ts`, `app/frontend/agent/tools/perform.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/pages/live/index.tsx`, `docs/agent-native.md`
- **Approach:**
  1. The host's page state and `showVisuals` gain `perform`, and the host gains one read for the performance in the picture, beside `visualSync` (KTD11). The test host mirrors both, with the switch on.
  2. `show_visuals` takes `perform`, and `describeShown` reports it. `get_visuals` adds the reading, with what took the sounds out, and so does the `show_visuals` call that gave `perform`. The other visuals tools keep their answers short.
  3. `describeVisualsBriefly` names the link only while it is off. `get_perform`'s description gains one clause.
  4. One new row in `coverage.ts` for the cell, and the generated doc is written by its test.
- **Patterns to follow:** How PR #482 added `sync` across the same files. The Section row of `coverage.ts` for the wording of a switch kept in the browser.
- **Test scenarios:**
  - A fresh host reads `shown.perform` true. `show_visuals` with `perform: false` reads false, changes nothing of the stored piece and is no undo step.
  - Covers AE5. With Tone at 0, `get_visuals` names Tone and reports a softened, dimmed picture. After `reset_performance` it says the picture is as the piece has it.
  - With Energy at 0, four painted sounds and three whole-piece visuals, the reading says one of three shows and names the Energy dial as what took the sounds out.
  - With two sounds ridden out by hand and Energy at rest, the reading names the sounds that are out and does not name Energy.
  - A visual linked to a stroke is not in the count, and the reading says such a visual shows only while its sound does.
  - With the link off, `get_visuals` says so and reports no move.
  - The reading is the same with the Visuals tab shown and put away.
  - `get_state` has no visuals line for an empty piece with the link on, and names the link once it is off.
  - The three pinned searches of `app/frontend/agent/tools/finding.test.ts` still land on `show_visuals`, and a search in a person's words for the new switch finds it.
  - `window-tools.test.ts`, `welcome-copy.test.ts`, `coverage.test.ts` and `station-routes.test.ts` pass with no number edited by hand.
- **Verification:** `docs/agent-native.md` shows one more thing a person can do, the same count of tools, and the row for the cell.

### U8. The docs, and the picture measured

- **Goal:** Both docs describe the link, and say what was measured and what was not.
- **Requirements:** R16
- **Dependencies:** U6, U7
- **Files:** `docs/visuals.md`, `docs/perform.md`
- **Approach:** `docs/visuals.md` gets a section on the performance in the picture with the table of what moves what, the Follow cell in the tab's table, the tool rows, and the line on what is kept where. `docs/perform.md` gets a short part that points there. The built page is driven headless through `window.ambientLive.call`, and the canvas is read at rest and at each extreme, with the link on and off. The walk is made first against the engine branch's head, before the engine PR merges, and once more on the final pin.
- **Execution note:** Measure before writing the sentences that state figures. Follow the dated form of "What has been checked, and where" in `docs/visuals.md`.
- **Test expectation:** none -- prose and a measuring run. The figures go in the doc and the script stays out of the repository unless it is made a test.
- **Verification:** The doc says in one place: what ran, in which browser, on what machine, and that no graphics card, Mac or second screen has shown it.

---

## Verification Contract

| What | Where | Proves |
|---|---|---|
| `pnpm check` | `live-mix` | Types, lint with Prettier over the docs, the Node tests of U1 and U2, the build and the pack |
| `pnpm test:browser` with `LIVE_MIX_BROWSER=chromium` | `live-mix` | U3: the filter is painted, each part differs from the frame without it, and it does not compound |
| `npm run check` | `ambient-live` | Types across the page and the agent |
| `npm test`, judged by its exit code | `ambient-live` | U5 to U7, the coverage rows, the tool limits and the landing page's numbers |
| `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` | `ambient-live` | The generated parts of `docs/agent-native.md` |
| `bin/rails test`, `bin/rubocop` | `ambient-live` | Nothing on the server moved |
| `npm run standalone` | `ambient-live` | The page the Mac app shows builds on the new pin |
| `npm run desktop:host`, `npm run desktop:test` | `ambient-live` | The rule for a moved pin, and the shell still holds |
| The headless walk of U8 | `ambient-live` | AE1, AE2, AE4 and AE6 on the real page |

GitHub Actions starts no jobs on `ambient-live`, so every row for it is run by hand before the PR is called ready.

## Definition of Done

- Every requirement has a test or a measured figure that fails or changes when its behaviour is taken away.
- A piece that is not being performed draws the same frame as before, shown by a test in each repository.
- The `live-mix` PR is merged and the app's pin names its commit.
- The app's PR is open against the `main` that carries PR #482, with every check of the table run and reported, and its number, head and squash tree sent on for the Deploy thread's rehearsal.
- Both docs say what was checked and what only Kieran's eye can judge: whether the amounts are right, and how any of it looks on a real graphics card.
- No code from an approach that was tried and dropped is left in either diff.
