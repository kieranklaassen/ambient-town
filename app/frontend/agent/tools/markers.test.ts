import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { MARKER_MAX } from '@/pages/live/markers'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

// Going to a marker only asks that audio has started; the test host keeps the playhead.
const engine = {} as unknown as LiveEngine

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/** A host with markers at these places, set one by one. */
async function marked(...places: number[]): Promise<TestHost> {
  const host = createTestHost({ engine })
  for (const positionSec of places) await call(host, 'set_marker', { positionSec })
  return host
}

const places = (result: Row): number[] => result.markers.map((marker: Row) => marker.positionSec)

describe('set_marker', () => {
  it('sets a marker where the playhead is, and selects it', async () => {
    const host = createTestHost()
    host.page.playheadSec = 7.98
    const result = await call(host, 'set_marker')
    expect(result).toEqual({ marker: 1, markers: [{ marker: 1, positionSec: 7.98, selected: true }] })
    expect(host.page.selectedMarkerId).toBe(host.arrangement.snapshot.markers[0].id)
  })

  it('sets it on the grid while the timeline plays', async () => {
    const host = createTestHost({ engine })
    host.page.playheadSec = 7.98
    host.page.transport = 'playing'
    expect(places(await call(host, 'set_marker'))).toEqual([8])
  })

  it('numbers the markers from the left wherever they were set from', async () => {
    const host = await marked(20, 4)
    const result = await call(host, 'set_marker', { positionSec: 12, name: 'Bridge' })
    expect(result.marker).toBe(2)
    expect(result.markers).toEqual([
      { marker: 1, positionSec: 4 },
      { marker: 2, positionSec: 12, name: 'Bridge', selected: true },
      { marker: 3, positionSec: 20 },
    ])
  })

  it('keeps the marker a place already has', async () => {
    const host = await marked(4)
    const again = await call(host, 'set_marker', { positionSec: 4 })
    expect(again.markers).toHaveLength(1)
    expect(host.arrangement.snapshot.canUndo).toBe(true)
    host.arrangement.undo()
    expect(host.arrangement.snapshot.markers).toEqual([])
  })

  it('moves and names a marker by its number, as one undo step', async () => {
    const host = await marked(4, 12)
    const result = await call(host, 'set_marker', { marker: 1, positionSec: 16, name: 'Late' })
    expect(result.marker).toBe(2)
    expect(result.markers).toEqual([
      { marker: 1, positionSec: 12 },
      { marker: 2, positionSec: 16, name: 'Late', selected: true },
    ])
    host.arrangement.undo()
    expect(host.arrangement.snapshot.markers.map((marker) => [marker.sec, marker.name])).toEqual([
      [4, ''],
      [12, ''],
    ])
  })

  it('says what is missing', async () => {
    const host = await marked(4)
    expect(await refusal(host, 'set_marker', { marker: 1 })).toMatch(/positionSec to move/)
    expect(await refusal(host, 'set_marker', { marker: 3, positionSec: 2 })).toMatch(/no marker 3.*one marker/)
    expect(await refusal(createTestHost(), 'set_marker', { marker: 1, name: 'x' })).toMatch(/no markers yet/)
  })

  it('refuses one more than the timeline holds', async () => {
    const host = createTestHost()
    host.arrangement.setMarkers(
      Array.from({ length: MARKER_MAX }, (_, index) => ({ id: `m${index}`, sec: index * 0.25, name: '' })),
      'Set markers',
    )
    expect(await refusal(host, 'set_marker', { positionSec: 30 })).toMatch(/remove one first/)
  })
})

describe('remove_marker', () => {
  it('removes one, and the ones after it count one lower', async () => {
    const host = await marked(4, 12, 20)
    const result = await call(host, 'remove_marker', { marker: 2 })
    expect(result.markers).toEqual([
      { marker: 1, positionSec: 4 },
      { marker: 2, positionSec: 20 },
    ])
    expect(host.page.selectedMarkerId).toBeNull()
    host.arrangement.undo()
    expect(host.arrangement.snapshot.markers).toHaveLength(3)
  })

  it('removes them all at once', async () => {
    const host = await marked(4, 12, 20)
    expect((await call(host, 'remove_marker', { all: true })).markers).toEqual([])
    host.arrangement.undo()
    expect(host.arrangement.snapshot.markers).toHaveLength(3)
  })

  it('asks which', async () => {
    const host = await marked(4)
    expect(await refusal(host, 'remove_marker')).toMatch(/which marker/)
    expect(await refusal(host, 'remove_marker', { marker: 1, all: true })).toMatch(/not both/)
    expect(await refusal(host, 'remove_marker', { marker: 2 })).toMatch(/no marker 2/)
  })
})

describe('go_to_marker', () => {
  it('puts the playhead on a marker by its number', async () => {
    const host = await marked(4, 12, 20)
    const result = await call(host, 'go_to_marker', { marker: 2 })
    expect(result).toMatchObject({ went: 'marker 2', transport: 'stopped', positionSec: 12 })
    expect(host.page.playheadSec).toBe(12)
  })

  it('steps to the next marker and the one before', async () => {
    const host = await marked(4, 12, 20)
    host.page.playheadSec = 5
    expect((await call(host, 'go_to_marker', { step: 'next' })).positionSec).toBe(12)
    expect((await call(host, 'go_to_marker', { step: 'next' })).positionSec).toBe(20)
    const stays = await call(host, 'go_to_marker', { step: 'next' })
    expect(stays).toMatchObject({ went: 'nowhere: there is no marker after the playhead', positionSec: 20 })
    expect((await call(host, 'go_to_marker', { step: 'previous' })).positionSec).toBe(12)
    expect((await call(host, 'go_to_marker', { step: 'previous' })).positionSec).toBe(4)
    const start = await call(host, 'go_to_marker', { step: 'previous' })
    expect(start).toMatchObject({ went: 'the start: there is no marker before the playhead', positionSec: 0 })
  })

  it('plays from the marker when asked', async () => {
    const host = await marked(4, 12)
    await call(host, 'set_marker', { marker: 2, name: 'Bridge' })
    const result = await call(host, 'go_to_marker', { marker: 2, play: true })
    expect(result).toMatchObject({ went: 'marker 2 (Bridge)', transport: 'playing', positionSec: 12 })
  })

  it('needs audio, a marker that is there, and one way of naming it', async () => {
    const quiet = createTestHost()
    await call(quiet, 'set_marker', { positionSec: 4 })
    expect(await refusal(quiet, 'go_to_marker', { marker: 1 })).toBe(AUDIO_OFF)
    const host = await marked(4)
    expect(await refusal(host, 'go_to_marker')).toMatch(/one of the two/)
    expect(await refusal(host, 'go_to_marker', { marker: 1, step: 'next' })).toMatch(/one of the two/)
    expect(await refusal(host, 'go_to_marker', { marker: 5 })).toMatch(/no marker 5/)
  })
})

describe('get_state', () => {
  it('lists the markers with the transport', async () => {
    const host = createTestHost()
    for (const positionSec of [4, 12]) await call(host, 'set_marker', { positionSec })
    const state = await call(host, 'get_state')
    expect(state.transport.markers).toEqual([
      { marker: 1, positionSec: 4 },
      { marker: 2, positionSec: 12, selected: true },
    ])
  })
})
