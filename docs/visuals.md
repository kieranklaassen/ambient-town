# Visuals

Visuals are pictures that follow the music. A piece can have up to 24 of
them. Each is placed as a sound is: drawn for a stretch of the piece, or for
the whole of it, in a section of the timeline, or linked to a stroke, where
it shows while that stroke sounds. What a visual draws is its kind: one of
a hundred and forty-one styles, which paint, or one of four bends, which work
on what was painted before them. A style can be drawn in one of its presets,
which are worlds of its own ([below](#presets)). Each has a few knobs, and a
knob can follow something in the music.

They are part of the piece: saved with it, undone with it, and carried by a
saved session with the strokes.

## Where they are

The browser pane has a fifth tab, **Visuals**.

| Part | What it has |
|---|---|
| The picture | The piece's picture as it is now, at the top of the tab (16:9, lower where the tab is short). While a style is picked under Styles it shows that style alone, and the words on it say which |
| **Full** | Over the picture, at its right. The picture fills the window. Escape or a click brings the page back |
| **Screen** | Beside Full. Opens the picture in a window of its own, for a second screen or a call (below). A press while it is open brings that window forward |
| **Behind** | Draws the picture behind the strokes of the field, with **Strength** and **Stay** under it while it is on ([below](#behind-the-strokes)). On until it is switched off, and kept in the browser, not in the piece |
| **Section** | Shows the Visuals section in the timeline, and puts it away. Kept in the browser, not in the piece |
| **Sync** | Measures how far the picture is behind the sound while the piece plays, and draws the two against each other under the picture ([below](#in-step-with-the-sound)). Off when the page opens |
| **Follow** | The picture follows the performance ([below](#following-a-performance)). On until it is switched off, and kept in the browser, not in the piece. A dot on it says the performance is moving the picture now |
| **In piece** | Palette and grain, what the music does now ([below](#what-the-music-does-now)), then the piece's visuals as layers, numbered from 1 in the order they were added: each with a still, where it is, a bar for how much of it shows now, and a cross that removes it. The picked one shows **Link** (to the selected stroke), **Unlink**, **Whole piece** and **Remove**, its presets, and its knobs with what moves each. With none picked, turning to this part picks the first |
| **Styles** | Every style under its group and the four bends, as tiles with a still of each or as rows, with a search, which finds presets by name too, and a menu that lists one group alone. A click shows one alone in the picture; the strip at the foot has what it can be drawn in, its two variations first; **Add** adds it for the whole piece |
| **Pedals** | Every effect of the piece with its channel. A press lays one on the picture as a pedal (below); the picked one shows **Across**, **Down**, **Size**, **Turn** and **Take off** |

The **Visuals section** is a lane under the ruler of the timeline with four
rows. A visual that is not linked to a stroke has a block there: over the
whole piece, or over its own stretch. A visual in a lower row is drawn over
the ones above it; the bends come after everything that paints, whatever row
they are in.

## Behind the strokes

**Behind** draws the tab's picture behind the strokes of the field, as a
screen behind them would show it: the piece's picture, or the style that is
being tried. It covers the field under the ruler and the lanes. The strokes,
the grid and the playhead lie over it, and while it is there the field's own
air and grain are put back, so that what is seen is the picture.

**Strength** says how strong it is, from 10 to 100 per cent, and starts at 70.
**Stay** keeps it there when the Visuals tab is put away; without it the
picture is a preview, there as long as the tab is. It is there only where the
piece has a visual or a style is tried, and where the browser can draw.

It is not a second picture. While the tab paints, the canvas behind the
strokes is a copy of the tab's, taken as it is painted, and the tab's picture
is painted no smaller than 640 pixels wide for it, unless that is slow (over
ten milliseconds a frame), where it goes back to the size it is shown at.
With the tab put away it paints itself, 640 by 360, 24 times a second, and
rests six times as long as a painting took, so a slow machine paints it less
often before anything else waits for it. While the picture fills the window
nothing is painted behind it.

## The stills

The styles, the layers and the presets are shown with a **still** of each, so
that one is found by what it looks like. The still of a style in each of its
two variations is drawn beforehand and kept with the page
(`visual-stills/`, 482 files for the 241 styles the engine's own main has, 2.4
MB together, fetched as they come into sight):

    node script/visual-stills/make.mjs          # the ones that are missing
    node script/visual-stills/make.mjs --all    # every one again

A style's id is never given another picture, so a still holds. What has none
is drawn in the page when it comes into sight, with the engine's own rig: a
preset, a saved look, or a style that came after the stills were drawn. They
are drawn one at a time, what was asked for last first, at one moment of the
stand-in piece, and kept for the visit (800 at most). Until then the style's
own still stands under it. A bend paints nothing, and has a mark.

## What the music does now

Under palette and grain, **Music now** has one bar for each thing a knob can
follow, and the ones that a knob of this piece follows are lit. A press opens
the bars into a list with their names and which knobs follow each. Beside
each knob of the picked visual is what moves it, with a bar of what that
reads now, and on the knob the arc it is moved over with a mark where it
stands. The bars read what the picture was last drawn from
(`visual-live.ts`), 24 times a second, outside React.

### What has been checked of the tab, and where

In headless Chromium, with WebGL in software: the tab in ten rounds of
screenshots at 1440 by 900, at panes as low as 356 pixels, and in the default,
Paper and Sand themes with the picture behind the strokes. There, with a
piece of three visuals, the page ran at the same pace with Behind on as with
the tab alone (6.0 and 6.2 frames a second, against 54 with no picture at
all), and at 29.5 with the tab put away and Stay on. Software WebGL is the
slowest there is: these say that Behind adds next to nothing, and nothing of
how fast it is. Not tried: a real graphics card, the Mac app, a touch screen.

## A window of its own

**Screen** opens the picture in a window of its own: one to drag onto a
second screen, or to pick when a call asks which window to share. It shows
the visuals of the piece as they follow the music, never a style that is
only being looked at in the tab. In that window a double click or F fills
the screen, and F or Escape leaves it; the pointer and that hint go when the
pointer rests.

The window works nothing out. The page with the piece sends its frames down
a line inside the browser (the engine's `sendVisuals` and `receiveVisuals`,
over a `BroadcastChannel`), thirty a second and only while a window listens,
and the window paints them, keeping the picture moving by its own clock in
between. The frames go at a pace kept in a worker (`steady-timer.ts`) and are
worked out for where the audio clock is, not for where the page last drew
its playhead: a browser gives a page that is covered, as it often is by this
very window, one turn of its timers a second and no frames at all. So it needs the page with the piece open in the same browser on
the same machine: its address is not a link to send to someone else. The
line's name is that page's alone, made when Screen is first pressed and
handed over after the # of the window's address, so two pieces open in two
tabs each have a window of their own.

| When | What the window shows |
|---|---|
| The page with the piece is closed, or loaded again | The last picture, dimmed, and a line that says so. Screen on that page shows the picture there again, in the same window where the browser still has it |
| It is opened by its address alone | Where it is opened from |
| The browser has no WebGL 2 | That it cannot draw the picture |

A browser opens a window only on the person's own press, so the agent's
`show_visuals` with `screen` may open none there, and says so; in the
desktop app it opens. Where a press opens none either (a page held in
another page's frame, a browser set to open no windows), the cell's own
line in the Info view says so.

The window's page is `/screen.html` on the site, open to anyone like every
page of it, and `screen.html` beside the instrument in the static build and
in the desktop app. There it is the one window the page may open
(`desktop/main.mjs`): it is given none of the shell's bridge, the menus and
a file handed to the app stay with the window that has the piece, and it
closes when that window does.

## Pedals on the picture

An effect of the piece can lie on the picture as a **pedal**: its own plate,
drawn over the visuals the way gear lies on a table that is filmed from
above. It is the effect itself. Its knobs stand where they stand and move as
they are turned, its lamp is its bypass, and its display shows what it does.
Up to eight lie on a picture, and the Table style is a ground made for them.

| To | Do this |
|---|---|
| Lay one | **Pedals** in the Visuals tab lists every effect of the piece with its channel (the Keys, a sound, the Mic, the Master). A press on a row lays it at the next free spot of the table, a little askew |
| Move one | Drag it on the picture, in the tab or with the picture filling the window; or turn **Across** and **Down** under the picked pedal |
| Size and turn | **Size** is its height as a share of the picture's, so the table looks the same at any size; **Turn** is in degrees, 45 either way |
| Pick one | A press on the pedal, or on its row. The one touched last lies over the others |
| Take one off | **Take off** under the picked pedal. The effect stays on its channel |

A pedal is shown, never played: nothing on it takes a press, and the effect
is turned in the bottom bar, where its channel is. The pedals show in the
tab, with the picture filling the window, and in the window of its own. That
window is another document, so the page with the piece draws the plates into
it (a React portal into the window's `#pedals`), with that window's own
frames: they are the same effects, and nothing of them goes down the line.

An effect that is removed takes its pedal with it, and an undo brings both
back: the piece keeps the pedal, by the id of its effect, and draws none
while that effect is not there. So that id is not given to a new effect
(`takenDeviceIds` in `audio/arrangement-score.ts`): one of the same kind
that is added later, alone, with a chain or with a preset, takes the next,
and does not come to lie where nobody laid it. Merging or splitting a
sound's channel gives its effects new ids, so their pedals come off the
picture then.

## Ways to place one

| To | Do |
|---|---|
| Draw it for the whole piece | **Add** in Styles. It takes the first free row of the section |
| Draw it for a stretch | Drag a tile or a row of Styles onto a row of the section. It is 16 beats long at first; drag the block to move it, an end of it to make it longer or shorter (a quarter of a beat is the shortest), and double-click it for the whole piece |
| Link it to a stroke | Drag a tile or a row of Styles onto a stroke, or pick a visual In piece, select a stroke and press **Link** |
| Move one the piece already has | Drag its row In piece onto the section or onto a stroke |
| Remove one | **Remove** In piece or the cross of its row, or **Delete** with its block selected |

A style in the section is all there an eighth of a beat after its stretch
starts, so a stretch that starts where a sound does shows with it, and goes
out over the last beat of its stretch. A bend is eased over a beat at either
end. A linked one shows as far as its stroke
sounds: it rises with the stroke's fade in and rings on with it.

A link is to the stroke's id. A stroke that is removed takes its visual with
it, and undo brings both back. A stroke that is cut, or laid again by an edit
that gives its parts new ids, passes its visual on to the first new stroke of
the same sound that lies where it lay (`carryVisualLinks`). A visual whose
stroke was gone already, as in a piece that comes back from a build without
visuals where the stroke was removed, stays In piece as "on a stroke that is
gone" until it is removed or linked again.

## Styles, bends, palette and grain

A **style** paints, and adds its light to what is there. Each has two
variations, a and b, which are two pictures of the same idea, and says in the
list what it draws and what in the music it follows. A style's id is saved in
pieces, so it is never renamed and never given another picture. The styles
are in five groups: Dots, Worlds, Gradients, Earth and sky, and Backplates,
which has one style, **Table**: a table seen from straight above, in wood or
under a woven cloth, kept dark and slow as a ground to lay things on.

A **bend** draws nothing and works on what the visuals before it drew:

| Bend | What it does | Knobs |
|---|---|---|
| Trails | What was on the screen stays a while and fades | Length, Push |
| Mirror | Folds the picture left onto right, and further up top onto bottom | Fold |
| Spin | Turns the whole picture round its middle | Turn |
| More grain | Lays more film grain over the picture for its stretch | Amount |

Two things lie over every visual of a piece alike. The **palette** (16 of
them, Soft until one is picked) takes the vividness down and can fold the
whole colour wheel onto one arc of it, so that every colour lands in one
family and still differs from its neighbours. The
**grain** is how much film grain lies over the picture, from 0 to 1.

## Presets

Every style has ten **presets**. A preset is a whole saved look of the style,
in another place: another season or hour, another ground, another number and
form of things, seen from somewhere else. It sets the variation, the world
the style is drawn in and the knobs Size, Glow and Colour; Level stays, and
each knob can be turned after it without leaving the preset. "As drawn" draws
the style as it draws itself, which is how every visual of a piece saved
before there were presets is drawn.

They are a strip of stills at the foot of Styles and over the knobs of the
visual that is picked In piece: the style as it draws itself (at the foot of
Styles once for each variation), its presets, then the person's own looks and
those made in this visit. A press draws it in one, and the arrows at the two
ends go from each to the next, round from the last. With the keys on the list
of Styles, left and right do the same in rows, and Shift with left and right
in tiles, where the arrows alone go from tile to tile. The search of Styles
finds a preset by its name, by what it shows or by its style. What is dragged
from Styles takes its preset along.

A visual keeps its preset by the id. What the world holds is the engine's
(`docs/visuals.md` in live-mix). The presets of a style are a script of their
own, loaded when that style's are first asked for, and the words of all of
them are another, loaded with the first search.

## Looks by chance, saved and starred

A style is drawn as it draws itself, in one of its presets, or in a **look**
that is no preset's: a world of its own with a name. A line of three cells
under the strip makes and keeps looks, at the foot of Styles for the style
that is tried, and In piece for the visual that is picked.

| Cell | What it does |
|---|---|
| **Randomize** | Makes a new look by chance, a variation of what is drawn: other numbers for its form, other colours, another pace. It is bred from the style's presets, drawn small at two moments and looked at before it shows, and one that comes out black, burnt out, flat or like what it came from is made again. It takes about a second. On a visual of the piece it is one undo step, and Level and the knobs the person turned stay |
| **Save** | Keeps what is drawn, with Size, Glow and Colour where they stand, under a name. The name of a look of the same style puts it in that one's place. There is nothing to save while a style is tried as it draws itself or in one of its presets |
| The star | Stars what is drawn: the style, the preset, or the saved look. A look that is not saved is saved first |

Pressed again, Randomize makes another variation of the same thing and not of
the last one, so the pictures do not wander off; a look that was saved is
varied itself. The looks made in this visit (the last 24) stay in the strip
under **New**, and the arrows at its ends go through them. The cell of two
crossing arrows beside the search of Styles picks a style by chance too.

What is **Starred** and the looks that are **Yours** lead the list of Styles,
each under a header that shows only when there is one. Every row ends in a
star. A row of Yours has a cross that deletes the look for good, with its
star; a visual that is drawn in it keeps it. The search finds saved looks by
their name, their style and their colours.

A visual carries its look **whole**, in the piece (below), so a piece opens
the same in a browser that keeps none of them. Saved looks and stars are this
browser's (`ambient-live.visual-looks`, and the stars where every list of the
app keeps them): they are not in the account, and another machine has its
own.

What has been measured, in headless Chromium with software WebGL: of 318
looks made by chance across the styles, 307 were kept at the first try and
the rest were caught and made again; the checks let every one of 1,350
presets through; the new shader of a look takes half a second in the middle
case. Nobody has looked at all of them, and none was drawn on a real graphics
card.

## Knobs, and what they follow

Every style has the same four knobs:

| Knob | What it does | On a new visual |
|---|---|---|
| Level | How much of the visual shows; at nothing it is not drawn | 0.9 |
| Size | How close the picture is: low is far off and small, high is near and large | 0.5 |
| Glow | How much light and movement the picture has | 0.7, following the Energy dial |
| Colour | Turns every colour round the colour wheel; in the middle they are the colours of the sounds | 0.5 |

A knob stands where it is put, from 0 to 1, or it **follows** a source. A
knob that follows is moved by its source, and where it stands says how far:

    knob now = value × (0.15 + 1.35 × source)

So with its source at rest the knob shows a little, and with the source full
it can go past where it was put (the result is held between 0 and 1). The one
exception is the place in the piece, which runs the knob from nothing at the
start of the piece to where it was put at the end: `value × place`.

| Source | What it is |
|---|---|
| Whole mix | How loud everything is together |
| Its stroke | How loud the stroke the visual is linked to is now; nothing for a visual that is not linked |
| Low, Mid, High | The low, the middle and the high part of what is heard |
| Drones, Pads, Textures, Melodies | The loudest sound of that kind now |
| Hits | One shots, beats and cues: full on a hit, gone in half a second |
| Cues | A cue fired from the perform deck, falling over a second |
| Keys | Notes played on the keys |
| Live input | The microphone or whatever else comes in |
| Energy, Space, Tone | The three dials of the perform deck |
| Place in the piece | Where the playhead is, from the start of the piece to its end |

Every source is 0 to 1 and already smooth.

## How the picture is fed

Once a frame the page reads the piece and the music and works out what every
visual is handed (the engine's desk and follower). Two things feed
it.

- **The piece itself.** The strokes that stand at the playhead say how loud
  each is painted, of which kind (drone, pad, texture, melodic, or a hit) and
  in which colour. That is known whether or not anything plays, and it is
  what tells one stroke from another, since the engine has no meter for a
  single stroke. A stopped piece still shows its picture at the playhead. A
  sound that is muted, or left out of the scene that is in play, reads as
  silent.
- **What is heard.** While the piece plays and audio runs, the level and the
  spectrum of the master (the engine's ear, a tap of its own, sixteen bands
  from 40 Hz to 14 kHz) say how loud the whole really is and where its
  energy sits. The ear is on the master only while the piece has visuals or a
  style is being looked at.

With them go the three dials of the perform deck, a cue fired there, notes
played on the keys, and the level of the live input while one is open. From
all of it the frame is made: the visuals in the order
they are drawn, each with its knobs where they stand this moment, the
palette and the grain. A frame is plain data, and the picture in the browser
and the one that fills the window are painted from the same one.

A style picked in Styles is drawn with the same signals while the piece
plays, so it shows what it would do in this piece. While the piece stands
still, or has no strokes yet, a small stand-in piece plays for that row
alone, never for the piece's own picture.

## Following a performance

While a piece is performed ([perform.md](perform.md)) its whole picture
follows, with nothing to set up. No visual, knob or control is mapped for
it. **Follow** in the Visuals tab switches it off and on.

| In the performance | In the picture |
|---|---|
| Fewer sounds in, by the Energy dial, a scene or a hand | The visuals drawn for the whole piece leave one after another, the last drawn first; the first never leaves, and with one painted sound left it shows alone. Every visual that stays, a linked one and one on a stretch too, shows less and stands further off, and the colours are less vivid |
| Tone under its middle | The fine detail goes and the picture dims, as the filter closes over the mix. The grain is finer |
| Tone over its middle | The broad light goes and the fine detail stays, as the low end leaves the mix. The grain is coarser |
| Space over its middle | The light stays a while, drifts outward and spreads |
| Space under its middle | Trails the piece already has are cut short |

How full the piece stands is counted over the painted sounds, above the one
that never leaves: 1 as composed, 0 with one sound left, whether the Energy
dial, a scene or a hand took the others out. A sound is in as far as the
dial and its ride both let it, as its channel plays it, so one that the dial
holds out and a hand takes out too is counted once. The keys do not count.
The Energy a style or a knob follows is then the lower of the dial and that
fullness, so a scene that empties the piece moves a visual whose Glow
follows Energy as the dial itself would.

Which visual stays goes by the order they are drawn in: row by row from the
top of the Visuals section, and within a row in the order of the list. The
one that stays is the first in the top row, which need not be the first in
the list, and a visual added for the whole piece goes in the first free row,
so it is drawn last and leaves first.

The picture takes as long as the sound. The engine says with each move how
long it takes (a scene's morph or the one given with the move, at the speed
the tape runs at; a dial's glide; Reset's half second; nothing for a cut),
and the picture is eased over that. A dial turned while sounds are still
fading leaves their fade alone. Within the rest of Tone, the same span the
sound's filter leaves alone, nothing is done.

A station that is not told the moves reads them off where the performance
stands: one in control mode, which has the main station's performance and
not its engine, and a page whose sound is off. There a scene's move takes
the scene's morph, a sound brought in or out the set's, a dial is followed
at once, and what brings the piece back as composed takes Reset's half
second. Read that way a cut, a move with a morph of its own and a scene
gone to again take another time in the picture than in the sound, and the
tape's speed is not known.

A piece that is not being performed is drawn exactly as its visuals make it,
and so is any piece while Follow is off. The window of its own shows what
the page that sends its frames shows. The mapping and its amounts are the
engine's (`perform.ts` in its visuals, described in live-mix's
`docs/visuals.md`); the page hands it a reading of where the performance
stands (`perform-picture.ts`), which a station in control mode has too, of
the main station's performance.

A visual added while the piece is thinned out may not show: the Follow
cell's dot and its info say what is moved, and Reset on the perform deck
gives the picture back.

Not done: a visual linked to a stroke still leaves at the start of its
sound's morph, as it did before, while the thinning around it glides.

### What has been measured of it, and where

On 16 October 2026, on the built page (`npm run standalone`) in headless
Chromium on a machine with no graphics card, with the engine of live-mix
`4c624d7`: a piece of four painted drones and three visuals for the whole
piece (a globe of dots first, then two that fill the picture), performed
through the agent's tools, and the picture in the Visuals tab read back
five times a second. Light is the mean of the picture from 0 to 255; detail
is how much neighbouring points differ.

| Move | Light | What else |
|---|---|---|
| As composed | 25.9 | Detail 4.4, seven tenths of the picture lit |
| Energy at 0, one sound left | 3.7 | 1 of the 3 visuals shows; the cell carries its dot and says so |
| The same with Follow off | 27.2 | All three show |
| Reset | 27.8 | |
| Tone at 0 | 15.9 | Detail 1.2: a little over a quarter of it is left |
| Tone at 100 | 23.8 | Detail 4.3: the fine detail stays |
| Space at 100 | 37.9 | |
| A scene that leaves one sound, Energy at rest | 3.5 | 1 of 3; `get_visuals` names the scene and the three sounds |
| The same with Follow off | 22.1 | |

With the sound on, so that the engine says how long each move takes: 0.4 s
after a cut to that scene the light stood at 7.0, from 24.5; 0.4 s into the
same scene taken over its two bars it stood at 22.8, and at 3.5 once the
morph was done. A visual added with Energy at 0 was answered with the three
that do not show, itself among them. The page raised no error.

Held by tests and not by the walk: the counting of how full the piece
stands, the seconds taken from the engine and the fallback without them,
the switch kept in the browser, and what the agent is told
(`perform-picture.test.ts`, `use-visuals.test.tsx`, `agent/tools/visuals.test.ts`).

Not tried: how any of it looks to an eye, and whether the amounts are right.
With a sparse visual drawn first, one sound left leaves the picture nearly
dark (3.7 of 25.9 above). Nor a real graphics card, the Mac app, the window
of its own on a second screen, a station in control mode, a controller's
encoders, or a picture that wakes while a move is under way.

## In step with the sound

A sound that comes in should show as it is heard.

- A level the picture follows comes up in about 30 ms and falls back in
  about 120 ms, by the time that really went by (the engine's follower).
- The playhead a frame is worked out for is read off the audio clock each
  frame (`playheadNow` in `use-clip-transport.ts`), not out of the store the
  page's own frames move.
- The audio clock runs ahead of what is heard by what the output takes, 26 ms
  on the Mac's own speakers and a fifth of a second or more on a wireless
  headset, and a frame is seen a little after it is worked out (taken as
  40 ms). So the frame is worked out for the moment it will be seen at: a
  little ahead of the clock on speakers, behind it on an output that takes
  long, where what the ear read is taken from as long ago.

**Sync** in the Visuals tab measures it on the machine at hand
(`visual-sync.ts`, `visual-sync-strip.tsx`). While it is on, three things
are put down on one clock: the sound as it leaves the speakers, every 5 ms;
what each frame is handed of the strokes at the playhead; and how lit each
picture is after it is painted. The strip under the picture draws the three
over the last six seconds, and says in words:

| Line | What it says |
|---|---|
| Sound | How long the output takes, as far as the browser says |
| Strokes | How long before or after the sound the strokes are handed to the picture. A little before is as meant |
| Picture | How long after that the picture shows them, how often it is painted a second, and the longest it went unpainted |
| Seen | The two together and 25 ms for the screen: when the picture reaches the eye against the sound. The 25 ms is taken, not measured |

Where the sound rises and where the others rise is what is held together, so
it needs a passage in which sounds come in. "Not sure" means the two did not
clearly move together, as with a sound that swells in slowly; "nothing came
in yet" that nothing rose in the last eight seconds. The strip also lies
over the foot of the picture that fills the window and of the one in the
Screen window, each measured for itself. The agent reads the same with
`get_visual_sync`. Nothing is listened to or read back while Sync is off.

### What has been checked, and where

On 15 October 2026, in headless Chromium on a machine with no graphics card,
which paints four to twelve frames a second while a piece plays:

- With the page slow, or behind another tab, the store's playhead moved
  about once a second while frames went to the Screen window thirty times a
  second: of 152 frames sent in six seconds, 7 carried a new place. That is
  what `playheadNow` and the worker's pace mend.
- With Sync on and a piece of drones that come in every 2.5 s, the tab and
  the picture that fills the window read "with the strokes" (0 to 22 ms) and
  the strokes between 20 ms before and 70 ms after the sound, at six to
  ten paints a second with up to a third of a second between two. The
  Screen window read 230 to 400 ms after the sound: the line itself took
  1 ms there, and the two windows, which share a thread, each took a tenth
  of a second or more to paint a frame.
- Each of the forty-one styles there were then shows a sound within a tenth
  of a second of the piece's own time (live-mix's `docs/visuals.md`).

Not tried: any of it on a real graphics card, in the Mac app, or with a
window on a real second screen; a wireless headset; whether the Mac app's
windows keep their frames while they are covered. A lag of a second seen in
the Mac app has not been reproduced here: Sync there is what will say where
it is.

## What it needs

The picture is drawn with WebGL 2, in one context for the whole page
(the engine's rig); a style's shader is fetched and made the first time it is
asked for. Where the browser has no WebGL 2 the picture says so in place of
itself. The visuals can still be added, changed and removed there, and they
are kept: a browser that has it draws them.

## Where they are kept

In the arrangement's document, under `score.meta.visuals`:

    {
      "palette": "soft",
      "grain": 0.5,
      "list": [
        { "id": "visual-…", "kind": "dusk", "variation": 1,
          "lane": 0, "beat": 16, "beats": 8,
          "knobs": { "level": { "value": 0.9 }, "glow": { "value": 0.7, "follows": "energy" } } },
        { "id": "visual-…", "kind": "ripples", "stroke": "<stroke id>",
          "knobs": { … } }
      ],
      "pedals": [
        { "device": "<the effect's id in the piece>", "x": 0.2, "y": 0.7, "size": 0.42, "turn": -2 }
      ]
    }

- Places are in **beats** from the start of the piece, so a change of tempo
  leaves a visual where it is in the music. `lane` is the row, from 0 at the
  top. A visual with no `beats` is drawn for the whole piece.
- A linked visual has `stroke`, the stroke's id, and no place of its own.
- `preset` is the id of the preset it is drawn in, and is left out where there
  is none. A preset of a later build is kept as it was written, and the style is
  drawn as it draws itself; an older build keeps it and does the same.
- `variation` is written only for b; a knob's `follows` only when it follows
  something.
- A visual in a look has `world`, the look itself, and `called`, its name;
  with them `preset` is the one it was made from. A build from before looks
  drops both.
- Every change is **one undo step** (`Arrangement.setVisuals`), and a drag or
  a turn of a knob is one step from press to release. A piece with no visuals
  and the first palette and grain keeps no entry at all, which is every piece
  saved before there were any.
- `pedals` is written only when one lies on the picture: `x` and `y` are the
  middle of the pedal as shares of the picture, `size` its height as a share
  of the picture's, `turn` in degrees and left out at 0. They are in the
  order they are drawn, the last on top. A build from before pedals keeps
  them as they were written and draws none.
- An older build keeps the entry untouched and shows nothing of it. A kind
  from a later build is kept as it was written, with its knobs, and is drawn
  again by a build that has it.

What is shown of the visuals is not the piece's: the section's switch and
whether the picture follows the performance are kept in the browser
(`ambient-live.visuals-section`, `ambient-live.visuals-perform`), and so are
the picture behind the strokes (`ambient-live.visuals-behind`, with `-stays`
and `-strength`) and tiles or rows (`ambient-live.visuals-tiles`). The
picture filling the window, the picture in a window
of its own, and the visual and the pedal that are picked are this visit's.

## The agent

Fifteen tools, in `agent/tools/visuals.ts` and `agent/tools/visual-pedals.ts`. They make the same edits as the
page, through the same model, and each call that changes the piece is one
undo step. A visual is named by its number, counted from the first from 1,
as the In piece list shows it.

| Tool | What it does |
|---|---|
| `list_visual_styles` | What there is to draw with: the styles by name (with what each draws and follows once `group` or `query` narrows them), the bends and their knobs, the knobs every style has, the palettes, the sources and the limits |
| `list_visual_presets` | The presets of a style (`kind`), or of every style that has the words of `query`, with what is seen in each |
| `randomize_visual` | A new look of a visual by chance, in one step, as Randomize makes one |
| `list_visual_looks` | The saved looks, and those made in this visit. `add_visual` and `update_visual` take one by its id as `look` |
| `save_visual_look` | Keeps what a visual is drawn in, or a look made in this visit, under a name; `star` stars it too |
| `delete_visual_look` | Deletes a saved look, for good |
| `get_visuals` | The piece's visuals: palette, grain, each visual with its preset or its look, where it is and its knobs, the pedals on the picture, what the page shows, and whether the picture can be drawn here. `performed` is what the performance is doing to the picture now: each move with how far, how many of the whole-piece visuals show, and what took the sounds out (the Energy dial, a scene, a hand) |
| `add_visual` | A new visual of a kind, in one of its presets, in a look or in none: for the whole piece, for a stretch (`row`, `startBeat`, `lengthBeats`), or linked (`strokeId`). `knobs` turns knobs in the same step |
| `update_visual` | Another kind, variation, preset or look, knobs and what they follow, and where it is: `strokeId`, `wholePiece`, or `row`, `startBeat`, `lengthBeats`. All of one call is one step |
| `remove_visual` | One visual, or all of them |
| `set_visual_look` | The palette, the grain, or both |
| `show_visuals` | The page, never the piece: the Visuals tab, the section, the picture filling the window, the picture in a window of its own (`screen`), the Sync view (`sync`), whether the picture follows the performance (`perform`), the picture behind the strokes (`behind`, `behindStays`, `behindStrength`), and which visual is picked |
| `get_visual_sync` | How far the picture is behind the sound, as the Sync view measures it: the strokes against the sound, each painted picture against the strokes, when it is seen, and how often it is painted |
| `lay_pedal` | Lays an effect on the picture, named as the device tools name it (`channel`, `soundId`, `index`), or moves the one that lies there: `x`, `y`, `size`, `turn`. With nothing but the effect it is only picked |
| `lift_pedal` | Takes a pedal off by its number in `get_visuals`, or all of them |

An agent cannot see the picture. It picks a style by the words the list has
for it, and reads what a knob follows rather than watching it move.
`get_state` has the visuals in a line (how many, the palette, the grain, what
is shown) once the piece has any, and names the link to the performance only
while it is off. What the performance does to the picture is read where it
is heading, from where the performance stands, so `get_visuals` answers the
same whether or not a picture is painted. It names the visuals that do not
show by number (`out`), and a tool that adds or changes a visual says the
same while the performance moves the picture, since the visual it just
touched may be one of them. On a station in control mode they run on
that station, against the piece it follows, but for `lay_pedal`, which is
sent to the main station: an effect is found in the engine, and a station
in control mode has none. For the same reason such a station lists no
effects under Pedals and draws no pedals; the piece keeps them.

In beats, `startBeat` counts from 0 at the start of the piece. A start that
leaves no room before the end is refused with the length of the piece, and a
length is held to the end.

## The files

| File | What it is |
|---|---|
| `@kieranklaassen/live-mix/visuals` | The engine, in the audio library's package as an entry of its own: the saved model and its pure edits, the styles with their shaders, the palettes, the signals worked out each frame, the tap on the master, the frame, and the WebGL context and canvas it is painted with. Its reference is `docs/visuals.md` in live-mix |
| `app/frontend/pages/live/use-visuals.ts` | The page's visuals: the desk fed with the piece and what is heard, and what the page shows of them |
| `app/frontend/pages/live/visuals-control.ts` | The edits as the page's controls make them, each one undo step |
| `app/frontend/pages/live/perform-picture.ts` | The performance as the picture follows it: the reading the desk is handed, and what it does to the picture in words, for the Follow cell and the agent |
| `app/frontend/pages/live/visual-browser.tsx` | The Visuals tab of the browser: the picture with its cells, and which of the three parts is shown |
| `app/frontend/pages/live/visual-styles-part.tsx`, `visual-piece-part.tsx`, `visual-pedals-part.tsx` | The three parts. `visual-preset-strip.tsx` is what a style can be drawn in, `visual-meters.tsx` the bars of the music, `visual-where.ts` where a visual is in words, `visual-list-keys.ts` the keys of the lists |
| `app/frontend/pages/live/visual-stills.ts`, `visual-still.tsx`, `visual-stills/` | The stills: the ones drawn beforehand, and the ones drawn when they come into sight |
| `script/visual-stills/make.mjs` | Draws the stills that are kept |
| `app/frontend/pages/live/visual-behind.ts`, `visual-behind-picture.tsx` | The picture behind the strokes: what is kept of it and when it is there, and its canvas |
| `app/frontend/pages/live/visual-live.ts` | What moves the picture now, as the bars and the knobs read it on frames |
| `app/frontend/pages/live/visual-presets.ts` | The presets of a style and the words of all of them, as the tab loads them |
| `app/frontend/pages/live/visual-looks.ts`, `use-visual-looks.ts`, `visual-look-cells.tsx` | Looks by chance and saved ones: what is made, named and put on a visual, the hook of the tab, and the cells under the strip. They are kept by `made-library.ts` |
| `app/frontend/pages/live/visual-lane.tsx` | The Visuals section of the timeline |
| `app/frontend/pages/live/visual-picture.tsx` | The picture, on a canvas |
| `app/frontend/pages/live/use-visual-screen.ts`, `visual-screen.ts` | The picture in a window of its own: the window the page opened, the line it sends down, and where the window's page stands |
| `standalone/screen.html`, `standalone/screen.ts` | The window's page: it paints what comes down the line, and starts none of the app. The site serves it at `/screen.html` (`ScreensController`, `app/frontend/entrypoints/screen.ts`) |
| `app/frontend/pages/live/visual-pedals.ts`, `visual-pedal-layer.tsx`, `visual-pedals.css` | The pedals on the picture: which effects can lie there and which do, and the layer that draws their plates over a picture |
| `app/frontend/pages/live/visual-sync.ts`, `visual-sync-strip.tsx` | The Sync view: what is put down for the sound, the strokes and each picture, the report made of it, and the strip that draws and says it |
| `app/frontend/pages/live/steady-timer.ts` | A pace a covered page keeps, from a worker's timer |
| `app/frontend/pages/live/visual-drag.ts` | A visual on its way from the browser to the timeline |
| `app/frontend/agent/tools/visuals.ts`, `visual-pedals.ts` | The agent's tools |
