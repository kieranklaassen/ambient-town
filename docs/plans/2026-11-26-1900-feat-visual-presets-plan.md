---
title: Ten Presets for Every Visual - Plan
type: feat
date: 2026-11-26
topic: visual-presets
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Ten Presets for Every Visual - Plan

## Goal Capsule

- **Objective:** Whoever picks a style in the Visuals tab, by hand or through the agent, finds about ten presets of it that look like ten different worlds, and a piece made before them looks as it did.
- **Means:** a preset is a whole saved look of one style (KTD1): variation, knobs, a world worked in the engine, and up to eight numbers the style's own shader reads (KTD2).
- **Product authority:** Kieran, 26 November 2026: "For all the visual effect can we add 10 presets each? So different worlds etc so we have more, LFG in parallel". "All" includes the second hundred styles being built in another thread.
- **Execution profile:** branch `claude/project-thread-wkj3cg` in live-mix and in ambient-live, each merged into `main` by the thread (no pull request). Presets are written by builders side by side, one builder for a few styles.
- **Who finishes:** the thread that wrote this plan.
- **Stop conditions:** a style's plain picture cannot be held as it is; or a world costs more than the styles are held to.
- **Open blockers:** None.

## Product Contract

### Requirements

- R1. Every style has ten presets, each with a name of its own across all styles and one sentence that says what is seen. About half are of each variation.
- R2. The ten differ from each other and from the plain style in palette, in how it moves, in how much there is of it, or in what is drawn; a preset that only turns one knob a little is not one. Measured: no two of a style are closer than the bench's floor (Verification Contract).
- R3. A preset is one press in Styles (the picture shows it alone; Add and a drag carry it) and one choice for a visual the piece has. It can be taken off again. Each is one undo step.
- R4. A visual keeps its preset by its id, and the knobs stay the person's to turn. A preset id is never renamed and never given another picture. A preset this build does not have is kept as written and the style drawn plain.
- R5. A style with no preset draws what it drew: the same picture as before, in both variations.
- R6. Presets are found by the search of Styles and by the agent: `list_visual_presets`, and `preset` on `add_visual` and `update_visual`. Every new control has its info entry.
- R7. A page that draws loads only the presets of styles it draws; the words of all presets load when Styles is opened or the agent asks.
- R8. Nothing is named after a product, brand, maker, artist or track.

### Scope Boundaries

Not in this: presets a person saves themselves, presets of bends, thumbnails of presets in the list, presets of the second hundred (a second round, once those styles are on main).

## Planning Contract

### Key Technical Decisions

- KTD1. `VisualPreset` is `{ id, name, what, variation, size, glow, colour, world }`. Applying it sets the variation and the knobs Size, Glow and Colour (Level and where the visual is stay), and writes `preset` on the visual. `preset` is written to `score.meta.visuals` only when there is one, so a piece without any is written as before. Saved by id, not by value: pieces stay small and an id's picture is frozen, as a style's is.
- KTD2. `VisualWorld` has the shared part (the five kinds' colours, three tones, light, contrast, vividness, flip, pace, offsets for Energy, Space and Tone, how strongly it answers, framing, mist, edge) and `own`, up to eight numbers from -1 to 1 handed to the shader as `uOwn[8]`. All zero is the plain picture. Each shader says what its entries do in a sixth header line, `// own:`. Rejected: filters alone, which look like one picture through coloured glass.
- KTD3. Presets live in `src/visuals/presets/<style>.ts`, one chunk each, loaded with the shader the first time a layer names a preset. `preset-words.ts` is generated (names and sentences of all), loaded on its own, for lists and search. `presets.json` in the tests freezes every shipped preset.
- KTD4. The frame's paint layer carries `preset`, an id, so the line to a second window is unchanged; the rig looks it up.
- KTD5. The bench draws through the real rig and compares the edited shader's plain picture with the one on main.

## Implementation Units

### U1. Engine: worlds, presets, model
live-mix `src/visuals/`: `common.glsl`, `footer.glsl`, `world.ts`, `presets.ts`, `rig.ts`, `model.ts`, `frame.ts`, `desk.ts`, tests, `docs/visuals.md`, changeset. Merged first (the second-hundred thread needs `uOwn`).

### U2. Bench and brief
Outside the repos: sheet of the plain two and the ten, plain identity, distance between presets, NaN, burnt, restless, cost.

### U3. Shaders' own numbers and 1,410 presets
One builder for three or four styles; then reviewers who wrote none of them; then names made unique.

### U4. App
`visual-browser.tsx`, `visuals-control.ts`, `visual-drag.ts`, `use-visuals.ts`, agent tools, coverage rows, docs, tests.

## Verification Contract

- live-mix: `pnpm check`. ambient-live: `npm run check`, `npm test`, `bin/rails test`, `bin/rubocop`, `npm run standalone`, desktop tests.
- Bench over all styles: plain difference at most 2 levels on any pixel bar a thousandth; no NaN; not burnt; preset cost at most 2.4 of the reference; least distance between two presets over the floor.
- Every preset drawn in a real (software) browser through the built package.
- Page weight of the app before and after.

## Definition of Done

Merged into both mains with the checks above run and said; a gallery of every preset for Kieran to look at; project memory and docs written; what was not tried is said.
