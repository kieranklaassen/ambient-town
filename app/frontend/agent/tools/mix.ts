// The mix: one strip per painted sound (level, pan, mute, solo), mute and
// solo of the keys and the mic, and the fixed controls the bottom bar shows as
// knobs and faders (the plate reverb, the master, the synth, the clips bus,
// the live input). A sound's strip and the keys' mute and solo are the
// arrangement's, so there an edit is an operation on its document.

import { AGENT_AUTHOR, STRIP_PARAM_RANGES, findStripHost, type Operation } from '@kieranklaassen/live-mix'

import { SYNTH_TRACK } from '@/audio/arrangement-score'
import { LIVE_CONTROLS, liveControl, type LiveControlId } from '@/audio/live-controls'
import { HELD_NOTICE, brushTrackName, type LiveEngine } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  number,
  object,
  round,
  type AgentTool,
} from '../tool'
import { SOUND_ID, findSound, needEngine } from './shared'

const [LEVEL_MIN, LEVEL_MAX] = STRIP_PARAM_RANGES.level

function describeControls(host: AgentHost) {
  const values = host.state().controls
  return LIVE_CONTROLS.map((spec) => ({
    controlId: spec.id,
    name: `${spec.group} ${spec.label}`,
    value: round(values[spec.id], 4),
    min: spec.min,
    max: spec.max,
    default: spec.default,
  }))
}

function describeMixRow(host: AgentHost, sampleId: number) {
  const engine = needEngine(host)
  const sound = host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === sampleId)
  const strip = findStripHost(engine.arbiter.score, brushTrackName(sampleId))?.strip
  return {
    soundId: sampleId,
    name: sound?.name ?? `Sample ${sampleId}`,
    strokes: sound?.strokes ?? 0,
    level: round(strip?.level ?? 1, 4),
    pan: round(strip?.pan ?? 0, 4),
    mute: strip?.mute ?? false,
    solo: strip?.solo ?? false,
    effects: engine.effectIds('sound', sampleId),
  }
}

/** One edit of a strip in the document, in the agent's name, as its own undo step. */
function applyStripOps(engine: LiveEngine, ops: Operation[], label: string): void {
  const { outcome, ticket } = engine.arbiter.apply(ops.length === 1 ? ops[0] : { type: 'batch', ops, label }, {
    author: AGENT_AUTHOR,
    label,
  })
  engine.arbiter.endGesture()
  if (outcome !== 'applied') {
    // A deferred write would land when the person lets go, after the caller was told it was not made.
    if (ticket !== undefined) engine.arbiter.cancel(ticket)
    fail(HELD_NOTICE)
  }
}

/**
 * The keys' and the mic's strips. The keys' mute and solo are the
 * arrangement's, with the instrument's track; the mic's are the engine's own.
 */
const FIXED_STRIPS = [
  { channel: 'instrument', name: 'Keys' },
  { channel: 'input', name: 'Mic' },
] as const

function describeFixedStrips(host: AgentHost) {
  const engine = needEngine(host)
  return FIXED_STRIPS.map(({ channel, name }) => {
    const strip = channel === 'instrument' ? engine.synth.strip : engine.input.strip
    // The mic's mute is the monitor switch the page keeps, turned round.
    const mute = channel === 'input' ? host.state().controls['input.monitor'] < 0.5 : strip.mute
    return { channel, name, mute, solo: strip.solo }
  })
}

