# Sing it in: notes or hits from the voice

Hum, whistle or sing into the live input and the line becomes notes on the
loaded instrument. Switch to hits and mouth sounds become short slices of
your own voice, on the grid. Either is kept as paint the way Keep keeps what
was played.

## Where it is

The **Mic** tab of the bottom bar, in its **Record** block, beside **Live
input**. The block shows a list of the ways of recording, a row for each;
**Sing** is the first. A press on a row shows that way's controls in the
list's place, with **Record** at the head as the way back to the list. Going
back, or into another way, only changes what is shown: Sing goes on
listening, with a mark on its row. A way joins the block by an entry in
`pages/live/record-modes.ts` and files of its own.

Where the page is too narrow for the whole Mic chain the list of the ways gives
way: it is 220 px wide in place of 380. Sing's controls have the 380 once Sing
is gone into, and the bar moves along until all of them are in it; on a phone,
and in a bar that is itself under 380 px wide, they keep to 220. In a bar too low for them they scroll, and fade at the end
that has more. A note that says why a way did nothing stands over all of that
way's controls until its Close cell shuts it, so it is read whole
(`record-mode-note.tsx`; `layout-check.mjs` with the project's files
measures both).

- **Start listening** switches listening on and off. On, it asks for the
  live input if it is not on yet. Nothing else opens the microphone: Keep
  never does.
- **Voice**, in the Play block of the Keys tab, is the same switch shown
  where the Keys are played: the tick under Computer keys, MIDI and Push,
  beside Set up inputs. On, Sing listens for a voice with its notes playing,
  whatever it was last set to hear; off stops the listening. The chain of
  the Keys stays up. If the microphone cannot be opened, the Mic tab comes
  up on this block, where Sing says why. The sheet behind Set up inputs has
  Voice as a part of its own, with **Set up Sing**, which closes the sheet
  and brings this panel up. A remote has no Voice: the microphone is the
  main station's.
- **Keep** keeps what was sung in the last pass of the loop.
- **Set** picks which of Sing's settings show: **Notes**, **Feel** or
  **Moves**. On a low bar it is a list.

Notes:

- **Hears**: **Voice** or **Hits**, what is listened for.
- **Notes** (Voice): what a sung note is pulled to. **Free** is where it was
  sung, between two keys too; **Keys** the nearest key of the keyboard;
  **Key** the nearest note of the piece's key (the Key in the Play block of
  the Keys). In Hits the row is the grid a kept hit moves to: Free, 1/8, 1/16.
- **Kept**: **Keep my voice too** keeps the voice itself beside the notes, as
  an Input take, and has Keep and Record in the top bar take the microphone
  as ever. Off, as it comes, the microphone is in no take while the voice
  plays the Keys (see "The microphone is not recorded" below).

Feel:

- **Pull**: how far a note goes to what Notes says, 0 to 100%. At 50% a note
  sung a fifth of a semitone flat of its key plays a tenth flat.
- **Time**: Free, 1/4, 1/8 or 1/16. With a step picked and the piece
  playing, a note sung ahead of its nearest step waits for it; one sung
  after its step plays at once. In the narrow panel it is a list.
- **Tight**: how far a note goes to its step, or a kept hit to its grid.
- **Follows**: **Quick**, **Even** or **Steady**: how readily a turn of the
  voice is a new note.
- **Loud**: how much how loud you sing sets how loud each note plays. At 0
  every note plays at one level; at 100% the softest is 24 dB down.

Moves:

- **Vowel** and **Loud** each have a bar that shows where the voice stands
  and **Pick a knob**: every knob and fader that has a position has a dot at its corner,
  and the one that is clicked is moved by that source from then on, from
  where it stands to the top of its travel. Two lists beside it set another
  range; × takes it off. **Add a filter** puts a low-pass on the Keys and
  gives its frequency to the vowel in one press.
- **Vowels**: the two vowels a knob goes between, O and A at first.
  **Learn** takes them from the voice: hold the one, then the other.
- **Plays**: with **Play notes** off the voice plays nothing and only moves
  its knobs, for shaping a sound the hands play.

The display shows the last six seconds: the pitch as a thin line, each note
as a bar once it has settled, each hit as a tick at one of three heights.
Under it the panel says what the voice plays.

Wear headphones. With speakers, the instrument is heard by the microphone
and sung back in.

