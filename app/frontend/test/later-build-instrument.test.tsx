// @vitest-environment jsdom
//
// A piece saved by a later build with an instrument under the keys that this
// build does not have, opened here: the site was rolled back to this build
// after somebody saved with the newer one, or an older desktop app was handed
// the piece. This build cannot tell an instrument that is still to come from
// one that left, and does with it what it does with that one (`repairOps` in
// `audio/arrangement-score.ts`): the piece opens and plays, the keys play the
// sine core, and nothing is said. The sine core takes the instrument's place
// in the document itself, so the instrument and its settings are in nothing
// this build writes from then on: the browser's own copy is written over a
// moment after the page opens, and a Save writes over the account's and the
// file's. The later build, back again, finds the sine core there.
//
// That is what going back costs a piece today. It is held here as it is, so
// that a change to it shows; the engine's half of it is in
// `audio/live-engine.test.ts` and `audio/arrangement-score.test.ts`.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { findTrack, parseScore, type ScoreDocument, type StorageLike } from '@kieranklaassen/live-mix'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { LiveMixProvider } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { runTool } from '@/agent/run'
import { createTestHost, memoryStorage } from '@/agent/testing'
import { standInFor } from '@/agent/testing-engine'
import { MASTER_LIMITER, SYNTH_TRACK, instrumentOf } from '@/audio/arrangement-score'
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
import { NO_SOUND_FILES, PLACE, disk, settle, stroke } from './session-fixtures'
import { memoryTakeShelf } from './take-shelf'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

