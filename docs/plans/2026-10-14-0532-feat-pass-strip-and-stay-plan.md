---
title: Listen, Then Keep - The Pass Strip and Stay - Plan
type: feat
date: 2026-10-14
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Listen, Then Keep - The Pass Strip and Stay - Plan

## Goal Capsule

- **Objective:** A person can see what a stroke will play on its coming passes, hear any one of them, and keep the stroke on the one that sounds right, so that "set amounts blind, lay a stroke, press Again and hope" becomes "listen, then keep".
- **Means:** A pure model says what each counted pass of a stroke plays (KTD1). Stay is one number in the stroke's paint, and the clip the engine plays is written out for it, so nothing in the engine, the export or the player changes (KTD2, KTD3). The strip is a section of the stroke's menu built from the menu's own parts (KTD5).
- **Authority:** the owner's request ("implement all of these", idea 5 of the note generators page), then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are picks the owner has not confirmed, and a word from the owner outranks them.
- **Stop conditions:** stop and report if Stay cannot be had without a change to `live-mix`, if a piece with no Stay would be written differently by a single byte, or if a build from before this one could not open, play, export and save a piece that carries the word.
- **Execution profile:** one pull request in `ambient-live` from main, no change to `live-mix` and no move of the engine's pin, every check run locally because GitHub Actions starts no jobs on this repository.
- **Who finishes:** the pull request is made ready and HELD for the deploy rehearsal, since a saved piece carries a new word. Listening by ear is the owner's: nothing in this area has been heard by anyone.

---

## Product Contract

### Summary

The menu of a stroke gets a Passes section: the passes the stroke is coming to, as cells that say in a word or two what each plays, with the same passes in a row folded into one cell. A press on a cell plays that pass once beside the piece. Stay keeps the stroke on the picked pass: it then plays that, every pass, until Stay is pressed again. An agent can list a stroke's passes, play one and set Stay.

### Problem Frame

A stroke can move from pass to pass in two ways today: it takes chords in turn (`chords` in its paint), and it is left to chance (`chance` on its clip). Both are decided by the counted pass and the piece's seed, so what pass 9 plays is known before it sounds. Nothing shows it. The stroke's tag names the chord of the pass that is playing and the stroke is drawn faint on a pass it sits out, and that is all: to hear the third chord a person waits for it, and a pass that sounded right cannot be kept. The ways of playing that another thread is building write the same `Clip.turns`, so they will have the same gap.

### Key Decisions

- **Stay keeps what a pass plays, and the stroke then sounds on every pass.** A stroke left to chance that stays no longer sits passes out: "plays it every time" is the request's own wording, and a kept pass that sat out half the time would not be kept. Governs R6, R7.
- **Only a pass that sounds can be kept.** Keeping a pass the stroke sits out would be Mute under another name. Governs R8.
- **A cell is a run of passes that play the same, not always one pass.** The request folds passes that are the same into one cell. Folding runs keeps the cells in the order they will sound. Governs R2, R3.
- **The strip looks as far ahead as eight cells need.** With chords that last four passes each, the next eight passes hold two chords of four, and the person could neither hear nor keep the other two. Governs R2.
- **The strip is in the stroke's menu.** The row over the field has no room for eight cells (it is held to a fixed height by its width), the menu is where a stroke's Randomize and Chords already are, and it is the one place a stroke's settings are reached at every screen size and in focus mode. Governs R1.

### Requirements

**Seeing the passes**

- R1. The menu of a stroke has a Passes section. It is there for every stroke, on every screen size and in focus mode, and it is reached as the menu is: a right-click, a finger held on the stroke, Chords on the selected stroke's row, and Find.
- R2. The section shows the passes the stroke is coming to as cells, in the order they will sound, starting at the pass its own lane is on. Passes in a row that play the same are one cell. There are at most eight cells, and the look ahead stops where the stroke has come round or after 64 passes.
- R3. A stroke that plays the same on every pass shows one cell that says "every pass". That is a stroke of a file, a take or a made sound with no chance, and a stroke of a factory sound with no chords and no chance.
- R4. A cell says which passes it is, as the screen numbers them (from 1), and what the stroke plays there: the chord's name for a stroke that takes chords in turn, "plays" for one that has none, "sits out" for a pass a stroke left to chance sits out. Its Info text says the same in a sentence, with the chord as steps from the sound's own ("a third up").
- R5. The pass counted is the stroke's lane's own: the piece's loop, or the sound's own length where Repeats gave it one. The pass "that sounds" is the one under the playhead.