## On a phone

Sing is where it is everywhere, and a phone gets there by presses: the app
opens in focus mode, so **Leave**, the bottom bar's **Mix** tab, the arrow at the
foot of the Mic strip, then a swipe along the chain past Input to **Record**. On its
side a phone shows Record without the swipe. A press anywhere in a Record
panel that the edge of the bar cuts brings the whole panel into the bar.

What is different under a finger (`(pointer: coarse)`):

- Nothing of Sing that is pressed is narrower than 40 px in the narrow
  panel: the choices' cells, the lists, Pick a knob, Learn. Time's four
  steps do not fit as cells that wide, so there a list picks the step.
  **Sing** and **Keep** stand in a row 40 px tall, the kit's finger size
  (`lm-finger`), and so does a row with a fader (Pull, Tight, Loud), whose
  track takes a press anywhere in that height. While Sing listens, what it
  listens for (Hum, sing or whistle) is said between **Stop** and **Keep**
  in that row, on two or three short lines, and not on a line of its own
  under them: switching Sing on moves nothing below, and **Keep my voice
  too** stays whole over the panel's foot. With a phone on its side
  the panel is six rows low: Sing closes up by a few pixels there, so that
  the drawing of what is heard is whole above the foot of the panel. In a
  bar as low as that the rows run on in one line without their names, but
  a row with a fader stays a line of its own with its name, and under the
  row of **Sing** and **Keep** there is room for one whole row of 40 px. In
  a bar with less room than that the two scroll with the rest.
- With the phone on its side Feel and Moves are four lines to scroll
  through, each a finger tall, and no drawing (it is the Notes side's):
  on Feel three lists on one line (the side, Time, and Follows, which is a
  list there) over Pull, Tight and Loud, each under its name; on Moves the
  side and Play notes, the vowel's knob with **Filter** (Add a filter by
  its one word), the loudness's knob, and the two vowels with Learn. A knob
  that has its range takes a line more.
- On any low bar, with a mouse too, a knob the voice moves keeps its name
  and stays one thing, and so does a fader: side by side with the choices a
  fader was a few px wide, and nothing said which of two knobs was the
  vowel's. With a mouse the same four lines are 20 px each, and fit a bar
  six rows low with nothing to scroll.
- The two ends of a knob's range are a number each, 58 px wide: "43.4%"
  stood against the arrow of its list at 52.
- The microphone is asked for with **echo cancelling**, and with the rest of
  the browser's voice processing off. A phone's speaker stands beside its
  microphone: without it the instrument that a sung note plays is heard by
  the microphone, read as that same note, and held for as long as it rings.
  This is for every use of the live input on a touch screen, not Sing alone.
  It is the default and there is no switch for it: with headphones on a
  phone the echo cancelling is not needed, and still on.
- A microphone that is refused says what to do there: load the page again
  and allow it when asked, or allow the browser the microphone in the
  device's settings. A browser that has no microphone to ask for (a page not
  on https, a page shown inside another app) says to open the page in the
  phone's own browser.

What was there already and is relied on: the sound starts on the first press
anywhere (`use-audio-start.ts`: every press asks a context that is not
running to run, and so does coming back to the page, which is what a phone
needs after a call, a screen lock or another app has interrupted it); the
microphone is asked for from the press on Sing; Sing's capture is told which
frames it missed and drops what it had half heard.

How long a pitch has to stay put before it is a note is counted in seconds
(`SING_SETTLE_SEC`), so it is the same whether the device runs at 44.1 kHz,
48 kHz, or the 16 kHz of a headset over the air.

Assumed, from what is written about Safari on iOS and not from a phone:
that it gives a page an `AudioWorklet` and `getUserMedia` (iOS 14.5 on, over
https), honours `echoCancellation`, ignores the `latency` constraint it does
not know, and reports an interrupted context through `statechange`.

Nobody has tried any of this on a phone. `sing-phone-check.mjs` with the
project's files walks the whole way in headless Chromium at 390 × 844 and
844 × 390 with touch, a phone's user agent and a stand-in microphone: the
taps and the swipe, the notes heard, the instrument sounding, Keep making
its takes, the boxes of the panel, the refusal read whole. That is Chromium
at the size of a phone, not Safari. It cannot show: what the phone's speaker
does once the microphone is open (quiet, or the earpiece); how much of the
instrument the echo cancelling leaves, and what it does to a sung pitch;
how late the notes come; whether the microphone comes back after a call or
a lock without Sing being pressed again; a headset over the air.

