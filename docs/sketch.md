# Sketch

A sketch is a sound drawn before it exists. You drag across the field where
the sound should be, from its start to its end, and up and down for how loud
it is along the way. The sketch then asks what it should sound like. You say
it in a few words and the agent makes that sound and puts it there: the
sketch becomes a stroke of the new sound, as long as you drew it, with the
line you drew as its level.

## Drawing one

- The **Sketch** tool, the fifth cell of the paint toolbar (key **5**): a
  drag on the field, on open field or over strokes.
- Or hold the sketch key and drag with the tool you have: **Cmd** on a Mac,
  **Ctrl** elsewhere. It works with Paint anywhere on the field, with or
  without a brush, and with Select on the open field. (On a stroke, Select's
  keys stay the stroke's own: move free, or carry a copy.)
- A click, with no drag, sketches a short one from that point: 2 seconds at
  120 bpm (one bar, underneath).
- The ends snap, as a stroke's do. **Alt** lets go of the snap.
- Touch and pen use the Sketch tool. With the pencil on, the pen sketches
  while Sketch is picked and a finger selects.

Cmd+drag used to leave the grid while painting, as it does in Live. With the
brush it now sketches, and Alt is the key that leaves the grid there. For a
stroke dragged by its body, a trim and the eraser, Cmd is what it was
(`docs/shortcuts.md`).

In focus mode (`docs/focus.md`) the Sketch tool is on the hand's bar, and a
sketch left without words is filled by the hand: see "In focus mode" below.

## What the line means

The line you draw is the stroke's level line (`drawnSketch` in
`pages/live/sketches.ts`):

- The sketch is a box two to four rows tall, fitted around the line. Its top
  row is the highest point you drew.
- The highest point of the line is the sound at its full level. The foot of
  the box is silence.
- A drag that stays within 6 px of one height is a sound at one level, on two
  rows around the pointer, as the brush would lay it. It has no line.
- The line keeps at most 16 points.

Where the box sits is the depth, as for any stroke: lower is further away.
How tall it is counts as brush size does: taller is louder.

Two other readings of the drag were drawn and not built: a hill that always
starts from silence, and a ribbon around the row that was pressed (the
boards, https://claude.ai/artifact/SYFyXYKoHajffDGrTF89Wu). The line was chosen because what is drawn is exactly what the
stroke shows afterwards.

## The question

A row of cells hangs from the sketch's lower left corner, or stands on its
upper one where the field has no room under it
(`pages/live/sketch-stroke.tsx`):

- a field for the words. **Enter** makes the sound, **Esc** lets the sketch go;
- how long it is, read back in seconds: `4 s`. How its level moves (`swells and
  fades`) is the line on the sketch, and in the info view;
- **Make**, and a close cell.

The words may be left empty: the shape and the piece decide then. While the
sound is made the row says the step the agent is on, with **Stop**. If
nothing came of it the sketch stays, the words are kept and a line under the
row says why. A sketch that has its words and waits its turn shows them on
itself.

Several sketches can be drawn and described one after another; they are made
in the order they were drawn. An agent can have up to 16 on the field at
once; what you draw yourself is never turned away.

## What a sketch is, and is not

A sketch is held beside the arrangement, as a proposed stroke is
(`Sketches` in `pages/live/sketches.ts`). It does not sound, it is not saved
with the session, and drawing or dropping one is no undo step. A sketch
keeps its beats when the tempo changes. A piece made shorter cuts a sketch at
its end, and one that starts past the end is off the field until the piece is
long again, as a stroke is (`sketchOnField`): nothing of it is lost, and no
sketch is filled past the end of the piece. Opening another session lets the
sketches go.

Filled, it is a stroke like any other under the id the sketch had, and that
is one undo step ("Fill sketch"). Undo takes the stroke away; the sound
stays in the browser under Made.

A sound that ends before the sketch does (a single hit, or a factory fill or
rise, which keeps time and ends) is not played twice: the stroke ends with
the sound and keeps the part of the line drawn over it.

## How the sound is made

`pages/live/use-sketch-fill.ts` runs it.

With the agent's model (the Rails app signed in, or the desktop app with a
key), the words go to the agent as a message of the conversation
(`Fill the sketch at bar 3 (2 bars, swells): a distant bell`), so the steps
show in the agent pane. With them goes a brief the person did not write
(`sketchBrief`): where the sketch is and how long, in seconds and in bars,
its rows, the line as points, the key of the piece; to make exactly one
sound with `create_sound` as long as the sketch and at one level, since the
line is laid over it; and to put it in the sketch with `fill_sketch`. If the
agent made a sound and did not fill the sketch, the page fills it with what
was made. The agent cannot hear: it reads how the sound measured.

Without a model (the static build, no key, signed out) the question says so,
and the words pick a kind of generated sound instead (`sketchKind`): a hit, a
phrase, a texture, a drone or a pad. The kinds are tried in that order and the
first one that a word names is taken ("bell", "rain", "drone"), wherever in the
words it stands: "a soft bell" is a hit, though "soft" names a pad. A word in
the plural counts where no word names a kind as it stands ("bells"), and only
whole words count. When none names a kind the shape of the sketch decides. The
sound is generated in the key of the piece from a fresh seed, as the
browser's Generate row does, and fills the sketch.

## For an agent

Four tools, in the strokes area (`agent/tools/sketches.ts`):

| Tool | What it does |
|---|---|
| `sketch_sound` | Draws a sketch: start, length, rows, the level line as points, and words if it has any |
| `list_sketches` | Reads the sketches: place in seconds and in bars, shape, line, words, state |
| `fill_sketch` | Puts a sound in a sketch: it becomes a stroke with the line as its level |
| `drop_sketches` | Lets sketches go |

`get_state` counts the sketches under `timeline.sketches` and says so in its
hints. `set_paint_tool` takes `sketch`.

## In focus mode

Focus mode draws with a hand of five sounds, one of each kind. There a
sketch need not be given words: sent without any, the hand's sound of the kind the
sketch's shape names fills it at once (`fillSketchWith`, the same fill an
agent's `fill_sketch` does), and the cell that sends it reads Hand while
the words are empty. A sketch sent with words is made as described above,
and its new sound then takes the hand's slot of its kind, unless that slot
is held or the sound is in the hand already.

## Not checked

No model has answered a sketch for real: the model path is tested with a
scripted model. The gesture was driven in headless Chromium on Linux, with
Ctrl and, under a Mac's user agent, with Cmd; Cmd on a real Mac has not been
pressed. Nothing was heard.
