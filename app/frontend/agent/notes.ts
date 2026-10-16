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
  'With all of it: slow tempo (60 to 80 bpm), a few long notes at a moderate touch (a hard chord of many keys can grit), long fades, tones 10 to 20 dB under the music, carriers in the key between 100 and 300 Hz (notes 45 to 62), a bed of noise, Depth under 0.5 unless asked.',
  '- Restful, relaxing: `binaural` at Beat 6, or `ear-shift` at 6 on a pad that is there; `twin-bars` at Beat 1 to 4 with a long Decay.',
  '- Sleep, winding down: slow, quiet, simple music first. Then `binaural` gliding from Beat 10 to 4 over 5 to 20 min; `winding-down`; `isochronic` from Rate 1 to 0.8, low Depth; `coloured-noise` towards brown.',
  '- Steady attention, work: `band-pulse` on 200 Hz to 1 kHz at Rate 12 to 20, Depth 0.6 or less; or `isochronic` at 14 to 16. Not a slow beat.',
  '- A lift: a rate that climbs from 8 to 16 (Target and Glide on `binaural` or `isochronic`), or `winding-down` with Direction Quicker.',
  '- Breathing with the sound, meditation: `breath-pacer` with In 5, Out 5 (6 breaths a minute) or In 4, Out 6; `still-point` under it. Long holds only when asked for.',
  '- "Binaural beats": `binaural`, or `ear-shift` on a sound that is there. "Isochronic tones": `isochronic`. "Monaural beats": `binaural` or `twin-bars` with Ears 0. "Pink or brown noise": `coloured-noise`, Colour 0.5 or 1. "40 hertz": `isochronic` or `band-pulse` at Rate 40.',
  '- A band by name. Two-ear beat (`binaural`, `ear-shift`): delta 0.5 to 4 Hz, use 2; theta 4 to 8, use 6. Real pulsing (`isochronic`, `band-pulse`, `binaural` at Ears 0): alpha 8 to 13, use 10; 12 to 15, use 14; beta 13 to 30, use 16 to 20; gamma 40.',
  '- 432 Hz tuning, the "solfeggio" set, 7.83 Hz: do as asked, as sound, and say there is no good evidence.',
]

const IN_TIME = [
  'Rates in time with the piece',
  'rate = tempo / 60 times 1, 2, 3, 4, 6 or 8. At 60 bpm: 1, 2, 3, 4, 6, 8 Hz. At 75 bpm: 2.5, 5, 10 Hz. No device is told the tempo: set the rate again after set_tempo.',
]

// MEASURED: one line of figures, printed as a line of "Putting it in a piece so it works"; left empty,
// nothing is printed. How it was measured: one held key of `binaural` as it comes (Beat 6, Ears 1) was
// rendered with the engine's `renderPatch` through the master's chain as the app builds it, on six keys
// from 110 to 660 Hz, and each ear's two tones were read over five seconds once the tail had filled.
// The figure is how far the other ear's tone stands under the ear's own, at the worse ear. The chains:
// a plain piece's (the plate at its own knobs, then the limiter), and each of the ten spaces a start is
// drawn from at its smallest, middle and largest (the space, the Master's EQ and compressor, then the
// limiter), each also with the reverb's Mix at 0. A tone through `ear-shift` in front of the same chains
// read the same at 220 Hz, and `ear-shift` behind the reverb, where add_effect puts it on the master,
// 47 dB under or more. Nobody listened, and the track's strip and fader are not in such a render. The
// figures move with the engine's reverbs: measure again when the line is changed.
const MEASURED_AT_THE_OUTPUT =
  'Measured in renders (`binaural`, Ears 1, keys 110 to 660 Hz): after a plain start\'s plate the other ear\'s tone is 4 to 10 dB under the ear\'s own; after a drawn reverb, from 9 dB over to 29 dB under; with the reverb\'s mix at 0 it is gone (not on `bloom-reverb`, whose Width folds).'

