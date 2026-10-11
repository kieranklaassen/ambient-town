# Tempo and Ableton Link

The field has a tempo, and in the desktop app it can share that tempo, the
bar and its master output with Ableton Live and every other Link program on
the network, and take the audio another Link program sends in as its live
input.

None of it has been tried with Ableton Live, on two machines, or by ear. It
is checked against a second Link peer that is Ableton's own library and
nothing else, on one machine (see "What has been checked" at the end). The
first thing to do with a real Live is switch Link on in both and say what is
off.

## The tempo

The field has a tempo: 40 to 240 beats a minute, 120 until it is changed. It
has no control on the page. It is set in Find (**Mod+K**): type `tempo 96`,
`96 bpm` or `bpm 96` and press Enter; `tempo` alone says what it is now and
how to set it, and a number out of range says the range. The agent sets it
too (`set_tempo`). **Link** in the transport, under In time with, says what the tempo is,
when it is pointed at and in the info view.

Underneath, the field is whole bars of four beats at any tempo, sixteen of
them until the piece is made longer or shorter (Length, above the ruler,
typed in seconds). The page does not show them: the ruler counts time at
round seconds, and the field has one faint line under each of its labels.
Strokes and the chords still snap to the beat. What changes with the tempo is
how long the piece is in seconds: 32 seconds at 120, 64 at 60.

A stroke belongs to its beat. Change the tempo and every stroke starts on the
bar and beat it was painted on, at a different second, and its sound plays at
the speed and pitch it always had, as an unwarped clip does in Live. So at a
faster tempo strokes move closer together and overlap more; nothing is
stretched. While it plays, the playhead stays on its beat and what is
sounding goes on sounding. The timeline's markers keep their bar and beat
the same way.

The tempo is saved with the arrangement and with a saved session, and an
opened session brings its own. A tempo set here, in Find, by the agent or on
a controller, is an undo step: undo puts the tempo back, and with it the loop
and every stroke and marker where they were, while the playhead stays on its
beat as it does when a tempo is set. Each tempo typed in Find or set by the
agent is a step of its own. A controller's run is one step: an encoder's
clicks within half a second of each other, and the taps of a tapped tempo,
so either is taken back in one go. A tempo set while a stroke is dragged or
a figure typed is still a step of its own, with what the drag goes on to do
as another after it. A tempo that comes from a Link session is not a step
(below). Arrangements saved
before there was a tempo open at 120, exactly as they were.

In the top bar **Link** sits after the pass count. Where the window is too
narrow for the bar's cells in one row, the right half of the bar goes onto a
second row; nothing gives up its place.

For the agent: `set_tempo`, and every state says `bpm`, `loopLengthSec` and
`snapSec` as they are now.

## Ableton Link

Link is the protocol Live, most iOS music apps and many others use to play in
time over a local network with no master and no cables: one tempo for all,
and the same place in the bar.

**Where it works.** In the desktop app only (`npm run desktop`). Link talks
over the local network in a way a web page is not allowed to, so a browser
tab, the hosted page and the try-it page show **Link** greyed out
and say why. In the desktop app the plug-in host is the Link peer, built with
Ableton's own Link library.

**Switching it on.** Click **Link** in the transport. The cell then says how
many other programs are in the session (**1 Link**, **2 Links**). In Live,
Link is switched on in its Settings, on the Link, Tempo & MIDI page. Both
programs need to be on the same network (or the same machine); on a Mac,
allow the app to find devices on the local network if macOS asks.

**What follows from it.**

- Joining a session that is already there gives the field its tempo. Alone,
  the session takes the field's.
- From then on a tempo change on either side moves both. Dragging the tempo
  in Live moves the strokes with it as it is dragged.
- A tempo the session brings is not an undo step here: it is everyone's, and
  an undo that took the field out of it would be put straight back. Undo
  steps over it, and a stroke it brings back from another tempo lands on its
  beat. A tempo set here is a step, and taking it back, or bringing it back
  with redo, sets the session's tempo as setting it did.
- **Play** waits for the bar: the playhead's place in its bar is matched to
  the session's, so it starts within a bar, on the beat everyone else is on.
  With nobody else in the session it starts at once.
