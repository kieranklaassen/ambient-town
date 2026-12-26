// The stations as an agent has them, and what every tool does on a remote:
// whole stations on the line the tests keep in memory, each with a test host
// for a page (`station-testing.ts`), so what a tool does on one station is
// read off the other.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from '@/audio/made-sounds'
import { PRESETS } from '@/audio/factory'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { CLAIM_KEPT_MS, ROSTER_WAIT_MS } from '@/station/roster'

import { AgentChat, type SendTurn, type TurnReply, type WireMessage, type WireToolCall } from '../chat'
import { onToolActivity, runStationTool, runTool, type ToolActivity } from '../run'
import { refusalSentence, refusedOnRemote, toolRoute } from '../station-routes'
import { createTestStations, type TestStation, type TestStations } from '../station-testing'
import { createTestHost } from '../testing'
import { createAudioTestHost } from '../testing-engine'
import type { ToolCaller, ToolOutcome } from '../tool'
import { AGENT_TOOLS } from './index'
import { AUDIO_OFF } from './shared'

/** Lets the line deliver, what is being packed finish and the tools run. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** Long enough for a station that opened to have come to its first decision. */
const decided = () => settle(ROSTER_WAIT_MS + 600)

const MAIN = 'Chrome on Mac'
const REMOTE = 'iPhone'

/** A promise's outcome once it has one: `value` stays undefined until then. */
function watch<T>(promise: Promise<T>): { value: T | undefined } {
  const seen: { value: T | undefined } = { value: undefined }
  void promise.then((value) => {
    seen.value = value
  })
  return seen
}

/** Runs a tool on a station as a script in its page does, and gives the line `ms` to carry what comes of it. */
async function call(on: TestStation, name: string, args: unknown = {}, ms = 600): Promise<ToolOutcome> {
  return callAs('script', on, name, args, ms)
}

/** The same for any caller, with the name it gave when it gave one. */
async function callAs(caller: ToolCaller, on: TestStation, name: string, args: unknown = {}, ms = 600, agent: string | null = null): Promise<ToolOutcome> {
  const answered = watch(runTool(on.host, name, args, caller, agent))
  await settle(ms)
  if (!answered.value) throw new Error(`${name} was not answered in ${ms} ms`)
  return answered.value
}

/** The time that passes, and a wait in it, kept from before a test puts a clock of its own in their place. */
const timeNow = Date.now
const inTime = setTimeout

/**
 * Runs a tool where the main station's engine is the real one, which takes
 * time of its own to read and render: the clock is moved, and the call is
 * given time that passes as well, until it is answered.
 */
async function callThrough(on: TestStation, name: string, args: unknown = {}): Promise<ToolOutcome> {
  const answered = watch(runTool(on.host, name, args, 'script'))
  const began = timeNow()
  await settle(100)
  while (!answered.value && timeNow() - began < 10_000) {
    await new Promise((resolve) => inTime(resolve, 5))
    await settle(20)
  }
  if (!answered.value) throw new Error(`${name} was not answered`)
  return answered.value
}

