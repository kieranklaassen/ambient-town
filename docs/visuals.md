# Visuals

Visuals are pictures that follow the music. A piece can have up to 24 of
them. Each is placed as a sound is: drawn for a stretch of the piece, or for
the whole of it, in a section of the timeline, or linked to a stroke, where
it shows while that stroke sounds. What a visual draws is its kind: one of
forty-one styles, which paint, or one of four bends, which work on what was
painted before them. Each has a few knobs, and a knob can follow something in
the music.

They are part of the piece: saved with it, undone with it, and carried by a
saved session with the strokes.

## Where they are

The browser pane has a fifth tab, **Visuals**.

| Part | What it has |
|---|---|
| The picture | The piece's picture as it is now, at the top of the tab (16:9). While a row of Styles is picked it shows that style alone |
| **Full** | The picture fills the window. Escape or a click brings the page back |
| **Screen** | Opens the picture in a window of its own, for a second screen or a call (below). A press while it is open brings that window forward |
| **Section** | Shows the Visuals section in the timeline, and puts it away. Kept in the browser, not in the piece |
| **Piece** | Palette and grain, then the piece's visuals, numbered from 1 in the order they were added. The picked one shows its knobs, what each knob follows, **Link** (to the selected stroke), **Unlink**, **Whole piece** and **Remove** |
| **Styles** | Every style under its group (Dots, Worlds, Gradients, Earth and sky) and the four bends, with a search. A click on a row shows it alone in the picture; **Add** adds it for the whole piece |
| **Pedals** | Every effect of the piece with its channel. A press lays one on the picture as a pedal (below); the picked one shows **Across**, **Down**, **Size**, **Turn** and **Take off** |

The **Visuals section** is a lane under the ruler of the timeline with four
rows. A visual that is not linked to a stroke has a block there: over the
whole piece, or over its own stretch. A visual in a lower row is drawn over
the ones above it; the bends come after everything that paints, whatever row
they are in.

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
between. So it needs the page with the piece open in the same browser on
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

The window's page is `/screen.html` on the site, behind the code like every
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
| Draw it for a stretch | Drag a row of Styles onto a row of the section. It is 16 beats long at first; drag the block to move it, an end of it to make it longer or shorter (a quarter of a beat is the shortest), and double-click it for the whole piece |
| Link it to a stroke | Drag a row of Styles onto a stroke, or pick a visual in Piece, select a stroke and press **Link** |
| Move one the piece already has | Drag its row in Piece onto the section or onto a stroke |
| Remove one | **Remove** in Piece, or **Delete** with its block selected |

A visual in the section comes in over a beat at the start of its stretch and
goes out over a beat at its end. A linked one shows as far as its stroke
sounds: it rises with the stroke's fade in and rings on with it.

A link is to the stroke's id. A stroke that is removed takes its visual with
it, and undo brings both back. A stroke that is cut, or laid again by an edit
that gives its parts new ids, passes its visual on to the first new stroke of
the same sound that lies where it lay (`carryVisualLinks`). A visual whose
stroke was gone already, as in a piece that comes back from a build without
visuals where the stroke was removed, stays in Piece as "on a stroke that is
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
- `variation` is written only for b; a knob's `follows` only when it follows
  something.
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

What is shown of the visuals is not the piece's: the section's switch is kept
in the browser, and the picture filling the window, the picture in a window
of its own, and the visual and the pedal that are picked are this visit's.

## The agent

Nine tools, in `agent/tools/visuals.ts` and `agent/tools/visual-pedals.ts`. They make the same edits as the
page, through the same model, and each call that changes the piece is one
undo step. A visual is named by its number, counted from the first from 1,
as the Piece list shows it.

| Tool | What it does |
|---|---|
| `list_visual_styles` | What there is to draw with: the styles (with what each draws and follows), the bends and their knobs, the knobs every style has, the palettes, the sources and the limits. `group` and `query` narrow the styles |
| `get_visuals` | The piece's visuals: palette, grain, each visual with where it is and its knobs, the pedals on the picture, what the page shows, and whether the picture can be drawn here |
| `add_visual` | A new visual of a kind: for the whole piece, for a stretch (`row`, `startBeat`, `lengthBeats`), or linked (`strokeId`). `knobs` turns knobs in the same step |
| `update_visual` | Another kind or variation, knobs and what they follow, and where it is: `strokeId`, `wholePiece`, or `row`, `startBeat`, `lengthBeats`. All of one call is one step |
| `remove_visual` | One visual, or all of them |
| `set_visual_look` | The palette, the grain, or both |
| `show_visuals` | The page, never the piece: the Visuals tab, the section, the picture filling the window, the picture in a window of its own (`screen`), and which visual is picked |
| `lay_pedal` | Lays an effect on the picture, named as the device tools name it (`channel`, `soundId`, `index`), or moves the one that lies there: `x`, `y`, `size`, `turn`. With nothing but the effect it is only picked |
| `lift_pedal` | Takes a pedal off by its number in `get_visuals`, or all of them |

An agent cannot see the picture. It picks a style by the words the list has
for it, and reads what a knob follows rather than watching it move.
`get_state` has the visuals in a line (how many, the palette, the grain, what
is shown) once the piece has any. On a station in control mode they run on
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
| `app/frontend/pages/live/visual-browser.tsx` | The Visuals tab of the browser |
| `app/frontend/pages/live/visual-lane.tsx` | The Visuals section of the timeline |
| `app/frontend/pages/live/visual-picture.tsx` | The picture, on a canvas |
| `app/frontend/pages/live/use-visual-screen.ts`, `visual-screen.ts` | The picture in a window of its own: the window the page opened, the line it sends down, and where the window's page stands |
| `standalone/screen.html`, `standalone/screen.ts` | The window's page: it paints what comes down the line, and starts none of the app. The site serves it at `/screen.html` (`ScreensController`, `app/frontend/entrypoints/screen.ts`) |
| `app/frontend/pages/live/visual-pedals.ts`, `visual-pedal-layer.tsx`, `visual-pedals.css` | The pedals on the picture: which effects can lie there and which do, and the layer that draws their plates over a picture |
| `app/frontend/pages/live/visual-drag.ts` | A visual on its way from the browser to the timeline |
| `app/frontend/agent/tools/visuals.ts`, `visual-pedals.ts` | The agent's tools |
