# Perform

A piece is composed on the field: strokes on a loop, a reverb, a key. Perform
is playing that piece live: bringing sounds in and out, going from one scene
to the next, turning three dials, firing a cue on the beat. What is played
rides on top of the piece and is never written to it. **Reset** gives the
piece back exactly as it was composed.

The same runtime plays a piece inside a game or another page: the library's
`Performer` (live-mix, `docs/perform.md` there), in the set player
([player.md](player.md)). The app is where the set is made; this page is about
the app.

## The three things

| | What it is |
|---|---|
| **Scene** | Which sounds are in and which are out, where the dials stand, and how many bars it takes to come in. Going to a scene waits for the next line (the next bar, unless told) and then morphs there. A scene says nothing about a sound it was not told about: that sound stays as it is |
| **Dial** | One hand on many things, 0 to 1. Every piece has three. **Energy** brings the painted sounds in one after another, in the order they were first used, the first never leaving; at rest (all the way up) all of them are in. **Space** is how much of the master reverb the mix is given; in the middle it is as composed. **Tone** is one filter over the whole mix: down from the middle it closes over it, up from the middle the low end goes; in the middle it is out of the way |
| **Cue** | A sound played once, on the next beat, over whatever is playing |

A sound that is **out** is ridden down after its fader. The mix view still
shows the mix that was composed, its strokes on the field go faint, and
nothing about the strokes changes.

The ride is an approach and not a ramp (live-mix, `MORPH_TIME_CONSTANTS`):
from the line the move waited for, a sound going out falls 35 dB in the
length of the morph, and when the morph ends it is taken the rest of the way
at once, so a tenth of a second later it is out. With Morph over at 2 bars
and 120 bpm that is four seconds after the bar line; at 60 bpm, eight. What
is heard after that is the reverb's tail of what had already sounded. A sound
coming in is whole when its morph ends in the same way. Morph over at Cut
takes a sound out in a few hundredths of a second.

## In the whole app: the deck

**Shift+P**, the **Perform** cell in the status bar (in the Menu on a small
screen), or **Perform** in Find (Mod+K), puts the perform deck in the bottom
bar where the chain and the mix are. Again, or **Mix** at its left, gives the
bar back as it was. What is being performed goes on either way, and the cell
carries a dot for as long as something is not as composed.

The first row:

| Cell | What it does |
|---|---|
| Mix | Back to the mix or the chain, whichever showed before |
| Go on | The line a move waits for: **Now**, the next **Beat**, the next **Bar**, or the next fourth bar. Kept with the piece |
| Morph over | How many bars a scene takes to come in: 0 (a cut), 1, 2, 4 or 8. A scene can have its own. Kept with the piece |
| Follow rules | Scenes hand over to each other by their own rules while this is on |
| the line | Where the performance stands: the scene in play, and what waits and for how many beats. "As composed" when nothing is being performed. While Freeze holds a moment (`docs/freeze.md`) it says **Holding** after that, since the deck has no Mic place to say it |
| Capture | Keeps what is sounding now as a new scene, at the end of the row |
| Edit | Shows a scene's settings under the pads in place of going to it |
| Reset | Everything back as composed, over half a second |

Under it, four blocks:

- **Scenes**: a pad each, with a dot for every sound (filled: in; hollow: out;
  faint: left alone). A press goes to it on the next line. The scene the
  music is in is filled; one that waits has a line along its top. With the
  loop stopped, a press starts the piece in that scene.
- **Sounds in**: every painted sound that has a stroke, and the keys. A press
  takes it out or brings it back on the next line. A sound the Energy dial
  holds down says so.
- **Dials**: a pad (Energy across, Tone up) and the three dials as knobs.
  A double-click puts a dial back at its rest.
- **Cues**: a pad each. **+** adds the brush in hand as a cue.

With more scenes than their list shows, the list scrolls down, and it keeps
its scene in sight by itself: the one that waits
if one does, else the one the music is in; in Edit, the picked one. It moves
when that scene changes, by a press, a key, a follow rule, the agent or a
Push, and when Capture, Duplicate or a move earlier or later puts it
somewhere else; a scene that already shows whole moves nothing. Only the
list scrolls. The row of blocks stays where it was left, and stacked in a
narrow bar the deck follows the scene only while the scenes are what it
shows, so someone down at the dials or the cues is left there.

### Editing a scene

With **Edit** on, a press on a pad picks the scene without going to it, and
its settings take the place of the sounds and the dials. The cues stay beside
them, each with an **×** that takes it away. On a bar too narrow for all of
it, the rest is a scroll to the side away (in a narrow bar, a scroll down:
see below), and the row says so: see "A row longer than the bar".

