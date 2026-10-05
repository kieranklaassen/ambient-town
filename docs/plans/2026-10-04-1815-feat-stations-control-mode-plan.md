---
title: Stations and Control Mode - Plan
type: feat
date: 2026-10-04
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Stations and Control Mode - Plan

## Goal Capsule

- **Objective:** With the account open on several devices, one of them plays the sound and the others are silent remote controls: each shows the same piece as it changes, has its own view, and whatever is pressed on it is heard on the one that plays.
- **Means:** Each open page holds one WebSocket to a relay on the Rails app; the playing page orders every change to the piece and the others replicate it and send their presses to it (KTD1, KTD2, KTD5).
- **Authority:** the owner's request, then the Key Decisions marked session-settled, then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are bets the owner has not confirmed; a correction from the owner outranks them.
- **Stop conditions:** stop and report if a long-lived connection cannot be held through the shared proxy without changing the proxy's configuration, if the Mac app cannot open the connection without its token reaching the page, or if replicating the piece needs a change to the saved form of a piece.
- **Execution profile:** one pull request against `main` in `ambient-live`, no change to `live-mix`, checked with the repo's own commands run locally because GitHub Actions is not starting jobs on this repository.
- **Who finishes:** the pull request is opened as a draft and held. It merges only after the deploy rehearsal has run its head as an upgrade from the live build and back, with a connection held through the real proxy chain and a deploy made under an open connection. Trying it on a real phone, an iPad and the Mac app is the owner's.

---

## Product Contract

### Summary

An open copy of the app signed in to an account is a station. The first station to open plays the sound and is the main station. A station that opens after it is offered control mode: it goes silent, shows the main station's piece, and sends everything pressed on it to the main station. Any number of stations can be in control mode at once, each with its own view, so a phone and an iPad in focus mode are two remote controls for the computer that sounds.

### Problem Frame

The app is one page with one audio engine and one piece. Opening it on a second device gives a second, unrelated piece with its own sound. Two tabs in one browser overwrite each other's autosave, and two devices on one account meet only when one saves to the account and the other is asked whether to open the newer save.

The owner plays on a computer with good speakers and wants to hold the controls in his hands: focus mode on a phone, another view on an iPad, every press heard on the computer. Nothing connects the devices today. The server already mounts Action Cable at `/cable` with `solid_cable`, with a connection class and no channel, and nothing in the page speaks to it.

### Key Decisions

