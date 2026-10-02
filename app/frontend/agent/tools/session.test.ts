import { afterEach, describe, expect, it, vi } from 'vitest'

import { CHAINS, PRESETS } from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { SNAP_SEC } from '@/pages/live/timeline-model'

import { agentGuide } from '../guide'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { START_AUDIO_TIMEOUT_MS } from './session'
import { AUDIO_HELD, AUDIO_OFF } from './shared'

// Enough of an engine for start_audio, which reads only its sample rate.
const engine = { context: { sampleRate: 44_100 } } as unknown as LiveEngine

const STATIC_BUILD = /^This is the static build/

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Record<string, any>
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

afterEach(() => {
  vi.useRealTimers()
})

describe('get_state', () => {
  it('describes a fresh session: no audio yet, a stopped transport, an empty timeline', async () => {
    const state = await call(createTestHost(), 'get_state')
    expect(state.audio).toBe('starting')
    expect(state.transport).toEqual({
      state: 'stopped',
      positionSec: 0,
      placedSec: 0,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
      snapSec: SNAP_SEC,
      follow: 'on',
      zoom: 1,
    })
    expect(state.timeline).toEqual({
      strokes: 0,
      proposals: 0,
      fieldRows: 24,
      depth: 1,
      sounds: [],
      canUndo: false,
      canRedo: false,
      save: 'saved',
    })
    expect(state.painting).toEqual({ tool: 'select', brush: null, brushRows: 2, selectedStrokeId: null })
    expect(state.devices.effects).toBeNull()
    expect(state.devices.instrument).toMatchObject({ deviceId: 'sine', loading: null, error: null })
    expect(state.made).toEqual({ sounds: 0, presets: 0, chains: 0 })
    expect(state.view).toEqual({
      theme: 'graphite',
      browser: { mode: 'samples', tab: 'factory' },
      previewMode: true,
      stripView: 'chain',
      agentPane: 'docked',
      agentCols: 19,
      agentOpen: false,
      shortcutsOpen: false,
      browserCols: 12,
      deviceRows: 7,
    })
  })

  it('counts what is on the timeline, sound by sound', async () => {
    const host = createTestHost()
    const [drone, other] = FACTORY_SAMPLES
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: drone.id, startSec: 0 },
        { soundId: drone.id, startSec: 16 },
        { soundId: other.id, startSec: 4 },
      ],
    })
    const { timeline } = await call(host, 'get_state')
    expect(timeline.strokes).toBe(3)
    expect(timeline.sounds).toEqual([
      { soundId: drone.id, name: drone.name, strokes: 2 },
      { soundId: other.id, name: other.name, strokes: 1 },
    ])
    expect(timeline.canUndo).toBe(true)
    expect(timeline.canRedo).toBe(false)
  })

  it('follows the transport, the playhead and the loop switch', async () => {
    const host = createTestHost()
    host.page.transport = 'playing'
    host.page.playheadSec = 7.126
    host.arrangement.setLoopEnabled(false)
    const { transport } = await call(host, 'get_state')
    expect(transport).toMatchObject({ state: 'playing', positionSec: 7.13, loop: false })
  })

  it('shows the tool, the brush and the selection the person has', async () => {
    const host = createTestHost()
    const [sound] = FACTORY_SAMPLES
    await call(host, 'set_brush', { soundId: sound.id, rows: 3 })
    host.page.selectedId = 'region-1'
    const { painting } = await call(host, 'get_state')
    expect(painting).toEqual({
      tool: 'paint',
      brush: { soundId: sound.id, name: sound.name },
      brushRows: 3,
      selectedStrokeId: 'region-1',
    })
  })

  it('hints that audio has not started while there is no engine', async () => {
    const { hints, audio } = await call(createTestHost({ server: true }), 'get_state')
    expect(audio).toBe('starting')
    expect(hints).toEqual([AUDIO_OFF])
  })

  it('hints at the static build when there is no server', async () => {
    const withServer = await call(createTestHost({ server: true }), 'get_state')
    expect(withServer.server).toBe(true)
    expect(withServer.hints.some((hint: string) => STATIC_BUILD.test(hint))).toBe(false)

    const without = await call(createTestHost({ server: false }), 'get_state')
    expect(without.server).toBe(false)
    expect(without.hints.filter((hint: string) => STATIC_BUILD.test(hint))).toHaveLength(1)
  })

  it('says why audio failed', async () => {
    const host = createTestHost({ server: true })
    host.page.audio = { started: false, status: 'failed', error: 'The device is in use.' }
    const { audio, hints } = await call(host, 'get_state')
    expect(audio).toBe('failed')
    expect(hints).toEqual([AUDIO_OFF, 'Audio: The device is in use.'])
  })

  it('says the browser is holding sound back when audio is held', async () => {
    const host = createTestHost({ server: true })
    host.page.audio = { started: false, status: 'held', error: null }
    const { audio, hints } = await call(host, 'get_state')
    expect(audio).toBe('held')
    expect(hints).toContain(AUDIO_HELD)
  })

  it('says so when what was made could not be stored', async () => {
    const host = createTestHost({ server: true })
    host.made.saved = false
    const { hints } = await call(host, 'get_state')
    expect(hints.some((hint: string) => hint.includes('lasts for this visit only'))).toBe(true)
  })

  it('changes nothing', async () => {
    const host = createTestHost()
    const before = JSON.stringify(host.page)
    await call(host, 'get_state')
    expect(JSON.stringify(host.page)).toBe(before)
    expect(host.log).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })
})

