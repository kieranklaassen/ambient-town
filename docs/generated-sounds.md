# The key of the piece, and generated sounds

A piece has one key. The chords are in it, the scale lock snaps to it, new
sounds are generated in it, and the factory sounds are moved to it.

## Where

| | |
|---|---|
| Top bar, **Key** | The root and the scale of the piece. The same two fields as the Play block of the Keys tab; both set `score.meta.key`. An undo step. |
| Browser, Samples, **Factory** or **Made**: **Make a new sound**, which the plus beside the search shows | A chord of the key (or Any chord), a button per kind: **Drone**, **Pad**, **Texture**, **One-shot**, **Melodic**, the names the list's own kinds have, and a line that names the key. A press makes one sound, keeps it under Made, picks it as the brush and plays it. |
| A generated row under Made, **↻** | Another: a new sound of the same kind on the same chord, from a new seed, in the place of that one. Strokes painted with the old one play the new. |
| Agent | `generate_sound` (`kind`, `seed`, `chord` 1 to 7, `soundId` to replace, `audition`, `brush`); the key with `set_play_tools` (`root`, `scale`). |

## What a generated sound is

The generator is live-mix's (`generateSound`, `docs/factory.md` there): about
35 voices, each started from a recipe of the factory bank. The seed chooses
the voice, how it is set and, for a phrase, the line; the key and the chord
of the key choose the notes. The same seed, kind and chord in the same key is
always the same sound, so the tool's result (seed, kind, chord number) is
enough to make it again.

The app keeps one as a made sound like any other (`MadeSound`, in
`ambient-live.made` in localStorage, and inside a saved session), with one
more field, `generated`: the seed, the kind asked for, the chord by number,
the key it was last made in, the chord's name and whether it has a pitch.
`update_sound` drops that field: a generated sound changed by hand is a sound
made by hand, and stays where it is.

A scale of five or six notes takes the seven-note mode its chords are named
in (`keyMode` in `audio/chords.ts`): the pentatonics are in major and minor.

## What follows the key

When the key changes, by the top bar, the Play block, undo, redo, an agent or
a session being opened (`use-generate.ts`, `followKey` in
`agent/tools/generating.ts`):

- **Generated sounds** are made again in the new key from their seed: the
  same voice and settings, on the same chord by number. One whose audio is in
  use is rendered and swapped under its strokes; the others only have their
  recipe changed and are rendered when next needed. Each key has one
  diminished chord; a sound whose chord would be that one plays the chord a
  third above while the piece is in that key, and takes its own number again
  after.
- **Factory sounds** are on the white keys, so one shift (5 semitones down to
  6 up) puts the whole bank in the key. The list shows them by their names
  there, the ones already loaded are rendered again, and the rest are rendered
  in the key when first used.
- **Strokes** keep their place and take the sound's new name.
- **A stroke that is played a way** (`docs/stroke-ways.md`) keeps the way as
  it was set, and its different passes are made again from the notes the
  sound then has. A generated sound is read by a way in the key it was
  generated in; setting the way again counts its passes anew.
- **Not following**: uploads, local files and recorded takes (they are audio,
  not recipes), sounds made by hand or by the agent's `create_sound`, and
  generated weather with no pitch.

Following is not an undo step of its own. Undoing the key change is a key
change, and the sounds go back with it. Rendering takes a moment per sound;
until it is done the old audio plays.

A saved session carries the recipes of its generated sounds. Opened in a
browser where the same sound has since followed another piece's key, it is
found again by its seed, kind and chord rather than added a second time.

## What was checked, and what was not

- Tests: the recipes (`audio/generated-sounds.test.ts`), the tool and key
  following with real renders (`agent/tools/generating.test.ts`), the row, the
  header key and the hook (`test/generate-and-key.test.tsx`).
- In headless Chromium on the static build: generating from the row, the
  tool with a seed twice, a key change with strokes on the field, Another,
  and undo of the key change.
- Measured in live-mix, not here: of 250 generated sounds across keys and
  chords, 246 are detected as the kind asked for (four drones are called
  pads). The bank moved through twelve keys keeps its detected kind in 394 of
  408 renders, so a few rows change their kind icon in some keys.
- Nobody has listened to any of it.
