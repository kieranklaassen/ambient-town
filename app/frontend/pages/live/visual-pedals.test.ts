// Pedals on the picture (`visual-pedals.ts`): which of the piece's effects can lie there, which lie there now, and
// how large a plate is drawn. The engine is a stand-in that has only what is read here: a chain for each channel,
// the id the piece knows each effect by, and what an effect is called.

import { describe, expect, it } from 'vitest'

import type { Device } from '@kieranklaassen/live-mix'
import { emptyVisualSet, layPedal, type VisualSet } from '@kieranklaassen/live-mix/visuals'

import type { EffectChannel, LiveEngine } from '@/audio/live-engine'

import { UPRIGHT_PLATE_PX } from './upright-plates'
import { laidPedals, pedalDevices, pedalLabel, pedalZoom, shareOfPicture } from './visual-pedals'

interface Chain {
  inserts: Device[]
  input?: AudioNode
  pinned?: number
}

const node = (name: string) => ({ name }) as unknown as AudioNode

/** An effect as far as a pedal reads it: what kind it is, and what comes out of it. */
function effect(kind: string): Device {
  return { id: kind, output: node(`${kind} out`) } as unknown as Device
}

/** An engine with these chains; `ids` is what the piece calls each effect, and one left out is not kept with it. */
function engineOf(chains: Partial<Record<Exclude<EffectChannel, 'sound'>, Chain>> & { sounds?: Record<number, Chain> }, ids: Map<Device, string>): LiveEngine {
  return {
    effectHost(channel: EffectChannel, sampleId: number | null = null) {
      const chain = channel === 'sound' ? chains.sounds?.[sampleId ?? NaN] : chains[channel]
      return chain ? { host: { inserts: chain.inserts, input: chain.input }, pinned: chain.pinned ?? 0 } : null
    },
    arbiter: { deviceIdFor: (device: Device) => ids.get(device) },
    engine: { devices: { get: (id: string) => (id.startsWith('stand-in') ? { name: `Stand-in ${id.slice(9)}` } : undefined) } },
  } as unknown as LiveEngine
}

const RAIN = { sampleId: 7, name: 'Rain' }
const SEA = { sampleId: 8, name: 'Sea' }

describe('the effects that can lie on the picture', () => {
  it('lists every channel in turn: the keys, each sound, the mic and the master', () => {
    const [keys, rain, sea, mic, master] = ['stand-in-a', 'stand-in-b', 'stand-in-c', 'stand-in-d', 'stand-in-e'].map(effect)
    const ids = new Map([
      [keys, 'k1'],
      [rain, 'r1'],
      [sea, 's1'],
      [mic, 'm1'],
      [master, 'x1'],
    ])
    const live = engineOf({ instrument: { inserts: [keys] }, sounds: { 7: { inserts: [rain] }, 8: { inserts: [sea] } }, input: { inserts: [mic] }, master: { inserts: [master] } }, ids)

    const found = pedalDevices(live, [RAIN, SEA])

    expect(found.map(({ id, channel, sampleId, index, name, where }) => ({ id, channel, sampleId, index, name, where }))).toEqual([
      { id: 'k1', channel: 'instrument', sampleId: null, index: 0, name: 'Stand-in a', where: 'Keys' },
      { id: 'r1', channel: 'sound', sampleId: 7, index: 0, name: 'Stand-in b', where: 'Rain' },
      { id: 's1', channel: 'sound', sampleId: 8, index: 0, name: 'Stand-in c', where: 'Sea' },
      { id: 'm1', channel: 'input', sampleId: null, index: 0, name: 'Stand-in d', where: 'Mic' },
      { id: 'x1', channel: 'master', sampleId: null, index: 0, name: 'Stand-in e', where: 'Master' },
    ])
    expect(found[0].device).toBe(keys)
  })

  it('counts an effect from the first the strip shows, past what the app pins before it', () => {
    const [pinned, first, second] = ['stand-in-p', 'stand-in-a', 'stand-in-b'].map(effect)
    const ids = new Map([
      [pinned, 'p'],
      [first, 'a'],
      [second, 'b'],
    ])
    const live = engineOf({ instrument: { inserts: [pinned, first, second], pinned: 1 } }, ids)

    expect(pedalDevices(live, []).map(({ id, index }) => [id, index])).toEqual([
      ['a', 0],
      ['b', 1],
    ])
  })

  it('feeds a display from what goes into the effect: the chain\'s input, or the effect before it', () => {
    const [first, second] = ['stand-in-a', 'stand-in-b'].map(effect)
    const input = node('in')
    const live = engineOf({ master: { inserts: [first, second], input } }, new Map([[first, 'a'], [second, 'b']]))

    const [one, two] = pedalDevices(live, [])

    expect(one.source).toBe(input)
    expect(two.source).toBe(first.output)
  })

  it('knows no source for the first effect of a chain that has no input of its own', () => {
    const only = effect('stand-in-a')
    const live = engineOf({ master: { inserts: [only] } }, new Map([[only, 'a']]))

    expect(pedalDevices(live, [])[0].source).toBeNull()
  })

  it('leaves out an effect the piece does not keep', () => {
    const [kept, loose] = ['stand-in-a', 'stand-in-b'].map(effect)
    const live = engineOf({ master: { inserts: [loose, kept] } }, new Map([[kept, 'a']]))

    // Its place in the chain is still the one the strip shows.
    expect(pedalDevices(live, []).map(({ id, index }) => [id, index])).toEqual([['a', 1]])
  })

  it('lists the effects of a channel that sounds share once, under the first of them', () => {
    const shared = effect('stand-in-a')
    const chain = { inserts: [shared] }
    const live = engineOf({ sounds: { 7: chain, 8: chain } }, new Map([[shared, 'a']]))

    expect(pedalDevices(live, [RAIN, SEA]).map(({ id, where }) => [id, where])).toEqual([['a', 'Rain']])
  })

  it('names an effect nothing has a name for by its kind', () => {
    const odd = effect('no-such-kind')
    const live = engineOf({ master: { inserts: [odd] } }, new Map([[odd, 'a']]))

    expect(pedalDevices(live, [])[0].name).toBe('no-such-kind')
  })

  it('has none for a sound that has no track', () => {
    expect(pedalDevices(engineOf({}, new Map()), [RAIN])).toEqual([])
  })
})