## Voice

The pitch is read about 86 times a second (`app/frontend/audio/pitch.ts`,
between 70 and 2500 Hz). A note begins when the pitch has stayed within
half a semitone for about 60 ms, holds through vibrato and small drift, and
ends when the voice has stopped for about 60 ms
(`app/frontend/audio/sing-notes.ts`). A slide between two notes is nobody's
note.

Each note plays the instrument live, so it is heard, drawn on the field as a
ghost with its notes, and held by Keep's buffer as keys playing. **Keep** in
the panel makes it a `Keys N` take. The instrument comes in a moment after
the voice, because the pitch has to settle first; the kept stroke is moved
earlier by that much, so it lands where the line was sung.

A sung note that stands on a key plays under that key's name, so it shares
its voice with the same key held down or latched, and with a chord that
holds it: each of them holds the note for itself, and it sounds until the
last has let go (a chord that moves on does not end a note still sung, and a
sung note that ends leaves the chord its own). One between two keys has no
key to share with: it plays under
a name no key has, with its pitch to the cent (`TUNED_NOTE_BASE` in
`audio/play-tools.ts`), which is what lets Free and a Pull under 100% sound
between the keys. The pitch is taken when the note begins and held: the
engine has no way to move a note that sounds, so a slide is a new note once
it has gone more than half a semitone. A hosted plug-in under the keys plays
the nearest key.

A note that waits for its step sounds that same moment after the step
(64 to 84 ms over the headless runs), as every sung note sounds that much after
the voice; Keep takes the moment off again, which puts the kept note on the
step. A note sung after its step cannot be moved back. The steps are the
timeline's, so the wait follows the tape's speed. A voice sings one note at
a time: of two notes sung into one step the later one sounds, and a note
that still rings out its wait ends as the next begins. A change of the mode
or of Follows drops a note that still waits.

## The microphone is not recorded while the voice plays the Keys

A voice that plays the instrument is a way of playing it, as a keyboard is:
what is wanted on the field is what the instrument played, not the humming
that played it. So for as long as Sing is on, hears a Voice, has Play notes
on and Keep my voice too off, the microphone itself is in no take:

- **Keep** in the top bar, set to what I played, holds the notes the instrument
  played and no longer the microphone beside them. No Input section is drawn
  on the field, and Keep makes `Keys N` takes alone. Pointed at Input, Keep
  was asked for the voice and still holds it.
