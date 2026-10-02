// What the encoders turn. A channel of the device strip becomes a list of
// devices (the instrument, each effect, the channel's own level and pan),
// and a device a list of parameters with what a knob needs: where it stands,
// what it says, how to set it. Every write takes the path the page's own
// knob takes, so a turn on the Push moves the knob on screen and is saved
// and undone with the arrangement wherever the page's is.

import {
  findDevice,
  findStripHost,
  normalizeParam,
  denormalizeParam,
  type Device,
  type ParamSpec,
  type ParamTarget,
} from '@kieranklaassen/live-mix'
import { formatControlValue, formatParamValue, isChoiceParam } from '@kieranklaassen/live-mix/react'

import type { AgentHost } from '@/agent/host'
import { describeFactoryDevice } from '@/audio/factory'
import { STRIP_LEVEL_MAX, liveControl, type LiveControlId } from '@/audio/live-controls'
import { brushTrackName, type LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from '@/pages/live/device-strip'

export interface PushParam {
  /** Stable while the device stays on its channel: what a held encoder is remembered by. */
  key: string
  name: string
  /** Where the value stands in its range, 0 to 1. */
  unit(): number
  text(): string
  /** With `gesture`, every write of one touch is one undo step. */
  set(unit: number, gesture: string): void
  /** A parameter with a few named values steps through them instead. */
  steps?: number
  /** 0.5 for a parameter that rests in the middle (a pan). */
  from?: number
  /** A finger came onto the encoder, or left it. */
  touch?(): void
  release?(): void
}

export interface PushDeviceEntry {
  key: string
  title: string
  params: readonly PushParam[]
  /** An effect can be switched off without being removed. */
  power?: { on(): boolean; toggle(): void }
}

function words(name: string): string {
  const spaced = name.replace(/([a-z0-9])([A-Z])/g, '$1 $2').replace(/[_-]+/g, ' ')
  return spaced.charAt(0).toUpperCase() + spaced.slice(1)
}

function deviceTitle(engine: LiveEngine, deviceId: string): string {
  return (
    describeFactoryDevice(deviceId)?.name ?? engine.engine.devices.get(deviceId)?.name ?? words(deviceId)
  )
}

function deviceParam(engine: LiveEngine, device: Device, key: string, name: string, spec: ParamSpec): PushParam {
  // A device the arrangement holds is written through its document; another on the graph.
  const id = engine.arbiter.deviceIdFor(device)
  const target: ParamTarget | null = id === undefined ? null : { kind: 'device', device: id, param: name }
  const choice = isChoiceParam(spec)
  return {
    key: `${key}:${name}`,
    name: words(spec.name || name),
    unit: () => normalizeParam(spec, device.getParam(name)),
    text: () => formatParamValue(spec, device.getParam(name)),
    set: (unit, gesture) => {
      const raw = denormalizeParam(spec, unit)
      const value = choice ? Math.round(raw) : raw
      if (id === undefined) device.setParam(name, value)
      else engine.arbiter.apply({ type: 'device.setParam', device: id, param: name, value }, { gesture })
    },
    ...(choice ? { steps: Math.round(spec.max - spec.min) + 1 } : {}),
    ...(target
      ? {
          touch: () => void engine.arbiter.touch(target),
          release: () => {
            engine.arbiter.release(target)
            engine.arbiter.endGesture()
          },
        }
      : {}),
  }
}

function deviceEntry(engine: LiveEngine, device: Device, key: string, title: string, effect: boolean): PushDeviceEntry {
  const id = engine.arbiter.deviceIdFor(device)
  return {
    key,
    title,
    params: Object.entries(device.params).map(([name, spec]) => deviceParam(engine, device, key, name, spec)),
    ...(effect
      ? {
          power: {
            on: () =>
              !((id === undefined ? undefined : findDevice(engine.arbiter.score, id)?.device.bypass) ?? device.bypass),
            toggle: () => {
              const bypass =
                !((id === undefined ? undefined : findDevice(engine.arbiter.score, id)?.device.bypass) ??
                device.bypass)
              if (id === undefined) device.bypass = bypass
              else {
                engine.arbiter.apply({ type: 'device.bypass', device: id, bypass })
                engine.arbiter.endGesture()
              }
            },
          },
        }
      : {}),
  }
}

function decibels(gain: number): string {
  if (gain <= 0.0005) return '-inf dB'
  const db = 20 * Math.log10(gain)
  return `${db >= 0 ? '+' : ''}${db.toFixed(1)} dB`
}

const CONTROL_TEXT: Partial<Record<LiveControlId, (value: number) => string>> = {
  'reverb.mix': (value) => `${Math.round(value * 100)} %`,
  'reverb.predelayMs': (value) => formatControlValue(value, 'ms'),
  'input.monitor': (value) => (value >= 0.5 ? 'On' : 'Off'),
}

/** One of the page's fixed knobs and faders (the plate, the master, a channel's level). */
export function controlParam(page: AgentHost, id: LiveControlId, name?: string): PushParam {
  const spec = liveControl(id)
  const value = () => page.state().controls[id]
  const kind = id.slice(id.indexOf('.') + 1)
  const text =
    CONTROL_TEXT[id] ??
    (kind === 'level' || kind === 'gain'
      ? decibels
      : kind === 'pan'
        ? (pan: number) => formatControlValue(pan, 'pan')
        : (other: number) => other.toFixed(2))
  return {
    key: `control:${id}`,
    name: name ?? spec.label,
    unit: () => (value() - spec.min) / (spec.max - spec.min),
    text: () => text(value()),
    set: (unit) => page.setControl(id, spec.min + Math.max(0, Math.min(1, unit)) * (spec.max - spec.min)),
    ...(id === 'input.monitor' ? { steps: 2 } : {}),
    ...(kind === 'pan' ? { from: 0.5 } : {}),
  }
}

/** As far as the mixer's own faders go. */
const LEVEL_MAX = STRIP_LEVEL_MAX

/** The level or pan of one painted sound: its row in the mixer. */
export function soundParam(engine: LiveEngine, sampleId: number, param: 'level' | 'pan'): PushParam {
  const owner = brushTrackName(sampleId)
  const target: ParamTarget = { kind: 'strip', owner, param }
  const strip = () => findStripHost(engine.arbiter.score, owner)?.strip
  const value = () => strip()?.[param] ?? (param === 'level' ? 1 : 0)
  return {
    key: `sound:${sampleId}:${param}`,
    name: param === 'level' ? 'Level' : 'Pan',
    unit: () => (param === 'level' ? value() / LEVEL_MAX : (value() + 1) / 2),
    text: () => (param === 'level' ? decibels(value()) : formatControlValue(value(), 'pan')),
    set: (unit, gesture) => {
      if (!strip()) return
      const clamped = Math.max(0, Math.min(1, unit))
      engine.arbiter.apply(
        { type: 'strip.set', owner, param, value: param === 'level' ? clamped * LEVEL_MAX : clamped * 2 - 1 },
        { gesture },
      )
    },
    ...(param === 'pan' ? { from: 0.5 } : {}),
    touch: () => void engine.arbiter.touch(target),
    release: () => {
      engine.arbiter.release(target)
      engine.arbiter.endGesture()
    },
  }
}

/** Mute or solo of one painted sound, as the mixer row's buttons. */
export function toggleSound(engine: LiveEngine, sampleId: number, what: 'mute' | 'solo'): void {
  const owner = brushTrackName(sampleId)
  const strip = findStripHost(engine.arbiter.score, owner)?.strip
  if (!strip) return
  engine.arbiter.apply(
    what === 'mute'
      ? { type: 'strip.mute', owner, mute: !strip.mute }
      : { type: 'strip.solo', owner, solo: !strip.solo },
  )
  engine.arbiter.endGesture()
}

/** The mixer row of one painted sound as the arrangement has it. */
export function soundMix(engine: LiveEngine, sampleId: number): { mute: boolean; solo: boolean } {
  const strip = findStripHost(engine.arbiter.score, brushTrackName(sampleId))?.strip
  return { mute: strip?.mute ?? false, solo: strip?.solo ?? false }
}

/**
 * The devices of a channel in signal order, as the strip shows them left to
 * right. Empty until audio has started.
 */
export function channelDevices(page: AgentHost, channel: DeviceChannel): PushDeviceEntry[] {
  const engine = page.engine()
  if (!engine) return []
  const sound = channel === 'sound' ? page.state().activeSound : null
  const target = engine.effectHost(channel, sound?.sampleId ?? null)
  const effects = (target ? target.host.inserts.slice(target.pinned) : []).map((device, index) =>
    // The place in the chain keeps two of one effect apart.
    deviceEntry(engine, device, `${channel}:${sound?.sampleId ?? ''}:${index}:${device.id}`, deviceTitle(engine, device.id), true),
  )
  switch (channel) {
    case 'instrument':
      return [
        deviceEntry(
          engine,
          engine.synth.device,
          `instrument:${engine.instrumentId}`,
          deviceTitle(engine, engine.instrumentId),
          false,
        ),
        ...effects,
        {
          key: 'instrument:out',
          title: 'Out',
          params: [controlParam(page, 'synth.level'), controlParam(page, 'synth.pan')],
        },
      ]
    case 'sound':
      if (!sound || !target) return []
      return [
        ...effects,
        {
          key: `sound:${sound.sampleId}:out`,
          title: 'Out',
          params: [
            soundParam(engine, sound.sampleId, 'level'),
            soundParam(engine, sound.sampleId, 'pan'),
            controlParam(page, 'clips.level', 'All level'),
            controlParam(page, 'clips.pan', 'All pan'),
          ],
        },
      ]
    case 'input':
      return [
        {
          key: 'input:in',
          title: 'Mic',
          params: [
            controlParam(page, 'input.level'),
            controlParam(page, 'input.pan'),
            controlParam(page, 'input.monitor'),
          ],
        },
        ...effects,
      ]
    case 'master':
      return [
        { key: 'master:gain', title: 'Master', params: [controlParam(page, 'master.gain')] },
        {
          key: 'master:reverb',
          title: 'Reverb',
          params: [
            controlParam(page, 'reverb.mix'),
            controlParam(page, 'reverb.decay'),
            controlParam(page, 'reverb.damping'),
            controlParam(page, 'reverb.predelayMs'),
          ],
        },
        ...effects,
      ]
  }
}
