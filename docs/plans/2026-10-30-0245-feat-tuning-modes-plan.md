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
- **Product authority:** Kieran. Every choice below was made by him in the brainstorm thread or follows from one he made.
- **Open blockers:** None.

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

- R6. Every note the app plays from a key number goes through the piece's tuning. That covers the on-screen and computer keys, MIDI, Push, the chords, and the factory and generated sounds.
- R7. Uploads, takes and the live input play as recorded, as they already do when the key changes.
- R8. Sounds that set their own frequency in hertz, such as the beat and breath devices, are not retuned.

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
- AE2. **Covers R9, R10.** **Given** a By ear piece in C with a C major chord holding an E, **when** the loop moves to A minor, **then** the held E keeps its pitch, and the next E struck is tuned pure against A.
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

### Dependencies / Assumptions

- The factory sounds are rendered by the engine, so tuning them means a change in live-mix and a move of the pin. A pin move and a new field in the saved piece both make the app PR a HELD one for Deploy's rehearsal.
- Assumption: a build from before this change opens a tuned piece and plays it in Equal. Planning confirms what it actually does.

### Outstanding Questions

**Deferred to Planning**

- Where By ear places a chord's own root against the piece's root. For example, the root of ii could sit at 9/8 or at 10/9 above the piece's root.
- Whether a tuned piece moves `STATION_COMPAT`, as BPM mode did.
- The cents for the representative Slendro and Pelog, and which seven keys Pelog borrows.
- Whether the app's keys and the engine's renders share one tuning function in live-mix.
- Whether pitched effect controls that follow the key, such as a resonator's root, also follow the tuning.
- Where the picker sits on the page. The UI thread owns the layout.

### Sources / Research

- `app/frontend/audio/midi.ts`: `midiToFrequency`, equal temperament at A = 440, used by the keys, MIDI, grains and the note router (`app/frontend/audio/play-tools.ts`).
- live-mix `src/dsp/note-frequency.ts`: `noteFrequency`, the same sum, used by the factory renders (`src/dsp/patch-render.ts`, `src/dsp/factory/parts.ts`).
- live-mix `src/wam/WamDevice.ts`: `noteOn` takes a frequency in hertz, so the devices need no change to play a tuned note.
- `app/frontend/audio/play-tools.ts`: `SCALES`, the scale lock's ten scales. Phrygian is not among them, which is why Bayati sits on the minor keys.
- `app/frontend/audio/chords.ts`: the four-chord loop and the seven-note mode each scale lock's chords are drawn from.
- `docs/bpm-mode.md`: the precedent for a per-piece mode that leaves existing pieces exactly as they were.
- `app/frontend/agent/notes.ts`: the agent already handles a 432 Hz request by doing it and saying there is no good evidence for it.
