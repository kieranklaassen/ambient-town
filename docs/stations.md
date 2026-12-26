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

- **The offer.** A station that opens while another plays gets one note that names it, with **Control mode** and **Play here**. Either answer is remembered for the browser. Outside focus mode the note stands on the field's foot at every size, over no cell of the page; in focus mode it stands with the notes on the hand's top edge. Under a finger it is 40 px tall with its question on two lines, under a mouse 24 px.
- **The station cell.** In the top bar once more than one station is open, or this one is a remote. Its panel lists the stations, main first, with what each does, the switch, and the state of this station's line. In focus mode a mark on the field's top right corner opens the same panel; the focus bar gains no cell. Find has **Control mode** and **Play here**.
- **On a remote** the field, the hand, the toolbar, the transport, keys and pads work as on any station. The mixer, chains, pickers, meters, recording, Keep, export, upload, the session's cells, live input, the sound stores, audio settings and Vary are the main station's: each says so in its place, and a key or a Find command for one says its line in passing and does nothing. The folder the Mac app watches stays the app's own: it goes on being watched, its line is not shown under the main station's Local sounds, and its files are listed again once the station plays here.
- **Walk.** A remote's station list has Catch and Auto place under the switch: the remote records a sound with its own microphone and the main station keeps it as a take (`docs/walk.md`). It is the one thing a remote records.
- **A remote's own piece** is put aside when it enters control mode and is back on the field, unsaved mark and session link included, when it leaves. The account's copy is never replaced by the piece a remote was shown.
- **When the main station goes** (closed, or its line down for more than three seconds) a remote says so, keeps the piece on the field, takes no edits, and catches up by itself when the main station is back. **Play here** always works.
- **A deploy** cuts every station's line for about a second, once an hour at most. Nothing is shown for it: a note about the line appears only after three seconds.

An agent has the same: `get_stations` reads them, `set_station` enters and leaves control mode, and every other tool on a remote is refused in a sentence, run on the main station, or run against the followed piece, as `app/frontend/agent/station-routes.ts` says for each. `docs/agent-native.md` has the section "Stations: an agent on a remote".

An agent is told when another piece takes the field under it, because the station entered or left control mode or follows another main station: in the agent window the calls of the message that were still to run are not run, and an agent from outside has its next call that changes something refused once, in the same sentence, unless it has read `get_state` or `get_stations` since. What an agent changes counts as something done on the station, as a press does: a browser remembered as a remote then offers control mode in place of putting the agent's piece aside unasked.

## How it works

One station holds the piece and orders every change to it. There is no CRDT: the main station is the single writer of an operation log, and a remote is a follower that applies it.

