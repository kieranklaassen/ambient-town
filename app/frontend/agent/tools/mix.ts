// The mix: one strip per painted sound (level, pan, mute, solo), mute and
// solo of the keys and the mic, each strip's own tools (EQ, compressor, and
// the master's limiter), and the fixed controls (the master's plate reverb,
// the master, the synth, the clips bus, the live input). A sound's strip and the keys' mute and solo are the
// arrangement's, so there an edit is an operation on its document.

import {
  AGENT_AUTHOR,
  STRIP_PARAM_RANGES,
  findStripHost,
  isMeteredDevice,
  type Operation,
} from '@kieranklaassen/live-mix'

import {
  INPUT_TRACK,
  LIMITER_AUTO_GAIN,
  SYNTH_TRACK,
  mergedInto,
  soundStrip,
  soundStripOwner,
} from '@/audio/arrangement-score'
import { LIVE_CONTROLS, liveControl, type LiveControlId } from '@/audio/live-controls'
import { HELD_NOTICE, brushTrackName, type EffectChannel, type LiveEngine } from '@/audio/live-engine'
import {
  LIMITER_LIFT_METER,
  STRIP_TOOLS,
  STRIP_TOOL_METER,
  StripToolUnmade,
  findStripTool,
  setStripTools,
  stripToolPreset,
  stripToolStates,
  stripToolsFor,
  type StripToolId,
} from '@/audio/strip-tools'
import { channelChoice, hostsPlugin, splitOps, type KeptChain, type MergeSide } from '@/pages/live/channel-merge'
import { heldPeakDb, resetPeaks, soundPeakKey, type PeakKey } from '@/pages/live/peak-holds'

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
  type AgentTool,
} from '../tool'
import { describeDesk } from './desk'
import { CHANNEL_ARGUMENTS, SOUND_ID, findSound, needEngine, resolveChannel, samePiece } from './shared'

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

/**
 * The highest peak a strip holds since it was last reset, in dBFS to one
 * place: the number under the meter of the strip, at the head of the Master. Left out while it holds none.
 */
function heldPeak(key: PeakKey): { peakDb?: number } {
  const db = heldPeakDb(key)
  return Number.isFinite(db) ? { peakDb: round(db, 1) } : {}
}

function describeMixRow(host: AgentHost, sampleId: number) {
  const engine = needEngine(host)
  const sound = host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === sampleId)
  const { score } = engine.arbiter
  const { channel, owner } = soundStrip(score, sampleId)
  const strip = findStripHost(score, owner)?.strip
  const merged = mergedInto(score, sampleId)
  const named = (id: number) =>
    host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === id)?.name ?? `Sample ${id}`
  return {
    soundId: sampleId,
    name: sound?.name ?? `Sample ${sampleId}`,
    strokes: sound?.strokes ?? 0,
    // Merged into another sound's channel: the strip and the effects below are that channel's.
    ...(channel !== sampleId ? { playsThrough: { soundId: channel, name: named(channel) } } : {}),
    // The sounds merged into this one's channel: their strokes play through this strip too.
    ...(channel === sampleId && merged.length > 0
      ? { carries: merged.map((id) => ({ soundId: id, name: named(id) })) }
      : {}),
    level: round(strip?.level ?? 1, 4),
    pan: round(strip?.pan ?? 0, 4),
    mute: strip?.mute ?? false,
    solo: strip?.solo ?? false,
    // The peak is the channel's: a sound merged into another reads that one's.
    ...heldPeak(soundPeakKey(channel)),
    tools: stripToolStates(engine, 'sound', sampleId),
    effects: engine.effectIds('sound', sampleId),
  }
}

/**
 * The edits that put a strip of the document where a call wants it, leaving
 * out what already stands there: written again it would be an undo step that
 * takes nothing back.
 */
