// The mix: one strip per painted sound (level, pan, mute, solo), mute and
// The mix: one strip per painted sound (level, pan, mute, solo), mute and
// solo of the keys and the mic, each strip's own tools (EQ, compressor, and
// the master's limiter), and the fixed controls the bottom bar shows as knobs
// and faders (the plate reverb, the master, the synth, the clips bus, the
// live input). A sound's strip and the keys' mute and solo are the
// arrangement's, so there an edit is an operation on its document.

import {
  AGENT_AUTHOR,
  STRIP_PARAM_RANGES,
  findStripHost,
  isMeteredDevice,
  type Operation,
} from '@kieranklaassen/live-mix'

import { SYNTH_TRACK } from '@/audio/arrangement-score'
import { LIVE_CONTROLS, liveControl, type LiveControlId } from '@/audio/live-controls'
import { HELD_NOTICE, brushTrackName, type EffectChannel, type LiveEngine } from '@/audio/live-engine'
import {
  STRIP_TOOLS,
  STRIP_TOOL_METER,
  findStripTool,
  setStripTools,
  stripToolPreset,
  stripToolStates,
  stripToolsFor,
  type StripToolId,
} from '@/audio/strip-tools'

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
import { CHANNEL_ARGUMENTS, SOUND_ID, findSound, needEngine, resolveChannel } from './shared'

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
    tools: stripToolStates(engine, 'sound', sampleId),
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
    return { channel, name, mute, solo: strip.solo, tools: stripToolStates(engine, channel) }
  })
}


/** How long a tool is listened to for its reading: a few of the reports it sends 30 times a second. */
const READING_MS = 120

/**
 * What a channel's tools that are on are taking off right now, in dB (0 or
 * below), by tool. A tool that reports nothing (it is off, or it is a
 * stand-in for a device this machine cannot run) is left out.
 */
async function toolReductions(
  engine: LiveEngine,
  channel: EffectChannel,
  sampleId: number | null = null,
): Promise<Partial<Record<StripToolId, number>>> {
  const target = engine.effectHost(channel, sampleId)
  if (!target) return {}
  const watched = stripToolsFor(channel).flatMap((tool) => {
    const device = findStripTool(target, tool)
    return device && !device.bypass && isMeteredDevice(device) && STRIP_TOOL_METER in device.meters
      ? [{ tool, device, stop: device.watchMeters() }]
      : []
  })
  if (watched.length === 0) return {}
  await new Promise((resolve) => setTimeout(resolve, READING_MS))
  return Object.fromEntries(
    watched.map(({ tool, device, stop }) => {
      const reading = round(device.meter(STRIP_TOOL_METER), 1)
      stop()
      return [tool.id, reading]
    }),
  )
}

/** A strip's tools as get_mix shows them, with what each is taking off when any reports it. */
async function withReductions<Row extends object>(
  engine: LiveEngine,
  row: Row,
  channel: EffectChannel,
  sampleId: number | null = null,
): Promise<Row & { reductionDb?: Partial<Record<StripToolId, number>> }> {
  const reductionDb = await toolReductions(engine, channel, sampleId)
  return Object.keys(reductionDb).length > 0 ? { ...row, reductionDb } : row
}

const TOOL_LIST = STRIP_TOOLS.map(
  (tool) => `"${tool.id}" (${tool.name}, device ${tool.deviceId}${tool.channels ? `, ${tool.channels.join(' and ')} only` : ''}: ${tool.does})`,
).join('; ')