describe('get_guide', () => {
  it('hands over the guide', async () => {
    expect(await call(createTestHost(), 'get_guide')).toEqual({ guide: agentGuide() })
  })
})

describe('start_audio', () => {
  it('answers with the engine that is there', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'start_audio')).toEqual({ audio: 'live', sampleRate: 44_100 })
    expect(host.log).toEqual([])
  })

  it('says sound is held until the person uses the page', async () => {
    const host = createTestHost({ engine })
    host.page.audio = { started: true, status: 'held', error: null }
    expect(await call(host, 'start_audio')).toEqual({ audio: 'held', sampleRate: 44_100, note: AUDIO_HELD })
  })

  it('tries again after a start that failed, and fails with the reason when that fails too', async () => {
    const host = createTestHost()
    host.page.audio = { started: false, status: 'failed', error: 'An earlier reason.' }
    const error = await refusal(host, 'start_audio')
    expect(host.log).toEqual(['start audio'])
    expect(error).toBe('Audio did not start: No audio here.')
  })

  it('says no reason was given when a failed start has none', async () => {
    const host = createTestHost()
    host.page.audio = { started: false, status: 'failed', error: null }
    host.startAudio = async () => {}
    expect(await refusal(host, 'start_audio')).toBe('Audio did not start: no reason was given')
  })

  it('reports live audio when the second try works', async () => {
    const host = createTestHost()
    host.page.audio = { started: false, status: 'failed', error: 'An earlier reason.' }
    host.startAudio = async () => host.attach(engine)
    expect(await call(host, 'start_audio')).toEqual({ audio: 'live', sampleRate: 44_100 })
  })

  it('waits for an engine that is still being built', async () => {
    vi.useFakeTimers()
    const host = createTestHost()
    const outcome = runTool(host, 'start_audio', {}, 'script')
    await vi.advanceTimersByTimeAsync(1_000)
    host.attach(engine)
    await vi.advanceTimersByTimeAsync(1_000)
    expect(await outcome).toEqual({ ok: true, result: { audio: 'live', sampleRate: 44_100 } })
    // It only waited: starting again is for a start that failed.
    expect(host.log).toEqual([])
  })

  it('stops waiting when the start fails meanwhile', async () => {
    vi.useFakeTimers()
    const host = createTestHost()
    const outcome = runTool(host, 'start_audio', {}, 'script')
    await vi.advanceTimersByTimeAsync(500)
    host.page.audio = { started: false, status: 'failed', error: 'No output device.' }
    await vi.advanceTimersByTimeAsync(500)
    expect(await outcome).toEqual({ ok: false, error: 'Audio did not start: No output device.' })
  })

  it('gives up after its timeout and says to try again', async () => {
    vi.useFakeTimers()
    const host = createTestHost()
    let settled = false
    const outcome = runTool(host, 'start_audio', {}, 'script').then((value) => {
      settled = true
      return value
    })
    await vi.advanceTimersByTimeAsync(START_AUDIO_TIMEOUT_MS - 1_000)
    expect(settled).toBe(false)
    await vi.advanceTimersByTimeAsync(2_000)
    expect(await outcome).toEqual({
      ok: false,
      error: 'The audio engine is still starting. Try again in a moment.',
    })
  })
})

