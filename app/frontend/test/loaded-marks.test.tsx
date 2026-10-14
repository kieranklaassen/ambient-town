// @vitest-environment jsdom
//
// Which chain and which preset the lists mark as loaded, against the real
// engine: the hook's own tests (factory-browser.test.tsx) stand an engine in,
// and what the mark has to follow is what the real one does with a load. On
// the Master it leaves the piece's plate in front of the chain and its
// limiter after it; a second chain of
// the same effects gets devices of its own; an undo brings back the devices
// that were there.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Patch } from '@kieranklaassen/live-mix'

import { createAudioTestHost, standIn } from '@/agent/testing-engine'
import { MASTER_LIMITER, MASTER_REVERB, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { CHAINS, PRESETS } from '@/audio/factory'
import type { LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from '@/pages/live/device-strip'
import { useFactory } from '@/pages/live/use-factory'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

const engines: LiveEngine[] = []

afterEach(async () => {
  cleanup()
  for (const engine of engines.splice(0)) await engine.close()
})

const kinds = (patch: Patch) => patch.effects.map((effect) => effect.deviceId)

/** The hook on an engine that plays a new piece, with every device of `patches` stood in. */
async function setup(channel: DeviceChannel, ...patches: Patch[]) {
  const { engine, context } = await createAudioTestHost()
  engines.push(engine)
  const devices = new Set(patches.flatMap((patch) => [...(patch.instrument ? [patch.instrument.deviceId] : []), ...kinds(patch)]))
  for (const deviceId of devices) standIn(engine, context, deviceId)
  const engineRef = { current: engine }
  const hook = renderHook(() =>
    useFactory({
      engineRef,
      started: true,
      channel,
      onChannelChange: () => {},
      sound: null,
      onSoundNeeded: () => {},
      brushSampleId: null,
      instrumentBusy: false,
      onInstrumentLoading: () => () => {},
      onPresetLoaded: () => {},
      onPreviewStart: () => {},
    }),
  )
  const step = (go: 'undo' | 'redo') =>
    act(async () => {
      engine.arbiter[go]()
      await engine.whenRendered()
    })
  return { engine, hook, step }
}

describe('the loaded marks against the real engine', () => {
  it('marks a chain on the Master, where the plate of the piece stays in front of it and the limiter after it', async () => {
    const chain = CHAINS.find((entry) => !kinds(entry).includes(MASTER_LIMITER))!
    const { engine, hook } = await setup('master', chain)
    await act(() => hook.result.current.loadChain(chain))
    // The plate is the piece's own reverb, as it was while the engine kept it: a chain is what comes behind it.
    expect(engine.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, ...kinds(chain), MASTER_LIMITER])
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id })
    await act(() => hook.result.current.loadChain(chain, { channel: 'instrument', sound: null }))
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id, instrument: chain.id })
  })

  it('marks a chain on a Master whose plate was taken off: the chain is first there', async () => {
    const chain = CHAINS.find((entry) => !kinds(entry).includes(MASTER_LIMITER))!
    const { engine, hook } = await setup('master', chain)
    await act(async () => {
      engine.arbiter.apply({ type: 'device.remove', id: MASTER_REVERB })
      await engine.whenRendered()
    })
    await act(() => hook.result.current.loadChain(chain))
    expect(engine.effectIds('master')).toEqual([...kinds(chain), MASTER_LIMITER])
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id })
  })

  it('unmarks a chain whose load was undone, though the chain under it is made of the same effects', async () => {
    const first = CHAINS.find((one) => CHAINS.some((other) => other !== one && kinds(other).join() === kinds(one).join()))!
    const second = CHAINS.find((other) => other !== first && kinds(other).join() === kinds(first).join())!
    const { engine, hook, step } = await setup('input', first, second)
    await act(() => hook.result.current.loadChain(first))
    expect(hook.result.current.chainsOn).toEqual({ input: first.id })
    await act(() => hook.result.current.loadChain(second))
    expect(hook.result.current.chainsOn).toEqual({ input: second.id })

    await step('undo')
    // The first chain's devices are back: the same effects, and the second is loaded nowhere.
    expect(engine.effectIds('input')).toEqual(kinds(first))
    expect(hook.result.current.chainsOn).toEqual({})
    await step('redo')
    expect(hook.result.current.chainsOn).toEqual({ input: second.id })
    // Both loads undone: nothing is on the channel, and nothing is marked.
    await step('undo')
    await step('undo')
    expect(engine.effectIds('input')).toEqual([])
    expect(hook.result.current.chainsOn).toEqual({})
  })

  it('unmarks a preset whose load was undone, though the preset under it is of the same instrument and effects', async () => {
    const shape = (patch: Patch) => [patch.instrument!.deviceId, ...kinds(patch)].join()
    const first = PRESETS.find(
      (one) => one.effects.length > 0 && PRESETS.some((other) => other !== one && shape(other) === shape(one)),
    )!
    const second = PRESETS.find((other) => other !== first && shape(other) === shape(first))!
    const { hook, step } = await setup('instrument', first, second)
    await act(() => hook.result.current.loadPreset(first))
    expect(hook.result.current.presetId).toBe(first.id)
    await act(() => hook.result.current.loadPreset(second))
    expect(hook.result.current.presetId).toBe(second.id)

    await step('undo')
    expect(hook.result.current.presetId).toBeNull()
    await step('redo')
    expect(hook.result.current.presetId).toBe(second.id)
  })
})
