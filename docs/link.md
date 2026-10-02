# Tempo, bars and Ableton Link

The field has a tempo, and in the desktop app it can share that tempo, the
bar and its master output with Ableton Live and every other Link program on
the network.

None of it has been tried with Ableton Live, on two machines, or by ear. It
is checked against a second Link peer that is Ableton's own library and
nothing else, on one machine (see "What has been checked" at the end). The
first thing to do with a real Live is switch Link on in both and say what is
off.

## The tempo

The number next to **Link** in the transport is the field's tempo: 40 to 240
beats a minute, 120 until it is changed. Type one, or step it with the arrow
keys.

The field is whole bars of four beats at any tempo, sixteen of them until the
piece is made longer or shorter (Bars, above the ruler). The ruler counts the
bars, the grid lines are beats, and strokes and the chords snap to the beat.
What changes with the tempo is how long that is in seconds: 32 seconds at
120, 64 at 60.

A stroke belongs to its beat. Change the tempo and every stroke starts on the
bar and beat it was painted on, at a different second, and its sound plays at
the speed and pitch it always had, as an unwarped clip does in Live. So at a
faster tempo strokes move closer together and overlap more; nothing is
stretched. While it plays, the playhead stays on its beat and what is
sounding goes on sounding. The timeline's markers keep their bar and beat
the same way.

The tempo is saved with the arrangement and with a saved session, and an
opened session brings its own. A tempo change is not an undo step: undo takes
back the strokes and leaves the tempo, as in Live. Arrangements saved before
there was a tempo open at 120, exactly as they were.

In the top bar the tempo sits beside **Link**, first on the left, after the
app's name. Where the window is too narrow for the bar's cells in one row,
the right half of the bar goes onto a second row; nothing gives up its place.

For the agent: `set_tempo`, and every state says `bpm`, `loopLengthSec` and
`snapSec` as they are now.

## Ableton Link

Link is the protocol Live, most iOS music apps and many others use to play in
time over a local network with no master and no cables: one tempo for all,
and the same place in the bar.

**Where it works.** In the desktop app only (`npm run desktop`). Link talks
over the local network in a way a web page is not allowed to, so a browser
tab, the hosted page and the try-it page show the **Link** cell greyed out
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

**Start and stop together** (Settings, under Ableton Link) shares Play and
Stop with every peer that has the same option on. In Live it is "Start Stop
Sync" in the same settings page. It is off by default, as in Live.

**Tape and Link.** When the transport is run faster or slower by hand (the
tape), Link lets go for as long as the hand is on it: nothing pulls the
playhead back while the speed is not 1. When the speed is back at 1 the field
keeps the session's tempo and stays as far ahead of or behind the session's
bar as the hand left it. The Link cell says by how much. The next **Play**
starts on the bar again. With Link off, the tape is untouched by any of this.

For the agent: `set_link` with `enabled`, `startStopSync` and `audio`, and
with nothing to read how Link stands.

## Link Audio: the master into Live

**Link Audio** in Settings sends the master to the session as an audio
channel named **Main**, from a peer named **Ambient Town**. A program with
Link Audio can pick that channel as an input, to monitor or record it. Each
block of audio carries the beat it is heard on here, so the receiver can put
it on its own timeline in time.

It is what comes out of the master, after its effects, in stereo, 16-bit on
the wire (that is Link Audio's format) at the audio device's sample rate.
Audio only leaves the machine while some peer is listening to the channel.
It sends while Link is on; switched on first, it waits for Link.

Link Audio is newer than Link, and not every version of Live has it. Which
ones do has not been checked here.

## What has been checked

- The plug-in host with Link in it builds and passes its Link tests on Linux
  and macOS in live-mix's CI: discovery, tempo both ways, the same place in
  the bar, a start on the bar, shared start and stop, and Link Audio arriving
  on the beat it was sent on.
- This app's static build in headless Chromium, against that host and a
  second peer on the same machine: the Link cell joins, the field takes the
  session's tempo, a tempo set here reaches the peer and one set there moves
  the field, the master is announced as **Main** from **Ambient Town**,
  strokes painted on four different beats are heard at the peer within 0.7 ms
  of those beats, Play and Stop are shared both ways, and switching Link off
  leaves the session.
- The desktop app's own test (`npm --prefix desktop test`, the real Electron
  window and the real host, on Linux): the Link cell joins a session, a tempo
  typed in the field becomes the session's, and it leaves again; without the
  host the cell is off. Under `xvfb-run` give it a screen the app's 1440 by
  900 window fits on (`-s "-screen 0 1920x1080x24"`): on xvfb's default 1280
  the header has no room for the CPU meter another of its tests clicks.
- The rest is unit tests on a stand-in session: the tempo arithmetic, undo
  across a tempo change, a sounding stroke playing on through one, the slide
  and the jump back into step, the tape.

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
  the transport. `app/frontend/pages/live/use-link.ts` keeps it for the
  page's life.
- live-mix: `docs/link.md` there has the host's side, the clock arithmetic
  and the messages.