function stripOps(
  engine: LiveEngine,
  owner: string,
  wanted: { level?: number; pan?: number; mute?: boolean; solo?: boolean },
): Operation[] {
  const strip = findStripHost(engine.arbiter.score, owner)?.strip
  const ops: Operation[] = []
  if (wanted.level !== undefined && wanted.level !== strip?.level) {
    ops.push({ type: 'strip.set', owner, param: 'level', value: wanted.level })
  }
  if (wanted.pan !== undefined && wanted.pan !== strip?.pan) {
    ops.push({ type: 'strip.set', owner, param: 'pan', value: wanted.pan })
  }
  if (wanted.mute !== undefined && wanted.mute !== strip?.mute) {
    ops.push({ type: 'strip.mute', owner, mute: wanted.mute })
  }
  if (wanted.solo !== undefined && wanted.solo !== strip?.solo) {
    ops.push({ type: 'strip.solo', owner, solo: wanted.solo })
  }
  return ops
}

/** One edit of a strip in the document, in the agent's name, as its own undo step; with nothing to change, no edit. */
function applyStripOps(engine: LiveEngine, ops: Operation[], label: string): void {
  if (ops.length === 0) return
  const { outcome, ticket } = engine.arbiter.apply(ops.length === 1 ? ops[0] : { type: 'batch', ops, label }, {
    author: AGENT_AUTHOR,
    label,
  })
  // Only an edit that was made ends a step: refused, it would cut the drag it was refused for in two.
  if (outcome === 'applied') engine.arbiter.endGesture()
  if (outcome !== 'applied') {
    // A deferred write would land when the person lets go, after the caller was told it was not made.
    if (ticket !== undefined) engine.arbiter.cancel(ticket)
    fail(HELD_NOTICE)
  }
}

/**
 * Refuses while the person has the fader or the pan of one of these sounds'
 * channels in hand: a merge or a split sets both afresh, under their finger.
 */
function leaveInHand(engine: LiveEngine, ...sampleIds: number[]): void {
  for (const sampleId of sampleIds) {
    const owner = soundStripOwner(engine.arbiter.score, sampleId)
    for (const param of ['level', 'pan'] as const) {
      const { holder } = engine.arbiter.stateOf({ kind: 'strip', owner, param })
      if (holder && holder.kind !== AGENT_AUTHOR.kind) fail(HELD_NOTICE)
    }
  }
}

/**
 * The keys' and the mic's strips. Their mute and solo are the arrangement's,
 * with the instrument's track and the live input's.
 */
const FIXED_STRIPS = [
  { channel: 'instrument', name: 'Keys' },
  { channel: 'input', name: 'Mic' },
] as const

function describeFixedStrips(host: AgentHost) {
  const engine = needEngine(host)
  return FIXED_STRIPS.map(({ channel, name }) => {
    const strip = channel === 'instrument' ? engine.synth.strip : engine.input.strip
    return { channel, name, mute: strip.mute, solo: strip.solo, ...heldPeak(channel), tools: stripToolStates(engine, channel) }
  })
}


/** How long a tool is listened to for its reading: a few of the reports it sends 30 times a second. */
const READING_MS = 120

/** What a strip's tools report: what each takes off, and on the master what the limiter's Auto gain adds. */
interface ToolReadings {
  reductionDb?: Partial<Record<StripToolId, number>>
  autoGainDb?: number
}

/**
 * What a channel's tools that are on are taking off right now, in dB (0 or
 * below), by tool, and what the limiter's Auto gain is adding (0 or above)
 * while that is on. A tool that reports nothing (it is off, or it is a
 * stand-in for a device this machine cannot run) is left out.
 */
async function toolReadings(
  engine: LiveEngine,
  channel: EffectChannel,
  sampleId: number | null = null,
): Promise<ToolReadings> {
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
  const reductionDb: Partial<Record<StripToolId, number>> = {}
  const readings: ToolReadings = { reductionDb }
  for (const { tool, device, stop } of watched) {
    reductionDb[tool.id] = round(device.meter(STRIP_TOOL_METER), 1)
    const lifts =
      tool.id === 'limit' &&
      LIMITER_LIFT_METER in device.meters &&
      LIMITER_AUTO_GAIN in device.params &&
      device.getParam(LIMITER_AUTO_GAIN) > 0
    if (lifts) readings.autoGainDb = round(device.meter(LIMITER_LIFT_METER), 1)
    stop()
  }
  return readings
}