**Hearing and keeping**

- R6. A press on a cell that sounds plays that pass's audio once beside the piece, at the preview volume, from where the stroke enters its sound, and picks the cell. A cell that sits out can be picked and plays nothing; its Info text says why.
- R7. Stay keeps the stroke on the picked cell's pass: it then plays what that pass plays on every pass, and sounds on every pass. With no cell pressed the picked cell is the one that sounds now. Stay pressed while the stroke stays on the picked cell lets it move again. Each press is one undo step, and a line says what the stroke now does.
- R8. Stay is refused, with a line that says why, for a pass the stroke sits out and for a stroke that plays the same on every pass.
- R9. A stroke that stays says so where it shows what it plays: its tag reads the chord and "stays", it is never drawn faint, and its Info text and the Passes section's aside name the kept pass.
- R10. Again, a change of the stroke's chords, a move, a split, a copy and a duplicate keep Stay. A stroke that no longer has anything that moves (its chords taken off and its chance set to every pass) has no Stay any more.
- R11. A merge prints what a staying stroke plays, as it prints the first pass of any other.

**What a piece carries**

- R12. A saved piece says Stay as one number in the stroke's paint, `stay`, the counted pass kept, beside `chords` and `variant`. Everything else about the stroke is saved as it is today: its clip on its sound, its chance on its clip, no turns, no source for a chord.
- R13. A piece with no Stay is written byte for byte as before, and reads as before.
- R14. A build from before this one opens, plays, exports and saves a piece that carries the word. It plays the stroke as it moves, and a piece it opens and saves comes back without the word on any stroke (measured against 301cc25 in review).
- R15. An export, the player and another station play a staying stroke as the page does, with no change of their own.

**An agent**

- R16. Three tools, each found with `find_tools` and run with `use_tool`: one lists a stroke's passes as the section shows them, one plays a pass, one sets or lifts Stay for strokes. Nothing is added to `DIRECT_TOOLS` and no direct tool's text grows.
- R17. Each has a row in the parity matrix whose words find it, and `list_strokes` answers say which pass a staying stroke stays on.
- R18. On a remote station Stay goes to the main station, as the chords of a stroke do.

**Everything else as it was**

- R19. Every new control has Info text of its own, and the tests that hold a menu to it stay at none missing.
- R20. Nothing is named after a product, a brand, a maker, an artist, an album or a track, and nothing is described by comparison with another program.

### Acceptance Examples

- AE1. A pad with chords Am, F, C, G every 4 passes, the piece stopped: four cells, "1-4 Am", "5-8 F", "9-12 C", "13-16 G". A press on "9-12 C" plays the pad on C once. Stay: the tag reads "C stays", and passes 1, 5 and 13 all play C.
- AE2. A stroke of a file with chance 1 in 2: cells alternate between "plays" and "sits out" as the seed gives them, up to eight. Stay on a cell that plays: the stroke sounds on every pass and is never faint. Stay again: it sits out the same passes as before.
- AE3. A stroke of a take with no chance: one cell, "every pass", and Stay is held with the reason.
- AE4. The piece of AE1, saved, opened by this build: the tag reads "C stays" and the clip plays C. The same text read by the frozen earlier build: four chords in turn, as before Stay.

### Scope Boundaries

- No change to `live-mix`: no new props on its `Stroke`, no new engine field, no move of the pin.
- No wave in a cell. The request's drawing has one, and the pips and waves on the stroke are another thread's.
- No strip standing open over the field or in the bottom bar. That is a change of looks, which goes on a design board first.
- No key for Stay, and none on the Push or in focus mode's bar.
- Considered and not built: keeping a pass the stroke sits out (it is Mute). Evidence that would change it: the owner asking for a stroke kept silent.
- Considered and not built: a pass's audio played inside the piece, by jumping the transport to it. Lanes of unequal length are on different passes at once, so a jump lands only one lane. The owner hearing a pass alone as not enough would change it.