describe('set_theme', () => {
  it('switches to each colour scheme', async () => {
    const host = createTestHost()
    for (const theme of ['paper', 'water', 'graphite']) {
      expect(await call(host, 'set_theme', { theme })).toEqual({ theme })
      expect(host.page.scheme).toBe(theme)
    }
  })

  it('refuses a scheme the app does not have', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_theme', { theme: 'neon' })).toContain('theme')
    expect(host.page.scheme).toBe('graphite')
  })
})

describe('set_layout', () => {
  it('shows another list in the browser and keeps the tab', async () => {
    const host = createTestHost()
    const view = await call(host, 'set_layout', { browserMode: 'presets' })
    expect(view.browser).toEqual({ mode: 'presets', tab: 'factory' })
    expect(host.page.browser).toEqual({ mode: 'presets', tab: 'factory' })
  })

  it('shows a samples tab, back on the samples list if another was showing', async () => {
    const host = createTestHost()
    await call(host, 'set_layout', { browserMode: 'chains' })
    const view = await call(host, 'set_layout', { browserTab: 'made' })
    expect(view.browser).toEqual({ mode: 'samples', tab: 'made' })
  })

  it('takes a tab to mean the samples list even when another list is named with it', async () => {
    const host = createTestHost()
    const view = await call(host, 'set_layout', { browserMode: 'presets', browserTab: 'library' })
    expect(view.browser).toEqual({ mode: 'samples', tab: 'library' })
  })

  it('sizes one pane and leaves the other as it was', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_layout', { browserCols: 20 })).toMatchObject({ browserCols: 20, deviceRows: 7 })
    expect(await call(host, 'set_layout', { deviceRows: 10 })).toMatchObject({ browserCols: 20, deviceRows: 10 })
    expect(host.page.panes).toEqual({ browserCols: 20, deviceRows: 10 })
  })

  it('sizes both panes at once, to the ends of their ranges', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_layout', { browserCols: 6, deviceRows: 40 })).toMatchObject({
      browserCols: 6,
      deviceRows: 40,
    })
    expect(await call(host, 'set_layout', { browserCols: 60, deviceRows: 2 })).toMatchObject({
      browserCols: 60,
      deviceRows: 2,
    })
  })

  it('refuses a pane size out of range or between cells', async () => {
    const host = createTestHost()
    for (const args of [
      { browserCols: 5 },
      { browserCols: 61 },
      { deviceRows: 1 },
      { deviceRows: 41 },
      { browserCols: 12.5 },
      { deviceRows: -3 },
    ]) {
      expect(await refusal(host, 'set_layout', args)).toContain('do not fit set_layout')
    }
    expect(host.page.panes).toEqual({ browserCols: 12, deviceRows: 7 })
  })

  it('refuses a list or a tab the browser does not have', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_layout', { browserMode: 'plugins' })).toContain('browserMode')
    expect(await refusal(host, 'set_layout', { browserTab: 'cloud' })).toContain('browserTab')
    expect(host.page.browser).toEqual({ mode: 'samples', tab: 'factory' })
  })

  it('switches the bottom bar between the chain and the mix', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_layout', { stripView: 'mix' })).stripView).toBe('mix')
    expect(host.page.stripView).toBe('mix')
    expect((await call(host, 'set_layout', { stripView: 'chain' })).stripView).toBe('chain')
    expect(host.page.stripView).toBe('chain')
    expect(await refusal(host, 'set_layout', { stripView: 'grid' })).toContain('stripView')
    expect(await refusal(host, 'set_layout', { mixerOpen: true })).toContain('do not fit set_layout')
    expect(host.page.stripView).toBe('chain')
  })

  it('keeps a height for each view of the bottom bar', async () => {
    const host = createTestHost()
    // The mix opens taller than the chain: its faders want the room.
    expect(await call(host, 'set_layout', { stripView: 'mix' })).toMatchObject({ stripView: 'mix', deviceRows: 13 })
    expect(await call(host, 'set_layout', { deviceRows: 16 })).toMatchObject({ stripView: 'mix', deviceRows: 16 })
    expect(await call(host, 'set_layout', { stripView: 'chain' })).toMatchObject({ stripView: 'chain', deviceRows: 7 })
    // A height given with a view is that view's.
    expect(await call(host, 'set_layout', { stripView: 'chain', deviceRows: 9 })).toMatchObject({ deviceRows: 9 })
    expect(await call(host, 'set_layout', { stripView: 'mix' })).toMatchObject({ stripView: 'mix', deviceRows: 16 })
    expect(await call(host, 'set_layout', { stripView: 'chain', deviceRows: 5 })).toMatchObject({ stripView: 'chain', deviceRows: 5 })
    expect(await call(host, 'set_layout', { stripView: 'mix' })).toMatchObject({ deviceRows: 16 })
  })

  it('opens and closes the shortcut sheet', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_layout', { shortcutsOpen: true })).shortcutsOpen).toBe(true)
    expect(host.page.shortcutsOpen).toBe(true)
    expect((await call(host, 'set_layout', { shortcutsOpen: false })).shortcutsOpen).toBe(false)
  })

  it('turns the browser\u2019s Preview mode off and on, and leaves it alone when not named', async () => {
    const host = createTestHost()
    expect((await call(host, 'get_state')).view.previewMode).toBe(true)
    expect((await call(host, 'set_layout', { previewMode: false })).previewMode).toBe(false)
    expect(host.page.previewMode).toBe(false)
    expect((await call(host, 'set_layout', { browserMode: 'presets' })).previewMode).toBe(false)
    expect((await call(host, 'set_layout', { previewMode: true })).previewMode).toBe(true)
  })

  it('changes several things in one call and answers with the whole view', async () => {
    const host = createTestHost()
    host.page.scheme = 'water'
    const view = await call(host, 'set_layout', {
      browserTab: 'local',
      browserCols: 18,
      stripView: 'mix',
      shortcutsOpen: true,
    })
    expect(view).toEqual({
      theme: 'water',
      browser: { mode: 'samples', tab: 'local' },
      previewMode: true,
      stripView: 'mix',
      agentPane: 'docked',
      agentCols: 19,
      agentOpen: false,
      shortcutsOpen: true,
      browserCols: 18,
      deviceRows: 13,
    })
  })

  it('docks and floats the agent, and sizes its pane, without opening or closing it', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_layout', { agentPane: 'floating' })).toMatchObject({ agentPane: 'floating', agentOpen: false })
    expect(host.page.agentPane).toBe('floating')
    expect(await call(host, 'set_layout', { agentPane: 'docked', agentCols: 24 })).toMatchObject({
      agentPane: 'docked',
      agentCols: 24,
      agentOpen: false,
    })
    // Only the pane that was named: the browser and the bottom bar keep their sizes.
    expect(host.page.panes).toEqual({ browserCols: 12, deviceRows: 7 })
    host.page.agentOpen = true
    expect((await call(host, 'set_layout', { agentCols: 12 })).agentOpen).toBe(true)

    for (const args of [{ agentPane: 'left' }, { agentCols: 11 }, { agentCols: 61 }, { agentCols: 19.5 }]) {
      expect(await refusal(host, 'set_layout', args)).toContain('do not fit set_layout')
    }
    expect(host.page.agentCols).toBe(12)
  })

  it('with nothing to change, answers with the view as it is', async () => {
    const host = createTestHost()
    const before = JSON.stringify(host.page)
    expect(await call(host, 'set_layout')).toEqual((await call(host, 'get_state')).view)
    expect(JSON.stringify(host.page)).toBe(before)
  })

  it('never touches the music', async () => {
    const host = createTestHost()
    await call(host, 'set_layout', { browserTab: 'made', browserCols: 30, deviceRows: 12, stripView: 'mix' })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })
})

