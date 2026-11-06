---
title: Audio Previews an Agent Can Hear - Plan
type: feat
date: 2026-11-06
topic: render-audio-preview
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Audio Previews an Agent Can Hear - Plan

## Goal Capsule

- **Objective:** An outside agent whose client passes audio to its model can hear a short stretch of the piece's exported loop, of one sound's channel, or of a sound's own recording, then change the piece with the tools it already has and hear the same stretch again. Nothing the person hears, sees or saves changes because a preview was made.
- **Means:** one new agent tool, `render_audio_preview`, that cuts its stretch from an offline render of the exported loop (KTD1, KTD2) and answers with a native MCP audio content block beside its metadata (KTD6).
- **Product authority:** Kieran. The pasted spec in this thread fixes the tool's name, inputs, limits, targets and result shape; the Product Contract wins on behavior, the KTDs on mechanism.
- **Execution profile:** one branch in ambient-live, `claude/project-thread-oa7ca8`, merged into `main` by the thread once every check in the Verification Contract passes (AGENTS.md: no pull request). No live-mix change and no pin move.
- **Who finishes:** the thread that wrote this plan builds, checks and merges it.
- **Stop conditions:** stop and report if the exported loop cannot be rendered without changing the live engine, the export panel or the saved piece; or if a 30-second preview cannot cross the bridge under its body limit.
- **Open blockers:** None.
- **Product Contract preservation:** Product Contract unchanged (new plan).

---

## Product Contract

### Summary

A new tool, `render_audio_preview`, renders a short WAV for audition: the master or one sound's channel cut from the exported loop, or a sound's unprocessed source. Over the bridge (MCP) the WAV arrives as an audio content block, with a text block of JSON that describes those exact bytes. `listen` and `export_audio` stay as they are.

### Problem Frame

The agent's only ears today are numbers: `listen` measures what plays and says no sound reaches the agent, and `export_audio` writes a file to the person's downloads. A client that can pass audio to its model (tested in a Codex session with a 12 s, 48 kHz stereo WAV) has nothing to pass, so an agent cannot hear a seam, a noise or a sound it is about to cut.

### Requirements

- R1. The tool is named `render_audio_preview` and takes `target` (`master`, `sound`, `source`), `soundId` (required for `sound` and `source`, refused for `master`), `span`, and an optional `expectedRevision` (session-settled: user-directed — chosen over other names and free-form time arguments: the pasted spec gives the name and the JSON schema).
- R2. `span` is a range `{kind: "range", startSec >= 0, durationSec in (0, 30], wrapLoop?}` or a loop seam `{kind: "loop_seam", beforeSec in (0, 15], afterSec in (0, 15]}`.
- R3. The audio is stereo, 48 kHz, 16-bit PCM WAV. Over MCP it is a content block `{type: "audio", data: <base64>, mimeType: "audio/wav"}` beside a text block of JSON metadata; it is never only a JSON string, a file name, a URL or structured content (session-settled: user-directed — chosen over a download link: the model must receive the bytes).
- R4. `master` renders all active material, routing, automation, mixer settings and master processing.
- R5. `sound` renders that sound's mixer channel after its effects, pan and fader and before master processing, and names the other sounds merged into that channel.
- R6. `source` reads the sound's own audio, with no strokes, reversal, channel effects or master processing; its seconds are the recording's.
- R7. `master` and `sound` seconds are the timeline's. Only they wrap and take loop seams; a loop seam holds the exact end and start of the exported loop.
- R8. A range past the end is refused unless `wrapLoop` is true; a `source` range must lie inside the source.
- R9. A stale `expectedRevision` is refused, and the refusal names the current revision; the tool never renders another arrangement silently. get_state carries the revision.
- R10. A preview changes nothing: not playback, selection, effects, the export panel, the last export, or the saved session.
- R11. The tool's description says what it returns and that its audio is sent through the connected client; the docs say where the audio reaches a model and where it does not.
- R12. The audio leaves the app only through the doors an outside agent already uses: the bridge, which the person switches on (Settings, Outside agent, or the desktop app) and which takes its token, and WebMCP or a script in the page. Each call shows in the agent pane as every call does. A sound's own recording (`source`) is part of that, as the spec asks; the description says so.

### Scope Boundaries

