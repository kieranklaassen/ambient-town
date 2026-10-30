// What the agent knows about a kind of sound, a page for each topic: which
// devices make it, what to reach for when a person asks for it by what it is
// for, what research supports and how to speak of it, and, on a page of its
// own, how to put it in a piece of this app so that it works.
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
// - A tool is named as it is called (create_sound), and must be a tool. A
//   fixed control is named by its id (reverb.mix), and must be one.
// - A control of a device is named as its panel names it, with a capital
//   (Beat 6, Direction Quicker): beside a number or a choice, one of the
//   nine devices named on that line must have that control and take that
//   value, or one of the nine at all where the line names none of them.
// - Short lines, plain words, no long dash, 7,000 characters at most. What
//   does not fit is another topic, and the page says to read it.
// - Only what is true of this app, checked in its code, and what the
//   research the page is drawn from says. No product, maker, piece of music,
//   researcher or study is named.
// - A figure that was measured is in a constant of its own below, with how
//   it was measured beside it. It moves with the engine's devices: measure
//   again when the line is changed, or when the pin moves a device it names.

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

/** The two pages on beats and breath: what to reach for, and how to put it in a piece. Each names the other. */
const BEATS_ID = 'beats-and-breath'
const IN_A_PIECE_ID = 'beats-in-a-piece'

/** A page from its parts: a part is a heading and its lines, and a blank line stands between two parts. */
const page = (parts: readonly (readonly string[])[]): string => parts.map((lines) => lines.join('\n')).join('\n\n')

// What was measured ------------------------------------------------------------------
//
// Nobody listened: each figure is read off a render made with the engine's `renderPatch` at 48 kHz, of
// the devices as the engine the app is pinned to has them.

// One held key of `binaural` as it comes (Beat 6, Ears 1) through the master's chain as the app builds
// it, on six keys from 110 to 660 Hz; each ear's two tones were read over five seconds once the tail had
// filled. The figure is how far the other ear's tone stands under the ear's own, at the worse ear. The
// chains: a plain piece's (the plate at its own knobs, then the limiter), and each of the ten spaces a
// start is drawn from at its smallest, middle and largest (the space, the Master's EQ and compressor,
// then the limiter), each also with the reverb's Mix at 0. A tone through `ear-shift` in front of the
// same chains read the same at 220 Hz; `ear-shift` behind the reverb, where add_effect puts it on the
// master, read 46.6 dB under at the least, over every chain. The track's strip and fader are not in
// such a render.
const MEASURED_AT_THE_OUTPUT =
  'Measured in renders (`binaural`, Ears 1, keys 110 to 660 Hz): after a plain start\'s plate the other ear\'s tone is 4 to 10 dB under the ear\'s own; after a drawn reverb, from 9 dB over to 29 dB under; with the reverb\'s mix at 0 it is gone (not on `bloom-reverb`, whose Width folds). A 220 Hz tone through `ear-shift` added to the master: 46 dB under or more.'

// The same key through the ten spaces with the reverb's Mix at 0.1: at the middle size on the six keys
// (11 to 40 dB under, `ether-reverb` 11 to 20), and at the three sizes on 220 Hz (`ether-reverb` 10 to
// 18, a large `swarm-reverb` 12, the rest 14 and more). `bloom-reverb` read as it does at any mix: 11 to
// 23 dB under at its three sizes on 110, 220 and 440 Hz, and gone once it is bypassed.
const MEASURED_AT_LOW_MIX =
  'at mix 0 the fold is gone; at 0.1 the other ear\'s tone is still only 10 to 40 dB under the ear\'s own (10 to 20 on `ether-reverb`).'

// A made sound as create_sound renders it: 20 s, skipSec 3, loop on with the crossfade it is given then
// (2 s, equal power), one key held past the end. The level of the left ear was read each half second
// from the loop's start against its middle. On notes 48 and 52 `binaural` moved under 1 dB: how far it
// moves depends on where the key's waves stand at the seam. `coloured-noise` (Pink, Brown, White) stayed
// within its own wander, 1 dB.
const MEASURED_AT_THE_SEAM =
  'Measured over 20 s: `binaural / Six a second` dips 8.5 dB for about 2 s on note 60 and swells 2.8 dB on note 57; `isochronic / Six a second` dips 6.4 dB on note 60.'

// The width listen reports, which the last part of the second page speaks of: side over mid, over four
// seconds of one held key at 220 Hz. With nothing after the instrument `binaural` at Ears 1 read 0.0 dB,
// at Ears 0.5 -6.0 dB, and at Ears 0 had no side at all. Through a reverb alone it stayed between -4.3 and
// 2.0 dB (the plain plate, and the hall, wash, bloom and cavern spaces at their middle size), while the
// other ear's tone stood 3 to 14 dB under the ear's own: width says nothing of a fold a reverb makes.