describe('get_picks and set_starred', () => {
  it('start with nothing starred and nothing picked lately', async () => {
    expect(await call(createTestHost(), 'get_picks')).toEqual({ starred: [], recent: [] })
  })

  it('star an effect, an instrument and a preset, and take a star off again', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_starred', { key: 'device:shimmer', on: true })).toEqual({
      starred: ['device:shimmer'],
      recent: [],
    })
    await call(host, 'set_starred', { key: 'device:string-machine', on: true })
    await call(host, 'set_starred', { key: 'preset:tape-echo:Three heads', on: true })
    expect((await call(host, 'get_picks')).starred).toEqual([
      'device:shimmer',
      'device:string-machine',
      'preset:tape-echo:Three heads',
    ])
    // The store the pickers read is the one that changed.
    expect(host.picks.getSnapshot().starred.has('device:shimmer')).toBe(true)
    expect((await call(host, 'set_starred', { key: 'device:shimmer', on: false })).starred).toEqual([
      'device:string-machine',
      'preset:tape-echo:Three heads',
    ])
    // Starring twice is one star.
    expect((await call(host, 'set_starred', { key: 'device:string-machine', on: true })).starred).toHaveLength(2)
  })

  it('star a sample, a local file, a preset and a chain of the browser, under the keys its lists use', async () => {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/rain.wav' }] })
    const preset = PRESETS[0].id
    const chain = CHAINS[0].id
    for (const key of ['sample:7', 'sample:local:rain.wav', `sound:${preset}`, `chain:${chain}`]) {
      expect((await call(host, 'set_starred', { key, on: true })).starred).toContain(key)
    }
    expect(await refusal(host, 'set_starred', { key: `sound:${chain}`, on: true })).toBe(`"${chain}" is a chain, not a preset.`)
    expect(await refusal(host, 'set_starred', { key: 'sample:local:', on: true })).toMatch(/is not a key/)
  })

  it('report what a picker noted as picked, newest first', async () => {
    const host = createTestHost()
    host.picks.noteRecent('device:shimmer')
    host.picks.noteRecent('preset:tape-echo:Three heads')
    expect((await call(host, 'get_picks')).recent).toEqual(['preset:tape-echo:Three heads', 'device:shimmer'])
  })

  it('refuse to star what is not there, and say what a key looks like', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_starred', { key: 'device:nope', on: true })).toBe(
      'There is no device "nope". Call list_devices for the ids there are.',
    )
    expect(await refusal(host, 'set_starred', { key: 'preset:tape-echo:Nope', on: true })).toBe(
      '"preset:tape-echo:Nope" names no preset of a device. See get_device for a device\'s presets.',
    )
    expect(await refusal(host, 'set_starred', { key: 'sample:99', on: true })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    expect(await refusal(host, 'set_starred', { key: 'shimmer', on: true })).toMatch(
      /^"shimmer" is not a key\. A key is "device:<deviceId>" for an effect or an instrument, /,
    )
    expect(await call(host, 'get_picks')).toEqual({ starred: [], recent: [] })
  })

  it('take a star off something that has since gone', async () => {
    const host = createTestHost()
    host.picks.setStarred('sample:99', true)
    expect((await call(host, 'set_starred', { key: 'sample:99', on: false })).starred).toEqual([])
  })
})

describe('save_now', () => {
  it('asks the page to save and answers with the save state', async () => {
    const host = createTestHost()
    expect(await call(host, 'save_now')).toEqual({ save: 'saved' })
    expect(host.log).toEqual(['save'])
  })

  it('answers that a save is still under way', async () => {
    const host = createTestHost()
    host.page.saveState = 'saving'
    expect(await call(host, 'save_now')).toEqual({ save: 'saving' })
  })

  it('fails when the browser refused to store the arrangement', async () => {
    const host = createTestHost()
    host.page.saveState = 'failed'
    expect(await refusal(host, 'save_now')).toBe(
      'The browser refused to store the arrangement (storage full or blocked).',
    )
    expect(host.log).toEqual(['save'])
  })
})
