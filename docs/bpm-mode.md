# Time based or BPM based

A piece is read one of two ways. **Time based**, which every piece is until
it is told otherwise, the page says seconds and shows nothing of the bars
underneath. **BPM based**, the page says bars and beats: the piece has a
tempo to see and set, a time signature, and a grid that is drawn in the
field and that strokes land on.

The piece is the same piece either way. Switching does not move a stroke or
change a sound: under a time based piece there were always bars of four at a
tempo (`audio/tempo.ts`), which is what kept it in step with a Link session.
BPM based shows them and lets them be something other than four four.

## Where it is

- **Settings → Time** (the second section): **Time** and **BPM** choose how
  the piece is read. With BPM chosen the section also has the tempo, the
  signature, the grid (its step, **Triplets**, **Snap**), **Tap** and
  **Click**.
- **The status bar**, in a BPM based piece only, has one group more, right
  after the hint: **Tap**, the tempo (`120 bpm`, typed or dragged), the signature
  (`4/4`), **Grid** (`1/4`, a menu) and **Click**. A time based piece's
  status bar is as it was. The group takes the room of the computer
  keyboard's switch, **Key Map**, **MIDI Map** and **CPU**, so in a window
  under 960 px those four are in the top bar, behind its **More**, and
  everything else of the status bar stays in view and under the pointer.
- **A small screen** (a phone) has no status bar. There the same group is
  in the top bar's menu, after Link and the zoom and before Key: on a row
  of its own on a narrow phone, on Link's row where there is room. Undo,
  redo and Settings are in the top bar there for the same reason. A press
  in the grid's menu leaves the top bar's menu open under it. A time based
  piece's menu is as it was. Settings and the top bar's Info text name the
  place the screen has it in. In focus mode, which puts both bars away, the
  group is not drawn and Settings names its own rows. So the Info text of
  the **BPM** choice, which a time based piece has too, says "in the menu
  at the top of the page" on a small screen and "here in the settings" in
  focus mode, where it said "at the foot of the page" on every screen.
- **The top bar** keeps its cells. In a BPM based piece the playhead reads
  `bar.beat.sixteenth` (`3.2.1`) instead of seconds, and the loop's length
  is a count of bars.
- **Length**, in the row over the field, becomes **Bars**: whole bars of
  the signature.
- **The ruler** counts bars, and the field has a line on every step of the
  grid, the bar lines heavier. Lines are never drawn nearer each other than
  8 px: from far off a fine grid shows the lines of the next wider step that
  has room (counts, bars, then bars in twos and fours). What strokes land on
  is still the step that was set.

The tempo and the signature are not in the top bar because it is full: in a
window under some 1,720 px part of it is already behind its **More**. The
status bar has the room, in a narrow window once the mapping modes and the
load have left it.

## The signature

`beats/unit`: beats to the bar, each a half, quarter, eighth or sixteenth
note. The list offers 2/4, 3/4, 4/4, 5/4, 6/4, 7/4, 6/8, 7/8, 9/8 and 12/8;
Find and the agent take any other whose bar is between one quarter note and
sixteen (`isSignature`).

The tempo counts quarter notes whatever the signature:
six eight at 120 is a bar of a second and a half. A bar is
`beats × 4 / unit` quarter notes.

Changing the signature leaves every stroke and marker on the beat it is on:
only where the bar lines fall changes. The piece keeps its count of bars
where that cuts nothing off; where bars of the new signature would end
before what is painted does, it takes as many as hold it. A stroke that
hangs over the end of the piece (a tempo change leaves it its length) asks
for no bars for that part, and keeps it. A piece holds at
most 1024 quarter notes, which is 256 bars of four or 341 of three. One undo
step, with the length.

## The grid

Steps, widest first: 8 bars, 4 bars, 2 bars, 1 bar, 1/2, 1/4, 1/8, 1/16,
1/32. **Triplets** puts three lines in the room of two (1/8 becomes 1/8T);
the bar steps are left whole. **Snap** off keeps the lines and lets a stroke
be put anywhere.

A new grid is 1/4, a line on every quarter note, with Snap on.

A step shorter than the bar that does not go into it a whole number of
times (a half note in three four, a quarter note in seven eight) starts
over at each bar: there a bar line is always a line, in what is drawn and
in what is landed on. A step longer than a bar is counted from the start of
the piece (a half note in three eight, which only a typed signature gives).

Everything that lands on a beat in a time based piece lands on the grid in
a BPM based one: a painted stroke, a dropped sound, a move, a trim, a
marker, the loop brace, a nudge with the arrow keys, what an agent lays
with `snap`, Push's Quantize (with Shift it is the bar, as before). A
marker set while the piece plays lands no further than a bar from the
moment, however wide the grid.

The last line a thing can start on is the last one inside the piece, which
is nearer the end than a step where the piece is not a whole number of
steps (twelve bars on a grid of eight, or any grid that starts over at the
bar), and the end of the piece is a line for an end to land on: nothing is
put before the start or past the end. A step wider than the piece has the
start for its one line.

The grid is a way of working, like the zoom: it is kept in this browser
(`ambient-live.grid`), not in the piece, and changing it is not an undo
step.

