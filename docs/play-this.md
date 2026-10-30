# Play this

Something small to play, made from the piece's key and the chord that
sounds: a chord to hold, a pattern to repeat or a phrase. It is a
suggestion. Nothing listens for it and nothing is scored.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel: the **Play this** cell of its mode cells (`docs/sing.md` says how
the panel is laid out).

- **Chord**, **Pattern** and **Phrase** pick the kind. A press makes the
  prompt afresh on the chord that sounds now (the key's own chord when no
  chord plays). Chord at first.
- **Another** shows a different one of the kind, drawn by lot, never the one
  that is shown.
- The prompt's **name** stands beside its length in seconds, and under the
  stave is its one line of words.
- **Keep** is the ordinary Keep (`docs/keep.md`): what was just played lands
  on the field. The prompt is not in it.

The prompt is shown three ways, while Play this is the way that is picked:

- on a small **bass stave** in the panel, each note where it stands, with a
  line after it as long as it lasts;
- as **ghost notes on the field**, from the beat at the playhead when it was
  made, higher notes higher;
- as **marked keys** on the keyboard in the chain of the Keys: a ring on the
  key of each note. A mark is not a press.

Picking another way takes the ghost notes and the marks away.

## The shapes

Twelve of each kind (`PROMPT_SHAPES` in `audio/prompts.ts`), each named for
a feeling, a place, a kind of weather or an hour, with one line of words:
"Still water: Three notes close together, held without moving." A chord's
shape is which notes of the chord sound and when each comes in; a pattern's
is a run over the chord's notes; a phrase's is a run over the notes of the
key from the chord's lowest note up, with rests. Every prompt is four beats
long and lies on the keys the page shows, C3 to E♭4, in the key: the same
shape in another key or on another chord is other notes. The same shape,
key and chord always give the same notes.

## What it stands on

No device and no sound of its own: it is drawing and words. The marks on the
field are the same kind Answer's room is (`pages/live/record-marks.tsx`):
in no piece, played by nothing, and a press goes through them.

## What is and is not saved

The piece carries nothing of it. The kind and the shape of each kind last
shown are remembered in the browser (`ambient-live.prompt`).

An agent has `show_prompt`, which reports the prompt's notes so that it can
also play them (`play_notes`), and `keep_played` for Keep.

## What was checked

Unit tests beside each module (every shape in every scale on three chords
stays in the key and on the keys shown), and a headless run on the built
app (`play-check.mjs` with the project's files, 32 checks): a chord by name
gave C, E and G in C major and A, C and E in A minor; the panel named it
with its length in seconds and its line of words, uncut; the stave had a
head a note; three ghost notes lay on the field from the playhead, higher
notes higher; Another never repeated itself in twelve presses; the three
keys were marked on the keyboard; the notes played and Keep in the panel
laid a stroke; the stored piece was the same before and after; with another
way picked the ghost notes and the marks were gone.

Not checked: nobody has played from a prompt or read the stave. Whether the
words help, and whether the names fit what the shapes sound like, are
questions for a person. The stave is about 40 px high. No touch screen.
