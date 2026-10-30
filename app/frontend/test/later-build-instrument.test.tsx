// @vitest-environment jsdom
//
// A piece saved by a later build with something this build does not have,
// opened here: the site was rolled back to this build after somebody saved
// with the newer one, or an older desktop app was handed the piece. An
// instrument under the keys, an effect in a chain, a preset of a device this
// build has, a setting of one: this build cannot tell what is still to come
// from what has left, and keeps all of it (`audio/unknown-devices.ts`,
// `repairOps` in `audio/arrangement-score.ts`).
//
// The piece opens and plays what this build can play. The instrument stands
// under the keys as a stand-in that plays nothing and says so, the effect
// passes its sound through, and the document is as it was saved: so is the
// browser's own copy a moment later, and so is what a Save writes to the
// account and to a file. The later build, back again, finds what it saved.
//
// What it was before: the sine core took the instrument's place in the
// document itself, with nothing said, and every copy was written over
// without it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import {
  MASTER_OWNER,
  findTrack,
  parseScore,
  type DeviceRegistry,
  type ScoreDocument,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import { isMissingNativeDevice } from '@kieranklaassen/live-mix/native'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { LiveMixProvider } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { runTool } from '@/agent/run'
import { createTestHost, memoryStorage } from '@/agent/testing'
import { standInFor } from '@/agent/testing-engine'
import { KEPT_META, MASTER_LIMITER, MASTER_REVERB_DEVICE, SYNTH_TRACK, instrumentOf } from '@/audio/arrangement-score'
import { KNOB_LFO_DEFAULT, knobLfos, setKnobLfoOp } from '@/audio/knob-lfo'
import { isUnknownPreset, unknownLine, unknownParts } from '@/audio/unknown-devices'
import { BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'
import { Arrangement } from '@/pages/live/arrangement'
import {
  ARRANGEMENT_BACKUP_KEY,
  SAVE_DELAY_MS,
  readStoredArrangement,
  storeArrangement,
} from '@/pages/live/arrangement-storage'
import InstrumentRack, { instrumentChoices } from '@/pages/live/instrument-rack'
import { MadeLibrary } from '@/pages/live/made-library'
import { packSession, unpackSession } from '@/pages/live/saved-sessions'
import { packSessionFile, readSessionFile } from '@/pages/live/session-file'
import type { SessionFiles } from '@/pages/live/session-files'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useSavedSessions, type SavedSessions } from '@/pages/live/use-saved-sessions'

import { fakeServer } from './fake-session-server'
import { undescribedControls } from './info-coverage'
import { NO_SOUND_FILES, PLACE, disk, settle, stroke } from './session-fixtures'
import { memoryTakeShelf } from './take-shelf'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

/** An id no build has yet: what this build makes of it, it makes of any instrument that comes after it. */
const LATER = 'an-instrument-of-a-later-build'
/** The same for an effect, a preset of an effect this build has, and a setting of one. */
const LATER_EFFECT = 'an-effect-of-a-later-build'
const LATER_PRESET = 'A preset of a later build'
const LATER_SETTING = 'aSettingOfALaterBuild'
/** What this build can put under the keys in its place. */
const ANOTHER = 'tine-piano'
const EFFECTS = ['tape-echo', 'hall-reverb']
/** What this build says of the instrument, wherever it names it. */
const LATER_NAME = 'An Instrument Of A Later Build'

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, '../audio/engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})

const engines: LiveEngine[] = []

afterEach(async () => {
  cleanup()
  vi.restoreAllMocks()
  for (const engine of engines.splice(0)) await engine.close()
})

/**
 * The piece as the later build saved it: its instrument under the keys on
 * settings of its own, two effects after it that every build has, and two
 * strokes.
 */
