# Fingers: the glass, and controllers that feel a hand

A key says one thing when it is struck: how hard. A finger that stays on it says more, and three things of it
are heard while the note sounds, each for that note alone:

- **Bend**: along the keys. In semitones off the note, and in the tuning the keys are in, their own or the
  piece's ([tuning](tuning.md)): it starts from the tuned pitch of the note, and a bend of one key lands on
  the pitch the tuning gives that key.
- **Press**: how hard, or how flat, the finger lies. 0 to 1.
- **Slide**: up and down the key. 0 to 1, resting at 0.5.

They come from the glass on the screen, from a MIDI controller that gives each finger a channel of its own
(MPE), and from the pads of an Ableton Push. All of them go through the one note router the keys go through
(`FingerHands`, `audio/finger-hands.ts`), so the scale lock, the latch, the sustain pedal, the tuning, Keep and
the lit keys hold for a finger as they do for a key.

**Which instruments hear it.** The built-in **Sine** does: press swells it, and slide colours it with overtones. Thirteen more do,
each in its own way: **Ensemble Poly**, **Three Waves**, **Step Line**, **Fingertip**, **Solo Cello**, **Solo Viola**, **Solo Violin**, **Double Bass**, **String Section**, **Two Gates**, **Ribbon**,
**Glow Organ** and **Struck Filters**. Each says so itself, and an agent sees `fingers` in what `get_device` answers. An instrument
that has no fingers plays the note as it was struck, and the glass says so in one line. With a note maker on
(`docs/note-makers.md`) the maker writes the notes, and none of them is under a finger. A kit is struck.

## The glass

One surface, in two places:

- **In focus mode**, under the field: **Play**, beside Draw and Perform on the bar's top edge. The handle over
  it makes it taller or lower. The row under it has play, the instrument and its presets, Latch, and the
  choices below.
- **In the Keys chain**: the tick **Glass** beside Voice in the Play block, and beside the keys in the sheet
  that Set up inputs opens. On, the glass stands in the chain, and off, the small keyboard is what there is.

What is chosen is this browser's and not the piece's (`ambient-live.glass`, `glass/glass-prefs.ts`):

| | |
| --- | --- |
| Scale | A grid of the notes of the piece's scale and no other. A row begins a fourth over the one under it |
| Every note | A grid of every semitone, those outside the scale drawn back |
| Ribbon | One long row of semitones, as tall as the glass: one slide from end to end |
| Octave | Three down to three up from where it starts |
| Rows | One to six, as many as fit. A key is never under 44 px each way |
| Settle | A finger that slid and then rests glides onto the note it lies on. On at first |
| Slide to press | Moving up from where the finger landed is the press |

**Slide to press** is on by itself until the screen has said how flat or how hard a finger lies, and goes off
the first time it does. A browser on an iPad says a finger's size at most, and some screens say nothing. The
first 6 px are the finger rolling; pressed all the way is the height of a key, and never less than 72 px or
more than 140. A pen presses with its own force either way.

**Holding on under a hand.** Ten fingers sound at once. A finger keeps its note until it lifts, wherever it
goes, off the glass too. The page neither scrolls, zooms, selects nor shows a menu from the glass, and the
field's two-finger tap does not fire there. A touch the system takes away, the page losing the front, and the
page being hidden let every note go.

**Drawing.** One canvas, drawn only while a finger lies on it or a light fades (`glass/glass-paint.ts`). What
stands still is drawn once (`glass/glass-still.ts`). The light is in the colour of the instrument, grows with the press and leans with
the bend. With less motion asked for, there is no trail and no fade.

## Controllers

- **A controller with a channel for each finger** is known by what it says and needs no setting: the message
  that lays out its zone, a bend, a pressure and controller 74 on a silent channel ahead of a note, or three
  channels with one note each (`audio/midi-fingers.ts`). Its first notes may be read as a plain keyboard's.
- **A plain keyboard** plays as it did. Its pitch wheel now bends the notes that sound by up to two semitones,
  and its aftertouch presses them, where the instrument hears fingers. A wheel or a pressure that is mapped to
  a control is that control's and bends nothing.