// Beats and breath: what the devices are and what to reach for ----------------------

const OPENING = [
  'Device ids are in backticks; a preset is its device id, a slash and its name. Controls are written as their panels name them (Beat, Slow to); get_device gives the name params take (beat, slowTo) and the range.',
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
  'Each line gives choices: take one. Only one instrument plays at a time; an effect goes on music that is already there.',
  'With all of it: slow tempo (60 to 80 bpm), a few long notes at a moderate touch (a hard chord of many keys can grit), long fades, a tone 10 to 20 dB under the music (the instrument\'s Volume), carriers in the key between 100 and 300 Hz (notes 45 to 62), Depth 0.5 or less unless asked.',
  '- Restful, relaxing: `ear-shift` at Beat 6 on the music that is there; or `binaural` at Beat 6; or `twin-bars` at Beat 1 to 4 with a long Decay.',
  '- Sleep, winding down: slow, quiet, simple music first. Then one of: `binaural` gliding from Beat 10 to 4 over 5 to 20 min; `winding-down` on the music; `isochronic` from Rate 1 to 0.8 at a low Depth; `coloured-noise` towards brown.',
  '- Steady attention, work, study: `band-pulse` on 200 Hz to 1 kHz at Rate 12 to 20; or `isochronic` at Rate 14 to 18. Not a slow beat.',
  '- A lift: a rate that climbs from 8 to 16 (Target and Glide on `binaural` or `isochronic`), or `winding-down` with Direction Quicker.',
  '- Breathing with the sound, meditation: `breath-pacer` with In 5, Out 5 (6 breaths a minute) or In 4, Out 6. Or, for stillness with no count, `still-point` alone. Long holds only when asked for.',
  '- "Binaural beats": `binaural`, or `ear-shift` on a sound that is there. "Isochronic tones": `isochronic`. "Monaural beats": `binaural` or `twin-bars` with Ears 0. "Pink or brown noise": `coloured-noise`, Colour 0.5 or 1. "40 hertz": `isochronic` or `band-pulse` at Rate 40.',
  '- A band by name. Two-ear beat (`binaural`, `ear-shift`): delta 0.5 to 4 Hz, use 2; theta 4 to 8, use 6. Real pulsing (`isochronic`, `band-pulse`, `binaural` at Ears 0): alpha 8 to 13, use 10; the sensorimotor rhythm 12 to 15, use 14; beta 13 to 30, use 16 to 20; gamma 40.',
  '- 432 Hz tuning, the "solfeggio" set, 7.83 Hz: do as asked, as sound, and say there is no good evidence.',
]

const IN_TIME = [
  'Rates in time with the piece',
  'rate = tempo / 60 times 1, 2, 3, 4, 6 or 8. At 60 bpm: 1, 2, 3, 4, 6, 8 Hz. At 75 bpm: 2.5, 5, 10 Hz. No device is told the tempo: set the rate again after set_tempo.',
]

// PRESETS: a line for each wish: what it is for in a word or two, then its presets, each as
// `device id / Preset name` in backticks, as in
//   '- Restful: `binaural / Name of the preset`, `twin-bars / Name of another`',
// Every one here is a device's own preset, which is what the line above them says and how it says to
// load them: `notes.test.ts` fails for one the engine does not have as the device's own.
const PRESETS_TO_START_FROM: readonly string[] = [
  '- Restful: `ear-shift / Six a second`, `binaural / Six a second`, `twin-bars / Slow metal bowl`',
  '- Winding down: `binaural / Ten down to six`, `binaural / Twelve to four`, `isochronic / Slowing from one`, `winding-down / Soft losing pace`',
  '- Noise: `coloured-noise / Pink`, `coloured-noise / Brown`, `coloured-noise / Pink, 4 s swells` (swells of uneven length, so not a pacer to breathe with)',
  '- Attention: `band-pulse / Sixteen mid band`, `isochronic / Eighteen light`',
  '- A lift: `binaural / Eight to sixteen`, `isochronic / Eight to sixteen`, `winding-down / Ever quicker`',
  '- Breathing: `breath-pacer / Five five`, `breath-pacer / Four six`, `breath-pacer / Five slowing to ten`, `still-point / One minute pass`',
  '- On speakers: `binaural / Four in the air`, `ear-shift / Four in the air`',
  '- Forty: `isochronic / Forty smooth`, `band-pulse / Forty, smooth`',
]

const PRESETS = [
  'Presets to start from',
  'Each is the device\'s own preset: it sets that device\'s controls and brings no effects. An instrument\'s: set_instrument with the device id, then set_instrument_params with preset. An effect\'s: add_effect with preset. A preset sets its own Depth, some as far as 1: give a lower Depth in params on top. The bank\'s presets are another kind (list_patches, load_preset) and bring effects of their own.',
  ...PRESETS_TO_START_FROM,
]

