# Sounds that keep time

Some sounds of the factory bank are written on a beat: the drum loops and
fills, listed under **Drums**, the glitch loops under **Glitch**, the bass
lines under **Bass**, the pulses and chord riffs under **Beat loop**, and
the rises and sweeps of a build, which are under their kinds (Texture, Pad,
One-shot). (A sound's kind, which its row's mark shows and the agent's
`list_sounds` gives, is still beat for most of the loops and melodic for the
sparse ones; the group is where the Samples list has it,
`audio/families.ts`. It is the kind the recipe names, at every tempo: see
"The kind of a sound that keeps time" below.) Such a sound is played at the
tempo of the piece.
Change the tempo and it follows, and a stroke of it is as many beats long as
it was.

Most of them are loops: they come round, and a stroke longer than one
repeats it. Fifteen keep time and end (six fills, four noise rises, a chord
rise, two sweeps, two reverse crashes): see "A sound that keeps time and
ends" below. Not every sound under Drums keeps time: a single hit of the
Club Kit (a kick, a clap, a hat) and the booms are written on no beat and are
as long in seconds at any tempo, like any one-shot.

Nothing on the screen says tempo or bars (`time-not-bars`): the tempo is set
in Find (`tempo 96`), by the agent's `set_tempo`, or by Ableton Link. A piece
that never touches it is at 120, where these sounds are 2, 4 or 8 seconds
long (a bass line 4, 8 or 16, a rise 2 to 16) and are exactly what the bank
ships.

A bass line differs from the loops on a kit in having pitches: it follows the
key of the piece as well as its tempo, and its strokes take chords, which a
loop on a kit does not (`chordsRefusal`). So do a chord riff and the chord
rise. One bass line, "Slow sub line", is written on no beat and keeps its
seconds like any pad.

## A sound that keeps time and ends

A fill, a rise, a sweep or a reverse crash is whole bars played once from a
bar line: the engine gives it a `bpm` and no `loopCrossfadeSec`, where a loop
has both (`endsInTime` in `audio/factory-sounds.ts`). Its end is where the
next thing starts, so played again from there it would start over where it
was written to stop. It follows the tempo exactly as a loop does (the same
render at the tempo, the same beats), and differs in one thing: **no stroke
plays it twice**. A stroke of it is never longer than what is left of the
sound from where the stroke enters it (`mostLengthSec`, `heldToSound` in
`pages/live/timeline-clips.ts`):

- The brush stops growing at the end of the sound, forward and backward,
  and the handle at a stroke's end stops there (`paintedSpan`,
  `trimClipEnd`). Shorter is a cut, as for any sound.
- **Return** on its row lays it once, from the start of the piece, where any
  other sound is laid across the whole piece and comes round inside it
  (`strokeAcross`); the row's info text says so.
- A sketch filled with one ends with the sound and keeps the part of the
  line drawn over it, as with a single hit (`docs/sketch.md`).
- Scatter, in Focus mode, lays one whole, from a bar line, with no fade at
  its end, whatever its slot (`pages/live/focus-scatter.ts`).
- The agent's `list_sounds` and `get_sound` say `ends: true` beside
  `keepsTime: true`, and a stroke asked for longer (`add_strokes`,
  `update_strokes`, a proposal) comes back as long as the sound.
- Whatever else lays or lengthens a stroke comes through
  `Arrangement.commit`, which holds every stroke the same way, and a stroke
  painted before its sound was rendered is held when the sound arrives
  (`applySourceDuration`).
- A piece that is opened went through no `commit` here. Its strokes are held
  as the piece is settled (`settledStrokes` in `pages/live/arrangement.ts`):
  when the page loads it, when a saved piece, a session file or a town piece
  comes in, in the player, and after an undo or a redo. So a file written by
  hand with a fill seven bars long opens with the fill one bar long, and
  plays it once.
- The clip a stroke is written as never repeats such a sound, whatever
  length the stroke has (`regionToClip` in `pages/live/regions-to-clips.ts`):
  the last word, should a stroke ever reach it unheld.
- Where one sound's kind is said in words (its row, its strip, its card,
  the brush), a fill is a **Fill** and not a "Beat loop", the bank's word
  for the kind it is filed with (`soundKindLabel` in
  `pages/live/family-hue.ts`). Its group is Drums, as before.

Every other sound is as it was: a stroke longer than a loop, a pad or a
single hit repeats it.