- Not in scope: sending audio to the model in the app's own agent window (the provider's chat request takes no audio), to a station in control mode, or as a player for the person.
- Not in scope: MP3 or other formats, other sample rates, previews longer than 30 s, caching renders between calls.
- `listen`, `export_audio` and their descriptions stay as they are; `DIRECT_TOOLS` does not change.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The timeline is the exported loop.** `master` and `sound` previews are cut from one render made the way `export_audio` renders shape `loop` with the export panel's passes (`get_state().export.passes`), from the piece's first pass: lead-in, chance and drift by the seed, the 20 ms join at the edge, the Master limiter's Auto gain over the whole render, the lower ceiling when the panel's format writes an MP3. The timeline runs from 0 to passes × loopLengthSec; `wrapLoop` continues past its end at 0, which is the file played round; a loop seam is its last `beforeSec` and its first `afterSec`. This makes R7's "exact end and start of the exported loop" literal. The panel's shape, fade-out and fade-in are not applied: a preview is always the loop. Cost: each call renders the whole loop offline (seconds, faster than real time); no cache, because what the render reads (held notes, plug-in states, loaded audio) is not all in the revision.
- KTD2. **One page function renders it.** `use-export.ts` gets `previewLoop({ soundId? })`, which calls `renderBounce` with the same `notes`, `faults`, `loading`, `ready` and ceiling rule as `runExport`, and returns the rendered samples without saving, keeping, noting or setting `exporting`. The page exposes it as `AgentHost.renderLoop`, optional so a host that cannot render says so. It is refused while an export renders, and the tool runs one preview per engine at a time, as `listen` does.
- KTD3. **A sound's channel is a reduced mix.** `renderBounce` takes `channelOf: sampleId`; a pure `channelMix(mix, sampleId)` in `audio/bounce.ts` keeps only the brushes that play through that sound's channel (its merged group when it has one, else itself), that group's bus and the clips bus, with no master effects, the Master fader at 1, the vibe's amount at 0, and no notes on the keys. The sound's own mute is kept; another channel's solo is not (that channel is not in the render), and the answer says so when the sound is silent in the mix for that reason.
- KTD4. **The source is the loaded sound.** `host.loadSample(id, url)` and `planarFromSample`, as `get_sound` with `analyze` reads it.
- KTD5. **The bytes are made in the tool.** The stretch is cut (two segments when it wraps or is a seam), made stereo (mono doubled, the first two channels otherwise), resampled to 48 kHz by a windowed-sinc resampler in a new pure module `audio/resample.ts` when the rate differs, and written with live-mix's `encodeWav` at 16 bits. The metadata describes those bytes: format, rate, channels, bit depth, byte count, duration, the segments with their clip and timeline (or source) seconds, peak and average level, and for a seam where it lies and the level either side.
- KTD6. **Audio rides on one result key.** A tool result that carries `audioContent: {type: "audio", data, mimeType}` is turned by `bridge/mcp.mjs` into `content: [text of the rest as JSON, audioContent]`. Every other result is as it is now. 30 s of 48 kHz stereo 16-bit is 5.76 MB, 7.68 MB as base64, under the bridge's 8 MB body limit; a test holds the largest preview under it.
- KTD7. **The window gets no bytes.** For caller `window` the tool leaves `audioContent` out and says why (`audioSent: false`). Every listed `ToolActivity` has the base64 replaced by its byte count, so the agent pane never holds or draws it. Only the bridge (as an MCP audio block) and `window.ambientLive` scripts (as base64 they decode) get the bytes. WebMCP gets none either (`audioSent: false`): it hands a result to its model as it is, and the WAV would reach it only as a long string of text, which R3 rules out. (Changed after the code review of 6 November.)
- KTD8. **A remote refuses it** (`refuse('export')` in `station-routes.ts`), as `export_audio` is refused: the render is the main station's, and its bytes are not sent between stations.
- KTD9. **The revision is a hash of the piece.** FNV-1a over the JSON of `arrangement.score` with the export passes, in hex, read at the start of a preview and given in its answer and in `get_state.revision`. It is read again when the render returns; a change in between refuses the preview and names the current revision, so audio is never labelled with a revision it was not made from. It changes with any edit to the piece's document, which includes its mixer and effects.

### High-Level Technical Design

Directional only:

```text
render_audio_preview(args, host, {caller})
  check args (R1, R2, R8), revision (R9)
  source -> loadSample -> planar
  master/sound -> host.renderLoop({soundId}) -> loop samples   (KTD1-3)
  cut segments -> stereo -> 48 kHz -> encodeWav 16             (KTD5)
  metadata + (caller != window ? audioContent : audioSent false)
bridge/mcp.mjs toolResult: audioContent -> [text, audio]        (KTD6)
run.ts listed activity: audioContent.data -> bytes count         (KTD7)
```

### Assumptions