### Deferred to Follow-Up Work

- A cell's wave, and the strip shown on the stroke itself, once the sibling thread's `Stroke` props exist.
- "2 notes resting", "one fewer" and the other words of the request's drawing: they describe ways of playing, which arrive with the other thread's `Clip.turns` and read into this section through KTD1's one function.

### Assumptions

- A cell's main word is the chord's name ("Am"), as the stroke's tag has it, and "a third up" is in its Info text. The request's drawing has the steps as the word.
- The strip looks ahead to eight cells, not eight passes, where passes fold.
- The section is in the stroke's menu and nowhere else.
- A staying stroke left to chance sounds on every pass.
- Hearing a pass is its audio alone, once, beside the piece.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **One pure function says what a stroke plays on a counted pass**, in a new `pages/live/stroke-passes.ts`: the audio (a sample id) and whether it sounds. The strip, Stay, the tag and the agent all read it. Today the same two questions are asked in five places (`chordTurnOnPass`, `strokeSounds`) and a way of playing will add a third rule. The function reads the stroke's chords and chance, which is what the turns of its clip are made from.
- KTD2. **Stay is `stay?: number` on `SampleRegion`, and the held clip is written out for it.** `strokeAudioIds` gives a staying stroke the one audio of its kept pass, so `regionToClip` names that as `sourceId` with no `turns`, and `strokeClip` leaves `chance` off the clip. The engine, `unrollPasses`, the player, a merge and another station read clips, so they play the kept pass with no change. This is the only way the live engine can be told: it reads `sourceId`, `turns` and `chance` and counts the pass itself.
- KTD3. **The stroke's own chance rides in its paint while it stays, and goes back on the clip in the saved text.** Held, a staying clip has no `chance`, so `strokeOf` cannot read it there: the paint carries `chance` beside `stay`. `withVariantsSaved` writes the clip's `chance` from it and drops the paint's copy; `withVariantsHeld` does the reverse and takes the turns off. So the saved text differs from an unkept stroke's by `stay` alone (R12), and an earlier build reads a stroke that moves (R14). The alternative, the chance in the paint in the saved text too, would have an earlier build play the stroke on every pass and lose its chance on the next save.
- KTD4. **The kept pass is stored inside one round of the stroke's chords** (`pass % (steps × every)`, 0 with no chords). It reads the same whatever pass the piece was on when Stay was pressed, and two stays on the same chord are the same number.
- KTD5. **Stay is real only while something moves.** `paintMeta` writes `stay` and `strokeOf` reads it only for a stroke with a chance under 1 or more than one chord. A stroke whose chords are taken off and whose chance goes to 1 loses the word in the same edit, with no line of code in any of the six places that set a chance (R10).
- KTD6. **The Passes section is built from `MenuSection`, `MenuCells`, `MenuCell` and `MenuNote`** with no new stylesheet rule. Cells are 80 px, three to a row. "UI and design system" owns looks, and the menu's parts already carry Info text, the arrow keys and the sizes under a finger.
- KTD7. **Letting a stroke move again goes through the same door as giving it chords**: the audio of every chord is rendered before the stroke changes, and the piece's limit of chords of sounds (`MAX_CHORD_SOUNDS`) is asked, since a staying stroke holds one of its chords' audio and a moving one all of them.

### High-Level Technical Design

What a staying stroke is in each of the three forms it has. `p` is the kept pass, `c` its chance.

| | the stroke | the clip held in the document | the clip in the saved text |
|---|---|---|---|
| plays | `chords`, `variant`, `chance: c`, `stay: p` | `sourceId`: the audio of pass `p`; no `turns`; no `chance` | `sourceId`: its sound; no `turns`; `chance: c` |
| paint | | `chords`, `stay: p`, `chance: c` where `c < 1` | `chords`, `stay: p`, `variant` |
| read by | the page, the agent | the engine, export, the player, a merge, a station | this build on open; an earlier build, which ignores `stay` |