function savedByALaterBuild(): string {
  const arrangement = new Arrangement()
  arrangement.commit([stroke('a'), stroke('b')], 'Paint')
  const { document } = arrangement
  document.apply({
    type: 'device.replace',
    id: instrumentOf(document.score)!.id,
    device: { id: 'later-1', deviceId: LATER, params: { voices: 6, gather: 0.4 }, bypass: false },
  })
  document.apply({
    type: 'device.add',
    owner: SYNTH_TRACK,
    device: { id: 'echo-1', deviceId: 'tape-echo', params: { mix: 0.35 }, bypass: false },
  })
  document.apply({
    type: 'device.add',
    owner: SYNTH_TRACK,
    device: { id: 'hall-1', deviceId: 'hall-reverb', preset: 'Hall', params: {}, bypass: false },
  })
  return arrangement.serialize()
}

/** The same, packed as the account and a file keep it. */
const sessionByALaterBuild = () => ({ name: 'Evening', ...packSession(savedByALaterBuild(), new MadeLibrary()) })

/** A browser that kept the piece as its own. */
function browserWithThePiece() {
  const storage = memoryStorage()
  storeArrangement(storage, savedByALaterBuild())
  return storage
}

/**
 * The engine on a document, built as the page builds it when it opens. Node
 * cannot load a device's module, so the devices the tests put on the keys'
 * channel are stood in for; the later build's instrument is in no registry.
 */
async function engineOn(
  document: ScoreDocument,
  build: { register?: (devices: DeviceRegistry) => void } = {},
): Promise<LiveEngine> {
  const { LiveEngine } = await import('@/audio/live-engine')
  const live = await LiveEngine.create(
    asAudioContext(createMockContext({ sampleRate: 48000 })) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register: (devices) => {
        for (const id of [MASTER_LIMITER, ANOTHER, ...EFFECTS]) standInFor(devices, id)
        build.register?.(devices)
      },
    },
    document,
  )
  engines.push(live)
  return live
}

/** What is under the keys in a saved piece with its settings, what follows it there, and the strokes. */
function keysOf(saved: unknown) {
  const score = parseScore(saved as object)
  const instrument = instrumentOf(score)!
  return {
    instrument: instrument.deviceId,
    params: instrument.params,
    effects: findTrack(score, SYNTH_TRACK)!.strip.inserts.map((device) => device.deviceId),
    strokes: new Arrangement(score).strokes.map((each) => each.id),
  }
}

/** The piece above as the later build saved it, which is how this build leaves it. */
const AS_SAVED = { instrument: LATER, params: { voices: 6, gather: 0.4 }, effects: EFFECTS, strokes: ['a', 'b'] }

/**
 * A piece with the rest of what a later build can add to a chain: an effect
 * this build lacks between two it has, on the keys' chain and on the master,
 * a preset this build's reverb lacks, and a setting this build's echo lacks.
 */
function withMoreOfALaterBuild(): string {
  const arrangement = new Arrangement()
  arrangement.commit([stroke('a')], 'Paint')
  const { document } = arrangement
  const add = (owner: string, device: { id: string; deviceId: string; preset?: string; params: Record<string, number> }) =>
    document.apply({ type: 'device.add', owner, device: { ...device, bypass: false } })
  add(SYNTH_TRACK, { id: 'echo-1', deviceId: 'tape-echo', params: { mix: 0.35, [LATER_SETTING]: 2 } })
  add(SYNTH_TRACK, { id: 'later-fx-1', deviceId: LATER_EFFECT, preset: 'Wide', params: { amount: 0.7 } })
  add(SYNTH_TRACK, { id: 'hall-1', deviceId: 'hall-reverb', preset: LATER_PRESET, params: { mix: 0.4 } })
  add(MASTER_OWNER, { id: 'later-fx-2', deviceId: LATER_EFFECT, params: {} })
  // An LFO on a knob of the later build's effect stays with the effect.
  document.apply(setKnobLfoOp(document.score, 'later-fx-1', 'amount', KNOB_LFO_DEFAULT)!)
  return arrangement.serialize()
}

/** Every device of a saved piece's chain, as it was written: what a save has to hold. */
function chainOf(saved: unknown, owner: string) {
  const score = parseScore(saved as object)
  return owner === MASTER_OWNER ? score.master.inserts : findTrack(score, owner)!.strip.inserts
}

