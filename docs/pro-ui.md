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

## Three forms

What a thing is, its form says before its words are read:

- **Pressed**: a button, a list that opens, a row of values, a joined group, a
  chip. A soft ground of a little of the ink (`--al-press`) and no edge; more
  of it under the pointer (`--al-press-over`). A second word on it is in
  `--al-press-muted`.
- **Typed in**: a field, a number to be written. A sunken ground with an edge
  of 1 px.
- **In hand**: filled with the accent. One that stands for nothing done (All,
  Off, Never) has the most of the ink (`--al-press-chosen`) and no accent.

A row of values is one ground, and the chosen value is the only shape on it.
That shape lies on a ground of the ink already, so it takes less of it: 12 %
where the value stands for nothing done (`--al-press-row-chosen`, for the 19 %
of `--al-press-chosen` anywhere else) and 9 % under the pointer
(`--al-press-row-over`, for 15 %).
What stands in a bar as a word (File, Agent, Settings) has no ground until the
pointer is on it.

## The measures

| Thing | Measure |
| --- | --- |
| A bar (top, tools, the browser's tabs, the bottom bar's tabs) | 40 px, one hairline under it, 8 px at its ends, 16 px between groups, 8 px inside one |
| A control in a bar or a panel | 24 px high, radius 3; a word in a bar has no ground until the pointer is on it, and everything else stands on the soft ground of what is pressed |
| The one main button (Export, a dialog's answer) | 28 px high, filled |
| A button that starts what goes on by itself (Play the loop, Start listening, Rec) | the soft ground while it is off, its sign in the accent; filled while it runs |
| A joined group (the transport, the tools, a segment) | one soft ground for all of it and nothing between, the chosen one filled, with a radius of 2; the tools 28 px high, and everything else in their row 24 on the same middle line |
| What is seldom used in the top bar (Keep and what it keeps, Pass, the key's three lists) | no edge and no ground until the pointer or the keyboard is on it (`al-quiet-group`); the arrow of a list stands behind the name that shows, and each list is as wide as that name. What Keep keeps is said in words (what I played, the mic); the usual tuning is a step quieter |
| A row of a list, a menu, a tree | 24 px, text 13, 12 px at its sides |
| A row of a panel | its name at the left, 13 px, with what more there is to say in a line of 12 px, muted, under it; its control at the right, 32 px from row to row |
| A panel, a menu, a picker | radius 6, a soft shadow; a panel has 16 px round it and a title of 18 px in weight 400 |
| A window that is not a page of its own (Settings, What plays the Keys) | a head of 48 px with its title and a cross, no line under it; the names down the left in a column of 132 px, what is pressed on one edge 24 px to the right of them, 20 px of air between two of them and no line. How a thing stands is said once, under its name, 12 px and muted, in the accent while it is on. No veil lies over the page, and a press beside the window closes it |
| A picker (effects, chains, instruments) | 680 by 488 px, one form for all three (`picker.tsx`): the search over a row of chips; under them a column of kinds with how many each has, the list, and at the right what the cursor is on, with its one action at the foot. A row of an effect or an instrument has a small square of its plate's colour before its name, and the name at the right stands on that colour. A chain is made of several plates, so its row and its name have no colour. The action of an effect and a chain names where it goes, by the name the tabs have for it, and by the sound's own where it goes onto a sound (Add to Low drone D). An instrument goes onto the Keys and nowhere else, so its action names the instrument and the preset. What a thing says of itself is whole or not there: over the presets of an instrument its first clause, on two lines at most, and all of its words in the info view. In a window under 640 px wide a row is its name and the star it was given, and under 440 px high (a phone on its side) the pane has the presets and the action, and no words between them |
| The list of tunings | the picker's form, 700 by 560 px (`tuning-picker.tsx`): kinds, the list with the shape of each tuning at its row's end, and at the right its picture (`tuning-picture.tsx`), Chord, Scale and Plain tone, the root and the action. The keys of the picture are the app's own keyboard's (`--color-al-key-white`, `--color-al-key-black`) in every scheme, the stems and what sounds are the accent, and a key that is not the tuning's own is faint. On a phone and in a low window what is heard and the root share a line and the tick stands beside the name. Where a finger presses, its rows and cells are 44 px, 36 on a phone, whose page is drawn a quarter larger |
| Find | a field of 40 px, rows of 28; a place begins with an arrow, stands at the right or, where it does not fit, under the name, and what was typed is never cut off. Its foot says how many are shown at the left and what Enter does at the right |
| A right-click menu | what is done at once, by groups, then what is set, each with what it is set to at the right. A row that opens shows an amount as a scale with a line along its foot as far as the amount goes, which is dragged along and has places to press, and its figure with less and more beside it |
| The info view | eight cells high whatever it says, on lines of 17 px that are whole or not there. Its first sentence stands by itself, 13 px in the full ink; what follows is under it, 12 px and muted. The key that does the same is a small key beside the name, and a small arrow at its foot says that there is more |
| The foot of the browser | one muted line on what a click and a double-click do, until something is picked: then what that is, and the wave of what is heard. A low pane leaves the line out. Last, how loud its rows are heard and whether a click plays them |
| The status bar | one cell of 20 px, its controls as high, no edge, 12 px words, a step quieter than full ink until the pointer is on them; 20 px between its groups, which are what is done to the piece, what plays it, the app itself and what shows. Under 1240 px the switch of the computer's keys is its sign alone |
| A strip of the mix | two columns under its name: what is set (pan, the fader and its figure, EQ) and what is heard (mute, solo, the meter and its peak, Comp), and a line across both for the way into its chain: the word, a chip in the colour of each effect's plate, and an arrow. A chip gives way to a number where there are more than fit. The figures of the scale stand on the Master alone, which has its peak at its head |
| A strip that is not heard | its name and its figures muted, its meter faded, its sign whole; mute and solo are in full ink always |
| The level of a channel | in dB to a tenth, −∞ at its foot, and a number typed there is read as dB: the faders of the strips, Master gain, and Level on the Mic and on the Second input. A fader that stands in two places says one figure in both: Master gain in the Master's chain and the fader of the Master, Level on the Mic and the fader of the Mic. The room for the figure is that of the longest, so the line beside it keeps its length under the hand (`LevelSlider`). What a piece keeps, and what an agent reads and sets, is the factor. A stroke's own level, in the row of the tools, is a number field in dB from −36 to +6, and writes a tenth only where there is one |
| A block that a low bar cuts | no scroll bar: it fades at the end that has more (`data-cut`, from `list-fade.ts`), and not where its action and its Keep stay in sight. The groups of the input, the list of the ways of Record, and the controls of a way. A way that is gone into is 380 px wide on every page but a phone's, and 220 in a bar that has under 380 itself; its list gives way to 220 where the chain asks for the room. Where the two do not fit beside the input the bar moves along until the way is whole, also when the Mic comes up with a way open, and goes back when the way is left, unless a hand has moved it since |
| The time | minutes and seconds, as on the ruler: 22 px in weight 300, its hundredths muted, the length after it 13 px and muted |
| Type | 13 what is read and pressed, 12 a name beside a control and a figure, 11 a hint, a unit, a count and a key, 18 a title, 22 the time, 28 the name of a chord on its card, where it fits |

Nothing in the frame is under 11 px. The plates of effects and instruments,
the perform deck and the hand keep their own sizes. A window's cell is still
20 px: a bar is two of them.

## How a thing is on

| State | Look | Where |
| --- | --- | --- |
| Chosen, one of several | filled with the accent (`--al-accent-fill`, words in `--pro-on-accent`) | the tool in hand, a value of a segment in the bottom bar, a value in a menu, the row in hand, the name of the strip in hand (with a line of 1 px in the same colour round its column), Play while the piece plays |
| Chosen, where many are chosen at once or something beside it is filled | a part of the accent (18 % of `--al-accent-fill` over the segment's own ground), words in `--pro-text` | a value of a segment in a panel (Settings, Export, Publish), the size of a stroke |
| Chosen, and it is a place | the accent's soft ground, words in `--al-on-soft` | where a list of the browser looks (Factory, Made), where a pick goes (Onto Keys), the three parts of the Visuals tab |
| Chosen, and it stands for nothing done | lifted (`--al-press-row-chosen` on a row of values, `--al-press-chosen` elsewhere), words in `--pro-text`, weight 500, by `data-neutral` on the option | All in a scope, Never in Age, Off and None in a row of values, and how the Mic stands until it is touched: Stereo, With effects, Keep |
| Set to its usual value | words in `--pro-muted` in a menu, and on the ground of what is pressed half-way from there to `--pro-text`; a slider's fill and its figure in `--pro-muted`, still read at 4.5 to 1. What was changed is in full ink, and a slider that was moved in the accent. By `data-usual` on the control, and for a list and a slider by one rule in `base.css`, wherever they stand. The four lines of Randomize keep their sound's colour, fainter until they are moved | the tuning, a level at 0 dB, the Master's at −1.9 dB, where a new piece has it, a pan in the middle, Depth at 100 %, the lists and the sliders of the browser and of a block of the chain, what a menu's row is set to |
| A switch that changes the sound or what is in hand, on | the accent's soft ground, words in `--al-on-soft` | Loop, Piece, Agent, the effects of a strip |
| A switch that sorts a list and hides nothing of it | a tick with its word, at the right end of the row of chips, away from the choices that narrow the list; on a phone under them, where the two do not fit on one line | Fits a sound first, Show what plays |
| A card that can be pressed | the pressed ground, as everything that is pressed, and no edge; the one in hand has the accent, the one that sounds a part of the colour of the Keys | the four chords |
| A switch of the view, on | its ink in the accent (`--pro-accent`), no ground; off, its ink is muted. By `data-view-switch` | Browser, Play on click, Follow, Info, Computer keys, Focus, Perform, Mix |
| A tab | a line of 2 px in the accent under it, weight 500 | the browser, the bottom bar |
| A page of a panel, chosen from a list at its side | the pressed ground (`--al-press`), words in `--pro-text` | Settings |
| The row Enter goes to | filled where Enter does it, in a part of the accent where it is only shown where it is done | Find |
| Its panel is open | lifted (`--pro-raised`) | File, Export, a list's button |
| Solo, mute, record | yellow, orange, red, whole (`--pro-solo-fill`, `--pro-mute-fill`, `--pro-record`) | the strips, the transport, the takes |
| Under the pointer | `--al-press-over` on what has a ground, `--pro-quiet-over` on what has none. A quiet word at the end of a row, such as a count or a key, gets more ink there and never less | everything pressed |
| The keyboard is on it | a ring of 2 px inside its edge, in the accent; on what is filled or on, in the ink of its words and a pixel further in | everything pressed |
| Off | words in `--pro-off`, whole and not faded, at 3 to 1 or more; a sheet, a menu and a picker have a lighter ground and give it an ink of its own (`--al-off-raised`). A sentence to be read is never in it | everything pressed |
| On, and out of use now | the box lifted (`--al-press-chosen`), its tick and its word in `--pro-off`, never in the accent | every tick, such as Hear myself while the input is off |
| It can be given a key or a controller | a dot of the accent at its right-hand corner; once it has one, an edge in the accent and its key; the one in hand, a ring of 2 px that stands off it, so what is on is drawn as ever | everything pressed, in a map mode |
| Something is on behind More | a dot of the accent on More | the two bars |
| Waiting, or it failed | the edge and the word in `--pro-danger`, with a sign before it | a field, a line of a panel |

The accent fills nothing else. A sound's own colour is on its glyph, its
stroke, its tab, the top of its strip, the wave of its preview, the line of its
chain, the pictures of its ways and the lines of Randomize; the Keys and the
Mic have theirs on their lamps, notes and meter, and the Mic on the signs of
Record too. In the list of samples a sound that is on the field has a short
stroke of that colour in its glyph's place, with a thin ring in a darker shade,
so a pale one is seen on paper.

A round chip narrows the list, and a square button makes something. So the five
kinds of sound that the plus of Samples opens are buttons in the colour of what
they make, called what the chips under them are called: three to a line and two
under them, each line in equal parts, and all five on one line in a browser
dragged to 380 px. The search line of a list says how much it searches and of
what (Search 26913 presets), or in Effects, which looks through both, Search
effects and presets. An empty answer says what was looked for and in what (No
"zzzz" in the presets.).

A preset and an effect have their plate in the browser's lists as small as a
letter (`plate-mark.tsx`), in the colours the plate has at the bottom of the
page, and a chain has the pedals of its effects there, one behind the other.
What they are is always said in words too. A run of presets of one instrument
says its name on the first and on every eighth after it, and each says it in
hand. A chain's row names its first effect and how many more there are, and
all of them in a browser dragged to 440 px; they are in its tooltip and in the
info view too, and at the foot once the row is picked.

One place has one name. The tab, the list of chains, the pickers, the browser's
Onto and the Push say Sound for the chain of the sound in hand, beside Keys,
Mic and Master; where every painted sound is meant together, as in the column
of what arrives at the Master, the word is Sounds. A stroke is what is on the
field, and Strokes names nothing else.

`pro-tokens.test.ts` works the colours out in all nine schemes and fails a word
under 4.5 to 1 on any ground it stands on, an edge under 3 to 1, two of the
four fills that are too near each other to be told apart, and a ground of what
is pressed under 1.14 to 1 on what it lies on. That ground is a help to the
eye and not what a control is known by: its word or its sign is, at 4.5 to 1.

## What is an element of Pro UI, and what is not

A slider, a knob and a fader in the frame are Pro UI's elements. They bring
Shift for fine, a double click for the usual value, a number that can be
typed, and arrows. The wrappers keep what the page needs of them: React owns
the value, one gesture is one step of undo, the test id, the info entry and
the key and MIDI mapping are on the host, and the keyboard goes back to the
page when the pointer lets go (so Space plays, and the tools' keys work).
Delete and Backspace still put that control back, until the next press or the
next other key; the stroke in hand stays. That is so after a finger's drag too,
and after one that Escape called off, wherever the pointer is by then. A number
that a press opened to be typed gives the keyboard back with Enter or Escape
too; one the keyboard opened keeps it. A gesture on a control that ends where it
began, as one that Escape calls off does, leaves no step of undo. What an agent
or a controller does while a hand holds a control is a step of its own, and
stays when the hand calls its own off. A wheel turns only the one that has the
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

The status bar has no More. Its hint gives way, then the words of the way to the
Mac app. A piece read by BPM puts the tempo's group there, so in a window under
960 px the computer keyboard's switch, Key Map, MIDI Map and the load are cells
of the top bar instead, among the first to go behind its More (`mapsInTopBar` in
`app/frontend/pages/live/index.tsx`), and Perform and Mix stay in view. While
the agent's line stands where the hint does, a window under 1200 px has no way
to the Mac app in the bar, and in little room the line drops its name: Stop and
Undo are whole at every width.

The tools stand still whatever is picked. Their names and their keys go by the
width of the row alone (`TOOLS_SHOW_FROM` in `tool-ranks.ts`, written on the row
as `data-shows`), and the one that is chosen is no heavier than the rest. Where
they have no names, a screen that is touched has the chosen one's beside them.

The name of the stroke in hand is whole in the tools' row until the fades,
Duplicate and then Mute are behind More, each of which is on the stroke, in its
menu or on a key as well. Only then is it cut, down to a few letters. With
Duplicate away the boxes of the numbers let go of the room beside their figures:
the edge of a number stands 4 px from it.

A note under the top bar that is a sentence turns where the page is narrower
than it, up to three lines, since what it came to say stands at its end.

The tabs of the bottom bar are whole on the smallest phone too. Under 460 px
the meters leave them while the bar is open, since what they show is in it, and
the list of the channels takes what the tabs leave.

Size in the tools' row is the size of the stroke in hand with Select, which it
shows and changes, and the brush's with Paint.

What the page has to say hangs under the bar as notes, at its right, and goes
when it is done (`.al-toasts`). Two notes stay until they are answered: the
offer of another station, and what a piece holds that this build does not. They
stand on the field's foot.

## What was checked, and where

Everything below was seen or measured in headless Chromium on Linux, with a
software WebGL, on 20 and 21 December 2026.

- **The states of the page**: the start, a piece of eight strokes, each tool,
  each tab of the browser and of the bottom bar, every panel, menu and picker,
  the Perform deck and focus mode, at 1280, 1440, 1600, 1680 and 1920 px, at
  widths between 768 and 1180 px, and on a phone (360, 375 and 390 px upright,
  844 by 390 on its side). Words were scanned for a size under 11 px, for a
  letter that is cut off, and for two that lie over each other.
- **The nine schemes**: the colours are worked out in a test for each
  (`pro-tokens.test.ts`), and the page was looked at in each.
- **How long a frame takes**: with eight strokes playing, by
  `script/perf/bench.mjs`, three times each on a machine that did nothing
  else, the page from before the look beside the page with all of it: the work
  of a frame was 4.5 to 4.8 ms before and 4.6 to 5.1 ms now, 8.6 to 9.6 and 8.9
  to 9.8 ms for the slowest of twenty, and the main thread was busy for 27 to 29
  and 28 to 31 % of the time. Both played at 60 frames a second, with no frame
  left out.
- **What the page weighs**: the script it asks for as it opens went from
  8,137 to 8,344 kB (2,522 to 2,602 with gzip) and its style from 432 to
  638 kB (73 to 97 with gzip).
- **The tests**: `npm run check`, the 14,035 tests of `npm test` in 570 files, the
  standalone build, and the desktop shell's tests: 557 of the plain ones, with
  one skipped that asks for a user who may not write everywhere, and 123 of
  the launch file, whose groups that need the plug-in host were skipped, as it
  was not built there.
- **Both bars in a narrow window**, in Chromium on a standalone build handed an
  account, an agent that answers from a script and the way to the Mac app, by
  time and by BPM with the longest grid (`1/16T`), from 1280 down to 720 px,
  with the hint, with the agent's line at work and with it done: neither bar
  holds more than its width, and the middle of every control it shows takes a
  press. By BPM at 900 px Key Map was turned on and off from behind More with
  the pointer and with the keyboard alone, and the panel of CPU, open while the
  window was drawn from 1000 to 720 px, hung from More.
- **The tabs of the bottom bar on a phone**, in Chromium on the standalone page
  at 390, 360 and 320 px with each place open: Mix, Sound, Keys and Mic are
  whole beside the list, and the middle of each takes a press. No phone was held.
- **MIDI Map with nothing connected**, there too, with a stand-in for the
  browser's MIDI: before it is asked, while it asks, refused, granted with no
  controller, and with one. The panel says one thing in each and offers Connect
  MIDI where a press can do something. No real controller was plugged in.
- **The buttons of Make**, there too, in a browser from 219 to 559 px wide:
  three and two to a line, and five on one from 380 px, each word whole. One was
  pressed with the keyboard alone and the sound it made was in Made.

What was not tried: Safari and any other browser than Chromium, the window of
the Mac app on a Mac, a real finger or a pen (a touch was sent by the browser's
own emulation), a screen reader, a computer with a graphics card, and the page
as Rails serves it to somebody signed in.

What is known and left:

- A press on the field that shuts a channel's panel, a picker or a context menu
  still does there what it would have done; one that shuts More or a panel of
  a bar does nothing else.
- At 1280 px a drag of Depth reaches 67 of its 101 values by whole pixels. The
  arrows and a typed number reach each one.
- With 844 by 390 px and the bottom bar open the field is 59 px high.
- Ctrl or Cmd with F does nothing in the Visuals tab.
- A hand's bar in focus mode and the Perform deck keep the look they had.