- **A Push** is asked for a channel for each pad. A Push 3 says bend, slide and pressure for each; a Push 2
  has pressure alone. Chords and Field on the pads are as they were (`docs/push.md`).

## How loud the Sine is

A finger that presses swells its note, so chords on the glass are louder than chords on keys. With the Sine's
Gain at 1, where it used to stand, one note struck by hand came to −8.0 dB under full scale on the Keys' strip and
three went past it. Gain is now 0.2 in a new piece, when the Sine is picked and in its presets.

| | Gain 1 | Gain 0.2 |
| --- | --- | --- |
| The measuring phrase, loudest moment | −4.4 dB | −18.3 dB |
| The same, peak | +5.4 dB | −8.6 dB |
| Three notes struck as hard as a keyboard strikes, then pressed all the way, peak | past full scale | 0.96 of it |

The middle of all the instruments on that phrase is −23.7 dB with a peak of −11.3, so the Sine is still among the
louder ones. The knob's own default is 1 as it was, so a piece from before, which says no Gain, sounds as it did.

## What is kept

What the fingers did is a line for each note and axis: `[seconds from the note's start, value]`, thinned to the
points that say it.

- **Keep** keeps the sound, with every bend in it, as before. Beside it the take now keeps its notes with their
  fingers (`TakeSummary.notes`, `audio/take-notes.ts`), for a section of up to 256 notes. They go with the take
  into a saved session, a session file and the account.
- **A made sound** may have `fingers` on its notes, and is rendered with them. So an agent can read a take
  (`get_sound`, `played`) and make the phrase again on an instrument that hears fingers, or change it (`create_sound`).
- **A latched note** stays as its finger lay when it lifted, and an export holds it so.

A piece from before opens as it did: it has none of this. An earlier build that opens a newer piece leaves the
lines aside and plays the notes plain. Stations pair by number (`STATION_COMPAT`, now 12): a remote sends the
moves of its fingers to the main station, and one from before could not take them.

## For an agent

`set_glass` has every choice above, and `set_layout` with `focusBar: "play"` puts the glass up. `bend_note`
moves a note held with `note_on`. `play_notes` and `create_sound` take `fingers` on each note.

## What has been checked, and where

- **By tests in Node**: the lines, the voices, the router and the hands (`audio/finger-*.test.ts`,
  `play-tools.test.ts`), the reading of MIDI from messages written by hand (`midi-fingers.test.ts`), the pads
  against the stand-in for a Push (`push/script.test.ts`), the keys that are laid and how a touch is read
  (`pages/live/glass/*.test.ts`), what a take, a made sound and a session keep, and the tools. In a stand-in
  for a page: the strip, the block and their info entries (`test/play-strip.test.tsx`,
  `test/glass-block.test.tsx`).
- **The instrument's core**: `script/test-engine`.
- **In headless Chromium on Linux**, with touches sent as a touch screen sends them: 1180 by 820 and 820 by
  1180, a phone at 390 by 844, and 1440 by 900 with a mouse, dark and light. One slide on the glass was kept,
  read back, made again on Sine, measured (the pitch it was struck at and the one it was bent to are both in
  it, where the same note without its line has one) and was the same after a reload.
- **What a frame costs**: with ten fingers moving, reading them and drawing them took 0.8 to 0.9 ms of script in
  the middle case and 1.4 to 2.1 ms on average, over 640 frames of each layout, twice, in that Chromium on four
  cores with a load of fifteen from other work. One frame in ten took 2 to 5 ms there. It was not measured on a
  quiet machine, and what the screen's own chip does with the drawing was not measured: there was none.

- **The nine instruments that hear fingers beside the Sine** were each slid on the glass in the same Chromium, and
  the pitch that came out followed the finger ([instruments](instruments.md#what-has-been-checked-and-where)).
  What a press and a slide up the key do on them was not measured in the app.

**Never tried**: a real iPad or iPhone, Safari, or any real touch screen; a real MPE controller; a real Push,
of either kind. How a finger's size reads there, how soon a note is heard, and how the light runs at 120
frames a second are not known. Two stations with fingers moving on the remote were not tried on two machines.
