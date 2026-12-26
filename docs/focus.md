# Focus mode

Focus mode is the field and nothing else. The top bar, the browser, the
tool row, the rulers, the bottom bar, the info view and the status bar are
put away, and the field has the whole window. One bar stays, on the foot:
the hand, five sounds to draw with, dealt by lot.

It is for finding sounds by drawing with them. There is no list to read:
you draw, hear what came, deal five others, throw the lot at the field,
keep what you like and paint over the rest.

## Getting in and out

- **Shift+F**, twice quickly: focus mode, on the whole screen. Twice again
  leaves both. Once is full screen only, and once again gives the window
  back (see "The key" below).
- The **Focus** cell in the status bar, beside Mix (on a small screen, which
  has no status bar, at the end of the tool row), and **Focus mode on or
  off** in Find (Mod+K), where Deal, Scatter and New are too.
- **Leave**, the last cell of the hand's bar, and **Esc**, bring the rest
  of the app back as it was. The piece stays as it is.
- On a touch screen (a phone, an iPad) the app **opens in focus mode**. Leave
  switches that off: once focus mode has been switched by hand, either way,
  the choice is kept in the browser (`ambient-live.focus`, `on` or `off`) and
  the app opens that way from then on.

The agent's window does not come along as a pane. In focus mode the Agent
command in Find brings it as a floating window over the field, and takes it
away again.

## The hand

Five slots, one for each kind of sound the page makes by itself: **Drone**,
**Pad**, **Texture**, **Hit** and **Phrase**. Each holds one sound, dealt
from the factory sounds (in the key of the piece) and whatever has been
made. Uploaded samples and takes are never dealt.

| Cell | What it does |
|---|---|
| Play | Plays and stops the loop |
| **Any** | The brush is the whole hand: each stroke is the next of the five, in an order drawn by lot, and every sound has its turn before one comes round again. The slot that is next has a line along its top. Pressed while it is picked, it passes over the one that is next |
| A slot | A press makes that sound the brush and plays it once. Dragged onto the field, it lands as a stroke where it is let go, at its own length |
| Hold | The small cell beside a slot (on a phone: press and hold the slot). Deal leaves a held sound where it is. Also Alt+click and a right click |
| **Deal** | Every slot that is not held gets the next sound of its kind. A kind goes through every sound it has before one comes round again, so dealing on is a walk through the whole library; a sound made meanwhile takes a place of its own in that round and moves none of the others. Nothing on the field changes, and it is no undo step |
| **Scatter** | Throws the hand onto the field: each sound lands as a few strokes, placed by lot. The drone lies long at the back, the pad and the texture across a stretch of the middle, the hit and the phrase near the front, more than once and not on every pass. A factory rise or sweep, which keeps time and ends, lands whole from a bar line whatever its slot, and is not faded where it ends. Nothing lands on a stroke that is there. The loop starts if it was stopped. Pressed again straight away, the throw is taken back and thrown another way; after anything else (a stroke, an undo, a pick, a deal) it adds. One undo takes a throw back |
| **New** | Makes a new sound from a fresh seed, of the kind of the slot that is the brush, and puts it in that slot. It is kept with the made sounds |
| Select, Paint, Erase, Sketch | The tools, as in the tool row (1, 2, 3 and 5). Automate has no cell here |
| Undo, Redo | As everywhere. On a touch screen two fingers tapped together on the field undo and three redo, and the line over the bar says what was taken back (`docs/pencil.md`) |
| Leave | Back to the whole app |

The hand is this browser's, like the brush: it is no part of the piece and
is not saved with it (`ambient-live.hand`).

### Sketch, and the hand

Sketch (`docs/sketch.md`) is the same tool here, with one difference. A
sketch left **without words** is filled by the hand: the sound of the kind
its shape names (long and level is the drone, short is the hit, and so on),
at once, with the drawn line as its level. The cell that sends it reads
**Hand** while the words are empty. A sketch that is **given words** is
made as anywhere, and the new sound then takes the hand's slot of its kind,
unless that slot is held.

So drawing works with no model at all, twice over: an empty sketch takes a
sound of the hand, and a sketch with words picks a generated sound by its
words.

## The perform bar

The foot has a second bar: **Perform**. A small tab over the right end of
the bar picks between **Draw** (the hand), **Perform** and **Play** (the glass,
below), and Shift+P goes to Perform and back to the hand. The perform bar plays the piece instead of adding to it: scenes to go
to, the hand's five sounds as cues on the beat, three dials, and a press on
a stroke takes its sound out and brings it back. See `docs/perform.md`.

## The glass

**Play** puts the glass under the field: a surface to play the instrument on
with up to ten fingers, each of which bends, presses and slides its own note.
A row under it has the instrument and how the keys lie. See `docs/fingers.md`.

