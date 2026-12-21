# Open window

Leave the live input listening for a long while, and keep only what stood
out from the room: a bird, a door, a voice in the next room, each as a
short moment with the time it happened. The hours between are let go as
they pass.

## Where it is

**Long listen**, in the top bar right after **Keep** and its picker; behind
**More** at the top bar's right end where the window has no room for it, with a
dot on More while it listens.
A press shows its panel; it listens to nothing until its switch is pressed.

- **Open the window** (the switch at the top) starts listening to the live
  input, and opens it if it is off, as Record does: the browser may ask for
  the microphone. It listens only while this is on. **The cell stays lit for
  as long as it listens**, panel open or shut, and says since when.
  Pressed again it stops; what stood out stays.
- **Stand out by** is how far above the room's steady level a sound must
  rise to be kept: 6 to 30 dB, 12 at first.
- **The moments**, oldest first: the clock time each happened, how long it
  is in seconds, and how far it stood above the room. On each, the play cell
  hears it beside the piece, **Keep** makes it a take of its own (`Moment
  4`, under Takes and in hand as the brush) and takes it off the list, and
  **×** lets it go.
- **All to Grains** joins every moment, oldest first with a quarter of a
  second between, into one take (`Moments 5`) and opens it in Grains in the
  Record panel (`docs/grains.md`), to play grains from or scrub. The list
  stays.
- **Clear** lets every moment go.

## What it holds, and what it does not

At most **30 moments of at most 6 seconds each**: three minutes of sound.
Past 30, the one that stood out least is let go. Beside those it holds the
last 0.3 s it heard (so a moment begins just before it stood out) and the
moment being made. Everything else is let go as soon as it has been
measured, so a night of listening holds no more than an hour does.

Nothing leaves the computer: the listening is a tap on the input inside the
page, nothing is uploaded, and nothing is in the piece or a saved session
until a moment is kept as a take. The moments are in memory only and are
gone when the page is closed or reloaded.

**A browser may put a tab in the background to sleep**, and a sleeping tab
hears nothing; a computer that goes to sleep hears nothing either. Keep the
tab in view, or use the Mac app, which is not put to sleep that way and
suits long listening best. The app does not keep the computer awake.

The window never opens by itself. It is off whenever the page opens. An
agent can open it only over a live input the person has already switched
on: it never asks for the microphone.

## How it works

`audio/window-listen.ts`, fed by an ear of the engine's own on the live
input (`LiveEngine.modeEar('window')`), which is never in what is heard.
The level is read every 20 ms. The room's steady level follows it slowly,
in decibels: up over 10 s and down over 2 s, so one loud call barely moves
it, and a sound that stays (the heating coming on) becomes the room and
stops standing out. The first second only sets that level. A moment begins
0.3 s before the level rises past Stand out by, goes on until nothing has
stood out for 0.8 s, and is cut at 6 s. Its clock time is the time the
window was opened plus how far into the listening it began.

## What is and is not saved

A kept moment is a take like any other. Stand out by is remembered in the
browser (`ambient-live.window`). Nothing else is kept anywhere.

An agent has `open_window` (on, standOutDb, hear, drop, clear; with no
arguments it lists the moments) and `keep_moment` (id, or toGrains).

## What was checked

Unit tests (`audio/window-listen.test.ts`: a steady room keeps nothing in
30 s, a call is kept with its run-up, a sound that stays becomes the room,
the cap of 30 holds and lets the faintest go; the panel; the tools), and a
headless run on the built app (`window-check.mjs` with the project's files,
43 checks): with a stand-in microphone playing a quiet room with two calls
in every eight seconds, showing the panel asked for no microphone; an agent
was refused with the input off; the switch opened the input and lit the
cell; after a quarter of a minute the calls and nothing else were held,
with clock times the calls' own distance apart; the header is still one row
at 1440, 1380 and 1280; a moment was heard, kept as a take, dropped; the
rest went to Grains as one take; the piece was as stored.

Not checked: a long listening. It ran for 15 seconds, in a tab in front:
hours of listening, a tab in the background, a sleeping computer and the
Mac app were not tried, and the memory cap over a night is shown by the
unit tests, not by a night. No real room was listened to: what stands out
in one, and whether 12 dB is the right place to start, is not known.