describe('the pedals that lie on the picture', () => {
  const [echo, hall] = ['stand-in-a', 'stand-in-b'].map(effect)
  const live = engineOf({ master: { inserts: [echo, hall] } }, new Map([[echo, 'a'], [hall, 'b']]))
  const effects = pedalDevices(live, [])
  const lay = (set: VisualSet, device: string) => layPedal(set, device).set

  it('pairs each pedal with its effect, in the order they are drawn', () => {
    const set = lay(lay(emptyVisualSet(), 'b'), 'a')

    expect(laidPedals(set, effects).map(({ pedal, effect: shown }) => [pedal.device, shown.device])).toEqual([
      ['b', hall],
      ['a', echo],
    ])
  })

  it('draws none for an effect that is not in the piece now, and keeps the others', () => {
    const set = lay(lay(emptyVisualSet(), 'gone'), 'a')

    expect(laidPedals(set, effects).map(({ pedal }) => pedal.device)).toEqual(['a'])
  })

  it('has none while nothing lies there', () => {
    expect(laidPedals(emptyVisualSet(), effects)).toEqual([])
  })
})

describe('how large a pedal is drawn', () => {
  it('is its share of the picture\'s height, whatever the picture\'s size', () => {
    expect(pedalZoom(0.5, UPRIGHT_PLATE_PX * 2)).toBe(1)
    expect(pedalZoom(0.5, UPRIGHT_PLATE_PX * 4)).toBe(2)
    expect(pedalZoom(0.42, 180)).toBe(Math.round(((0.42 * 180) / UPRIGHT_PLATE_PX) * 1000) / 1000)
  })

  it('is nothing for a picture that has no height yet', () => {
    expect(pedalZoom(0.5, 0)).toBe(0)
    expect(pedalZoom(0.5, Number.NaN)).toBe(0)
  })
})

describe('what a pedal is called', () => {
  it('is its effect and whose it is', () => {
    const only = effect('stand-in-a')
    const [found] = pedalDevices(engineOf({ master: { inserts: [only] } }, new Map([[only, 'a']])), [])

    expect(pedalLabel(found)).toBe('Stand-in a, Master')
  })

  it('reads a share of the picture as a percentage to one place', () => {
    expect(shareOfPicture(0.4237)).toBe(42.4)
    expect(shareOfPicture(1)).toBe(100)
  })
})