interface Setup {
  account?: ReturnType<typeof fakeServer>
  storage?: StorageLike
  files?: SessionFiles | null
  /** More for the engine's registry: what a build that has more than this one registers. */
  register?: (devices: DeviceRegistry) => void
}

/**
 * The field with its autosave and its saved sessions on a page of their own,
 * wired the way the live page wires them: the engine is built on the field's
 * document as the page opens, and a piece that is opened is first made
 * playable by it (`swapArrangement`).
 */
function setup({ account = fakeServer(), storage = memoryStorage(), files = null, register }: Setup = {}) {
  const held: { sessions: SavedSessions | null; arrangement: Arrangement | null; live: LiveEngine | null } = {
    sessions: null,
    arrangement: null,
    live: null,
  }

  function Page() {
    const { arrangement, setStoredMark } = useArrangement(storage)
    const [made] = useState(() => new MadeLibrary())
    held.arrangement = arrangement
    held.sessions = useSavedSessions({
      server: account.server,
      files,
      account: account.people.me,
      arrangement,
      made,
      takes: memoryTakeShelf().shelf,
      storage,
      swap: (score) => {
        const playable = score && held.live ? held.live.playable(score) : score
        if (playable === null && score !== null) throw new Error('This saved session cannot be played here.')
        arrangement.replace(playable ?? undefined)
      },
      soundFiles: NO_SOUND_FILES,
      station: null,
      setStoredMark,
    })
    return null
  }

  render(<Page />)
  const page = {
    storage,
    get sessions(): SavedSessions {
      if (!held.sessions) throw new Error('the page has not rendered')
      return held.sessions
    },
    get arrangement(): Arrangement {
      if (!held.arrangement) throw new Error('the page has not rendered')
      return held.arrangement
    },
    /** Audio starts, as it does by itself when the page opens. */
    async start(): Promise<LiveEngine> {
      let live!: LiveEngine
      await act(async () => {
        live = await engineOn(page.arrangement.document, { register })
        held.live = live
      })
      return live
    },
  }
  return page
}

/** Lets the autosave write: it does a moment after the last change. */
const written = () =>
  act(async () => {
    await new Promise((resolve) => setTimeout(resolve, SAVE_DELAY_MS))
  })

