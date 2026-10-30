---
title: Visuals - Plan
type: feat
date: 2026-10-14
topic: visuals
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-brainstorm
execution: code
---

# Visuals - Plan

## Goal Capsule

**Objective:** Someone making or performing a piece in Ambient Town can give it a moving picture that follows the music, built from the same gestures as the music: picked in the browser, drawn on the timeline, linked to sounds, and saved with the piece.

**Product authority:** Kieran, in the project thread. He chose the styles on a design board (forty of them, sixteen palettes, film grain on all), said "implement ALL of these", and asked that the agent can set every variable.

**Open blockers:** none for this plan. The two areas that follow it are listed under How This Work Fits Together.

## Product Contract

### Summary

A piece gets visuals: styles that paint and bends that work on what was painted, each with a few knobs that can follow the music. A visual is drawn in a Visuals section of the timeline for a stretch of the piece, or linked to a stroke so it shows while that stroke sounds. The browser gets a Visuals tab with the picture, the piece's visuals and every style, and the agent can do all of it.

### Problem Frame

The app is played live and shared on a screen, and today the only thing to look at is the workstation itself. Kieran wants something to show while he plays, "like a real studio", that reacts to what he does rather than running beside it. A first board of flat two-dimensional styles was "too boring"; the shader styles that followed ("3d shaders cool shit", dots, gradients and grain, earth and sky) are the ones he wants in the app, all of them.

### Key Decisions

- **Visuals are made like sounds.** A browser tab to pick from, a section of the timeline to draw in, and a drag onto a stroke to link. (session-settled: user-directed — chosen over a separate visualizer screen with its own settings: he asked for "a section in the timeline", "a visual tab" in "the same browser", and links made by dragging onto a sample.) Governs R1, R4, R5, R6.
- **Visuals are part of the piece.** They are saved, undone and carried by a saved session with the strokes. A default the thread picked, since he asked that they be painted "similar to the sounds". Governs R7, R8.
- **Every style on the board ships, with its two variations.** (session-settled: user-directed — chosen over a first few: "lets implemetn ALL of these".) Governs R2.
- **Soft is the palette a piece starts in.** He asked for colours "less vibrant"; Vivid stays one of the sixteen. Governs R10.
- **The agent can do whatever the person can.** (session-settled: user-directed — "make it agent native ya so th eagent can set lal cars".) Governs R16.

### Requirements

**What there is to draw with**

- R1. The browser has a Visuals tab that lists every style under its group (Dots, Worlds, Gradients, Earth and sky) and the bends, with a search.
- R2. All forty styles of the design board are there under the names it gave them, each with its two variations.
- R3. The bends Trails, Mirror, Spin and More grain work on what the styles before them painted.

**Placing a visual**

- R4. A style added from the tab shows for the whole piece.
- R5. The timeline has a Visuals section that can be shown and put away; a visual dragged into it shows for that stretch, and can be moved, made longer or shorter, and moved between its rows. A visual in a lower row is drawn over the ones above it.
- R6. A visual dragged onto a stroke is linked to it: it shows while that stroke sounds, and the stroke says which visuals it carries.
- R7. A linked visual goes with its stroke: it stays when the stroke is moved, goes on with the first part when the stroke is cut, and is removed with it.
- R8. Everything a person does to a piece's visuals is an undo step, and the visuals are saved with the piece and with a saved session. A build from before visuals keeps them in the piece untouched and shows nothing of them.

**Knobs and what they follow**

- R9. Every style has Level, Size, Glow and Colour; every bend has its own knobs. A knob can follow one source: the whole mix, its stroke, low, mid or high, drones, pads, textures, melodies, hits, cues, keys, the live input, the Energy, Space or Tone dial, or the place in the piece.
- R10. A piece has one palette of sixteen and one amount of film grain, which lie over every visual alike. A piece starts in Soft.

**The picture**