## Quantize, Click, Tap

- **Quantize** (Mod+U, or the stroke's right-click menu) puts the selected
  stroke on the grid: its start on the nearest line, its end on the nearest
  line after. A sound that plays once and would have to start over to reach
  the line keeps its length, and only its start moves. With several strokes
  selected each of them goes on the grid. One undo step. It is the grid's, so a time based piece has neither the key nor the row; Push's
  Quantize, which was there before, puts a stroke on the beat in one.
- **Click** ticks on every count of the signature while the piece plays,
  the first of each bar higher. It is heard and is nowhere else: not in an
  export, not in what Keep or the tape reel hold, not in the audio a Link
  session is sent. It is kept in this browser (`ambient-live.click`), and is
  silent in a time based piece. Each tick is put on the audio clock up to
  0.3 s ahead of time (`audio/metronome.ts`), so it is on the beat however
  busy the page is, and later by what the master chain holds the piece back
  (its limiter's look-ahead), so it is on the beat as heard. When the
  transport is moved, the ticks not yet sounding are taken back and put
  where the beats now are at once; eased a little to stay with a Link
  session, which it does with no word of it, a tick put down and not yet
  sounding is moved with its beat at the next look (25 ms on at the most
  in a tab that is looked at) once the beat is a millisecond or more from
  it.
- **Tap** sets the tempo from taps: the second tap on gives a tempo, the
  last five are averaged, and a pause of two seconds starts over. A run of
  taps is one undo step on this page.

## Keys

Only in a BPM based piece (a time based one
leaves all five to the browser):

| Key | Does |
| --- | --- |
| Mod+1 | Narrower grid |
| Mod+2 | Wider grid |
| Mod+3 | Triplets on or off |
| Mod+4 | Snap on or off |
| Mod+U | Quantize the selected stroke, or every one of several selected |

Find has **Time based**, **BPM based**, **Time signature** (type
`signature 3/4`), **Grid** (type `grid 1/16`), **Click**, and a row for
each key.

## For an agent

`set_time` takes `by` (`time` or `bpm`), `signature` (`"3/4"`), `grid`
(a step), `triplets`, `snap` and `click`. A signature given to a time based
piece makes it BPM based unless `by: "time"` says otherwise. The grid and
the click are refused in a time based piece. `get_state` answers the lot
under `transport.time`: how the piece is read, its signature, the beats in
a bar, its bars and the most it can have, the grid and what is drawn of it,
the click, and the step strokes land on in seconds.

`set_tempo` and `set_length` are as before; `set_length` counts bars of the
piece's signature.

## What a piece carries

`STATION_COMPAT` (`app/frontend/station/compat.ts`) is raised to 4 with
this: a station on a build from before it would read a BPM based piece as
time based, and one of an odd length as a little longer or shorter than
the station it is paired with has it.

- `meta.time`: `{ by: "bpm" }` for a BPM based piece in four four,
  `{ by: "bpm", beats: 3, unit: 4 }` in another signature. `by` is left out
  for a time based piece and `beats`/`unit` for four four, so a time based
  piece in four four has no entry at all and is saved byte for byte as it
  was before there was a choice.
- `meta.length.bars` stays written in bars of four, whatever the signature
  (sixteen bars of three four are written as 12). A build from before this
  reads such a piece as time based in four four and plays it as it sounds.
  It is the same number of seconds long there where its length is a whole
  number of bars of four. Where it is not (five bars of three four are
  written as 3.75), that build takes the nearest whole bar of four, one at
  the least: the piece is up to half a bar of four longer or shorter there
  (a piece shorter than half a bar of four is a whole one), and a stroke
  past a shorter end is not heard. Nothing is lost from the piece: opened in
  this build again it is as it was saved, unless the older build saved it.

The tempo is where it always was, in the score's tempo map.

## Known limits

- The chords of a stroke (`docs/stroke-chords.md`) and the Chords device
  count their bars in fours, whatever the signature.
- A Link session's bar (its quantum) is read when the session is joined; a
  signature changed after that is not sent on until the next join.
- In a tab that is not looked at the browser runs timers seldom: the click
  looks a second and a half ahead there, and can still lose a tick when the
  tab has been away a long time.
- Tapped on a remote of a station, every tap that gives a tempo is an undo
  step of its own on the station.
- Push's pads are a beat each, whatever the grid.
- Sing's steps, which its notes and hits are pulled to (a quarter, an
  eighth or a sixteenth), are its own and not the field's: they are counted
  in quarter notes from the start of the piece, have no triplets and do not
  start over at the bar. In a signature whose bar is no whole number of
  them (seven eight with Sing on quarters) they fall between the field's
  lines.
- Other texts that name a place or a length (a stroke's hint, what the
  agent's tools answer about strokes and markers) still say seconds.
- The devices do not know the tempo: a delay's time and an LFO's rate are in
  milliseconds and hertz, not note values. That is the engine's to give
  (`live-mix`). Four instruments have a clock in beats a minute, and those the
  app keeps with the tempo
  ([instruments](instruments.md#a-clock-of-its-own)). Their rows start with
  the first key that is held, and not with the bar.