describe('a piece that names an instrument of a later build', () => {
  it('opens with the instrument kept under the keys, silent, with its effects and its strokes', async () => {
    const said = [vi.spyOn(console, 'error'), vi.spyOn(console, 'warn')]
    const page = setup({ storage: browserWithThePiece() })
    expect(keysOf(page.arrangement.document.score)).toEqual(AS_SAVED)

    const live = await page.start()
    // The page's note is for a piece it could not play at all, of which it keeps a copy. This is not one.
    expect(live.unplayable).toBeNull()
    for (const spy of said) expect(spy).not.toHaveBeenCalled()
    // Under the keys is the instrument the piece names, as a stand-in: it takes notes and plays nothing.
    expect(live.instrumentId).toBe(LATER)
    const standIn = live.synth.device
    expect(standIn.id).toBe(LATER)
    expect(isMissingNativeDevice(standIn)).toBe(true)
    expect(isMissingNativeDevice(standIn) && standIn.notice).toBe(
      'Not in this build. It plays nothing and its settings are kept.',
    )
    expect(() => {
      live.noteOn(60, 261.6)
      live.noteOff(60)
    }).not.toThrow()
    // What came after the instrument is still after it, and the strokes play.
    expect(live.effectIds('instrument')).toEqual(EFFECTS)
    expect(live.brushTrack(7)?.track.clips.all().map((clip) => clip.id)).toEqual(['a', 'b'])
    // The document is as it was saved, and nothing of that was an edit.
    expect(keysOf(page.arrangement.document.score)).toEqual(AS_SAVED)
    expect(page.arrangement.snapshot.canUndo).toBe(false)
    // And it is said: one line for the page and for an agent.
    expect(unknownLine(unknownParts(page.arrangement.document.score, live.engine.devices))).toBe(
      'This build does not have the instrument An Instrument Of A Later Build: it is kept in the piece as it came.',
    )
  })

  it('leaves the browser’s own copy as the later build saved it', async () => {
    const page = setup({ storage: browserWithThePiece() })
    await page.start()
    await written()
    expect(keysOf(readStoredArrangement(page.storage))).toEqual(AS_SAVED)
    // Nothing was set aside either: the piece was played, not refused.
    expect(page.storage.getItem(ARRANGEMENT_BACKUP_KEY)).toBeNull()
  })

  it('comes back under the keys on undo after another instrument was picked, and cannot be picked', async () => {
    const page = setup({ storage: browserWithThePiece() })
    const live = await page.start()
    expect(page.arrangement.snapshot.canUndo).toBe(false)

    expect(await live.setInstrument(ANOTHER)).toBe(true)
    expect(live.instrumentId).toBe(ANOTHER)
    expect(page.arrangement.undo()).toBe(true)
    await live.whenRendered()
    expect(instrumentOf(page.arrangement.document.score)).toMatchObject({
      id: 'later-1',
      deviceId: LATER,
      params: { voices: 6, gather: 0.4 },
    })
    expect(live.instrumentId).toBe(LATER)
    expect(isMissingNativeDevice(live.synth.device)).toBe(true)
    expect(page.arrangement.redo()).toBe(true)
    await live.whenRendered()
    expect(instrumentOf(page.arrangement.document.score)).toMatchObject({ deviceId: ANOTHER })
    // It is in no list, and picking it by its id is refused with the piece as it was.
    await expect(live.setInstrument(LATER)).rejects.toThrow(`${LATER_NAME} is not available here`)
    expect(instrumentOf(page.arrangement.document.score)).toMatchObject({ deviceId: ANOTHER })
  })

  it('opens from the account as a piece with nothing to save, and a save from here leaves the account’s whole', async () => {
    const account = fakeServer()
    const { id } = await account.server.save(sessionByALaterBuild())
    const page = setup({ account })
    await settle()
    await page.start()

    await act(async () => void (await page.sessions.open(id)))
    expect(keysOf(page.arrangement.document.score)).toEqual(AS_SAVED)
    expect(page.sessions.current).toMatchObject({ id, edited: false })
    expect(page.sessions.unsaved).toBe(false)

    await act(async () => void (await page.sessions.save()))
    expect(keysOf(account.kept.get(id)!.score)).toEqual(AS_SAVED)
  })

  it('opens from a file the same way, and a save from here leaves the file whole', async () => {
    const files = disk()
    await files.save({ path: PLACE, name: 'Evening', bytes: await packSessionFile(sessionByALaterBuild(), new Map()) })
    const page = setup({ files })
    await settle()
    await page.start()

    await act(async () => void (await page.sessions.openFile(PLACE)))
    expect(keysOf(page.arrangement.document.score)).toEqual(AS_SAVED)
    expect(page.sessions.current).toMatchObject({ file: PLACE, edited: false })

    await act(async () => void (await page.sessions.saveFile()))
    expect(keysOf((await readSessionFile((await files.open())!.bytes)).score)).toEqual(AS_SAVED)
  })

  it('is shown in the rack, and told to an agent, as an instrument this build does not have', async () => {
    // The effects' panels draw on a canvas, which the test's page has none of.
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
    const host = createTestHost()
    host.arrangement.replace(unpackSession(sessionByALaterBuild(), new MadeLibrary()))
    const live = await engineOn(host.arrangement.document)
    host.attach(live)

    const { container } = render(
      <LiveMixProvider engine={live.engine} arbiter={live.arbiter}>
        <InstrumentRack
          live={live}
          instrumentId={live.instrumentId}
          loadingId={null}
          error={null}
          onInstrumentChange={() => {}}
        />
      </LiveMixProvider>,
    )
    // The Instrument block and the panel both name it, by its name alone, and each says once that it is not here.
    expect(screen.getByTestId('instrument-name').textContent).toBe(LATER_NAME)
    const panel = screen.getByTestId('instrument-panel')
    expect(panel.textContent).toContain(LATER_NAME)
    expect(screen.getByTestId('instrument-panel-notice').textContent).toBe(
      'Not in this build. It plays nothing and its settings are kept.',
    )
    // The piece names no preset for it: the block says where a preset's name goes that it is not here, and holds the stepper.
    expect(screen.getByTestId('instrument-preset').textContent).toBe('Not in this build')
    expect(screen.getByTestId('preset-position').textContent).toBe('not in this build')
    for (const cell of ['preset-previous', 'preset-next']) {
      expect((screen.getByTestId(cell) as HTMLButtonElement).disabled).toBe(true)
      expect(screen.getByTestId(cell).getAttribute('data-lm-info')).toContain('is not in this build')
    }
    // The info view has the whole of it, and nothing in the rack is without its text.
    expect(panel.getAttribute('data-lm-info')).toContain('It stays in the piece with every setting')
    expect(undescribedControls(container)).toEqual([])
    expect(screen.queryByTestId('instrument-error')).toBeNull()
    // The list the rack picks from leaves it out: it can be kept, and cannot be picked.
    expect(instrumentChoices(live.engine.devices.list()).map((choice) => choice.id)).not.toContain(LATER)

    expect(await runTool(host, 'get_channel', { channel: 'instrument' }, 'script')).toMatchObject({
      ok: true,
      result: {
        instrument: {
          deviceId: LATER,
          unavailable: true,
          note: 'Not in this build. It plays nothing and its settings are kept.',
          params: { voices: 6, gather: 0.4 },
        },
        effects: EFFECTS.map((deviceId) => ({ deviceId })),
      },
    })
    const state = await runTool(host, 'get_state', {}, 'script')
    expect(state).toMatchObject({
      ok: true,
      result: {
        notInThisBuild: [
          { what: 'instrument', deviceId: LATER, channel: 'instrument', says: 'the instrument An Instrument Of A Later Build' },
        ],
      },
    })
    expect(JSON.stringify(state)).toContain('This build does not have the instrument An Instrument Of A Later Build')
    expect(await runTool(host, 'set_instrument', { deviceId: LATER }, 'script')).toMatchObject({
      ok: false,
      error: expect.stringContaining(`"${LATER}" is not in this build, so it cannot be picked`),
    })
  })
})

