# Making in words

Make, in the browser, takes a few words and has the agent make the thing:
a sample to paint with, an instrument preset, or an effect preset. It heads
the three lists that keep what is made: Samples under Made, Presets, and
Chains.

## What a made preset is

A preset here is a patch: devices the app already has, with their settings.

- An **instrument preset** is one instrument, its parameters, and up to
  twelve effects after it. It loads onto Keys.
- An **effect preset** is a chain: one to twelve effects with their
  parameters. It loads onto Keys, Strokes, Mic or Master. The lists and the
  tools call it a chain; the agent is told a person may say "effect preset".
- A **sample** is a made sound: a patch, the notes that drive it, and a
  length (`docs/generated-sounds.md`, `audio/made-sounds.ts`).

None of them is new DSP. The agent chooses and sets devices; it does not
write or compile one.

Made presets and chains are kept in the browser beside the made sounds
(`pages/live/made-library.ts`, storage key `ambient-live.made`), list under
Made at the head of their list, and load, preview and delete like factory
ones. They are not part of the factory bank in live-mix.

## The row

`pages/live/make-row.tsx` draws it, `pages/live/use-make.ts` runs it.

1. One row per list, with nothing to choose: a list makes what it lists. It
   is New preset in Presets and New chain in Chains, behind the plus at the
   end of the search, and New sound in Samples, Made, behind the plus after
   the sources, under the kinds of Make a new sound. A press on the plus
   shows the row over what narrows the list, and another puts it away. In
   Samples, Made it stands open until the plus is pressed, since making is
   what that source is for.
2. Words, and Make or Enter.
3. The words go to the agent as a message of the conversation
   (`Make an instrument preset: a warm tape piano`), so its steps show in the
   agent pane like any others. With them goes a brief the person did not
   write (`makeBrief`), in a `<from-the-page>` block between the words and
   the session: which tool makes this kind, to make exactly one, to read how
   it measured and save again under its id if it is off, to play it once,
   not to load it, and not to ask back.
4. The row reads what was made off the agent's own tool calls (`madeBy`):
   the last `save_preset`, `save_chain` or made sound of the kind asked for.
   It says `Made “Tape piano”. It is under Presets, Made.`, and the list
   picks that row.
5. Stop halts the agent. What it had kept by then stays.

Make needs the agent's model. Where there is none (the static build, the
Rails app with no key, nobody signed in) the row is drawn held, with the
reason under it, and the rest of the browser works as before. The empty
Made list points at Make only while it can be used (`emptyMadeHint`).

## How the agent checks what it cannot hear

`audio/patch-meter.ts`. A model sets parameters blind, so every save comes
back measured, and `measure_patch` measures without saving.

- **The trial.** A preset plays the phrase of its category for twelve
  seconds; a chain is fed six seconds of a dry electric piano (or of a sound
  of the session) and left to ring to twelve. The audio is read as it leaves
  the patch: no level correction, no fade.
- **The reading.** `peakDb`, `loudestDb` (the loudest 400 ms), `attackSec`,
  `ringSec` (how long it sounds on after the last note is let go, until 40 dB
  under its loudest; null with `ringsLongerThanSec` when it outlasts the
  trial), `brightnessHz` (spectral centroid), `widthDb` (side against mid;
  null is mono). A chain also gets `dry`: what it was fed, and how much
  louder it came out.
- **The limits.** `problems` lists, in words, where the reading is outside
  what live-mix holds its factory patches to (`docs/factory.md` there): a
  preset peaks under -3 dBFS with its loudest stretch between -36 and -12;
  a chain peaks under -1, leaves the level within 9 dB of what went in, and
  changes the sound at all. A patch with problems is still kept. One nothing
  comes out of is refused.
- **Where it runs.** In the render workers, as a `trial` job
  (`audio/render-jobs.ts`), kept like any other render. A trial took about a
  third of a second in Node; it has not been timed in a browser.

For scale, every patch of the factory bank that can be rendered without a
sample (644 presets, 216 chains) reads with no problems. Nine in ten of
their presets have their brightness between about 150 Hz and 1,900 Hz with
550 in the middle (the darkest sits at 60 Hz and the brightest, a patter of
noise, at 13,000), and their width between -22 and -3 dB; those figures are in
`measure_patch`'s description as anchors.

A patch that cannot be rendered beside the session (a plug-in in it, a
sample instrument with no sound to play) is kept and comes back `unmeasured`
with the reason.

## What is not checked

The numbers say a preset is audible, level with its neighbours, and roughly
dark or bright, short or long, narrow or wide. They do not say it is good.
Nothing here has been heard by a person, and no model has answered the row:
its tests run the real tools under a scripted stand-in for the model.
