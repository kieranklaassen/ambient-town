// The device strip: the instrument and its settings, and the chain of
// effects on each channel. The instrument, its effects and the effects on a
// sound, the live input or the master belong to the arrangement, so an edit
// is an operation on its document (saved, undoable), as it is when the person
// uses the strip; a chain the arrangement does not hold is changed on the graph.

import {
  AGENT_AUTHOR,
  MASTER_OWNER,
  capturePreset,
  clampParam,
  createPatchDevice,
  findDevice,
  findStripHost,
  hasPreset,
  isEditorDevice,
  patchDeviceParams,
  scoreDeviceFromPatch,
  type Arbiter,
  type Device,
  type Operation,
  type PatchDevice,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'
import { isMissingNativeDevice } from '@kieranklaassen/live-mix/native'

import { addedEffectIndex, freshDeviceId, instrumentOf } from '@/audio/arrangement-score'
import { isUnknownDevice, isUnknownPreset } from '@/audio/unknown-devices'
import {
  KNOB_LFO_DEFAULT,
  KNOB_LFO_RATE,
  KNOB_LFO_SHAPES,
  describeKnobLfo,
  knobLfoBlock,
  knobLfoOf,
  knobLfos,
  removeKnobLfoOp,
  setKnobLfoOp,
  type KnobLfoShape,
} from '@/audio/knob-lfo'
import { currentDeviceId } from '@/audio/device-ids'
import { describeFactoryDevice } from '@/audio/factory'
import { checkPatch } from '@/audio/made-render'
import { PLUGIN_BUFFER_CHOICES, type PluginBuffer } from '@/audio/plugin-host'
import { HELD_NOTICE, type EffectHost, type LiveEngine } from '@/audio/live-engine'
import { effectCanPreview, effectPresetPatch } from '@/pages/live/effect-presets'
import { devicePresetPatch } from '@/pages/live/instrument-presets'
import { EFFECT_PRESET_NAME_MAX, effectPresetName } from '@/pages/live/made-library'
import { effectPresetNameFault, fittedEffectPreset } from '@/pages/live/saved-effect-presets'
import { instrumentChoices } from '@/pages/live/instrument-rack'

import type { AgentHost } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  list,
  number,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import {
  CHANNEL,
  CHANNEL_ARGUMENTS,
  PATCH_DEVICE,
  describeDevice,
  describePickable,
  findDeviceDescriptor,
  findSound,
  needEngine,
  resolveChannel,
  type ChannelTarget,
} from './shared'
import { clockParamOf, paramsWithClock } from '@/audio/own-clock'
import { inheritedKey, ownKey } from '@/audio/own-key'

const EFFECT_INDEX = integer('Which effect: its place in the chain, 0 first (see get_channel).', {
  minimum: 0,
})

const EFFECT_PRESET = string(
  "One of the effect's presets by name: its own, or one the person saved for it (see get_device); params overlay it.",
)

const PARAMS = {
  type: 'object',
  description: "Parameter values by name, in the parameter's own units and range (see get_device or get_channel).",
  additionalProperties: { type: 'number' },
} as const

function paramValues(device: Device): Record<string, number> {
  return Object.fromEntries(
    Object.keys(device.params).map((name) => [name, round(device.getParam(name), 4)]),
  )
}

/** The id the arrangement's document knows this chain's owner by, or null when the chain is not in it. */
function scoreOwner(engine: LiveEngine, target: EffectHost): string | null {
  if (target.host === engine.masterEffects || target.host === engine.engine.master) return MASTER_OWNER
  const name = (target.host as { name?: string }).name
  return name !== undefined && findStripHost(engine.arbiter.score, name) ? name : null
}

/** The effects of a chain as the strip shows them: after what the app pins, in signal order. */
function effectsOf(target: EffectHost): readonly Device[] {
  return target.host.inserts.slice(target.pinned)
}

/** The LFOs on an effect's knobs, by parameter; nothing for an effect that has none. params stay where the knobs are set. */
function lfosOf(engine: LiveEngine, id: string | undefined) {
  const found = id === undefined ? [] : knobLfos(engine.arbiter.score, id)
  if (found.length === 0) return {}
  return {
    lfos: Object.fromEntries(
      found.map((lfo) => [lfo.param, { shape: lfo.shape, rateHz: round(lfo.rateHz, 4), depth: round(lfo.depth, 4) }]),
    ),
  }
}

/**
 * What a tool says of a device that is not here: a hosted plug-in this machine cannot load, or an instrument
 * or effect this build does not have. Its stand-in has no knobs, so params are the settings the piece keeps
 * for it, as they were saved; nothing for a device that is here.
 */
function notHere(device: Device, scored: ScoreDevice | null | undefined) {
  if (!isMissingNativeDevice(device)) return {}
  return {
    unavailable: true,
    note: device.notice,
    params: { ...scored?.params },
    ...(scored?.preset !== undefined ? { preset: scored.preset } : {}),
  }
}

export function describeEffects(engine: LiveEngine, target: EffectHost) {
  const { score } = engine.arbiter
  return effectsOf(target).map((device, index) => {
    const id = engine.arbiter.deviceIdFor(device)
    const scored = id === undefined ? undefined : findDevice(score, id)?.device
    // A preset this build's effect lacks is kept by name: the effect is on its own defaults under what was turned.
    const unknownPreset = isUnknownPreset(engine.engine.devices, device.id, scored?.preset)
    return {
      index,
      deviceId: device.id,
      name: describeFactoryDevice(device.id)?.name ?? engine.engine.devices.get(device.id)?.name ?? device.id,
      ...(engine.isDeskStrip(device) ? { deskOfTheMix: true } : {}),
      bypass: scored?.bypass ?? device.bypass,
      params: paramValues(device),
      ...lfosOf(engine, id),
      ...(isEditorDevice(device) ? { hasOwnWindow: true } : {}),
      ...notHere(device, scored),
      ...(unknownPreset ? { presetNotInThisBuild: scored?.preset } : {}),
    }
  })
}

async function describeChannel(host: AgentHost, { channel, sound, target }: ChannelTarget) {
  const engine = needEngine(host)
  await engine.whenRendered()
  // A sound's track may have been made anew by the render.
  const current = engine.effectHost(channel, sound?.id ?? null) ?? target
  return {
    channel,
    ...(sound ? { sound: { soundId: sound.id, name: sound.name } } : {}),
    ...(channel === 'instrument'
      ? {
          instrument: {
            deviceId: engine.instrumentId,
            params: paramValues(engine.synth.device),
            ...notHere(engine.synth.device, instrumentOf(engine.arbiter.score)),
          },
        }
      : {}),
    effects: describeEffects(engine, current),
    undoable: scoreOwner(engine, current) !== null,
  }
}

/**
 * What a tool says of an effect it wrote that the arrangement no longer holds once the engine has rendered:
 * the person undid it, or took it out, in that time. Not "could not be loaded", whose advice is to undo.
 */
function goneWhileMade(deviceId: string): string {
  return `"${deviceId}" was undone or taken out while it was being made: it is not in the chain, and there is nothing of it to undo.`
}

/** One edit of the document, in the agent's name, as its own undo step. */
function applyScored(arbiter: Arbiter, op: Operation, label: string): void {
  const { outcome, ticket } = arbiter.apply(op, { author: AGENT_AUTHOR, label })
  // Only an edit that was made ends a step: refused, it would cut the drag it was refused for in two.
  if (outcome === 'applied') arbiter.endGesture()
  if (outcome !== 'applied') {
    // A deferred write would land when the person lets go, after the caller was told it was not made.
    if (ticket !== undefined) arbiter.cancel(ticket)
    fail(HELD_NOTICE)
  }
}

function effectAt(target: EffectHost, index: number): Device {
  const effects = effectsOf(target)
  return (
    effects[index] ??
    fail(
      effects.length === 0
        ? 'That channel has no effects.'
        : `There is no effect ${index}: the chain has ${effects.length} (0 to ${effects.length - 1}).`,
    )
  )
}

function checkEffect(host: AgentHost, device: PatchDevice): void {
  const problems = checkPatch({ effects: [device] }, describePickable(host))
  if (problems.length > 0) {
    fail(`${problems.map((problem) => `${problem.path.replace('effects[0].', '')} ${problem.message}`).join('; ')}. See get_device.`)
  }
}

/**
 * An effect as a tool was asked for it, with a preset the person saved for it
 * turned into what that preset is: its knob values, every knob named, and the
 * params given beside it on top. A piece then carries the values and never the
 * name, as it does when the person picks the preset. A name the effect ships
 * is left to the effect.
 */
function withSavedPreset(host: AgentHost, effect: PatchDevice, loaded?: Device): PatchDevice {
  if (effect.preset === undefined) return effect
  const descriptor = describeDevice(host)(effect.deviceId)
  if (!descriptor || hasPreset(descriptor, effect.preset)) return effect
  const own = host.made.effectPreset(effect.deviceId, effect.preset)
  if (!own) return effect
  const { preset: _name, ...rest } = effect
  // A value from when the knob reached further stops where its range does today, as the knob does when the
  // preset is clicked: it is not a value the caller gave, to be refused for. A hosted plug-in's knobs are
  // its own to say and its descriptor names none: the one on the channel says them, and one not made yet
  // takes the preset as it was saved, as a click puts it.
  const knobs = descriptor.dynamicParams ? loaded?.params : descriptor.params
  const params = knobs
    ? Object.fromEntries(
        Object.entries(knobs).map(([name, spec]) => [
          name,
          own.params[name] === undefined ? spec.default : clampParam(spec, own.params[name]),
        ]),
      )
    : Object.fromEntries(Object.entries(own.params).filter(([name]) => !inheritedKey(name)))
  return { ...rest, params: { ...params, ...(effect.params ?? {}) } }
}

/**
 * A hosted plug-in says its knobs once it is loaded, so what is set on one that is on a channel is held to
 * the plug-in itself, by name and by range: the engine throws at a name the plug-in lacks, and nothing
 * written after that reaches the graph. One that did not load is a stand-in with no knob to hold a name
 * to: it keeps the settings it came with, and a name written beside them is one the plug-in may lack
 * when it is here again. The app's own devices are held to their descriptors (`checkPatch`).
 */
function checkLoaded(host: AgentHost, device: Device, asked: { preset?: string; params?: Record<string, number> }): void {
  if (!describeDevice(host)(device.id)?.dynamicParams) return
  const given = Object.entries(asked.params ?? {})
  if (isMissingNativeDevice(device)) {
    if (asked.preset === undefined && given.length === 0) return
    fail(`"${device.id}" is not loaded here, so its parameters cannot be set. ${device.notice}`)
  }
  const problems = given.flatMap(([name, value]) => {
    const spec = ownKey(device.params, name) ? device.params[name] : undefined
    if (!spec) return [`params.${name} "${device.id}" has no parameter "${name}"; it has ${Object.keys(device.params).join(', ')}`]
    if (Number.isFinite(value) && value >= spec.min && value <= spec.max) return []
    return [`params.${name} ${value} is outside ${spec.min}..${spec.max}${spec.unit ? ` ${spec.unit}` : ''}`]
  })
  if (problems.length > 0) fail(`${problems.join('; ')}. See get_channel.`)
}

/** The presets the person saved for an effect, by name, for an answer that lists an effect's presets. */
function savedPresets(host: AgentHost, deviceId: string): Record<string, Readonly<Record<string, number>>> {
  return Object.fromEntries(host.made.effectPresets(deviceId).map((preset) => [preset.name, preset.params]))
}

function checkInstrument(host: AgentHost, device: PatchDevice): void {
  const problems = checkPatch({ instrument: device, effects: [] }, describePickable(host))
  if (problems.length > 0) {
    fail(`${problems.map((problem) => `${problem.path.replace('instrument.', '')} ${problem.message}`).join('; ')}. See get_device.`)
  }
}

/** Move the insert at `from` to `to` on a chain that is not in the document: the tail is re-added in order. */
function reorder(target: EffectHost, from: number, to: number): void {
  const current = [...target.host.inserts]
  const next = [...current]
  const [moved] = next.splice(from, 1)
  next.splice(to, 0, moved)
  let first = 0
  while (first < current.length && current[first] === next[first]) first += 1
  for (const device of current.slice(first)) target.host.removeInsert(device)
  for (const device of next.slice(first)) target.host.addInsert(device)
}

/** How many of the app's pinned inserts the document holds: a sound's trim is in it. */
function pinnedInScore(engine: LiveEngine, target: EffectHost): number {
  return target.host.inserts
    .slice(0, target.pinned)
    .filter((device) => engine.arbiter.deviceIdFor(device) !== undefined).length
}

const NO_PLUGIN_HOST =
  'There is no plug-in host here: VST3 and Audio Unit plug-ins need the desktop app. In a browser tab the app\'s own instruments and effects are what there is (list_devices).'

function describePlugins(host: AgentHost) {
  if (!host.plugins) return { available: false, note: NO_PLUGIN_HOST }
  const {
    status,
    plugins,
    failed,
    crashed,
    names,
    reasons,
    scanning,
    stopped,
    error,
    info,
    buffer,
  } = host.plugins.state
  return {
    available: true,
    status,
    ...(info ? { formats: info.formats } : {}),
    ...(error ? { error } : {}),
    ...(scanning ? { scanning } : {}),
    // A scan was stopped: the list may not be all there is until scan_plugins carries on.
    ...(stopped ? { scanStopped: true } : {}),
    buffer,
    plugins: plugins.map((plugin) => ({
      deviceId: plugin.id,
      name: plugin.name,
      vendor: plugin.vendor,
      format: plugin.format,
      kind: plugin.isInstrument ? 'instrument' : 'effect',
    })),
    // Neither is opened by a scan again: scan_plugins with retry gives named ones another go.
    // "why" is what the scan found wrong with the file, where it could tell.
    couldNotLoad: failed.map((file) => ({
      name: names[file] ?? file,
      file,
      ...(reasons[file] ? { why: reasons[file] } : {}),
    })),
    // Left out of scans for crashing or never answering.
    leftOut: crashed.map((file) => ({ name: names[file] ?? file, file })),
  }
}

export const deviceTools: AgentTool[] = [
  {
    name: 'get_channel',
    title: 'Read a channel',
    description:
      'What is on a channel of the bottom bar: its effects in order, each with its place (index), whether it is bypassed and every parameter value; for the instrument channel also the instrument and its settings. An instrument or effect marked unavailable is not here (a plug-in this machine cannot load, or one this build does not have, saved by a newer build): note says what it does meanwhile, params are the settings the piece keeps for it, and it stays in the piece, so leave it unless asked. presetNotInThisBuild names a preset the effect lacks in this build: the effect is on its own defaults and the piece keeps the name. "undoable" says whether edits to this chain are on the undo history: every channel\'s are, the live input\'s too, as long as the arrangement holds the chain.',
    area: 'devices',
    input: object(CHANNEL_ARGUMENTS, ['channel']),
    readOnly: true,
    needsAudio: true,
    run: async (args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number }, host) =>
      describeChannel(host, await resolveChannel(host, args)),
  },
  {
    name: 'show_channel',
    title: 'Show a channel',
    description:
      'Brings a channel up in the bottom bar so the person sees its devices (the bar opens if it was folded and goes from the Mix into that chain if the mix was showing, with the mixer strip of that channel on its side at the left and Mix above it as the way back): the channels the person sees as Keys ("instrument"), Sound ("sound"), Mic ("input") and Master. Each is drawn left to right as a signal chain: its source, each step, then Out. For "sound" with a soundId the strip shows that sound (by selecting one of its strokes, or making it the brush when it has none).',
    area: 'devices',
    input: object({ channel: CHANNEL, soundId: CHANNEL_ARGUMENTS.soundId }, ['channel']),
    run: async (args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number }, host) => {
      if (args.channel === 'sound' && args.soundId != null) {
        const sound = findSound(host, args.soundId)
        // A sound merged into another's channel is shown as that channel: the strip names the sound it is named after.
        const channel =
          host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === sound.id)?.channel ?? sound.id
        if (host.state().activeSound?.sampleId !== channel) {
          const stroke = host.arrangement.strokes.find((entry) => entry.sampleId === sound.id)
          if (stroke) host.select(stroke.id)
          else host.pickBrush(sound)
        }
      }
      host.showChannel(args.channel)
      await host.settle()
      const state = host.state()
      return {
        channelShown: state.deviceChannel,
        soundShown: state.activeSound
          ? { soundId: state.activeSound.sampleId, name: state.activeSound.name }
          : null,
      }
    },
  },
  {
    name: 'set_instrument',
    title: 'Choose the instrument',
    description:
      'Puts another instrument under the keys, MIDI and the chords: the Instrument block\'s picker. Its level, pan and effects stay. Saved with the arrangement, and one undo step. "sine" is the built-in one; list_devices with category "instrument" gives the rest. A sample instrument (granular synth, sampler) plays the brush, so pick a brush with set_brush.',
    area: 'devices',
    input: object({ deviceId: string('An instrument id, e.g. "sine".') }, ['deviceId']),
    needsAudio: true,
    run: async (args: { deviceId: string }, host) => {
      const engine = needEngine(host)
      // The list the strip shows: in the desktop app that includes plug-in instruments.
      const choices = instrumentChoices(engine.engine.devices.list())
      const choice = choices.find((entry) => entry.id === args.deviceId)
      if (!choice) {
        // One the piece holds that this build does not have is kept where it is, and cannot be picked.
        if (isUnknownDevice(engine.engine.devices.get(args.deviceId))) {
          fail(`"${args.deviceId}" is not in this build, so it cannot be picked. A piece that names it keeps it as it came. The instruments are: ${choices.map((entry) => entry.id).join(', ')}.`)
        }
        fail(`"${args.deviceId}" is not an instrument. The instruments are: ${choices.map((entry) => entry.id).join(', ')}.`)
      }
      if (host.state().instrumentLoadingId !== null) fail('Another instrument is still loading. Try again in a moment.')
      await host.changeInstrument(args.deviceId)
      await host.settle()
      const error = host.state().instrumentError
      if (error) fail(`The instrument did not load: ${error}`)
      // A pick made while this one was tried is the one that lands: this one changed nothing, and the name asked for is not the instrument that plays.
      if (engine.instrumentId !== args.deviceId) fail('The instrument did not load: another pick took over.')
      return { instrument: { deviceId: engine.instrumentId, name: choice.name, params: paramValues(engine.synth.device) } }
    },
  },
  {
    name: 'set_instrument_params',
    title: 'Turn the instrument\'s knobs',
    description:
      "Sets parameters of the instrument that is playing: its panel's knobs. With preset, one of the instrument's own presets is applied first and params go on top: the preset name of the Instrument block, its ‹ and › cells, and a preset row of its picker (for a preset of another instrument, set_instrument first). Saved with the arrangement, and one undo step.",
    area: 'devices',
    input: object({
      preset: string("One of the instrument's own presets by name (see get_device)."),
      params: PARAMS,
    }),
    needsAudio: true,
    run: async (args: { preset?: string; params?: Record<string, number> }, host) => {
      const engine = needEngine(host)
      const device = engine.synth.device
      const settings: PatchDevice = { deviceId: engine.instrumentId, preset: args.preset, params: args.params }
      checkLoaded(host, device, args)
      checkInstrument(host, settings)
      const descriptor = findDeviceDescriptor(host, engine.instrumentId)
      // A preset names every value it sets; without one only what was given changes.
      // The clock of a row of steps stays with the piece's, unless a value for it was given.
      const clock = clockParamOf(descriptor.params)
      const named = args.preset === undefined ? {} : patchDeviceParams(descriptor, settings)
      const timed = clock !== undefined && args.params?.[clock] === undefined ? paramsWithClock(engine.document.score, descriptor, named) : named
      const values = args.preset !== undefined ? timed : (args.params ?? {})
      if (Object.keys(values).length === 0) fail('Give params, a preset, or both.')
      // The instrument is the arrangement's, so its knobs are written there.
      const id = engine.arbiter.deviceIdFor(device)
      if (id !== undefined) {
        applyScored(
          engine.arbiter,
          { type: 'device.setParams', device: id, params: values },
          `Edit ${engine.instrumentId}`,
        )
        await engine.whenRendered()
      } else {
        for (const [name, value] of Object.entries(values)) {
          if (ownKey(device.params, name)) device.setParam(name, value)
        }
      }
      await host.settle()
      return { instrument: { deviceId: engine.instrumentId, params: paramValues(device) } }
    },
  },
  {
    name: 'audition_instrument_preset',
    title: 'Preview an instrument\'s own preset',
    description:
      'Plays a few seconds of an instrument on one of its own presets beside the session, without loading anything: the play cell of a preset row in the instrument picker. A sample instrument (granular synth, sampler) is heard on the brush. stop_audition stops it. You cannot hear it; get_device says what the preset sets.',
    area: 'devices',
    input: object(
      {
        deviceId: string('An instrument id (list_devices with category "instrument").'),
        preset: string("One of that instrument's own presets by name (see get_device)."),
      },
      ['deviceId', 'preset'],
    ),
    needsAudio: true,
    run: async (args: { deviceId: string; preset: string }, host) => {
      const engine = needEngine(host)
      const choice = instrumentChoices(engine.engine.devices.list()).find((entry) => entry.id === args.deviceId)
      if (!choice) fail(`"${args.deviceId}" is not an instrument. See list_devices with category "instrument".`)
      const presets = Object.keys(findDeviceDescriptor(host, args.deviceId).presets ?? {})
      if (!presets.includes(args.preset)) {
        fail(
          presets.length === 0
            ? `${choice.name} has no presets of its own.`
            : `${choice.name} has no preset "${args.preset}". It has: ${presets.join(', ')}.`,
        )
      }
      const patch = devicePresetPatch(choice, args.preset)
      host.previewPreset(patch)
      await host.settle()
      return { previewing: patch.name }
    },
  },
  {
    name: 'audition_effect_preset',
    title: 'Preview an effect\'s own preset',
    description:
      'Plays a few seconds through an effect on one of its own presets beside the session, without adding or changing anything: the play cell of a row in an effect\'s preset list, and the one beside Presets in the Add effect picker. It is heard on the brush where a sound is picked, else on a dry electric piano. stop_audition stops it. You cannot hear it; get_device says what the preset sets.',
    area: 'devices',
    input: object(
      {
        deviceId: string('An effect id (list_devices).'),
        preset: string("One of that effect's presets by name: its own, or one the person saved (see get_device)."),
      },
      ['deviceId', 'preset'],
    ),
    needsAudio: true,
    run: async (args: { deviceId: string; preset: string }, host) => {
      const engine = needEngine(host)
      const descriptor = engine.engine.devices.get(args.deviceId)
      if (!descriptor || descriptor.category === 'instrument') {
        fail(`"${args.deviceId}" is not an effect. See list_devices.`)
      }
      // A name the effect has for one of its own is the effect's: it plays what it came with.
      const shipped = Object.keys(descriptor.presets ?? {}).includes(args.preset)
      const own = shipped ? undefined : host.made.effectPreset(descriptor.id, args.preset)
      const presets = [...Object.keys(savedPresets(host, descriptor.id)), ...Object.keys(descriptor.presets ?? {})]
      if (!own && !shipped) {
        fail(
          presets.length === 0
            ? `${descriptor.name} has no presets of its own.`
            : `${descriptor.name} has no preset "${args.preset}". It has: ${presets.join(', ')}.`,
        )
      }
      if (!effectCanPreview(args.deviceId)) {
        fail(`${descriptor.name} cannot be previewed: a preview renders the app's own effects only. Add it and listen there.`)
      }
      // One the person saved is heard by its knob values, under the name it was saved as.
      const patch = own
        ? effectPresetPatch(descriptor, own.name, fittedEffectPreset(own, () => descriptor).params)
        : effectPresetPatch(descriptor, args.preset)
      host.previewChain(patch)
      await host.settle()
      return { previewing: patch.name }
    },
  },
  {
    name: 'add_effect',
    title: 'Add an effect',
    description:
      'Adds an effect to a channel\'s chain: the Add effect cell at the end of a chain and the picker it opens. With preset it starts on one of its own presets, or on one the person saved for it (get_device, savedPresets), as a preset name pressed in the picker does. It goes last unless index says where; on the master, last is in front of the limiter while that is the last thing there, so the mix stays limited. On the "sound" channel it is on every stroke of that sound; on "master" on everything. Returns the chain as it is now.',
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        ...PATCH_DEVICE.properties,
        preset: EFFECT_PRESET,
        index: integer('Where in the chain it goes, 0 first (default: last).', { minimum: 0 }),
      },
      ['channel', 'deviceId'],
    ),
    needsAudio: true,
    run: async (
      args: PatchDevice & { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index?: number },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const { target } = resolved
      const effect = withSavedPreset(host, {
        // An id the effect had before it was renamed adds the effect under the id of today.
        deviceId: currentDeviceId(args.deviceId),
        ...(args.preset !== undefined ? { preset: args.preset } : {}),
        ...(args.params !== undefined ? { params: args.params } : {}),
        ...(args.bypass ? { bypass: true } : {}),
      })
      checkEffect(host, effect)
      const count = effectsOf(target).length
      const index = Math.min(args.index ?? count, count)
      const owner = scoreOwner(engine, target)
      const written = owner !== null ? scoreDeviceFromPatch(freshDeviceId(engine.arbiter.score, effect.deviceId), effect) : null
      if (owner !== null && written !== null) {
        // With no index it goes where the Add effect cell puts it.
        const last = args.index === undefined ? addedEffectIndex(engine.arbiter.score, owner) : undefined
        applyScored(
          engine.arbiter,
          {
            type: 'device.add',
            owner,
            device: written,
            index: last ?? pinnedInScore(engine, target) + index,
          },
          `Add ${effect.deviceId}`,
        )
      } else {
        const device = await createPatchDevice(engine.engine.devices, engine.context, effect)
        target.host.addInsert(device)
        if (index < count) reorder(target, target.pinned + count, target.pinned + index)
      }
      const after = await describeChannel(host, resolved)
      if (written !== null && !findDevice(engine.arbiter.score, written.id)) fail(goneWhileMade(effect.deviceId))
      // The engine only logs a device it could not make. One written in the arrangement is asked for by its
      // id, since another effect may have come or gone while it was made; a chain of the graph's own that
      // did not grow says so.
      if (written !== null ? !engine.deviceInGraph(written.id) : after.effects.length <= count) {
        fail(
          owner !== null
            ? `"${effect.deviceId}" could not be loaded here, so it makes no sound. It is written in the arrangement all the same: undo takes it out.`
            : `"${effect.deviceId}" could not be loaded here: the chain is as it was.`,
        )
      }
      return after
    },
  },
  {
    name: 'update_effect',
    title: 'Turn an effect\'s knobs',
    description:
      "Changes an effect that is on a channel: its parameters, one of its presets (applied first, params on top), and whether it is bypassed. A preset sets every knob, as the preset cell on the effect, its ‹ › and a row of its list do; it is one the effect came with or one the person saved (save_effect_preset). get_device lists both, the saved ones first, as the cells step through them. Give only what should change. Returns the chain as it is now.",
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        preset: EFFECT_PRESET,
        params: PARAMS,
        bypass: boolean('Switch the effect off (true) or back on (false) without removing it.'),
      },
      ['channel', 'index'],
    ),
    needsAudio: true,
    run: async (
      args: {
        channel: 'instrument' | 'sound' | 'input' | 'master'
        soundId?: number
        index: number
        preset?: string
        params?: Record<string, number>
        bypass?: boolean
      },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const device = effectAt(resolved.target, args.index)
      checkLoaded(host, device, args)
      const settings = withSavedPreset(host, { deviceId: device.id, preset: args.preset, params: args.params }, device)
      checkEffect(host, settings)
      const values =
        settings.preset !== undefined
          ? patchDeviceParams(findDeviceDescriptor(host, device.id), settings)
          : (settings.params ?? {})
      if (Object.keys(values).length === 0 && args.bypass === undefined) {
        fail('Give params, a preset or bypass.')
      }
      const id = engine.arbiter.deviceIdFor(device)
      if (id !== undefined) {
        const ops: Operation[] = []
        if (Object.keys(values).length > 0) ops.push({ type: 'device.setParams', device: id, params: values })
        if (args.bypass !== undefined) ops.push({ type: 'device.bypass', device: id, bypass: args.bypass })
        const label = `Edit ${device.id}`
        applyScored(engine.arbiter, ops.length === 1 ? ops[0] : { type: 'batch', ops, label }, label)
      } else {
        for (const [name, value] of Object.entries(values)) {
          if (ownKey(device.params, name)) device.setParam(name, value)
        }
        if (args.bypass !== undefined) device.bypass = args.bypass
      }
      return describeChannel(host, resolved)
    },
  },
  {
    name: 'set_knob_lfo',
    title: 'Put an LFO on an effect\'s knob',
    description:
      `Puts an LFO on one knob of an effect, or changes the one it has: a right-click on the knob, Add LFO, and the small panel that opens (shape, rate, depth). The LFO swings the value around where the knob is set, by itself; the knob's own value in params does not change. shape is one of ${KNOB_LFO_SHAPES.join(', ')} (steps jumps to a random place each cycle, drift glides between them). rateHz is cycles a second on the clock, not on the tempo (${KNOB_LFO_RATE.min} to ${KNOB_LFO_RATE.max}; 0.25 is once in 4 seconds). depth is how far it swings each way, as a share of the knob's travel (0 to 1). A new one starts as ${describeKnobLfo(KNOB_LFO_DEFAULT).toLowerCase()}; give only what should change. One LFO a knob, any number of knobs; saved with the piece, in an export, one undo step. An effect that is a plug-in, or one of the plain filter, EQ, compressor and delay, cannot take one and the tool says so. Returns the chain, each effect with its lfos.`,
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        param: string("The knob, by its parameter's name (see get_channel)."),
        shape: choice('The shape of the swing.', KNOB_LFO_SHAPES),
        rateHz: number('Cycles a second.', { minimum: KNOB_LFO_RATE.min, maximum: KNOB_LFO_RATE.max }),
        depth: number("How far it swings each way, as a share of the knob's travel.", { minimum: 0, maximum: 1 }),
      },
      ['channel', 'index', 'param'],
    ),
    needsAudio: true,
    run: async (
      args: {
        channel: 'instrument' | 'sound' | 'input' | 'master'
        soundId?: number
        index: number
        param: string
        shape?: KnobLfoShape
        rateHz?: number
        depth?: number
      },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const device = effectAt(resolved.target, args.index)
      const id = engine.arbiter.deviceIdFor(device)
      if (!ownKey(device.params, args.param)) {
        fail(`"${device.id}" has no parameter "${args.param}"; it has ${Object.keys(device.params).join(', ')}.`)
      }
      const block = knobLfoBlock(device, id !== undefined, args.param)
      if (block !== null || id === undefined) fail(block ?? 'This effect is not kept with the piece.')
      const had = knobLfoOf(engine.arbiter.score, id, args.param) !== null
      const op = setKnobLfoOp(engine.arbiter.score, id, args.param, {
        ...(args.shape !== undefined ? { shape: args.shape } : {}),
        ...(args.rateHz !== undefined ? { rateHz: args.rateHz } : {}),
        ...(args.depth !== undefined ? { depth: args.depth } : {}),
      })
      if (op) applyScored(engine.arbiter, op, had ? 'Change LFO' : 'Add LFO')
      return { ...(await describeChannel(host, resolved)), changed: op !== null }
    },
  },
  {
    name: 'remove_knob_lfo',
    title: 'Take the LFO off an effect\'s knob',
    description:
      "Takes the LFO off one knob of an effect: a right-click on the knob, Remove LFO, or Remove LFO in its panel. The knob stays where it is set, and undo brings the LFO back. Returns the chain as it is now.",
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        param: string("The knob, by its parameter's name (see get_channel: an effect's lfos names the knobs that have one)."),
      },
      ['channel', 'index', 'param'],
    ),
    needsAudio: true,
    run: async (
      args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index: number; param: string },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const device = effectAt(resolved.target, args.index)
      const id = engine.arbiter.deviceIdFor(device)
      const op = id === undefined ? null : removeKnobLfoOp(engine.arbiter.score, id, args.param)
      if (!op) fail(`There is no LFO on "${args.param}" of that effect. get_channel lists each effect's lfos.`)
      applyScored(engine.arbiter, op, 'Remove LFO')
      return describeChannel(host, resolved)
    },
  },
  {
    name: 'move_effect',
    title: 'Reorder an effect',
    description:
      'Moves an effect to another place in its chain: the strip\'s ◂ ▸ buttons and drag handle. Order is signal order: a reverb before a delay is not a delay before a reverb.',
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        toIndex: integer('Where it should end up, 0 first.', { minimum: 0 }),
      },
      ['channel', 'index', 'toIndex'],
    ),
    needsAudio: true,
    run: async (
      args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index: number; toIndex: number },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const { target } = resolved
      const device = effectAt(target, args.index)
      const last = effectsOf(target).length - 1
      const to = Math.min(args.toIndex, last)
      if (to !== args.index) {
        const id = engine.arbiter.deviceIdFor(device)
        if (id !== undefined) {
          applyScored(
            engine.arbiter,
            { type: 'device.move', id, index: pinnedInScore(engine, target) + to },
            `Move ${device.id}`,
          )
        } else {
          reorder(target, target.pinned + args.index, target.pinned + to)
        }
      }
      return describeChannel(host, resolved)
    },
  },
  {
    name: 'remove_effect',
    title: 'Remove an effect',
    description: 'Takes an effect off a channel: the × on its panel. Undo brings it back.',
    area: 'devices',
    input: object({ ...CHANNEL_ARGUMENTS, index: EFFECT_INDEX }, ['channel', 'index']),
    needsAudio: true,
    run: async (
      args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index: number },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const device = effectAt(resolved.target, args.index)
      const id = engine.arbiter.deviceIdFor(device)
      if (id !== undefined) {
        applyScored(engine.arbiter, { type: 'device.remove', id }, `Remove ${device.id}`)
      } else {
        resolved.target.host.removeInsert(device)
        device.dispose()
      }
      return { removed: device.id, ...(await describeChannel(host, resolved)) }
    },
  },
  {
    name: 'replace_effect',
    title: 'Swap an effect for another',
    description:
      'Puts another effect in the place of one that is on a channel: the swap cell among an effect\'s tools (two arrows), the key Q, and a row of the list they open. The new effect starts as it comes, or with preset on one of its own presets (or one the person saved for it) and params on top. The old one goes with its settings and with what was automating it; the rest of the chain stays as it is. One undo step brings it back. Returns the chain as it is now.',
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        ...PATCH_DEVICE.properties,
        preset: EFFECT_PRESET,
      },
      ['channel', 'index', 'deviceId'],
    ),
    needsAudio: true,
    run: async (
      args: PatchDevice & { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index: number },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const { target } = resolved
      const old = effectAt(target, args.index)
      if (engine.isDeskStrip(old)) {
        fail(`"${old.id}" is this channel's strip of the desk the mix is on, so it is not swapped by itself. set_desk puts the mix on another desk, or takes this channel off it.`)
      }
      const effect = withSavedPreset(host, {
        // An id the effect had before it was renamed puts the effect in under the id of today.
        deviceId: currentDeviceId(args.deviceId),
        ...(args.preset !== undefined ? { preset: args.preset } : {}),
        ...(args.params !== undefined ? { params: args.params } : {}),
        ...(args.bypass ? { bypass: true } : {}),
      })
      checkEffect(host, effect)
      const id = engine.arbiter.deviceIdFor(old)
      const written = id !== undefined ? scoreDeviceFromPatch(freshDeviceId(engine.arbiter.score, effect.deviceId), effect) : null
      if (id !== undefined && written !== null) {
        applyScored(
          engine.arbiter,
          { type: 'device.replace', id, device: written },
          `Swap ${old.id} for ${effect.deviceId}`,
        )
      } else {
        const device = await createPatchDevice(engine.engine.devices, engine.context, effect)
        const place = target.host.inserts.indexOf(old)
        target.host.removeInsert(old)
        old.dispose()
        target.host.addInsert(device)
        reorder(target, target.host.inserts.length - 1, place)
      }
      const after = await describeChannel(host, resolved)
      if (written !== null && !findDevice(engine.arbiter.score, written.id)) fail(goneWhileMade(effect.deviceId))
      // The engine only logs a device it could not make. One written in the arrangement is asked for by its
      // id, since its place is another once an effect in front of it has come or gone; on a chain of the
      // graph's own, a place that does not hold it says so.
      if (written !== null ? !engine.deviceInGraph(written.id) : after.effects[args.index]?.deviceId !== effect.deviceId) {
        fail(
          id !== undefined
            ? `"${effect.deviceId}" could not be loaded here, so it makes no sound. It is written in the arrangement all the same: undo brings "${old.id}" back.`
            : `"${effect.deviceId}" could not be loaded here.`,
        )
      }
      return { replaced: old.id, ...after }
    },
  },
  {
    name: 'save_effect_preset',
    title: 'Save an effect preset',
    description:
      'Keeps an effect that is on a channel as a preset of the person\'s own: every knob where it stands now, under a name. It is the save cell among an effect\'s tools (an arrow into a tray). The preset is listed with the ones the effect came with: first in the effect\'s preset list under "Yours", in the Add effect picker and under the effect in the browser\'s Effects. It is kept in this browser, not in the piece: a piece that uses it carries the knob values, so it opens the same anywhere. A name the effect has for one of its own presets is refused, since those always load what they came with; the name of a preset saved before puts the new settings in its place. Set the knobs first with update_effect. get_device lists what is saved (savedPresets); add_effect, replace_effect and update_effect take the name as preset.',
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        name: string('What the preset is called, among the presets of that effect.', { minLength: 1, maxLength: EFFECT_PRESET_NAME_MAX }),
      },
      ['channel', 'index', 'name'],
    ),
    needsAudio: true,
    run: async (
      args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index: number; name: string },
      host,
    ) => {
      const engine = needEngine(host)
      const resolved = await resolveChannel(host, args)
      const device = effectAt(resolved.target, args.index)
      const descriptor = engine.engine.devices.get(device.id) ?? describeFactoryDevice(device.id)
      const fault = effectPresetNameFault(descriptor, args.name)
      if (fault !== null) fail(fault)
      const before = host.made.effectPreset(device.id, args.name)
      // Every knob as it stands, under the name it has already where only the case or the spaces differ.
      const captured = capturePreset(device, before?.name ?? effectPresetName(args.name), descriptor?.version ?? 1)
      host.made.saveEffectPreset({
        name: captured.name,
        deviceId: device.id,
        deviceVersion: captured.deviceVersion,
        params: captured.params,
      })
      await host.settle()
      const kept = host.made.effectPreset(device.id, args.name)!
      return {
        deviceId: device.id,
        name: kept.name,
        replaced: before !== undefined,
        params: Object.fromEntries(Object.entries(kept.params).map(([name, value]) => [name, round(value, 4)])),
        where: `The preset list of ${descriptor?.name ?? device.id}, under Yours; Browser, Effects, under ${descriptor?.name ?? device.id}`,
        ...(host.made.saved ? {} : { notKept: 'This browser is not keeping what is made: the preset lasts until the page is closed.' }),
      }
    },
  },
  {
    name: 'delete_effect_preset',
    title: 'Delete a saved effect preset',
    description:
      'Deletes a preset the person saved for an effect (save_effect_preset, or the save cell on the effect): the cross on its row in the effect\'s preset list and under the effect in the browser\'s Effects. It is gone for good; undo does not bring it back. An effect that is on it stays as it is set, and a piece that used it keeps its knob values. The presets an effect came with cannot be deleted.',
    area: 'devices',
    // Gone for good: an agent asks before it runs this, as for every other delete of the made library.
    consequential: true,
    input: object(
      {
        deviceId: string('The effect the preset is of (list_devices).'),
        name: string('The saved preset by name (get_device, savedPresets).'),
      },
      ['deviceId', 'name'],
    ),
    run: async (args: { deviceId: string; name: string }, host) => {
      const deviceId = currentDeviceId(args.deviceId)
      const kept = host.made.effectPreset(deviceId, args.name)
      if (!kept) {
        const names = host.made.effectPresets(deviceId).map((preset) => preset.name)
        const descriptor = describeDevice(host)(deviceId)
        fail(
          descriptor && hasPreset(descriptor, args.name)
            ? `"${args.name}" is one of the presets ${descriptor.name} came with, which cannot be deleted.`
            : names.length === 0
              ? `Nothing is saved for "${deviceId}".`
              : `No saved preset "${args.name}" for "${deviceId}". Saved: ${names.join(', ')}.`,
        )
      }
      host.made.removeEffectPreset(deviceId, kept.name)
      await host.settle()
      return { deleted: kept.name, deviceId, savedPresets: host.made.effectPresets(deviceId).map((preset) => preset.name) }
    },
  },
  {
    name: 'open_device_window',
    title: 'Open a plug-in\'s own window',
    description:
      'Opens (or with open false, closes) the window a hosted plug-in draws for itself: Edit on its panel, in the desktop app. It appears on the person\'s screen, outside the page, for them to use; you set the plug-in\'s parameters with update_effect or set_instrument_params. Without index it is the instrument\'s window. The app\'s own devices have no window of their own.',
    area: 'devices',
    input: object(
      {
        ...CHANNEL_ARGUMENTS,
        index: EFFECT_INDEX,
        open: boolean('Open the window (default) or close it.'),
      },
      ['channel'],
    ),
    needsAudio: true,
    run: async (
      args: { channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number; index?: number; open?: boolean },
      host,
    ) => {
      const engine = needEngine(host)
      let device: Device
      if (args.index === undefined) {
        if (args.channel !== 'instrument') fail('Give index: which effect of the chain (see get_channel).')
        device = engine.synth.device
      } else {
        device = effectAt((await resolveChannel(host, args)).target, args.index)
      }
      if (!isEditorDevice(device)) {
        fail(`"${device.id}" has no window of its own: its knobs are on its panel in the bottom bar. Only hosted plug-ins (desktop app) have one.`)
      }
      if (args.open === false) await device.closeEditor()
      else await device.openEditor()
      return { deviceId: device.id, window: args.open === false ? 'closed' : 'open' }
    },
  },
  {
    name: 'get_plugins',
    title: 'Read the plug-in host',
    description:
      'The desktop app\'s plug-in host as its Plug-ins list shows it: whether it runs, the VST3 and Audio Unit plug-ins it found (each is a device id for add_effect or set_instrument once audio runs), files it could load no plug-in from (couldNotLoad, each with "why" where the scan could tell: no program in the bundle, built for another processor, or what the system said), plug-ins a scan left out for crashing or never answering (leftOut), and the buffer. In a browser tab there is no host: plug-ins need the desktop app.',
    area: 'devices',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describePlugins(host),
  },
  {
    name: 'scan_plugins',
    title: 'Scan for plug-ins',
    description:
      'Looks through the standard plug-in folders for new plug-ins: the Plug-ins list\'s Scan. With fresh, forgets what was found before (failures and plug-ins left out included) and looks at every file again: Rescan all. With retry, gives the named entries of couldNotLoad or leftOut another go and otherwise only looks at what is new: Try again. A plug-in that crashes or never answers while it is scanned is left out and the scan goes on; it and a file no plug-in loads from are kept between launches and not opened again. A scan of many plug-ins takes minutes; this returns when it is done.',
    area: 'devices',
    input: object({
      fresh: boolean('Forget what was found and look at every file again.'),
      retry: list(
        'Names or files from couldNotLoad or leftOut (get_plugins) to give another go. Not with fresh, which tries everything.',
        { type: 'string' },
      ),
    }),
    run: async (args: { fresh?: boolean; retry?: string[] }, host) => {
      const plugins = host.plugins ?? fail(NO_PLUGIN_HOST)
      const { status, error, failed, crashed, names } = plugins.state
      if (status !== 'ready' && status !== 'scanning') {
        fail(`The plug-in host is not running${error ? `: ${error}` : '.'}`)
      }
      if (args.retry && args.retry.length > 0 && args.fresh !== true) {
        if (status === 'scanning') fail('A scan is running; try the plug-ins again when it is done.')
        const out = [...failed, ...crashed]
        const files = args.retry.map((asked) => {
          const wanted = asked.trim().toLowerCase()
          return (
            out.find((file) => file.toLowerCase() === wanted) ??
            out.find((file) => (names[file] ?? '').toLowerCase() === wanted) ??
            fail(`"${asked}" is not among the plug-ins that could not be loaded or were left out.`)
          )
        })
        await plugins.retry(files)
        await host.settle()
        return describePlugins(host)
      }
      await plugins.scan(args.fresh === true)
      await host.settle()
      return describePlugins(host)
    },
  },
  {
    name: 'stop_plugin_scan',
    title: 'Stop the plug-in scan',
    description:
      'Ends the plug-in scan that is running: the Plug-ins list\'s Stop. What the scan found stays, and the plug-in it was on is not counted as left out. No scan starts by itself after that, at a later launch either, until scan_plugins is called or the person presses Scan, which carries on from where this one stopped. Says stopped: false when no scan was running.',
    area: 'devices',
    input: object({}),
    run: async (_args, host) => {
      const plugins = host.plugins ?? fail(NO_PLUGIN_HOST)
      const stopped = plugins.state.status === 'scanning'
      await plugins.stop()
      await host.settle()
      return { stopped, ...describePlugins(host) }
    },
  },
  {
    name: 'set_plugin_buffer',
    title: 'Set the plug-in buffer',
    description:
      'How many frames the trip to the plug-in host and back may take: the Plug-ins list\'s Buffer. Larger is safer against dropouts and adds delay; "auto" follows the audio device. Applies to plug-ins added from now on.',
    area: 'devices',
    input: object(
      { buffer: { description: '"auto", or a frame count.', enum: [...PLUGIN_BUFFER_CHOICES] } },
      ['buffer'],
    ),
    run: async (args: { buffer: PluginBuffer }, host) => {
      const plugins = host.plugins ?? fail(NO_PLUGIN_HOST)
      plugins.setBuffer(args.buffer)
      await host.settle()
      return { buffer: plugins.state.buffer }
    },
  },
]