describe('the preset a piece keeps for an instrument of a later build', () => {
  it('is named in the Instrument block, dim, with the stepper held, and stays in the piece', async () => {
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
    const host = createTestHost()
    host.arrangement.replace(unpackSession(sessionByALaterBuild(), new MadeLibrary()))
    const { document } = host.arrangement
    const saved = instrumentOf(document.score)!
    document.apply({ type: 'device.replace', id: saved.id, device: { ...saved, preset: 'Evening' } }, { history: false })
    const live = await engineOn(document)
    host.attach(live)

    render(
      <LiveMixProvider engine={live.engine} arbiter={live.arbiter}>
        <InstrumentRack
          live={live}
          instrumentId={live.instrumentId}
          loadingId={null}
          error={null}
          onInstrumentChange={() => {}}
        />
      </LiveMixProvider>,
    )
    const preset = screen.getByTestId('instrument-preset')
    expect(preset.textContent).toBe('Evening')
    expect(preset.querySelector('span')?.className).toContain('text-al-dim')
    expect(preset.getAttribute('data-lm-info')).toContain(`${LATER_NAME} is not in this build`)
    expect(screen.getByTestId('preset-position').textContent).toBe('not in this build')
    expect((screen.getByTestId('preset-next') as HTMLButtonElement).disabled).toBe(true)
    expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: LATER, preset: 'Evening', params: { voices: 6, gather: 0.4 } })
    expect(await runTool(host, 'get_channel', { channel: 'instrument' }, 'script')).toMatchObject({
      ok: true,
      result: { instrument: { deviceId: LATER, unavailable: true, preset: 'Evening' } },
    })
  })
})