export const mixTools: AgentTool[] = [
  {
    name: 'get_mix',
    title: 'Read the mix',
    description:
      'The mixer as the person sees it in the bottom bar\'s Mix view: a strip for every painted sound with its level (0 to 2, 1 is unity), pan (-1 left to 1 right), mute, solo and effects; mute and solo of the Keys ("instrument") and Mic ("input") strips; the fixed controls (reverb, master gain, synth, clips bus, live input) with their values and ranges; and the output meter\'s peak right now (0 to 1, above 1 clips).',
    area: 'mix',
    input: NO_ARGUMENTS,
    readOnly: true,
    needsAudio: true,
    run: (_args, host) => {
      const engine = needEngine(host)
      return {
        sounds: host.arrangement.snapshot.sounds.map((sound) => describeMixRow(host, sound.sampleId)),
        channels: describeFixedStrips(host),
        controls: describeControls(host),
        outputPeak: round(engine.outputLevel(), 3),
      }
    },
  },
  {
    name: 'set_sound_mix',
    title: 'Mix a sound',
    description:
      'Sets the mixer strip of one painted sound: level, pan, mute, solo. It acts on every stroke of that sound. Saved with the arrangement and undoable. A sound has a strip once it has a stroke or an effect.',
    area: 'mix',
    input: object(
      {
        soundId: SOUND_ID,
        level: number('Fader, 0 (silent) to 2; 1 is unity.', { minimum: LEVEL_MIN, maximum: LEVEL_MAX }),
        pan: number('Pan, -1 (left) to 1 (right).', { minimum: -1, maximum: 1 }),
        mute: boolean('Mute every stroke of the sound.'),
        solo: boolean('Solo the sound: only soloed sounds are heard.'),
      },
      ['soundId'],
    ),
    needsAudio: true,
    run: async (
      args: { soundId: number; level?: number; pan?: number; mute?: boolean; solo?: boolean },
      host,
    ) => {
      const engine = needEngine(host)
      const sound = findSound(host, args.soundId)
      const owner = brushTrackName(sound.id)
      if (!findStripHost(engine.arbiter.score, owner)) {
        host.ensureSound(sound.id, sound.name, sound.url)
        await engine.whenRendered()
      }
      const ops: Operation[] = []
      if (args.level !== undefined) ops.push({ type: 'strip.set', owner, param: 'level', value: args.level })
      if (args.pan !== undefined) ops.push({ type: 'strip.set', owner, param: 'pan', value: args.pan })
      if (args.mute !== undefined) ops.push({ type: 'strip.mute', owner, mute: args.mute })
      if (args.solo !== undefined) ops.push({ type: 'strip.solo', owner, solo: args.solo })
      if (ops.length === 0) fail('Give level, pan, mute or solo.')
      applyStripOps(engine, ops, `Mix ${sound.name}`)
      await engine.whenRendered()
      await host.settle()
      return describeMixRow(host, sound.id)
    },
  },
  {
    name: 'set_channel_mix',
    title: 'Mute or solo the keys or the mic',
    description:
      'Mute and solo on the Keys ("instrument") and Mic ("input") strips of the mixer: the M and S cells. Solo is in place: while any strip is soloed, only soloed strips are heard. Muting the mic is the same switch as input.monitor turned round. The keys\' mute and solo are saved with the arrangement and undoable; the mic\'s are not. Their level and pan are set_control (synth.level, synth.pan, input.level, input.pan); a painted sound\'s strip is set_sound_mix.',
    area: 'mix',
    input: object(
      {
        channel: choice('The strip.', FIXED_STRIPS.map((strip) => strip.channel)),
        mute: boolean('Mute the strip.'),
        solo: boolean('Solo the strip: only soloed strips are heard.'),
      },
      ['channel'],
    ),
    needsAudio: true,
    run: async (args: { channel: 'instrument' | 'input'; mute?: boolean; solo?: boolean }, host) => {
      const engine = needEngine(host)
      if (args.mute === undefined && args.solo === undefined) fail('Give mute or solo.')
      if (args.channel === 'instrument') {
        // The instrument's track is in the arrangement, so its strip is written there.
        const ops: Operation[] = []
        if (args.mute !== undefined) ops.push({ type: 'strip.mute', owner: SYNTH_TRACK, mute: args.mute })
        if (args.solo !== undefined) ops.push({ type: 'strip.solo', owner: SYNTH_TRACK, solo: args.solo })
        applyStripOps(engine, ops, 'Mix the keys')
        await engine.whenRendered()
      } else {
        // The page keeps the mic's monitor switch; its solo is the strip's own.
        if (args.mute !== undefined) host.setControl('input.monitor', args.mute ? 0 : 1)
        if (args.solo !== undefined) engine.input.strip.setSolo(args.solo)
      }
      await host.settle()
      return describeFixedStrips(host).find((entry) => entry.channel === args.channel)
    },
  },
  {
    name: 'set_control',
    title: 'Turn a fixed control',
    description:
      'Sets one of the knobs and faders the strip always has: the plate reverb every channel runs into (reverb.mix, reverb.decay, reverb.damping, reverb.predelayMs), master.gain, synth.level and synth.pan (the instrument), clips.level and clips.pan (all painted sound together), input.level, input.pan and input.monitor (1 hears the live input, 0 does not). Ranges are in get_mix. These are also what a MIDI controller can be mapped to.',
    area: 'mix',
    input: object(
      {
        controlId: choice('The control.', LIVE_CONTROLS.map((spec) => spec.id)),
        value: number("The value, in the control's own range (see get_mix)."),
      },
      ['controlId', 'value'],
    ),
    needsAudio: true,
    run: async (args: { controlId: LiveControlId; value: number }, host) => {
      needEngine(host)
      const spec = liveControl(args.controlId)
      if (args.value < spec.min || args.value > spec.max) {
        fail(`${args.controlId} goes from ${spec.min} to ${spec.max}; ${args.value} is outside it.`)
      }
      host.setControl(args.controlId, args.value)
      await host.settle()
      return describeControls(host).find((control) => control.controlId === args.controlId)
    },
  },
]