### System-Wide Impact

- **A saved piece carries a new word**, so the pull request is HELD for the deploy rehearsal.
- **Two stations that pair share the piece as it is held**, where a staying stroke's chance is in its paint: a build from before this one, paired, would rewrite such a clip without the word and lose the chance. `STATION_COMPAT` is raised by one, with the new words in the fingerprint of `compat.test.ts` (to 7 as merged: the visuals took 6 first, and a station with visuals alone would drop the word too).
- **The Mac app that is published** is an earlier build: it plays a staying stroke as it moves until a new release.
- **`strokeAudioIds`** now answers for the kept pass. Its callers (`pieceVariants`, `strokeAudioReady`, `prepareVariants`, `variantsRendered`, `chordSoundsInUse`, the player) all ask "what does this stroke play", which is that.
- **The sibling threads** read the sounding pass of a stroke for pips, and write `Clip.turns` for ways of playing. This plan touches neither `Stroke` nor the pin. The lane-pass map this plan makes of `lanePasses` in `index.tsx` is a small shared seam: both threads were told the overlap is there.

### Risks

- **The held and saved forms disagree**, and a piece is rewritten on open or a stroke loses its chance. The round trip is tested through text both ways, from the held form and from the saved one, and against the frozen earlier build.
- **A stale ask**: Stay pressed twice while audio renders. The handler follows `giveChords`: the newest ask for a stroke wins, and a stroke changed meanwhile is left as it is.
- **The direct tools' byte limit** has 79 bytes left. No direct tool's description is touched; `list_strokes` only answers more.
- **The menu's tests enumerate its items in order.** The new section's cells are `menuitemradio`, which that list leaves out, and its test ids start with `stroke-menu-pass`, which no existing query matches.

### Sources

- The request: `/mnt/project-files/ambient-live/ideation/2026-10-14-note-generators-ideation.html`, idea 5.
- `docs/stroke-chords.md`, `docs/preloading.md` ("Variants of a factory sound"), `app/frontend/audio/passes.ts`.
- `app/frontend/pages/live/saved-variants.ts`: the pattern for a held form and a saved form that differ.
- `app/frontend/pages/live/index.tsx`: `giveChords`, `varyAgain`, `playSample`, `lanePasses`, `chordTags`, `sittingOut`.
- `app/frontend/agent/tools/strokes.ts`: `set_stroke_chords`, `vary_strokes`, `describeIn`.

---

## Implementation Units

### U1. What a stroke plays on a pass, and the pass it stays on

**Goal:** The pure model: what a pass plays, the cells of the strip, and Stay as a field of a stroke.

**Requirements:** R2, R3, R4, R5, R8, R10, KTD1, KTD4, KTD5.

**Dependencies:** none.

**Files:**
- `app/frontend/pages/live/timeline-model.ts` (`stay?: number` on `SampleRegion`)
- `app/frontend/pages/live/stroke-passes.ts` (new)
- `app/frontend/pages/live/stroke-passes.test.ts` (new)
- `app/frontend/pages/live/stroke-chords.ts` (`strokeAudioIds` for a staying stroke)
- `app/frontend/pages/live/stroke-chords.test.ts`

**Approach:**
- What a pass plays: the audio id (`strokeAudioOnPass` of the stroke without its stay) and whether it sounds (`strokeSounds`).
- Whether anything moves: a chance under 1, or chords whose audio differs between turns.
- The cells: walk passes from a given one, fold a run that plays the same, stop at eight cells, at the end of one round for a stroke with no chance, or 64 passes on. One cell marked as every pass where nothing moves.
- A cell's words: passes as the screen numbers them ("3", "5-8"), the chord's name or "plays" or "sits out", and a sentence for Info and the agent.
- Stay: clean a given number, fold it into one round, give or lift it, and refuse with a line (nothing moves; the pass sits out).
- The stay a stroke really has: none where nothing moves (KTD5).
- Strokes given Stay as a batch, as `strokesGivenChords` does for chords, with the limit of chords of sounds asked when one is let move.

**Patterns to follow:** `stroke-chords.ts` (pure, a refusal as a line, `strokesGivenChords`), `audio/passes.ts`.