const RESEARCH = [
  'What research supports',
  '- Real pulsing (two close tones in one ear, a pulsed tone) drives the hearing system far harder than a two-ear beat.',
  '- A two-ear beat needs headphones, tones under about 1 kHz and rates up to about 30 Hz. It is faint; some barely hear it.',
  '- Whether these sounds pull the brain\'s own rhythms to their rate is unsettled; most careful tests of binaural beats did not find it. Playing a band\'s rate does not reliably bring its state.',
  '- Breathing at about six breaths a minute is the best supported effect here.',
  '- Slow, quiet, simple music helps many people fall asleep.',
  '- Steady noise masks a noisy room. In a quiet room it is not shown to improve sleep, and it may reduce REM sleep.',
  '- The 12 to 15 Hz rhythm is real, but nothing shows that listening to that rate does anything.',
  '- 40 Hz is under study and proves nothing for a healthy listener.',
]

const HOW_TO_SPEAK = [
  'How to speak of it',
  'Say what you added and what is heard: "a pair of tones six hertz apart, one in each ear". You may say what people use it for and that research is mixed. Never promise an effect on mind, sleep, mood or health, and never call it a treatment. Offer headphones when the sound needs them.',
]

const CAUTIONS = [
  'Cautions',
  'Keep it quiet. Stop if dizzy or unwell. Not while driving. With a history of seizures: ask a doctor first. Breathing slower than about 4.5 breaths a minute can cause light-headedness.',
  'When to say which: the first three once, in a line, when you first add one of these. The seizure one whenever something pulses or flickers fast (about 10 times a second and up), or the person speaks of seizures. The breath one when the pacer runs slower than 4.5 breaths a minute (In, Hold, Out and Rest come to more than about 13 s).',
]

const READ_ON = [
  `Before you add any of this to a piece, read the page ${IN_A_PIECE_ID} (get_notes): one instrument at a time, what folds the two ears together, what is saved and exported, and how to check.`,
]

const BEATS_AND_BREATH = page([OPENING, WHAT_THESE_ARE, WISHES, IN_TIME, PRESETS, RESEARCH, HOW_TO_SPEAK, CAUTIONS, READ_ON])

// Beats in a piece: how to put them in so that they work ----------------------------

const IN_A_PIECE_OPENING = [
  `Device ids are in backticks; a preset is its device id, a slash and its name. What each device is and what to reach for is on the page ${BEATS_ID}.`,
]

const ONE_INSTRUMENT = [
  'One instrument at a time',
  '- The "instrument" channel holds one instrument, and there is no second such channel. set_instrument replaces what the keys, MIDI and the chords play; load_preset does too.',
  '- So when the keys or the chords are in use (get_chords says whether the chords play), ask the person before you replace their instrument, or take a route that leaves it alone: an effect, or a made sound.',
  '- A second layer beside one instrument: its own bed (`binaural` has Bed and Colour, a noise under its tones; `breath-pacer` has Air; `isochronic` has Air, which turns part of the tone into noise); a made sound of noise; or an effect on what already plays.',
]

const ROUTES = [
  'Putting it in a piece so it works: three routes',
  '- An effect on what is there: add_effect `ear-shift`, `band-pulse` or `winding-down` on channel "master" (the whole piece), "sound" with soundId (every stroke of one sound) or "instrument". Its clock runs as long as the piece plays. To make the whole piece beat between the ears this comes first: `ear-shift` added to "master" goes last, behind the reverb and the vibe and in front of the limiter, so no reverb has to be turned down.',
  '- A live instrument, for tones, pulses and the pacer: set_instrument with the device id, then set_instrument_params with preset and params. note_on holds keys until note_off. A glide (Target and Glide, or Slow to and Over) starts when a key sounds.',
  `- A made sound (create_sound), for a noise bed: at most ${MADE_SOUND_MAX_SEC} s, and a stroke longer than it repeats it. With loop true the seam is crossfaded, which noise takes without a mark. A tone or a pulse does not: its waves do not line up across the crossfade, so it dips or swells at the seam on every pass, even when rate times durationSec is a whole number. ${MEASURED_AT_THE_SEAM} If a looped tone is asked for all the same, make it and say that it will. A glide or a Halving of minutes cannot live in a made sound.`,
]

const WHAT_STAYS = [
  'What stays with the piece',
  '- Saved with the piece: the effects on every channel, the instrument with its settings, the strokes. An export plays the strokes through those effects.',
  '- A key held with note_on is live only: it is not saved, and not in an export. With the latch on (set_play_tools) notes pressed with note_on sound on after note_off and are in an export from its start to its end; the latch is not saved either.',
  '- The chords (set_chords) play the instrument in time with the piece, and hold keeps them on one chord. The four chords are saved; whether they play is not. They are in an export while they play.',
  '- So after a live instrument, tell the person: a piece opened again is silent there until a key is held or the chords are started.',
]

