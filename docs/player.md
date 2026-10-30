# The set player

A piece is composed in Ambient Town. The set player plays it somewhere else:
inside a game, on a site, in an installation. It is one page that goes in a
frame, opens a piece saved as a `.ambient` file, and does what the page around
it asks: go to a scene, turn a dial, play a cue, bring a sound in or out. It
tells that page where the music stands and when each bar and beat falls, so
what is on screen can move with it.

The piece is played by the same engine as in the app, live: every pass of the
loop draws its chances again, a scene morphs in on the bar, a cue lands on the
beat. Nothing is rendered ahead to a file.

Perform mode ([perform.md](perform.md)) is where the scenes and cues are made.
The player only plays: it changes nothing in the piece, and it keeps nothing
in the browser of whoever hears it.

## What there is

| | |
|---|---|
| `player.html` | The player's page, in the static build (`npm run standalone` writes it to `standalone/dist`). It is what goes in a frame |
| `player-client.js` | The few lines a host page needs, as one module with nothing to install (`npm run player:client`; `player-client.iife.js` is the same as a plain script that leaves `AmbientTownPlayer` on the page) |
| `demo.html` | A small game that uses both: a town to walk through, where each place is a scene. Its piece is inside its own script, so it plays on a host that serves no archives. `demo.html?frame` is the town alone, for another page to hold in a frame |
| `town.ambient` | The same piece as a file, for a page of your own: four sounds, four scenes, one cue |

Serve `standalone/dist` from any file host and open `demo.html`.

## From a game

```js
import { openPlayer } from './player-client.js'

const player = await openPlayer({ src: 'https://your.host/player.html', piece: './town.ambient' })

startButton.onclick = () => player.play('Square') // a browser lets sound start only on a press

player.go('Harbour')                      // on the next bar, morphing in as the scene says
player.go('Night', { on: 'now', over: 0 }) // a cut, at once
player.dial('energy', 0.3)                // 0 to 1
player.dial('tone', 0.8, { seconds: 2 })  // gliding there
player.cue('Bell')                        // once, on the next beat
player.sound('Hill wind', false)          // one sound out, on the next bar
player.follow(true)                       // scenes hand over by their own rules
player.reset()                            // the piece as composed
player.volume(0.6)                        // in the game's own mix; nothing of the piece changes
player.stop()

player.on('bar', ({ bar, time, now }) => pulseIn(time - now))
player.on('scene', ({ name }) => showPlace(name))
```

`openPlayer` puts the frame in the page and answers once the piece is open.
With `into: element` the frame fills that element and shows the piece's field,
with Play and a button for each scene. Without it the frame is in the page and
not seen.

Scenes, dials, cues and sounds are named by their name or their id, and a name
is matched without regard to case. A name the piece does not have is refused
with the names it does have.

Every call answers with where the player stands (`PlayerState`): the piece's
name, whether the sound is on and the piece playing, its tempo, its scenes,
cues, dials (where each stands and where it rests) and sounds (in or out), the
scene the music is in and the one that waits, and `silent`: the sounds of the
piece that have no audio here, each with why.

### What it tells

| Event | When | Carries |
|---|---|---|
| `ready` | The player's page listens | `version` |
| `state` | Something in the state changed | The whole state |
| `queue` | A scene waits for its line, or (`id` null) no longer does | `id`, `name`, `beats` until it lands |
| `scene` | The music comes into a scene (`id` null: as composed) | `id`, `name`, `time`, `now` |
| `cue` | A cue plays | `id`, `name`, `time`, `now` |
| `bar` | A bar begins | `bar` and `pass` (the times the loop has come round), both from 1, `time`, `now` |
| `beat` | A beat begins | `bar`, `beat`, `pass`, `time`, `now` |

`time` is when it falls on the player's audio clock and `now` what that clock
read when the event was sent, both in seconds. An event is sent about a tenth
of a second before what it tells of is heard (the first bar line of a start a
fifth of a second before), so `time - now` is how long the host has: draw the
pulse then, and it is on the beat.

A line is told only while it is still to come. When the player's page is held
up for longer than that tenth of a second (a machine with too much to do), a
beat that fell in the meantime is not told afterwards. `bar`, `beat` and
`pass` are counted by the music, not by the events, so a host that keeps
count reads them and never adds one a message.

### The messages themselves

The client is a convenience. Underneath are plain objects over `postMessage`
(`app/frontend/player/protocol.ts`), each tagged `ambientTownPlayer: 1`:

```
host to player   { ambientTownPlayer: 1, id, call, args }
player to host   { ambientTownPlayer: 1, id, ok: true, result } or { …, ok: false, error }
player to host   { ambientTownPlayer: 1, event, data }
```

The calls: `open` (`file`, the bytes, or `url`), `play` (`scene`), `stop`,
`go` (`scene`, `on`, `over`), `dial` (`dial`, `value`, `seconds`), `cue`
(`cue`, `on`), `sound` (`sound`, `in`, `on`), `follow` (`on`), `reset`
(`seconds`), `volume` (`value`), `state`. `on` is `"now"`, `"beat"`, `"bar"`
or a number of bars. So a game engine with its own web view, or a host written
in something other than JavaScript, can speak it without the client.

The player answers only the window that holds it. Calls are done one after
another in the order they came, so a `play` sent while a piece is still
opening waits for it.

## With no game: a frame and nothing else

```html
<iframe src="https://your.host/player.html?piece=https://your.host/town.ambient"
        allow="autoplay" style="width: 100%; height: 240px; border: 0"></iframe>
```

The piece named in the address is opened at once, and the person presses Play
or a scene. Opened in a tab of its own, the page also takes a `.ambient` file
dropped on it or chosen with Open a piece.