- While it plays, the app compares its place with the session's five times a
  second and slides back into step when the audio device and the network
  clock have drifted apart (fractions of a millisecond). A click somewhere
  else on the timeline lands on the nearest place that is in the bar.
- "In step" is where the sound is heard, not where it is made: the output's
  own delay and whatever the master's chain holds back (its limiter looks 77
  samples ahead; a plug-in on the master may hold more) are counted, so the
  speakers and the audio sent over Link are both on the beat.
- When the audio device drops a buffer (a busy machine), everything after it
  is that much late. The app sees it within about half a second and slides
  back onto the beat, or jumps when it is more than 20 ms; a stroke that
  starts in between is late by the dropped buffer. Seen in the check below on
  a loaded machine: 10 ms buffers, strokes 10 to 30 ms late until the slide.
- Opening a saved session while others are in the Link session keeps the
  session's tempo, and the opened field takes it.
- A session at a tempo outside 40 to 240 is not followed, and the cell says
  so.

**Start and stop together** (Settings, Link) shares Play and
Stop with every peer that has the same option on. In Live it is "Start Stop
Sync" in the same settings page. It is off by default, as in Live.

**Tape and Link.** When the transport is run faster or slower by hand (the
tape), Link lets go for as long as the hand is on it: nothing pulls the
playhead back while the speed is not 1. When the speed is back at 1 the field
keeps the session's tempo and stays as far ahead of or behind the session's
bar as the hand left it. Link, under In time with, says by how much. The next **Play**
starts on the bar again. With Link off, the tape is untouched by any of this.

For the agent: `set_link` with `enabled`, `startStopSync` and `audio`, and
with nothing to read how Link stands. The channels other programs send are
inputs: `get_live_input` lists them and `set_input_source` picks one (see
"Link Audio in" below).

## Link Audio: the master into Live

**Send audio to Link** in Settings, under Link, sends the master to the session as an
audio channel named **Main**, from a peer named **Ambient Town**. A program
with Link Audio can pick that channel as an input, to monitor or record it.
Each block of audio carries the beat it is heard on here, so the receiver can
put it on its own timeline in time.

