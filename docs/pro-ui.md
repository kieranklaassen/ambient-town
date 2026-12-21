# The look of the page: Pro UI round a painting

The field is the painting: its strokes, its grain, its light, the pedals and
the visuals. Everything round it (the bars, the browser, the mixer, the
panels, the menus) is a calm flat frame that is read at once. The frame is
drawn to the measures of Pro UI (`@kieranklaassen/live-mix/pro-ui`), whose
colours come from the scheme that is picked.

- **Tokens**: `app/frontend/pro/tokens.css`. `--pro-*` for every colour, size
  and face, worked out on the shell from the scheme's `--lm-*`. No scheme is
  written down twice.
- **The look**: `app/frontend/pro/look/`, one sheet for what is shared
  (`base.css`) and one for each surface (`top`, `tools`, `browser`, `bar`,
  `panels`, `over`). They come after `application.css` and read tokens alone.
- **The elements**: `app/frontend/pro/`, thin React wrappers round Pro UI's
  slider, knob and fader (`numbers.tsx`).
- **A bar of one row**: `app/frontend/pro/bar-row.tsx`, with More at its end.

## The measures

| Thing | Measure |
| --- | --- |
| A bar (top, tools, the browser's tabs, the bottom bar's tabs) | 40 px, one hairline under it, 8 px at its ends, 16 px between groups, 8 px inside one |
| A control in a bar or a panel | 24 px high, radius 3; quiet until the pointer is on it, or an edge of 1 px where it holds a value |
| The one main button (Export, a dialog's answer) | 28 px high, filled |
| A button that starts what goes on by itself (Play the loop, Start listening, Rec) | an edge while it is off, filled while it runs |
| A joined group (the transport, the tools, a segment) | one edge round all of it, hairlines between, the chosen one filled; the tools, with the edge round them, 28 px high, and everything else in their row 24 on the same middle line |
| What is seldom used in the top bar (Keep and what it keeps, Pass, the key's three lists) | no edge and no ground until the pointer or the keyboard is on it (`al-quiet-group`); the arrow of a list stands behind the name that shows, and each list is as wide as that name. What Keep keeps is said in words (what I played, the mic); the usual tuning is a step quieter |
| A row of a list, a menu, a tree | 24 px, text 13, 12 px at its sides |
| A row of a panel | its name at the left, 13 px, with what more there is to say in a line of 12 px, muted, under it; its control at the right, 32 px from row to row |
| A panel, a menu, a picker | radius 6, a soft shadow; a panel has 16 px round it and a title of 18 px in weight 400 |
| Find | a field of 40 px, rows of 28; a place begins with an arrow, stands at the right or, where it does not fit, under the name, and what was typed is never cut off. Its foot says how many are shown at the left and what Enter does at the right |
| A right-click menu | what is done at once, by groups, then what is set, each with what it is set to at the right. A row that opens shows an amount as a scale with a line along its foot as far as the amount goes, which is dragged along and has places to press, and its figure with less and more beside it |
| The info view | eight cells high whatever it says, its first paragraph 13 px, what follows 11 px and muted |
| The status bar | one cell of 20 px, its controls as high, no edge, 12 px words, hairlines between groups |
| The time | minutes and seconds, as on the ruler: 22 px in weight 300, its hundredths muted, the length after it 13 px and muted |
| Type | 13 what is read and pressed, 12 a name beside a control and a figure, 11 a hint, a unit, a count and a key, 18 a title, 22 the time |

Nothing in the frame is under 11 px. The plates of effects and instruments,
the perform deck and the hand keep their own sizes. A window's cell is still
20 px: a bar is two of them.

## How a thing is on

| State | Look | Where |
| --- | --- | --- |
| Chosen, one of several | filled with the accent (`--al-accent-fill`, words in `--pro-on-accent`) | the tool in hand, a value of a segment in the browser and the bottom bar, a value in a menu, the row in hand, the strip in hand, Play while the piece plays |
| Chosen, where many are chosen at once or something beside it is filled | a part of the accent (18 % of `--al-accent-fill` over the segment's own ground), words in `--pro-text` | a value of a segment in a panel (Settings, Export, Publish), the size of a stroke |
| Chosen, and it stands for nothing done | lifted (`--pro-raised`, on a panel `--pro-quiet-over`), words in `--pro-text`, weight 500, by `data-neutral` on the option | All in a scope, Never in Age, Off and None in a row of values |
| Set to its usual value | words in `--pro-muted` in a menu, and in a bar half-way from there to `--pro-text`, where it is read all day; what was changed is in `--pro-text`. By `data-usual` | the tuning, the level at 0 dB, what a menu's row is set to |
| A switch that changes the sound or what is in hand, on | the accent's soft ground, words in `--al-on-soft` | Loop, Piece, Agent, the effects of a strip |
| A switch of the view, on | its ink in the accent (`--pro-accent`), no ground; off, its ink is muted. By `data-view-switch` | Browser, Play on click, Follow, Info, Computer keys, Perform, Mix |
| A tab | a line of 2 px in the accent under it, weight 500 | the browser, the bottom bar |
| A page of a panel, chosen from a list at its side | the pressed ground (`--al-press`), words in `--pro-text` | Settings |
| The row Enter goes to | filled where Enter does it, in a part of the accent where it is only shown where it is done | Find |
| Its panel is open | lifted (`--pro-raised`) | File, Export, a list's button |
| Solo, mute, record | yellow, orange, red, whole (`--pro-solo-fill`, `--pro-mute-fill`, `--pro-record`) | the strips, the transport, the takes |
| Under the pointer | `--pro-quiet-over`, or a lighter edge where there is one | everything pressed |
| The keyboard is on it | a ring of 2 px inside its edge, in the accent; on what is filled or on, in the ink of its words and a pixel further in | everything pressed |
| Off | words in `--pro-off`, whole and not faded; a sentence to be read is never in it | everything pressed |
| It can be given a key or a controller | a dot of the accent at its right-hand corner; once it has one, an edge in the accent and its key; the one in hand, a ring of 2 px that stands off it, so what is on is drawn as ever | everything pressed, in a map mode |
| Something is on behind More | a dot of the accent on More | the two bars |
| Waiting, or it failed | the edge and the word in `--pro-danger`, with a sign before it | a field, a line of a panel |

The accent fills nothing else. A sound's own colour is on its glyph, its
stroke, its tab, the top of its strip and the wave of its preview. A dot of it
in a list has a thin ring in a darker shade, so a pale one is seen on paper.

`pro-tokens.test.ts` works the colours out in all nine schemes and fails a word
under 4.5 to 1 on any ground it stands on, an edge under 3 to 1, and two of
the four fills that are too near each other to be told apart.

## What is an element of Pro UI, and what is not

A slider, a knob and a fader in the frame are Pro UI's elements. They bring
Shift for fine, a double click for the usual value, a number that can be
typed, and arrows. The wrappers keep what the page needs of them: React owns
the value, one gesture is one step of undo, the test id, the info entry and
the key and MIDI mapping are on the host, and the keyboard goes back to the
page when the pointer lets go (so Space plays, and the tools' keys work). A
number that a press opened to be typed gives it back with Enter or Escape too;
one the keyboard opened keeps it. A wheel turns only the one that has the
keyboard, so a scroll changes no value. Depth and the amount of a vibe have a
line of 100 px and more where the row has room, a pixel for each per cent.

A button, a tab, a segment, a row of a list, a menu and a strip stay the
page's own, in the light DOM, drawn from the same tokens. Pro UI's keep their
parts in a shadow root, where one part's test id, info entry and mapping
cannot be reached. A number that is typed, a list to choose from, the search
fields, the time and the meters stay as they were too: they hold more of the
page's own (a hint beside each value, the piece's own keys, the engine's
frames) than an element would give.

What asks "is this a control?" knows the elements (`app/frontend/pro/inner.ts`):
the keys (`keymap.ts`), the walk of the arrows, and `undescribedControls` in
the tests.

## A bar that does not fit

A bar is one row at every width. Each cell that may go carries a rank
(`data-rank`, 1 goes first), and the row works out how many ranks have to go.
What went is behind More at the row's end: a press lets those cells down on a
second line over what is under the bar, and nothing moves. They stand on a
panel that hangs from the three dots, its right edge theirs, as wide as what it
holds. Every control is drawn once, so its test id and its mapping are the same
wherever it stands. A press on the field that shuts More, or a panel of either
bar, does nothing else there (`app/frontend/pro/only-shuts.ts`).

What never goes: in the top bar the browser's switch, the mark, File, Play,
Stop, Loop, Record, the time, Agent and Export; in the tools' row the tools,
Delete while a stroke is in hand, Keep all and Drop all while an agent's
strokes wait, and More itself. Of what is left there the vibe with its amount
goes first, then Depth, the level and the length. The whole order is in
`app/frontend/pages/live/top-bar-ranks.ts` and `tool-ranks.ts`.

The tools stand still whatever is picked. Their names and their keys go by the
width of the row alone (`TOOLS_SHOW_FROM` in `tool-ranks.ts`, written on the row
as `data-shows`), and the one that is chosen is no heavier than the rest. Where
they have no names, a screen that is touched has the chosen one's beside them.

What the page has to say hangs under the bar as notes, at its right, and goes
when it is done (`.al-toasts`). Two notes stay until they are answered: the
offer of another station, and what a piece holds that this build does not. They
stand on the field's foot.

## What was checked, and where

See the end of this page's plan,
[2026-12-20-2150](plans/2026-12-20-2150-feat-pro-ui-in-the-app-plan.md), for what
was measured before. What was checked of the finished page is written here
with the change that proves it.
