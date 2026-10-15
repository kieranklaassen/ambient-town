// What the agent knows about a kind of sound, a page for each topic: which
// devices make it, what to reach for when a person asks for it by what it is
// for, how to put it in a piece so it works, what research supports and how
// to speak of it.
//
// It is a page the agent asks for, not prose it carries. The guide goes out
// with every turn and what is written by hand there has a length to keep to
// (`guide.test.ts`), so the guide lists the topics, a line each, and
// `get_notes` hands over one page (`tools/notes.ts`).
//
// A page is the one place where a wish (restful, for sleep, steady
// attention) and the name of a band of the brain's rhythms stand beside the
// devices: the agent has to understand what a person asks for. No device,
// preset or label says such a thing, and a page tells the agent to say what
// is heard and to promise nothing.
//
// How a page is written, which `notes.test.ts` holds it to:
// - A device id stands between backticks, and a preset as
//   `device id / Preset name`. Nothing else does. The test reads both out
//   and fails when the engine the app is pinned to does not have them.
// - A tool is named as it is called (create_sound), and must be a tool.
// - Short lines, plain words, no long dash, 7,000 characters at most.
// - Only what is true of this app, checked in its code, and what the
//   research the page is drawn from says. No product, maker, piece of music,
//   researcher or study is named.

import { MADE_SOUND_MAX_SEC } from '@/audio/made-sounds'

export interface AgentNote {
  /** What `get_notes` takes as topic. */
  id: string
  /** A few words for a list. */
  title: string
  /** One line: when the agent should read the page, in the words a person would use. */
  when: string
  /** The page: plain text a model reads. */
  body: string
}

/** The most a page may hold, so that reading one is cheap. */
export const NOTE_MAX_CHARS = 7000

// Beats and breath -----------------------------------------------------------------

const OPENING = [
  'Device ids are in backticks; a preset is its device id, a slash and its name. Read controls with get_device before setting them.',
]

const WHAT_THESE_ARE = [
  'What these are: six instruments, then three effects. Where no headphones are named, speakers do as well.',
  '- `binaural`: each key is two warm tones, one to an ear, Beat hertz apart. Headphones; Ears 0 puts the beat in the air, for speakers.',
  '- `isochronic`: a tone or noise switched on and off evenly, 0.5 to 40 times a second.',
  '- `coloured-noise`: a bed of noise under a held key, white through pink to brown, slowly drifting.',
  '- `breath-pacer`: a swell of air and tone timed by In, Hold, Out and Rest in seconds, with a soft mark at each turn.',
  '- `still-point`: a sine sweeps slowly through held keys, so its beat slows to stillness and speeds away.',
  '- `twin-bars`: each key strikes two bars a few hertz apart. Headphones; Ears 0 for speakers.',
  '- `ear-shift`: shifts a band of any sound up in the left ear and down in the right, so it beats between the ears. Headphones; Ears 0 for speakers.',
  '- `band-pulse`: pulses one band of any sound, 0.5 to 40 times a second.',
  '- `winding-down`: a pulse on any sound that seems to slow, or quicken, without end.',
]

const WISHES = [
  'What the person asks for, and what to reach for',
  'With all of it: slow tempo (60 to 80 bpm), few long notes, long fades, tones 10 to 20 dB under the music, carriers in the key between 100 and 300 Hz (notes 45 to 62), a bed of noise, Depth under 0.5 unless asked.',
  '- Restful, relaxing: `binaural` at Beat 6, or `ear-shift` at 6 on a pad that is there; `twin-bars` at Beat 1 to 4 with a long Decay; `coloured-noise` as the bed.',
  '- Sleep, winding down: slow, quiet, simple music first. Then `binaural` with Beat 10, Target 4, Glide 5 to 20 min; `winding-down`; `isochronic` at Rate 1 gliding to 0.8, low Depth; `coloured-noise` towards brown.',
  '- Steady attention, work: `band-pulse` on 200 Hz to 1 kHz at Rate 12 to 20, Depth 0.6 or less; or `isochronic` at 14 to 16. Not a slow beat.',
  '- A lift: a rate that climbs from 8 to 16 (Target and Glide on `binaural` or `isochronic`), or `winding-down` with Direction Quicker.',
  '- Breathing with the sound, meditation: `breath-pacer` with In 5, Out 5 (6 breaths a minute) or In 4, Out 6; `still-point` under it. Long holds only when asked for.',
  '- "Binaural beats": `binaural`, or `ear-shift` on a sound that is there. "Isochronic tones": `isochronic`. "Monaural beats": `binaural` or `twin-bars` with Ears 0. "Pink or brown noise": `coloured-noise`, Colour 0.5 or 1. "40 hertz": `isochronic` or `band-pulse` at Rate 40; a two-ear beat fades above about 30.',
  '- A band by name. As a two-ear beat (`binaural` or `ear-shift`): delta 0.5 to 4 Hz, use 2; theta 4 to 8, use 6. As real pulsing (`isochronic`, `band-pulse`, or `binaural` with Ears 0): alpha 8 to 13, use 10; 12 to 15, use 14; beta 13 to 30, use 16 to 20; gamma 40.',
  '- 432 Hz tuning, the "solfeggio" set, 7.83 Hz: do as asked, as sound, and say plainly there is no good evidence for them.',
]

const IN_TIME = [
  'Rates in time with the piece',
  'rate = tempo / 60 times 1, 2, 3, 4, 6 or 8. At 60 bpm: 1, 2, 3, 4, 6, 8 Hz. At 75 bpm: 2.5, 5, 10 Hz. At 90 bpm: 3, 6, 12 Hz. These devices are not told the tempo: set the rate yourself, and again after set_tempo.',
]