**Test scenarios:**
- A stroke with chords of four steps every 4 passes, from pass 0: four cells of four passes each, and no fifth.
- The same from pass 6: the first cell is passes 7 and 8 of the second chord, and the cells still end after one round.
- Chords every 1 with eight steps: eight cells of one pass.
- A stroke with chance 1 in 2 and no chords: cells alternate as `strokeSounds` says for the seed, eight at the most, and none reaches past 64 passes on.
- Chance and chords together: a run breaks where either changes.
- A stroke of a take with no chance: one cell, every pass.
- A stroke held on one chord: one cell, every pass.
- Stay on pass 9 of chords of four steps every 2: stored as 1, and `strokeAudioIds` gives the one audio of the turn pass 9 is on.
- Stay on a pass that sits out is refused with its line; on a stroke where nothing moves, with the other.
- A stroke with a stay, its chance set to 1 and no chords: the stay it really has is none.
- A stay that is not a whole number from 0 is no stay.
- Letting a stroke move where the piece already holds its limit of chords of sounds is refused with the limit's line.

**Verification:** the new test file and `stroke-chords.test.ts` pass; every existing caller of `strokeAudioIds` compiles unchanged.

### U2. The document and the saved piece

**Goal:** A staying stroke is held as a clip that plays its kept pass, and saved as its moving self plus one word.

**Requirements:** R11, R12, R13, R14, R15, KTD2, KTD3, KTD5.

**Dependencies:** U1.