// The delays named here were measured as the reverbs were: one held key of `binaural` (Beat 6, Ears 1,
// 220 Hz) through the delay alone at its defaults. `analog-delay` left the other ear's tone 68 dB under
// and `grain-delay` 116; `canon` 5 and `orbits` 8, at the worse ear. The delays the bank's presets for
// `binaural` and `twin-bars` carry, as those presets set them, left it 68 dB under or more.
const WHAT_FOLDS = [
  'What folds the two ears together',
  'A two-ear beat (`binaural`, `twin-bars`, `ear-shift`, `still-point` with Ears up) is whole only while each ear keeps its own tone.',
  '- A reverb on the instrument\'s own channel. A delay can fold too, by what it is and how it is set: as they come, `analog-delay` and `grain-delay` keep the ears apart, `canon` and `orbits` do not. set_instrument keeps the chain that was there, and load_preset brings a bank preset\'s effects: most of the bank\'s presets for `binaural` and `twin-bars` have a reverb. Read get_channel "instrument", and take off (remove_effect) or switch off (update_effect with bypass true) what folds.',
  '- The master\'s reverb, for everything that comes from a channel: an instrument, and `ear-shift` on "instrument" or "sound". get_channel "master" lists its effects with index and params. A reverb is usually first: `plate-reverb` on a plain start, another on most new pieces (set_start with no argument reads which). Turn its mix down with update_effect on "master" at that index. Use set_control reverb.mix only when that effect is `plate-reverb`: on any other piece reverb.mix above 0 puts a plate in as a second reverb.',
  `- How far: ${MEASURED_AT_LOW_MIX} So go as low as the piece allows. \`bloom-reverb\` folds at any mix: switch it off with bypass, or use Ears 0. A reverb turned down or off makes the whole piece drier: tell the person what you turned down and why.`,
  '- The vibe (set_vibe): "radio" narrows the whole mix towards mono, and "dust" folds the lows under 150 Hz, more with its amount. "clean" does neither.',
  '- A pan off centre (synth.pan for the instrument, set_sound_mix for a sound).',
  '- For strokes: a row below the top one pans a stroke to a side, dulls it and sends it into the room (set_depth 0 stops that). An effect on a sound\'s channel comes after the row.',
  '- Not folded: `ear-shift` added to "master", which comes after the reverb and the vibe. And Ears 0 anywhere: the beat is then in the air, for speakers too, and survives all of this.',
  ...(MEASURED_AT_THE_OUTPUT ? [`- ${MEASURED_AT_THE_OUTPUT}`] : []),
]

const CHECK = [
  'Check with listen, and say what it measured, not what you heard',
  '- The level: listen on channel "master" gives a line for each channel under channels, with its levelDb. Set the tone 10 to 20 dB under the music there.',
  '- Mono: listen on channel "instrument", while a key is held or with notes, hears the instrument as it leaves its own channel, in front of the master. stereo widthDb null there is mono, both ears the same, as at Ears 0. With nothing after it `binaural` at Ears 1 reads 0 (side as strong as mid) and at Ears 0.5 reads -6.',
  '- It cannot show a fold a reverb makes, on any channel: a reverb is wide by itself, so widthDb stays up (measured: -4 to 2) while each ear gets both tones. For reverbs and delays go by the chains: get_channel "instrument" and "master".',
  '- overTime averages the level over steps of 0.4 s on a listen of 4 s, and never under 0.1 s, so a beat of 6 a second reads steady there, between the ears or in the air. Only a beat slower than about one a second shows as a swell. tones names a pair closer than about 9 Hz as one tone.',
]

const BEATS_IN_A_PIECE = page([IN_A_PIECE_OPENING, ONE_INSTRUMENT, ROUTES, WHAT_STAYS, WHAT_FOLDS, CHECK])


export const AGENT_NOTES: readonly AgentNote[] = [
  {
    id: BEATS_ID,
    title: 'Beats, pulses, noise and breath',
    when: 'The person wants a piece restful or relaxing, for sleep or winding down, for steady attention, work or study, a lift, or to breathe or meditate with; or names binaural beats, isochronic tones, noise colours, 40 hertz or a brainwave band.',
    body: BEATS_AND_BREATH,
  },
  {
    id: IN_A_PIECE_ID,
    title: 'Putting a beat or a breath in a piece',
    when: 'The person wants a beat, a pulse, a noise bed or a breath pacer put into their piece, or says a beat cannot be heard or is not there on headphones. Read it before you add any of these.',
    body: BEATS_IN_A_PIECE,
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
