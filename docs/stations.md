# Stations: one account open in several places, and control mode

Open Ambient Town signed in on a computer, then on a phone, then on a tablet. The first one open is the **main station**: it plays. Each one that joins is offered **control mode**: it plays no sound, shows the main station's piece, and everything pressed on it is done on the main station, where it is heard. Any number can join, each with its own view. A phone in focus mode and a tablet on the mixer are two remotes of one piece.

Nothing here is stored in a piece or in the account. The server passes messages between the open pages of one account and keeps none of them.

## The words

| Word | What it is |
|---|---|
| **station** | One open, signed-in copy of the app: a browser tab or the Mac app. |
| **main station** | The station that plays and holds the piece. There is one per account at a time. |
| **control mode** | The mode in which a station plays nothing and works the main station. |
| **a remote** | A station in control mode. |
| **Control mode**, **Play here** | The two answers to the offer, and the two cells of the switch. |
| **the line** | The account's channel on the server (`StationChannel`), and a station's socket to it. |

`controller`, `device`, `link`, `sync`, `session`, `bridge`, `host`, `peers` and `mirror` each mean something else in this codebase and are not used for these.

## What a person sees

- **The offer.** A station that opens while another plays gets one note that names it, with **Control mode** and **Play here**. Either answer is remembered for the browser. In focus mode the note stands over the field on the bar's top edge, 40 px tall under a finger.
- **The station cell.** In the top bar once more than one station is open, or this one is a remote. Its panel lists the stations, main first, with what each does, the switch, and the state of this station's line. In focus mode a mark on the field's top right corner opens the same panel; the focus bar gains no cell. Find has **Control mode** and **Play here**.
- **On a remote** the field, the hand, the toolbar, the transport, keys and pads work as on any station. The mixer, chains, pickers, meters, recording, Keep, export, upload, the session's cells, live input, the sound stores, audio settings and Vary are the main station's: each says so in its place, and a key or a Find command for one says its line in passing and does nothing.
- **A remote's own piece** is put aside when it enters control mode and is back on the field, unsaved mark and session link included, when it leaves. The account's copy is never replaced by the piece a remote was shown.
- **When the main station goes** (closed, or its line down for more than three seconds) a remote says so, keeps the piece on the field, takes no edits, and catches up by itself when the main station is back. **Play here** always works.
- **A deploy** cuts every station's line for about a second, once an hour at most. Nothing is shown for it: a note about the line appears only after three seconds.

An agent has the same: `get_stations` reads them, `set_station` enters and leaves control mode, and every other tool on a remote is refused in a sentence, run on the main station, or run against the followed piece, as `app/frontend/agent/station-routes.ts` says for each. `docs/agent-native.md` has the section "Stations: an agent on a remote".

## How it works

One station holds the piece and orders every change to it. There is no CRDT: the main station is the single writer of an operation log, and a remote is a follower that applies it.

- **Who is main.** Each station that plays holds a claim stamped by the server's clock; the oldest claim is the main station. A station entering control mode gives its claim up. A main station that reloads keeps its claim's time in `sessionStorage`, so it is main again when it is back.
- **The piece.** The main station sends the piece whole once (`snap`, gzipped, one message) and then every change as an `entry` with a sequence number. A remote applies entries in order; one it cannot place asks for what it missed (`need`). Every few seconds a remote's `beat` is answered with a digest of the piece at a sequence, and a remote whose digest differs takes the piece whole again.
- **An edit on a remote** is applied there at once and sent as an `op`. The main station applies it against its own piece and sends it back as an entry that names it, or answers `no`; the remote then takes its own edit back. Undo and redo are the main station's history, pressed from anywhere.
- **A press on a remote** (Play, a key, a pad, an audition) is a `call`: the name and arguments of the agent tool that does it, run on the main station as if pressed there. A press older than 1.5 seconds is refused, so a remote whose line was down does not start the music late. A letting go (a key up, an audition stopped) is never refused for being late: it is kept and sent when the line is back, and a remote that returns says what it still holds.
- **What a remote shows of the main station** (transport, audio state, levels of the hand, perform state, session name) comes as `status` parts, and each sound's waveform as a `look`.
- **Order.** The server promises none, so a station numbers what it sends and each listener puts it back in order, waiting 400 ms for one that is late.
- **Two builds** pair when their `STATION_COMPAT` (`app/frontend/station/compat.ts`) is the same. A test holds a fingerprint of what the number stands for and says to raise it when that changes. A station of another number is listed, is not paired with, and the older page is told to reload.

