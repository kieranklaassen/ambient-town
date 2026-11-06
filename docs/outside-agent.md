# The outside agent and ghost strokes

An agent that is not in the app at all, such as Claude Code or Codex in a
terminal, can use Ambient Town while you work in it. It reaches the same
tools as the agent pane (`docs/agent-native.md`) over a small program on this
machine, the bridge. What it proposes lands on the paint field as ghost
strokes, and you answer there with the tools already in your hand.

## Ghost strokes

A ghost is a whole stroke as it would be painted: its sound, place, length,
fades and level, drawn with a dashed ring, a faint wave and the word
*proposed*. It is held beside the arrangement and not in it, so it does not
sound, is not saved, and is not an undo step. A reload forgets it.

| With | On a ghost | What happens |
|---|---|---|
| **Paint** | Click it, or drag across several | Kept: it is a stroke like any other, under the id the proposal had. One drag is one undo step, lays down no paint of its own and needs no brush picked. |
| **Erase** | Click it, or drag across it | Dropped. A ghost over a stroke goes first; the stroke under it stays. |
| **Select** | Click it | Its sound plays, as a row in the browser does. Nothing changes. |
| Any tool | Point at it | The hint line in the toolbar says who proposed it and why, and what the tool will do. |

While ghosts wait, the toolbar counts them and offers **Keep all** and
**Drop all**. Keep all is one undo step.

The agent's side is three tools. `propose_strokes` takes what `add_strokes`
takes plus a one-line note for each stroke. `list_proposals` says what waits
and what became of the rest, and with `waitSec` it waits (up to two minutes
a call) until you have answered. `resolve_proposals` keeps or drops them for
you when you say so in words; its description tells the agent to keep only on
your word. The agent may still paint outright with `add_strokes` when you ask
it to: proposing is what its instructions tell it to do first.

At most 64 ghosts wait at once, and the last 64 answers are remembered.

## Connecting an agent

### The desktop app

The app runs the bridge itself. Open **Settings** and copy the line under
**Outside agent**, or type it:

```bash
claude mcp add --scope user ambient-live -- node /path/to/ambient-live/bridge/stdio.mjs
codex mcp add ambient-live -- node /path/to/ambient-live/bridge/stdio.mjs
```

Run it once. From then on the agent has the app's tools whenever the app is
open; Settings names the agents that are connected. The line needs `node` on
your path.

### In a browser

A browser tab cannot start a program, so start the bridge yourself and leave
it running:

```bash
npm run bridge
```

It prints the same lines. Then, in the app, **Settings**, **Outside agent**,
**On**. It is off until you switch it on, and the choice is remembered. The
app finds a bridge started later, or restarted, within a few seconds.

For a copy of the app served from somewhere other than this machine (the
deployed app, GitHub Pages), say where, so the bridge lets that page in:

```bash
npm run bridge -- --origin https://ambient.town
```

`--port` and `--home` change where it listens and where it keeps its token
(`AMBIENT_LIVE_BRIDGE_PORT`, `AMBIENT_LIVE_HOME`). The app in a browser looks
on port 47447 only.

### Over HTTP

An agent that takes an address instead of a command connects to
`http://127.0.0.1:47447/mcp` with the header `Authorization: Bearer <token>`.
`npm run bridge` prints the token; it is also in `~/.ambient-live/bridge.json`.

### When the app is closed

The agent still starts, and still sees the tools as the app last listed them.
A call is answered with "Ambient Town is not open" and what to do about it.

## Hearing a preview

`render_audio_preview` renders a short stretch, at most 30 seconds, and
returns it as sound. `master` is the whole mix of the exported loop, `sound`
is one sound's channel after its effects, pan and fader and before the
master, and `source` is a sound's own recording with nothing done to it. A
range on the timeline can go round the end (`wrapLoop`), and a `loop_seam`
is the loop's last seconds followed by its first, the join an export makes.
Master and sound times are the timeline's; source times are the recording's.
`get_state` gives a `revision` the call can be held to with
`expectedRevision`; a piece that has changed since is refused, not rendered.