export const mixTools: AgentTool[] = [
  {
    name: 'get_mix',
    title: 'Read the mix',
    description:
      'The mixer as the person sees it in the bottom bar\'s Mix view: a strip for every painted sound with its level (0 to 2, 1 is unity), pan (-1 left to 1 right), mute, solo and effects; mute and solo of the Keys ("instrument") and Mic ("input") strips; on every strip and on the master, its tools (eq, comp, and limit on the master: "none", "on", or "off" for one that is there but bypassed) and, for a tool that is on, reductionDb: how many dB it is taking off right now; the fixed controls (reverb, master gain, synth, clips bus, live input) with their values and ranges; and the output meter\'s peak right now (0 to 1, above 1 clips).',
    area: 'mix',
    input: NO_ARGUMENTS,
    readOnly: true,
    needsAudio: true,
    run: async (_args, host) => {
      const engine = needEngine(host)
      const [sounds, channels, master] = await Promise.all([
        Promise.all(
          host.arrangement.snapshot.sounds.map((sound) =>
            withReductions(engine, describeMixRow(host, sound.sampleId), 'sound', sound.sampleId),
          ),
        ),
        Promise.all(describeFixedStrips(host).map((strip) => withReductions(engine, strip, strip.channel))),
        withReductions(engine, { tools: stripToolStates(engine, 'master') }, 'master'),
      ])
      return {
        sounds,
        channels,
        master,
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
    name: 'set_strip_tools',
    title: 'Switch a strip\'s EQ, compressor or limiter',
    description:
      `The EQ, Comp and Limit cells of a mixer strip: tools made for ambient sound, which is long, layered and sustained where ordinary mix tools expect transients. ${TOOL_LIST}. true switches a tool on, adding it after the channel's other effects when it is not there yet, with settings that fit the channel (a sound's EQ goes by its kind: a drone keeps its weight, a texture loses its rumble); false bypasses it and keeps its settings. The master's limiter is the one tool a piece starts with: on, last in the master's chain and very soft (nothing pushed into it, a ceiling at -1 dB), so the mix is limited unless it is switched off here. Give only the tools to change. A tool is an effect like any other from then on: get_channel finds it, update_effect turns its knobs and picks its presets, remove_effect takes it away. The tools named in one call are switched together or not at all; on the keys, a sound and the master that is one edit of the arrangement, saved and one undo step (the mic's chain is not saved). Returns the strip's tools as they stand.`,
    area: 'mix',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        eq: boolean('The EQ on (true) or bypassed (false).'),
        comp: boolean('The compressor on (true) or bypassed (false).'),
        limit: boolean('The limiter on (true) or bypassed (false). The master only.'),
      },
      ['channel'],
    ),
    needsAudio: true,
    run: async (
      args: { channel: EffectChannel; soundId?: number; eq?: boolean; comp?: boolean; limit?: boolean },
      host,
    ) => {
      const engine = needEngine(host)
      const wanted = STRIP_TOOLS.filter((tool) => args[tool.id] !== undefined)
      if (wanted.length === 0) fail('Give eq, comp or limit: true to switch it on, false to bypass it.')
      const elsewhere = wanted.find((tool) => !stripToolsFor(args.channel).includes(tool))
      if (elsewhere) {
        fail(`Only the ${elsewhere.channels!.join(' and ')} strip has "${elsewhere.id}". On another channel, add_effect with deviceId "${elsewhere.deviceId}" puts the same device in its chain.`)
      }
      const { sound } = await resolveChannel(host, args)
      const sampleId = sound?.id ?? null
      const kind = sound ? (host.state().sampleInfo.get(sound.id)?.analysis?.kind ?? sound.kind ?? null) : null
      const missing = wanted.find((tool) => !engine.engine.devices.get(tool.deviceId))
      if (missing) fail(`This engine does not have the device "${missing.deviceId}", so nothing was changed.`)
      // One edit for all of them: every tool named is switched, or none is.
      const outcome = await setStripTools(engine, {
        channel: args.channel,
        sampleId,
        tools: Object.fromEntries(wanted.map((tool) => [tool.id, args[tool.id]!])),
        kind,
        author: AGENT_AUTHOR,
      })
      if (outcome === 'held') fail(HELD_NOTICE)
      if (outcome === 'unavailable') fail('That channel cannot take those tools, so nothing was changed.')
      await engine.whenRendered()
      await host.settle()
      return {
        channel: args.channel,
        ...(sound ? { sound: { soundId: sound.id, name: sound.name } } : {}),
        tools: stripToolStates(engine, args.channel, sampleId),
        // What a tool that was just added starts from, so the caller knows what it set.
        startsFrom: Object.fromEntries(
          wanted.map((tool) => [tool.id, stripToolPreset(tool.id, args.channel, kind)]),
        ),
        effects: engine.effectIds(args.channel, sampleId),
      }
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