### The messages

Every message is relayed by `StationChannel#relay` to all of the account's stations or to one, stamped by the server with the station and socket it came from and the server's time. A body over 4 MB, or one that is not an object, is dropped.

| Kind | From, to | What it says |
|---|---|---|
| `hello` | a station, to all | It opened or came back: its name, build, compatibility number, whether it plays, the packs it has. |
| `here` | any station, to the one that said hello | The same of itself. |
| `claim` | a station that plays, to all | It holds a claim, from this time. |
| `yield` | a station entering control mode, to all | It gives its claim up. |
| `gone` | the server, to all | The socket it is stamped with closed. |
| `beat` | a remote, to its main station | Its clock, and the epoch and sequence of the piece it holds. |
| `back` | the main station, to that remote | Both clocks, and the digest of the piece at a sequence. |
| `snap` | the main station, to one or all | The piece whole, and every part of the status. |
| `entry` | the main station, to all | One change to the piece, and the remote's operation it answers, if any. |
| `need` | a remote, to its main station | What it holds, when it knows it missed something. |
| `op` | a remote, to its main station | An edit made there. |
| `no` | the main station, to one remote | An operation it did not apply, and why. |
| `call` | a remote, to its main station | Something pressed: a tool's name and arguments, and when. |
| `ack`, `answer` | the main station, to that remote | It took the call; how it came out, with the undo steps it left. |
| `held` | a remote, to its main station | What it still holds down there: notes, an audition, rides. |
| `retract` | a remote, to its main station | Take back the operation it just sent (Scatter pressed again, a drag abandoned). |
| `status` | the main station, to all | Named parts of its status, each whole. |
| `look` | the main station, to all or one | What one sound looks like: kind, length, waveform. |

## On the server

- `app/channels/station_channel.rb` is the whole of it: subscribe with a station id and a socket id, `relay`, and a `gone` when a socket closes. The account comes from the sign-in the socket was let in by, never from the page.
- `ApplicationCable::Connection` lets a socket in by a device token (the Mac app) or by the session cookie together with the early-access pass, and is identified by its session as well as its user, so that a sign-in that ends hangs up exactly its own sockets (`Session#hang_up`).
- **Messages pass in the memory of the one Puma process** (`config/cable.yml`, the `async` adapter). `test/integration/cable_one_process_test.rb` fails with the remedy if Puma is given workers. The plan first kept `solid_cable`; measured, its 20 ms poll took 9.3 % of a core while two silent stations were open and 6.4 % from then on, and stored every relayed message for ten minutes. In memory: 0.1 % with two silent stations, 2.7 % at ten messages a second, nothing stored. What is given up: a session ended from a console keeps its socket until the next deploy.
- **Each cable socket sends at once** (`TCP_NODELAY`, set in the connection). Without it every second short message to one station waited about 40 ms for the one before to be acknowledged.
- The proxy's configuration is unchanged. A deploy closes every open socket when the proxy switches (close code 1006, nothing replayed); the page opens another within a second and asks for what it missed.

## In the Mac app

The page opens the socket and the shell adds the device token to that one handshake (`desktop/main.mjs`, `session.webRequest`), for the account server's `/cable` from the app's own frame only. The token never reaches the page. The server allows the origin `app://ambient-live`.

## Where the code is