// MEASURED: the orchestrator puts one line here, of figures measured at the app's output (side over mid
// of a two-ear beat on a plain piece, with the master reverb as it comes and with its mix at 0). It is
// printed as a line of "Putting it in a piece so it works"; left empty, nothing is printed.
const MEASURED_AT_THE_OUTPUT = ''

const IN_A_PIECE = [
  'Putting it in a piece so it works',
  `- A made sound (create_sound) is at most ${MADE_SOUND_MAX_SEC} s and repeats. With loop true its end is crossfaded into its start, so a beat stays even only when rate times durationSec is a whole number (6 Hz and 20 s, or an in-time rate over whole bars). skipSec drops the attack. A glide or a Halving of minutes cannot live in a made sound.`,
  '- Live instead: set_instrument or load_preset puts an instrument on the "instrument" channel; note_on holds keys until note_off; set_chords plays it with the piece and is saved with it. A glide runs from the first key.',
  '- To make one sound or a whole piece beat or pulse: add_effect with `ear-shift`, `band-pulse` or `winding-down` on channel "sound" (every stroke of one sound), "instrument" or "master". Their clocks run for as long as the piece plays.',
  '- What folds the two ears together: the rows (below the front a stroke is panned to a side, dulled and sent into the room; row 0, 1 or 2 rows thick, is the front; set_depth 0 makes all rows alike); a pan off centre (set_sound_mix, synth.pan); the plate reverb first on the master, its wet part both sides summed (reverb.mix, set_control); any reverb fed from both sides.',
  '- To keep a two-ear beat whole: front row or depth 0, pan 0, reverb.mix low. `ear-shift` on a sound\'s channel works after the row, and on the master after the plate. Or set Ears to 0: the beat is then in the air and survives anything.',
  ...(MEASURED_AT_THE_OUTPUT ? [`- ${MEASURED_AT_THE_OUTPUT}`] : []),
  '- Check with listen and say what it measured, not what you heard. A two-ear beat: stereo widthDb near 0 (side as strong as mid) with a steady overTime; folded, widthDb falls (null is mono). Tones under about 10 Hz apart are named as one. A pulse up to 3 a second shows in overTime when seconds is 1.2 or less.',
]

// PRESETS: the orchestrator fills this list once the presets are final. One line each: what it is for
// in a few words, then the preset as `device id / Preset name` in backticks, as in
//   '- Restful, on headphones: `binaural / Name of the preset`',
// The name is a device's own preset, a preset of the bank under that instrument, or a chain of the bank
// that holds that effect: `notes.test.ts` fails for one the engine does not have. Left empty, the page
// says where presets are read instead.
const PRESETS_TO_START_FROM: readonly string[] = []

const PRESETS = [
  'Presets to start from',
  ...(PRESETS_TO_START_FROM.length > 0
    ? [
        'A device\'s own goes by name to set_instrument_params or add_effect; the bank\'s are found with list_patches.',
        ...PRESETS_TO_START_FROM,
      ]
    : ['None are picked out yet: get_device lists a device\'s own, and list_patches with instrument the bank\'s.']),
]

const RESEARCH = [
  'What research supports',
  '- Sound whose level really pulses (two close tones in one ear, a pulsed tone) drives the hearing system far harder than a two-ear beat.',
  '- A two-ear beat needs headphones, tones under about 1 kHz and rates up to about 30 Hz. It is faint; some barely hear it.',
  '- Whether any of it moves the brain\'s own rhythms is unsettled; most careful tests did not find it. Playing a band\'s rate does not reliably bring its state.',
  '- Breathing at about six breaths a minute is the best supported effect here.',
  '- Slow, quiet, simple music helps many people fall asleep.',
  '- Steady noise masks a noisy room; it is not shown to improve sleep.',
  '- 40 Hz is under study and proves nothing for a healthy listener.',
  '- Slow beats are not shown to help study or memory; some tests found worse.',
]

const HOW_TO_SPEAK = [
  'How to speak of it',
  'Say what you added and what is heard: "a pair of tones six hertz apart, one in each ear". You may say what people use it for and that research is mixed. Never promise an effect on mind, sleep, mood or health, and never call it a treatment. Offer headphones when the sound needs them.',
]

const CAUTIONS = [
  'Cautions',
  'Pass on those that fit. Keep it quiet: none of this needs to be loud. Stop if dizzy or unwell. Not while driving. With a history of seizures: ask a doctor first. Breathing slower than about 4.5 breaths a minute can cause light-headedness.',
]

const BEATS_AND_BREATH = [OPENING, WHAT_THESE_ARE, WISHES, IN_TIME, IN_A_PIECE, PRESETS, RESEARCH, HOW_TO_SPEAK, CAUTIONS]
  .map((lines) => lines.join('\n'))
  .join('\n\n')

export const AGENT_NOTES: readonly AgentNote[] = [
  {
    id: 'beats-and-breath',
    title: 'Beats, pulses, noise and breath',
    when: 'The person wants a piece restful or relaxing, for sleep or winding down, for steady attention, a lift, or to breathe or meditate with; or names binaural beats, isochronic tones, noise colours, 40 hertz or a brainwave band.',
    body: BEATS_AND_BREATH,
  },
]

/** The topics there are, without their pages. */
export function listNotes(): { id: string; title: string; when: string }[] {
  return AGENT_NOTES.map(({ id, title, when }) => ({ id, title, when }))
}

/** One topic with its page, or undefined when no topic has that id. */
export function readNote(id: string): AgentNote | undefined {
  return AGENT_NOTES.find((note) => note.id === id)
}
