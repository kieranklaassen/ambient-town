// What goes in and out of the instrument: the live input and what is
// recorded from it, the MIDI map, and the export.

import {
  MIDI_OMNI,
  controlTargetKey,
  describeSource,
  parseControlSource,
} from '@kieranklaassen/live-mix'

import {
  BUFFER_CHOICES,
  bufferFrames,
  namedFrames,
  otherBufferGiven,
  outputTrouble,
  type BufferChoice,
} from '@/audio/audio-output'
import { BOUNCE_FADE_MAX_SEC, BOUNCE_FADE_MIN_SEC, BOUNCE_FADE_SEC } from '@/audio/bounce'
import { FADE_IN_MAX_SEC, FADE_IN_MIN_SEC, FADE_IN_SEC } from '@/audio/fade-in'
import { INPUT_MODES, type InputMode } from '@/audio/input-format'
import { parseLinkInputId } from '@/audio/link-receive'
import { LOSSY_PEAK_CEILING_DB } from '@/audio/loudness'
import { MP3_BITRATE_KBPS } from '@/audio/mp3'
import { MAX_EXPORT_PASSES, MAX_EXPORT_SEC, maxExportPasses } from '@/audio/passes'
import { LIVE_CONTROLS, liveControl, liveControlFor, type LiveControlId } from '@/audio/live-controls'
import {
  EXPORT_FADE_INS,
  EXPORT_FORMATS,
  EXPORT_SHAPES,
  type ExportSettings,
} from '@/pages/live/export-settings'
import { LAYER_FADES_DB, type LayerFadeDb } from '@/pages/live/layer-fade'
import { LINK_INPUT_REFUSALS } from '@/pages/live/live-input-settings'
import { SECOND_INPUT_GAIN_MAX, secondInputDevices } from '@/pages/live/second-input'
import { KEEP_SOURCES, keepLands, type KeepSource } from '@/pages/live/use-keep'
import {
  HIT_GRIDS,
  SING_FEELS,
  SING_GRIDS,
  SING_MODES,
  SING_PITCHES,
  type SingFeel,
  type SingMode,
  type SingPitch,
} from '@/pages/live/use-sing'
import { DYNAMICS_RANGE_DB } from '@/audio/sing-expression'
import { VOICE_SOURCES, voiceCanMove, type VoiceSource } from '@/audio/voice-map'
import { VOWEL_IDS, type VowelEnd } from '@/audio/vowel'

import type { AgentHost } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  number,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import { SOUND_ID, findSound, needEngine } from './shared'
import { findControl } from './mapping'
import { describeStroke } from './strokes'

const CONTROL_ID = choice(
  'One of the fixed controls (see get_mix).',
  LIVE_CONTROLS.map((spec) => spec.id),
)

/**
 * How the input stands when what it is set to is a Link Audio channel another
 * program sends; nothing for a device. `state` is `playing` once its sound
 * comes in, `opening` while its receiver is made, `waiting` while it is
 * switched on and not there (`waitingFor` says for what), `off` otherwise.
 */
function describeLinkInput(host: AgentHost) {
  const { input } = host.state()
  const channel = parseLinkInputId(input.deviceId)
  if (!channel) return {}
  const state = input.enabled ? 'playing' : input.busy ? 'opening' : input.waiting ? 'waiting' : 'off'
  return {
    link: {
      channel: channel.name,
      peerName: channel.peerName,
      state,
      ...(input.notice ? { waitingFor: input.notice } : {}),
      // How far behind its sender the channel plays; null until its first audio has settled it.
      ...(input.enabled ? { delayMs: input.linkDelaySec === null ? null : round(input.linkDelaySec * 1000, 1) } : {}),
    },
  }
}

/** What a second input is set to when no device is named: the first other one there is. */
const ANY_SECOND_DEVICE = 'any'

/**
 * The second device of the live input. `state` is there while it is on:
 * `playing` once its sound comes in, `opening` while the browser opens it,
 * `refused` with the reason in `error`, `waiting` with what for.
 */
function describeSecondInput(host: AgentHost) {
  const { second } = host.state().input
  return {
    on: second.on,
    deviceId: second.deviceId ?? ANY_SECOND_DEVICE,
    channels: second.mode,
    level: round(second.gain, 3),
    voiceOver: second.voiceOver,
    ...(second.on
      ? { state: second.enabled ? 'playing' : second.busy ? 'opening' : second.error ? 'refused' : 'waiting' }
      : {}),
    ...(second.enabled ? { device: second.deviceLabel } : {}),
    ...(second.on && second.error ? { error: second.error } : {}),
    ...(second.on && second.notice ? { waitingFor: second.notice } : {}),
  }
}

function describeInput(host: AgentHost) {
  const state = host.state()
  const round3 = (value: number | null | undefined) => (value == null ? null : round(value * 1000, 1))
  return {
    enabled: state.input.enabled,
    device: state.input.deviceLabel,
    deviceId: state.input.deviceId,
    devices: state.input.devices.map(({ id, label, link }) => ({
      deviceId: id,
      name: label,
      // A Link Audio channel another program sends: the channel's name and the program's.
      ...(link ? { kind: 'link', channel: link.name, peerName: link.peerName } : {}),
      // The top bar is saying this one has appeared, with a press that takes it as the input.
      ...(state.input.linkOffers.includes(id) ? { announced: true } : {}),
    })),
    ...describeLinkInput(host),
    second: describeSecondInput(host),
    channels: state.input.mode,
    monitor: state.controls['input.monitor'] >= 0.5,
    level: round(state.controls['input.level'], 3),
    pan: round(state.controls['input.pan'], 3),
    error: state.input.error,
    takes: {
      withEffects: state.input.recordWet,
      layerFadeDb: state.input.layerFadeDb,
      movedEarlierMs: round3(state.input.takeLatency.sec),
      movedEarlierBy: state.input.takeLatency.source,
      ...(state.input.takeLatency.settling ? { settling: true } : {}),
    },
    latency: state.latency
      ? {
          baseMs: round3(state.latency.baseLatencySec),
          outputMs: round3(state.latency.outputLatencySec),
          measuredRoundTripMs: round3(state.measurement?.roundTripSec),
        }
      : null,
  }
}

/** The channels whose sections land on the timeline: what keep_played can be asked for by name. */
const KEEP_PLAYED_CHANNELS = ['keys', 'input'] as const

/** The system's own output, as a device id an agent can name. */
const SYSTEM_OUTPUT = 'system'

/** A buffer as the tool names it: a schema's choices are all of one type, so the numbers go as text. */
const BUFFER_NAMES = BUFFER_CHOICES.map(String)

function bufferChoice(name: string): BufferChoice {
  const found = BUFFER_CHOICES.find((buffer) => String(buffer) === name)
  if (found === undefined) fail(`There is no buffer "${name}". The choices are ${BUFFER_NAMES.join(', ')}.`)
  return found
}