- R11. The Visuals tab shows the picture of the piece as it plays, and shows a style alone while that style is picked in the list.
- R12. The picture follows the piece whether it plays or not: stopped, it shows what stands at the playhead; playing, it follows what the master sounds like as well.
- R13. The picture can fill the window, and Escape or a click brings the page back.
- R14. In a browser that cannot draw the picture, the tab says so, and visuals can still be added, edited and kept.
- R15. A remote station shows the same visuals and can edit them.

**The agent**

- R16. The agent has a tool for every control of R1 to R13: listing what there is, reading the piece's visuals, adding, placing, linking, changing a knob and what it follows, variation, kind, palette, grain, removing, and showing the tab, the section and the full picture.

### Key Flows

- F1. Adding a visual for the whole piece
  - **Trigger:** the person opens the Visuals tab and picks a style.
  - **Steps:** the picture shows that style alone, following the piece; they try its other variation; they press Add.
  - **Outcome:** the piece has the visual, it is picked, and its knobs show. Covers R1, R4, R11.
- F2. Drawing a visual for a stretch
  - **Trigger:** the person shows the Visuals section and drags a style into it.
  - **Steps:** it lands on the grid in the row under the pointer; they drag its end to where the next part begins.
  - **Outcome:** the visual fades in at its start and out at its end as the playhead passes. Covers R5.
- F3. Linking a visual to a sound
  - **Trigger:** the person drags a style onto a stroke.
  - **Steps:** the stroke under the pointer is marked; they let go.
  - **Outcome:** the stroke carries a tag with the visual's name, and the visual shows while the stroke sounds. Covers R6, R7.
- F4. Making a knob follow the music
  - **Trigger:** the person picks a visual and sets what its Size follows to Hits.
  - **Outcome:** Size moves with every hit, and where the knob stands says how far. Covers R9.

### Acceptance Examples

- AE1. **Covers R7.** Given a visual linked to a stroke, when the stroke is cut in two, then the visual is linked to the first part; when that part is removed, the visual is gone, and one undo brings both back.
- AE2. **Covers R8.** Given a piece with visuals opened in a build from before visuals, when that build saves the piece and the current build opens it again, then the visuals are as they were.
- AE3. **Covers R12.** Given a stopped piece with a visual linked to a stroke, when the playhead is put on that stroke, then the visual shows; put past the stroke's tail, it does not.
- AE4. **Covers R9.** Given a visual that is not linked, when the person looks at what a knob can follow, then "its stroke" is not offered.
- AE5. **Covers R14.** Given a browser without WebGL 2, when the person opens the Visuals tab, then a line says the picture cannot be drawn here, and Add still adds a visual that another browser draws.

### Scope Boundaries

- The picture on a second screen, in a window of its own, is the next area and not in this plan.
- Pedals laid on the picture and a table backplate are the area after that.
- No visual is added to a piece by itself: a new piece has none.
- Visuals are not part of an export or an upload; the picture is for the screen.
- A knob follows one source at a time, and has no LFO of its own.
- Perform's own deck is not changed.

<!-- ce-section: work-relationships -->
### How This Work Fits Together

This plan covers visuals in the piece. The rest is the current understanding, not a committed order.

- The picture on a second screen: a window of its own to put on another display or to share. Depends on this plan (it shows the same picture). Still to decide: what the window is called and whether it shows anything besides the picture.
- Pedals on the picture: a few of the piece's effects laid over the picture as their own plates, knobs moving as they are turned, with a table as a backplate style. Depends on this plan for the picture; shares the second screen. Still to decide: how a pedal is chosen and placed, and whether pedals are kept with the piece.

### Dependencies / Assumptions

- The picture needs WebGL 2. Every style has only been seen in a software renderer; none has been seen on a real graphics card yet.
- What a build writes into a piece changes, so stations of this build and of an older one do not pair until both carry it.

### Sources / Research

- The design board the styles were chosen on: https://claude.ai/artifact/CN9mrSoCRucxda1PWjbtDn
- `docs/visuals.md` for how the feature is built, and `docs/agent-native.md` for the rule R16 follows.
