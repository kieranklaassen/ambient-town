// The mix: one row per painted sound (level, pan, mute, solo), and the fixed
// controls the device strip shows as knobs and faders (the plate reverb, the
// master, the synth, the clips bus, the live input).

import { AGENT_AUTHOR, STRIP_PARAM_RANGES, findStripHost, type Operation } from '@kieranklaassen/live-mix'

import { LIVE_CONTROLS, liveControl, type LiveControlId } from '@/audio/live-controls'
import { brushTrackName } from '@/audio/live-engine'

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

export const mixTools: AgentTool[] = [
  {
    name: 'get_mix',
    title: 'Read the mix',
    description:
      'The mixer as the person sees it: a row for every painted sound with its level (0 to 2, 1 is unity), pan (-1 left to 1 right), mute, solo and effects; the fixed controls (reverb, master gain, synth, clips bus, live input) with their values and ranges; and the output meter\'s peak right now (0 to 1, above 1 clips).',
    area: 'mix',
    input: NO_ARGUMENTS,
    readOnly: true,
    needsAudio: true,
    run: (_args, host) => {
      const engine = needEngine(host)
      return {
        sounds: host.arrangement.snapshot.sounds.map((sound) => describeMixRow(host, sound.sampleId)),
        controls: describeControls(host),
        outputPeak: round(engine.outputLevel(), 3),
      }
    },
  },
  {
    name: 'set_sound_mix',
    title: 'Mix a sound',
    description:
      'Sets the mixer row of one painted sound: level, pan, mute, solo. It acts on every stroke of that sound. Saved with the arrangement and undoable. A sound has a row once it has a stroke or an effect.',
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
      const label = `Mix ${sound.name}`
      const { outcome, ticket } = engine.arbiter.apply(ops.length === 1 ? ops[0] : { type: 'batch', ops, label }, {
        author: AGENT_AUTHOR,
        label,
      })
      engine.arbiter.endGesture()
      if (outcome !== 'applied') {
        // A deferred write would land when the person lets go, after the caller was told it was not made.
        if (ticket !== undefined) engine.arbiter.cancel(ticket)
        fail('The person is holding that control right now, so the change was not made. Try again in a moment.')
      }
      await engine.whenRendered()
      await host.settle()
      return describeMixRow(host, sound.id)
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