function describeOutput(host: AgentHost) {
  const { output, latency } = host.state()
  const ms = (seconds: number) => round(seconds * 1000, 1)
  // By the rate the output runs at now: the app's own, unless the sound is converted on its way to a device at another.
  const trouble = outputTrouble({
    label: output.activeLabel,
    sampleRate: output.resampledFromHz ?? latency?.sampleRate ?? null,
  })
  const given = otherBufferGiven(output.runningBuffer, latency)
  const notes = [
    !output.supported && 'This browser plays to the system output and cannot choose another.',
    output.error,
    output.missing && 'The chosen output is not connected: the sound goes to the system output until it is back.',
    trouble === 'call-mode' &&
      'The output runs at call quality: a Bluetooth headset drops to that while its own microphone is in use. Another input or output, then a new start of the app, brings the full rate back.',
    trouble === 'bluetooth' && 'A Bluetooth output adds a delay of its own, a tenth to a quarter of a second, that these figures cannot see.',
    output.resampledFromHz !== null &&
      latency &&
      `The output runs at ${output.resampledFromHz} Hz and the app at ${latency.sampleRate} Hz, converted on the way out, until the app starts again.`,
    given !== null &&
      `The output gave ${given} frames where ${namedFrames(output.runningBuffer)} were asked for: a device takes only its own sizes.`,
    output.buffer !== output.runningBuffer &&
      `Buffer ${output.buffer} is taken when the app starts again; the person starts it again in Settings, Audio.`,
    output.supported && output.devices.length === 0 && 'The browser lists no outputs by name until the person has allowed the microphone.',
  ].filter((note): note is string => typeof note === 'string')
  return {
    deviceId: output.deviceId ?? SYSTEM_OUTPUT,
    playingOn: output.activeLabel ?? (output.activeId === null ? 'the system output' : output.activeId),
    devices: [
      { deviceId: SYSTEM_OUTPUT, name: output.systemLabel ? `System: ${output.systemLabel}` : 'System output' },
      ...output.devices.map(({ id, label }) => ({ deviceId: id, name: label })),
    ],
    buffer: String(output.buffer),
    runningOn: latency
      ? {
          buffer: String(output.runningBuffer),
          sampleRate: latency.sampleRate,
          bufferFrames: bufferFrames(latency),
          bufferMs: ms(latency.baseLatencySec),
          // What the browser reports from the buffer to the device; 0 where it does not say.
          deviceMs: ms(latency.outputLatencySec),
          outMs: ms(latency.baseLatencySec + latency.outputLatencySec),
        }
      : null,
    ...(notes.length > 0 ? { notes } : {}),
  }
}

/** Every take the Takes tab lists, with whether it is on the field. */
function describeTakes(host: AgentHost) {
  const state = host.state()
  return state.sounds
    .filter((sound) => sound.source === 'take')
    .map((take) => ({
      soundId: take.id,
      name: take.name,
      durationSec: round(take.durationSec ?? 0, 2),
      onField: state.takesInUse.has(take.id),
    }))
}

/** What Keep and Record take of a voice that plays the Keys, as a tool says it. */
const MICROPHONE_SAID = {
  keys: 'in no take while the voice plays the Keys: keep_played keeps the notes the instrument played, and set_recording records them',
  first: 'on the second input, which is out of the Mic channel while the voice plays the Keys: the first input is kept and recorded without it',
  voice: 'kept and recorded as ever, beside the notes',
} as const

function describeRecording(host: AgentHost) {
  const state = host.state()
  return {
    recording: state.recording.state === 'recording' || state.recording.state === 'finishing',
    // What a take is of: the live input, or the Keys while a voice plays them and is not kept too.
    records: state.sing.plays && state.sing.takes === 'keys' ? 'what the voice plays on the Keys' : 'the live input',
    transport: state.transport,
    playheadSec: round(state.playheadSec, 2),
    takes: describeTakes(host),
    ...(state.takesPersistent ? {} : { note: 'This browser is not keeping takes: they last until the page closes.' }),
  }
}

function describeKeep(host: AgentHost) {
  const { keep } = host.state()
  return {
    from: keep.source,
    keeping: keep.state === 'keeping',
    heldSec: round(keep.heldSec, 2),
    // What the field shows of the buffer: each section of the playing, where it would land.
    sections: keep.sections.map((section) => ({
      from: section.from,
      startSec: round(section.startSec, 2),
      durationSec: round(section.durationSec, 2),
      notes: section.notes,
      ...(section.newest ? { newest: true } : {}),
    })),
    becomes: keepLands(keep.source) ? 'a take with its strokes on the timeline, where it was played' : 'a take that is made the brush',
  }
}

/** One of the two vowels, as a tool says it: by name, or as the two resonances that were learned from the voice. */
function describeVowel(end: VowelEnd) {
  return typeof end === 'string' ? end : { learned: true, f1Hz: Math.round(end.f1), f2Hz: Math.round(end.f2) }
}

function describeSing(host: AgentHost) {
  const { sing, keep, input } = host.state()
  const hits = sing.mode === 'hits'
  // The step a kept hit moves to: the hits' own step is a quarter of a beat.
  const hitStepSec = sing.hitGrid > 0 ? (sing.gridSec * 4) / sing.hitGrid : 0
  const part = (amount: number, to: string) => (amount < 1 ? `${Math.round(amount * 100)}% of the way ${to}` : to)
  return {
    on: sing.on,
    ...(sing.busy ? { opening: true } : {}),
    // The voice's microphone: the second input device while one plays in, else the live input.
    listensTo: input.second.enabled ? 'second input' : 'live input',
    mode: sing.mode,
    snap: sing.snap,
    pitch: sing.pitch,
    pull: round(sing.pull, 2),
    grid: sing.grid,
    hitGrid: sing.hitGrid,
    tight: round(sing.tight, 2),
    feel: sing.feel,
    dynamics: round(sing.dynamics, 2),
    playNotes: sing.notes,
    keepVoice: sing.voice,
    vowelFrom: describeVowel(sing.vowelFrom),
    vowelTo: describeVowel(sing.vowelTo),
    ...(sing.learning ? { learning: sing.learning === 'from' ? 'waiting for the first vowel' : 'waiting for the second vowel' } : {}),
    // The knobs the voice moves, and over what part of each one's travel.
    moves: sing.moves.map((move) => ({
      source: move.source,
      control: move.key,
      name: move.label,
      from: round(move.range.from, 2),
      to: round(move.range.to, 2),
      // Its effect or its channel was removed: it moves nothing until the knob is back.
      ...(move.gone ? { gone: true } : {}),
    })),
    ...(sing.picking ? { picking: sing.picking } : {}),
    // The voice plays the Keys now: what Voice in the Play block of the Keys says, and switches.
    playsKeys: sing.plays,
    // What Keep and Record take of the microphone while it does.
    ...(!hits && sing.notes ? { microphone: MICROPHONE_SAID[sing.takes] } : {}),
    plays: hits
      ? `slices of the voice, ${
          sing.hitGrid > 0
            ? `each moved ${part(sing.tight, `to the nearest step of ${round(hitStepSec, 3)} s`)}`
            : 'where they fell'
        }`
      : !sing.notes
        ? 'no notes: the voice only moves its knobs'
        : `the instrument under the keys, ${
            sing.pitch === 'free'
              ? 'each note where it was sung'
              : sing.pitch === 'key'
                ? `each note taken ${part(sing.pull, "to the piece's key")}`
                : `each note ${sing.pull < 1 ? `taken ${part(sing.pull, 'to the nearest key')}` : 'the nearest key'}`
          }`,
    keepFrom: keep.source,
    // What it heard in the last seconds, oldest first: how long ago each began.
    heard: {
      notes: sing.heard.notes.map((sung) => ({
        note: sung.pitch,
        name: sung.name,
        agoSec: round(sung.agoSec, 2),
        ...(sung.durationSec === null ? { sounding: true } : { durationSec: round(sung.durationSec, 2) }),
        loud: round(sung.loud, 2),
      })),
      hits: sing.heard.hits.map((hit) => ({ sound: hit.band, agoSec: round(hit.agoSec, 2) })),
      // The voice now: how loud (0 to 1 of its own range) and where its vowel stands between the two (0 to 1).
      loudness: round(sing.heard.loudness, 2),
      vowel: sing.heard.vowel === null ? null : round(sing.heard.vowel, 2),
      ...(sing.heard.formants
        ? { formants: { f1Hz: Math.round(sing.heard.formants.f1), f2Hz: Math.round(sing.heard.formants.f2) } }
        : {}),
    },
    ...(sing.note ? { note: sing.note } : {}),
  }
}