It is what comes out of the master, after its effects, in stereo, 16-bit on
the wire (that is Link Audio's format) at the audio device's sample rate.
Audio only leaves the machine while some peer is listening to the channel.
It sends while Link is on; switched on first, it waits for Link.

Link Audio is newer than Link, and not every version of Live has it. Per
Ableton's FAQ (https://help.ableton.com/hc/en-us/articles/25425913328924) it
needs Live 12.4 or later. That is their word: no version of Live has been
tried here.

Link Audio itself is on for as long as the app is in a Link session, so that
it can hear the channels other programs send (the next section). The switch
only opens and closes this app's own channel: off, nothing of the master goes
to the session.

## Link Audio in: another program's audio as the input

A channel another Link program sends is an input device in the desktop app.
Picked and switched on, it goes where the microphone goes: it is heard
through the Mic strip and its effects, Record lays it onto the field as
takes, Keep hears it, and a take of it is a brush like any other. No
microphone is asked for.

**What is needed.** The desktop app, Link on in both programs, and a program
that sends Link Audio. Per Ableton's FAQ (the link above) that is Live 12.4
or later. A browser tab has no way in from Link, as it has no way to Link at
all.

**Where it shows.**

- **It says so by itself.** When a channel appears in the session, and for
  each one already there when Link is switched on, the top bar says it among
  its notes, named as the sender names it: `Live: 1-Audio is on Link`, with
  **Use as input** and `×`. With more than one, the newest is named and the
  rest are counted (`Live: Drums is on Link, and 2 more`). **Use as input**
  picks that channel, switches the input on and turns the device strip to the
  Mic tab. `×` (Not now) puts the note away; the channels stay in the lists.
  A channel is said once: the session's list being sent again says nothing,
  a channel that leaves takes its note with it, one that comes back is said
  again, and the channel that is already the input is not offered. The note
  stays until one of those happens, because the program that sends the
  channel is likely the window in front when it appears. On a screen with the
  one-row bar the note shows under the bar with the others.
- **Mic tab, the device picker**, and **Settings → Audio → Input**: after the
  hardware inputs, one entry for each channel, `Link: Main (Live)`: the
  channel's name and, in brackets, the program that sends it.
- **Settings → Link**, under the two switches, one line: `Audio from Link:
  pick a channel under Audio, Input.`, or what stands in the way.

**How it is remembered.** The choice is kept with the other input settings,
under an id made of the two names (`link:Live/Main`), so the same channel is
the same input in the next session and after a restart. Two channels with the
same two names are one entry.

**When the channel is not there.** An input that is switched on for a channel
that is not in the session waits, and says what for in the panel: `Waiting
for Main from Live on Link.`, `Link is off. Main from Live plays in once it
is on.`, or that the plug-in host is not running. It attaches by itself when
the channel appears; nothing needs pressing. The same if the sender goes away
while it plays (`Main from Live stopped on Link. It plays in again when the
channel comes back.`). Switching the input off, or to another device, stops
the listening.

Record pressed while the input waits records nothing and says the same
thing: `Nothing to record yet. Waiting for Main from Live on Link.` The
listening is left as it is, so the channel still attaches by itself. An
agent's `set_recording` gets that sentence as its refusal.

**On the beat.** The channel plays here a little behind its sender: its
receiver holds the audio back far enough to play it evenly, and says by how
much (the **Link** line in the panel's latency readout; `settling` until the
first audio has arrived to settle it, about a quarter of a second after the
channel opens). A take is moved earlier by that delay plus what the master's
chain holds back, which puts what was played at the sender on beat 1 on beat
1 of the field. Nothing is measured or guessed, so **Measure** is switched
off for a Link channel and says why, and the **Takes** line reads
`−66.6 ms Link`.

The delay is read when a recording starts. One that starts in the quarter of
a second before the delay has settled is placed by the master's chain alone,
and a delay that grows while a recording runs (the receiver makes more room
when the network needs it) is not followed until the next recording.

**Hearing it.** Monitor works as for a microphone. If the sender is also
listening to this app's **Main**, monitoring in both feeds each into the
other: monitor in one of them only.

**A plug-in host that cannot receive.** Receiving is newer than the rest of
Link in the host. A host binary built before it lists no channels, and
Settings says in one line that it needs building again: `npm run
desktop:host`. Only a host that has said it cannot receive is refused that
way: while Link has not been heard from yet, or the host is away, a channel
can still be picked and the input waits for it.

**For the agent.** `get_live_input` lists the channels after the hardware
inputs (`kind: "link"`, with `channel` and `peerName`; `announced: true` on
the ones the top bar's note is up for), and says how a Link input stands
(`link.state`, `link.waitingFor`, `link.delayMs`). `get_state` names what has
appeared (`liveInput.appearedOnLink`). `set_input_source` takes a channel's
id, also one that is not in the session now, and `set_live_input` switches it
on, which is what **Use as input** does in one press. `measure_latency`
refuses a Link input and says why.

### Other programs, without Link Audio

A program that does not send Link Audio can still be played in through a
loopback driver (BlackHole on a Mac, for one): the program plays to the
driver, and the driver is an input device like any other, so it shows under
**Settings → Audio → Input** and in the Mic tab's picker. That way in carries no
beat: takes are placed by the round trip, measured or estimated, as for a
microphone (`docs/live-input-latency.md`). This is read from the code; no
loopback driver has been tried.

## What has been checked

- The plug-in host with Link in it builds and passes its Link tests on Linux
  and macOS in live-mix's CI: discovery, tempo both ways, the same place in
  the bar, a start on the bar, shared start and stop, and Link Audio arriving
  on the beat it was sent on.
- This app's static build in headless Chromium, against that host and a
  second peer on the same machine: Link (under In time with) joins, the field takes the
  session's tempo, a tempo set here reaches the peer and one set there moves
  the field, the master is announced as **Main** from **Ambient Town**,
  strokes painted on four different beats are heard at the peer within 0.7 ms
  of those beats, Play and Stop are shared both ways, and switching Link off
  leaves the session.
- The desktop app's own test (`npm --prefix desktop test`, the real Electron
  window and the real host, on Linux): Link (under In time with) joins a session, a tempo
  typed in the field becomes the session's, and it leaves again; without the
  host the cell is off. Under `xvfb-run` give it a screen the app's 1440 by
  900 window fits on (`-s "-screen 0 1920x1080x24"`): on xvfb's default 1280
  the header has no room for the CPU meter another of its tests clicks.
- The rest is unit tests on a stand-in session: the tempo arithmetic, undo
  of a tempo set here and undo across one the session made, a sounding stroke
  playing on through one, the slide and the jump back into step, the tape.

Link Audio in:

- Unit and component tests on stand-ins for the host, the session and the
  receiver: the list of channels, opening a channel, waiting for one and
  attaching when it appears, letting go of it, the engine taking a node as
  its input (through the channel modes, to the meter, the mix and the
  recorder's taps), how far a take is moved, the panel, the Settings rows,
  the top bar's note and the agent's tools.
- The built page (`npm run standalone`) in headless Chromium with the real
  host, and a second peer on the same machine (Ableton's library) sending a
  44.1 kHz stereo channel with a click on every beat:
  - Joining Link puts `Other app: Drums is on Link` in the top bar; **Use as
    input** makes it the input, and it plays (`link.state: "playing"`) with a
    delay that settled between 24 and 35 ms from run to run.
  - Monitored, the clicks go out on the master and back to the peer on this
    app's **Main**, where they arrive 29.28 to 29.31 ms after their beats in
    a run where the panel said takes are moved 29.3 ms earlier: the figure
    takes are placed by is the figure the sound is late by.
  - A take recorded across the loop's end with the monitor off, the piece
    then rendered to a file: every click of the take is 1.77 to 1.86 ms after
    a beat of the file, of which 1.75 ms is the master limiter's look-ahead
    that everything in a render sits behind. So the take is within about a
    tenth of a millisecond of the beat it was played on. (A render whose
    limiter has Auto gain on is not behind by the look-ahead: the limiter is
    run over the finished file there, and takes it off again.)
  - Record pressed from stop while Link is on used to refuse ("the loop is
    not running": Link starts the loop a moment after Play, once the session
    has said where its bar is). Record now waits for that.
  - That machine's audio output drops buffers when it is busy, and each time
    the channel is off the beat by a few milliseconds until it has slid back
    (2 ms a second; a move of more than 5 ms is followed at once). A take
    recorded in such a moment has that in it.
- Not tried: Ableton Live, or any real Link Audio sender; two machines; a
  Mac; anything by ear.

Not checked: Ableton Live, any other Link app, two machines on a real
network, Wi-Fi, a real audio interface, Windows, and anything by ear.

## Licence

Ableton Link is GPL v2 or later (Ableton also sells it under a proprietary
licence). The plug-in host that `npm run desktop:host` builds links it, so
that binary is under the GPL, next to JUCE's AGPLv3. Nothing of Link is in
the page or in the web build.

## Where it lives

- `app/frontend/audio/tempo.ts`: the tempo, the beat and the loop length
  everything reads.
- `app/frontend/pages/live/arrangement.ts`: `setTempo`, and every stroke's
  beat (the `beats` entry of the document's `meta`, by clip id). The markers
  entry says the tempo its seconds are at (`bpm`).
- `app/frontend/audio/link-sync.ts`: everything between the Link session and
  the transport, the session's channels, and the receiver for the one that is
  listened to (`listen`). `app/frontend/pages/live/use-link.ts` keeps it for
  the page's life.
- `app/frontend/audio/link-receive.ts`: a channel's names, labels and input
  id, the slice of the receiver the app uses, and the one spot that opens
  one.
- `app/frontend/pages/live/use-live-input.ts`: a Link channel as the input
  (what is wanted, how it stands, attaching its node, the take latency);
  `live-input-settings.ts` has the words it waits in. `LiveEngine` takes the
  node with `enableLiveInputNode`.
- `app/frontend/pages/live/link-offers.ts` and `link-offer-note.tsx`: the top
  bar's note for a channel that has appeared.
- live-mix: `docs/link.md` there has the host's side, the clock arithmetic
  and the messages.
