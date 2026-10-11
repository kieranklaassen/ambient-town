# LFOs on the knobs of effects

Any knob of an effect can be moved by an LFO: something that turns it up and
down by itself, slowly or fast, the way a modular patch has one thing move
another. Right-click the knob.

## In the app

| | |
|---|---|
| **Add LFO** | Right-click a knob of an effect (Ctrl+click on a Mac, or the menu key with the keys on the knob) and pick **Add LFO**. The knob gets a slow sine (once in 4 seconds, 15% of its travel each way) and its settings open |
| **The settings** | A small panel over the knob, from the same menu (the row that names the LFO): seven shapes, **Rate** and **Depth**, and **Remove LFO**. Every change is made as it is set; Esc closes the panel |
| **Remove LFO** | In the menu and in the panel. The knob stays where it is set |

The knob is still yours: it sets the middle of the swing, and the LFO moves
the value around it. Turn the knob and the whole swing moves with it. The
swing stops at the knob's ends.

**Shapes.** Sine, Triangle, Ramp up, Ramp down, Square, Steps (a new random
place once a cycle, held) and Drift (a random glide from place to place).
The two random ones are drawn from a seed kept with the LFO, so they are the
same in every export.

**Rate.** One cycle in 100 seconds to 20 cycles a second. It is on the
clock, not on the tempo: an LFO drifts against the loop, and a change of
tempo leaves it alone. Shown as the seconds one cycle takes while it is
slower than once a second, in Hz above.

**Depth.** How far the value swings each way from where the knob is set, as a
share of the knob's whole travel: 0 to 100%. It follows the knob's own
curve, so 25% on a frequency knob is the same musical distance up as down.

**On the knob.** A faint arc for how far it swings, a bright arc from where
the knob is set to where the value is now (drawn on frames, outside React),
and a dot in the gap at the foot of the ring. The knob's line in the info
view names its LFO.

One LFO a knob, on any number of knobs. An LFO is saved with the piece, goes
with its effect when the effect is moved or its channel is merged, is in an
export, and each edit is an undo step (a drag of Rate or Depth is one).

## Which knobs

Knobs of **effects**, on every channel: a painted sound, Keys, the Mic and
the Master. Not yet: the instrument's own knobs, the mixer's faders and the
master reverb's four knobs.

A right-click on a knob that takes none (an instrument's own, the master
reverb's, an input's) still opens the menu, with one note in it: that the
knob takes no LFO, and that LFOs go on the knobs of effects. A right-click
on a knob never does nothing.

Of the effects, the ones that can move their own parameters on the audio
thread: the app's own 54, from Plate Reverb to Vowel Reverb. These cannot
yet, and their menu holds **Add LFO** dimmed and says why: a hosted plug-in,
and Filter, EQ Three, Parametric EQ, Compressor, Delay, Utility, Convolver
reverb, Rack and Ducker. The Limiter takes none either: an export runs the
Master's limiter over the finished file in one pass, with its knobs where
they are set, so an LFO on it would be heard live and not be in the file.

A knob that is a switch or a choice (a mode, a curve) can take one too: it is
stepped between its places. Some effects start their sound over when such a
knob changes, which is heard as a click.

## Where it lives

Nothing new in a piece. An LFO is a modulator and a route of the score
document, which a score has always carried (`modulators`, `routes`):

```json
{ "id": "knob-lfo-1", "kind": "lfo", "rateHz": 0.25, "shape": "sine", "depth": 1, "phase": 0 }
{ "id": "knob-lfo-1", "source": "knob-lfo-1",
  "target": { "kind": "device", "device": "tape-echo-1", "param": "feedback" },
  "depth": 0.15, "polarity": "bipolar" }
```

The shape and the rate are the modulator's; the depth is the route's. Ramp
down is a saw with its depth turned over; Steps and Drift are a `random`
modulator, stepped or smooth. Each knob has a modulator of its own, and a
knob's LFO is found by what it is routed to, never by its id
(`app/frontend/audio/knob-lfo.ts`).

When an effect is taken out its routes go with it and the modulators stay,
moving nothing. They are taken out of the piece with the next LFO that is
added, in the same undo step.

**How it sounds.** live-mix hands such a route to the effect's own worklet,
which works the value out once every 128 frames from the audio clock and
sets it; the effect smooths it as it smooths a turn of the knob. So it is
smooth, and an export has it from its first frame, the same every time
(`docs/concepts/automation.md` in live-mix). The app's export makes each
effect already moving (`modulations` in `audio/bounce.ts`).

**In a build from before.** The piece opens, plays and exports. That build
moves the knob itself, 25 times a second, so live the swing is there in
small steps and the knob is seen to turn. Its export does not move the knob:
it holds it where the LFO had it at the moment the export began. It saves
the piece with every LFO as it was.

## The agent

`set_knob_lfo` (a channel, an effect by its place in the chain, a knob by its
parameter's name, and any of shape, rateHz and depth) adds or changes one;
`remove_knob_lfo` takes it off; `get_channel` gives each effect its `lfos`.
`params` stay where the knobs are set.

## What was measured, and what was not

In headless Chromium on the static build
(`/mnt/project-files/ambient-live/lfos/check-lfo.mjs` in the project's shared
folder), with the master's reverb off and its limiter bypassed:

- A held note through the Saturator with a sine LFO of 12 dB each way on
  Output, once in 2 seconds: the level at the page's output goes 12 dB up and
  12 dB down around where it stood, a cycle in 1.99 and 2.01 seconds, and
  turning the knob 6 dB down moves the whole swing 6 dB down. A square LFO
  holds two levels 24 dB apart.
- An export with a square LFO of 12 dB each way is 12.0 dB above and 12.0 dB
  below the export without it, a second each, from its first 20 ms. Two
  exports are the same file byte for byte, and so is one after a reload.
- Every effect: 54 take an LFO on every knob (541 knobs, each shape) with the
  sound still running and no error on the page; the Limiter and 9 more refuse
  with one sentence.
- The build from before this change (main `8ef1c50`) opens a piece saved with
  five LFOs, plays it with the swing (2.00 seconds a cycle, in steps), exports
  it with the knob held still, and saves it back with all five; opened here
  again they are as they were set.

Nobody has heard any of it. Not tried: Safari, Firefox, a phone, the Mac app.
A touch screen has no right-click, so there the menu is out of reach for now.