describe('a piece with an effect, a preset and a setting of a later build', () => {
  /** A browser that kept that piece as its own. */
  function browserWithMore() {
    const storage = memoryStorage()
    storeArrangement(storage, withMoreOfALaterBuild())
    return storage
  }

  const KEYS_CHAIN = [
    { id: 'echo-1', deviceId: 'tape-echo', params: { mix: 0.35 }, bypass: false },
    { id: 'later-fx-1', deviceId: LATER_EFFECT, preset: 'Wide', params: { amount: 0.7 }, bypass: false },
    { id: 'hall-1', deviceId: 'hall-reverb', preset: LATER_PRESET, params: { mix: 0.4 }, bypass: false },
  ]
  /** The setting this build's echo has no knob for: off the echo, and kept with the piece. */
  const KEPT = { params: { 'echo-1': { deviceId: 'tape-echo', params: { [LATER_SETTING]: 2 } } } }

  it('keeps the effect in its place in each chain, its sound passing through, and the preset by its name', async () => {
    const said = [vi.spyOn(console, 'error'), vi.spyOn(console, 'warn')]
    const page = setup({ storage: browserWithMore() })
    const live = await page.start()
    expect(live.unplayable).toBeNull()
    for (const spy of said) expect(spy).not.toHaveBeenCalled()

    expect(live.effectIds('instrument')).toEqual(['tape-echo', LATER_EFFECT, 'hall-reverb'])
    const standIn = live.synth.strip.inserts[1]
    expect(isMissingNativeDevice(standIn) && standIn.notice).toBe(
      'Not in this build. Its sound passes through unchanged and its settings are kept.',
    )
    // A wire: what goes in is what comes out.
    expect(standIn.output).toBe(standIn.input)
    expect(live.effectIds('master')).toContain(LATER_EFFECT)

    const { score } = page.arrangement.document
    expect(chainOf(score, SYNTH_TRACK)).toEqual(KEYS_CHAIN)
    expect(chainOf(score, MASTER_OWNER).map((device) => device.deviceId)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER, LATER_EFFECT])
    // The LFO on the effect's knob is still routed to it.
    expect(knobLfos(score, 'later-fx-1')).toMatchObject([{ param: 'amount' }])
    // The reverb is one this build has, on a preset it lacks: the name stays, and no list of its presets has it.
    expect(isUnknownPreset(live.engine.devices, 'hall-reverb', LATER_PRESET)).toBe(true)
    expect(live.engine.devices.presets('hall-reverb').map((preset) => preset.name)).not.toContain(LATER_PRESET)
    expect(page.arrangement.snapshot.canUndo).toBe(false)
  })

  it('moves the setting off the device to the piece’s own keeping, and says all four', async () => {
    const page = setup({ storage: browserWithMore() })
    const live = await page.start()
    const { score } = page.arrangement.document
    expect(score.meta?.[KEPT_META]).toEqual(KEPT)
    expect(unknownParts(score, live.engine.devices)).toEqual([
      { kind: 'effect', owner: MASTER_OWNER, device: 'later-fx-2', deviceId: LATER_EFFECT, name: 'An Effect Of A Later Build' },
      { kind: 'effect', owner: SYNTH_TRACK, device: 'later-fx-1', deviceId: LATER_EFFECT, name: 'An Effect Of A Later Build' },
      { kind: 'preset', owner: SYNTH_TRACK, device: 'hall-1', deviceId: 'hall-reverb', name: 'Hall Reverb', preset: LATER_PRESET },
      { kind: 'settings', owner: SYNTH_TRACK, device: 'echo-1', deviceId: 'tape-echo', name: 'Tape Echo', params: [LATER_SETTING] },
    ])
  })

  it('writes all of it to the browser’s own copy, and a build that has the setting puts it back on the device', async () => {
    const storage = browserWithMore()
    const page = setup({ storage })
    await page.start()
    await written()
    const kept = readStoredArrangement(storage)
    expect(chainOf(kept, SYNTH_TRACK)).toEqual(KEYS_CHAIN)
    expect(parseScore(kept as object).meta?.[KEPT_META]).toEqual(KEPT)
    cleanup()

    // The later build again: its echo has the knob.
    const later = setup({
      storage,
      register: (devices) => {
        const echo = devices.describe('tape-echo')
        devices.register(
          { ...echo, params: { ...echo.params, [LATER_SETTING]: { id: 900, name: 'Later', min: 0, max: 4, default: 1 } } },
          { replace: true },
        )
        standInFor(devices, 'tape-echo')
      },
    })
    await later.start()
    const { score } = later.arrangement.document
    expect(chainOf(score, SYNTH_TRACK)[0]).toEqual({
      id: 'echo-1',
      deviceId: 'tape-echo',
      params: { mix: 0.35, [LATER_SETTING]: 2 },
      bypass: false,
    })
    expect(score.meta?.[KEPT_META]).toBeUndefined()
  })

  it('tells an agent which effect is not here and which preset, and lets the effect be taken out and brought back', async () => {
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
    const host = createTestHost()
    host.arrangement.replace(parseScore(withMoreOfALaterBuild()))
    const live = await engineOn(host.arrangement.document)
    host.attach(live)

    expect(await runTool(host, 'get_channel', { channel: 'instrument' }, 'script')).toMatchObject({
      ok: true,
      result: {
        effects: [
          { index: 0, deviceId: 'tape-echo' },
          {
            index: 1,
            deviceId: LATER_EFFECT,
            name: 'An Effect Of A Later Build',
            unavailable: true,
            params: { amount: 0.7 },
            preset: 'Wide',
          },
          { index: 2, deviceId: 'hall-reverb', presetNotInThisBuild: LATER_PRESET },
        ],
      },
    })
    // It is the person's, or an agent's, to take out; and undo brings it back as it was.
    expect(await runTool(host, 'remove_effect', { channel: 'instrument', index: 1 }, 'script')).toMatchObject({ ok: true })
    expect(live.effectIds('instrument')).toEqual(['tape-echo', 'hall-reverb'])
    expect(host.arrangement.undo()).toBe(true)
    await live.whenRendered()
    expect(live.effectIds('instrument')).toEqual(['tape-echo', LATER_EFFECT, 'hall-reverb'])
    expect(chainOf(host.arrangement.document.score, SYNTH_TRACK)[1]).toEqual(KEYS_CHAIN[1])
  })

  it('keeps what it stands in for out of what can be picked: no tool adds it, no list has it, no chain loads with it', async () => {
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
    const host = createTestHost()
    host.arrangement.replace(parseScore(withMoreOfALaterBuild()))
    const live = await engineOn(host.arrangement.document)
    host.attach(live)
    const before = host.arrangement.serialize()

    // The registry has a stand-in under the id for as long as the page lives, whichever piece is on the field by then.
    expect(live.engine.devices.has(LATER_EFFECT)).toBe(true)
    expect(await runTool(host, 'add_effect', { channel: 'master', deviceId: LATER_EFFECT }, 'script')).toMatchObject({ ok: false })
    const listed = await runTool(host, 'list_devices', {}, 'script')
    expect(listed).toMatchObject({ ok: true })
    expect(JSON.stringify(listed)).not.toContain(LATER_EFFECT)
    expect(JSON.stringify(listed)).not.toContain(LATER)

    await expect(
      live.loadChain('master', { id: 'from-elsewhere', name: 'From elsewhere', effects: [{ deviceId: LATER_EFFECT, params: {} }] }),
    ).rejects.toThrow('"From elsewhere" cannot be loaded: this build does not have the effect An Effect Of A Later Build')
    await expect(
      live.loadChain('master', { id: 'from-elsewhere', name: 'From elsewhere', effects: [{ deviceId: 'hall-reverb', preset: LATER_PRESET, params: {} }] }),
    ).rejects.toThrow(`this build does not have the preset ${LATER_PRESET} of Hall Reverb`)
    await expect(
      live.loadPreset({ id: 'from-elsewhere', name: 'From elsewhere', instrument: { deviceId: LATER, params: {} }, effects: [] }),
    ).rejects.toThrow('"From elsewhere" cannot be loaded')
    expect(host.arrangement.serialize()).toBe(before)
  })
})