/** An id no build has yet: what this build makes of it, it makes of any instrument that comes after it. */
const LATER = 'an-instrument-of-a-later-build'
/** What this build can put under the keys in its place. */
const ANOTHER = 'tine-piano'
const EFFECTS = ['tape-echo', 'hall-reverb']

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
async function engineOn(document: ScoreDocument): Promise<LiveEngine> {
  const { LiveEngine } = await import('@/audio/live-engine')
  const live = await LiveEngine.create(
    asAudioContext(createMockContext({ sampleRate: 48000 })) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register: (devices) => {
        for (const id of [MASTER_LIMITER, ANOTHER, ...EFFECTS]) standInFor(devices, id)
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

/** The piece above as the later build saved it, and as this build leaves it. */
const AS_SAVED = { instrument: LATER, params: { voices: 6, gather: 0.4 }, effects: EFFECTS, strokes: ['a', 'b'] }
const ON_THE_SINE_CORE = { ...AS_SAVED, instrument: BUILT_IN_INSTRUMENT, params: {} }

interface Setup {
  account?: ReturnType<typeof fakeServer>
  storage?: StorageLike
  files?: SessionFiles | null
}

/**
 * The field with its autosave and its saved sessions on a page of their own,
 * wired the way the live page wires them: the engine is built on the field's
 * document as the page opens, and a piece that is opened is first made
 * playable by it (`swapArrangement`).
 */
function setup({ account = fakeServer(), storage = memoryStorage(), files = null }: Setup = {}) {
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
        live = await engineOn(page.arrangement.document)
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
  it('opens on the sine core with its effects and its strokes, and nothing is said', async () => {
    const said = [vi.spyOn(console, 'error'), vi.spyOn(console, 'warn')]
    const page = setup({ storage: browserWithThePiece() })
    // Read as it was saved: until there is an engine the document still names the instrument.
    expect(keysOf(page.arrangement.document.score)).toEqual(AS_SAVED)

    const live = await page.start()
    // The page's note is for a piece it could not play at all, of which it keeps a copy. This is not one.
    expect(live.unplayable).toBeNull()
    for (const spy of said) expect(spy).not.toHaveBeenCalled()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(() => {
      live.noteOn(60, 261.6)
      live.noteOff(60)
    }).not.toThrow()
    // What came after the instrument is still after the sine core, and the strokes play.
    expect(live.effectIds('instrument')).toEqual(EFFECTS)
    expect(live.brushTrack(7)?.track.clips.all().map((clip) => clip.id)).toEqual(['a', 'b'])
    expect(keysOf(page.arrangement.document.score)).toEqual(ON_THE_SINE_CORE)
  })

  it('writes the browser’s own copy over without the instrument, a moment after the page opened', async () => {
    const page = setup({ storage: browserWithThePiece() })
    await page.start()
    await written()
    const kept = readStoredArrangement(page.storage)
    expect(keysOf(kept)).toEqual(ON_THE_SINE_CORE)
    // The instrument is nowhere in what the browser has now, and no copy of the piece was set aside.
    expect(JSON.stringify(kept)).not.toContain(LATER)
    expect(page.storage.getItem(ARRANGEMENT_BACKUP_KEY)).toBeNull()
  })

  it('has nothing for undo to bring back: another instrument picked and undone leaves the sine core', async () => {
    const page = setup({ storage: browserWithThePiece() })
    const live = await page.start()
    // The sine core was no edit of anybody's.
    expect(page.arrangement.snapshot.canUndo).toBe(false)
    expect(page.arrangement.undo()).toBe(false)

    expect(await live.setInstrument(ANOTHER)).toBe(true)
    expect(page.arrangement.undo()).toBe(true)
    await live.whenRendered()
    expect(instrumentOf(page.arrangement.document.score)).toMatchObject({ deviceId: BUILT_IN_INSTRUMENT })
    expect(page.arrangement.redo()).toBe(true)
    await live.whenRendered()
    expect(instrumentOf(page.arrangement.document.score)).toMatchObject({ deviceId: ANOTHER })
    // And it is not there to be picked again.
    await expect(live.setInstrument(LATER)).rejects.toThrow()
  })

  it('opens from the account the same way, as a piece with nothing to save, and a save from here takes the instrument out of the account’s', async () => {
    const account = fakeServer()
    const { id } = await account.server.save(sessionByALaterBuild())
    const page = setup({ account })
    await settle()
    await page.start()

    await act(async () => void (await page.sessions.open(id)))
    expect(keysOf(page.arrangement.document.score)).toEqual(ON_THE_SINE_CORE)
    // As far as the page can tell, the field holds what the account has.
    expect(page.sessions.current).toMatchObject({ id, edited: false })
    expect(page.sessions.unsaved).toBe(false)
    // The account's is as the later build saved it for as long as nobody saves from here.
    expect(keysOf(account.kept.get(id)!.score)).toEqual(AS_SAVED)

    await act(async () => void (await page.sessions.save()))
    expect(keysOf(account.kept.get(id)!.score)).toEqual(ON_THE_SINE_CORE)
    expect(JSON.stringify(account.kept.get(id)!.score)).not.toContain(LATER)
  })

  it('opens from a file the same way, and a save from here takes the instrument out of the file', async () => {
    const files = disk()
    await files.save({ path: PLACE, name: 'Evening', bytes: await packSessionFile(sessionByALaterBuild(), new Map()) })
    const page = setup({ files })
    await settle()
    await page.start()

    await act(async () => void (await page.sessions.openFile(PLACE)))
    expect(keysOf(page.arrangement.document.score)).toEqual(ON_THE_SINE_CORE)
    expect(page.sessions.current).toMatchObject({ file: PLACE, edited: false })
    expect(keysOf((await readSessionFile((await files.open())!.bytes)).score)).toEqual(AS_SAVED)

    await act(async () => void (await page.sessions.saveFile()))
    const saved = (await readSessionFile((await files.open())!.bytes)).score
    expect(keysOf(saved)).toEqual(ON_THE_SINE_CORE)
    expect(JSON.stringify(saved)).not.toContain(LATER)
  })

  it('is shown, and told to an agent, as a piece on the sine core', async () => {
    // The effects' panels draw on a canvas, which the test's page has none of.
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
    const host = createTestHost()
    host.arrangement.replace(unpackSession(sessionByALaterBuild(), new MadeLibrary()))
    const live = await engineOn(host.arrangement.document)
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
    expect(screen.getByTestId('instrument-name').textContent).toBe('Sine')
    expect(screen.queryByTestId('instrument-error')).toBeNull()
    // The list the rack picks from is the registry's, which has no such instrument.
    expect(instrumentChoices(live.engine.devices.list()).map((choice) => choice.id)).not.toContain(LATER)

    expect(await runTool(host, 'get_channel', { channel: 'instrument' }, 'script')).toMatchObject({
      ok: true,
      result: {
        instrument: { deviceId: BUILT_IN_INSTRUMENT },
        effects: EFFECTS.map((deviceId) => ({ deviceId })),
      },
    })
    expect(await runTool(host, 'set_instrument', { deviceId: LATER }, 'script')).toMatchObject({
      ok: false,
      error: expect.stringContaining(`"${LATER}" is not an instrument`),
    })
  })
})