**Files:**
- `app/frontend/pages/live/arrangement.ts` (the paint's words in the header, `Paint`, `paintOf`, `strokeOf`, `paintMeta`, `strokeClip`, `sameStroke`)
- `app/frontend/pages/live/saved-variants.ts`
- `app/frontend/pages/live/arrangement.test.ts`
- `app/frontend/pages/live/saved-variants.test.ts`
- `app/frontend/pages/live/regions-to-clips.test.ts`
- `app/frontend/audio/bounce.test.ts`

**Approach:**
- `paintMeta` writes `stay`, and `chance` where it is under 1, only for a stroke that really stays; `strokeClip` then writes no `chance` on the clip.
- `strokeOf` reads `stay` under the same rule, and the chance from the paint where the paint says a stay.
- `sameStroke` compares `stay`.
- `withVariantsSaved`: a clip whose paint says `stay` gets its chance back on the clip and loses the paint's copy; the rest is the rule it has.
- `withVariantsHeld`: a clip whose paint says `stay` plays the audio of that pass with no turns, and its chance moves into the paint. A clip that is held already is read as it is, as today.
- A piece with no `stay` anywhere comes back as the same object from both.

**Execution note:** write the round-trip tests first, from the held form and from the saved text, before touching the transforms: they are what stops the two forms drifting.

**Patterns to follow:** the chords tests at `describe` "chords" in `arrangement.test.ts` ("comes back through a save exactly as it was", "is a stroke of its sound ... to a build from before there were chords", "leaves a piece with none exactly as it was saved before there were chords").

**Test scenarios:**
- Covers AE4. A staying stroke with chords and a variant: the held clip names the audio of the kept pass, has no turns and no chance; saved, the clip is on its sound with the stroke's chance, and the paint has `chords`, `stay` and `variant` and no `chance`.
- It comes back through a save exactly as it was: strokes equal, score equal, the text the same on a second save, the same after `replace()`.
- A staying stroke left to chance with no chords (a take): held with no chance on the clip, saved with it, and read back with it.
- Covers R14. The saved text with `stay` taken out of each paint equals the text of the same strokes saved without Stay.
- Covers R14. The frozen earlier build (`app/frontend/test/earlier-build.ts`) reads the saved text and gives a stroke on its sound with its chance.
- Covers R13. A piece with chords, variants and chances and no Stay: `serialize()` is the text it was, `"stay"` is nowhere in it, and no stroke has the key.
- Undo and redo walk Stay back and forward, one step each, and the clip is the same clip.
- A stroke with a stay whose chance is set to 1 and which has no chords: the commit writes no `stay`, and the stroke read back has none.
- `unrollPasses` over the held clip of a staying stroke with a chance of 1 in 2 in the stroke: every pass has its copy, each on the kept audio.
- A paint that says `stay` as a string, a negative or a fraction is read as no stay, and the clip is left as it is.

**Verification:** the three test files pass with every earlier byte check in them untouched.

### U3. The page: hearing a pass, Stay, and what a staying stroke shows

**Goal:** The handlers and the derived state the menu and the tools need.

**Requirements:** R5, R6, R7, R8, R9, R18.

**Dependencies:** U1, U2.

**Files:**
- `app/frontend/pages/live/index.tsx`
- `app/frontend/pages/live/timeline-clip.tsx` (`strokeNotes`)
- `app/frontend/test/` (a page test beside `seed-and-passes.test.tsx`)

**Approach:**
- One map of the pass each sound's lane is on, made once from `lanePasses`, read by the faint strokes, the chord tags and the menu.
- A staying stroke is never among the strokes that sit out, and its tag is its kept chord and "stays".
- Hearing a pass: `playSample` of that pass's audio from where the stroke enters its sound; a pass that sits out says so in a line.
- Stay: a handler shaped as `giveChords` is. On a remote it sends the new tool to the main station. It renders the audio first, lets the newest ask for a stroke win, commits one step ("Stay" or "Let it move"), and says a line.
- A passing line of its own kind, with its Info text where the top bar shows it.

**Patterns to follow:** `giveChords`, `varyAgain`, `sayInPassing`, `remotePresses.send`.

**Test scenarios:**
- A stroke with chords stays on its second chord: its tag reads that chord and "stays", on every pass.
- A stroke with a chance that stays is not drawn faint on a pass its seed would have it sit out.
- Stay asked for a pass that sits out commits nothing and says the line.
- `strokeNotes` for a staying stroke names the kept pass.

**Verification:** the page test passes and the existing `seed-and-passes` and chord tag tests are untouched.

### U4. The Passes section of the stroke's menu, and Find

**Goal:** The strip itself.

**Requirements:** R1, R2, R3, R4, R6, R7, R8, R9, R19, KTD6.

**Dependencies:** U1, U3.

**Files:**
- `app/frontend/pages/live/stroke-menu.tsx`
- `app/frontend/test/stroke-menu-passes.test.tsx` (new)
- `app/frontend/test/stroke-menu.test.tsx` (the `Page` fixture's props)
- `app/frontend/pages/live/use-palette-commands.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/test/command-palette.test.tsx`, `app/frontend/agent/station-routes.test.ts`

**Approach:**
- A section "Passes" under Chords, at the foot of the menu, its aside the pass that sounds now or what the stroke stays on. Under Chords because the passes are what the chance and the chords come to, and so that Chords stays right under Randomize on a small screen, as it was.
- A row of cells, 80 px each (three to a row), the picked one lit. A press picks it and asks the page to play it.
- A row with Stay: lit while the stroke stays on the picked cell, held with the reason where R8 refuses.
- The picked cell starts as the kept one, or the one that sounds, and goes back there when the stroke's passes change.
- Find: "Stay: keep the selected stroke on the pass that sounds, or let it move" presses Stay for the selected stroke, with a row in `station-routes.ts`. "Chords of the selected stroke" already opens the menu and is found by "passes".

**Patterns to follow:** the Chords section's row of turns; `stroke-menu.test.tsx`'s `Page`, `cell`, `press`, `lit`, `infoOf`.

**Test scenarios:**
- Covers AE1. Four cells for four chords every 4 passes, in order, labelled with their passes and chords; the first is lit.
- A press on the third cell calls the page to hear pass 8 (the first of that cell), lights it, and leaves the menu open.
- Stay with the third cell picked asks the page for that pass; once the stroke has it, Stay is lit and the aside says so.
- Stay pressed while lit asks the page to let the stroke move.
- With the stroke staying and another cell picked, Stay is not lit, and a press asks for the other pass.
- Covers AE3. A stroke of a take: one cell "every pass", Stay held, its Info text the reason.
- Covers AE2. A cell that sits out is picked and not played, and Stay is held while it is picked.
- The current pass moving on shifts the cells and keeps the pick on the same pass where it is still shown.
- `undescribedControls(document.body)` is empty with the section open, for a moving stroke, a staying one and a stroke with one cell.
- On a small screen (`brief`) the section is there.
- The existing ordered list of the menu's `menuitem`s is unchanged.

**Verification:** the new menu test and every existing stroke menu and Find test pass.

### U5. The agent's tools, the matrix and the routes

**Goal:** An agent lists a stroke's passes, plays one and sets Stay.

**Requirements:** R16, R17, R18, R20.

**Dependencies:** U1, U2, U3.

**Files:**
- `app/frontend/agent/tools/strokes.ts`, `app/frontend/agent/tools/strokes.test.ts`
- `app/frontend/agent/coverage.ts`, `docs/agent-native.md` (generated)
- `app/frontend/agent/station-routes.ts`
- `app/frontend/agent/tools/transport.ts` (the strokes that sit this pass out leave a staying one out)

**Approach:**
- `list_stroke_passes`: the cells as the section has them, the pass the lane is on, and the kept pass.
- `play_stroke_pass`: needs audio; plays the pass's audio through `host.playSample`; fails for a pass that sits out.
- `set_stroke_stay`: strokes, and a pass as the screen numbers it or `stay: false`; renders first, one undo step, answers with the strokes and those unchanged with why.
- `describeIn` adds the kept pass to a staying stroke's answer and leaves its chance lines to say what it would do if it moved.
- Rows in the matrix, written as a person would say them; a title of at most 50 characters each.
- The three tools are the main station's in `station-routes.ts`.

**Patterns to follow:** `set_stroke_chords` and `vary_strokes` in the same file; `audition_sound` for a tool that plays.

**Test scenarios:**
- `list_stroke_passes` for chords every 4: four cells with passes, chord names and steps.
- `set_stroke_stay` with pass 9: the stroke stays, the answer says on which pass and what it plays; undo lets it move.
- `set_stroke_stay` with `stay: false` lets it move, and with neither a pass nor `stay` keeps the pass that sounds now.
- A stroke where nothing moves, and a pass that sits out, are listed under unchanged with the line.
- `play_stroke_pass` plays the audio id of the pass asked for, and fails with the reason for a pass that sits out.
- `find_tools` finds each tool by its row's action; the direct tools' text is the byte count it was.

**Verification:** `app/frontend/agent` tests pass, the generated document is current, `window-tools.test.ts` reads the same number.

### U6. Words and the whole thing in a browser

**Goal:** The documents say it, and the built page does it.

**Requirements:** R12, R14, R20.

**Dependencies:** U1 to U5.

**Files:**
- `docs/stroke-passes.md` (new), `docs/stroke-chords.md`, `docs/preloading.md`, `docs/stroke-merge.md`, `README.md`
- `app/frontend/pages/live/arrangement.ts` and `saved-variants.ts` (their header comments)

**Approach:** One document for passes and Stay, in the shape of `docs/stroke-chords.md`, ending on what nobody has heard. The others get a sentence and a pointer. Then the built standalone page in headless Chromium: lay a stroke, give it chords, open its menu, hear a cell, press Stay, save, reload.

**Test expectation:** none -- words; the browser pass is the check.

**Verification:** in the built page a staying stroke's clip names one source across passes, and the saved text carries `stay` and reads back.

---

## Verification Contract

- `npm run check` passes.
- The whole `npm test` passes, with no test skipped that ran before.
- `npm run standalone` builds.
- The direct tools' text is under 70,000 bytes and no larger than on main.
- `git grep` over the added lines finds no product, brand or maker name and no comparison with another program.
- In headless Chromium on the built page: the Passes section shows the cells of AE1, Stay holds the clip on one source, and a reload brings the stroke back staying.

## Definition of Done

- Every requirement has a test that names what it covers, or the browser pass covers it.
- The pull request is open and ready, its number, head and squash tree sent for the deploy rehearsal, and nothing more pushed while it is HELD.
- The pull request says what was measured and that nothing was heard.