- **The devices talk over WebSockets.** (session-settled: user-directed — chosen over polling the account's save endpoint: control needs push both ways.) Governs R1.
- **A station in control mode plays no sound.** (session-settled: user-directed — chosen over every device playing its own copy in step: the sound is wanted on the main computer.) Governs R4.
- **The first station open is the main station, and one that joins is offered control mode.** (session-settled: user-directed — chosen over the newest device taking over the sound: the owner's words.) Governs R2, R3.
- **The pull request is held for a deploy rehearsal before it merges.** (session-settled: user-directed — chosen over merging on local checks alone: it touches sign-in and what the server runs behind a proxy shared with other sites.) Governs R25 and the Definition of Done.
- **The choice is remembered for each browser.** A phone made a remote once is a remote the next time without a question. Only an answer to the offer, or the switch in the station cell, is remembered. Governs R3, R7.
- **A remote stays with the station it attached to.** With two computers playing on one account, a remote's piece never changes under the person's hands because one of them reloaded or woke. Governs R20, R29.
- **Stations pair on a number raised by hand, not on the build.** The engine pin moves several times a day and the Mac app is built by hand, so two honest builds seldom match; they pair as long as they speak the same messages and read the same piece. Governs R21.
- **Nothing takes the sound over by itself.** When the main station goes away, remotes wait; a phone in a pocket never starts sounding. Governs R20.
- **A remote paints only sounds the main station can play.** A made sound or a take lives in one browser, under a number that names another sound elsewhere, and the Mac app does not list the account's Library. Governs R16.
- **Panes that read the audio engine are switched off on a remote in this version.** Focus mode, the field and the top bar need no engine; the mixer and the device chains do. Governs R18.

### Requirements

**Stations and roles**

- R1. Every open page signed in to the account, on the Rails site or in the Mac app, holds one WebSocket and is known to the account's other open pages within 2 seconds of opening. The static build never connects.
- R2. A station that opens with no remembered choice and finds no main station becomes the main station without being asked, and plays as the app does today. A station that was offered a choice and sees the main station go before answering does the same.
- R3. A station that opens with no remembered choice and finds a main station is offered two answers, Control mode and Play here, and the answer is remembered for that browser. An answer given when the main station is another tab of the same browser holds for that page only, and so does Play here pressed while waiting for a main station.
- R4. A station in control mode, a remote, makes no sound and holds no audio engine.
- R5. Any number of remotes can be attached to the main station at once.
- R6. Leaving control mode gives the device back its own piece as it was when it entered, with its unsaved mark and its link to a saved session as they were, and its sound. This holds when the main station is another tab of the same browser and when the remote was reloaded in between.
- R7. A station whose remembered choice is Play here opens playing on its own and is not asked. One whose remembered choice is Control mode attaches when a main station exists; while none exists it works as the app does today and says that no main station is open. When a main station appears later it attaches by itself only if nothing has been pressed on it since it opened; otherwise it shows the offer.
- R8. Every station shows which station it is and which others are open, and lets the person switch between control mode and playing here, in the full layout and in focus mode.

**The piece**

- R9. A remote shows the main station's piece and follows every change to it as the change is made.
- R10. An edit made on a remote shows on that remote in the frame it is made and lands on the main station; every station ends on the same piece, in the order the main station applied the edits.
- R11. Undo and redo pressed on any station step the one history the main station keeps.
- R12. Changes nobody pressed for, such as strokes ageing as the loop comes round and a decoded sound's length, are made by the main station only.
- R13. A remote never writes the main station's piece into this device's own autosave or into the account, and never offers a newer save. While it is a remote nothing reads or writes its saved sessions: no pull, no push, no change to the session link, and a pull that was under way when it entered is finished first.

**What is pressed besides the piece**

- R14. Play, pause, stop, placing the playhead, the pass, tape speed, tempo, notes, chords playing, perform moves and auditions pressed on a remote happen on the main station, and the remote shows the main station's playhead, play state, perform state and undo state.
- R15. Each station keeps its own view: focus mode, the hand, the tool and brush, zoom and follow, panes, theme and selection.
- R16. On a remote the person can paint any sound already in the piece, and the factory sounds, the pack sounds and the account's Library sounds that the main station says it can play. A stroke that carries a variant of its sound shows and moves as it is; a new stroke laid on a remote takes the plain sound whatever Vary is set to, and Vary is switched off there. This device's own made sounds, takes and local files are not offered while it is a remote, and the controls that make a sound (New and a worded Sketch in focus mode) are switched off as in R18.
- R17. Strokes on a remote are drawn with their waveforms.
- R18. On a remote the mixer, the device chains, the instrument and effect pickers, the meters, recording, Keep, export and the session controls are shown switched off, each with a line saying it is worked on the main station.

**Holding together**

- R19. After the socket drops, which happens at every deploy, a station reconnects by itself and a remote is in step again without a reload. An edit a remote made in the gap is applied or is dropped where the person can see it, never half applied.
- R20. When the main station goes away, remotes keep the piece on the screen, say that the main station is gone, and attach again by themselves when it is back. A silent station never starts sounding by itself. When the main station loses a remote, whichever of the two dropped off the line, it lets go of anything it held for that remote (its notes, a tape speed, an audition, a held perform ride).
- R21. Two stations pair when they carry the same compatibility number, which is raised by hand when a message, the piece's stored form or an operation changes. When they differ, the joining station does not attach and names the station that is older and has to be reloaded or updated. Each station shows the other's build.
- R22. A remote whose piece no longer matches the main station's is noticed within 10 seconds and takes the piece again whole.

**Who may connect**

- R23. The socket admits a signed-in session that passes early access, by cookie, or a device token, and a station hears only its own account's stations. The Mac app's token never reaches its page.
- R24. A sign-in that ends, by signing out or by a new password, loses its socket.
- R25. A build from before this change, in a tab or in the Mac app, behaves as it does today against the new server. The proxy's configuration is not changed, and nothing new is stored in a piece.

**Agents**

- R26. An agent can read the stations and switch this one between control mode and playing here, through two tools with their rows in the coverage matrix, and `get_state` says which station this is and where what the agent does is heard.
- R27. On a remote every tool acts on the main station, runs on this device, or refuses in a sentence that names the main station. None answers from a silent engine, and none tells the agent to start audio.
- R28. A call an agent made on another station shows in the main station's agent pane with that station's name. A person's presses on a remote are not listed there.

**More than one computer playing**

- R29. A remote follows the station it attached to. It changes to another main station only when its own goes into control mode, which it says in a line, or has been gone for 30 seconds. A main station that reloads or loses its line for less than 30 seconds is the main station again when it returns.
- R30. A press on a remote that cannot reach the main station within 1.5 seconds does not happen later. The remote shows that the line is down. Two things are kept and sent again: an edit to the piece (R19), and a letting go (a key released, an audition stopped, a ride released), which is safe late and unsafe lost.

### Key Flows

- F1. The second device
  - **Trigger:** the account is open in the Mac app; the owner opens the site on a phone and signs in.
  - **Steps:** the phone connects and hears the main station; it shows the offer; the owner presses Control mode; the phone's own piece is put aside, its engine closes, and the Mac's piece appears; a stroke painted on the phone sounds on the Mac.
  - **Covered by:** R1, R3, R4, R9, R10, R13
- F2. The phone the next day
  - **Trigger:** the phone, remembered as a remote, is opened while the Mac app is open.
  - **Steps:** it connects, finds the main station and attaches without a question.
  - **Covered by:** R7
- F3. The remote opened first
  - **Trigger:** the phone, remembered as a remote, is opened while nothing else is open.
  - **Steps:** it works on its own piece and says no main station is open; the Mac app opens and becomes the main station; the phone attaches.
  - **Covered by:** R2, R7, R20
- F4. The main station goes away
  - **Trigger:** the Mac's lid closes while two remotes are attached.
  - **Steps:** both remotes say the main station is gone and keep the piece on screen; the lid opens; the Mac's page reconnects; both remotes attach again and catch up.
  - **Covered by:** R19, R20
- F5. A deploy under a drag
  - **Trigger:** every socket closes while a stroke is being dragged on a remote.
  - **Steps:** the drag goes on locally; the socket reopens; the remote says what it holds; the main station sends what it missed; the remote sends the drag's edits again; both end on the same piece.
  - **Covered by:** R10, R19
- F6. Leaving
  - **Trigger:** Play here is pressed on a remote.
  - **Steps:** the remote detaches; its own piece, put aside when it entered, comes back with its marks; its engine is built; it plays on its own and is remembered so.
  - **Covered by:** R6, R7
- F7. Two computers playing
  - **Trigger:** the Mac app is the main station with a phone attached, and the site is open and playing on a second computer.
  - **Steps:** the Mac app's page reloads; the phone says the main station is gone and keeps the Mac's piece; the Mac app is back within seconds and is the main station again; the phone catches up. The second computer's piece never appears on the phone.
  - **Covered by:** R29
- F8. The phone wakes
  - **Trigger:** a remote's phone was locked for a minute and is unlocked.
  - **Steps:** the page opens its socket at once, says what it holds, takes what it missed or the piece whole, and measures the clock again before its playhead runs.
  - **Covered by:** R19, R22, R30

### Acceptance Examples

- AE1. **Covers R10.** Given two remotes that each paint a stroke of the same sound within the same 50 ms, when both edits reach the main station, then all three stations hold both strokes, each at the beat it was painted on, and the sound's level lane covers both.
- AE2. **Covers R10, R19.** Given a remote that moves a stroke which another station erased a moment before, when the move reaches the main station, then it is refused, the stroke disappears on the remote, and the remote's other pending edits still land.
- AE3. **Covers R11.** Given a stroke painted on a remote, when undo is pressed on the main station, then the stroke goes on every station; when redo is pressed on the other remote, it comes back on every station.
- AE4. **Covers R6, R13.** Given a phone with an unsaved piece of its own that is linked to a saved session, when it enters control mode, works for a while and leaves, then the piece is on the field exactly as it was, still marked unsaved and still linked, and the account's copy has not replaced it.
- AE5. **Covers R14.** Given the main station's audio is still waiting for a first click, when Play is pressed on a remote, then the remote says the main station is waiting for a click on that device and its playhead does not run ahead of a sound that is not there.
- AE6. **Covers R21.** Given a remote and a main station built from different `live-mix` commits with the same compatibility number, when the remote opens, then it attaches. Given a remote left open from before a deploy that raised the number, when it reconnects, then it does not attach and says that this page is the older one and has to be reloaded.
- AE7. **Covers R24.** Given a remote attached by cookie, when that browser signs out in another tab, then the remote's socket closes, it is not admitted again, and it leaves control mode and shows the signed-out state.
- AE8. **Covers R30.** Given a remote whose socket has been closed for 5 seconds, when Play is pressed on it and the socket then reopens, then the main station does not start playing.
- AE9. **Covers R3, R6.** Given two tabs of one browser, the second in control mode, when the first is reloaded, then it is the main station again, and when the second leaves control mode it gets its own piece and not the first tab's.

### Success Criteria

- On one machine against the app run in production mode (Thruster in front of Puma, TLS on localhost), an edit made on a remote is in the main station's piece within 150 ms at the 95th percentile, and a press of Play on a remote starts the main station's transport within the same bound.
- A remote is in step within 3 seconds of its socket reopening.
- A thousand random edits interleaved from a main station and two remotes over a line that reorders and delays messages leave three byte-identical serialized pieces.
- A page in control mode has constructed no `AudioContext` since it entered.
- With one socket open and nothing sent, the Rails process uses less than 3 % of a core.

### Scope Boundaries

Considered and not built:

- A CRDT library such as Yjs. The piece's whole-map entries would have to be remodelled key by key before it helped, and the main station already gives every change one order (KTD1). What would change the call: a wish to edit the same piece on two devices with no main station, or offline.
- Rate limiting on the relay. Only the account's own signed-in devices can send, and a page that floods hurts only that account. What would change the call: accounts shared between people.
- Server-side presence in a table. Rows go stale at every deploy and need a heartbeat and a reaper anyway; stations announce themselves instead (KTD2).
- Keeping a remote's edits across a reload of the remote. They are either on the main station already or were refused.
- Pairing only on the same `live-mix` commit. It is the strictest rule and the simplest, and it would refuse the Mac app against the site on most days (R21).
- Keeping a phone's screen awake with a wake lock while it is a remote. A phone that sleeps comes back in step (F8); what would change the call is the owner finding the wake-up too slow in use.
- The newest playing station becoming the main station. It contradicts the owner's "the first one", and with R29 the order only matters at the moment a remote first attaches.

### Deferred to Follow-Up Work

- The mixer, device chains, instrument and effect pickers and meters on a remote, drawn from the piece and from readings the main station sends. Next after this pull request.
- Handing the sound to another station, and taking the piece along when the main station closes.
- The main station's full lists of made sounds and takes in a remote's browser, beyond the sounds already in the piece.
- Recording, Keep, export, live input, uploads and the session controls (new, open, save, the session's files) worked from a remote, by a person or by an agent. In this version they refuse on a remote with a sentence that names the main station (R27): each one hands back a file or replaces the piece, and where that lands needs its own design.
- Vary giving a stroke painted on a remote a variant of its own; in this version it takes the plain sound.
- Picking, from the station list, which playing station a remote controls. In this version a newcomer is offered the one that has been open longest, and to move a remote the other computer is put into control mode or closed.
- A direct connection between devices on one network for note latency below what the relay gives.
- Naming a station by hand, and removing one from another station.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The main station orders every change; stations replicate its operation log. No CRDT library.** Every write to a piece already passes `ScoreDocument.apply` as a plain JSON operation with a dense sequence number, and the same operations in the same order give byte-identical pieces. A CRDT would need `meta.beats`, the markers, the perform set and the chords rewritten as per-key structures and would leave undo, which must be one line on the station that sounds, unsolved.
- KTD2. **The server is an authenticated relay and holds no state.** `StationChannel` streams one line per account and one per station, stamps each relayed message with its sender and the server's time, and caps its size. Presence, roles, replication and commands are client-side TypeScript, tested against an in-memory line. No migration.
- KTD3. **A remote's edits are optimistic.** It applies its own operation at once, sends it with the main sequence number it was based on, and keeps a confirmed piece plus its pending operations. When an entry from someone else arrives under pending operations, or its own echo differs from what it sent, it rebuilds its local piece as confirmed plus pending with one `score.replace` amendment. An operation the main station cannot apply is refused, dropped on the remote, and the rebuild shows it gone.
- KTD4. **Edits meet on the main station in arrival order, with three repairs for writes built on a stale piece.** A remote sends its change to `meta.beats` as the entries it set and removed, and the main station merges them into its own map. After applying a stroke edit whose base was behind, the main station runs the arrangement's existing `settle`, which re-derives fades and level lanes. A `clip.remove` naming a clip the main station no longer has is skipped and the rest of its batch applies, since that removal has already happened; a remote's commit also leaves the sweep of aged-away clips to the main station (R12). Other whole-value writes take the last writer.
- KTD5. **Everything pressed that is not an edit of the piece travels as an agent-tool call.** The remote sends the tool's name and arguments; the main station runs it through `runTool` with a new caller kind, `station`, and answers. The main station publishes a small status in the other direction: transport with a clock anchor, undo state, audio status, the perform snapshot, the chords step, the session's name and unsaved flag.
- KTD6. **A remote has no `AudioContext`.** Entering control mode closes the engine and the page goes on in the state it already supports before audio has started. This is the only silent mode in which none of the engine's own amendments to the piece can fire. Leaving builds the engine again through the same start path.
- KTD7. **The main station is the playing station with the earliest claim, and a remote keeps the one it attached to.** A station that plays by choice or by default (`Main`, `Alone`) holds a claim stamped with the server's time; ties break on the station's id. A station in `AloneUnclaimed` sounds but holds no claim, says in its `hello` that it does not play, and is never counted as a playing station. A station entering control mode gives its claim up. Every station computes the same answer from the same messages, and no server code decides. The claim's time is kept in `sessionStorage` beside the time the page was last on the line, so a page that reloads or reconnects within 30 seconds claims with the time it had, and one that was away longer claims anew; the others forget a claim after its station has been gone for the same 30 seconds. A computer that slept for hours does not take the main role back from the station that has the remotes. The earliest claim decides which station a newcomer is offered; a remote already attached ignores the order and follows its station until that one yields or the 30 seconds pass (R29).
- KTD8. **Order and loss are handled on the line, not assumed.** Action Cable may reorder messages in both directions and replays nothing after a reconnect. Each sender numbers its ordered messages and receivers hold a short reorder buffer. Every page load has a `run` id of its own, carried in `hello` and in each ordered message; receivers keep a sender's numbering, applied set and seen call ids by station and run and start them again when the run changes, so a station that reloads under the same id is not read with its old counters. An epoch is the main station's run plus its count of loaded pieces. A remote reconnects by saying which epoch and sequence it holds and gets the entries since, or the piece whole when the epoch is another. Pending operations are sent again and the main station ignores the ones it has applied. The follower, which owns the pending list, sends at most 30 `op` messages a second: what it has not yet sent goes as one batch in order, and its pending list holds exactly what it sent. A digest of the serialized piece rides on the main station's answers to beats.
- KTD9. **The page speaks Action Cable's protocol with a small client of its own.** The protocol is three client messages and five server ones. A client written here takes its socket as a parameter, which the tests and the fallback in KTD10 need, reconnects on its own schedule, and treats a subscription the server never confirms as "no stations on this server" and stays quiet.
- KTD10. **In the Mac app the page opens the socket and the shell adds the token to that one handshake.** The shell's `session.webRequest` adds `Authorization: Bearer` to requests for the account server's `/cable` made by the app's own frame, and the server allows the origin `app://ambient-live`. The token stays in the shell and the request uses Chromium's network stack like every other account request. If Electron will not add a header to a WebSocket handshake, the fallback is a socket held by the shell and relayed over IPC, behind the same client.
- KTD11. **Production's cable passes messages inside the one Puma process (the `async` adapter), and each cable socket is told to send at once.** Changed on 2026-10-05 from "`solid_cable` stays, polled every 20 ms", which the measurement of U13 refused: with two silent stations open the poll took 9.3 % of a core, and 6.4 % from then on, against the 3 % of Success Criteria; at 100 ms it met that and missed the 150 ms; every relayed message, whole pieces among them, was written to the cable database for ten minutes with two log lines each. In memory the same run takes 0.1 % of a core with two silent stations and nothing is stored. The site runs one Puma process with no workers, and `test/integration/cable_one_process_test.rb` fails with the remedy if that changes. What it gives up: a second process is not heard, so a session ended from a console does not hang its socket up (signing out in the app runs in the web process and hangs up at once). Since the code review of 2026-10-05 the channel looks for itself: every thirty seconds each subscription asks whether its sign-in still exists, and closes the socket of one that does not. The `cable` database stays in `config/database.yml`, unused as it is on `main`. Second finding of the same run: Puma started by `bin/rails server` leaves each socket holding a short message back until the one before it is acknowledged, about 40 ms on every second message to one station; `ApplicationCable::Connection` sets `TCP_NODELAY` on the socket Puma hands over. Together: a message to all and its answer, 59.1 ms before and 6.9 ms after (medians, this machine).
- KTD12. **A remote asks and the main station answers.** A remote sends a beat every 4 seconds; the main station answers from its message handler, which runs in a throttled background tab where a timer would not. Three unanswered beats mean the main station is gone. The answer carries the main station's clock, from which the remote estimates the offset it draws the playhead with. A `gone` sent by the server when a socket closes cleanly is the fast path.
- KTD13. **Where each tool runs on a remote is declared in one table.** `app/frontend/agent/station-routes.ts` maps every tool name to `here`, `main` or `refuse`, and a test fails for a tool with no row. One file keeps the change out of the tool files other branches are editing.
- KTD14. **Plug-in state stays on the main station.** `device.setState` entries are not published and the snapshot is taken without plug-in states, as the browser autosave already does; the digest is computed over the same form on both sides.
- KTD16. **Pairing is decided by `STATION_COMPAT`, a number in `app/frontend/station/compat.ts`.** A test holds a fingerprint of what the number stands for: the list of message kinds, the operation types `live-mix` accepts, the serialized form's version, and what this build writes into a piece (the fields the arrangement puts on a clip and in its `meta`, the held form of a variant, and the keys of each `score.meta` entry it writes, taken from a fixture with every field set). The last matters because the arrangement rewrites a clip's `meta` whole: an older build paired with a newer one would strip the newer one's words from every stroke it touches, on every station alike, where no digest can see it. When the fingerprint changes and the number has not, the test fails and says to raise it. `hello` also carries each side's build so the refusal can name the older station. Divergence the number did not foresee is still caught by the digest (R22), and a remote that cannot apply an entry or load a snapshot stops following and says to reload.
- KTD17. **A remote's own piece is put aside, not left in the shared autosave.** Entering control mode serializes the piece with its unsaved mark and session link into memory and into `sessionStorage`, and leaving restores from there. Two tabs of one browser share the autosave key, so reading it back would return the other tab's piece. While a station is a remote, `useSavedSessions` is frozen whole: its effects return early, its sync does not run, and entering waits for a page-start pull to settle.
- KTD18. **A press has a short life; an edit does not.** A `call` carries the time it was pressed in the main station's clock, and the main station refuses one older than 1.5 seconds and one whose id it has seen. A remote whose socket is not confirmed does not send a call at all and shows the line as down. Operations on the piece are the opposite: kept, sent again and deduplicated (KTD8). So is a call that only lets go (`note_off`, an audition stopped, tape speed back to 1, a ride released): it is queued while the line is down and never refused for being late. When a remote's line is confirmed again it first says what it still holds, and the main station lets go of the rest it held for that remote.
- KTD19. **Taking back the stroke just made is its own message.** Scatter pressed again and a paint drag that is abandoned both undo the step they just made, and on a remote the history is the main station's. `retract` names the remote's own operation; the main station undoes it only if it is still the top step, and otherwise refuses. Scatter itself runs on the main station, which knows the sounds' lengths, with the remote's hand as its argument.
- KTD15. **The connection is identified by its session as well as its user.** A `Session` that is destroyed hangs up exactly its own sockets through `remote_connections`, in a callback that cannot fail the request that destroyed it.

### High-Level Technical Design

Components and the three paths between a remote and the main station:

```mermaid
flowchart LR
  subgraph Remote page
    RUI[Field, focus bar, top bar]
    RARR[Arrangement following]
    FOL[Follower: confirmed + pending]
    RSTAT[Status store]
    RCMD[Commands out]
    RUI --> RARR --> FOL
    RUI --> RCMD
    RSTAT --> RUI
  end
  subgraph Rails
    CH[StationChannel relay]
    SC([in-process pub/sub])
    CH <--> SC
  end
  subgraph Main page
    PUB[Publisher]
    MARR[Arrangement]
    ENG[Audio engine]
    RUN[runTool, caller station]
    MSTAT[Status out]
    PUB <--> MARR --> ENG
    RUN --> MARR
    RUN --> ENG
    ENG --> MSTAT
  end
  FOL -- op --> CH -- op --> PUB
  PUB -- entry, snapshot, refusal --> CH -- entry, snapshot, refusal --> FOL
  RCMD -- call --> CH -- call --> RUN
  RUN -- answer --> CH -- answer --> RCMD
  MSTAT -- status, looks --> CH -- status, looks --> RSTAT
```

An edit made on a remote while another station's edit is in flight:

```mermaid
sequenceDiagram
  participant A as Remote A
  participant M as Main station
  participant B as Remote B
  Note over A: holds seq 40, paints a stroke
  A->>A: apply locally, pending = [a1]
  A->>M: op a1, base 40
  B->>M: op b1, base 40
  M->>M: apply b1 as seq 41
  M-->>A: entry 41 (by B)
  M-->>B: entry 41 (echo of b1)
  Note over A: foreign entry under pending: confirmed = 41, local = confirmed + a1
  M->>M: a1 base 40 is behind: merge beats, apply as seq 42, settle as seq 43
  M-->>A: entry 42 (echo of a1), entry 43
  M-->>B: entry 42, entry 43
  Note over A: echo differs from a1: local = confirmed 43, pending empty
```

The role a station is in:

```mermaid
stateDiagram-v2
  [*] --> Looking: socket subscribed, hello sent
  Looking --> Main: no main station, choice is not Control mode
  Looking --> Offered: main station found, no remembered choice
  Looking --> Remote: main station found, choice is Control mode
  Looking --> Alone: main station found, choice is Play here
  Looking --> AloneUnclaimed: no main station, choice is Control mode
  Looking --> Alone: no socket confirmed within 3 s
  Offered --> Remote: Control mode
  Offered --> Alone: Play here
  Offered --> Main: the main station goes before an answer
  Main --> Offered: an earlier claim arrives late, once
  AloneUnclaimed --> Remote: a main station appears, nothing pressed since opening
  AloneUnclaimed --> Offered: a main station appears, something was pressed
  AloneUnclaimed --> Main: Play here
  Alone --> Main: earlier claims are given up or gone
  Alone --> Remote: Control mode
  Main --> Remote: Control mode, another station plays
  Remote --> Waiting: its main station gone
  Waiting --> Remote: its main station is back, or another after 30 s
  Remote --> SignedOut: socket refused
  Remote --> Alone: Play here
  Waiting --> Alone: Play here
```

Main and Alone both play and both hold a claim; which of them a station is follows from KTD7 and changes without anything happening on the station itself. `AloneUnclaimed` sounds on its own piece and holds no claim. A main station that presses Control mode while no other station plays is refused with a line, since nothing would be left to control. A station whose socket is refused leaves control mode, restores its own piece and shows the signed-out state; in the Mac app the page asks the shell to check the account again.

Messages on the line. The server wraps each in `{ from, sock, at, body }`, where `sock` is the id the page gave the socket it sent on; `n` is the sender's own count for ordered kinds, within its `run`.

| Kind | From, to | Carries | Ordered |
|---|---|---|---|
| `hello` | any, all | station id, run, browser id, name, kind, compatibility number, build, plays, claim time, whether its engine is ready, and which packs and whether the Library it can play | no |
| `here` | any, the one that said hello | the same | no |
| `claim` | a station that plays, all | its claim time, or none to take the server's stamp | no |
| `yield` | a station entering control mode, all | nothing | no |
| `gone` | the server, all | the station whose socket closed, and that socket's id | no |
| `beat` | remote, main | its clock, the epoch and sequence it holds | no |
| `back` | main, that remote | both clocks, epoch, sequence, digest | no |
| `snap` | main, one remote or all | epoch, sequence, the compressed piece and status | yes |
| `entry` | main, all | epoch, sequence, operation, kind, label, and whose op it echoes | yes |
| `need` | remote, main | the epoch and sequence it holds | no |
| `op` | remote, main | `n`, epoch, base sequence, operation, history flag, gesture, label, beats delta | yes |
| `no` | main, that remote | the `n` refused and why | no |
| `call` | remote, main | id, tool name, arguments, the time it was pressed, whether a person or an agent made it | yes |
| `ack` | main, that remote | the id of a call it has accepted | no |
| `held` | remote, main | the notes, audition and rides it still holds, sent when its line is confirmed again | yes |
| `retract` | remote, main | the `n` of its own operation to take back | yes |
| `answer` | main, that remote | id, outcome | no |
| `status` | main, all | one or more named parts, each whole | yes |
| `look` | main, all | a sound's id, kind, length in seconds and waveform buckets | no |

### Assumptions

- No `AudioContext` on a remote is acceptable even though the mixer, the chains and the pickers then need their own read path later, and although two cells of the focus bar (New and a worded Sketch) and Vary are switched off with them; the owner's examples are focus mode on a phone and an iPad. The owner's doc names every switched-off control.
- One person is pressing. Two stations editing the same stroke in the same tenth of a second is handled so that the stations agree, not so that both intentions survive.
- A remote that opens before any main station works on its own piece until one appears, then switches to the main station's piece without asking if nothing was pressed on it, because that browser was told to be a remote.
- Thirty seconds is long enough for a reload, a deploy and a short sleep, and short enough that remotes of a computer that was closed find the other one. It is one constant.
- A person looking at a remote wants a press to happen now or not at all; 1.5 seconds is the line between the two.
- Station names are made from the device and browser ("iPhone", "iPad", "Mac app", "Chrome on Mac") and are not editable in this version. An iPad's Safari reports itself as a Mac and is told apart by its touch points.
- The live server's cable database has its table. The rehearsal checks a broadcast through the real chain before anything depends on it.

### System-Wide Impact

- **Sign-in.** `ApplicationCable::Connection` gains the early-access check the pages already make and a token path. A browser holding a session cookie whose early-access pass no longer holds is refused on `/cable` from now on; today it is admitted.
- **Requests old builds already make.** Signing out, `DELETE /device` and a password change now also write one row to the cable database to hang up that session's sockets. The write is rescued.
- **The cable database.** It goes from unused to one row per relayed message, kept 10 minutes. Polling goes from 10 to 50 reads a second.
- **Deploys.** Every socket closes at each one. Stations reconnect and remotes catch up; nothing is replayed by the server.
- **The piece on a remote's own device.** Autosave and everything in `useSavedSessions` are frozen while it is a remote and resume when it leaves, with the piece, its unsaved mark and its session link restored from where they were put aside (KTD17).
- **Keys and Find.** A key or a Find command that maps to a tool takes that tool's route on a remote, so Mod+S, Mod+N and Mod+O refuse there with the session controls' line and do not act on the main station's piece.
- **Agent tools.** Every existing tool gets a declared place to run on a remote, and `runTool` routes before its audio gate.
- **The page's engine.** For the first time the engine can go away after it has started. Hooks keyed on `started` must follow it down and up again.

### Risks

| Risk | What contains it |
|---|---|
| A deploy does something to an open socket that the page does not recover from | Rehearsed with a deploy under an open connection before merge; the client treats every close the same way |
| The engine going away mid-session leaves a hook holding a dead engine | U7's headless check enters and leaves control mode and measures sound afterwards; if a hook cannot follow, leaving reloads the page |
| A false digest mismatch loops a remote through snapshots | A mismatch straight after a snapshot with nothing applied since turns the check off for that epoch and is counted; the convergence test requires zero |
| Electron does not allow a header on a WebSocket handshake | Proved first in U12 under a virtual display; the IPC relay is the fallback behind the same client |
| Puma is one day given workers, and half of an account's stations stop hearing the other half | `test/integration/cable_one_process_test.rb` fails first and names the remedy: `solid_cable` back in `config/cable.yml` (KTD11 has what that costs) |
| `main` moves under a long branch, most of all `index.tsx` and the tool files | New code lives in `app/frontend/station/`; edits to shared files are small and the routes table is one file (KTD13) |

### Alternative Approaches Considered

- **Yjs with a shared document.** Rejected in KTD1.
- **Commands only, no optimistic edits.** Every press would wait a round trip through the relay before the remote's own screen moved, about 40 to 150 ms. Rejected for dragging and painting; kept for what cannot be predicted locally (KTD5).
- **The piece held and ordered by the Rails app.** The server would have to implement the operation model in Ruby and keep it in step with `live-mix`. Rejected.
- **A remote with a silent engine.** A suspended or muted engine keeps the mixer and chains drawing, but its upgrade and repair amendments can strip devices the remote's build lacks from the main station's piece, and it costs a phone the memory of every decoded sound. Rejected in KTD6.

### Sources

- The choke point and its types: `ScoreDocument.apply`, `onChange`, `LogEntry` and `OperationLog.since` in `live-mix` `src/score/`; pure `apply`, `isOperation`, `coalesceKey` and `serializeScore` are exported.
- The arrangement's own writers and its derived entries: `app/frontend/pages/live/arrangement.ts` (`commit`, `arrangementOps`, `beatsFor`, `settle`, `tidy`, `age`, `amend`).
- The page without an engine: `app/frontend/pages/live/use-audio-start.ts`, the wall-clock `Transport` in `use-clip-transport.ts`, `agent/testing.ts`.
- The tool layer: `app/frontend/agent/run.ts`, `agent/host.ts`, `agent/coverage.ts`, `agent/tools/finding.test.ts` for the pinned searches.
- The server: `app/channels/application_cable/connection.rb`, `config/cable.yml`, `app/controllers/concerns/authentication.rb`, `early_access_gate.rb`, `app/models/session.rb`.
- The shell: `desktop/account.mjs`, `desktop/preload.cjs`, `desktop/main.mjs`.
- Measured by the deploy rehearsal on 2026-10-04: a 101 on `/cable` through kamal-proxy v0.9.2 and Thruster 0.1.23, a signed-in socket held 400 seconds, a signed-out one closed as unauthorized. Not yet measured: a broadcast, a deploy under an open socket, many sockets.

---

## Implementation Units

| Unit | Title | Main files | Depends on |
|---|---|---|---|
| U1 | The relay and who may connect | `app/channels/`, `app/models/session.rb`, `config/cable.yml` | none |
| U2 | The cable client and the line | `app/frontend/station/cable.ts`, `wire.ts` | none |
| U3 | Stations and roles | `app/frontend/station/roster.ts` | U2 |
| U4 | The arrangement as a replica | `app/frontend/pages/live/arrangement.ts` | none |
| U5 | Publishing and following the piece | `app/frontend/station/publisher.ts`, `follower.ts` | U2, U4 |
| U6 | Commands and status | `app/frontend/station/commands.ts`, `status.ts`, `agent/run.ts` | U2, U5 |
| U7 | Entering and leaving control mode | `app/frontend/pages/live/use-station.ts`, `use-audio-start.ts`, `index.tsx` | U3, U5, U6 |
| U8 | Presses on a remote | `app/frontend/pages/live/index.tsx`, `use-clip-transport.ts`, `use-perform.ts` | U7 |
| U9 | Waveforms on a remote | `app/frontend/station/looks.ts` | U7 |
| U10 | The offer, the station cell and the switched-off panes | `app/frontend/pages/live/station-*.tsx` | U7, U11 |
| U11 | Agent tools and routes | `app/frontend/agent/tools/stations.ts`, `agent/station-routes.ts` | U6, U7, U8 |
| U12 | The Mac app's connection | `desktop/main.mjs`, `desktop/preload.cjs`, `config/initializers/` | U1, U2 |
| U13 | Checks with several browsers, and the docs | `docs/stations.md`, shared-folder scripts | U1 to U12 |

### U1. The relay and who may connect

- **Goal:** a signed-in station can subscribe to its account's line, relay a message to all of the account's stations or to one, and is told when one leaves.
- **Requirements:** R1, R23, R24, R25; KTD2, KTD11, KTD15
- **Dependencies:** none
- **Files:** `app/channels/application_cable/connection.rb`, `app/channels/application_cable/channel.rb` (new), `app/channels/station_channel.rb` (new), `app/models/session.rb`, `config/cable.yml`, `test/channels/application_cable/connection_test.rb` (new), `test/channels/station_channel_test.rb` (new), `test/models/session_test.rb`, `test/test_helpers/session_test_helper.rb`
- **Approach:**
  1. The connection finds its `Session` by bearer token first, then by the signed cookie together with the early-access rule of `EarlyAccessGate`; it is identified by user and session and creates no `Session` itself.
  2. `StationChannel` takes a station id and a socket id from the subscribe params, checks their shape, and streams the account's line and that station's own line. The page makes the socket id new for every socket it opens. The stream names come from the server-side user, never from the client.
  3. One client action relays `body` to the account's line or to the station named in `to`, stamped with the sender's station id, its socket id and the server's time in milliseconds. It refuses a payload over 4 MB, which is room for a whole compressed piece in one message, and one that is not an object.
  4. `unsubscribed` relays a `gone` for that station carrying the socket id, so a `gone` about a socket the page has since replaced can be told from one about the socket it is on. The server notices a socket that died without a close frame long after the page opened its next one.
  5. `Session` hangs up its own sockets after it is destroyed; the call is rescued and logged.
  6. `config/cable.yml` takes the production adapter of KTD11, and the connection asks its socket to send at once.
- **Patterns to follow:** the comment voice and private-helper layout of `app/controllers/devices_controller.rb` and `authentication.rb`; test names as full sentences as in `test/controllers/devices_controller_test.rb`.
- **Test scenarios:**
  - A session cookie with early access not required connects and is identified as that session's user.
  - A session cookie whose early-access pass is missing while a password is required is rejected.
  - A device token connects with no cookie and no early-access pass.
  - A token that names no session, and a cookie for a destroyed session, are rejected.
  - Subscribing with a well-formed station id streams the account's line and the station's line; a malformed id is rejected.
  - A relay with no `to` is broadcast on the account's line with `from` set to the sender's station id and `at` set by the server, whatever the client put in those fields.
  - A relay with `to` reaches only that station's line of the same account.
  - A relay over the size cap, and one whose body is not an object, broadcast nothing.
  - Unsubscribing broadcasts `gone` with the station's id and that subscription's socket id.
  - Destroying a session asks Action Cable to disconnect that session's connections and no other's; an error raised there does not propagate.
- **Verification:** the channel and connection tests pass under the repo's Rails test run, and the existing controller tests for sign-in, devices and early access pass unchanged.

### U2. The cable client and the line

- **Goal:** the page can hold a subscription to `StationChannel` over any socket-shaped object, survive drops, and exchange ordered, sized messages with other stations.
- **Requirements:** R1, R19; KTD8, KTD9
- **Dependencies:** none
- **Files:** `app/frontend/station/cable.ts`, `app/frontend/station/wire.ts`, `app/frontend/station/testing.ts`, `app/frontend/station/cable.test.ts`, `app/frontend/station/wire.test.ts`
- **Approach:**
  1. `cable.ts` implements the `actioncable-v1-json` exchange for one subscription: welcome, subscribe, confirm or reject, ping, message, disconnect with and without `reconnect`. It takes a function that opens a socket for a URL, reports `off`, `connecting`, `on` or `refused`, reopens after a close with a short growing delay, and counts a socket stale after 7 seconds without a ping.
  2. A subscription not confirmed within 5 seconds is reported as `none` and not retried until the next reconnect.
  3. `wire.ts` numbers a sender's ordered messages, keyed by station and run, and delivers each sender's in order through a buffer that waits up to 400 ms for a gap and then reports it. A sender whose run changes starts at one again. It does not coalesce and does not split: the follower thins what it sends (U5) and a snapshot is one message.
  4. Snapshots are compressed with `CompressionStream` and sent as base64; where it is missing they go uncompressed.
  5. `testing.ts` is an in-memory line joining any number of wires, with switches to delay, reorder and drop, for every later unit's tests.
- **Patterns to follow:** `app/frontend/agent/bridge.ts` for a reconnecting link with injected transport and a status listeners read.
- **Test scenarios:**
  - After welcome the client subscribes with the station id, and reports `on` only after the confirmation.
  - A `disconnect` with `reconnect: false` and reason `unauthorized` reports `refused` and opens no further socket.
  - A close without a disconnect message reopens, and messages queued meanwhile are sent after the new confirmation.
  - No ping for 7 seconds closes the socket and reopens.
  - No confirmation within 5 seconds reports `none`.
  - Messages 1, 3, 2 from one sender are delivered 1, 2, 3; messages from two senders are not held up by each other.
  - A gap that does not fill in 400 ms is reported once with the sender and the missing number.
  - A sender that starts again at 1 under a new run is delivered from 1, and its earlier run's buffered messages are dropped.
  - A 300 KB payload arrives whole on the other side as one message.
- **Verification:** both test files pass, and the in-memory line can run three stations with reordering on.

### U3. Stations and roles

- **Goal:** every station agrees on who is open, who plays, and which one is the main station, and each knows its own role.
- **Requirements:** R1, R2, R3, R5, R7, R20, R21, R29; KTD7, KTD12, KTD16
- **Dependencies:** U2
- **Files:** `app/frontend/station/roster.ts`, `app/frontend/station/station-storage.ts`, `app/frontend/station/names.ts`, `app/frontend/station/compat.ts`, `app/frontend/station/roster.test.ts`, `app/frontend/station/names.test.ts`, `app/frontend/station/compat.test.ts`
- **Approach:**
  1. `Roster` is a store with `snapshot` and `onChange`. It runs the state machine in the High-Level Technical Design from wire messages and a clock handed in.
  2. On each (re)subscription it sends `hello` and waits 1.5 seconds for `here` answers before deciding from `Looking`.
  3. It keeps the claim time the server stamped on its first claim in `sessionStorage` and repeats it after a reconnect or a reload. A claim it has heard is dropped only after its station has been gone for 30 seconds.
  3a. A remote records the id of the station it attached to and stays with it (R29). A `yield` from that station moves it to the next main station with a notice; otherwise only the 30 seconds do.
  4. Liveness follows KTD12. A `gone` or three unanswered beats remove the main station; 15 seconds of silence remove a remote. The best of the last eight beat round trips gives the clock offset.
  5. A station whose `STATION_COMPAT` differs is listed and never paired with; the roster says which of the two has the older build (KTD16).
  6. The remembered choice is read and stored under `ambient-live.station`, and a browser id under `ambient-live.station-browser`. The roster's `choose` takes whether to remember: not when the main station carries the same browser id, and not for Play here pressed in `Waiting` (R3).
  7. It reopens the line and sends a beat at once on `visibilitychange` to visible and on `online`, and throws away its clock samples when it attaches again.
  8. It tracks whether anything was pressed on this page since it opened, told by the page, for the `AloneUnclaimed` rule in R7.
  9. The station id lives in `sessionStorage` and the `run` id is made new on every load. It keeps the latest socket id heard from each station and ignores a `gone` that names another. A page that says `hello` and gets a `here` from its own station id under another run is a duplicated tab: it takes a new station id, drops the copied claim time and says `hello` again.
- **Patterns to follow:** `app/frontend/pages/live/link-offers.ts` for a pure rules module beside a thin component; `timeline-view.ts` for a storage pair that swallows a blocked storage.
- **Test scenarios:**
  - Covers F1. One station alone becomes main after the wait; a second with no choice is `Offered` and names the first as main.
  - Two stations that open in the same instant: the one with the earlier server stamp is main on both; equal stamps break on id.
  - A station with choice Control mode and no main is `AloneUnclaimed`; when a main appears it becomes `Remote`.
  - A station with choice Play here and a main present is `Alone`; when the main leaves it becomes main with no further message from it.
  - A main that enters control mode sends `yield`, and the next claim becomes main on every station.
  - Three unanswered beats take a remote to `Waiting`; an answer from the same main within 30 seconds takes it back to `Remote`, and an answer from another playing station does not.
  - A `gone` for the main takes remotes to `Waiting` at once.
  - After a reconnect a main repeats its earlier claim time and is still main over a station that claimed during the gap.
  - Covers AE6. Two stations with different builds and the same compatibility number pair. A station with another number is listed with that fact, the one that would be its remote does not attach, and the roster names the older of the two.
  - `compat.test.ts`: the fingerprint of message kinds, operation types, serialized version and what the build writes into a clip and into `score.meta` (from a fixture with every field set) matches the stored one; changing any of them without the number fails with a sentence saying to raise it.
  - Covers F7. A remote attached to main A, with playing station B open: A is `gone` and returns after 5 seconds with its stored claim time, and the remote is attached to A throughout and never to B. A gone for 31 seconds: the remote attaches to B.
  - A main that reloads while an `Alone` station is open is the main station again on both.
  - A `here` from an earlier claim that arrives after the 1.5 second wait takes a fresh main to `Offered` once; a second late `here` does not ask again.
  - `Offered`, and the main goes: the station becomes main without an answer.
  - `AloneUnclaimed` with nothing pressed attaches when a main appears; with something pressed it goes to `Offered`.
  - A main pressing Control mode with no other playing station is refused and stays main.
  - An answer given when the main has the same browser id is not stored; Play here from `Waiting` is not stored; an answer to the offer from another browser is.
  - A page made visible after 60 seconds hidden sends a beat within one tick and discards its earlier offset samples.
  - No subscription confirmed within 3 seconds takes `Looking` to `Alone`, and a confirmation later starts the roster from `hello`.
  - A station's second socket subscribes and says `hello`, then a `gone` arrives naming its first socket: the station stays listed and nothing of its is released.
  - A station back after 5 minutes with a stored claim time claims anew and is `Alone` beside the station that became main meanwhile.
  - A page that hears its own station id answer under another run takes a new id and is listed as a second station.
  - A station in `AloneUnclaimed` says it does not play, and a main station pressing Control mode with only that one open is refused.
  - The offset from beats with round trips of 20, 80 and 30 ms uses the 20 ms sample.
  - Names: an iPhone, an iPad, the Mac app and a desktop browser each get the expected short name from their user agent and shell.
- **Verification:** the roster tests pass on the in-memory line with reordering on and a fake clock.

### U4. The arrangement as a replica

- **Goal:** an `Arrangement` can hold another station's piece without amending it, apply entries from the line, apply another station's edits as that station on the main side, and hand undo to whoever owns the history.
- **Requirements:** R9, R10, R11, R12; KTD3, KTD4
- **Dependencies:** none
- **Files:** `app/frontend/pages/live/arrangement.ts`, `app/frontend/pages/live/arrangement-replica.test.ts` (new)
- **Approach:**
  1. `adopt(score)` loads a piece as it is: the field takes its tempo and length, bookkeeping resets, and none of the constructor's amendments run.
  2. `applyForeign(op)` applies an entry outside history. It sets the field tempo before the document announces a tempo change, as `setTempo` does.
  3. `applyFrom(station, op, how)` is the main side: it applies as author `station:<id>` with history and gesture as the remote had them, marks the strokes it changed as touched so they sit the next pass of age out, and applies KTD4 when `how` says the base was behind.
  4. While following, `undo` and `redo` call a hook instead of the local history, the snapshot's `canUndo` and `canRedo` come from the hook, and `age`, `sourceLoaded`, `soundRenamed` and `settle` do nothing.
  5. A sealed foreign step gets a gesture id of its own, so it never closes or joins a gesture open on the main station.
- **Execution note:** write the two-arrangement tests first; they are the specification for U5.
- **Patterns to follow:** `amend`, `step` and `touch` in the same file.
- **Test scenarios:**
  - `adopt` of a piece that still holds aged-away clips and no seed leaves both as they are; `replace` of the same piece does not.
  - A stroke committed on a following arrangement produces operations that, applied with `applyFrom` on another arrangement holding the same piece, give byte-identical serialized pieces.
  - `applyFrom` with history leaves one undo step authored by that station; undoing it on the main arrangement removes the stroke.
  - Two sealed foreign steps are two undo steps; foreign operations sharing a gesture id are one.
  - A foreign step applied while a local gesture is open does not end the local gesture's hold on its strokes.
  - Covers AE1. Two stale stroke edits on one sound applied in turn leave both strokes, each stroke's own beat, and a level lane derived from both.
  - `applyFrom` of an update to a clip that is not there throws the library's operation error and changes nothing.
  - A foreign tempo change moves the field tempo before listeners run.
  - While following, `undo()` calls the hook once and leaves the local document alone, and `age(1)` changes nothing.
  - A stroke changed through `applyFrom` sits out the next `age(1)` on the main arrangement.
- **Verification:** the new test file passes and `arrangement.test.ts` passes unchanged.

### U5. Publishing and following the piece

- **Goal:** a main station's piece and its changes reach every remote, a remote's edits reach the main station, and all end on the same piece through reordering, drops and reconnects.
- **Requirements:** R9, R10, R12, R19, R22; KTD3, KTD4, KTD8, KTD14
- **Dependencies:** U2, U4
- **Files:** `app/frontend/station/publisher.ts`, `app/frontend/station/follower.ts`, `app/frontend/station/digest.ts`, `app/frontend/station/publisher.test.ts`, `app/frontend/station/follower.test.ts`, `app/frontend/station/convergence.test.ts`
- **Approach:**
  1. The publisher listens to the main arrangement's document. Each `apply`, `undo` or `redo` goes out as an `entry` with its sequence; a `load` starts a new epoch and sends the piece whole to everyone.
  2. It answers `need` from `OperationLog.since` when the epoch matches and the gap is under 500 entries, else with the piece whole. An epoch names the main station's run, so a `beat` or `need` from before a reload of the main station is answered with the piece whole.
  3. It applies each `op` through `applyFrom`, ignores an `n` it has already applied from that station's run, answers `no` when the operation cannot be applied or names another epoch, and tags the entries that result with whose `op` they echo.
  4. The follower holds the confirmed piece and the pending list of KTD3. It tells a history step from an amendment by whether the local history's top entry ends on the new sequence.
  5. After a reconnect or a reported gap it sends `need`, and once caught up sends its pending operations again.
  5a. At most 30 times a second the follower sends what it has not yet sent as one `op`: a flat batch in order, operations of one `coalesceKey` reduced to the last, beats deltas merged, never across a change of gesture or history flag. Its pending list holds exactly the operations it sent, so every one is echoed.
  6. The digest is a 53-bit hash of the piece serialized without plug-in states, computed by the publisher when the sequence has moved since the last beat and by the follower only when it holds exactly that sequence.
- **Technical design:** directional. On an entry the follower does: apply to confirmed; if it echoes my pending head, drop the head, and stop there when it equals what was sent; otherwise, if pending is empty and the entry is not my echo, `applyForeign(entry.op)`; in every remaining case rebuild local as confirmed plus each pending operation that still applies, through one `score.replace`.
- **Patterns to follow:** `withoutPluginStates` in `app/frontend/pages/live/arrangement-storage.ts`.
- **Test scenarios:**
  - A remote that attaches gets the piece whole and its serialized piece equals the main's, plug-in states aside.
  - A stroke painted on the main appears on two remotes; a stroke painted on a remote appears on the main and the other remote.
  - Covers AE2. A pending move of a clip the main no longer has is refused; the remote drops it, and a later pending edit still lands.
  - Covers AE3. Undo on the main after a remote's edit reaches both remotes as an entry; redo asked for by a remote does too.
  - A `device.setState` on the main reaches no remote and does not make the digests differ.
  - A new epoch on the main replaces every remote's piece and empties their pending lists.
  - An echo that differs from what was sent (a stale stroke edit the main repaired) empties the pending list and leaves the remote on the main's piece.
  - Forty marker moves and forty stroke moves made within a second each leave at most thirty `op` messages, every one echoed and the pending list empty afterwards.
  - Two remotes holding an aged-away clip each paint a stroke: both strokes land and the clip is removed once.
  - A main station and a remote each reload under the same station id, and edits land in both directions afterwards.
  - Covers F5. A remote cut off for twenty entries with three pending edits catches up from `need`, sends the three again, and the main applies each once.
  - A remote corrupted on purpose is caught by the next digest and takes the piece whole; a mismatch straight after a snapshot turns the check off and is counted.
  - Convergence: a thousand random operations from a main and two remotes, over a line that delays and reorders, with ageing passes on the main, end in three byte-identical pieces and zero digest mismatches.
- **Verification:** the three test files pass; the convergence test runs with at least three different seeds.

### U6. Commands and status

- **Goal:** a remote can have any tool that is routed to the main station run there and get its answer, and it knows the main station's transport, undo state, audio status, perform state, chords step and session.
- **Requirements:** R11, R14, R27, R28, R30; KTD5, KTD18, KTD19
- **Dependencies:** U2, U5
- **Files:** `app/frontend/station/commands.ts`, `app/frontend/station/status.ts`, `app/frontend/agent/tool.ts`, `app/frontend/agent/run.ts`, `app/frontend/station/commands.test.ts`, `app/frontend/station/status.test.ts`
- **Approach:**
  1. `ToolCaller` gains `station`, and the activity a call leaves names the station it came from in the field the bridge uses for an agent's name.
  2. The main side runs each `call` in the order the sender numbered them: it sends `ack` as soon as it accepts one and `answer` with the `ToolOutcome` when the tool ends. Before running, it asks a check handed to it whether that tool may run for a station, and refuses without running when the check says no (U11 hands it the routes table). A call for a station that has left is not answered, and one that is late or seen before is refused, a call that only lets go excepted (KTD18). A `held` from a remote releases what the main still holds for it beyond that list. `retract` shares the numbering with `op` and `call`, so it is handled after the operation it names (KTD19); the publisher keeps which station and operation made the top undo step.
  3. The remote side returns a promise per call that ends in a refusal sentence naming the main station when no `ack` comes within 8 seconds, or at once when there is no main station; after the `ack` it waits for the `answer` under the tool's own time limit.
  4. The main side's status is a set of named parts, each sent whole when it changes and all sent with a snapshot. The transport part carries state, elapsed seconds, pass, rate, loop and the main station's clock at that moment, and is sent again every 2 seconds while playing.
  5. The remote side is a store per part outside React.
- **Patterns to follow:** `app/frontend/player/protocol.ts` for a call, answer and event envelope with times placed against the sender's clock; `value-store.ts` for the stores.
- **Test scenarios:**
  - A call for `set_transport` from a remote runs on the main host and the remote's promise resolves with the tool's own result.
  - A tool the main refuses returns its refusal sentence unchanged.
  - Two calls sent in order run in order when the line delivers them reversed.
  - A call with no main station, and one never answered, each resolve with a sentence naming what happened.
  - The activity listeners on the main see an agent's call with caller `station` and the remote's name; a person's call is not announced.
  - A call the check refuses is answered with a refusal and runs nothing on the main host.
  - A tool that runs for 12 seconds on the main is acknowledged at once and its answer reaches the remote's promise.
  - A `note_off` that arrives 5 seconds after it was pressed is run; a `note_on` that old is refused.
  - A transport part sent at main time T with elapsed 4 s and rate 1 reads as 4.5 s on a remote whose corrected clock says T plus 500 ms; paused, it reads 4 s whatever the clock says.
  - Undo state, audio status and the session part reach a remote that attached after they last changed.
- **Verification:** both test files pass with two test hosts from `app/frontend/agent/testing.ts` joined by the in-memory line.

### U7. Entering and leaving control mode

- **Goal:** a page can become a remote and stop being one without a reload, losing nothing of its own.
- **Requirements:** R4, R6, R13, R20, R24; KTD6, KTD17
- **Dependencies:** U3, U5, U6
- **Files:** `app/frontend/station/station.ts`, `app/frontend/pages/live/use-station.ts`, `app/frontend/pages/live/use-audio-start.ts`, `app/frontend/pages/live/use-arrangement.ts`, `app/frontend/pages/live/use-saved-sessions.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/station/station.test.ts`, `app/frontend/test/use-audio-start.test.tsx`
- **Approach:**
  1. `Station` owns the cable, wire, roster, publisher or follower, commands and status for a page, and exposes one snapshot. It exists only where the page has an account server and someone is signed in, chosen where the page chooses its session server; the Rails page and the Mac app each hand it a way to open the socket.
  2. Entering starts only when the first snapshot is whole in hand: until then the page stays as it is, on its own piece with autosave running, and a note says the piece is being taken from the named main station. If the main station goes before the snapshot is whole, nothing has been put aside and the roster's own transitions apply. Then, in one turn: wait for a page-start pull in `useSavedSessions` to settle; flush the autosave only if the piece is dirty; put the piece aside with its `editMark` state and session link, in memory and in `sessionStorage` under `ambient-live.station.own` (KTD17); freeze autosave and `useSavedSessions`; stop the transport and everything `swapArrangement` stops and resets; close the engine; then `adopt` the main station's piece. Every later `adopt` (a snapshot after a reload of the main station) clears the same per-piece state `swapArrangement` clears.
  3. `useAudioStart` takes a switch. Off closes the engine and context and reports a fifth status, `remote`; on runs the existing start. A browser whose remembered choice is Control mode waits for the roster's first decision before starting an engine it would close.
  4. Leaving: detach, bring the piece put aside back through `swapArrangement`, restore its marks the way opening the page does so the session link's `edited` flag is what it was, clear `ambient-live.station.own`, unfreeze autosave and `useSavedSessions`, switch the engine on. A page that loads with `ambient-live.station.own` present and does not enter control mode restores from it first.
  4a. A socket the server refuses takes a remote out of control mode by the same path and shows the signed-out state; in the Mac app the page asks the shell to check the account again.
  5. A remote in `Waiting` keeps the adopted piece on the field and accepts no edits.
- **Execution note:** prove the engine going away and coming back in a headless browser before building U8 on it. `index.tsx` has about thirty uses of `started` and closes the engine only when the page unmounts. If a hook cannot follow the engine down or up, the fallback is a reload in both directions: entering stores the choice for this page and reloads, so the page never starts an engine (step 3's wait), and leaving reloads into its own piece. Say in the pull request which was built.
- **Patterns to follow:** `swapArrangement` in `index.tsx`; `desktopSessionServer` in `session-account.ts` for one interface with a Rails and a shell implementation and null.
- **Test scenarios:**
  - Covers AE4. A piece linked to a saved session and marked edited: entering then leaving returns it byte for byte, the link still says edited, and a sync that runs afterwards pushes and does not pull the account's copy over it.
  - Entering while the page-start pull is in flight waits for it, and the pulled piece is what is put aside.
  - A stroke painted between the press on Control mode and the snapshot arriving is in the piece that comes back on leaving.
  - Covers AE9. Two stations sharing one storage: the second enters, the first writes its autosave, the second leaves and gets its own piece.
  - A remote reloaded and then switched to Play here restores the piece from `sessionStorage`.
  - An `adopt` of a new snapshot while a stroke is selected and a proposal is open clears both.
  - Covers AE7. A refused socket on a remote restores its own piece and reports signed out.
  - While a remote, changes to the arrangement write nothing to `ambient-live.arrangement`, and a window focus runs no account sync.
  - The audio switch turned off after `live` closes the context and reports `remote`; turned on, it reports `live` again with a new engine.
  - With choice Control mode stored, no context is opened before the roster decides; when the roster decides `AloneUnclaimed`, the engine starts.
  - A remote taken to `Waiting` refuses a commit and keeps the piece.
  - Signing out while a remote leaves control mode first, so the device's own piece is what remains.
- **Verification:** in headless Chromium against the Rails app, a second context enters control mode, `window.ambientLive.state()` reports no engine, the first context's piece is on its field, and after leaving the second context plays its own piece with a peak above zero.

### U8. Presses on a remote

- **Goal:** what R14 names, pressed on a remote, happens on the main station, and the remote shows the main station's state.
- **Requirements:** R11, R14, R15, R16, R30; KTD5, KTD18, KTD19
- **Dependencies:** U7
- **Files:** `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/use-clip-transport.ts`, `app/frontend/pages/live/use-perform.ts`, `app/frontend/pages/live/perform.ts`, `app/frontend/pages/live/use-chords.ts`, `app/frontend/pages/live/sample-browser.tsx`, `app/frontend/pages/live/remote-sounds.ts` (new), `app/frontend/pages/live/remote-sounds.test.ts` (new), `app/frontend/test/clip-transport.test.tsx`
- **Approach:**
  1. The page's handlers for transport, seek, pass, tape speed, tempo, auditions, chords playing and the perform moves each send their tool's call when the station is a remote, and otherwise do what they do today.
  2. The arrangement's undo hook sends `undo` and `redo`; its `canUndo` and `canRedo` read the status store.
  3. The note router's sink on a remote sends `note_on` and `note_off`; the main station releases a remote's held notes when it drops that remote.
  4. `useClipTransport` gains a third clock: on a remote the wall-clock transport is set from each transport part and its playhead runs on the corrected clock.
  5. The perform rig on a remote shows the mirrored snapshot and clock and sends its moves; the set itself is in the piece and edits to it are ordinary edits.
  6. `remote-sounds.ts` says which of the page's sounds a remote may paint (R16) from the piece and from what the main station's `hello` says it can play; the browser, the hand's deal, the brush and Find read it, and a hand slot holding a sound that is not offered is dealt again. A made sound, a take or a local file that is in the piece shares its number with a different sound in this browser, so on a remote the Made, Local and Takes tabs, the hand's deal and Find list the piece's own sounds of those kinds, built from the piece's sources (name and colour) and the `look` (kind, length, waveform), never from this device's lists. A tab with none says that no such sound is in the piece, and the Made tab's Make row, upload and the folder opener are switched off with the R18 line. A new stroke is laid without a variant whatever Vary is set to.
  6a. Scatter on a remote sends the tool's call with the remote's hand; Scatter pressed again, and a paint drag taken back, send `retract` where they call `undoSince` or `undo` today (KTD19).
  6b. A call is not sent while the socket is unconfirmed, a call that only lets go excepted, which is queued; the line-down note of U10 is showing, and the press says so in passing. The main station drops a call older than 1.5 seconds or with an id it has seen (KTD18), acknowledges the rest at once, and lets the tool keep its own time limit.
  6c. When the main station drops a remote it releases that remote's notes, stops its audition, sets tape speed back to 1 if that remote set it, and releases its perform rides (R20). A remote whose line is confirmed again sends `held` first (KTD18).
  7. A tempo change arriving as an entry rescales the remote's playhead as `changeTempo` does locally.
- **Patterns to follow:** `adoptEngine` in `use-clip-transport.ts` for carrying a timeline from one clock to another.
- **Test scenarios:**
  - On a remote, Play sends `set_transport` and starts nothing locally; when the transport part arrives the playhead runs from the main station's position.
  - Covers AE5. With the main's audio status `held`, the remote shows the waiting line and its playhead stays where the status puts it.
  - A seek on a remote moves the playhead when the status comes back, not before, and a second seek sent meanwhile wins.
  - Undo on a remote sends one `undo` call and changes nothing locally until the entry arrives.
  - A key held on a remote sends `note_on`, and `note_off` on release; a remote that is dropped has its notes released on the main.
  - A scene pressed on a remote sends `go_to_scene`, and the strip shows the scene as queued then in play from the mirrored snapshot.
  - `remote-sounds`: factory, pack and Library ids the main can play are offered; made, take, local and variant ids are offered only when the piece already has them.
  - Both stations hold a different made sound under the same id and the main's is in the piece: the remote's Made tab lists the piece's sound with its name and waveform, not this device's.
  - A stroke laid on a remote with Vary above 0 stored carries no variant.
  - A key released while the socket is down is released on the main station when the socket reopens, and a key the remote no longer holds after a reconnect is released by `held`.
  - A hand holding a made sound is dealt a factory sound of the same kind on entering control mode, and gets its own hand back on leaving.
  - Scatter on a remote lands as one undo step on the main station and starts its transport; Scatter again takes that step back and lands a new one, and when another station edited in between the first scatter stays and the remote is told.
  - A paint drag begun and taken back on a remote leaves the main station's history as it was.
  - Covers AE8. A call pressed with the socket down is not sent; a call that reaches the main station 2 seconds after it was pressed is refused; the same id twice runs once.
  - A main station whose `hello` lists no Library: the remote offers no Library sound that is not already in the piece.
  - A remote that set tape speed to 0.5 and is dropped: the main station's tape speed is 1.
- **Verification:** in headless Chromium with a main and two remotes, each press in R14 made through the remote's own controls changes `window.ambientLive.state()` on the main, and the remotes' playheads stay within 60 ms of the main's.

### U9. Waveforms on a remote

- **Goal:** strokes on a remote draw as they do on the main station.
- **Requirements:** R17
- **Dependencies:** U7
- **Files:** `app/frontend/station/looks.ts`, `app/frontend/station/looks.test.ts`, `app/frontend/pages/live/index.tsx`
- **Approach:** the main station sends a `look` for each sound in the piece when a remote attaches and when a sound finishes decoding: the id, the kind and the existing `SoundLook` buckets as base64 bytes. A remote puts them where the page keeps decoded sounds' pictures.
- **Patterns to follow:** `app/frontend/audio/sound-look.ts`.
- **Test scenarios:**
  - A look encoded and decoded gives the same buckets to within one step of 255.
  - A remote that attaches gets one look per sound in the piece that the main has decoded, and one more when a sound decodes later.
  - A look for a sound the piece no longer has is ignored.
- **Verification:** in the headless check a remote's stroke has a drawn waveform.

### U10. The offer, the station cell and the switched-off panes

- **Goal:** a person can see the stations, answer the offer, switch, and understand what a remote does not do.
- **Requirements:** R3, R7, R8, R16, R18, R20, R21, R30
- **Dependencies:** U7, U11
- **Files:** `app/frontend/pages/live/station-offer.tsx`, `app/frontend/pages/live/station-cell.tsx`, `app/frontend/pages/live/station-words.ts`, `app/frontend/pages/live/shell-cells.tsx`, `app/frontend/pages/live/focus-strip.tsx`, `app/frontend/pages/live/palette.ts`, `app/frontend/pages/live/use-palette-commands.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/mixer.tsx`, `app/frontend/pages/live/session-controls.tsx`, `app/frontend/test/station-ui.test.tsx`, `app/frontend/pages/live/station-words.test.ts`, `docs/small-screens.md`
- **Approach:**
  1. The offer is a note with two buttons, shown over the field in focus mode and in the top bar otherwise, while the roster is `Offered`. It names the main station. Under a coarse pointer its two cells are 40px tall and at least 64px wide, as `.al-stage__tab` is in the same notes row: a wrong press here is remembered.
  2. The station cell is a `HeaderPanel` in the top bar, present when more than one station is open or this one is not playing. Its panel lists the stations with their roles and holds the switch. In focus mode a mark on the field's corner, at least 40px each way under a coarse pointer, opens the same panel; the focus bar gains no cell.
  2a. A lasting station condition is a `role="status"` note among `topBarNotes` in `index.tsx`, which reaches the top bar, the one-row bar on a small screen and both focus bars. It shows for as long as it holds: main station gone, line down (on a main station too), no main station open on a browser remembered as a remote, the main station waiting for a click, the piece being taken, and the older-build line. A passing line (a press, a key or a take-back refused, a press made with the line down, a remote now following another station, a main station refused Control mode) is the same note for a few seconds. In focus mode a switched-off New and worded Sketch still take a press and say their line through the bar's `say`, since the info view is put away there.
  3. `station-words.ts` holds every sentence a person reads: the waiting line, the line naming the older station, the no-main-station line, the line-down line, the notice that a remote now follows another station, a line for each audio status of the main station, and the line for each switched-off pane and control, among them New and a worded Sketch in the focus bar. A refusal from a routed tool is shown to a person in these words, not in the sentence written for an agent.
  3a. The panel shows the line's own state on every station; with one station playing alone and its line down, the note of step 2a is where it says so.
  4. The audio status dot reads `remote` as "Silent here, heard on" and the main station's name.
  5. The switched-off panes show their line where they show "switched off" before audio today. Vary is among them. The session's name cell shows the main station's session name and unsaved dot from the status store, switched off with the session controls' line.
  6. Find gains commands for Control mode and Play here. There is no key: Live has none for this.
  7. Every new control has its info-view entry.
- **Patterns to follow:** `link-offer-note.tsx` for a note that offers one thing; the "newer" panel in `session-controls.tsx` for a choice of two; `OutsideAgentRows` in `settings-menu.tsx` for status and info text per state.
- **Test scenarios:**
  - `Offered` shows the offer naming the main station; Control mode and Play here each call the station once and the offer goes.
  - The cell is absent with one station playing alone, and present with two.
  - The panel on a remote lists the main first, marks this station, and offers Play here; on the main it lists the remotes.
  - `Waiting` shows the main-station-gone line and still offers Play here.
  - A station with another compatibility number shows the line naming the older station and no Control mode button; one with another build and the same number shows the build and the button.
  - On a remote, New and a worded Sketch in the focus bar are switched off with their line, and Mod+S, Mod+N and Mod+O show the session controls' line and change nothing.
  - The main station with its socket down shows the line-down note.
  - Each lasting line shows in focus mode with the panel shut, and goes when its condition does.
  - On a remote the session's name cell shows the main station's session name.
  - `station-words` has a line for every audio status and every refusal reason the routes table can give.
  - In focus mode the offer and the corner mark are inside the field's pane and the bar has the cells it had.
  - `undescribedControls` is empty with the offer open, the panel open, and a switched-off mixer.
  - Find for "control mode" and "play here" each list the command first, and the pinned palette searches are unchanged.
- **Verification:** the component tests pass; the focus-mode headless check in the shared folder passes with the same count as before.

### U11. Agent tools and routes

- **Goal:** an agent has the stations as tools and state, and every tool does the right thing on a remote.
- **Requirements:** R26, R27, R28; KTD13
- **Dependencies:** U6, U7, U8
- **Files:** `app/frontend/agent/tools/stations.ts`, `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tools/shared.ts`, `app/frontend/agent/tools/session.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/agent/run.ts`, `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`, `app/frontend/agent/coverage.ts`, `docs/agent-native.md`, `app/frontend/agent/tools/stations.test.ts`, `app/frontend/agent/station-routes.test.ts`
- **Approach:**
  1. `get_stations` ("Read the stations") and `set_station` ("Control mode or play here", `mode`: `control` or `alone`) in area `session`. With no arguments `set_station` reports. They refuse with the sentences the session tools use for no server and signed out; that helper moves to `shared.ts`.
  2. `AgentPageState` gains `station`: this station's role and name, the main station's name, where sound is heard, how many are open, and whether an offer stands. `get_state` gains one hint per situation and, on a remote, drops the two hints that say to start audio.
  3. On a remote, the fields of the state that describe sound, transport, history and the session are the main station's, read from the status stores.
  4. `runTool` consults the routes table before the audio gate: `here` runs as today, `main` goes through U6's commands, `refuse` answers the tool's line from the table. New, open, save, the session's files, export, uploads, recording and live input are `refuse` in this version. A `here` tool that takes a sound obeys `remote-sounds`. The undo steps `runTool` reports on a remote come from the main station's answer. The table also has a row for each keymap action and Find command that has no tool of its own.
  4c. The main side of U6 is handed the same table as its check: only a tool routed `main` runs from a `call`, and one routed `here` or `refuse`, or one with no row, is refused. The refuse rows then hold whoever sends, an older build's table or a script in a signed-in page included.
  4a. `set_station` is consequential on a main station with remotes attached, as the tools that replace the piece are. A turn in flight when the piece is replaced by entering or leaving gets one refusal that says so. Fields of `get_state` that are not mirrored are left out on a remote and one hint says which.
  4b. A call from a remote carries whether a person or an agent made it; only an agent's is announced to `onToolActivity` on the main station (R28). `note_on` and `note_off` from a station skip the wait for packs.
  5. `host.settle()` on a remote also waits for the follower's pending list to empty, up to 3 seconds.
  6. Six rows in `agent/coverage.ts` under "Session and layout", then the docs are regenerated.
- **Patterns to follow:** `set_link` in `agent/tools/transport.ts` for a tool that reports with no arguments and refuses where the feature is absent; `agent/coverage.test.ts` for a test that fails on an undeclared tool.
- **Test scenarios:**
  - Every tool in `AGENT_TOOLS` has a route, and the table names no tool that does not exist.
  - On a remote test host, none of the tools marked `needsAudio` answers with the audio-off sentence.
  - `add_strokes` on a remote runs here, and after it returns the main host's piece has the strokes.
  - `set_transport` on a remote returns the main host's answer; `get_mix` returns the main's reading.
  - A tool routed `refuse` answers a sentence that names the main station; `save_session`, `new_session`, `export_audio` and `start_recording`, or the names those tools have, are among them.
  - Every keymap action and every Find command resolves to a route.
  - A `call` put on the line by hand for a tool routed `refuse` (recording, save, open) is refused by the main host and changes nothing there, and so is one for a tool routed `here`.
  - A person's call from a remote does not appear in the main host's tool activity; an agent's does, with the station's name.
  - `add_strokes` on a remote with a made sound that is not in the piece refuses with the sentence from `remote-sounds`.
  - `set_station` on a main with a remote attached asks for confirmation as the consequential tools do.
  - `get_state` on a remote has `station.mode` of `control`, names the main station, mentions `start_audio` in no hint, and reports the main's `unsavedChanges`.
  - `set_station` with `control` when no main station is open refuses in a sentence; with `alone` on a remote it leaves control mode.
  - The searches "control mode", "main station" and "stations" find the new tools first, and every pinned search in `finding.test.ts`, `perform.test.ts` and `command-palette.test.tsx` is unchanged.
  - The every-tool walk run against a remote host, and against a remote whose main has gone, returns a sentence for every tool within the time limit.
- **Verification:** `npm test` passes including the coverage test with regenerated docs; the summary line reads 246 actions, 237 by an agent, 155 tools, 9 person-only, or the counts `main` has moved to plus this change.

### U12. The Mac app's connection

- **Goal:** the Mac app is a station, with its token still out of the page's reach.
- **Requirements:** R1, R23, R25; KTD10
- **Dependencies:** U1, U2
- **Files:** `desktop/main.mjs`, `desktop/account.mjs`, `desktop/preload.cjs`, `config/initializers/action_cable.rb` (new), `app/frontend/pages/live/session-account.ts`, `desktop/test/account.test.mjs`, `desktop/test/main.test.mjs`, `desktop/test/desktop.test.mjs`, `desktop/README.md`
- **Approach:**
  1. The account object in the preload gains one call that answers the cable's address for the account server, or null when there is no server or nobody is signed in.
  2. The shell registers one `onBeforeSendHeaders` listener for exactly that address, adding the bearer header only when the request comes from the app's own frame.
  3. The server allows the origin `app://ambient-live` beside the same-origin rule, in every environment.
  4. An older server that never confirms the subscription leaves the app quiet (U2).
- **Execution note:** first prove, in Electron under a virtual display against a local Rails server, that the handshake carries the header and is admitted. If it is not, build the shell-held socket relayed over IPC behind the same socket-opening function, and record which was built in the pull request.
- **Patterns to follow:** `ALLOWED` and `#bearer` in `desktop/account.mjs`; `fromApp` in `desktop/main.mjs`; the node tests with a stand-in server in `desktop/test/account.test.mjs`.
- **Test scenarios:**
  - The cable address is null with no server, null signed out, and `wss://` for an `https://` server when signed in.
  - The header function adds the token for the cable address from the app's frame, and nothing for another address, another frame, or when signed out.
  - A handshake from origin `app://ambient-live` with a good token is admitted; with no token it is closed as unauthorized.
  - In Electron under a virtual display, the page's station reports `on` against a local server, and no script in the page can read the token.
- **Verification:** `node --test` in `desktop/` passes, the Electron test passes under `xvfb-run`, and a browser context and the Electron app signed in to one local account see each other as stations.

### U13. Checks with several browsers, and the docs

- **Goal:** the feature is measured as a person would meet it, the rehearsal has a check to run, and the next reader knows where the code is and what was never tried.
- **Requirements:** every Success Criterion; R19, R25
- **Dependencies:** U1 to U12
- **Files:** `docs/stations.md` (new), `docs/cloud-sync.md`, `docs/agent-native.md`, `docs/shortcuts.md`, `README.md`, `DEPLOYING.md`, `desktop/README.md`
- **Approach:**
  1. A headless check, kept with the project's other check scripts in the shared folder under `stations/`, opens a main and two remotes on one account against a local server and drives them through `window.ambientLive.call` and through the remotes' own controls. It prints `ok` or `FAIL` per check and the measured latencies. It measures the offer's cells and the corner mark at a phone size. The production-mode run is served over TLS on localhost (Puma's `ssl://` bind with a throwaway certificate, the browsers told to accept it), because production assumes SSL and Action Cable's same-origin test would refuse a plain-HTTP origin; `allowed_request_origins` and request forgery protection are not changed for the check. It also runs: a remote context frozen mid-drag and resumed (F8); the main reloaded with a second playing station open (F7); two tabs of one browser context (AE9); and two builds with different engine commits and one compatibility number (AE6).
  2. A second script in the same folder is written for the rehearsal: two browsers on the rehearsed origin, one relaying to the other through the real chain, timing the round trip, sending one message the size of a large piece, holding through a deploy and reporting how long each took to be in step again. Whether anything in the chain cuts a socket at an hour (Thruster's write timeout is set to 3600 seconds) is measured there by holding one longer, or listed in the pull request as not tried; the client treats that close as any other.
  3. `docs/stations.md` has the vocabulary, the message table, "Where the code is" and "What has been checked, and what has not".
- **Test expectation:** none in the repo's test run; this unit is measurement and prose. Its checks are listed under Verification Contract.
- **Verification:** the headless check passes against the app in development and in production mode, and its printed numbers meet the Success Criteria or the pull request says which did not.

---

## Verification Contract

| What | How | Applies to |
|---|---|---|
| Types | `npm run check` | every frontend unit |
| Frontend tests | `npx vitest run`, and after U11 `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` once, then a plain run | U2 to U11 |
| Rails tests | `bin/rails db:test:prepare test` on Ruby 3.3.6 | U1, U12 |
| Ruby style and security | `bin/rubocop`, `bin/brakeman --exit-on-warn --exit-on-error` | U1, U12 |
| Shell tests | `node --test` in `desktop/`, and the Electron test under `xvfb-run` | U12 |
| Builds | `npm run build` and `npm run standalone`; the static build opens no socket | all |
| Three browsers | the headless check of U13 against a local server, in development and in production mode over TLS on localhost | U7 to U13 |
| Older checks | the focus-mode and saved-session headless checks in the shared folder, with their counts unchanged | U7, U8, U10 |
| Rehearsal | the head named in the thread is run by the deploy rehearsal as an upgrade from the live build and back, with U13's second script | before merge |

GitHub Actions is not starting jobs on this repository, so every row is run locally and its result is written in the pull request.

## Definition of Done

- Every requirement R1 to R30 is met or is listed in the pull request as not met, with the reason.
- Every row of the Verification Contract has been run on the head that is named for rehearsal, and the Success Criteria numbers are in the pull request.
- The pull request says what an older build in a tab and the Mac app in Applications do against the new server, what the new build stores, and what was never tried on a real phone, iPad or Mac.
- The pull request stays a draft and unmerged until the rehearsal has reported on its named head; a head that changes afterwards is named again.
- No code from an approach that was tried and dropped remains in the diff, including whichever of KTD10's two routes was not built.
- `docs/stations.md` exists and the coverage docs are regenerated.

## After this: sharing a piece with other users

Asked for while this plan was being built: that the work done here leaves room for a piece shared between users, with several people in it at once, that the research for it is done now, and that sharing with another user is then built. The research was done read-only against the code as it stood after U1, U2 and U4 (nothing fetched from the web; what is said of Yjs is from knowledge, since it is not installed). The full notes are in the project's shared files as `ambient-live/stations/sharing-research.md`. This section is what they come to.

### What this pull request must leave room for

Judged by a strict test: stored data, a format a shipped build goes on speaking, or a security boundary. Everything built here passes as it is, and three things are held to on purpose:

- **The account's line never carries another account.** Which station plays is worked out by the stations themselves from messages any of them can send, and a remembered remote attaches without a question. A guest on that line could say it is the main station. Several people in one piece get a line of their own (a second channel that checks who may join and stamps the sender's account). `docs/stations.md` says so, and `test/channels/station_channel_test.rb` holds it.
- **"Following" and "no engine" stay two switches.** The arrangement follows another (`Arrangement.follow`); whether the page builds an engine is decided where the engine is started. A collaborator at their own computer follows and sounds.
- **The page ignores what it does not know on the line**: an envelope field it has no name for, a message kind it has not got. The server is redeployed while older pages and an older Mac app stay open, and it has no compatibility number with them.

Two corrections came out of the research and are made in this pull request: an edit made on a remote says whether a person or an agent made it (it was applied as a person's either way), and the digest two stations compare is taken from a form that does not depend on a device's language (the library orders clips that start together by the locale's collation).

### What is there today

- One account. No sign-up, invitation, password reset, mail, or name other than the email address. A second user can only be made from the server's console.
- A piece is one row with one owner, saved whole and counted, with a refusal on a stale save and nothing merged.
- A piece's audio belongs to the account that uploaded it and is deleted an hour after no piece of that same account names it.
- A Library file's address is public and permanent, and it is written into the piece.
- The Mac app can ask the server only for a fixed list of paths; a new path needs a new build.

### Three levels, smallest first

1. **A copy.** The other person gets a piece of their own; later changes do not travel. It exists by hand today as a session file. In the app it is a new row that attaches the same stored audio, and every build already understands it.
2. **One piece two accounts may both open and save, one at a time.** A members table, an invitation, a name for a user, and wider rules for opening, saving and fetching audio. The trap is audio: a collaborator's recording must live in the owner's account, or it is refused at the save and deleted an hour later. Shared pieces are listed apart from one's own, so an older build never offers Delete on one. A share that ends answers "not allowed", never "not found" (on "not found" the page quietly saves a private copy).
3. **Several people in the piece at once.** A line per piece, an order for edits, an engine on a copy that follows, sound numbers that mean the same for everyone (they are counted per browser today and written into the piece), and audio that reaches the others while the piece is open.

### How several people would edit at once

| | One person's copy orders (a host) | The server orders | Yjs |
|---|---|---|---|
| Work after control mode | Least: it is control mode with other accounts | Middle: every copy becomes what a remote is now | Most: the piece's derived parts, device chains, counted ids and the undo history all map badly |
| Someone closes their laptop | If it was the host, everyone stops | Nothing | Nothing |
| Opening the piece while the other is away | A copy of the last save | The live piece | The live piece |
| Undo | The last step, whoever made it | One's own steps, if built | One's own steps |
| Editing with no network, then meeting | One version wins | One version wins | Merged |
| On this server | Nothing new | A table written at editing rate; no Node needed | Works only as a relay of opaque updates; the server cannot check or merge them without Node |

Recommended: **the server orders the changes.** The channel numbers each edit for its piece, stores it as sent and passes it on; it never applies one. Every copy holds a confirmed piece and its own unanswered edits and is rebuilt when a foreign edit lands under them, which is what a remote does in this pull request (`rebuild`, and the repairs of KTD4, which are pure functions and run the same everywhere). The piece's stored form stays what it is, so older builds keep opening it. Yjs earns its place only if people edit apart for long stretches and expect a merge; nothing else it gives is missing from the other two, and it would replace the operation log, the undo history and the arbiter between person and agent that the app is built on.

What that later step still has to solve, whichever mechanism: an engine that never amends a piece it follows (today the engine writes repairs into the piece when it is built, and a following copy would hand those to everyone), the sound numbers, ageing with more than one transport, and one's own undo.

### What is built next, and what waits

The next pull request, on top of this one, is levels 1 and 2: another person can have an account by an invitation link the owner makes, a piece can be shared with them, both can open and save it one at a time, and its audio stays with the owner. Level 3 is designed above and waits for a decision to build it. Before the first invitation goes out, the owner should know what a second account can cost a small shared server: disk has no allowance per account, an account without a key of its own spends the server's, and a shared piece hands the other person the Library addresses in it.
