# Loops that keep time

Some sounds of the factory bank are written on a beat: the drum loops,
listed under **Drums**, the glitch loops under **Glitch**, the bass lines
under **Bass** and the pulses under **Beat loop**. (A sound's kind, which its
row's mark shows and the agent's `list_sounds` gives, is still beat for most
of them and melodic for the sparse ones; the group is where the Samples list
has it, `audio/families.ts`.) Such a sound is played at
the tempo of the piece. Change the tempo and it follows, and a stroke of it
is as many beats long as it was.

Nothing on the screen says tempo or bars (`time-not-bars`): the tempo is set
in Find (`tempo 96`), by the agent's `set_tempo`, or by Ableton Link. A piece
that never touches it is at 120, where these sounds are 2, 4 or 8 seconds
long (a bass line 4, 8 or 16) and are exactly what the bank ships.

A bass line differs from the loops on a kit in having pitches: it follows the
key of the piece as well as its tempo, and its strokes take chords, which a
loop on a kit does not (`chordsRefusal`). One bass line, "Slow sub line",
is written on no beat and keeps its seconds like any pad.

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
- **Vary** and **Again** keep a loop in time: a stroke moves by at most a
  hundredth of a second, the speed is half or double time, and on a kit the
  pattern rests strokes or lets two drums change places.
- The two kits, **Drum Kit** and **Glitch Kit**, have a drum or a fault on
  every key and not a note. **Scale** leaves them alone: its info text says
  so while one is the instrument, and every key plays its own drum.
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

A build from before this has none of these sounds and neither kit: a piece
that uses one, opened there, has a stroke of a sound it does not know, as
with any sound added to the bank since that build.

## Measured, and not

Measured in tests: the same strokes on the same beats from 60 to 200; each
loop rendered at 96 is its length to the frame, at the bank's level, and
meets itself at the seam; two loops laid side by side land together (the
latency of a tape or a look-ahead device is taken out of the start); the
strokes of a piece keep their beats across a tempo change and an undo, and
a tempo that is taken back leaves a stroke and its sound as long as they
were before it was set.

Not measured: how any of it sounds. No session has heard a drum.

Limits: the page takes a tempo from 40 to 240, inside the 20 to 480 the
engine renders at; a kind may be lost at the far ends (a loop that reads as a beat at 120 can read as a texture at
200, which only changes what an analysis says, not what plays); a loop of a
pack (none yet) would follow in the same way; the hand of Focus mode deals
five kinds and no beat loop.