- Renders run at the engine's rate and are resampled; a preview of a 48 kHz engine is the export's samples rounded to 16 bits.
- An agent that previews a piece with many passes waits for the whole loop to render (up to the export's 40 passes); the description says so, and the browser check times a piece of several passes.
- Under a loop brace the preview is still the exported loop, the whole piece, as an export is.

---

## Implementation Units

### U1. Resampler

- **Goal:** turn planar audio at any rate into 48 kHz without audible aliasing.
- **Requirements:** R3.
- **Files:** `app/frontend/audio/resample.ts`, `app/frontend/audio/resample.test.ts`.
- **Approach:** windowed-sinc (Blackman) with a cutoff at the lower Nyquist; identity when the rates match.
- **Test scenarios:** same rate returns the same samples; 44.1 kHz to 48 kHz keeps a 1 kHz sine's level within 0.1 dB and its length to the frame; 96 kHz to 48 kHz attenuates a 30 kHz tone by more than 40 dB.
- **Verification:** `npx vitest run app/frontend/audio/resample.test.ts`.

### U2. Render the loop for a preview

- **Goal:** the page can render the exported loop, whole or one channel, and change nothing.
- **Requirements:** R4, R5, R7, R10.
- **Dependencies:** none.
- **Files:** `app/frontend/audio/bounce.ts`, `app/frontend/audio/bounce.test.ts`, `app/frontend/pages/live/use-export.ts`, `app/frontend/agent/host.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/agent/testing.ts`.
- **Approach:** KTD2 and KTD3.
- **Test scenarios:** `channelMix` keeps one plain sound and drops the others; keeps every sound of a merged channel and its bus; empties the master effects, sets the fader to 1 and the vibe amount to 0; refuses a sound with no brush.
- **Verification:** `npx vitest run app/frontend/audio/bounce.test.ts`.

### U3. The tool

- **Goal:** `render_audio_preview` as R1 to R11 describe.
- **Requirements:** R1, R2, R3, R5, R6, R7, R8, R9, R10, R11.
- **Dependencies:** U1, U2.
- **Files:** `app/frontend/agent/tools/previews.ts`, `app/frontend/agent/tools/previews.test.ts`, `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tool.ts`, `app/frontend/agent/tools/session.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/station-routes.ts`, `docs/agent-native.md`.
- **Approach:** KTD1, KTD4, KTD5, KTD7, KTD8, KTD9. The test host's `renderLoop` stands in with a known signal of passes × loop length.
- **Test scenarios:** a master range returns a 48 kHz stereo 16-bit WAV of the asked length whose samples are the stand-in's; a wrapped range has two segments and continues at 0; a range past the end without `wrapLoop` is refused; a loop seam holds the end then the start and says where the seam is; a source range reads the sound and refuses one past its end; `soundId` on master and none on sound are refused; wrap and seam are refused for source; a stale `expectedRevision` is refused with the current one; the window caller gets no `audioContent` and `audioSent: false`; a 30 s preview's base64 is under 8 MB; nothing in the host's state changed after a preview.
- **Verification:** `npx vitest run app/frontend/agent`.

### U4. MCP audio block, the pane, and the docs

- **Goal:** the bytes reach an MCP client as audio; the pane does not hold them; the docs say where audio goes.
- **Requirements:** R3, R11.
- **Dependencies:** U3.
- **Files:** `bridge/mcp.mjs`, `bridge/mcp.test.mjs`, `app/frontend/agent/run.ts`, `app/frontend/agent/run.test.ts`, `app/frontend/agent/bridge.ts`, `docs/outside-agent.md`.
- **Approach:** KTD6, KTD7. `BRIDGE_INSTRUCTIONS` says the agent hears through `render_audio_preview` when its client passes audio, and by measurement otherwise.
- **Test scenarios:** a result with `audioContent` becomes a text block without it plus the audio block; a malformed one stays text; a listed activity carries the byte count and no base64 while the caller still gets the bytes.
- **Verification:** `npm test`.

---

## Verification Contract

- `npm run check`
- `npm test` (exit code, not the count)
- `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts`, then `npm test` again with no change to `docs/agent-native.md`
- `bin/rails test` and `bin/rubocop` (unchanged Ruby; run as AGENTS.md asks)
- `npm run standalone`
- A browser check after `npm run standalone`: the tool run in the built page against a painted sound, the WAV decoded and its length, rate and channels read back; the transport, selection and export panel the same after.

---

## Definition of Done

- Every unit's test scenarios exist and pass, and every command in the Verification Contract exits 0.
- `docs/agent-native.md` is regenerated, not edited by hand; `desktop/README.md` or `docs/outside-agent.md` says what was checked and what was not (no real model has heard a preview through this tool yet).
- No dead-end code from abandoned attempts remains in the diff.
- The branch is merged into `main` with `main` fetched just before.