- **Who is main.** Each station that plays holds a claim stamped by the server's clock; the oldest claim is the main station. A station entering control mode gives its claim up. A main station that reloads keeps its claim's time in `sessionStorage`, so it is main again when it is back. One whose computer slept for more than thirty seconds claims anew when it wakes, behind whoever plays by then: how long it was away is counted from when the server was last heard on its socket, since a page that slept has not seen its socket die. A remote the main station stopped listing while the remote's socket stayed open (a page whose timers the browser stopped) is asked who it is when it beats again, and is listed again.
- **The piece.** The main station sends the piece whole once (`snap`, gzipped, one message) and then every change as an `entry` with a sequence number. A remote applies entries in order; one it cannot place asks for what it missed (`need`). Every few seconds a remote's `beat` is answered with a digest of the piece at a sequence, and a remote whose digest differs takes the piece whole again.
- **An edit on a remote** is applied there at once and sent as an `op`. The main station applies it against its own piece and sends it back as an entry that names it, or answers `no`; the remote then takes its own edit back and says so. An edit made on a piece a moment older is fitted first: it does not erase a stroke that is gone, and it does not give a sound the place another remote gave it meanwhile. One with nothing left to do after that is answered `no` with `gone`, which a remote does not count as an edit lost. An edit lost on the way is sent again when the remote asks which of its edits arrived; one whose number the main station has stopped waiting for, because something the remote numbered later got there, is answered as not taken, and the remote takes it back and counts it. When another station's change lands under an edit that is still on its way, the remote makes its page's piece again from the confirmed one with that edit on top (0.5 ms for 60 strokes, 4.4 ms for 2,000). Each such piece stays in the arrangement's log until the remote has made no edit for two seconds; its page then takes the confirmed piece itself and the log starts over. It waits those two seconds so that a knob's turn that is still going stays one undo step on the main station. Undo and redo are the main station's history, pressed from anywhere.
- **A press on a remote** (Play, a key, a pad, an audition) is a `call`: the name and arguments of the agent tool that does it, run on the main station as if pressed there. A person's press older than 1.5 seconds is refused, so a remote whose line was down does not start the music late; what an agent called is run however late it arrives, since the agent waits for its answer. A letting go (a key up, an audition stopped) is never refused for being late: it is kept and sent when the line is back, and a remote that returns says what it still holds. A main station that comes back after its page loaded again knows no remote until one beats it, so each remote beats it the moment it hears it, and a press made the next moment is run. A press whose answer says something the remote must show waits for it (`answer` in `use-remote-presses.ts`): the way a stroke is played (`docs/stroke-ways.md`) is set on the main station, which makes the audio of its passes, and where it leaves the stroke as it was the remote shows its reason. What the remote can tell by itself (the piece has no room for the passes) it refuses there, and sends nothing.
- **What a remote shows of the main station** (transport, audio state, levels of the hand, perform state, session name) comes as `status` parts, and each sound's waveform as a `look`. A remote the stations stopped listing while its socket stayed open (a page that slept) is told every look again when it is heard from.
- **Order.** The server promises none, so a station numbers what it sends and each listener puts it back in order, waiting 400 ms for one that is late.
- **Two builds** pair when their `STATION_COMPAT` (`app/frontend/station/compat.ts`) is the same. A test holds a fingerprint of what the number stands for and says to raise it when that changes. Since 12 it stands for the desk of the mix too ([desks](desks.md)). A station of another number is listed, is not paired with, and the older page is told to reload. Of such a station only what it says of itself is heard (`hello`, `here`, `claim`, `yield`, and the server's `gone`); the rest is dropped where it arrives. A main station that comes back with another number is neither beaten nor followed by the remote it had: the remote waits, and its row says which of the two to load again.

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
| `call` | a remote, to its main station | Something pressed: a tool's name and arguments, and when. A catch a remote recorded (Walk) crosses as calls of `take_catch`, each with a part of the file. |
| `ack`, `answer` | the main station, to that remote | It took the call; how it came out, with the undo steps it left. |
| `held` | a remote, to its main station | What it still holds down there: notes, an audition, rides. |
| `retract` | a remote, to its main station | Take back the operation it just sent (Scatter pressed again, a drag abandoned). |
| `status` | the main station, to all | Named parts of its status, each whole. |
| `look` | the main station, to all or one | What one sound looks like: kind, length, waveform. |

## On the server

- `app/channels/station_channel.rb` is the whole of it: subscribe with a station id and a socket id, `relay`, a `gone` when a socket closes, and a look every thirty seconds at whether the socket's sign-in still stands. The account comes from the sign-in the socket was let in by, never from the page.
- `ApplicationCable::Connection` lets a socket in by a device token (the Mac app) or by the session cookie, and is identified by its session as well as its user, so that a sign-in that ends hangs up exactly its own sockets (`Session#hang_up`).
- **Messages pass in the memory of the one Puma process** (`config/cable.yml`, the `async` adapter). `test/integration/cable_one_process_test.rb` fails with the remedy if Puma is given workers. The plan first kept `solid_cable`; measured, its 20 ms poll took 9.3 % of a core while two silent stations were open and 6.4 % from then on, and stored every relayed message for ten minutes. In memory: 0.1 % with two silent stations, 2.7 % at ten messages a second, nothing stored. What is given up: a second process is not heard, so a session ended from a console, as a new password ends every one, does not hang its socket up. The channel looks for itself: every thirty seconds each subscription asks whether the sign-in its socket was let in by is still there, and the socket of one that is not is closed and told not to come back, so its page shows its person signed out. Such a station is on the line for up to half a minute after its sign-in ended.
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
| What a station keeps of the others: what each said, its socket, whether it is there | `app/frontend/station/known-stations.ts` |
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

Two of the research's three levels are built, and neither uses this line: a person a piece is shared with takes a copy, or opens the one piece and saves it, one at a time, with the panel that asks when two saves meet (`docs/sharing.md`). The account's line still never carries another account: a second account is another line of its own, and two people in one shared piece do not see each other's edits until one saves and the other opens.

Several people in one piece at once, with the server ordering the edits on a line per piece, is not built and is kept possible: "following a piece" and "having no engine" are two switches, a page ignores fields and kinds it does not know, and nothing in sharing stores "one at a time". The research is in the plan under "Sharing a piece with other people".

## What has been checked, and what has not

Checked, all on one machine, in headless Chromium, against the app run locally (the scripts are kept with the project's files under `stations/`, not in the repository; its `README.md` says how to run them):

- **The relay**, in production mode (a TLS end, Thruster, Puma) and in development: two browsers of one account subscribe, a message to all and to one arrives and is answered, a body of exactly 4 MB crosses and one a byte larger reaches nobody and leaves the socket open, a signed-out browser and one without the early-access pass are refused, signing out hangs up that session's socket and no other's, and a socket held 65 minutes was not closed by anything in the chain.
- **Numbers** (production mode, medians of 300): a message to all and its answer 6.9 ms, to one station and back 5.6 ms, a subscription 29 ms. A 738 KB piece packs to 183 KB and crosses in about 25 ms. Two silent stations cost the server 0.1 % of a core, ten messages a second 2.7 %.
- **A sign-in ended from another process**, against a real Puma with the in-memory cable: a socket let in by a device token and one let in by a cookie were each told `disconnect`, `unauthorized`, not to come back, and closed 30 seconds after they subscribed (29 after the sign-in ended); a third station of the account heard both `gone` and stayed on the line; the ended token was refused a new socket.
- **The server restarted under open sockets:** both closed with code 1006, were subscribed again 3 to 4 seconds later by the page's own rule, and nothing sent while both lines were on was lost.
- **The page**, with three signed-in browsers on the app itself (a computer that plays, a second computer, and one 390 by 844 with touch that says it is a phone), in production mode and in development; 112 checks, all passing (`rehearse-page.mjs`). The first station plays unasked and the second is offered Control mode and Play here in a note that names it. In control mode a station has the main station's piece stroke for stroke, its own put aside with its session's link, no audio context made since it entered, and an autosave that does not change. Edits cross both ways and between two remotes at the same moment; undo on one station and redo on another are the main station's history. A finger's stroke on the phone, a mouse drag on the second computer, Deal, the hand, Scatter and the pass do what they do alone, on the main station's piece. An agent that was at work on a station before its person pressed Control mode has its next edit refused once, and made after it has read the state. A phone stopped for ten seconds in the middle of a stroke, a line cut for five, a main station reloaded, Play here, two tabs of one browser, a page with a lower compatibility number, a sign-out in another tab and a main station closed for good each end as [What a person sees](#what-a-person-sees) says.
- **Numbers from that page check** (production mode, one machine, median and 95th percentile): an edit made on a remote is in the main station's piece after 27 and 48 ms and drawn on its field after 43 and 65 ms, and much the same while the main station plays; Play pressed on a remote's own cell shows on the main station after 19 and 29 ms; the two playheads are 10 and 20 ms apart; a remote is in step 88 ms after its socket is subscribed again; a phone that woke was subscribed again after 164 ms and in step 177 ms later. A tool called by an agent on a remote answers after about 190 ms: the main station's echo is back within 25, and the rest is the answer waiting, as on any station, for the page to have drawn what the call changed.
- **The engine going and coming back:** the audio context is closed 76 ms after the switch and one is live again 174 ms after; five rounds and ten quick flips leave one context.
- **The Mac app's shell:** the page's socket is let in with the sign-in the shell adds to its handshake, nothing is added for another address or window, and no token is anywhere the page can read (`desktop/README.md`).

Not checked:

- **Any real phone or tablet, Safari, Firefox, iOS.** A phone that locks, a tab the browser throttles for minutes, and a slow or lossy network were stood in for by a script or not at all.
- **Sound.** Nothing was heard: a remote was measured to build no audio context, and the main station's transport was read, not listened to.
- **The deployed server and its proxy.** The rehearsal runs the relay check through a deploy there before this merges; the page-level check has not met the real chain.
- **The Mac app as a station** beyond its shell: the plug-in host and Link Audio with a remote attached, MIDI hardware, a real microphone.
- **Two real builds.** The page with a lower compatibility number was one build made to say another number on its socket, and an older build with no stations at all was not run beside the new one.
- **More than three stations**, and a deploy under a page (the relay check has the restart; the page check has a reload).

Known and left:

- After a deploy a remote that is back before its main station waits two to four seconds.
- A remote that is lost while it auditions a sound stops the main station's own audition with it.
- `play_notes` and the preset auditions are not counted as held and let go; a remote lost in the middle of one leaves it to play out.
- A remote's look of a sound is its kind, length and waveform: it shows no pass hits and no tempo label.
- Live input stays off after the engine comes back; it is switched on again by hand.
- A piece whose packed form passes 4 MB is not sent, and a remote of it waits; the 2,000 stroke piece measured is 183 KB.
- While two stations edit at the same moment without a pause (two knobs turned at once), each remote keeps one copy of the piece for every change of the other's that lands under its own, until it has been still for two seconds: up to thirty a second, each the size of the piece (32 KB as text for 60 strokes, 1 MB for 2,000). Not making the page again at all for changes that do not meet is the step after this, and belongs with sharing a piece between people.
- Each return of the engine restarts the factory sounds' warm-up.
- A station whose sign-in is ended from a console (a new password) hears and can work the others for up to thirty seconds more.
- A client that never answers the server's close keeps its connection open, hearing nothing and heard by nobody, and the other stations are not told it is gone until it drops.
