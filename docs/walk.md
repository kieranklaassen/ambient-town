# Walk

Carry the phone around and catch sounds with it: a door, a kettle, a voice
in the next room. Each catch lands on the computer that plays, as a take,
and if you like as a stroke where its playhead is.

## Where it is

On a **remote**: a phone, a tablet or a second computer of your account in
control mode (`docs/stations.md`). Open the station list: the station cell
in the top bar, or in focus mode the mark on the field's top right corner.
Under the switch between Control mode and Play here it has **Walk**:

- **Catch.** A press opens this station's microphone and records; the cell
  reads **Stop** and the seconds. The next press ends the catch and sends
  it to the main station. The browser asks for the microphone the first
  time. The microphone is open only while a catch is recorded.
- **Auto place.** Off, a catch is a take under Takes on the main station,
  and the brush there. On, it is also laid as a stroke where the main
  station's playhead is when the catch arrives, one undo step there. The
  switch is kept in the browser.
- **The line under them** says what became of the last catch: its name
  (`Walk 3`), its length and where it landed, or why it did not arrive.

A catch is at most **30 seconds**: there it ends and is sent by itself. Its
file is at most 3 MB. The phone plays nothing and makes no audio context.

A station that plays has no Walk in its list: it records with its own
Record panel.

## How a catch crosses

As a file, not a stream. The phone records one small file a catch with the
browser's own recorder (`MediaRecorder`: WebM with Opus in Chrome, MP4 with
AAC in Safari, about 16 KB a second), and sends it over the stations' line,
the same line every press on a remote goes over.

The line carries text, messages of up to 4 MB, and the server keeps none of
them. So the file goes as base64 in parts of 90 KB, each part the call of a
tool (`take_catch`) like any press on a remote, answered by the main
station before the next is sent. A 30 second catch is about six parts. The
main station puts the parts together, decodes the file with its audio
engine and keeps it as it keeps any take.

Why this way and not the upload the library uses: nothing new is asked of
the server and nothing is stored on it. The catch exists on the phone until
it is sent and on the main station after, and the server only passes the
parts on. An upload would put every catch in the account's library before
the main station could fetch it, and would need the main station told to
fetch it over the same line all the same.

What follows from it:

- **Both stations need a build that has Walk.** An older main station
  answers that it does not run `take_catch` for another station, and the
  phone says so; nothing is lost but that catch.
- **The main station must be able to decode what the phone records.**
  Chrome and the Mac app read both kinds. A browser that cannot says so,
  and the phone shows the sentence.
- **Audio must have started on the main station**, since its engine does
  the decoding.
- **A part is never too late.** A press on a remote that takes more than a
  second and a half to arrive is refused, so that Play does not start late;
  a part of a file starts nothing sounding and is taken however late.
- **When the line drops or the main station goes** in the middle, the catch
  is not sent again and is gone: the phone says it did not arrive. Parts
  whose rest never comes are let go on the main station after a minute.

## For an agent

`walk_catch` on a remote: `on` true starts a catch, `on` false ends and
sends it, `autoPlace` sets Auto place; without arguments it reports. It
never opens the microphone unasked: `on` true is taken only after the
person has pressed Catch themselves once on that page. On a station that
plays it is refused. `take_catch` is the main station's side, the tool the
phone's Catch calls with each part; it is sent on from a remote like
anything that runs on the main station.

## In the Mac app

The Mac app can be the main station, and a catch lands in it as anywhere.
As a remote it has Catch too, and records from the Mac's default input: the
system asks for the microphone as it does for the live input.

## What has been checked, and what has not

Checked in headless Chromium against the app run on one machine
(`record-modes/walk-check.mjs`, with the stations' local server): a
computer that plays and a browser 390 by 844 with touch in control mode,
whose microphone is a file with a 330 Hz tone. A catch lands as a take of
the length recorded, and saved from the main station as a WAV it measures
330 Hz; with Auto place it is one stroke at the playhead on both stations
and undo takes it off both; the cap ends a catch at 30 seconds; an agent
cannot start one before the person has; a main station that is gone is
said. The phone makes no audio context.

Not checked: any real phone, Safari, iOS, a locked screen, a slow or lossy
network, a real microphone, the MP4 a Safari records, the Mac app as either
side, and the deployed server and its proxy.

## Where it lives

- `app/frontend/audio/walk-catch.ts`: the parts, the caps, putting a catch
  together.
- `app/frontend/pages/live/use-walk.ts`: the phone's side (`useWalk`) and
  the main station's (`useWalkInbox`); `walk-words.ts` has the sentences,
  `station-cell.tsx` the cells.
- `app/frontend/agent/tools/walk.ts`: the two tools.
  `app/frontend/station/commands.ts` lets a part through however late.
- No file of the server is changed.