A session file is a zip, and a page inside another site's frame may hand the
save to that site, which names it `.zip`. It is the same file: the player and
the demo take it under either name.

In a frame under 480px wide the scenes have a row of their own under Play and
the piece's name, and a second row when they are many.

## What a piece needs

Save the piece from the app as a file (File, then Save; Save As in the desktop
app). The file carries the
score, the scenes and cues, the recipes of made sounds, the audio of recorded
takes and the audio files of Local and Library sounds on the field. Factory
and generated sounds are made again in the player, from their names, and so
is what a stroke's paint says of them: the variant it plays, its chords in
turn, and the different passes of the way it is played
(`docs/stroke-ways.md`), whose turns the player lays from the stroke's word
as the app does.

A cue's sound travels with the file as a painted sound's does, whether or not
it is also on the field. A file saved before that was so carries a cue's made
sound, take, Local or Library sound only when the sound is painted too: the
player lists such a cue's sound under `silent` and plays the rest. Saving the
piece again puts it in.

## What is not played

- The chord loop and the keys. In the app the chords play once they are
  started; the player does not start them.
- Ageing (strokes sinking as the loop turns).
- A plug-in hosted by the desktop app.

## Where it runs, and where it has not

Everything here was driven in headless Chromium: a host page on one address
holding the player from another, in a frame one pixel large, with the piece
sounding (read from the engine's own meter), beats a steady half second apart
at 120, each told ahead of time, scenes landing on the bar. Nobody listened.

Not tried: Safari, Firefox, a phone, a real game engine's web view.

One thing is known to differ between browsers. A browser lets sound start
only after a press, and they do not agree on whether a press on the host page
counts for a frame from another site. Chromium accepts it with
`allow="autoplay"` on the frame, which the client sets. Where a browser wants
the press inside the frame, `play` is refused and says so: show the frame
(`into`) and let its own Play be pressed, or serve the player from the same
site as the game.

The engine keeps time from a worker, so a frame nobody sees is not slowed down
the way a page's own timers are. One thing still runs on the page's timers:
the Space dial coming in with a scene. Where a browser slows a hidden page's
timers, Space would move in coarser steps while the scene itself, Energy and
Tone come in as written. That follows from the code; it has not been seen.

## Where it lives

| File | What it holds |
|---|---|
| `app/frontend/player/protocol.ts` | The messages, and reading them |
| `app/frontend/player/client.ts` | The host page's side: the frame, the calls, the events |
| `app/frontend/player/bridge.ts` | The player's side: does the calls on the open piece, sends state and events |
| `app/frontend/player/piece.ts` | From the bytes of a file to an engine that plays it and a rig to perform it with |
| `app/frontend/player/shelf.ts`, `worker-clock.ts` | Takes held in memory; a clock from a worker |
| `app/frontend/player/view.ts` | The field as the shown frame draws it |
| `app/frontend/player/stage.ts`, `wander.ts` | A playable piece on the Square: see below |
| `standalone/player.html`, `player.ts` | The page |
| `standalone/demo.html`, `demo.ts`, `public/town.ambient` | The demo and its piece |
| `vite.town-piece.ts` | Hands the piece to the demo's script, in both builds |

## On the site

The site serves both pages of the static build, with the script its own build
makes of them (`app/controllers/concerns/standalone_page.rb`,
`app/frontend/entrypoints/town.ts` and `player.ts`):

| | |
|---|---|
| `/town` | The demo. It asks for its player beside itself, as the static build does |
| `/player.html` | The player |

Both ask for no sign-in and are sent with no cookie. While the site asks for
an early access code both are behind it, as the landing page is: the code
leads back to the one that was asked for. The landing page holds the town in
a frame once a visitor presses for it: `/town?frame&play`. `frame` leaves the
town and its two bars alone on the page, with the player in it and not seen.
`play` starts the piece as soon as it is open, since the press was made on
the page that holds it;
where a browser wants the press in the frame, Start is left to be pressed.

The site lets its own pages hold these in a frame and no other site's: a game
somewhere else still serves the static build from a host of its own.

## A playable piece on the Square

A piece published to the Square as playable ([publishing.md](publishing.md),
"A playable piece") is played by the same code, with no frame and no messages:
the piece's page calls it directly.

`openStage` (`app/frontend/player/stage.ts`) fetches the piece from its
address, opens it with `openPiece` and stands a bridge on it that no window
speaks to. What it hands the page is a stage: where the piece stands (its
scenes, dials, sounds and cues, whether it plays, whether it plays by itself),
the moves a visitor has (play and stop, a scene, a dial, a sound in or out, a
cue, reset), and `show`, which draws the field on a canvas and takes a press
on a stroke. Three things are the stage's own:

- **The audio context is made before anything is waited for**, so that called
  from a press the browser lets it sound. `openPiece` takes it as `context`.
- **By itself** (`wander.ts`). Told of each bar by the rig, it goes from scene
  to scene and drifts the dials no scene sets, through the rig's own `go` and
  `dial`, so where a dial reads is where it is. It knows nothing of an engine
  and is tested against a stand-in. A piece whose maker wrote follow rules is
  left to them (`PerformRig.follow`).
- **A hand takes the piece.** Any move but a cue turns By itself off, and
  `byItself(true)` resets over two seconds and goes on from the scene the
  music was in.

The stage is a script of its own, `app/frontend/entrypoints/playable.ts`. The
Square's page is given its address by the server and asks for it with
`import()` (`pages/public-pieces/stage-engine.ts`), so neither the Square's
own script nor the process that renders its pages on the server carries the
engine. The build keeps what an entry exports for this
(`preserveEntrySignatures` in `vite.config.ts`): without it that file is built
empty.