- **Record** (F9) records the Keys in place of the live input: after the
  instrument's effects and level, where Keep hears the keys. The take is
  moved earlier by the moment the notes come after the voice (the time the
  pitch took to settle, and the input's round trip), so it lands where the
  line was sung. The record button says "Record what your voice plays" then.
  While such a take is recorded Keep does not hold the keys as well, as it
  does not hold the input while the input is recorded.
- A change under a recording (Voice ticked or cleared, Keep my voice too,
  Play notes, Hears) ends the layer in hand on that frame and the recording
  carries on with a layer of its own, as it does when the playhead is moved
  (`LoopRecorder.retake`), so no layer holds some of each and each is placed
  by its own delay.

Before this, with Sing on, Keep from what I played held both the notes and the
microphone, drew both on the field and kept both (`Keys N` and `Input N`),
and Record recorded the microphone and none of the instrument. Only Keep in
this panel left the voice out.

What it does not change: **Hear myself** on the Mic tab (the microphone is
heard or not as that switch says), the other ways of recording that listen
to the input (Tape from the input, Open window, Freeze, Instrument), Hits
(the hits are the voice), and Play notes off (the voice only moves knobs, and
the microphone is kept and recorded as ever).

With a second input device beside a first, the voice is on the second
(`docs/two-inputs.md`). While it plays the Keys and is not kept too, the
second device is taken out of the Mic channel, over a few milliseconds, so
the first is heard, kept and recorded as ever, without the voice. It is not
heard through the channel then either; a voice over is, and Keep my voice
too puts it back.

In the code: the page tells the engine (`LiveEngine.setVoiceOnly`, from
`use-sing.ts`), which holds the input's keep buffer, points the take
recorder at the Keys (`takeSource`) and shuts the second device's way to the
channel. `voiceTakes` in `use-sing.ts` is the same rule for what the page
and an agent say (`set_sing`: `playsKeys` and `microphone`; `set_recording`:
`records`).

## The voice as a controller

Beside its notes a voice has a loudness and a vowel
(`app/frontend/audio/sing-expression.ts`, `vowel.ts`), each a value from 0
to 1 read with every window of the pitch.

- **Loudness** is measured against the voice itself: the loudest it has been
  lately is the top, and what is sung is placed in the 30 dB under it, so a
  microphone on a desk and one at the lips both reach from soft to loud.
- **Vowel**: the two lowest resonances of the mouth are read from the
  spectrum's envelope between the harmonics, and the sound is placed between
  the two vowels that are set, by where it stands between them on the Bark
  scale. The middle of the last five readings is taken and smoothed over
  70 ms. Above about 480 Hz the harmonics are too far apart to tell a vowel,
  and the last one read is held.

What they move is a control surface of its own (`audio/voice-map.ts`,
`use-voice-map.ts`), kept in the browser beside the keys' and the
controllers' maps (`ambient-live:voice-map`): each source is a fader whose
position a knob follows over the range it was given, as a knob of a MIDI
controller would. A move is said at most every 25 ms and a 127th of the
travel at a time; the knob stays where the voice left it and is saved there
with the piece. Where the voice puts a knob is no step for undo, and does not
take redo away: a sung line would otherwise fill the history (500 steps) and
push every edit made by hand out of it. Undo goes to the last thing done by
hand, the filter that Add a filter added among them.

A button has no position and a switch (mute, solo, the microphone's monitor)
only two: neither can be picked. A knob that is no longer in the piece (its
effect was removed) moves nothing: its row reads as one with no knob and
says that the knob is gone, Add a filter is offered again, and a × forgets
it (`gone: true` under `moves` for an agent, which `unmap_voice` takes off).
Left alone the mapping waits in the browser, as a controller's does, and is
the voice's again when an undo brings the knob back; an effect added later
that is given the same id is moved too, which is why it stays in sight. Add
a filter adds one filter: while the vowel moves a filter on the Keys it is
not offered, and an agent that asks is told so. Learn takes a vowel only
while it is being sung, not from the tail of a note: a reading counts as
sung for about 140 ms, so a held vowel that loses its pitch for a moment is
still held, and a silence ends it at once. On a remote station Sing is
refused, and so is this.

By hand, the two lists beside a source set the range of its first knob, and
× takes every knob off the source; an agent sets and takes each one by name.

## Hits

Each mouth sound is found as an onset and sorted by how bright it is: low
under 800 Hz, high from 3200 Hz, mid between
(`app/frontend/audio/sing-hits.ts`). Nothing plays as it is sung. **Keep**
cuts a short slice of the voice at each hit (0.18 s low, 0.11 s mid, 0.06 s
high, each faded out), sets the slices in silence where the hits fell or on
the grid, and keeps the phrase as one take, `Hits N`, with its stroke where
it was sung.

## What is and is not saved

A kept phrase is a take and a stroke like any other, so it is saved, undone
and exported as they are. The piece carries nothing new. Sing's settings are
remembered in the browser (`ambient-live.sing`; what was stored as Snap is
read as Key or Keys, and as the hits' grid), and so are the knobs the voice
moves (`ambient-live:voice-map`). Sing itself is off whenever the app opens.
A filter that Add a filter put on the Keys is an effect like any other and
is saved with the piece.

An agent has `set_sing` (every setting, Learn, and what is heard: the notes
with how loud each was, the loudness and the vowel now, the two resonances),
`map_voice` and `unmap_voice` for the knobs, `keep_sung`, and
`set_record_mode` for the cells.

## What was checked

Unit tests beside each module, and a headless run with a stand-in microphone
(a hummed line with one flat note; thumps, hisses and clicks): the notes
heard, where the kept stroke lands, what it plays, six slices on the grid.

For the settings and the voice as a controller, `check-sing-voice.mjs` with
the project's files, in headless Chromium on the built app. The microphone
is a made voice: a buzz at a pitch through the resonances of a mouth.

- O held, opened to A over two seconds, A held: the vowel reads 0.05, rises
  without a step back, and reads 0.98; the filter Add a filter put on goes
  from 454 Hz to 4.7 kHz with it, and the instrument is three times as
  bright above 1.5 kHz at A as at O. With Play notes off the output is
  silent and the filter still opens.
- A note sung at 65.80 (a fifth of a semitone under F sharp) in C major
  plays at 65.80 Free, 66.00 on Keys, 65.90 on Keys at 50%, 65.00 on Key,
  65.40 at 50%, 65.60 at 25% and 65.80 at 0%, each to the cent.
- A swell of 30 dB takes the loudness from under 0.1 to 1 without a step
  back, and the Keys' fader over the range it was given.
- Notes sung 20 and 10 dB softer than the loudest play about 14 and 5 dB
  softer with Loud at 100%, about 8 and 3 dB at 50%, and at one level at 0.
- With Time on 1/4, the notes sung ahead of a step sound together, 64 to
  84 ms after it from run to run, and none in the quarter before a step; kept and played back,
  they are within about 10 ms of their steps.
- After six seconds of a voice moving a filter and a fader in turn, the
  first undo takes away the filter that Add a filter added and the second
  an edit made by hand before it; redo brings both back, and the filter is
  the vowel's again. Asked for a second filter, it adds none and says why.
- Learn takes two vowels that are on no list to within a quarter of a Bark,
  and after it the one stands at 0 and the other at 1.

For Voice in the Play block and what Keep and Record take while a voice
plays the Keys: `check.mjs` in `/mnt/project-files/ambient-live/voice-plays-keys/`
(with `two.mjs` and `wander.mjs` beside it), in headless Chromium on the
built app. The microphone is a made voice sung a little off the keys (61.4,
64.4 and 66.6, which C major pulls to 60, 64 and 67) and the instrument is
a sine, so the voice and what it plays are told apart by pitch and by
harmonics.

- The tick is Sing's own switch: lit by a press, by Sing's switch in the
  Record panel and by an agent, and out on Hits; a press from Hits puts Sing
  on a voice with its notes. With no microphone the Mic tab comes up on
  Sing, which says why.
- Keep, on what I played, holds one section of the Keys with its three notes and
  nothing of the input, draws no Input section and makes `Keys 1` alone.
  Pointed at Input it holds the voice.
- Record's take plays 60, 64 and 67 as a sine and nothing at the pitches
  that were sung. With Keep my voice too it plays the voice, at 61.4, 64.4
  and 66.6 with its harmonics.
- A change under a recording gives two layers: the note before it is the
  instrument's, the notes after it the voice's, and the first is not there
  a second time.
- Where a take lies, read inside one pass: with Hear myself on, where each
  sung note comes in is read at the output while the pass is recorded, and
  the take is then played alone. Over three runs of 18 notes a note of the
  take began from 73 ms before to 92 ms after where it was sung: 2, 29 and
  33 ms after on the whole. Sing knows each note a different while after it
  began and one number moves the whole take, so the notes are not all on
  the mark.
- A recording begun before any note was sung is placed by the delay Sing
  expects. Over seven runs its notes lay up to 0.2 s late, the first one
  mostly the latest, and 0.05 to 0.11 s late on the whole: in the first
  pass after Sing comes on a note is known later than the delay Sing
  expects, here at least, the page being busy with the switch and the
  recording.
- Two different passes cannot be laid against each other more closely than
  a tenth of a second in this rig: the made microphone slips against the
  app's clock, by 114 ms over six passes (`wander.mjs`). So nothing above
  compares one pass with another.
- A voice on a second device (`two.mjs`, made devices at 300 and 700 Hz):
  while it plays the Keys the second device is 164 dB down in the channel
  and in a take, the first is as loud as it was, and Sing still hears the
  second. With Keep my voice too, and with Sing off, it is back as loud as
  it was, and a take holds both.
- At a phone's size (Chromium with a phone's viewport and touch: not
  Safari, and not a phone), upright and on its side: the tick is
  whole, under nothing and over nothing, and a tap switches Sing on with
  the Keys' chain still up. That was seen while Voice stood in the row of
  Computer keys, MIDI and Push. Since then it has a row under them with
  Set up inputs, and the tap has not been tried again there.

Not checked: nobody has listened to it or sung into it. The thresholds were
set against synthetic tones and noise, not a voice in a room. A made vowel
has clean, steady resonances; a real voice has breath, a room and a
microphone in it, and vowels that differ from one singer to the next, which
is what Learn is for and what only a voice can show.