/** A strip's tools as get_mix shows them, with what each is taking off when any reports it. */
async function withReductions<Row extends object>(
  engine: LiveEngine,
  row: Row,
  channel: EffectChannel,
  sampleId: number | null = null,
): Promise<Row & ToolReadings> {
  return { ...row, ...(await toolReadings(engine, channel, sampleId)) }
}

const TOOL_LIST = STRIP_TOOLS.map(
  (tool) => `"${tool.id}" (${tool.name}, device ${tool.deviceId}${tool.channels ? `, ${tool.channels.join(' and ')} only` : ''}: ${tool.does})`,
).join('; ')

export const mixTools: AgentTool[] = [
  {
    name: 'get_mix',
    title: 'Read the mix',
    description:
      'The mixer as the Mix view shows it: a strip for every painted sound with its level (0 to 2, 1 is unity), pan (-1 left to 1 right), mute, solo and effects (a sound merged into another\'s channel says playsThrough and reads that channel\'s strip, and the channel says which sounds it carries); mute and solo of the Keys ("instrument") and Mic ("input") strips; on every strip and on the master, its tools (eq, comp, and limit on the master: "none", "on", or "off" for one that is there but bypassed) and, for a tool that is on, reductionDb: how many dB it is taking off right now; on the master, while the limiter\'s Auto gain is on, autoGainDb: how many dB it is turning the mix up by right now (it finds that from the sound and then holds it, so read it after the piece has played; it starts finding again when another piece is opened, and after an audition that moved it while the piece stood still); the desk the mix is on, if any; the fixed controls (reverb, master gain, synth, clips bus, live input) with their values and ranges; and the output meter\'s peak right now (0 to 1, above 1 clips). Every strip and the master also say peakDb once anything has sounded: the highest peak the channel has reached since it was last reset, in dBFS (0 is full scale: the channel clipped), which is the number under the meter of the strip; reset_peaks lets it go.',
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
        withReductions(engine, { ...heldPeak('master'), tools: stripToolStates(engine, 'master') }, 'master'),
      ])
      const desk = describeDesk(host)
      return {
        sounds,
        channels,
        master,
        // The desk all of them stand on: set_desk picks it. A mix is on none until it is put on one.
        ...(desk ? { desk } : {}),
        controls: describeControls(host),
        outputPeak: round(engine.outputLevel(), 3),
      }
    },
  },
  {
    name: 'set_sound_mix',
    title: 'Mix a sound',
    description:
      'Sets the mixer strip of one painted sound: level, pan, mute, solo. It acts on every stroke of that sound. Saved with the arrangement and undoable. A sound has a strip once it has a stroke or an effect. A sound merged into another\'s channel (merge_channels) has that channel\'s strip: setting it sets the strip for every sound in the channel.',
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
      // Refused before the sound is given its strip: a call that is refused leaves the arrangement as it was.
      if (args.level === undefined && args.pan === undefined && args.mute === undefined && args.solo === undefined) {
        fail('Give level, pan, mute or solo.')
      }
      if (!findStripHost(engine.arbiter.score, brushTrackName(sound.id))) {
        host.ensureSound(sound.id, sound.name, sound.url)
        await engine.whenRendered()
      }
      // The strip of the channel the sound plays through: its own, unless it was merged into another.
      const owner = soundStripOwner(engine.arbiter.score, sound.id)
      applyStripOps(engine, stripOps(engine, owner, args), `Mix ${sound.name}`)
      await engine.whenRendered()
      await host.settle()
      return describeMixRow(host, sound.id)
    },
  },
  {
    name: 'merge_channels',
    title: 'Merge two channels of the mix',
    description:
      'Merges the mixer channel of one painted sound into the channel of another, as dragging the name of its strip onto the other\'s does. Every stroke of soundId then plays through the strip of intoSoundId, strokes painted with it later too, and soundId has no strip of its own in the mix (its get_mix row says playsThrough). Level, pan, mute and solo are those of the channel that stays. One chain of effects is kept, and every sound of the channel plays through it: when only one of the two has effects, that chain, whichever channel it was on; when both have, keep says which: "into" (the chain of the channel that stays) or "from" (the chain of the one that goes, moved over with its settings), and the other chain is taken off. With effects on both and no keep the call is refused and names both chains: ask the person which to keep if they have not said. The strokes are not changed: each sound keeps its own timing and its strokes their own level curves. A sound that already carries merged sounds takes them along. One undo step, which also brings back a chain that was taken off; split_channel takes a merge apart again. Saved with the arrangement.',
    area: 'mix',
    input: object(
      {
        soundId: integer('The sound whose channel goes: its strokes move to the other strip.'),
        intoSoundId: integer('The sound whose channel stays.'),
        keep: choice('With effects on both channels, the chain that is kept.', ['into', 'from']),
      },
      ['soundId', 'intoSoundId'],
    ),
    needsAudio: true,
    run: async (args: { soundId: number; intoSoundId: number; keep?: KeptChain }, host) => {
      const engine = needEngine(host)
      const piece = host.arrangement.piece
      /** What the merge comes to on the arrangement as it stands, or the refusal. */
      const choose = () => {
        const sound = findSound(host, args.soundId)
        const into = findSound(host, args.intoSoundId)
        const { score } = engine.arbiter
        for (const entry of [sound, into]) {
          if (!findStripHost(score, brushTrackName(entry.id))) {
            fail(`"${entry.name}" has no channel yet: a sound has one once it has a stroke or an effect.`)
          }
        }
        const choice =
          channelChoice(score, sound.id, into.id) ??
          fail(`"${sound.name}" and "${into.name}" play through one channel already.`)
        if (choice.ask && args.keep === undefined) {
          const chain = (side: MergeSide) => side.effects.map((device) => device.deviceId).join(', ')
          fail(
            `Both channels have effects: "${choice.into.name}" (${chain(choice.into)}) and "${choice.from.name}" (${chain(choice.from)}). Say which chain to keep: keep "into" for those of "${choice.into.name}", "from" for those of "${choice.from.name}".`,
          )
        }
        leaveInHand(engine, choice.from.sampleId, choice.into.sampleId)
        return { choice, kept: choice.ask ? args.keep! : choice.keep }
      }
      let chosen = choose()
      // A chain that changes strip is made again from the arrangement: what a hosted plug-in holds is read in first.
      if (hostsPlugin(engine.arbiter.score, chosen.choice.from.sampleId, chosen.choice.into.sampleId)) {
        await engine.capturePluginState()
        // That was a wait. What was chosen was chosen on the piece that was there, with its channels and its
        // faders as they then were: it is not merged into another, and the rest is looked at again.
        samePiece(host, piece, 'nothing was merged')
        chosen = choose()
      }
      const { choice, kept } = chosen
      host.arrangement.mergeChannel(choice.from.sampleId, choice.into.sampleId, kept)
      await engine.whenRendered()
      await host.settle()
      return {
        merged: { soundId: choice.from.sampleId, name: choice.from.name },
        keptEffectsOf: kept === 'into' ? choice.into.name : choice.from.name,
        into: describeMixRow(host, choice.into.sampleId),
      }
    },
  },
  {
    name: 'split_channel',
    title: 'Split a merged sound off its channel',
    description:
      'Takes a merge_channels apart: gives a sound that was merged into another\'s channel a strip of its own again. Its strip starts at the level, pan, mute and solo of the channel it leaves, so it sounds as loud as it did, without its effects: those stay with the channel. Given the sound a channel is named after, every sound merged into it is split off. One undo step. get_mix says which sounds are merged: a row with playsThrough is merged into that sound, a row with carries has those sounds merged into it.',
    area: 'mix',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    needsAudio: true,
    run: async (args: { soundId: number }, host) => {
      const engine = needEngine(host)
      const piece = host.arrangement.piece
      const sound = findSound(host, args.soundId)
      const unmerged = `"${sound.name}" is not merged with any other sound.`
      if (!splitOps(engine.arbiter.score, sound.id)) fail(unmerged)
      leaveInHand(engine, sound.id)
      if (hostsPlugin(engine.arbiter.score, sound.id)) {
        await engine.capturePluginState()
        // That was a wait: the split was asked for on the piece that was there, with its faders as they then were held.
        samePiece(host, piece, 'nothing was split')
        leaveInHand(engine, sound.id)
      }
      const split = host.arrangement.splitChannel(sound.id)
      if (split.length === 0) fail(unmerged)
      await engine.whenRendered()
      await host.settle()
      return { split: split.map((sampleId) => describeMixRow(host, sampleId)) }
    },
  },
  {
    name: 'set_channel_mix',
    title: 'Mute or solo the keys or the mic',
    description:
      'Mute and solo on the Keys ("instrument") and Mic ("input") strips of the mixer: the strip\'s number, which is its switch and is lit while the strip is heard, and S. Solo is in place: while any strip is soloed, only soloed strips are heard. Muting the mic is the same switch as input.monitor turned round. Both are saved with the arrangement and undoable. Their level and pan are set_control (synth.level, synth.pan, input.level, input.pan); a painted sound\'s strip is set_sound_mix.',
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
      // Both tracks are in the arrangement, so their strips are written there.
      const owner = args.channel === 'instrument' ? SYNTH_TRACK : INPUT_TRACK
      const ops = stripOps(engine, owner, { mute: args.mute, solo: args.solo })
      applyStripOps(engine, ops, args.channel === 'instrument' ? 'Mix the keys' : 'Mix the mic')
      await engine.whenRendered()
      await host.settle()
      return describeFixedStrips(host).find((entry) => entry.channel === args.channel)
    },
  },
  {
    name: 'reset_peaks',
    title: 'Reset the peak numbers of the mix',
    description:
      'Lets go of the highest peak the strips of the mixer hold. The number under the meter of each strip, and at the head of the Master, keeps the highest level its channel has reached since it was last reset (peakDb in get_mix), and is lit red once the channel has reached full scale and clipped. With no argument every strip is reset, the master among them: Reset in the Mix. With a channel, that one: "sound" with a soundId for a painted sound (a sound merged into another\'s channel resets that channel), "instrument" for the Keys, "input" for the Mic, "master". It is what a press on the number does. The peaks are the page\'s own: not saved with the piece, not an undo step, and reset when another piece is opened. To learn how high a passage peaks, reset, let it play, then read get_mix. The page reads them as it draws, so while its tab is hidden behind another nothing is held (outputPeak in get_mix still reads the output right now).',
    area: 'mix',
    input: object({
      channel: choice('The one strip to reset; left out, every strip.', ['sound', 'instrument', 'input', 'master']),
      soundId: integer('For the "sound" channel: a painted sound.'),
    }),
    needsAudio: true,
    run: (args: { channel?: 'sound' | 'instrument' | 'input' | 'master'; soundId?: number }, host) => {
      const engine = needEngine(host)
      if (args.channel === undefined) {
        if (args.soundId !== undefined) fail('Give channel "sound" with a soundId, or leave both out to reset every strip.')
        resetPeaks()
        return { reset: 'all' }
      }
      if (args.channel !== 'sound') {
        if (args.soundId !== undefined) fail('soundId goes with channel "sound".')
        resetPeaks(args.channel)
        return { reset: args.channel }
      }
      if (args.soundId === undefined) fail('Give the soundId of the painted sound whose strip to reset.')
      const sound = findSound(host, args.soundId)
      if (!host.arrangement.snapshot.sounds.some((entry) => entry.sampleId === sound.id)) {
        fail(`${sound.name} has no strip in the mix: nothing is painted with it.`)
      }
      const { channel } = soundStrip(engine.arbiter.score, sound.id)
      resetPeaks(soundPeakKey(channel))
      return { reset: 'sound', soundId: channel }
    },
  },
  {
    name: 'set_strip_tools',
    title: 'Switch a strip\'s EQ, compressor or limiter',
    description:
      `The EQ, Comp and Limit cells of a mixer strip: tools made for ambient sound, which is long, layered and sustained where ordinary mix tools expect transients. ${TOOL_LIST}. true switches a tool on, adding it after the channel's other effects when it is not there yet, with settings that fit the channel (a sound's EQ goes by its kind: a drone keeps its weight, a texture loses its rumble; a sound written wholly in the bass keeps its weight whatever its kind); false bypasses it and keeps its settings. A tool switched on whose device cannot be made here is refused by name: it is written into the piece and makes no sound, and undo takes it out. The master's limiter is the one tool a piece starts with: on, last in the master's chain, with a true-peak ceiling at -0.3 dB and Auto gain at 12 dB, so a quiet mix is turned up by as much as that until its loudest part sits at the ceiling, and held there (a quiet passage stays quiet; the Master fader, which comes before it, is made up for). update_effect sets how far it may go (autoGain, 0 is off), the ceiling, and gain, which pushes the levelled mix into the ceiling. A piece saved before Auto gain keeps the limiter it had (a ceiling at -1 dB, nothing turned up) until its autoGain is turned up or its preset "Full level" is picked. The mix is limited unless the limiter is switched off here. Give only the tools to change. A tool is an effect like any other from then on: get_channel finds it, update_effect turns its knobs and picks its presets, remove_effect takes it away. The tools named in one call are switched together or not at all: one edit of the arrangement, saved and one undo step. Returns the strip's tools as they stand.`,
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
        // A tool that is written and could not be made: said as it is, with the undo that takes it out.
        // Any other fault is the tool's own to fail with.
      }).catch((error: unknown) => {
        if (error instanceof StripToolUnmade) fail(error.message)
        throw error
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
          wanted.map((tool) => [tool.id, stripToolPreset(tool.id, args.channel, kind, sampleId)]),
        ),
        effects: engine.effectIds(args.channel, sampleId),
      }
    },
  },
  {
    name: 'set_control',
    title: 'Turn a fixed control',
    description:
      'Sets one of the knobs and faders the workstation always has: the plate reverb of the Master, which every channel runs into (reverb.mix, reverb.decay, reverb.damping, reverb.predelayMs; it is the first effect of the Master\'s chain, listed by get_channel and turned, switched off, moved or removed like any effect; in a piece whose plate was removed, reverb.mix above 0 puts it back and the other three do nothing), master.gain, synth.level and synth.pan (the instrument), clips.level and clips.pan (all painted sound together), input.level, input.pan and input.monitor (a switch: 1 hears the live input, 0 does not, and a value between lands on the nearer). Ranges are in get_mix. Each is saved with the arrangement, and a turn is one undo step. These are also what a MIDI controller can be mapped to.',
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
      const engine = needEngine(host)
      const spec = liveControl(args.controlId)
      if (args.value < spec.min || args.value > spec.max) {
        fail(`${args.controlId} goes from ${spec.min} to ${spec.max}; ${args.value} is outside it.`)
      }
      host.setControl(args.controlId, args.value)
      // Reverb mix turned up in a piece without its plate puts the plate back: the answer waits until the graph
      // has it, and the master's other effects behind it again.
      await engine.whenRendered()
      await host.settle()
      return describeControls(host).find((control) => control.controlId === args.controlId)
    },
  },
]