const IN_A_PIECE = [
  'Putting it in a piece so it works',
  `- A made sound (create_sound) is at most ${MADE_SOUND_MAX_SEC} s and repeats. With loop true a beat stays even only when rate times durationSec is a whole number (6 Hz and 20 s). skipSec drops the attack. A glide or a Halving of minutes cannot live in it.`,
  '- Live instead: set_instrument or load_preset puts an instrument on the "instrument" channel; note_on holds keys until note_off; set_chords plays it with the piece. A glide starts when a key sounds.',
  '- To make one sound or the whole piece beat or pulse: add_effect `ear-shift`, `band-pulse` or `winding-down` on channel "sound" (every stroke of one sound), "instrument" or "master". Their clocks run as long as the piece plays.',
  '- What folds the two ears together: the rows (a stroke below row 0 is panned to a side, dulled and sent into the room; set_depth 0 stops that); a pan off centre (set_sound_mix, synth.pan); any reverb. One is first on the master: a new piece is drawn one (set_start reads which), a plain start has the plate.',
  '- To keep a two-ear beat whole: front row or depth 0, pan 0, the master reverb\'s mix at 0.1 or less (update_effect on "master", index 0; set_control reverb.mix for the plate). `ear-shift` on a sound\'s channel works after the row, and added to the master after its reverb. Or Ears 0: the beat is then in the air and survives anything.',
  ...(MEASURED_AT_THE_OUTPUT ? [`- ${MEASURED_AT_THE_OUTPUT}`] : []),
  '- Check with listen and say what it measured, not what you heard. A two-ear beat: widthDb near 0 (side as strong as mid), overTime steady; folded, widthDb falls (null is mono). Tones under about 10 Hz apart are named as one.',
]

// PRESETS: a line for each wish: what it is for in a word or two, then its presets, each as
// `device id / Preset name` in backticks, as in
//   '- Restful: `binaural / Name of the preset`, `twin-bars / Name of another`',
// The name is a device's own preset, a preset of the bank under that instrument, or a chain of the bank
// that holds that effect: `notes.test.ts` fails for one the engine does not have. Every one here is a
// device's own. Left empty, the page says where presets are read instead.
const PRESETS_TO_START_FROM: readonly string[] = [
  '- Restful: `binaural / Six a second`, `twin-bars / Slow metal bowl`, `coloured-noise / Pink`',
  '- Winding down: `binaural / Ten down to six`, `binaural / Twelve to four`, `isochronic / Slowing from one`, `coloured-noise / Brown`',
  '- Attention: `band-pulse / Sixteen mid band`, `isochronic / Fourteen a second`',
  '- A lift: `binaural / Eight to sixteen`, `isochronic / Eight to sixteen`, `winding-down / Ever quicker`',
  '- Breathing: `breath-pacer / Five five`, `breath-pacer / Four six`, `breath-pacer / Five slowing to ten`, `still-point / One minute pass`, `coloured-noise / Pink, 4 s swells`',
  '- On speakers: `binaural / Four in the air`, `ear-shift / Four in the air`',
  '- Forty: `isochronic / Forty smooth`, `band-pulse / Forty, smooth`',
]

const PRESETS = [
  'Presets to start from',
  ...(PRESETS_TO_START_FROM.length > 0
    ? [
        'Each is a device\'s own: name it to set_instrument_params or add_effect. list_patches has the bank\'s.',
        ...PRESETS_TO_START_FROM,
      ]
    : ['None are picked out yet: get_device lists a device\'s own, and list_patches with instrument the bank\'s.']),
]

const RESEARCH = [
  'What research supports',
  '- Real pulsing (two close tones in one ear, a pulsed tone) drives the hearing system far harder than a two-ear beat.',
  '- A two-ear beat needs headphones, tones under about 1 kHz and rates up to about 30 Hz. It is faint; some barely hear it.',
  '- Whether any of it moves the brain\'s own rhythms is unsettled; most careful tests did not find it. Playing a band\'s rate does not reliably bring its state.',
  '- Breathing at about six breaths a minute is the best supported effect here.',
  '- Slow, quiet, simple music helps many people fall asleep.',
  '- Steady noise masks a noisy room; it is not shown to improve sleep.',
  '- 40 Hz is under study and proves nothing for a healthy listener.',
]

const HOW_TO_SPEAK = [
  'How to speak of it',
  'Say what you added and what is heard: "a pair of tones six hertz apart, one in each ear". You may say what people use it for and that research is mixed. Never promise an effect on mind, sleep, mood or health, and never call it a treatment. Offer headphones when the sound needs them.',
]

const CAUTIONS = [
  'Cautions',
  'Keep it quiet. Stop if dizzy or unwell. Not while driving. With a history of seizures: ask a doctor first. Breathing slower than about 4.5 breaths a minute can cause light-headedness.',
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
