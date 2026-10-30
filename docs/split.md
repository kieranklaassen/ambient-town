# Split a stroke

**Split** (Mod+E) cuts a stroke at a place on the timeline.
Nothing is taken off the stroke: the pieces lie end to
end and each plays the part of the sound it had, at the level it had. It is
what comes before moving, deleting, muting, reversing, fading or levelling a
part of a stroke by itself. What a cut changes in the sound by itself is
under [What is heard](#what-is-heard).

## Where it is

| | Cuts |
|---|---|
| **Mod+E** | At the playhead |
| A right-click on a stroke, **Split here** | Under the pointer, or the finger that rested there |
| Find (Mod+K), **Split strokes at the playhead** | At the playhead |
| The agent's `split_strokes` | At the second it names |

The playhead goes where the ruler is clicked, off the grid, and a click on
the ruler leaves the selection as it is. With no stroke selected the arrow
keys move it a step of the grid.

**Split here** goes to the nearest line of the grid in a piece read by BPM,
as a trim does, and cuts right under the pointer with Cmd held on a Mac (Alt
elsewhere) as the menu is asked for, with the snap off, or where the nearest
line is not inside the stroke. A piece read by time draws no grid, and the
cut is under the pointer. A menu opened from Chords on the selected stroke's
row, which has no place on the stroke, has **Split at the playhead**.

## What is cut

By what is selected, as Mute and Delete go:

- **With strokes selected**, those of them the place lies on. The others
  under it are left alone.
- **With none selected**, every stroke the place lies on, whatever its sound
  and its row: the playhead crosses the whole field.
- **Split here** is about the stroke that was pressed, and with several
  selected about each of them that lies under that place.

A stroke that was selected gives its place in the selection to the part
after the cut. So the next cut further on finds its stroke selected, and a
sound can be cut up as it plays; Delete then takes off what was cut away. A
stroke that was not selected is not selected for having been cut.

Nothing is cut when no stroke lies there, when the place is within 50 ms of
a stroke's end (the shortest a stroke can be), or while the stroke's sound
is still loading. A line that passes says which, and nothing goes on the
history. A cut is one step of undo, however many strokes it went through.

## The pieces

The first piece keeps the stroke's id, and so its place in the order the
field draws in; the others are new strokes. Each has the stroke's sound, its
rows, its level, its variant and chords, its mute and how it is left to
chance. The fade in stays on the first piece and the fade out on the last,
and the new edges are square. A level line is cut where the stroke is: each
piece has the part that lay over it, with the level that played at the cut.
Between two points that is over the line as it is drawn: the picture joins
two points with a straight line in dB and the engine moves the level between
them in a straight line in gain (`automationHeardAt`), so halfway from −28 dB
to −4 dB plays at −9.5 dB, not −16 dB. With the drawn level at the cut both
pieces would be turned down, by several dB; with the level that played, the
line of each piece bends at the cut and its sound does not.

A stroke longer than its sound repeats it. A cut is made once, exactly where
it is asked for, and gives two pieces, wherever in the sound it falls. Cut
**inside a repeat**, the piece after the cut begins partway into that repeat
and comes round to the top of what the stroke repeats, as the stroke did. It
says how far into the repeat it begins (`phaseSec`) beside where the part it
repeats starts (`offsetSec`), and its seams are drawn where the sound comes
round. Cut **on a repeat**, the piece after it begins at the top. A piece
that ends before its sound comes round plays the sound once from where it
begins, and has no phase: the piece before a cut inside the first time
round, and the piece between two cuts inside one repeat.

A phase is a piece's for as long as it comes round. Its end dragged in short
of the repeat makes it a piece that plays once from where it begins, and
dragged out again in the same drag it comes round as it did. Its start
dragged in, or the start of it erased, leaves a piece of the same repeat: it
begins that much later in it and comes round where it did, so what it plays
after is as it was. (A stroke with no phase that repeats is, as before,
entered anew by a trim of its start or an erase: it repeats from where it
enters. A piece that began near the end of a repeat would then repeat a hair
of its sound over and over, which is why a piece of a repeat is not.) Its
start dragged out takes back what lay before it in its repeat, as far as the
top of that repeat. Past the top it enters the sound before the part it
repeated, as any stroke does, and from then on repeats from there, so what
it plays after is no longer as it was; with nothing before that part (an
offset of 0) the edge stops at the top of the repeat. It does not go on back
through the repeat before.

A cut that falls within a millionth of a pass of a repeat is on the repeat,
and so is a phase that close (a pass is the length of what the stroke
repeats; the closeness is never under a millionth of a second). That is how
close a second repeat is told from float dust. Under about 20 s of sound it
is less than one frame of the audio; on a sound of five minutes it is
0.3 ms, and the piece after such a cut plays that much sooner or later than
the stroke did.

Reverse turns a stroke that repeats round so that it plays what it played,
the other way: it begins as far short of the top of its sound as it ended
into a repeat. So a piece that began partway into a repeat ends there
turned round, a part across a repeat plays the same seconds of the sound
backwards, and a stroke of two and a half repeats begins with the half.
Turned round twice a stroke is as it was. (A stroke that repeats from an
offset repeats, backwards, the sound's start up to that offset short of its
end, as it did before.)

Until 13 October 2026 a cut inside a repeat came out as three pieces, with a
cut of its own at the end of that repeat, since a stroke could only repeat
its sound from where it entered it; and a cut within 50 ms before a repeat
was made on the repeat.

## What is heard

- **The join: nothing.** The engine lets a stroke out over 5 ms where it
  stops partway through its sound: it runs on past its end, fading, so it
  does not click. By itself a stroke that enters partway starts at full
  level, and two pieces of one stroke would so be up to twice as loud for
  those 5 ms. The app asks the engine to join strokes of one sound that lie
  end to end, the second playing on from where the first stops
  (`joinClips` in `LIVE_ENGINE_OPTIONS`, `audio/live-engine.ts`): the piece
  after the cut comes up over the same 5 ms, on the frames the piece before
  it runs on over, and the two sum to the stroke. Measured, below. The
  pieces are joined while they lie end to end, play the same way round and
  neither is muted or sat out by chance; moved apart, each is let in and
  out by itself again. Pieces at different levels or in different rows
  cross over those 5 ms from the one to the other. While the piece plays,
  the piece after a cut is handed to the engine a moment
  before it starts, and goes by what the piece before it is doing then: a
  piece before it that is stopped, or play started, in that last moment
  leaves it to enter as it does by itself, or to come up from silence over
  its 5 ms.
- **A cut in the quiet before a note.** A piece cut where its sound is at
  rest needs no fade, and by itself stops square. The piece after it, where
  it repeats and begins partway on a note, comes up over 5 ms, as a sound
  that comes round does when it starts on a step. So the piece before it
  runs on over those 5 ms too, fading, and the two sum to the stroke. Until
  14 October 2026 it stopped square there, over a piece still coming up: a
  dip to silence and back at the cut, which is a tick. While the piece
  plays, a piece after such a cut that is muted, moved or erased once the
  piece before it has started leaves 5 ms of its first note at the old cut,
  fading, that one time.
- **The row's filter.** Each piece plays through a low-pass of its own, set
  by its row (24 kHz at the front of the field, 2400 Hz at the back). Where
  a piece stops, its filter rings on under the piece after it, and the two
  sum. Until 14 October 2026 the filter of a stereo sound was started again
  from nothing when its piece stopped (a browser does that when the
  channels going into a filter change, as they do when a stereo source
  ends), and what it still rang with was lost: the most where the cut fell
  on a block of 128 frames. That was so before a stroke was cut once, too.
- **The end of a stroke cut in its last repeat, by a hair.** Where a stroke
  ends on a repeat, the piece after a cut inside its last repeat no longer
  comes round: it plays its sound once, from the cut to the sound's end.
  The engine lets a sound played once out by fading its last 5 ms where
  its last frame stands off zero. The whole stroke ended as a sound that
  comes round does: square where the sound's first frame is at rest. So
  the last 5 ms of the stroke are faded after such a cut where they were
  not, by no more than the sound's last frame stands off zero, and with no
  step either way. A cut where the sound is at rest leaves the end as it
  was. Not said by the line that passes.
- **A cut between two frames of the audio, by a hair.** A source starts on
  a whole frame of the audio. A piece that starts between two frames is so
  a part of a frame from where the stroke had it, as a stroke moved there
  is: under 12 millionths of a second at 44,100 frames a second.
- **A fade the cut falls inside.** A fade is a stroke's own, counted from
  its end: the piece keeps as much of it as fits, which is a shorter fade
  that reaches the full level at the cut, and the piece after it starts
  square. The line that passes says so.
- **A cross-fade the cut falls inside.** A cross-fade is not kept with a
  stroke: it is made from how two strokes on a row overlap. The pieces
  overlap their neighbours otherwise than the stroke did where the cut is
  inside an overlap, so a cross-fade there is made again, as long as the
  piece, and a stroke that lay inside a longer one, with no cross-fade,
  fades into the pieces of the longer one when that alone is cut through.
  The line says so. A cut clear of every overlap changes none.
- **A level line, by a hair.** The level at the cut is the one that played.
  For the 20 ms after it the level is read off the drawn line of the piece
  that follows, which is a little under it, and the level then goes straight
  to that piece's next point: 58 dB under the stroke in the case measured.
- **A stroke left to chance.** Which passes a stroke sounds on is drawn from
  the seed by its id, so the pieces are drawn each by itself from then on.
  The line says so.
- **A later change of tempo.** The pieces stay on their beats. Those of a
  sound that keeps time stretch with it and still lie end to end in the
  sound; those of a sound that does not are each as long in seconds as they
  were, and no longer follow on from each other.

## Measured

`/mnt/project-files/ambient-live/split/check.mjs` (the project's shared
folder) exports a piece as a 24 bit wav with strokes whole, again with them
cut, and again with the cuts undone, in headless Chromium, and takes one
file from the other: 32 kinds of cut. Nothing was listened to. On
14 October 2026, with the engine joining the pieces (live-mix 9aa7b7c)
and one cut for a stroke that repeats:

- With the cuts undone the file is the first file, to the sample. Where two
  strokes cross-fade on a row it can be a step of the file's 24 bits off in
  places, 158 dB under full scale, which is the rounding of the file.
- 26 of the 32 leave the rounding of the file, 117 to 169 dB under full
  scale: a drone cut once and four times, a bell, a piano, a pad played
  backwards, a stroke entered partway, a sound that repeats cut inside a
  repeat, on one, inside its first time round, inside two repeats, twice
  inside one repeat, a hair before a repeat and inside the last repeat of a
  stroke that ends on one, forwards and backwards, a loop that keeps time,
  a riff cut in the quiet before a note at three places and at the back of
  the field, two sounds on two rows, a stroke beside a cross-fade, flat and
  at the back of the field, with an EQ and a compressor on the channel. In
  25 of them no sample is further off than one step of the file's 24 bits
  (138.5 dB under full scale). The level of the file does not move. Each
  cut of a stroke that repeats made two pieces.
- The riff (8 s in stereo, laid over 16 s at 120 bpm, cut once) is what
  the two mends of 14 October are for. With the engine before them
  (live-mix 5f7243a) the file was 36 dB under full scale from the whole at
  a cut at 2.5 s, 38 dB at 6.5 s and 19 dB at 6.4 s, which falls on a block
  of the render; the lost ring of the row's filter alone was 34 dB under
  at 6.4 s, also on the build before a stroke was cut once.
  `check-riff.mjs` beside the script cuts it at 15 places at the front of
  the field and at 6 at the back: every file is now the whole file to one
  step of its 24 bits. Five of the older cuts came as near with the two
  mends: a drone cut four times, a bell cut in its ring, a stroke
  turned down and three rows tall, a bell backwards cut inside two repeats,
  and a stroke at the back of a field at full depth, which was 85 dB under
  full scale at its largest sample.
- Of the engine's move of 14 October only the filter's ring reaches a piece
  nobody cut: without its two lines the pieces measured export as before,
  to the sample. With them a piece of whole strokes is up to 874 steps of
  the file's 24 bits (80 dB under full scale) from what the engine before
  made of it, for about 3 ms from the first block after a stereo sound's
  stroke ends; a phrase that has all but rung out by its end, 10 to 15
  steps. Through most effects a difference keeps its size: 13 steps through
  a swell, two reverbs, a compressor and a limiter where 15 went in. Two
  effects make more of a hair than its size. The shimmer starts each pass
  of its pitch shifter where a search finds the best fit; a hair can make
  it choose another place, and the tail is then another tail: 57 dB under
  full scale three seconds after the last stroke's end, in a file of
  another length. The tape's low cut, a high-pass at 6 Hz worked in single
  precision, rounds otherwise: a rumble near 6 Hz, 64 dB under full scale.
  Each build makes the same file twice; the two builds do not make the same
  file through those two, and neither file is the wrong one. Measured on
  the rehearsal's piece with one effect off at a time, and on the effects
  alone without a browser (`uncut-engines/` and `chain-tails/` beside the
  script).
- A stroke that repeats backwards and ends on a repeat (any stroke turned
  round does), cut inside its last repeat: the cut is to the sample, and
  what follows the stroke's end is not, 67 dB under the sound over the
  whole file, its largest sample at -50 dBFS. The piece after the cut no
  longer comes round, and the engine ends a reversed clip that is played
  once otherwise than one that repeats (`mirrorSlice`, `releaseOf` in
  live-mix: read there, not proven). Not said by the line that passes.
- The same cut forwards is the rounding for the bell, which has rung out
  by its end, and not for every sound. The riff (8 s laid over 16 s) cut at
  9.3, 10.5 and 15.9 s: the last 5 ms before the stroke's end are faded
  where the whole stroke's were not, the largest sample 60 dB under full
  scale, which is where the riff's last frame stands. Cut at 12.1 s, where
  the riff is at rest, and on the repeat at 8 s, the file is the whole one.
  The rehearsal of the engine's move of 14 October found the same with the
  engine before it, and up to 66 dB under full scale for a loop of chords.
- A level line: 58 dB under the sound (the hair above).
- A cut between two frames of the audio: 45 dB under the sound at 0.3 of a
  frame and 58 dB under at 0.06 of one, even over everything after the cut.
  On a frame it is the rounding.
- A cut inside a cross-fade of two strokes on a row: 0.45 dB louder and 11 dB
  under the sound. A cut inside a 4 s fade in: 0.45 dB louder and 16 dB
  under. Both change what is played, and are said by the line that passes.

`check-reverse.mjs` beside it measures Reverse the same way, with the plate
reverb out of the mix (a room rings after a sound whichever way it is read,
so with it in no file is another one backwards): a stroke of two and a half
repeats turned round, the piece after a cut inside a repeat turned round,
and a part across a repeat turned round are each the first file read
backwards over those seconds, to the sample, with the strokes beside them
as they were; turned back, the stroke is the first file. And the piece
after a cut late in a repeat (5.7 s into the bell's 6), with its first tenth
of a second erased, plays after that as the whole stroke did, to the sample.

Before the engine joined them (live-mix d42d3f0), the same cuts left the
5 ms at each join: its largest sample between −15 and −31 dBFS, and over
the whole file 28 to 49 dB under the sound. Only a sound that repeats cut on
a repeat, and the loop that keeps time, left the rounding then.

## In the code

- `splitClip` in `pages/live/timeline-clips.ts` cuts one stroke.
- `pages/live/stroke-split.ts` has what a cut is about, the selection after
  it, where Split here lands and what is said: pure, and shared by the page
  and the agent.
- The page's part is `splitStrokes` in `pages/live/index.tsx`; the menu's
  row is in `stroke-menu.tsx`, and `timeline.tsx` says where on the timeline
  a menu was asked for.
- A stroke that begins partway into a repeat has `phaseSec`
  (`timeline-model.ts`); `settledPhase` in `timeline-clips.ts` keeps it only
  on a stroke that comes round. To the engine it is a looping clip whose
  `offsetSec` lies inside its loop region (`regionToClip`). In a saved piece
  the clip's `meta.paint` has `phase`, and `off` for where the repeated part
  starts, which a reversed stroke had already. A build from before this
  reads no `phase`: it opens the piece, and plays such a stroke repeating
  from where it begins, as its own cut would have left it without the third
  piece. A cut anywhere else adds no word to a saved piece.
- The join is the engine's (`joinClips`, live-mix `AudioTrack.ts`). It is
  for any strokes of one sound that touch, however they came to: an older
  piece with two such strokes plays them joined too. The tail of a piece
  cut at rest is `releaseOf` there, and the filter that keeps its channels
  `connectVoice`; what is left of either in a browser is in live-mix
  `docs/concepts/time.md`.
- `automationHeardAt` in `timeline-clips.ts` is the level a line plays at
  between two points; only Split reads a line by it. Trim and Erase cut a
  line at the level it is drawn at, as they did.