| What | Where |
|---|---|
| The relay, who is let in | `app/channels/station_channel.rb`, `app/channels/application_cable/connection.rb`, `app/models/session.rb` |
| The socket: Action Cable's protocol, reopening | `app/frontend/station/cable.ts` |
| Messages, numbering, order | `app/frontend/station/wire.ts` |
| Who is open, who is main, the offer's facts | `app/frontend/station/roster.ts`, `names.ts`, `station-storage.ts` |
| Pairing of builds | `app/frontend/station/compat.ts` |
| Sending and following the piece | `app/frontend/station/publisher.ts`, `follower.ts`, `digest.ts`; `Arrangement.follow`, `adopt`, `applyForeign` in `app/frontend/pages/live/arrangement.ts` |
| Presses and what is held | `app/frontend/station/commands.ts` |
| What a remote shows of the main station | `app/frontend/station/status.ts`, `looks.ts` |
| One station, put together | `app/frontend/station/station.ts`; in the page `use-station.ts`, `use-station-notes.ts`, `use-remote-presses.ts`, `use-station-agent.ts` |
| The engine going and coming back | `use-audio-start.ts` (`on`, `onEngineGone`) and the hooks that release it |
| Where each tool and key runs on a remote | `app/frontend/agent/station-routes.ts` |
| Which sounds a remote may paint | `app/frontend/pages/live/remote-sounds.ts` |
| Every sentence a person reads | `app/frontend/pages/live/station-words.ts` |
| The offer, the cell, the mark | `station-offer.tsx`, `station-cell.tsx` |
| The agent's tools | `app/frontend/agent/tools/stations.ts` |

## Sharing a piece with other people

Not built here, and kept possible: the account's line never carries another account, "following a piece" and "having no engine" are two switches, and a page ignores fields and kinds it does not know. The research, with three levels (a copy; one piece, two accounts, one at a time; several at once with the server ordering the edits), is in the plan under "Sharing a piece with other people".

## What has been checked, and what has not

Checked, all on one machine, in headless Chromium, against the app run locally (the scripts are kept with the project's files under `stations/`, not in the repository; its `README.md` says how to run them):

- **The relay**, in production mode (a TLS end, Thruster, Puma) and in development: two browsers of one account subscribe, a message to all and to one arrives and is answered, a body of exactly 4 MB crosses and one a byte larger reaches nobody and leaves the socket open, a signed-out browser and one without the early-access pass are refused, signing out hangs up that session's socket and no other's, and a socket held 65 minutes was not closed by anything in the chain.
- **Numbers** (production mode, medians of 300): a message to all and its answer 6.9 ms, to one station and back 5.6 ms, a subscription 29 ms. A 738 KB piece packs to 183 KB and crosses in about 25 ms. Two silent stations cost the server 0.1 % of a core, ten messages a second 2.7 %.
- **The server restarted under open sockets:** both closed with code 1006, were subscribed again 3 to 4 seconds later by the page's own rule, and nothing sent while both lines were on was lost.
- **The page** (unit tests aside): a main station and a second browser, one of them 390 by 844 with touch. The offer names the main station and its two cells are 40 px tall and on the screen; Control mode shows the main station's piece and puts the remote's own aside; a stroke added on the remote is in the main station's piece and Play on the remote starts the main station; the mark opens the list; Play here brings the remote's own piece back.
- **The engine going and coming back:** the audio context is closed 76 ms after the switch and one is live again 174 ms after; five rounds and ten quick flips leave one context.
- **The Mac app's shell:** the page's socket is let in with the sign-in the shell adds to its handshake, nothing is added for another address or window, and no token is anywhere the page can read (`desktop/README.md`).

Not checked:

- **Any real phone or tablet, Safari, Firefox, iOS.** A phone that locks, a tab the browser throttles for minutes, and a slow or lossy network were stood in for by a script or not at all.
- **Sound.** Nothing was heard: a remote was measured to build no audio context, and the main station's transport was read, not listened to.
- **The deployed server and its proxy.** The rehearsal runs the relay check through a deploy there before this merges; the page-level check has not met the real chain.
- **The Mac app as a station** beyond its shell: the plug-in host and Link Audio with a remote attached, MIDI hardware, a real microphone.
- **Two builds of different compatibility numbers** in two real browsers: the refusal is unit-tested.

Known and left:

- After a deploy a remote that is back before its main station waits two to four seconds.
- A remote that is lost while it auditions a sound stops the main station's own audition with it.
- `play_notes` and the preset auditions are not counted as held and let go; a remote lost in the middle of one leaves it to play out.
- A remote's look of a sound is its kind, length and waveform: it shows no pass hits and no tempo label.
- Live input stays off after the engine comes back; it is switched on again by hand.
- A piece whose packed form passes 4 MB is not sent, and a remote of it waits; the 2,000 stroke piece measured is 183 KB.
- An agent's call from a remote that takes over 1.5 seconds to arrive is refused as a late press is; it asks again.
- Each return of the engine restarts the factory sounds' warm-up.