function refusal(outcome: ToolOutcome): string {
  if (outcome.ok) throw new Error(`the call was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

function result(outcome: ToolOutcome): Record<string, any> {
  if (!outcome.ok) throw new Error(`the call was refused: ${outcome.error}`)
  return outcome.result as Record<string, any>
}

let stations: TestStations

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  stations = createTestStations()
  stations.line.set({ delayMs: 5 })
})

afterEach(() => {
  stations.close()
  vi.restoreAllMocks()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

/** The first station to open: the main station once it has decided. */
async function playing(options: Parameters<TestStations['open']>[1] = {}): Promise<TestStation> {
  const main = stations.open('mac', { name: MAIN, ...options })
  await decided()
  expect(main.station.snapshot.role).toBe('main')
  return main
}

/** A main station and a remote of it, holding its piece. */
async function pair(options: Parameters<TestStations['open']>[1] = {}): Promise<{ main: TestStation; remote: TestStation }> {
  const main = await playing(options)
  const remote = stations.open('phone', { name: REMOTE })
  await decided()
  expect(remote.station.choose('control')).toEqual({ ok: true })
  await settle()
  expect(remote.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
  return { main, remote }
}

/** A main station whose engine is the real one on the library's stand-in context, for the tools that read it. */
async function withSound(): Promise<{ main: TestStation; remote: TestStation }> {
  // The engine is made in real time: it reads its modules from the disk.
  vi.useRealTimers()
  const { host } = await createAudioTestHost({ account: 'person@example.com' })
  vi.useFakeTimers()
  return pair({ host })
}

const [DRONE] = FACTORY_SAMPLES

/** Arguments that fit, for the tools marked `needsAudio` that a remote sends to its main station. */
const SENT_ON: Record<string, unknown> = {
  set_transport: { state: 'playing' },
  seek: { positionSec: 1 },
  set_tape_speed: { speed: 1 },
  go_to_marker: { marker: 1 },
  audition_sound: { soundId: DRONE.id },
  audition_patch: { patchId: PRESETS[0].id },
  get_mix: {},
  get_channel: { channel: 'master' },
  lay_pedal: { channel: 'master', index: 0 },
  audition_instrument_preset: { deviceId: 'sine', preset: 'none' },
  audition_instrument: { instrument: 'none' },
  audition_effect_preset: { deviceId: 'tape-echo', preset: 'none' },
  audition_tuning: { tuning: 'just' },
  note_on: { notes: [60] },
  bend_note: { note: 60, bend: 1 },
  play_notes: { notes: [{ note: 60, atSec: 0, durSec: 0.1 }] },
  play_stroke_pass: { strokeId: 'none' },
}

describe('the stations as an agent reads them', () => {
  it('lists the stations, says which is the main station and what this one is', async () => {
    const { main, remote } = await pair()
    const here = result(await call(remote, 'get_stations'))
    expect(here.station).toMatchObject({ mode: 'control', role: 'remote', name: REMOTE, mainStation: MAIN, heardOn: MAIN })
    expect(here.stations.map((station: { name: string }) => station.name).sort()).toEqual([MAIN, REMOTE])
    expect(here.stations.find((station: { name: string }) => station.name === MAIN)).toMatchObject({ mainStation: true, plays: true })
    const there = result(await call(main, 'get_stations'))
    expect(there.station).toMatchObject({ mode: 'alone', role: 'main', name: MAIN, heardOn: 'this station', remotes: [REMOTE] })
  })

  it('reports with no arguments, as get_stations does', async () => {
    const { remote } = await pair()
    expect(result(await call(remote, 'set_station'))).toEqual(result(await call(remote, 'get_stations')))
    expect(remote.station.snapshot.role).toBe('remote')
  })

  it('refuses where there is no account, and where nobody is signed in, in words about stations', async () => {
    const still = createTestHost()
    const signedOut = createTestHost({ server: true })
    for (const name of ['get_stations', 'set_station']) {
      const noServer = refusal(await runTool(still, name, {}, 'script'))
      expect(noServer).toContain('no account')
      const nobody = refusal(await runTool(signedOut, name, {}, 'script'))
      expect(nobody).toContain('Nobody is signed in')
      for (const said of [noServer, nobody]) {
        expect(said).toContain('station')
        // The question was about stations: what there is to save with is the session tools' to say.
        expect(said).not.toMatch(/\bsav(e|ed|ing)\b|save_session_file|new_session/)
      }
    }
  })
})

describe('set_station', () => {
  it('refuses control mode in a sentence when no other station plays', async () => {
    const main = await playing()
    const refused = refusal(await call(main, 'set_station', { mode: 'control' }))
    expect(refused).toContain('No other station plays')
    expect(main.station.snapshot).toMatchObject({ role: 'main', follows: false, engine: true })
  })

  it('enters control mode on a station beside a main station, and says where it then stands', async () => {
    const main = await playing()
    await call(main, 'set_seed', { seed: 41 })
    const phone = stations.open('phone', { name: REMOTE })
    await decided()
    expect(phone.station.snapshot.role).toBe('offered')
    const entered = result(await call(phone, 'set_station', { mode: 'control' }, 2000))
    expect(entered.station).toMatchObject({ mode: 'control', role: 'remote', mainStation: MAIN, heardOn: MAIN })
    expect(phone.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(phone.host.arrangement.snapshot.seed).toBe(41)
  })

  it('leaves control mode with alone: the station plays here again on its own piece', async () => {
    const main = await playing()
    await call(main, 'set_seed', { seed: 41 })
    const phone = stations.open('phone', { name: REMOTE })
    await decided()
    await call(phone, 'set_seed', { seed: 7 })
    await call(phone, 'set_station', { mode: 'control' }, 2000)
    expect(phone.host.arrangement.snapshot.seed).toBe(41)
    const left = result(await call(phone, 'set_station', { mode: 'alone' }))
    expect(left.station).toMatchObject({ mode: 'alone', heardOn: 'this station' })
    expect(phone.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(phone.host.arrangement.snapshot.seed).toBe(7)
    expect(main.station.snapshot.stations.some((station) => station.remote)).toBe(false)
  })

  it('asks for the person\'s word before a main station with a remote attached enters control mode', async () => {
    const { main, remote } = await pair()
    // Another station that plays: the one the main station would follow.
    const other = stations.open('ipad', { name: 'iPad' })
    await decided()
    other.station.choose('play')
    await settle()
    const asked = refusal(await call(main, 'set_station', { mode: 'control' }))
    expect(asked).toContain(REMOTE)
    expect(asked).toContain('confirmed: true')
    expect(main.station.snapshot).toMatchObject({ role: 'main', follows: false })
    expect(remote.station.snapshot.role).toBe('remote')
    // With the person's word it goes in.
    const entered = result(await call(main, 'set_station', { mode: 'control', confirmed: true }, 2000))
    expect(entered.station).toMatchObject({ mode: 'control', mainStation: 'iPad' })
    expect(main.station.snapshot.follows).toBe(true)
  })

  it('asks nothing of a main station that has no remote', async () => {
    const main = await playing()
    const other = stations.open('ipad', { name: 'iPad' })
    await decided()
    other.station.choose('play')
    await settle()
    const entered = result(await call(main, 'set_station', { mode: 'control' }, 2000))
    expect(entered.station).toMatchObject({ mode: 'control', mainStation: 'iPad' })
  })
})

describe('get_state on a remote', () => {
  it('says it is in control mode, names the main station, and tells of no audio to start', async () => {
    const { remote } = await pair()
    const state = result(await call(remote, 'get_state'))
    expect(state.station).toMatchObject({ mode: 'control', role: 'remote', name: REMOTE, mainStation: MAIN, heardOn: MAIN, stationsOpen: 2 })
    expect(state.hints.join('\n')).not.toContain('start_audio')
    expect(state.hints.join('\n')).toContain('control mode')
    expect(state.hints.join('\n')).toContain(MAIN)
  })

  it('names what is refused from a remote, as the routes table has it', async () => {
    const { remote } = await pair()
    const state = result(await call(remote, 'get_state'))
    const refused = refusedOnRemote()
    expect(state.hints.filter((hint: string) => hint.includes(refused))).toHaveLength(1)
    for (const named of ['sessions', 'the mixer', 'recording']) expect(refused).toContain(named)
  })

  it('is what get_guide and set_station point to, for what it does say', async () => {
    await playing()
    const phone = stations.open('phone', { name: REMOTE })
    await decided()
    const entered = result(await call(phone, 'set_station', { mode: 'control' }, 2000))
    const guide = result(await call(phone, 'get_guide'))
    for (const said of [entered.note, guide.station]) {
      expect(said).toContain('get_state says what is run on the main station, what is done here and what is refused')
      expect(said).not.toContain('what each tool does')
    }
  })

  it('reports the main station\'s sound, transport, history and unsaved changes', async () => {
    const { main, remote } = await pair()
    expect(result(await call(remote, 'get_state'))).toMatchObject({
      audio: 'live',
      transport: { state: 'stopped' },
      timeline: { canUndo: false },
      session: { unsavedChanges: false },
    })
    await call(main, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] })
    await call(main, 'set_transport', { state: 'playing' })
    await settle()
    // The remote's own page stands as it stood: what it says is what the main station told it.
    expect(remote.host.page.transport).toBe('stopped')
    expect(remote.host.page.session.unsaved).toBe(false)
    expect(result(await call(remote, 'get_state'))).toMatchObject({
      audio: 'live',
      transport: { state: 'playing' },
      timeline: { canUndo: true, strokes: 1 },
      session: { unsavedChanges: true },
    })
  })

  it('leaves out what the main station does not send, and one hint says which', async () => {
    const { remote } = await pair()
    const state = result(await call(remote, 'get_state'))
    for (const left of ['liveInput', 'auditioning', 'export', 'made']) expect(state, left).not.toHaveProperty(left)
    expect(state.session).not.toHaveProperty('saved')
    expect(state.transport).not.toHaveProperty('placedSec')
    const hint = state.hints.filter((each: string) => each.includes('liveInput'))
    expect(hint).toHaveLength(1)
    for (const left of ['auditioning', 'export', 'made', 'session.saved', 'transport.placedSec']) expect(hint[0]).toContain(left)
  })

  it('has a hint for a main station with a remote, and for a station that is offered control mode', async () => {
    // The state reads the engine itself, and the stand-in for a started one is not that much of an engine.
    const { main } = await pair({ silent: true })
    const there = result(await call(main, 'get_state'))
    expect(there.station).toMatchObject({ mode: 'alone', role: 'main', remotes: [REMOTE] })
    expect(there.hints.join('\n')).toContain(REMOTE)
    // Listed here is what is run here: an edit an agent makes on the remote arrives as an edit, and is in no pane of this station.
    expect(there.hints.join('\n')).toContain('a call that is run here is listed here')
    expect(there.hints.join('\n')).not.toContain('A call an agent makes there is listed')
    const other = stations.open('ipad', { name: 'iPad', silent: true })
    await decided()
    const offered = result(await call(other, 'get_state'))
    expect(offered.station).toMatchObject({ mode: 'alone', role: 'offered', offered: true, mainStation: MAIN })
    expect(offered.hints.filter((each: string) => each.includes('offered'))).toHaveLength(1)
  })

  it('says nothing of stations where the page has none', async () => {
    const host = createTestHost()
    const state = result(await runTool(host, 'get_state', {}, 'script'))
    expect(state).not.toHaveProperty('station')
  })
})

describe('a tool on a remote', () => {
  it('is sent to the main station when it sounds, and answers with what the main station answered', async () => {
    const { main, remote } = await pair()
    const answered = result(await call(remote, 'set_transport', { state: 'playing' }))
    expect(answered).toMatchObject({ state: 'playing', positionSec: 0 })
    expect(main.host.page.transport).toBe('playing')
    // Nothing ran here: the remote's own page stands as it stood.
    expect(remote.host.page.transport).toBe('stopped')
  })

  it('reads the mix off the main station\'s engine', async () => {
    const { main, remote } = await withSound()
    await callThrough(main, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] })
    const mix = result(await callThrough(remote, 'get_mix'))
    expect(mix).toEqual(result(await callThrough(main, 'get_mix')))
    expect(mix.sounds.map((sound: { soundId: number }) => sound.soundId)).toEqual([DRONE.id])
  })

  it('never answers a tool that needs audio with the sentence for audio that is off', async () => {
    const { remote } = await withSound()
    const needing = AGENT_TOOLS.filter((tool) => tool.needsAudio)
    expect(needing.length).toBeGreaterThan(20)
    for (const tool of needing) {
      const routed = toolRoute(tool.name)
      const outcome = await callThrough(remote, tool.name, SENT_ON[tool.name] ?? {})
      const said = outcome.ok ? JSON.stringify(outcome.result) : outcome.error
      expect(said, tool.name).not.toContain(AUDIO_OFF)
      expect(said, tool.name).not.toContain('start_audio')
      expect(said, tool.name).not.toContain(`${tool.name} failed`)
      // One that is the main station's alone says so by its name; one that is sent on gets past the arguments to the main station.
      if (routed?.route === 'refuse') expect(said, tool.name).toBe(refusalSentence(routed.reason, MAIN))
      else expect(said, tool.name).not.toContain('do not fit')
    }
  })

  it('refuses what is worked on the main station alone, in a sentence that names it', async () => {
    const { main, remote } = await pair()
    const before = main.host.arrangement.serialize()
    const refused: Record<string, unknown> = {
      save_session: { name: 'Evening' },
      new_session: {},
      open_session: { sessionId: 1 },
      export_audio: {},
      set_recording: { recording: true },
      set_live_input: { enabled: true },
      upload_to_soundcloud: {},
    }
    for (const [name, args] of Object.entries(refused)) {
      const said = refusal(await call(remote, name, args, 100))
      expect(said, name).toContain(MAIN)
      expect(said, name).toContain('main station')
    }
    expect(main.host.arrangement.serialize()).toBe(before)
    expect(main.host.page.recording.state).toBe('idle')
    expect(main.host.log).toEqual([])
    expect(remote.host.log).toEqual([])
  })

  it('paints here, and the main station has the strokes by the time the tool answers', async () => {
    const { main, remote } = await pair()
    let there: number | null = null
    const painted = watch(
      runTool(remote.host, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] }, 'script').then((outcome) => {
        there = main.host.arrangement.strokes.length
        return outcome
      }),
    )
    await settle()
    expect(result(painted.value!).painted).toHaveLength(1)
    expect(there).toBe(1)
    expect(main.host.arrangement.strokes.map((stroke) => stroke.sampleId)).toEqual([DRONE.id])
    // It ran here: nothing was sent on as a call.
    expect(stations.line.relayed.filter(({ message }) => message.body.kind === 'call')).toHaveLength(0)
  })

  it('answers for the folder this app watches here, and says whose local sounds are listed meanwhile', async () => {
    const { remote } = await pair()
    const watching = { folder: { name: 'Recordings', path: '/Users/someone/Recordings' }, files: [], error: null, more: 0 }
    remote.host.page.watchedFolder = watching
    const said = result(await call(remote, 'set_watched_folder'))
    expect(said).toMatchObject({ desktop: true, watching: true, folder: watching.folder })
    expect(said.note).toContain('control mode')
    expect(said.note).toContain('main station')
    // The app's own, as its theme is: nothing was sent on as a call.
    expect(stations.line.relayed.filter(({ message }) => message.body.kind === 'call')).toHaveLength(0)
  })

  it('answers for this copy of the app, its own on a remote as anywhere, and has its site asked from here', async () => {
    const { remote } = await pair()
    remote.host.page.appUpdate = {
      current: { version: '0.1.0', commit: '975fef5', builtAt: null },
      canInstall: true,
      automatic: true,
      state: 'idle',
      update: null,
      error: null,
      checkedAt: null,
    }
    const said = result(await call(remote, 'set_app_update', { check: true }))
    expect(said).toMatchObject({ updater: true, state: 'current', thisCopy: { name: 'Ambient Town 0.1.0 (975fef5)' } })
    expect(remote.host.log).toContain('check for app update')
    // A remote's state says it too: the update is this copy's, not the main station's.
    expect(result(await call(remote, 'get_state')).appUpdate).toMatchObject({ updater: true, state: 'current' })
    expect(stations.line.relayed.filter(({ message }) => message.body.kind === 'call')).toHaveLength(0)
  })

  it('says so when the main station did not take the edit a tool made here', async () => {
    const { main, remote } = await pair()
    await call(main, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] })
    const [stroke] = main.host.arrangement.strokes
    // The stroke is removed on the main station while the remote, which has not heard of that yet, moves it.
    stations.line.set({ delayMs: 50 })
    const removed = watch(runTool(main.host, 'remove_strokes', { strokeIds: [stroke.id] }, 'script'))
    const moved = watch(runTool(remote.host, 'update_strokes', { updates: [{ strokeId: stroke.id, startSec: 8 }] }, 'script'))
    await settle(2000)
    expect(removed.value).toMatchObject({ ok: true })
    const said = refusal(moved.value!)
    expect(said).toContain(MAIN)
    expect(said).toContain('did not take')
    expect(main.host.arrangement.strokes).toHaveLength(0)
    expect(remote.host.arrangement.strokes).toHaveLength(0)
  })

  it('lays the sound as it is listed, whatever Vary is set to', async () => {
    const { main, remote } = await pair()
    remote.host.setVary({ chords: 100, speed: 100, pattern: 100, touch: 100 })
    result(await call(remote, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }, { soundId: DRONE.id, startSec: 8 }] }))
    expect(main.host.arrangement.strokes).toHaveLength(2)
    for (const stroke of main.host.arrangement.strokes) expect(stroke.variant).toBeUndefined()
  })

  it('says that Vary is off here when set_brush is given it, and only then', async () => {
    const { main, remote } = await pair()
    const set = result(await call(remote, 'set_brush', { vary: { chords: 50 } }))
    expect(set.vary).toMatchObject({ chords: 50 })
    expect(set.note).toContain('Vary is off on a station in control mode')
    expect(set.note).toContain('as it is listed')
    // Asked for the size alone, it has nothing to say of Vary; and a station that plays varies as it is set.
    expect(result(await call(remote, 'set_brush', { rows: 2 }))).not.toHaveProperty('note')
    expect(result(await call(main, 'set_brush', { vary: { chords: 50 } }))).not.toHaveProperty('note')
    // Nor does the tool promise a remote what only a station that plays does.
    expect(AGENT_TOOLS.find((tool) => tool.name === 'set_brush')?.description).toContain('On a station in control mode Vary is off')
  })

  it('refuses to paint with a sound of its own that the piece does not have', async () => {
    const MADE: MadeSound = {
      sampleId: MADE_SAMPLE_ID_BASE + 3,
      name: 'Quay pad',
      kind: 'pad',
      description: 'Four held notes.',
      patch: PRESETS[0],
      notes: [{ note: 57, atSec: 0, durSec: 10, gain: 0.7 }],
      source: null,
      durationSec: 12,
      skipSec: 2,
      loopCrossfadeSec: 1.5,
      fadeOutSec: 0,
      peakDb: -3,
    }
    const { main, remote } = await pair()
    remote.host.made.saveSound(MADE)
    for (const [name, args] of Object.entries({
      add_strokes: { strokes: [{ soundId: MADE.sampleId, startSec: 0 }] },
      propose_strokes: { strokes: [{ soundId: MADE.sampleId, startSec: 0 }] },
      set_brush: { soundId: MADE.sampleId },
      set_hand: { slot: 'pad', soundId: MADE.sampleId },
      add_cue: { soundId: MADE.sampleId },
    })) {
      const said = refusal(await call(remote, name, args))
      expect(said, name).toContain('made on this station')
      expect(said, name).toContain(MAIN)
    }
    expect(main.host.arrangement.strokes).toHaveLength(0)
    expect(remote.host.arrangement.strokes).toHaveLength(0)
    expect(remote.host.proposals.snapshot.waiting).toHaveLength(0)
    expect(remote.host.page.brush).toBeNull()
    expect(main.host.arrangement.snapshot.perform.cues).toHaveLength(0)
    // And it is not listed among the sounds to paint with, where the factory sounds are.
    const listed = result(await call(remote, 'list_sounds', { limit: 200 })).sounds.map((sound: { soundId: number }) => sound.soundId)
    expect(listed).not.toContain(MADE.sampleId)
    expect(listed).toContain(DRONE.id)
    expect(result(await call(remote, 'list_sounds', { source: 'made' })).total).toBe(0)
  })

  it('reports the undo steps the main station says the call left there', async () => {
    const { main, remote } = await pair()
    // The main station's history has steps of its own already, so its numbers are not the ones a history here would give.
    await call(main, 'set_seed', { seed: 3 })
    await call(main, 'set_seed', { seed: 4 })
    const before = main.host.arrangement.undoSteps
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    result(await call(remote, 'set_start', { another: true }))
    stop()
    const left = main.host.arrangement.undoSteps.filter((step) => !before.includes(step))
    expect(left).toHaveLength(1)
    expect(heard.find((activity) => activity.caller === 'script')?.steps).toEqual(left)
    expect(remote.host.arrangement.undoSteps).not.toContain(left[0])
  })

  it('reports no steps for an edit made here: the history is the main station\'s', async () => {
    const { main, remote } = await pair()
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    result(await call(remote, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] }))
    stop()
    expect(main.host.arrangement.undoSteps).toHaveLength(1)
    expect(heard.map(({ tool, steps }) => ({ tool, steps }))).toEqual([{ tool: 'add_strokes', steps: undefined }])
  })

  it('answers start_audio at once, with the audio of the main station and no engine to wait for', async () => {
    const { remote } = await pair()
    const answered = result(await call(remote, 'start_audio', {}, 100))
    expect(answered.audio).toBe('live')
    expect(answered.note).toContain('control mode')
    expect(answered.note).toContain(MAIN)
  })

  it('answers in a sentence, and at once, while its line is down', async () => {
    const { main, remote } = await pair()
    stations.line.cut('phone')
    const said = refusal(await call(remote, 'set_transport', { state: 'playing' }, 100))
    expect(said).toContain('line')
    expect(said).toContain(MAIN)
    // A letting go is kept for when the line is back, and the answer does not wait for that.
    const kept = refusal(await call(remote, 'note_off', {}, 4000))
    expect(kept).toContain('line')
    expect(kept).toContain('kept')
    expect(main.host.page.transport).toBe('stopped')
  })

  it('waits three seconds, once, for the main station to answer an edit made while the line is down', async () => {
    const { main, remote } = await pair()
    stations.line.cut('phone')
    const began = Date.now()
    let took = -1
    const painted = watch(
      runTool(remote.host, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] }, 'script').then((outcome) => {
        took = Date.now() - began
        return outcome
      }),
    )
    await settle(2900)
    expect(painted.value).toBeUndefined()
    await settle(400)
    expect(result(painted.value!).painted).toHaveLength(1)
    expect(took).toBeGreaterThanOrEqual(3000)
    expect(took).toBeLessThan(3300)
    // The main station is known not to answer: what is asked next does not wait for it again.
    result(await call(remote, 'get_state', {}, 100))
    result(await call(remote, 'set_seed', { seed: 12 }, 100))
    // The edits are kept, and reach the main station when the line is back.
    expect(main.host.arrangement.strokes).toHaveLength(0)
    stations.line.restore('phone')
    await settle(3000)
    expect(main.host.arrangement.strokes).toHaveLength(1)
    expect(main.host.arrangement.snapshot.seed).toBe(12)
    // And an edit made after that is waited for as before.
    let there = -1
    const again = watch(
      runTool(remote.host, 'set_seed', { seed: 13 }, 'script').then((outcome) => {
        there = main.host.arrangement.snapshot.seed
        return outcome
      }),
    )
    await settle()
    expect(again.value).toMatchObject({ ok: true })
    expect(there).toBe(13)
  })

  it('answers in a sentence when its main station has gone, and takes no edit', async () => {
    const { remote } = await pair()
    stations.line.cut('mac')
    stations.line.gone('mac')
    await settle()
    expect(remote.station.snapshot.role).toBe('waiting')
    expect(refusal(await call(remote, 'set_transport', { state: 'playing' }, 100))).toContain('main station is not there')
    const edit = refusal(await call(remote, 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] }))
    expect(edit).toContain('not kept')
    expect(remote.host.arrangement.strokes).toHaveLength(0)
    const state = result(await call(remote, 'get_state'))
    expect(state.station).toMatchObject({ mode: 'control', role: 'waiting', heardOn: null })
    expect(state.hints.join('\n')).not.toContain('start_audio')
  })
})

describe('the main station, asked by another station', () => {
  it('refuses a call put on the line for a tool a remote refuses or runs itself, and changes nothing', async () => {
    const { main, remote } = await pair()
    const before = main.host.arrangement.serialize()
    const { commands } = remote.station.snapshot.remote!
    const sent = {
      set_recording: { recording: true },
      save_session: { name: 'Evening' },
      open_session: { sessionId: 1 },
      new_session: {},
      // One a remote runs itself.
      add_strokes: { strokes: [{ soundId: DRONE.id, startSec: 0 }] },
      set_theme: { theme: 'paper' },
    }
    for (const [name, args] of Object.entries(sent)) {
      const answered = watch(commands.call(name, args, 'agent'))
      await settle(100)
      expect(refusal(answered.value!), name).toContain(`does not run ${name} for another station`)
    }
    expect(main.host.arrangement.serialize()).toBe(before)
    expect(main.host.page.recording.state).toBe('idle')
    expect(main.host.page.scheme).toBe('graphite')
    expect(main.host.log).toEqual([])
    expect(stations.line.relayed.filter(({ message }) => message.body.kind === 'ack')).toHaveLength(0)
  })

  it('lists an agent\'s call under the station\'s name, and not what a person pressed there', async () => {
    const { remote } = await pair()
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    const pressed = watch(remote.station.snapshot.remote!.commands.call('set_transport', { state: 'playing' }))
    await settle()
    expect(pressed.value).toMatchObject({ ok: true })
    expect(heard).toEqual([])
    result(await call(remote, 'set_transport', { state: 'stopped' }))
    stop()
    // Once on the main station, under the station's name, and once on the remote where the agent is.
    expect(heard.map(({ caller, agent, tool }) => ({ caller, agent, tool }))).toEqual([
      { caller: 'station', agent: REMOTE, tool: 'set_transport' },
      { caller: 'script', agent: undefined, tool: 'set_transport' },
    ])
  })

  it('says of audio that has not started that it is the main station\'s, to a station that asked', async () => {
    const { remote } = await pair({ silent: true })
    for (const [name, args] of Object.entries({ set_transport: { state: 'playing' }, get_mix: {}, scatter_hand: {}, go_to_scene: { scene: 1 } })) {
      const outcome = await call(remote, name, args, 100)
      const said = outcome.ok ? JSON.stringify(outcome.result) : outcome.error
      expect(said, name).not.toContain('start_audio')
    }
    expect(refusal(await call(remote, 'get_mix', {}, 100))).toContain('audio of the main station')
  })

  it('plays a note a station sends without waiting for the packs', async () => {
    const { main, remote } = await pair()
    // The packs are on their way and do not arrive.
    const sounds = await import('@/audio/factory-sounds')
    const presets = await import('@/audio/factory-packs')
    vi.spyOn(sounds, 'soundPacksArrived').mockReturnValue(false)
    vi.spyOn(sounds, 'loadSoundPacks').mockReturnValue(new Promise<never>(() => {}))
    vi.spyOn(presets, 'loadPacks').mockReturnValue(new Promise<never>(() => {}))
    const { commands } = remote.station.snapshot.remote!
    const key = watch(commands.call('note_on', { notes: [60] }))
    const other = watch(commands.call('set_transport', { state: 'playing' }))
    await settle(100)
    expect(key.value).toMatchObject({ ok: true })
    expect(main.host.log).toContain('note on 60')
    const up = watch(commands.call('note_off', { notes: [60] }))
    await settle(100)
    expect(up.value).toMatchObject({ ok: true })
    // Any other call waits for them, as it does for an agent on the main station itself.
    expect(other.value).toBeUndefined()
    expect(main.host.page.transport).toBe('stopped')
  })
})

describe('a turn of the agent window in flight', () => {
  const asks = (...calls: WireToolCall[]): TurnReply => ({ message: { role: 'assistant', tool_calls: calls } })
  const says = (content: string): TurnReply => ({ message: { role: 'assistant', content } })
  const toolCall = (id: string, name: string, args: Record<string, unknown> = {}): WireToolCall => ({ id, name, arguments: args })

  /** The model, scripted: each request gets the next reply, once what `before` it has been done on the page. */
  function scripted(...replies: { before?: () => Promise<unknown>; reply: TurnReply }[]): SendTurn {
    return async () => {
      const next = replies.length > 1 ? replies.shift()! : replies[0]
      await next.before?.()
      return next.reply
    }
  }

  /** What the tools answered in a conversation, each as the model read it. */
  const answers = (messages: readonly WireMessage[]) =>
    messages.flatMap((message) => (message.role === 'tool' ? [JSON.parse(message.content) as Record<string, any>] : []))

  /** Resolves once the station holds another piece than it did: it has entered control mode, or left it. */
  const moved = (on: TestStation) => {
    const { follows } = on.station.snapshot
    return new Promise<void>((resolve) => {
      const stop = on.station.onChange(() => {
        if (on.station.snapshot.follows === follows) return
        stop()
        resolve()
      })
    })
  }

  it('gets one refusal that says so when the station enters control mode under it, and goes on from there', async () => {
    const main = await playing()
    // What the person says goes to the model with the state, which reads the engine itself: this station has none yet.
    const phone = stations.open('phone', { name: REMOTE, silent: true })
    await decided()
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    const chat = new AgentChat({
      host: () => phone.host,
      send: scripted(
        {
          // The person presses Control mode while the model writes its answer.
          before: () => {
            const entered = moved(phone)
            phone.station.choose('control')
            return entered
          },
          reply: asks(
            toolCall('1', 'add_strokes', { strokes: [{ soundId: DRONE.id, startSec: 0 }] }),
            toolCall('2', 'set_seed', { seed: 5 }),
          ),
        },
        { reply: asks(toolCall('3', 'set_seed', { seed: 9 })) },
        { reply: says('Done.') },
      ),
    })
    const turn = watch(chat.ask('Paint a drone', new AbortController().signal, () => {}))
    await settle(2000)
    stop()
    expect(turn.value).toBe('answered')
    const [first, second, third] = answers(chat.messages)
    // Neither call of the message written for the piece that was on the field is run: the first would have painted the wrong piece.
    for (const refused of [first, second]) {
      expect(refused.error).toContain('Not run')
      expect(refused.error).toContain('entered control mode')
      expect(refused.error).toContain(MAIN)
    }
    expect(main.host.arrangement.strokes).toHaveLength(0)
    // The next message is the agent's answer to that, and runs.
    expect(third).not.toHaveProperty('error')
    expect(heard.map((activity) => activity.tool)).toEqual(['set_seed'])
    expect(main.host.arrangement.snapshot.seed).toBe(9)
  })

  it('gets one when the station leaves control mode under it', async () => {
    const { main, remote } = await pair()
    const chat = new AgentChat({
      host: () => remote.host,
      send: scripted(
        {
          before: () => {
            const left = moved(remote)
            remote.station.choose('play')
            return left
          },
          reply: asks(toolCall('1', 'set_seed', { seed: 5 })),
        },
        { reply: says('Done.') },
      ),
    })
    const turn = watch(chat.ask('Another seed', new AbortController().signal, () => {}))
    await settle(2000)
    expect(turn.value).toBe('answered')
    const [refused] = answers(chat.messages)
    expect(refused.error).toContain('Not run')
    expect(refused.error).toContain('left control mode')
    expect(remote.host.arrangement.snapshot.seed).not.toBe(5)
    expect(main.host.arrangement.snapshot.seed).not.toBe(5)
  })

  it('is not refused for the station it switched itself', async () => {
    await playing()
    const phone = stations.open('phone', { name: REMOTE, silent: true })
    await decided()
    const chat = new AgentChat({
      host: () => phone.host,
      send: scripted(
        { reply: asks(toolCall('1', 'set_station', { mode: 'control' }), toolCall('2', 'get_stations')) },
        { reply: says('Done.') },
      ),
    })
    const turn = watch(chat.ask('Control mode, please', new AbortController().signal, () => {}))
    await settle(3000)
    expect(turn.value).toBe('answered')
    const [switched, read] = answers(chat.messages)
    expect(switched.station).toMatchObject({ mode: 'control' })
    expect(read.station).toMatchObject({ mode: 'control', mainStation: MAIN })
  })

  const DRONE_STROKE = { strokes: [{ soundId: DRONE.id, startSec: 0 }] }

  it('gets one for the calls of its message still to run when the person switches the station while one of them runs', async () => {
    const main = await playing()
    const phone = stations.open('phone', { name: REMOTE, silent: true })
    await decided()
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    /** The calls the window was told are to come, each time it was told. */
    const shown: string[][] = []
    const chat = new AgentChat({
      host: () => phone.host,
      send: scripted(
        {
          reply: asks(
            toolCall('1', 'propose_strokes', DRONE_STROKE),
            // Waits for the person's answer to the proposal, which is when they may well touch something else.
            toolCall('2', 'list_proposals', { waitSec: 10 }),
            toolCall('3', 'add_strokes', DRONE_STROKE),
            toolCall('4', 'set_seed', { seed: 5 }),
          ),
        },
        { reply: asks(toolCall('5', 'set_seed', { seed: 9 })) },
        { reply: says('Done.') },
      ),
    })
    const turn = watch(
      chat.ask('Suggest a drone, then paint it', new AbortController().signal, (event) => {
        if (event.type === 'calls') shown.push(event.calls.map((each) => each.name))
      }),
    )
    await settle(2000)
    expect(heard.map((activity) => activity.tool)).toEqual(['propose_strokes'])
    // The person presses Control mode while the agent waits for them.
    expect(phone.station.choose('control')).toEqual({ ok: true })
    await settle(15_000)
    stop()
    expect(turn.value).toBe('answered')
    const [proposed, waited, painted, seeded, after] = answers(chat.messages)
    expect(proposed).not.toHaveProperty('error')
    expect(waited).not.toHaveProperty('error')
    // What the message still had to run was written for the piece that was on the field: none of it reaches the main station's.
    for (const refused of [painted, seeded]) {
      expect(refused.error).toContain('Not run')
      expect(refused.error).toContain('entered control mode')
      expect(refused.error).toContain(MAIN)
    }
    expect(main.host.arrangement.strokes).toHaveLength(0)
    expect(main.host.arrangement.snapshot.seed).not.toBe(5)
    // The next message is written knowing, and runs.
    expect(after).not.toHaveProperty('error')
    expect(heard.map((activity) => activity.tool)).toEqual(['propose_strokes', 'list_proposals', 'set_seed'])
    expect(main.host.arrangement.snapshot.seed).toBe(9)
    // And the window is not left showing a call that will not run: it is told that none of those is still to come.
    expect(shown).toEqual([['propose_strokes', 'list_proposals', 'add_strokes', 'set_seed'], [], ['set_seed']])
  })

  it('gets one for its next message when the switch came while the last call of a message ran', async () => {
    const main = await playing()
    const phone = stations.open('phone', { name: REMOTE, silent: true })
    await decided()
    const chat = new AgentChat({
      host: () => phone.host,
      send: scripted(
        { reply: asks(toolCall('1', 'propose_strokes', DRONE_STROKE), toolCall('2', 'list_proposals', { waitSec: 10 })) },
        { reply: asks(toolCall('3', 'add_strokes', DRONE_STROKE)) },
        { reply: asks(toolCall('4', 'set_seed', { seed: 9 })) },
        { reply: says('Done.') },
      ),
    })
    const turn = watch(chat.ask('Suggest a drone, then paint it', new AbortController().signal, () => {}))
    await settle(2000)
    expect(phone.station.choose('control')).toEqual({ ok: true })
    await settle(15_000)
    expect(turn.value).toBe('answered')
    const [, , painted, seeded] = answers(chat.messages)
    expect(painted.error).toContain('Not run')
    expect(painted.error).toContain('entered control mode')
    expect(main.host.arrangement.strokes).toHaveLength(0)
    expect(seeded).not.toHaveProperty('error')
    expect(main.host.arrangement.snapshot.seed).toBe(9)
  })
})

describe('an agent outside the agent window, when another piece takes the field under it', () => {
  const STROKE = { strokes: [{ soundId: DRONE.id, startSec: 0 }] }

  /** A station that plays its own piece beside a main station, where an agent from outside has begun to work. */
  async function atWork(): Promise<{ main: TestStation; phone: TestStation }> {
    const main = await playing()
    const phone = stations.open('phone', { name: REMOTE })
    await decided()
    result(await call(phone, 'set_seed', { seed: 7 }))
    return { main, phone }
  }

  /** The person presses Control mode on a station, and the main station's piece takes its field. */
  async function personEnters(on: TestStation): Promise<void> {
    expect(on.station.choose('control')).toEqual({ ok: true })
    await settle()
    expect(on.station.snapshot.follows).toBe(true)
  }

  it('is refused once, in the sentence the agent window gets, on its first call that changes something, and its next one runs', async () => {
    const { main, phone } = await atWork()
    await personEnters(phone)
    const said = refusal(await call(phone, 'add_strokes', STROKE))
    expect(said).toMatch(/^Not run: the piece on the field was replaced/)
    expect(said).toContain('entered control mode')
    expect(said).toContain(MAIN)
    expect(said).toContain('get_state')
    expect(main.host.arrangement.strokes).toHaveLength(0)
    expect(phone.host.arrangement.strokes).toHaveLength(0)
    // Told once: the call after that is made knowing.
    expect(result(await call(phone, 'add_strokes', STROKE)).painted).toHaveLength(1)
    expect(main.host.arrangement.strokes).toHaveLength(1)
  })

  it('is never refused a call that only reads, and reading the piece does not use the refusal up', async () => {
    const { main, phone } = await atWork()
    await personEnters(phone)
    result(await call(phone, 'list_strokes'))
    result(await call(phone, 'get_guide'))
    expect(refusal(await call(phone, 'set_seed', { seed: 9 }))).toContain('Not run')
    expect(main.host.arrangement.snapshot.seed).not.toBe(9)
  })

  it.each(['get_state', 'get_stations'])('is not refused once it has read where this station now stands (%s)', async (read) => {
    const { main, phone } = await atWork()
    await personEnters(phone)
    result(await call(phone, read))
    result(await call(phone, 'set_seed', { seed: 9 }))
    expect(main.host.arrangement.snapshot.seed).toBe(9)
    // Told by what it read, and of that switch only: the next one is a surprise again.
    expect(phone.station.choose('alone')).toEqual({ ok: true })
    await settle()
    expect(refusal(await call(phone, 'set_seed', { seed: 11 }))).toContain('left control mode')
  })

  it('is refused once when the station leaves control mode', async () => {
    const { main, remote } = await pair()
    result(await call(remote, 'set_seed', { seed: 5 }))
    expect(main.host.arrangement.snapshot.seed).toBe(5)
    // The person presses Play here.
    remote.station.choose('play')
    await settle()
    expect(remote.station.snapshot.follows).toBe(false)
    const said = refusal(await call(remote, 'set_seed', { seed: 9 }))
    expect(said).toContain('Not run')
    expect(said).toContain('left control mode')
    expect(remote.host.arrangement.snapshot.seed).not.toBe(9)
    result(await call(remote, 'set_seed', { seed: 9 }))
    expect(remote.host.arrangement.snapshot.seed).toBe(9)
    expect(main.host.arrangement.snapshot.seed).toBe(5)
  })

  it('is refused once when the station moves to another main station', async () => {
    const { main, remote } = await pair()
    const other = stations.open('ipad', { name: 'iPad' })
    await decided()
    other.station.choose('play')
    await settle()
    result(await call(remote, 'set_seed', { seed: 5 }))
    expect(main.host.arrangement.snapshot.seed).toBe(5)
    // The main station goes for good: once its place is no longer kept, the remote follows the other station that plays.
    stations.line.cut('mac')
    stations.line.gone('mac')
    await settle(CLAIM_KEPT_MS + 5000)
    expect(remote.station.snapshot).toMatchObject({ role: 'remote', follows: true, main: { name: 'iPad' } })
    const said = refusal(await call(remote, 'set_seed', { seed: 9 }))
    expect(said).toContain('Not run')
    expect(said).toContain('another main station')
    expect(said).toContain('iPad')
    expect(other.host.arrangement.snapshot.seed).not.toBe(9)
    result(await call(remote, 'set_seed', { seed: 9 }))
    expect(other.host.arrangement.snapshot.seed).toBe(9)
  })

  it('is not told of another piece while its main station is gone and none has taken its place: the field holds the piece it had', async () => {
    const { remote } = await pair()
    result(await call(remote, 'set_seed', { seed: 5 }))
    stations.line.cut('mac')
    stations.line.gone('mac')
    await settle(CLAIM_KEPT_MS + 5000)
    expect(remote.station.snapshot).toMatchObject({ role: 'waiting', follows: true, main: null })
    const said = refusal(await call(remote, 'set_seed', { seed: 9 }))
    expect(said).not.toContain('Not run')
    expect(said).toContain('main station is not there')
  })

  it('is not refused its very first call: it has seen no field', async () => {
    const { main, phone } = await atWork()
    await personEnters(phone)
    // Two that come only now: one over WebMCP, and one over the bridge under a name of its own.
    result(await callAs('webmcp', phone, 'set_seed', { seed: 11 }))
    expect(main.host.arrangement.snapshot.seed).toBe(11)
    result(await callAs('bridge', phone, 'set_seed', { seed: 12 }, 600, 'Codex'))
    expect(main.host.arrangement.snapshot.seed).toBe(12)
    // The script that was at work before the switch is told, whoever else has called since.
    expect(refusal(await call(phone, 'set_seed', { seed: 13 }))).toContain('Not run')
    expect(main.host.arrangement.snapshot.seed).toBe(12)
  })

  it('keeps two agents that come over the bridge apart by their names', async () => {
    const main = await playing()
    const phone = stations.open('phone', { name: REMOTE })
    await decided()
    result(await callAs('bridge', phone, 'set_seed', { seed: 7 }, 600, 'Claude Code'))
    await personEnters(phone)
    result(await callAs('bridge', phone, 'set_seed', { seed: 11 }, 600, 'Codex'))
    expect(refusal(await callAs('bridge', phone, 'set_seed', { seed: 12 }, 600, 'Claude Code'))).toContain('Not run')
    expect(main.host.arrangement.snapshot.seed).toBe(11)
  })

  it('does not refuse what a station asks for: a press on a remote, run as a tool call', async () => {
    const { main, phone } = await atWork()
    const before = watch(runStationTool(phone.host, 'set_seed', { seed: 3 }, { name: 'iPad', by: 'person' }))
    await settle()
    expect(before.value?.outcome).toMatchObject({ ok: true })
    await personEnters(phone)
    for (const by of ['person', 'agent'] as const) {
      const after = watch(runStationTool(phone.host, 'set_seed', { seed: by === 'person' ? 4 : 6 }, { name: 'iPad', by }))
      await settle()
      expect(after.value?.outcome, by).toMatchObject({ ok: true })
    }
    expect(main.host.arrangement.snapshot.seed).toBe(6)
  })

  it('is not refused for the station it switched itself', async () => {
    const { main, phone } = await atWork()
    expect(result(await call(phone, 'set_station', { mode: 'control' }, 2000)).station).toMatchObject({ mode: 'control' })
    expect(result(await call(phone, 'add_strokes', STROKE)).painted).toHaveLength(1)
    expect(main.host.arrangement.strokes).toHaveLength(1)
    expect(result(await call(phone, 'set_station', { mode: 'alone' })).station).toMatchObject({ mode: 'alone' })
    result(await call(phone, 'set_seed', { seed: 8 }))
    expect(phone.host.arrangement.snapshot.seed).toBe(8)
  })
})

describe('what an agent does on a station, counted as something done there', () => {
  /** A browser remembered as a remote that opens while no station plays: it plays its own piece until one does. */
  async function remembered(): Promise<TestStation> {
    const phone = stations.open('phone', { name: REMOTE, choice: 'control' })
    await decided()
    expect(phone.station.snapshot.role).toBe('alone-unclaimed')
    return phone
  }

  /** Another station opens, and plays. */
  async function mainOpens(): Promise<void> {
    const main = stations.open('mac', { name: MAIN })
    await decided()
    expect(main.station.snapshot.role).toBe('main')
  }

  it.each(['script', 'webmcp', 'bridge', 'window'] as const)(
    'offers control mode in place of putting the piece aside, once a call from %s has changed something',
    async (caller) => {
      const phone = await remembered()
      result(await callAs(caller, phone, 'set_seed', { seed: 7 }))
      await mainOpens()
      // As after a press of the person's own: the piece the agent worked on stays on the field, and the offer asks.
      expect(phone.station.snapshot).toMatchObject({ role: 'offered', follows: false })
      expect(phone.host.arrangement.snapshot.seed).toBe(7)
    },
  )

  it('puts the piece aside unasked after calls that only read, or that came to nothing', async () => {
    const phone = await remembered()
    result(await call(phone, 'list_strokes'))
    refusal(await call(phone, 'set_seed', { seed: 'seven' }))
    refusal(await call(phone, 'update_strokes', { updates: [{ strokeId: 'none', startSec: 1 }] }))
    await mainOpens()
    expect(phone.station.snapshot).toMatchObject({ role: 'remote', follows: true })
  })

  it('is what the hint of get_state says of a browser remembered as a remote', async () => {
    // The state reads the engine itself, and the stand-in for a started one is not that much of an engine.
    const phone = stations.open('phone', { name: REMOTE, choice: 'control', silent: true })
    await decided()
    const state = result(await call(phone, 'get_state'))
    expect(state.station).toMatchObject({ role: 'alone-unclaimed' })
    const hint = state.hints.filter((each: string) => each.includes('remembered as a remote'))
    expect(hint).toHaveLength(1)
    expect(hint[0]).toContain('a call of an agent\'s that changed something')
  })

  it('does not count what a station asked for', async () => {
    const phone = await remembered()
    const ran = watch(runStationTool(phone.host, 'set_seed', { seed: 3 }, { name: 'iPad', by: 'agent' }))
    await settle()
    expect(ran.value?.outcome).toMatchObject({ ok: true })
    await mainOpens()
    expect(phone.station.snapshot).toMatchObject({ role: 'remote', follows: true })
  })
})