## The kind of a sound that keeps time

What is drawn and listed of a sound is read from its audio (`describeAudio`,
the engine's `analyzeSound`): its waveform, its length, its kind. For a sound
that keeps time the kind is not left to that reading. The analysis wants
four hits on a straight grid before it says beat, so swung hats, a fill that
ends in a roll of thirty-seconds or one crash in four bars read as a
texture or a single hit, and a loop that reads as a beat at 120 can read as
something else at another tempo (live-mix, `docs/factory.md`: "`sound.kind`
is right for them"). Eight sounds of the Club Kit read so at 120: two
grooves with swung hats, the swung hats, shaker and tops, the crash on the
one, and two of the fills.

So where a look of a factory sound that keeps time is taken in, its kind is
the one its recipe names (`lookAsListed` in `audio/factory-sounds.ts`, at
the two places `pages/live/use-sample-loader.ts` shows a look). Its row, its
strip in the mixer, its strokes, the brush and the agent's `list_sounds` then
agree, on the first visit and on every later one, at any tempo. What was
read is still there to ask for: `get_sound` with `analyze` gives the kind
the analysis hears, beside the kind the sound is listed as. A sketch filled
with a loop that keeps time is filled all the way, though read alone the
loop is taken for a hit (`fill_sketch`).

## What a person sees

- In the browser a loop's length is its length at the tempo of the piece: a
  4 second loop reads 5 seconds at 96.
- Neither its row nor a stroke of it says a tempo. A sound whose tempo the
  page finds in its audio says it on both (`96 bpm`); for one of these that
  would be the tempo of the piece (`shownBpm` in `audio/factory-sounds.ts`).
- A stroke of one, painted to the length of the sound, is a whole number of
  times round it. With the piece's length in whole bars and snapping on
  beats, a loop painted from a bar line comes round on the bar lines.
- When the tempo moves, the strokes of these sounds stay on their beats and
  stretch with them: start, length, where in the sound they begin and their
  fades. Every other stroke is as long in seconds as it was, as ever.
- The sound is rendered again at the new tempo, not stretched: the same
  strokes on the same beats, each drum as long as it was, and an echo set to
  a division of the beat moved with it. Until the new render is there the
  old one plays on; then it is swapped under the strokes.
- **Vary** and **Vary again** keep a loop in time: a stroke moves by at most a
  hundredth of a second, the speed is half or double time, and on a kit the
  pattern rests strokes or lets two drums change places. A fill or a rise
  stays at its own speed, since at any other it would leave its beats (the
  engine's `varySound`).
- The three kits, **Drum Kit**, **Glitch Kit** and **Club Kit**, have a
  drum or a fault on every key and not a note. **Scale** leaves them alone:
  its info text says so while one is the instrument, and every key plays its
  own drum. The page asks the engine which instruments are kits
  (`isKitInstrument`), and has no list of its own.
- **Chords** on a stroke (`docs/stroke-chords.md`): a pulse on a pitched
  instrument takes chords in turn like any sound of notes, and the audio of
  each chord follows the tempo with the stroke. A loop played on a kit has
  no chord under it: the stroke's right-click menu says so in place of the
  chords, and so does the agent.

## How it is done

- The engine marks such a sound with a `bpm` (`FactorySound.bpm`,
  `soundAtTempo`, `renderFactorySound(sound, { bpm })` in live-mix
  `docs/factory.md`). `keepsTime(sampleId)` in `audio/factory-sounds.ts`
  tells one, and a variant of one, from every other sound.
- A render is named by its tempo (`soundTempo`, `soundJob` in
  `audio/render-jobs.ts`): none at 120, so a piece at 120 keeps the renders
  and the store keys it always had, and one render per tempo otherwise.
- `pages/live/use-generate.ts` renders the loaded ones again once the tempo
  has stood still: the first change after standing still is taken at once,
  a run of changes (a drag, Link settling) is waited out for
  `TEMPO_SETTLE_MS` (300 ms). `followed()` resolves when the loaded sounds
  are at the piece's tempo, or after `FOLLOWED_WAIT_MS` (5 s).
- `set_tempo` answers after `followed()` (`host.tempoFollowed()`), and an
  export waits for it (`ready` in `pages/live/use-export.ts`), so neither a
  tool result nor a file is made of the old tempo's renders.
- Lengths the page lays strokes by come from the list, which is at the
  tempo, before the loaded audio, which may still be the old render
  (`laidDurationSec`, `knownDurationSec`).

## What a piece saves

A stroke of a sound that keeps time says which tempo its seconds are at:
`meta.paint.bpm` on its clip (`paintMeta`, `strokeOf` in
`pages/live/arrangement.ts`). Read at another tempo, its lengths are scaled
to it. No other clip carries it, and a clip without it reads as it always
did, so a piece saved before this opens unchanged. A step that changes one of
a timed stroke's lengths writes all four and the meta together, so undo never
puts a length back without its tempo.

A build from before this has none of these sounds and none of the kits: a
piece that uses one, opened there, has a stroke of a sound it does not know,
as with any sound added to the bank since that build. No build had the
sounds that end and let them repeat, so no piece saved by the app holds a
stroke of one longer than the sound; a piece written elsewhere that does is
held as it is opened (above). A remote of this build holds its own strokes
in `commit` before it sends an edit; one of a build that repeats any sound
could send a fill made longer, and the main station holds it as the edit
lands (`applyFrom` settles the piece then, and what put it right goes out to
every remote with the edit). A remote holds the piece as the main station
gave it and settles nothing itself.

## Measured, and not

Measured in tests: the same strokes on the same beats from 60 to 200; each
loop rendered at 96 is its length to the frame, at the bank's level, and
meets itself at the seam; two loops laid side by side land together (the
latency of a tape or a look-ahead device is taken out of the start); the
strokes of a piece keep their beats across a tempo change and an undo, and
a tempo that is taken back leaves a stroke and its sound as long as they
were before it was set.

Measured in tests for the sounds that end: a stroke of each of the fifteen,
however it is laid or lengthened (the brush, the handle, Return, a sketch,
Scatter, the agent's tools, a commit of any kind), is no longer than what is
left of the sound; it stays so, on its beats, from 60 to 174; a stroke
laid before its sound was rendered is held when the sound arrives; and a
piece opened with a fill written seven bars long has it one bar long, its
clip not repeating, as has a main station given such an edit by a remote,
while an upload, a made sound, a take and a sound of a pack's number repeat
under a longer stroke as before.

Measured in the built page, headless Chromium, 2026-10-11, at 120, 96 and
126, with the Master's limiter off: a groove, a layer of hats, a fill, a
rise and the two reverse crashes painted longer than they are, then the
tempo set. The groove and the hats stay 32 beats and say they repeat; the
fill stays 4 beats, the rise 8, the crashes 4 and 8, from the beat they
were laid on, and say they do not. Each render the page keeps is its beats
to the frame at 44.1 kHz (a bar is 88,200, 110,250 and 84,000 frames) and
peaks where it does at 120 (the groove at -6.0 dBFS, the hats at -18.1).
Exported alone from the second bar, every stroke the recipe writes is found
within 40 ms of its beat: the strokes on the groove's beats (kick, hat,
clap) within 0.4 ms, its offbeat open hat 0.7 to 7.9 ms after its beat, the
sixteenth hats 0.3 to 1.3 ms after theirs, the twelve strokes of a fill
within 3.2 ms. A pass later the strokes of a loop are all there again, at
the median within 0.2 dB of themselves; of a fill's twelve none is, or one
(the quiet first stroke of a roll against the ring of its last), and what
rings on after its end, through the Master's reverb, peaks 14 to 19 dB
under the fill and falls. A rise peaks 7 to 10 dB lower after its end than
inside it, where the build before this one had the two-bar rise come up
again to the same peak. A reverse crash has its largest sample 1.8 ms (one
bar) and 3.6 ms (two bars) before its stroke's end at all three tempos.

Not measured: how any of it sounds. No session has heard a drum.

Limits: the page takes a tempo from 40 to 240, inside the 20 to 480 the
engine renders at; what the analysis hears in a loop can change at the far
ends (one that reads as a beat at 120 can read as a texture at 200), which
changes what `get_sound` with `analyze` says and nothing that is listed,
drawn or played; a loop of a pack (none yet) would follow in the same way;
the hand of Focus mode deals five kinds and no beat loop, so it deals a
rise or a sweep and never a groove or a fill. A single hit of a kit keeps no
time, so a stroke of it longer than the hit repeats it every so many
seconds, as with any one-shot, whatever the tempo.