function describeMidiMap(host: AgentHost) {
  const learning = host.surface.learning
  return {
    mappings: host.surface.table.flatMap((mapping) => {
      const spec = liveControlFor(mapping.target)
      return spec
        ? [{ controlId: spec.id, name: `${spec.group} ${spec.label}`, source: describeSource(mapping.source) }]
        : []
    }),
    learning: learning ? (liveControlFor(learning)?.id ?? controlTargetKey(learning)) : null,
  }
}

export const ioTools: AgentTool[] = [
  {
    name: 'set_live_input',
    title: 'Live input on or off',
    description:
      'Turns the microphone or instrument input on or off: the switch on the Mic channel ("input"). Turning it on makes the browser ask the person for the microphone the first time; only they can answer that. When the device is a Link Audio channel (set_input_source) no microphone is asked for: the channel plays in if it is in the Link session, and is otherwise waited for (link.state "waiting", with what for) and attaches by itself when it appears. Its level, pan and monitoring are set_control\'s input.level, input.pan and input.monitor.',
    area: 'input',
    input: object({ enabled: boolean('Capture the input.') }, ['enabled']),
    needsAudio: true,
    run: async (args: { enabled: boolean }, host) => {
      needEngine(host)
      if (args.enabled) await host.enableLiveInput()
      else host.disableLiveInput()
      await host.settle()
      const input = describeInput(host)
      const { waiting, busy, kind } = host.state().input
      // A Link channel that is not there yet is switched on and waited for: that is not a failure.
      if (args.enabled && !input.enabled && !waiting && !busy) {
        if (kind === 'link') fail(`The live input did not start: ${(input.error ?? 'the Link channel could not be listened to').replace(/\.$/, '')}.`)
        fail(`The live input did not start: ${(input.error ?? 'the browser did not give a microphone').replace(/\.$/, '')}. The person has to allow the microphone for this page.`)
      }
      return input
    },
  },
  {
    name: 'get_live_input',
    title: 'Read the live input',
    description:
'The live input as its panel shows it: on or off, the device and the devices there are to choose from, which channels are used, monitoring, level and pan, how takes are recorded (with the input\'s effects or not, how far earlier layers fade each pass, how far a take is moved earlier to sit where it was played), and the latency figures (the audio context\'s own, and the measured round trip once measure_latency has run). In the desktop app with Ableton Link on (set_link), the audio channels other Link programs send (Ableton Live 12.4 or later, for one) are listed after the hardware inputs, marked kind "link" with the channel and the program that sends it. One marked announced has just appeared, and the top bar offers it to the person with a press that does what set_input_source and then set_live_input do. While the input is set to one, link says how it stands (playing, opening, waiting and what for, or off) and delayMs how far behind its sender it plays, and its takes are movedEarlierBy "link": placed by the beat Link carries, exactly, with nothing measured. second is a second device playing in beside the first on the same channel (set_second_input): whether it is on, its device, channels and own level, and how it stands.',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeInput(host),
  },
  {
    name: 'set_input_source',
    title: 'Choose the input device and how takes are recorded',
    description:
'Sets what the live input listens to and how it is recorded; give only what should change. deviceId picks the device (from get_live_input; "default" is whatever the browser offers first, and names only show once the person has allowed the microphone). A deviceId of kind "link" is another program\'s audio sent over Ableton Link: it needs no microphone, comes in where a microphone would (heard, recorded as takes on the beat, painted with), and stays the same id from session to session; one that is not in the session now is waited for once the input is on. channels: stereo keeps inputs 1 and 2 left and right, mono sums them into the middle, left and right take input 1 or 2 alone, in the middle (a microphone or guitar on one socket of an interface). recordWithEffects: takes carry the input channel\'s effects and level (true), or the input as it comes in (false). layerFadeDb makes the looper a tape loop: each time the loop lays down a new layer, the earlier layers of that recording drop by this many dB on their mixer rows (0 keeps them).',
    area: 'input',
    input: object({
      deviceId: string('A deviceId from get_live_input, or "default".'),
      channels: choice('Which of the device\'s channels are used.', INPUT_MODES),
      recordWithEffects: boolean('Record takes after the input\'s effects and level.'),
      layerFadeDb: choice('How many dB earlier layers drop each pass; 0 keeps them.', LAYER_FADES_DB),
    }),
    run: async (
      args: { deviceId?: string; channels?: InputMode; recordWithEffects?: boolean; layerFadeDb?: LayerFadeDb },
      host,
    ) => {
      if (args.deviceId !== undefined) {
        const state = host.state()
        const known = args.deviceId === 'default' || state.input.devices.some((device) => device.id === args.deviceId)
        // A Link channel is named by an id that outlasts the session, so one that is not there now can be asked for.
        const channel = parseLinkInputId(args.deviceId)
        if (channel && state.input.linkInputs === 'absent') fail(LINK_INPUT_REFUSALS.browser)
        if (channel && state.input.linkInputs === 'unsupported') fail(LINK_INPUT_REFUSALS.unsupported)
        if (!known && !channel) fail(`There is no input device "${args.deviceId}". get_live_input lists the ones there are; "default" always works.`)
        host.setInputDevice(args.deviceId === 'default' ? null : args.deviceId)
      }
      if (args.channels !== undefined) host.setInputMode(args.channels)
      if (args.recordWithEffects !== undefined) host.setRecordWet(args.recordWithEffects)
      if (args.layerFadeDb !== undefined) host.setLayerFade(args.layerFadeDb)
      await host.settle()
      return describeInput(host)
    },
  },
  {
    name: 'set_second_input',
    title: 'A second input device beside the first',
    description:
      `A second device playing in at the same time as the first, on the same Mic channel ("input"): a microphone on its own lead beside an audio interface, say. Give only what should change. on true has it play in whenever the live input is on; this never opens a microphone by itself, so with the input off it waits (state "waiting"), and set_live_input opens both. on false takes it out. deviceId picks it from the devices get_live_input lists ("any" is the first one listed that the first input is not on); it is never a Link channel, and never the device the first input is on, since the same sound twice is only louder. channels are the second device's own, as set_input_source's are the first's. level is its own, 0 to ${SECOND_INPUT_GAIN_MAX} (1 is as it comes in): how it sits against the first device before the two meet. From there both go through the channel's effects, level, pan and monitor switch, and Record and Keep hear both. Sing (set_sing) listens to the second device alone while one plays in: it is taken as the voice's microphone. voiceOver true sends it another way, for a microphone to speak over the music: past the Mic channel's effects, level, pan and monitor switch and past the master's reverb, vibe, Tone and effects, into the master's limiter alone (straight to the output when the limiter was taken off). It is then heard whether monitor is on or not, only its level sets how loud, and it is in no take of the input: Record and Keep hear the first device alone (Sing still listens to it), while what records the whole output after the limiter (Tape from the piece, the master over Link) has it. What it costs: two devices keep time by two clocks, so the one that is not also the output can drop a moment of sound now and then, and the two arrive a few milliseconds apart; takes are placed by the first device's latency. Chrome and the desktop app can do it; Safari plays one device at a time, and says so in error. It is the person's machine's, kept in the browser: not saved with the piece, and undo does not touch it. get_live_input reports it as second.`,
    area: 'input',
    input: object({
      on: boolean('A second device plays in whenever the live input is on.'),
      deviceId: string('A deviceId from get_live_input, or "any".'),
      channels: choice('Which of the second device\'s channels are used.', INPUT_MODES),
      level: number('The second device\'s own level; 1 is as it comes in.', { minimum: 0, maximum: SECOND_INPUT_GAIN_MAX }),
      voiceOver: boolean('A voice over: dry, past the channel\'s effects and the master\'s reverb, into the limiter alone.'),
    }),
    run: async (
      args: { on?: boolean; deviceId?: string; channels?: InputMode; level?: number; voiceOver?: boolean },
      host,
    ) => {
      const { input } = host.state()
      if (args.deviceId !== undefined && args.deviceId !== ANY_SECOND_DEVICE) {
        if (parseLinkInputId(args.deviceId)) fail('A Link channel cannot be the second input: it comes in as the first (set_input_source), and a device can be second beside it.')
        const listed = input.devices.find((device) => device.id === args.deviceId && !device.link)
        if (!listed) fail(`There is no input device "${args.deviceId}". get_live_input lists the ones there are; "${ANY_SECOND_DEVICE}" takes the first other one.`)
        if (!secondInputDevices(input.devices, input.second.firstDeviceId).some((device) => device.id === args.deviceId)) {
          fail(`"${listed.label}" is the device the first input is on. Pick another, or "${ANY_SECOND_DEVICE}".`)
        }
      }
      host.setSecondInput({
        ...(args.on !== undefined ? { on: args.on } : {}),
        ...(args.deviceId !== undefined ? { deviceId: args.deviceId === ANY_SECOND_DEVICE ? null : args.deviceId } : {}),
        ...(args.channels !== undefined ? { mode: args.channels } : {}),
        ...(args.level !== undefined ? { gain: args.level } : {}),
        ...(args.voiceOver !== undefined ? { voiceOver: args.voiceOver } : {}),
      })
      await host.settle()
      return describeInput(host)
    },
  },
  {
    name: 'get_audio_output',
    title: 'Read the audio output',
    description:
      'Where the sound goes out and how fast, as Settings, Audio shows it: the output device chosen and the ones there are, the buffer asked for (min is the smallest the device gives, 128 frames where it can; the numbers are frames, and a device rounds them to its own sizes), and what audio is running on now: sample rate, the buffer the device gave, and the milliseconds from the app to the device. notes says what stands in the way, such as a Bluetooth headset in call mode. These belong to the person\'s machine, not the piece: they are not saved with it and undo does not touch them.',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeOutput(host),
  },
  {
    name: 'set_audio_output',
    title: 'Choose the output device and the buffer',
    description:
      'Sets where the sound goes out and the buffer the device is asked for; give only what should change. deviceId picks the output (from get_audio_output; "system" follows whatever the computer plays to) and what is playing moves at once. buffer: "min" for the shortest wait between a key and its sound, a larger one ("256" to "2048") when a heavy piece crackles (get_performance counts the dropouts). A buffer is fixed when audio starts, so it is kept and taken when the app next starts; starting it again is the person\'s, in Settings, Audio, since it would end this conversation.',
    area: 'input',
    input: object({
      deviceId: string('A deviceId from get_audio_output, or "system".'),
      buffer: choice('The buffer to ask the output for: "min", or frames.', BUFFER_NAMES),
    }),
    run: async (args: { deviceId?: string; buffer?: string }, host) => {
      const buffer = args.buffer === undefined ? undefined : bufferChoice(args.buffer)
      if (args.deviceId !== undefined) {
        const { output } = host.state()
        const system = args.deviceId === SYSTEM_OUTPUT
        if (!system && !output.supported) fail('This browser plays to the system output and cannot choose another.')
        if (!system && !output.devices.some((device) => device.id === args.deviceId)) {
          fail(`There is no output device "${args.deviceId}". get_audio_output lists the ones there are; "system" always works.`)
        }
        const moved = await host.setOutputDevice(system ? null : args.deviceId)
        await host.settle()
        if (!moved) fail(`The output did not move: ${host.state().output.error ?? 'the browser refused the device'}.`)
      }
      if (buffer !== undefined) host.setOutputBuffer(buffer)
      await host.settle()
      return describeOutput(host)
    },
  },
  {
    name: 'set_recording',
    title: 'Record the live input',
    description:
      'Starts or stops recording the live input onto the timeline: the record button (F9, as in Ableton Live). Starting opens the input if it is off (the first time, the browser asks the person for the microphone), runs the loop if it is not running, and records from where the playhead is. Each time the loop comes round, what was played lands as a take: a new sound (source "take" in list_sounds) with a stroke of its own on free rows, and the next pass is recorded over it. While a voice plays the Keys and is not kept too (set_sing: playsKeys, with keepVoice off), a take is of what the instrument plays, laid where it was sung, and not of the microphone; records says which it is now. Both work while the loop plays and neither stops, restarts or moves it. Stopping ends the take where the playhead is and leaves the loop playing; that last take lands a moment later, so read list_sounds again for it. Recording stays on when the playhead is moved, the loop or the tempo changes, or Link pulls the field into step: the layer in hand ends there and the next starts where the playhead is. Only this, the record button or stopping the transport ends it. What was played into the input with nothing recording can still be kept: keep_played. What is recorded is what the person plays into the input: you cannot play into it. A pass with nothing played into it is not kept.',
    area: 'input',
    input: object({ recording: boolean('Record (true), or stop recording (false).') }, ['recording']),
    needsAudio: true,
    run: async (args: { recording: boolean }, host) => {
      needEngine(host)
      if (args.recording) await host.startRecording()
      else await host.stopRecording()
      await host.settle()
      const state = host.state()
      if (args.recording && state.recording.state !== 'recording') {
        // The record button does nothing while the take before is still landing, or while a start is under way:
        // an error the page still shows then is an older one.
        const waiting =
          state.recording.state === 'finishing'
            ? 'the take before it is still being put on the timeline. Ask again in a moment.'
            : state.recording.state === 'arming'
              ? 'it is already being started. Ask again in a moment.'
              : null
        fail(`Recording did not start: ${waiting ?? state.recording.error ?? state.input.error ?? 'the live input is not on'}`)
      }
      return describeRecording(host)
    },
  },
  {
    name: 'keep_played',
    title: 'Keep what was just played',
    description:
      'Keeps what just sounded as strokes, after the fact: the Keep button (Mod+Shift+C, Capture MIDI in Ableton Live), or a press on a section drawn on the timeline. Nothing has to be armed: what is played always runs into a buffer that holds the last pass of the loop (32 seconds at 120 bpm). By default that is everything played by hand: what the keys play, your note_on and play_notes and the chords included, after the instrument\'s effects, and beside it the live input while it is on, each as takes of its own ("Keys 3", "Input 4"). A voice that plays the Keys (set_sing: playsKeys) is the exception: it is kept as the notes it played and not as the microphone beside them, unless keepVoice is on or Keep is pointed at "input". What is held is drawn on the timeline as it is played, the sound and the notes, cut into sections wherever the playing paused: no key down for 2 seconds on the keys, 2 seconds of silence on the input, where silence is measured against the input\'s own hiss (sections in set_keep_source and here, each with the channel it is from). Without at this keeps everything that is drawn, each section as a take of its own (source "take" in list_sounds); with at (a time on the loop in seconds) only the section drawn there, the input\'s or the keys\' when from names one. While a take is being recorded (set_recording) the input is not held here as well: the take keeps it. While the loop runs a take\'s strokes land where the playhead was as each note sounded, two strokes when the section ran past the end of the loop; with the loop stopped only the newest section is held and it lands at the playhead. Sections whose sound runs into each other overlap by a fifth of a second and fade across, so kept together they play what was played. Sound that is still ringing is waited for, up to 8 seconds, until it dies away or the next note is struck, so call this after the notes have ended. From "strokes" or "mix" (set_keep_source) the last pass becomes one take that is made the brush, and no stroke is laid: it would play over the strokes it was made from. It is audio, so it cannot be re-voiced afterwards; create_sound keeps notes as a recipe instead. Fails when nothing sounded on the channel in the last pass, or no section is drawn at that time.',
    area: 'input',
    input: object({
      at: number('A time on the loop, in seconds: keeps only the section drawn there. Left out, every section.', { minimum: 0 }),
      from: choice('With at: the channel the section was played on, where the keys and the input both have one there.', KEEP_PLAYED_CHANNELS),
    }),
    needsAudio: true,
    run: async (args: { at?: number; from?: 'keys' | 'input' }, host) => {
      needEngine(host)
      const outcome = await host.keepPlayed(args.at, args.from)
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return {
        kept: outcome.takes.map((take) => ({
          soundId: take.soundId,
          name: take.name,
          durationSec: round(take.durationSec, 2),
          notes: take.notes,
          strokes: take.strokes.map((stroke) => describeStroke(stroke)),
        })),
        ...describeKeep(host),
        ...(host.state().takesPersistent ? {} : { note: 'This browser is not keeping takes: they last until the page closes.' }),
      }
    },
  },
  {
    name: 'set_keep_source',
    title: 'Choose what Keep listens to',
    description:
      'Chooses what Keep listens to: the picker beside the Keep button. played (the default) is everything played by hand, the keys and the live input together, each in a buffer of its own; keys is only what the keys, a MIDI keyboard, the chords and your own notes play, after the instrument\'s effects and level; input is only the live input, as takes are recorded; strokes is all painted sound with every stroke\'s effects and room, so the last pass can be folded into one new brush (solo sounds first to fold only those); mix is everything as it leaves the master (taken before the Master limiter\'s Auto gain where that is on, so the take is not turned up a second time when it is played). Changing it lets go of what was held of a channel it no longer listens to. Without from it only reports: the channel, how many seconds keep_played would keep right now (heldSec, 0 when nothing has sounded in the last pass), the sections drawn on the timeline (where each would land, how long it is, how many notes are in it; a section that runs past the end of the loop is two entries), and what a kept section becomes.',
    area: 'input',
    input: object({ from: choice('What Keep listens to.', KEEP_SOURCES) }),
    run: async (args: { from?: KeepSource }, host) => {
      if (args.from !== undefined) host.setKeepSource(args.from)
      await host.settle()
      return describeKeep(host)
    },
  },
  {
    name: 'set_sing',
    title: 'Sing it in: notes or hits from the voice',
    description:
      'Sing, in the Record panel beside Input (the chain of the Mic): the person hums, sings or whistles into the live input and it becomes music, or makes mouth sounds and they become percussion. on switches the listening on or off; on opens the live input if it is off, as Record does (the first time, the browser asks the person for the microphone), and fails with the reason when there is none. on true with mode "voice" and playNotes true is the voice playing the Keys: Voice, in the Play block of the Keys chain, is the same switch, and playsKeys says how it stands. While it does, the microphone itself is in no take unless keepVoice is on: keep_played keeps the notes the instrument played, and set_recording records them in place of the input (microphone says which). mode "voice": the pitch of one voice is followed, and where it settles a note plays the instrument under the keys, through its effects; a slide between two notes is nobody\'s note and vibrato is sung through. mode "hits": sounds like "boom", "ka" and "tss" are found as hits and sorted by their sound into low, mid and high. How much is quantized, in voice: pitch says what a note is pulled to ("key": the nearest note of the piece\'s key, which set_play_tools sets; "keys": the nearest key of the keyboard; "free": nothing, it sounds where it was sung, between two keys too), pull how far (1 all the way, 0.5 half way, 0 not at all), grid the step a note sung a little ahead of it waits for while the piece plays (steps in a beat: 1, 2 or 4; 0 for none; a note sung after its step plays at once), and tight how far it goes to that step. In hits, hitGrid is the step each kept hit is moved to (2 or 4 in a beat, 0 for none) and tight how far. snap is the one switch these once were: in voice true is pitch "key" and false "keys"; in hits true is the grid and false none. feel says how readily a turn of the voice is a new note: "quick" finds short ornaments, "steady" holds through a wide vibrato and an unsure pitch, "even" is between. dynamics is how much the loudness of the voice is in how loud a note plays (0: every note the same; 1: the softest ' +
      DYNAMICS_RANGE_DB +
      ' dB down), measured against the voice\'s own range. playNotes false has the voice play no notes and only move the knobs it was given (map_voice). keepVoice, in voice, keeps the voice itself too: keep_sung lays it as a take beside the notes, and keep_played and set_recording take the microphone as ever. vowelFrom and vowelTo are the two vowels a knob given to the vowel goes between (oo, oh, ah, eh, ee): two different ones, and one alone set to the vowel the other has turns the two round. learn true takes them from the person\'s own voice instead, as they hold one vowel and then another with Sing listening in voice (give on true with it if Sing is off; learn false stops waiting). Without arguments it only reports: how Sing stands, the knobs the voice moves, and what it heard in the last seconds (heard.notes with each note\'s number, name and how loud it was sung, heard.hits with each sound, heard.loudness and heard.vowel as the voice stands now). While a second input device plays in (set_second_input) Sing listens to that one alone, as it comes in, a voice over or not: the voice\'s microphone, and not the instrument on the first; listensTo says which. While that voice plays the Keys with keepVoice off, the second device is out of the Mic channel, so the first is heard, kept and recorded without it. What is sung is the person\'s: you cannot sing into the input. Nothing is on the timeline until it is kept: keep_sung. The choices are kept in the browser, not in the piece. With speakers the microphone hears the instrument too, so headphones are better.',
    area: 'input',
    input: object({
      on: boolean('Listen to the live input (true), or stop listening (false).'),
      mode: choice('What is listened for: a sung line that plays the instrument, or mouth percussion.', SING_MODES),
      pitch: choice('Voice: what each note is pulled to. The piece\'s key, the nearest key of the keyboard, or nothing.', SING_PITCHES),
      pull: number('Voice: how far each note is pulled, 0 (it stays where it was sung) to 1 (all the way).', { minimum: 0, maximum: 1 }),
      grid: choice('Voice: the step a note waits for, as steps in a beat; 0 for none.', SING_GRIDS),
      hitGrid: choice('Hits: the step a kept hit is moved to, as steps in a beat; 0 for none.', HIT_GRIDS),
      tight: number('How far a note or a hit goes to its step, 0 to 1.', { minimum: 0, maximum: 1 }),
      snap: boolean('The one switch. Voice: notes go to the key of the piece (true) or the nearest key (false). Hits: kept hits go onto the grid.'),
      feel: choice('Voice: how readily a turn of the voice is a new note.', SING_FEELS),
      dynamics: number('Voice: how much the loudness of the voice is in how loud a note plays, 0 to 1.', { minimum: 0, maximum: 1 }),
      playNotes: boolean('Voice: sung notes play the instrument (true), or the voice only moves its knobs (false).'),
      keepVoice: boolean('Voice: the voice itself is kept and recorded too, beside the notes (true). False, the microphone is in no take while it plays the Keys.'),
      vowelFrom: choice('The vowel at which a knob the vowel moves stands at the start of its range.', VOWEL_IDS),
      vowelTo: choice('The vowel at which it stands at the end of its range.', VOWEL_IDS),
      learn: boolean('Take the two vowels from the person\'s voice: true waits for them to hold one, then another; false stops waiting.'),
    }),
    run: async (
      args: {
        on?: boolean
        mode?: SingMode
        pitch?: SingPitch
        pull?: number
        grid?: number
        hitGrid?: number
        tight?: number
        snap?: boolean
        feel?: SingFeel
        dynamics?: number
        playNotes?: boolean
        keepVoice?: boolean
        vowelFrom?: string
        vowelTo?: string
        learn?: boolean
      },
      host,
    ) => {
      if (args.on === true) needEngine(host)
      const { learn, playNotes, keepVoice, ...rest } = args
      // What cannot be done is said before anything is changed.
      const now = host.state().sing
      if (args.vowelFrom !== undefined && args.vowelFrom === args.vowelTo) {
        fail('vowelFrom and vowelTo are the same vowel: a knob goes from one to the other, so give two. One alone, set to the vowel the other has, turns the two round.')
      }
      if (learn === true) {
        if (args.on === false) fail('Learn listens to the voice: it cannot begin as Sing is switched off. Leave on out, or give on true.')
        if ((args.mode ?? now.mode) !== 'voice') fail('Learn listens to a sung vowel: set mode "voice". Hits have no vowel.')
        if (args.on !== true && !now.on) fail('Learn listens to the voice: give on true with it, so that Sing is listening.')
      }
      const change = { ...rest, notes: playNotes, voice: keepVoice }
      if (Object.values(change).some((value) => value !== undefined)) await host.setSing(change)
      await host.settle()
      if (args.on === true && !host.state().sing.on) {
        fail(`Sing was not switched on: ${host.state().sing.note ?? 'the live input is not on'}`)
      }
      if (learn === true) {
        if (!host.learnVowels()) {
          await host.settle()
          fail(`Learn did not begin: ${host.state().sing.note ?? 'Sing is not listening for a voice.'}`)
        }
      } else if (learn === false) {
        host.stopLearningVowels()
      }
      await host.settle()
      return describeSing(host)
    },
  },
  {
    name: 'map_voice',
    title: 'Give a knob to the voice',
    description:
      'Gives a knob or a fader to the voice, so that singing moves it as a hand on a mod wheel would: Moves, in Sing. source "vowel" follows the vowel the person shapes, from vowelFrom (the knob at the start of its range) to vowelTo (at the end), so singing from O to A opens a filter; source "loudness" follows how loud they sing, from no voice to their loudest. control names the knob by its id from get_map (controls: true lists them): an effect\'s parameter ("device:<id>:<parameter>"), the instrument\'s, a mixer fader or pan ("strip:synth:level"), the master, the reverb, a dial of the performance ("macro:perform.tone"). A button has no position and a switch (mute, solo, the microphone\'s monitor) only two: both are refused. from and to say over what part of its travel the knob is moved, as shares of it (0 to 1; to below from turns it the other way); with neither, from where the knob stands now to the top of its travel. Giving a knob that the source already moves sets its range. filter true (vowel only, no control) is Add a filter: a low-pass is put after the effects of the Keys, closed to a dark sound, and its frequency is the vowel\'s, one undo step for the filter; it is refused while the vowel already moves a filter on the Keys. pick true starts Pick a knob for the person instead: every knob and fader is boxed and the next one they click is the source\'s (pick false leaves it; voice mode only). A source may move several knobs; a knob has one source. A knob the voice moved stays where the voice left it and is saved there with the piece, but where the voice puts it is no undo step: undo goes to the last edit made by hand or by you. The knobs are kept in the browser, not in the piece, and only move while Sing listens in voice (set_sing). A knob that is no longer in the piece (its effect was removed) is listed with gone true: it moves nothing, and is the voice\'s again if an undo brings it back, or if an effect added later is given the same id; unmap_voice takes it off. Without control, filter or pick it only reports.',
    area: 'input',
    input: object(
      {
        source: choice('What of the voice moves the knob: the vowel it shapes, or how loud it is.', VOICE_SOURCES),
        control: string('The knob or fader, by the id get_map gives it: "device:<id>:<parameter>", "strip:synth:level", "macro:perform.tone".'),
        from: number('Where the knob stands at the first vowel, or with no voice, as a share of its travel.', { minimum: 0, maximum: 1 }),
        to: number('Where the knob stands at the second vowel, or at the loudest, as a share of its travel.', { minimum: 0, maximum: 1 }),
        filter: boolean('Vowel only: add a low-pass filter to the Keys and give its frequency to the vowel.'),
        pick: boolean('Start Pick a knob for the person (true): the next knob they click is the source\'s. false leaves it.'),
      },
      ['source'],
    ),
    run: async (
      args: { source: VoiceSource; control?: string; from?: number; to?: number; filter?: boolean; pick?: boolean },
      host,
    ) => {
      const asked = [args.control !== undefined, args.filter === true, args.pick !== undefined].filter(Boolean).length
      if (asked > 1) fail('Give control (a knob by its id), filter: true, or pick, one of the three.')
      if (args.control === undefined && (args.from !== undefined || args.to !== undefined)) {
        fail(
          args.filter === true
            ? 'from and to are the range of a knob that is named: the filter is added with a range of its own. Give its frequency as the control afterwards to set another.'
            : 'from and to are the range of a knob: give its control too.',
        )
      }
      if (args.filter === true) {
        if (args.source !== 'vowel') fail('The filter is for the vowel: source "vowel".')
        needEngine(host)
        const why = await host.addVowelFilter()
        if (why !== null) fail(`${why} add_effect with deviceId "filter" on the instrument, then map_voice with its frequency as the control, does the same by hand; set_sing lists the knobs the vowel moves.`)
      } else if (args.pick !== undefined) {
        if (args.pick && host.state().sing.mode !== 'voice') fail('Pick a knob is for Voice: Hits follows no voice. set_sing with mode "voice" first.')
        host.pickVoiceKnob(args.pick ? args.source : null)
      } else if (args.control !== undefined) {
        const target = findControl(host, args.control)
        if (!voiceCanMove(target.target)) {
          fail(`"${args.control}" has no position for the voice to move: it is a button or a switch. Give a knob or a fader.`)
        }
        const had = host.state().sing.moves.find((move) => move.key === args.control && move.source === args.source)
        const range =
          args.from === undefined && args.to === undefined
            ? undefined
            : { from: args.from ?? had?.range.from ?? 0, to: args.to ?? had?.range.to ?? 1 }
        // A knob the source moves already keeps its range unless one is said.
        if (!had) host.mapVoice(args.source, target, range)
        else if (range) host.setVoiceRange(target.target, range)
      }
      await host.settle()
      return describeSing(host)
    },
  },
  {
    name: 'unmap_voice',
    title: 'Take a knob off the voice',
    description:
      'Takes a knob off the voice (map_voice): the × beside it under Moves, in Sing. With control, that knob, also one that is listed as gone; with source and no control, every knob of that source; with neither, every knob the voice moves. The knob stays where the voice left it.',
    area: 'input',
    input: object({
      source: choice('Take every knob off this source of the voice.', VOICE_SOURCES),
      control: string('The knob to take off, by its id as set_sing lists it under moves.'),
    }),
    run: async (args: { source?: VoiceSource; control?: string }, host) => {
      if (args.control !== undefined) {
        const move = host
          .state()
          .sing.moves.find((one) => one.key === args.control && (args.source === undefined || one.source === args.source))
        if (!move) fail(`The voice does not move "${args.control}"${args.source ? ` by its ${args.source}` : ''}. set_sing lists the knobs it moves under moves.`)
        host.unmapVoice(move.target)
      } else {
        host.clearVoice(args.source)
      }
      await host.settle()
      return describeSing(host)
    },
  },
  {
    name: 'keep_sung',
    title: 'Keep what was sung',
    description:
      'Keeps what was just sung with Sing (set_sing) as strokes on the timeline: Keep in the Record panel. In voice it keeps what the instrument played from the sung notes, each phrase of the last pass of the loop as a take ("Keys 3") with its stroke where it was sung, moved earlier by the moment the pitch took to settle; with keepVoice on the voice itself lands beside it ("Input 4"). In hits it keeps each phrase of mouth sounds as a take of slices ("Hits 5"): one short slice of the voice for each hit, a thump the longest and a hiss the shortest, cut hard with silence between, on the grid when snap is on. One undo step. Sound that still rings is waited for, up to 8 seconds. It is audio once kept, a take like any other (source "take" in list_sounds). keep_played keeps everything played instead: in voice the same notes, and the voice as it came in only with keepVoice on. Fails when nothing was sung in the last pass, or when Keep was listening to strokes or the mix (it is pointed at everything played then: sing again).',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args: Record<string, never>, host) => {
      needEngine(host)
      const outcome = await host.keepSung()
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return {
        kept: outcome.takes.map((take) => ({
          soundId: take.soundId,
          name: take.name,
          durationSec: round(take.durationSec, 2),
          notes: take.notes,
          strokes: take.strokes.map((stroke) => describeStroke(stroke)),
        })),
        ...describeSing(host),
        ...(host.state().takesPersistent ? {} : { note: 'This browser is not keeping takes: they last until the page closes.' }),
      }
    },
  },
  {
    name: 'save_take',
    title: 'Save a take as a WAV file',
    description:
      'Hands a recorded take to the person\'s browser as a WAV file, as it was recorded: the ↓ on its row under Takes. This is how a take leaves the browser as a file; one that a saved session uses also goes to the account with it (save_session).',
    area: 'input',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    run: async (args: { soundId: number }, host) => {
      const take = findSound(host, args.soundId)
      if (take.source !== 'take') fail(`"${take.name}" is a ${take.source} sound, not a take.`)
      if (!(await host.saveTake(take.id))) fail(`The audio of "${take.name}" is no longer kept in this browser.`)
      return { saved: `${take.name}.wav`, where: "The person's downloads" }
    },
  },
  {
    name: 'delete_take',
    title: 'Delete a take',
    description:
      'Deletes a recorded take from this browser: the × on its row under Takes. It cannot be undone, so ask the person first. A take with strokes on the timeline, or that a made sound is made from, cannot be deleted: remove those first (remove_strokes, delete_sound).',
    area: 'input',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    consequential: true,
    run: async (args: { soundId: number }, host) => {
      const take = findSound(host, args.soundId)
      if (take.source !== 'take') fail(`"${take.name}" is a ${take.source} sound, not a take.`)
      if (host.state().takesInUse.has(take.id)) {
        fail(`"${take.name}" is in use: it has strokes on the timeline, or a made sound is made from it. Remove those first (remove_strokes, delete_sound), then delete it.`)
      }
      host.deleteTake(take.id)
      await host.settle()
      return { deleted: take.name, takes: describeTakes(host) }
    },
  },
  {
    name: 'measure_latency',
    title: 'Measure round-trip latency',
    description:
'Plays a short chirp and times its return through the live input (speakers to microphone, or a loopback cable): the Measure button. The input has to be on. Returns the round trip in milliseconds, or says no loopback was heard. Not for a Link Audio channel: its sound takes no way out and back in, and its takes are placed by the beat Link carries.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args, host) => {
      needEngine(host)
      if (parseLinkInputId(host.state().input.deviceId)) {
        fail('The input is a Link channel, which has no round trip to measure: its takes are placed by the beat Link carries (get_live_input says by how much).')
      }
      if (!host.state().input.enabled) fail('Turn the live input on first (set_live_input).')
      await host.measureLatency()
      await host.settle()
      const state = host.state()
      if (state.measureError) fail(`The measurement failed: ${state.measureError}`)
      const roundTripSec = state.measurement?.roundTripSec ?? null
      return {
        roundTripMs: roundTripSec === null ? null : round(roundTripSec * 1000, 1),
        ...(roundTripSec === null ? { note: 'No loopback was heard: the chirp did not come back through the input.' } : {}),
      }
    },
  },
  {
    name: 'get_midi_map',
    title: 'Read the MIDI map',
    description:
      'Which controller knob, fader or pad drives which fixed control, and whether a control is waiting to learn one. Connecting a MIDI device and choosing its port is the person\'s to do: the browser asks them for permission.',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeMidiMap(host),
  },
  {
    name: 'map_midi_control',
    title: 'Map a MIDI control',
    description:
      'Binds a controller message to a fixed control, as Learn does when the person moves a knob: give the message (kind cc with a controller number, or note with a note number; channel 1 to 16, or 0 for any). With learn instead, the control is armed and takes the next thing the person moves on their controller; learn false cancels that.',
    area: 'input',
    input: object(
      {
        controlId: CONTROL_ID,
        kind: choice('The kind of MIDI message.', ['cc', 'note', 'pitchbend', 'aftertouch']),
        number: integer('The controller number (cc) or note number (note), 0 to 127.', { minimum: 0, maximum: 127 }),
        channel: integer('MIDI channel 1 to 16, or 0 for any (default 0).', { minimum: 0, maximum: 16 }),
        learn: boolean('Arm the control to learn the next message from the controller (true), or stop waiting (false).'),
      },
      ['controlId'],
    ),
    run: async (
      args: { controlId: LiveControlId; kind?: string; number?: number; channel?: number; learn?: boolean },
      host,
    ) => {
      const spec = liveControl(args.controlId)
      if (args.learn !== undefined) {
        if (args.learn) host.surface.beginLearn(spec.target)
        else host.surface.cancelLearn()
      } else {
        if (!args.kind) fail('Give the message to bind (kind, and number for cc or note), or learn: true.')
        const source = parseControlSource({
          kind: args.kind,
          channel: args.channel ?? MIDI_OMNI,
          controller: args.number,
          note: args.number,
        })
        if (!source) fail(`A ${args.kind} mapping needs a number from 0 to 127.`)
        host.surface.map({ source, target: spec.target })
      }
      await host.settle()
      return describeMidiMap(host)
    },
  },
  {
    name: 'unmap_midi_control',
    title: 'Remove a MIDI mapping',
    description: 'Takes the controller off one fixed control (the × on its row), or with no controlId clears the whole map ("Clear all").',
    area: 'input',
    input: object({ controlId: CONTROL_ID }),
    run: async (args: { controlId?: LiveControlId }, host) => {
      if (args.controlId) host.surface.unmap(liveControl(args.controlId).target)
      else host.surface.clear()
      await host.settle()
      return describeMidiMap(host)
    },
  },
  {
    name: 'export_audio',
    title: 'Export to a file',
    description:
      `Renders the timeline, through the same mixer and effects, and hands the file to the person's browser as a download: the export panel in the header, whose choices this sets; what is left out is as the panel has it. format is wav (24-bit, the render as it is), mp3 (${MP3_BITRATE_KBPS} kbps, a small file to pass on) or both, from one render. shape is one-shot (starts on the first pass, the tail rings out after the last), loop (the piece is played through once first so what rings on lies under the start, and the file ends on the loop's edge: it repeats without a gap, and exactly so as a wav) or fade-out (starts on the first pass; after the last the piece plays on into the next while the file is turned down to silence over fadeSec seconds, ${BOUNCE_FADE_MIN_SEC} to ${BOUNCE_FADE_MAX_SEC}, ${BOUNCE_FADE_SEC} unless set, and ends there: a file with an ending, its passes and the fade long). fadeIn is how a one shot or a fade-out comes in: off (as the piece is), whole (the file comes up from silence on one fade) or layers (the piece builds up: what is painted is cut in three by height, and the back of the field comes in first, then the front, then the middle, each on a slow fade of its own, held notes and chords with the first), over fadeInSec seconds, ${FADE_IN_MIN_SEC} to ${FADE_IN_MAX_SEC}, ${FADE_IN_SEC} unless set and never longer than the passes; it adds no length, and a loop has none. passes is how many times round the loop the file holds, 1 to ${MAX_EXPORT_PASSES} (one loop of the field each, at its tempo and its length; a long piece has room for fewer, ${MAX_EXPORT_SEC / 60} minutes in all, and get_state().export.maxPasses says how many), always from the piece's first pass. With Repeats set to a time or never (set_realign) the sounds slide apart, and a loop repeats as the piece does only when its passes are a multiple of get_state().export.meetsAfterPasses; at another length it still repeats without a gap, and the piece starts over at its edge. Over several passes the strokes left to chance come and go and drifting chords move on exactly as they do live, the same in every export for one seed (set_seed). Held (latched) notes and playing chords are in the file. With the Master limiter's Auto gain on (a new piece has it on), the file is turned up by one gain from its first sample to its last, the lowest the limiter comes to in one listen of the whole render, so it does not start loud and come down as a first listen would; autoGainDb says how far. A short passage far louder than the rest, after the first seconds, is turned down by the limiter in the file as it is live; a lower Auto gain leaves it alone. A render that writes an mp3 is then held at ${LOSSY_PEAK_CEILING_DB} dB where the limiter's ceiling is higher, since encoding lifts peaks. Returns the file names, the length, the loudness (LUFS) and true peak of what was written, and a warning when it clips or when a sound that could not be read (a take the browser no longer keeps, a file that is gone) is silent in it: such a sound does not stop an export. The warning also says where an effect's Listen is on (the Tamer's): Listen is kept with the piece, and the file then holds only what that effect takes away there; set listen to 0 with update_effect and export again for the sound itself.`,
    area: 'input',
    input: object({
      format: choice('The files to write.', EXPORT_FORMATS.map((format) => format.value)),
      shape: choice('A file to play once, one to play round and round, or one that fades out after its last pass.', EXPORT_SHAPES.map((shape) => shape.value)),
      passes: integer('How many passes of the loop to render.', { minimum: 1, maximum: MAX_EXPORT_PASSES }),
      fadeSec: integer('How many seconds a fade-out takes to fade to silence after the last pass. Only the fade-out shape fades.', { minimum: BOUNCE_FADE_MIN_SEC, maximum: BOUNCE_FADE_MAX_SEC }),
      fadeIn: choice('How the file comes in: as the piece is, the whole of it on one fade, or layer by layer. A loop has no fade in.', EXPORT_FADE_INS.map((fadeIn) => fadeIn.value)),
      fadeInSec: integer('How many seconds the piece takes to come in: one fade, or until the last layer is all there.', { minimum: FADE_IN_MIN_SEC, maximum: FADE_IN_MAX_SEC }),
    }),
    needsAudio: true,
    run: async (args: Partial<ExportSettings>, host) => {
      needEngine(host)
      if (host.state().exporting) fail('An export is already rendering.')
      const audible =
        host.arrangement.strokes.some((stroke) => !stroke.muted) ||
        host.state().latched.length > 0 ||
        host.state().chordsPlaying
      if (!audible) fail('There is nothing to export: paint a stroke, hold a note with the latch on, or play the chords.')
      const most = maxExportPasses()
      if (args.passes !== undefined && args.passes > most) {
        fail(`passes ${args.passes} is more than an export of this piece has room for: ${most} at its length and tempo.`)
      }
      // The seed the file is made on: by the time it is written the person may have drawn another, or opened another piece.
      const seed = host.arrangement.snapshot.seed
      await host.exportAudio(args)
      await host.settle()
      const state = host.state()
      const note = state.exportNote
      if (!note) fail('The export did not finish.')
      if (note.kind === 'error') fail(`The export failed: ${note.text}`)
      return {
        exported: note.text,
        format: state.exportFormat,
        shape: state.exportShape,
        passes: state.exportPasses,
        ...(state.exportShape === 'fade-out' ? { fadeSec: state.exportFadeSec } : {}),
        // What the file got is in `fadeIn` below, from the export itself: its seconds, and by layer how many layers.
        ...(state.exportShape === 'loop' && state.exportFadeIn !== 'off'
          ? { note: 'A loop has no fade in: the file starts where its end leaves off.' }
          : {}),
        seed,
        ...(state.lastExport ?? {}),
        where: "The person's downloads",
      }
    },
  },
]