The answer is two MCP content blocks: text with what the bytes are (where
they come from, their length, their level, the sounds that share a channel),
then an `audio` block of 48 kHz stereo 16-bit WAV in base64. Whether the
model hears it is up to the client: it must pass audio blocks on as audio.
Everything the tool returns, a sound's own recording too, is sent through
that client to whoever runs its model. Rendering changes nothing in the app:
not the playback, the selection, the effects nor the saved session.

The agent pane in the app shows such a call with the size of its sound and
not the sound itself, and the app's own agent window is sent no sound: the
model behind it takes no audio, and the tool tells it so. Nor is an agent
that reaches the page through the browser's WebMCP: WebMCP hands a result to
its model as it is, so the sound would arrive only as a long string of text.

## How it works

```
agent  --MCP over stdio-->  bridge/stdio.mjs  --POST /mcp, bearer token-->  bridge
agent  -----------------------MCP over HTTP, bearer token----------------->  bridge
bridge --event stream: request-->  the page  --runTool-->  POST /page/reply-->  bridge
```

The bridge (`bridge/server.mjs`) is a Node program with no dependencies. It
listens on 127.0.0.1 only and speaks the Model Context Protocol's Streamable
HTTP transport at `/mcp`: `initialize`, `ping`, `tools/list`, `tools/call`.
`bridge/stdio.mjs` is the same over stdin and stdout for agents that are given
a command; it reads the port and token from the state file and passes every
message on.

The page reaches out to the bridge, never the other way round
(`app/frontend/agent/bridge.ts`). It holds an event stream open on
`/page/events`, says which tools it has (`/page/hello`), is sent each call as
an event, runs it through `runTool` like a call from anywhere else, and posts
the outcome back (`/page/reply`). So the tools, their checks and their rows in
the agent pane are the ones the app already has, and a call acts on the page
as it is at that moment. A call shows in the pane under the agent's own name,
and the header says who is at work for a few seconds after each one.

### What is let in

- The agent's side needs the token, 32 random bytes made on first run and
  kept in `~/.ambient-live/bridge.json`, readable by you alone. Anything that
  can read that file can drive the app.
- The page's side needs no token. A browser says which site a request comes
  from, and only the desktop app (`app://ambient-live`), pages served from
  this machine (`localhost`, `127.0.0.1`, `[::1]`, any port) and the origins
  given with `--origin` are let in. A page from anywhere else is answered 403.
  The page is never shown the token.
- Requests must name `127.0.0.1` or `localhost` as their host, so a web page
  elsewhere that points a name of its own at this machine is turned away.
- Any page served from this machine counts as the app. Another local web
  server could therefore pose as it and answer an agent's calls with text of
  its own; it could not reach the real app's tools, which need the token.

### What was checked, and what was not

`bridge/*.test.mjs`, `app/frontend/agent/bridge.test.ts` and
`app/frontend/agent/tools/proposals.test.ts` run with `npm test`. The desktop
test launches the real app, connects over HTTP with the token, proposes a
stroke and keeps it with the brush. The built page was driven in headless
Chromium against `npm run bridge` with the official MCP SDK's client, over
HTTP and over the stdio command, and the output meter was read to see that
ghosts are silent and kept strokes are not.

The `claude mcp add` line was run with Claude Code 2.1, which reported the
server connected. No model has driven the app through it. The `codex mcp add`
line is written from Codex's documentation as remembered and was not run.
A hosted copy let in with `--origin` was not tried in a browser; the bridge's
side of it is tested. Nothing was listened to, and none of it has run on a
Mac or on Windows.

`render_audio_preview` is checked by `app/frontend/agent/tools/previews.test.ts`
against the test host's stand-in for the loop, whose samples say where on the
timeline they lie, and `bridge/mcp.test.mjs` checks the audio block. The real
render it calls is the export's (`app/frontend/audio/bounce.test.ts`). No
model has yet heard a preview through it, and no MCP client has been seen to
pass its audio block on.
