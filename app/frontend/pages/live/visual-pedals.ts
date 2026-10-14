// Pedals on the picture: which of the piece's effects can lie there, and which lie there now.
//
// A pedal is one of the piece's effects drawn over the picture as its own plate, the way gear lies on a table that
// is filmed from above. The piece keeps which effect lies where (`VisualSet.pedals`, live-mix's `./visuals`): the
// effect by the id the piece knows it by, its middle as a share of the picture, its height as a share of the
// picture's, and how far it is turned. Here the effects that are in the graph now are found and named, and each
// pedal is paired with its effect; `visual-pedal-layer.tsx` draws them.

import type { Device } from '@kieranklaassen/live-mix'
import type { VisualPedal, VisualSet } from '@kieranklaassen/live-mix/visuals'

import { describeFactoryDevice } from '@/audio/factory'
import type { EffectChannel, LiveEngine } from '@/audio/live-engine'

import { UPRIGHT_PLATE_PX } from './upright-plates'

/** One of the piece's effects as far as laying it on the picture goes. */
export interface PedalDevice {
  /** The id the piece knows the effect by: what a pedal keeps. */
  id: string
  /** The effect in the graph: what its plate reads. Made anew when the graph is, so it is found again each time. */
  device: Device
  channel: EffectChannel
  /** For the Strokes channel, the sound whose strokes the effect is on; null for the others. */
  sampleId: number | null
  /** Its place among its channel's effects, from 0: how the agent names it. */
  index: number
  /** What feeds it, for a display that shows what goes in; null where that is not known. */
  source: AudioNode | null
  /** What it is called: the effect's own name. */
  name: string
  /** Whose it is: the channel's name, or the sound's. */
  where: string
}

/** What each channel is called where a pedal says whose it is. */
const CHANNEL_NAMES: Record<Exclude<EffectChannel, 'sound'>, string> = {
  instrument: 'Keys',
  input: 'Mic',
  master: 'Master',
}

/** A sound of the piece as far as its effects go. */
export interface PedalSound {
  sampleId: number
  name: string
}

/**
 * Every effect of the piece that is in the graph now, in the order the channels are listed: the instrument's, each
 * sound's, the live input's and the master's. Sounds that were merged into one channel share its effects, which
 * are listed once, under the first of them.
 */
export function pedalDevices(live: LiveEngine, sounds: readonly PedalSound[]): PedalDevice[] {
  const found: PedalDevice[] = []
  const seen = new Set<string>()
  const add = (channel: EffectChannel, sampleId: number | null, where: string) => {
    const target = live.effectHost(channel, sampleId)
    if (!target) return
    const all = target.host.inserts
    for (let place = target.pinned; place < all.length; place++) {
      const device = all[place]
      const id = live.arbiter.deviceIdFor(device)
      if (id === undefined || seen.has(id)) continue
      seen.add(id)
      const before = place === 0 ? (target.host as { input?: AudioNode }).input : all[place - 1].output
      found.push({
        id,
        device,
        channel,
        sampleId,
        index: place - target.pinned,
        source: before ?? null,
        name: describeFactoryDevice(device.id)?.name ?? live.engine.devices.get(device.id)?.name ?? device.id,
        where,
      })
    }
  }
  add('instrument', null, CHANNEL_NAMES.instrument)
  for (const sound of sounds) add('sound', sound.sampleId, sound.name)
  add('input', null, CHANNEL_NAMES.input)
  add('master', null, CHANNEL_NAMES.master)
  return found
}

/** A pedal with the effect it shows. */
export interface LaidPedal {
  pedal: VisualPedal
  effect: PedalDevice
}

/**
 * The pedals that lie on the picture now, in the order they are drawn. One whose effect is not in the graph (taken
 * out, or its channel merged or split since, which gives its effects other ids) is not drawn; it comes back with an
 * undo that brings its effect back. No new effect is given the id it names (`takenDeviceIds`), so it shows no other.
 */
export function laidPedals(set: VisualSet, devices: readonly PedalDevice[]): LaidPedal[] {
  if (set.pedals.length === 0) return []
  const byId = new Map(devices.map((effect) => [effect.id, effect]))
  return set.pedals.flatMap((pedal) => {
    const effect = byId.get(pedal.device)
    return effect ? [{ pedal, effect }] : []
  })
}

/**
 * How many times its own size a pedal's plate is drawn on a picture so many px high: its height is the share of
 * the picture's the pedal says, whatever the picture's size, so the table looks the same in the tab, filling the
 * window and on a second screen.
 */
export function pedalZoom(size: number, pictureHeight: number): number {
  const zoom = (size * pictureHeight) / UPRIGHT_PLATE_PX
  return Number.isFinite(zoom) && zoom > 0 ? Math.round(zoom * 1000) / 1000 : 0
}

/** What a pedal is called where it is named: the effect, and whose it is. */
export function pedalLabel(effect: PedalDevice): string {
  return `${effect.name}, ${effect.where}`
}

/** A percentage of the picture to one place, for a knob. */
export const shareOfPicture = (share: number): number => Math.round(share * 1000) / 10