## The mixer

**M** brings the mixer up under the field: the bottom bar on the Mix, from
the left edge to the right, as tall as it was last dragged. The field and
the bar on its foot keep the rows above it, and everything else stays put
away. **M** again puts it away, and so do Esc, the fold cell at the head of
the mixer, and dragging its top edge down to nothing. Focus mode is then as
it was, and so is the bottom bar for when the mode is left: on the chain or
the perform deck it showed before, at the height it had.

The field and its bar keep at least ten rows (200 px) over the mixer, so on
a low screen the mixer is shorter than it was dragged, and where not even two
rows are left for it (a screen under 240 px tall) it does not come up at all.
There is no cell for it in the bar: it is the key, Mod+Alt+M, or Find.

## The key

Full screen and focus mode share one key, as asked: once and twice.

- **Shift+F** always.
- **F** alone only while the computer keyboard is off (**N**). While it is
  on, F is a note (F3) and Shift+F is the key.
- Once: full screen, and once more the window again. Twice within 350 ms:
  focus mode on the whole screen, and twice again out of both. Going in is
  at once; going out waits the 350 ms to see whether a second press follows.
- Where the page cannot have the screen (inside another page's frame, as on
  the try-it page, and in a phone's browser), one press is focus mode and a
  quick second press is nothing more.
- Leaving a focus mode that the key entered gives the window back too. A
  screen that was already full before the key is left as it was.

In the desktop app, View > Toggle Full Screen (Ctrl+Cmd+F) is the window's
own full screen and knows nothing of this key.

## On a small screen

| Width of the field | The bar |
|---|---|
| 1340 px and more | One row: Play, Any, the five slots, then Deal to Leave |
| 1000 to 1340 px (an iPad on its side) | The same row; a name that does not fit on one line has two. Under 1100 px the cells with a word are a little narrower |
| Under 1000 px (an iPad upright) | Two rows: the sounds over the rest, which fills its row. A long name has two lines here too |
| Under 720 px (a phone) | Two rows; the tools are glyphs, a slot has an icon over up to three short lines of its name and no Hold cell (press and hold the slot instead) |

A row is two cells of the grid tall (40 px). The field is whole rows tall,
and what its pane has left under the last row (less than one row's height)
goes to the bar's rows, so the bar always stands against the field.

With the pencil on (`docs/pencil.md`) the pen draws and a finger works the
bar and selects, as outside focus mode.

## For an agent

| Tool | What it does |
|---|---|
| `set_layout` | `focus` true or false; `fullScreen` true or false. A browser gives the screen only on a person's press, so `fullScreen` may come back refused, and is refused before anything changes where the page cannot have the screen |
| `get_hand` | The five slots with their sounds, which is the brush, and which sound the next stroke takes |
| `deal_hand` | Deal |
| `set_hand` | `pick` a slot or `any`; `skip` the one Any has come to; `slot` with `held`, or with `soundId` to put a sound in it (after `generate_sound`, that is New) |
| `scatter_hand` | Scatter; `again` takes the last throw back first, `throw` names a throw so it can be repeated |

`get_state` has `view.focus` and `view.fullScreen`. A slot dragged onto the
field is `add_strokes` with the slot's `soundId`. The rows are in the
matrix (`docs/agent-native.md`).

## Where it lives

| File | What |
|---|---|
| `pages/live/workstation-layout.ts` | `focusLayout`: every bar and pane at nothing, the field over all of it |
| `pages/live/use-focus-mode.ts`, `focus-keys.ts`, `full-screen.ts` | The mode, the key pressed once or twice, the browser's full screen |
| `pages/live/focus-hand.ts` | The hand: slots, bags, deal, hold, Any |
| `pages/live/focus-scatter.ts` | How each kind falls |
| `pages/live/focus-strip.tsx` | The bar |
| `agent/tools/hand.ts` | The agent's tools |

## Not checked

- Everything was driven in headless Chromium on Linux, at 1440 × 900 with a
  mouse and keys, at 1180 × 820, 820 × 1180, 768 × 1024 and 744 × 1133 as a
  touch screen with a pen and fingers, at 390 × 844 as a phone, and inside
  another page's frame. The script is kept with the project's files, not in
  the repository.
- Nothing was heard. Whether a throw sounds good is for an ear to say.
- Not tried: an iPad, an Apple Pencil, an iPhone, Safari, or the desktop
  app. Safari on an iPhone gives a page no full screen at all, and on an
  iPad it gives one with its own bar across the top.
- A check that emulates a touch screen now opens in focus mode. One that
  wants the whole shell sets `ambient-live.focus` to `off` first.
