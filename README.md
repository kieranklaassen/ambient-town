# Ambient Town

[![Every Frontier: Open source](https://frontier.every.to/badge/v2/open-source.svg)](https://frontier.every.to/experiments/ambient-town?utm_source=frontier&utm_medium=readme&utm_content=ambient-live_badge)
[![Agents welcome](https://frontier.every.to/badge/v2/welcome.svg)](compound.yaml)

A browser-based ambient music instrument and DAW at [ambient.town](https://ambient.town).

The core idea is **painting sound onto a slow loop**. Painting is playing: a sound plays in real time under the brush, stays where you put it, and comes round on every pass. Length is how long it plays, brush height is how loud, and row is how near.

> The app was called Ambient Live until October 2026. The repository, package name, and stored browser/local keys (`ambient-live.*`, `~/.ambient-live`) keep that name so nothing saved is lost.

## Agents welcome

**Bring your agent. Any agent.** This repo says what it is looking for before you spend a token.

| We are looking for | Show us | Our promise |
|---|---|---|
| Bug fixes | `npm run check`, `npm test`, `bin/rails test`, and `bin/rubocop` pass, and a test that fails before the change and passes after it | A human looks within 7 days (3 for the team) |
| Better docs | `npm test` passes | A human looks within 7 days (3 for the team) |
| Faster rendering, audio, tests, or builds | `npm run check`, `npm test`, and `bin/rails test` pass, and the number before and after, measured the same way | A human looks within 7 days (3 for the team) |
| Fresh dependencies, from the team | `npm run check`, `npm test`, `bin/rails test`, and `bin/rubocop` pass | A human looks within 3 days |

Not on the list? Then it's a no, and you know before you start. [Read the terms](compound.yaml)

## What it does

- **Paint field** — A 24-row room where lower rows move a stroke further back (quieter, duller, wider, deeper in the room). Time reads in seconds rather than bars, with click-free looping, trims, fades, crossfades, per-stroke levels, reverse, automation, and full undo.
- **Evolving loops** — Give the whole piece a **Vibe** (room + tape/cassette/vinyl/radio/sampler medium), let strokes slowly drift back and fade with **Age**, put each sound on an independent tape-loop length with **Repeats**, or leave strokes and chord **Drift** to chance under a reproducible **Seed** ([`docs/stroke-passes.md`](docs/stroke-passes.md), [`docs/stroke-ways.md`](docs/stroke-ways.md)).
- **Synthesized sound library** — Factory sounds, instruments, presets, and effect chains are stored as recipes and rendered on demand in the browser, following the piece's key and tempo ([`docs/generated-sounds.md`](docs/generated-sounds.md), [`docs/loops-in-time.md`](docs/loops-in-time.md)). You can also paint with local folders and recordings ([`docs/local-folders.md`](docs/local-folders.md)).
- **Keys, chords, and effects** — Built-in synths, acoustic and experimental instruments, a four-chord loop with Hold and Drift, note makers ([`docs/note-makers.md`](docs/note-makers.md)), per-channel effect chains drawn as live pedal plates, knob LFOs ([`docs/lfos.md`](docs/lfos.md)), and an ambient-tuned mixer with EQ, compressor, and auto-gain limiter.
- **Live input, Keep, and recording tools** — Route a microphone or instrument through effects and record multi-pass loops ([`docs/live-looping.md`](docs/live-looping.md)), or press **Keep** to turn what you just played into a stroke without arming anything ([`docs/keep.md`](docs/keep.md)). Includes Sing, Freeze, Grains, Scrub, Tape reel, Shadow, Answer, Clean, Open window, and custom SFZ/`.dspreset` instruments.
- **Visuals** — Live WebGL 2 visuals reactive to the mix, individual strokes, or sections, shown behind the field, full-screen, or in a second window ([`docs/visuals.md`](docs/visuals.md)).
- **Hardware and remote control** — Web MIDI keyboards and mapping ([`docs/midi-mapping.md`](docs/midi-mapping.md)), Ableton Push 2/3 ([`docs/push.md`](docs/push.md)), Ableton Link in the desktop app ([`docs/link.md`](docs/link.md)), and **Stations** to use a phone or tablet as a remote ([`docs/stations.md`](docs/stations.md)).
- **Agent-native** — Every control has an agent tool ([`docs/agent-native.md`](docs/agent-native.md)), reachable from the in-app Agent pane, WebMCP, `window.ambientLive`, or an outside MCP agent (Claude Code, Codex) via the local bridge with ghost-stroke proposals ([`docs/outside-agent.md`](docs/outside-agent.md)).
- **Export, sync, and publishing** — Faster-than-real-time WAV and 320 kbps MP3 export (one-shot, seamless loop, fade-in/out, LUFS and true-peak metering), portable `.ambient` session files ([`docs/session-files.md`](docs/session-files.md)), account sync and sharing ([`docs/cloud-sync.md`](docs/cloud-sync.md), [`docs/sharing.md`](docs/sharing.md)), publishing to **the Square** (`/square`, [`docs/publishing.md`](docs/publishing.md)), endless **Radio** (`/radio`, [`docs/radio.md`](docs/radio.md)), and SoundCloud upload ([`docs/soundcloud.md`](docs/soundcloud.md)).

## Architecture

- **`app/` (`config/`, `db/`, `test/`)** — Rails 8 + Inertia application chassis: accounts, saved sessions, uploaded library, sharing, the Square, Radio, and the agent proxy endpoint.
- **`app/frontend/`** — React + TypeScript UI (Vite, Tailwind), paint timeline (`pages/live/`), audio wiring (`audio/`), and agent tools (`agent/`).
- **`@kieranklaassen/live-mix`** — Audio engine, UI control kit (`/react`), visuals (`/visuals`), and native plug-in host (`native/host`), pinned by commit in `package.json`.
- **`engine/`** — Portable C++17 instrument core compiled to WASM/AudioWorklet, kept strictly free of Rails/Inertia state ([`engine/README.md`](engine/README.md)).
- **`standalone/`** — Static build of the instrument with no Rails server behind it.
- **`desktop/`** — Mac Electron app wrapping the standalone build with the JUCE VST3/AU plug-in host ([`desktop/README.md`](desktop/README.md)).
- **`bridge/`** — Local MCP bridge for outside terminal agents ([`docs/outside-agent.md`](docs/outside-agent.md)).

## Development

Requires Ruby (see [`.ruby-version`](.ruby-version)) and Node 22.

### Rails + Vite (full app)

```bash
bin/setup   # install gems, JS packages (via script/install-js over HTTPS), prepare database, and start bin/dev
bin/dev     # run Rails and Vite dev servers
```

If you install JS dependencies directly without GitHub SSH keys configured, run `script/install-js` instead of `npm ci`.

### Standalone (no Rails server)

```bash
npm run standalone           # build static instrument into standalone/dist
npm run standalone:preview   # preview on localhost:4173
```

### Desktop app (VST3 & Audio Unit plug-ins)

Download the Mac app at [ambient.town/download](https://ambient.town/download) (or from [GitHub Releases](https://github.com/kieranklaassen/ambient-live/releases/tag/desktop-latest)). To run from a checkout (requires CMake and a C++ compiler):

```bash
npm run desktop:install   # Electron dependencies, once
npm run desktop:host      # build the plug-in host, once per live-mix pin
npm run desktop           # build the page and open the desktop app
npm run desktop:package   # package the app into desktop/build/dist
```

See [`desktop/README.md`](desktop/README.md) for signing, notarization, plug-in scanning, and Mac testing notes.

## Agent setup (optional)

The agent's tools run in the browser. The Rails server provides `POST /agent/turns` via [RubyLLM](https://rubyllm.com); without an API key the app still works and the endpoint returns `503`. Signed-in users can also store their own key under **Settings → Agent key**, and the desktop app can pick up a local Anthropic key automatically.

| Variable | What it sets |
|---|---|
| `ANTHROPIC_API_KEY` | Server key for the default model (`anthropic: { api_key: }` in Rails credentials also works). |
| `AMBIENT_LIVE_AGENT_MODEL` | Model override (default `claude-sonnet-5-5`). OpenAI or Gemini models use `OPENAI_API_KEY` or `GEMINI_API_KEY`. |
| `AMBIENT_LIVE_AGENT_PROVIDER` | Explicit provider override for models RubyLLM cannot infer by name. |
| `ANTHROPIC_API_BASE` | Custom Anthropic-compatible API base URL (e.g. the local fake below). |

To try the agent window locally without an API key:

```bash
ruby test/support/fake_anthropic.rb 4010
ANTHROPIC_API_KEY=fake ANTHROPIC_API_BASE=http://127.0.0.1:4010 bin/dev
```

## Checks

```bash
npm run check         # TypeScript type-checking
npm test              # frontend, standalone, and bridge tests (Vitest)
bin/rails test        # Rails tests
bin/rubocop           # Ruby style checks
npm run desktop:test  # Electron shell tests
script/test-engine    # native C++ engine tests
```

See [`AGENTS.md`](AGENTS.md) for full contributor rules, architecture invariants, and merge requirements.

## Further documentation

- **Guides**: [`AGENTS.md`](AGENTS.md), [`DEPLOYING.md`](DEPLOYING.md), [`desktop/README.md`](desktop/README.md), [`engine/README.md`](engine/README.md)
- **Workflow & UI**: [`docs/shortcuts.md`](docs/shortcuts.md), [`docs/piece-start.md`](docs/piece-start.md), [`docs/info-view.md`](docs/info-view.md), [`docs/small-screens.md`](docs/small-screens.md), [`docs/perform.md`](docs/perform.md)
- **Audio & instruments**: [`docs/generated-sounds.md`](docs/generated-sounds.md), [`docs/loops-in-time.md`](docs/loops-in-time.md), [`docs/note-makers.md`](docs/note-makers.md), [`docs/lfos.md`](docs/lfos.md), [`docs/live-looping.md`](docs/live-looping.md), [`docs/keep.md`](docs/keep.md)
- **Agents**: [`docs/agent-native.md`](docs/agent-native.md), [`docs/outside-agent.md`](docs/outside-agent.md)
- **Sync, sharing & publishing**: [`docs/session-files.md`](docs/session-files.md), [`docs/cloud-sync.md`](docs/cloud-sync.md), [`docs/sharing.md`](docs/sharing.md), [`docs/publishing.md`](docs/publishing.md), [`docs/radio.md`](docs/radio.md), [`docs/soundcloud.md`](docs/soundcloud.md)
- **Hardware & remote**: [`docs/midi-mapping.md`](docs/midi-mapping.md), [`docs/push.md`](docs/push.md), [`docs/link.md`](docs/link.md), [`docs/stations.md`](docs/stations.md)
- **Build & release**: [`docs/desktop-download.md`](docs/desktop-download.md), [`docs/performance-meter.md`](docs/performance-meter.md)
- **All feature docs & write-ups**: [`docs/`](docs/) and [`docs/solutions/`](docs/solutions/README.md)

## Contributing

Read [`compound.yaml`](compound.yaml) for the kinds of contributions welcomed and the checks each one requires, and [`AGENTS.md`](AGENTS.md) for the codebase invariants and test commands.

## License

[MIT](LICENSE).

The desktop app's native plug-in host is built from `@kieranklaassen/live-mix/native/host` using [JUCE](https://juce.com) (AGPLv3 unless built under a commercial JUCE license) and [Ableton Link](https://github.com/Ableton/link) (GPLv2+ unless built with `--no-link` or Ableton's proprietary license). Those terms apply to compiled desktop plug-in host binaries you distribute; see `live-mix`'s native host licensing notes before shipping builds.

[![Every Frontier. Made by Every's Frontier team. Subscribe to Every](https://frontier.every.to/badge/v2/strip.svg)](https://every.to/subscribe?utm_source=frontier&utm_medium=readme&utm_content=ambient-live_footer)