- its name, and the bars it takes to come in (its own, or the set's);
- each sound: in, out, or left alone (a press goes round the three);
- each dial: whether the scene sets it, and to what;
- **Update** takes what is sounding now; **Duplicate**, **Delete**, and
  earlier and later in the row; **Go** goes to it;
- **After**: the follow rule. After so many bars the scene goes on to the
  next, the previous, the first, the last, any, any other, a scene by name,
  or stays; with a chance, and something else to do the rest of the time.
  The draws come from the piece's seed, so the same piece hands over the
  same way every time it is played from the start.

### In a taller bar

The deck was drawn for a bar ten rows tall, and the bar now starts at twenty
(its divider still drags to any height, and Perform keeps its own). In a bar
taller than ten rows the pads are larger, by whole cells, and more of them
show before a list scrolls. The deck decides from the rows and columns the
bar has (`perform-size.ts`), never from the window:

- **Scenes**: a pad is a quarter of the rows its list has, from three cells
  to six, so four rows of scenes and more show. At twenty rows a pad is four
  cells (80px). A grown pad has its name in a larger hand, larger dots (a
  second row of them for more sounds than one row holds), and twice the line
  along its top while it waits. A name that does not fit on one line has two.
- **Sounds in** and **Cues**: a cell is a sixth of the rows, a sound's up to
  three cells and a cue up to four, so six rows show. At twenty rows both
  are three cells (60px). In Edit a scene's sounds keep their two cells.
- **Dials**: the pad is a square. Where the bar is wide enough it is as tall
  as the block, up to twenty cells, with the three knobs together in a column
  beside it. Where that would take the room of the other three blocks (the
  scenes in three columns, the sounds in two, the cues in two), the knobs
  stand in a row under the pad when that leaves the larger square. The knobs
  are larger where three of them have the room (36 and 44px), and the puck is
  larger.

In ten rows and fewer, in a narrow bar and under a finger the deck is as it
was drawn: none of this applies there.

### In a narrow bar, and under a finger

A bar under 36 cells wide (a phone upright, an upright iPad with the info
view beside the bar, a small window) has no room for the blocks side by
side. They stand one under another and the deck scrolls up and down inside
the bar's height; nothing of it is to the side. Go on, Morph over and Follow
rules leave the first row there and are a block of their own under the cues,
**How moves land**, so the first row is Mix, the fold, the line, Capture,
Edit and Reset.

On a touch screen every cell of the deck is at least 40px tall and wide: the
first row and the rows of a scene's settings are two cells tall, a row of
choices has its label over it, and the three knobs stand in a row beside the
pad. Under 1060px of bar, Go on, Morph over and Follow rules have a row of
their own under the first.

Under 1060px that leaves a scene's settings two rows of 40px under their
label, so on a touch screen they stand in columns of two and none of them is
a scroll down (a third row lay half under the status bar, where a finger on
a number did nothing): the name over the morph with Update, Duplicate,
Delete and the moves beside them; the three dials in a row, each its name
over its number and **Sets**; After over Go to with Or else beside them.
From 1060px of bar (a 13 inch iPad on its side, or an 11 inch one with the
browser folded) the head is one row and a block has three: the dials and
what follows keep their three rows, and the scene has its name, its morph,
and Update, Duplicate, Delete and the moves on one row, so the three dials
are in view beside the sounds without a swipe. Only the lists (the scenes,
the sounds a scene sets) scroll down; the rest that does not fit is a scroll
to the side.

### A row longer than the bar

While the row of blocks is longer than the bar is wide, it has a cell with
an arrow at each end: **‹** and **›**. Nothing else said there was more (a
touch screen and a Mac draw no scrollbar until the row moves, and a row that
ends between two blocks looks whole). The arrow with nothing more its way is
dim. A press on **›** turns the page: the first block that is cut by the end
of the bar, or out of sight past it, becomes the first in view (a block
wider than the bar goes by a view at a time); **‹** turns back the same way.
A swipe to the side, or the wheel with Shift held, moves the row as before,
and the arrows follow.

The arrows take a cell each from the row (two cells, 40px, under a finger)
and lie over nothing; they stay while the row is scrolled, so nothing shifts
under a finger. They are there whenever the row does not fit, which in
practice is Edit: on an iPad 1180 wide one press on **›** brings the three
dials on. Stacked (under 720px) there are none, since nothing is to the
side. They are not a stop for the Tab key (a key reaches every cell of the
row by itself) and the agent has no tool for them: it reads and sets a scene
without a screen.

On a phone the open bar asks for twenty-one rows (420px: the deck's twenty
and the row of the bar's side) and has as many of them as leave the field
its six. The deck's first row takes 40px of that and stays put; what does
not fit under it (the scenes, the sounds, the dials, the cues, how moves
land: 660px in all, about 1000px in Edit) is a drag away.

## In focus mode: the perform bar

Focus mode (`docs/focus.md`) has two bars for its foot, and a small tab over
the right end of the bar to pick: **Draw** (the hand) and **Perform**.
Shift+P swaps them. The pick is kept in the browser
(`ambient-live.focus-perform`).

The perform bar, from the left: Play; the scenes as pads (a row that
scrolls to the side, and brings the scene that waits or plays into sight by
itself), and **+** to capture one; the hand's five sounds as cues (a press plays the sound once on
the next beat, over the piece); the three dials as sliders; Reset; Leave.
On a phone the bar is two rows and has one slider, with a cell beside it
that turns to the next dial. Under a finger on a phone it is three: the five
cues have the middle row to themselves, each 40px tall and a fifth of the
row wide (62px on a phone at 125%; they were 24px beside the slider).
The line over the bar says where the performance stands, and **Holding**
after it while Freeze holds a moment, as the deck's line does.

With the perform bar up, **a press on a stroke takes its sound out**, and a
press on it again brings it back. Nothing is selected, moved or erased while
the bar is up, a double press is two presses, and a press on the open field
does nothing: the field is the instrument.

Under a finger the Draw and Perform tab is two cells tall.

## In the picture

The piece's visuals follow the performance as a whole, with nothing to set
up: with fewer sounds in, the picture thins out; Tone lies over it as the
same filter; Space lets its light ring on; and it takes as long as the
sound does. **Follow** in the browser's Visuals tab switches it off, and
carries a dot while the performance moves the picture. The deck has no
control for it. [visuals.md](visuals.md#following-a-performance) has what
moves what, and what has been measured of it.

## What is kept, and what is not

- The **set** is part of the piece: the scenes, the cues, Go on and Morph
  over. It is saved with it (`meta.perform` in the score), and every change
  to it is one undo step. The three dials are not stored: they are worked
  out from the piece's sounds each time.
- The **performance** is this visit's, as the playhead is: the scene in
  play, a sound taken out by hand, where a dial was left. It is not saved
  and it is no undo step. Opening another piece resets it.
- An **export** is the piece as composed. What is being performed is not in
  the file: not a sound that is out, and not where Space or Tone stand.
- A scene that names a sound the piece no longer has skips it.
- A cue's sound is saved with the piece as a painted sound's is, whether or
  not it is also on the field: the recipe of a made sound, the audio of a
  recorded take, and in a file the audio of a Local or Library sound.

## Keys and controllers

In Key Map and MIDI Map (`docs/markers-and-mapping.md`) the scene pads, the
cue pads and Reset take a key, a pad or a note: by the pad's place in the
row, so "the third scene" stays the third scene whatever is put there. Each
dial takes a controller's knob or fader. The mappings work whatever the
bottom bar shows.

**On a Push.** An Ableton Push 2 or 3 has the performance laid out as a
grid: **Session** pressed twice puts the scenes down the pads and the
sounds across, and shows this deck in the bottom bar. A pad is lit in its
sound's colour where its scene brings the sound in and dim where it takes
it out, and a press brings that one sound to where the scene has it. The
buttons beside the rows go to the scenes, the near row of pads is the cues,
the encoders are the three dials (or each sound's level), and the touch
strip is Energy. Scenes and cues are kept, changed and deleted from there
too, one undo step each. `docs/push.md` has the whole of it under Perform.
None of it has run on a real Push.

## For an agent

`get_perform` says where the performance stands and what the set holds.
`go_to_scene`, `set_sound_in`, `set_dial`, `play_cue` and
`reset_performance` perform; `capture_scene`, `edit_scene`, `remove_scene`,
`add_cue`, `remove_cue` and `set_perform_options` change the set, each as
one undo step. `set_layout` shows the deck (`stripView: "perform"`) and, in
focus mode, picks the bar (`focusBar`). `get_state` carries a short line on
the performance, so an agent that hears something other than the mix knows
why. `get_visuals` says what the performance is doing to the picture
(`performed`), and `show_visuals` with `perform` switches that link.

`map_control` gives a key or a pad to a scene or a cue by its place in the
row (`action:perform.scene.<n>`, `action:perform.cue.<n>`, places 1 to 16)
or to Reset (`action:perform.reset`), and a knob or a fader to a dial
(`macro:perform.energy`, `macro:perform.space`, `macro:perform.tone`).
`get_map` lists them with the first eight places, whatever the bottom bar
shows.

## Where it lives

| | |
|---|---|
| `pages/live/perform.ts` | The rig: the page's handle on a performance, and an agent's. The three dials |
| `pages/live/perform-engine.ts` | What of the app's engine the rig plays on: the strips, Space, Tone, where cues sound |
| `pages/live/perform-view.ts` | What the deck and the bar draw, worked out from where the performance stands |
| `pages/live/perform-deck.tsx` | The deck in the bottom bar |
| `pages/live/perform-strip.tsx` | The perform bar of focus mode, and the Draw and Perform tab |
| `pages/live/perform-aside.ts` | Where a press on an arrow of a row longer than the bar turns to |
| `pages/live/in-sight.ts` | How far a list scrolls to show one of its cells whole |
| `pages/live/use-perform.ts` | The page's one rig, following the piece and the engine |
| `audio/tone-stage.ts` | The Tone dial's filter on the master, made the first time the dial leaves the middle |
| `audio/live-engine.ts` | `setPerformSpace`: the Space dial on the plate's mix |
| `agent/tools/perform.ts` | The agent's tools |
| `push/perform.ts` | The performance on a Push: its pads, scene buttons, display and encoders |

## Not checked

Everything here was measured in headless Chromium and never heard: that a
morph is smooth, that a sound leaving on the bar leaves cleanly, how Tone
sounds at its ends. No real controller has turned a dial, and Perform on a
Push has run only against a stand-in device in the tests. No real phone or
iPad has had a finger on the bar.
