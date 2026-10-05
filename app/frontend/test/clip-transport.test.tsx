// @vitest-environment jsdom
//
// What is pressed on a remote, as the page's hooks see it: Play, a place for
// the playhead, a key, a scene, a dial, the chords and a step taken back go
// to the main station, and the remote shows what that station then says of
// itself. The main station is a station over the tools' test page, the
// remote a page of the hooks `index.tsx` puts together, and the line between
// them is the one the tests keep in memory.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render, renderHook } from '@testing-library/react'
import { useRef, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { emptyPerformSet, type ControlSurface, type Score } from '@kieranklaassen/live-mix'

import { createTestHost, memoryStorage, type TestHost } from '@/agent/testing'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { NoteRouter } from '@/audio/play-tools'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { HAND_KINDS, HAND_STORAGE_KEY, Hand } from '@/pages/live/focus-hand'
import { soundTrack } from '@/pages/live/perform'
import type { FactorySampleItem } from '@/pages/live/sample-browser'
import {
  keyRefusedLine,
  lineDownPressLine,
  mainAudioNote,
  mainGoneNote,
  soundRefusedLine,
  takeBackRefusedLine,
} from '@/pages/live/station-words'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useChords } from '@/pages/live/use-chords'
import { useClipTransport } from '@/pages/live/use-clip-transport'
import { usePerform } from '@/pages/live/use-perform'
import {
  useRemoteBrush,
  useRemoteHand,
  useRemotePresses,
  useRemoteSounds,
  useRemoteTransport,
  useSeenStation,
  useTempoArrived,
  type RemoteSounds,
} from '@/pages/live/use-remote-presses'
import { useStation, useStationSwitches, type PageStation } from '@/pages/live/use-station'
import { createValueStore } from '@/pages/live/value-store'
import { HELD_AGAIN_MS } from '@/station/commands'
import { testStroke } from '@/station/piece-testing'
import { BEAT_MS, ROSTER_WAIT_MS } from '@/station/roster'
import { Station } from '@/station/station'
import { STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.restoreAllMocks()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

const MAIN = 'Mac app'

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

const NO_COLOURS: ReadonlyMap<number, number> = new Map()
const NO_SURFACES: readonly ControlSurface[] = []
const noKind = () => null
/** The chord player's timer, for a page whose chords are never left to run. */
const NO_TICKS = { set: () => 0, clear: () => {} }

const ids = (arrangement: Arrangement) => arrangement.strokes.map((stroke) => stroke.id)

/** The main station: the tools' test page, its station, and its timeline as a transport would run it. */
interface Main {
  station: Station
  host: TestHost
  arrangement: Arrangement
  /** How far its timeline has run by now. */
  elapsedSec(): number
  /** What the test page was asked to sound, in order. */
  notes(): string[]
}

/** A remote: a page of hooks, with what the tests read off it. */
interface Remote {
  /** Every line said in passing, in order. */
  said: string[]
  /** What this page sounded itself, or stopped itself. */
  log: string[]
  /** The hooks' results as the last render had them. */
  now: {
    arrangement: Arrangement
    station: PageStation
    presses: ReturnType<typeof useRemotePresses>
    perform: ReturnType<typeof usePerform>
    chords: ReturnType<typeof useChords>
    clip: ReturnType<typeof useClipTransport>
    timeline: ReturnType<typeof useRemoteTransport>
    noteRouter: NoteRouter
  }
}

describe('what is pressed on a remote', () => {
  let line: TestLine
  let mains: { station: Station; stop: () => void }[]

  /** Lets the line deliver, the main station say its status, and every render and frame that follows be made. */
  const settle = (ms = 600) => act(async () => void (await vi.advanceTimersByTimeAsync(ms)))

  beforeEach(() => {
    vi.useFakeTimers({
      toFake: ['setTimeout', 'clearTimeout', 'setInterval', 'clearInterval', 'Date', 'performance', 'requestAnimationFrame', 'cancelAnimationFrame'],
    })
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    mains = []
  })

  afterEach(() => {
    cleanup()
    for (const { station, stop } of mains) {
      stop()
      station.close()
    }
    vi.unstubAllGlobals()
  })

  function mainStation(id = 'a', name = MAIN): Main {
    const host = createTestHost({ engine: STARTED })
    const session = memoryStorage()
    session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    // The test page's timeline stands where it was put: this runs it on by the clock while it plays, as a transport does.
    let ran: { at: number; from: number } | null = null
    const reading = () => {
      const { transport: state, elapsedSec, pass, tapeSpeed: rate } = host.page
      if (state !== 'playing') {
        ran = null
        return { state, elapsedSec, pass, rate, loop: true }
      }
      if (!ran || ran.from !== elapsedSec) ran = { at: Date.now(), from: elapsedSec }
      return { state, elapsedSec: elapsedSec + ((Date.now() - ran.at) / 1000) * rate, pass, rate, loop: true }
    }
    const station = new Station({
      line: { join: (as) => line.join(as) },
      arrangement: host.arrangement,
      host: () => host,
      looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
      about: { name, kind: 'app', build: LIVE_MIX_REF, engineReady: true, packs: [], library: false },
      local: memoryStorage(),
      session,
      wakes: () => () => {},
      transport: reading,
      page: {
        ready: async () => {},
        own: () => ({ piece: host.arrangement.serialize(), link: null, saved: true }),
        swap: (place) => place(),
        restore: () => {},
      },
    })
    station.start()
    // As a page does after every render: what changed of its status is said.
    const saying = setInterval(() => station.changed(), 20)
    mains.push({ station, stop: () => clearInterval(saying) })
    return {
      station,
      host,
      arrangement: host.arrangement,
      elapsedSec: () => reading().elapsedSec,
      notes: () => host.log.filter((entry) => entry.startsWith('note ')),
    }
  }

  function open(id = 'b'): Remote {
    const local = memoryStorage()
    const session = memoryStorage()
    session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    const looks: ReadonlyMap<number, SoundLook> = new Map()
    const page: Remote = { said: [], log: [], now: null as unknown as Remote['now'] }
    const opener = async () => ({ join: (as: string) => line.join(as) })
    const sessions = { settled: async () => {}, marks: () => ({ link: null, saved: true }) }

    function Page() {
      const switches = useStationSwitches({ account: true, local, session })
      const { arrangement, saveNow, sounds, bpm, bars, loopEnabled, chords: chordSetup, key: scale, seed } = useArrangement(local, switches.arrangement)
      const presses = useRemotePresses({ follows: switches.arrangement.follows, say: (said) => void page.said.push(said), arrangement })
      const engineRef = useRef<LiveEngine | null>(null)
      const perform = usePerform({ arrangement, engineRef, started: false, sounds, colours: NO_COLOURS, kindOf: noKind, surfaces: NO_SURFACES, main: presses.rig })
      // The sink of the page's router: the main station's first, and else this page's own instrument.
      const [noteRouter] = useState(
        () =>
          new NoteRouter({
            noteOn: (note, _frequency, gain) => {
              if (!presses.noteOn(note, gain)) page.log.push(`note on ${note}`)
            },
            noteOff: (note) => {
              if (!presses.noteOff(note)) page.log.push(`note off ${note}`)
            },
          }),
      )
      const chords = useChords({
        setup: chordSetup,
        scale,
        seed,
        onSetupChange: (next, label) => arrangement.setChords(next, label),
        canPlay: () => true,
        now: () => 0,
        timeline: () => null,
        noteOn: (note, share) => noteRouter.start(note, share),
        noteOff: (note) => noteRouter.stop(note),
        timer: NO_TICKS,
        main: presses.chords,
      })
      const clip = useClipTransport({ engineRef, started: false, loopEnabled, bars, remote: presses.remote?.status ?? null })
      const timeline = useRemoteTransport(presses, clip)
      const tempoSeen = useTempoArrived({ remote: presses.remote !== null, bpm, moved: (before, after) => clip.retimeSaid(before / after) })
      // What `changeField` does around the piece it puts on the field.
      const changeField = (place: () => void) => {
        const back = presses.here()
        chords.tools.onPlayingChange(false)
        noteRouter.releaseLatched()
        timeline.changeTransport('stopped')
        timeline.locate(0)
        const tempoBefore = arrangement.bpm
        perform.rig.reset(0)
        back()
        place()
        if (arrangement.bpm !== tempoBefore) clip.retime(tempoBefore / arrangement.bpm)
        tempoSeen(arrangement.bpm)
      }
      const [line] = useState(() => opener)
      const station = useStation(switches, {
        line,
        arrangement,
        host: () => null,
        looks,
        sessions,
        saveNow,
        stopRecording: async () => {},
        changeField,
        restore: (score: Score) => changeField(() => arrangement.replace(score)),
        started: false,
        library: false,
        transport: () => ({ state: clip.transportRef.current, elapsedSec: clip.playhead.elapsed(), pass: clip.pass, rate: 1, loop: loopEnabled }),
        onRefused: async () => {},
      })
      useSeenStation(presses, station)
      page.now = { arrangement, station, presses, perform, chords, clip, timeline, noteRouter }
      return null
    }

    render(<Page />)
    return page
  }

  /** The main station with a piece of one stroke and two scenes, and a remote of it whose clock has been measured. */
  async function controlled() {
    const a = mainStation()
    await settle(ROSTER_WAIT_MS + 600)
    a.arrangement.commit([testStroke('theirs', 1)], 'Paint')
    const bed = soundTrack(a.arrangement.strokes[0].sampleId)
    a.arrangement.setPerform(
      {
        ...emptyPerformSet(),
        scenes: [
          { id: 'dawn', name: 'Dawn', rides: { [bed]: 1 }, dials: {} },
          { id: 'night', name: 'Night', rides: { [bed]: 0.5 }, dials: {} },
        ],
      },
      'Add scenes',
    )
    const b = open()
    await settle(ROSTER_WAIT_MS + 600)
    act(() => void b.now.station.station!.choose('control'))
    // Long enough for the piece, the status and an answer to a beat, which is what the clock is measured by.
    await settle(BEAT_MS + 600)
    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
    expect(b.now.presses.remote).not.toBeNull()
    expect(ids(b.now.arrangement)).toEqual(['theirs'])
    a.host.log.length = 0
    b.said.length = 0
    b.log.length = 0
    return { a, b }
  }

  it('sends Play to the main station and starts nothing here, and the playhead then runs from where the main station says its timeline is', async () => {
    const { a, b } = await controlled()
    act(() => b.now.timeline.changeTransport('playing'))
    // Nothing has happened yet, here or there.
    expect(a.host.page.transport).toBe('stopped')
    expect(b.now.clip.transport).toBe('stopped')
    await settle(200)
    expect(a.host.page.transport).toBe('playing')
    expect(b.now.clip.transport).toBe('playing')
    await settle(1500)
    expect(a.elapsedSec()).toBeGreaterThan(1.5)
    expect(Math.abs(b.now.clip.playhead.elapsed() - a.elapsedSec())).toBeLessThan(0.06)
    // Stop there is Stop here.
    act(() => b.now.timeline.changeTransport('stopped'))
    await settle(200)
    expect(a.host.page.transport).toBe('stopped')
    expect(b.now.clip.transport).toBe('stopped')
    expect(b.now.clip.playhead.get()).toBe(0)
    expect(b.said).toEqual([])
  })

  it('says that the main station waits for a click when Play is pressed, and keeps the playhead where its status puts it', async () => {
    const { a, b } = await controlled()
    // The main station's page has not been used yet: its browser lets it make no sound.
    a.host.page.audio = { started: true, status: 'held', error: null }
    await settle(200)
    act(() => b.now.timeline.changeTransport('playing'))
    expect(b.said).toEqual([mainAudioNote('held', MAIN).text])
    await settle(1500)
    expect(a.host.page.transport).toBe('playing')
    expect(b.now.clip.transport).toBe('playing')
    expect(b.now.clip.playhead.get()).toBe(0)
    // The click came: the playhead runs with the sound.
    a.host.page.audio = { started: true, status: 'live', error: null }
    await settle(1000)
    expect(b.now.clip.playhead.get()).toBeGreaterThan(0.5)
    expect(Math.abs(b.now.clip.playhead.elapsed() - a.elapsedSec())).toBeLessThan(0.06)
  })

  it('moves the playhead when the main station says where it put it, not when it is pressed, and the place pressed last is the one that stays', async () => {
    const { a, b } = await controlled()
    act(() => {
      b.now.timeline.locate(3)
      b.now.timeline.locate(7)
    })
    expect(b.now.clip.playhead.get()).toBe(0)
    await settle(300)
    expect(a.host.page.playheadSec).toBe(7)
    expect(b.now.clip.playhead.get()).toBe(7)
    // Space plays from where the playhead was put, there.
    act(() => b.now.timeline.playFromStart())
    await settle(200)
    expect(a.host.page.transport).toBe('playing')
    expect(b.now.clip.transport).toBe('playing')
    expect(b.now.clip.playhead.get()).toBeGreaterThanOrEqual(7)
  })

  it('goes to a pass and holds the tape on the main station, a run of speeds sent one at a time with the newest next, and lets go at once', async () => {
    const { a, b } = await controlled()
    act(() => b.now.timeline.setPass(2))
    await settle(200)
    expect(a.host.page.pass).toBe(2)
    expect(b.now.clip.pass).toBe(2)
    const sent = line.relayed.length
    const speeds = () =>
      line.relayed.slice(sent).flatMap(({ message }) => (message.body.kind === 'call' && message.body.tool === 'set_tape_speed' ? [(message.body.args as { speed: number }).speed] : []))
    let taken = false
    act(() => {
      // A hand pushing the tape says a speed every few milliseconds.
      for (const speed of [1.01, 1.02, 1.03, 1.04]) taken = b.now.timeline.setTapeSpeed(speed)
    })
    expect(taken).toBe(true)
    await settle(200)
    expect(speeds()).toEqual([1.01, 1.04])
    expect(a.host.page.tapeSpeed).toBe(1.04)
    act(() => {
      b.now.timeline.setTapeSpeed(1.05)
      b.now.timeline.setTapeSpeed(1.06)
      b.now.timeline.setTapeSpeed(1)
    })
    await settle(200)
    // The hand came off: what waited behind the speed on its way is not sent after the letting go.
    expect(speeds()).toEqual([1.01, 1.04, 1.05, 1])
    expect(a.host.page.tapeSpeed).toBe(1)
  })

  it('says in passing that the line is down and sends nothing, and that the main station is gone', async () => {
    const { a, b } = await controlled()
    line.cut('b')
    await settle(50)
    act(() => b.now.timeline.changeTransport('playing'))
    await settle(50)
    expect(b.said).toEqual([lineDownPressLine(MAIN)])
    // Undo is the main station's too: pressed with the line down it is said, and not kept for later.
    act(() => void b.now.presses.send('undo', {}))
    await settle(50)
    expect(b.said).toEqual([lineDownPressLine(MAIN), lineDownPressLine(MAIN)])
    line.restore('b')
    await settle(600)
    expect(a.host.page.transport).toBe('stopped')
    expect(ids(a.arrangement)).toEqual(['theirs'])
    // The main station's page is closed: the remote waits, and a press says so.
    b.said.length = 0
    line.gone('a')
    await settle(600)
    expect(b.now.station.snapshot?.role).toBe('waiting')
    act(() => b.now.timeline.changeTransport('playing'))
    await settle(50)
    expect(b.said).toEqual([mainGoneNote(MAIN).text])
    expect(b.now.clip.transport).toBe('stopped')
  })

  it('holds a key on the main station and lets go of it there, and sounds nothing here', async () => {
    const { a, b } = await controlled()
    act(() => b.now.noteRouter.press('keys', 60, null))
    await settle(200)
    expect(a.notes()).toEqual(['note on 60'])
    act(() => b.now.noteRouter.release('keys', 60))
    await settle(200)
    expect(a.notes()).toEqual(['note on 60', 'note off 60'])
    expect(b.log).toEqual([])
    expect(b.said).toEqual([])
  })

  it('says that the main station did not take a key it refused', async () => {
    const { a, b } = await controlled()
    // A note no instrument has: the tool refuses it.
    act(() => b.now.noteRouter.press('keys', 200, null))
    await settle(200)
    expect(a.notes()).toEqual([])
    expect(b.said).toEqual([keyRefusedLine(MAIN)])
  })

  it('goes to a scene, turns a dial and captures on the main station, and shows the performance that station says', async () => {
    const { a, b } = await controlled()
    let went = false
    act(() => {
      went = b.now.perform.rig.go('night', { quantize: 'none' })
    })
    expect(went).toBe(true)
    // Nothing is in play here until the main station says so.
    expect(b.now.perform.rig.snapshot.scene).toBeNull()
    await settle(300)
    expect(a.host.perform.snapshot.scene).toBe('night')
    expect(b.now.perform.rig.snapshot).toMatchObject({ scene: 'night', performing: true })
    expect(b.now.perform.performing).toBe(true)
    // A scene that was launched starts the timeline, there.
    expect(a.host.page.transport).toBe('playing')

    // A knob dragged: a run of values, the newest sent when the one on its way is answered.
    const sent = line.relayed.length
    act(() => {
      for (const value of [0.9, 0.8, 0.7, 0.4]) b.now.perform.rig.dial('energy', value)
    })
    await settle(300)
    const dials = line.relayed.slice(sent).flatMap(({ message }) => (message.body.kind === 'call' && message.body.tool === 'set_dial' ? [message.body.args] : []))
    expect(dials).toEqual([
      { dial: 'energy', value: 90 },
      { dial: 'energy', value: 40 },
    ])
    expect(a.host.perform.snapshot.dials.energy).toBeCloseTo(0.4)
    expect(b.now.perform.rig.snapshot.dials.energy).toBeCloseTo(0.4)

    // Capture: the scene is written to the piece there, and comes here as an edit.
    const steps = b.now.arrangement.undoSteps.length
    let captured = { id: '', name: '' }
    act(() => {
      captured = b.now.perform.capture()
    })
    expect(captured).toMatchObject({ id: 'scene-3', name: 'Scene 3' })
    expect(b.now.arrangement.snapshot.perform.scenes).toHaveLength(2)
    await settle(300)
    expect(a.arrangement.snapshot.perform.scenes.map((scene) => scene.id)).toEqual(['dawn', 'night', 'scene-3'])
    expect(b.now.arrangement.snapshot.perform.scenes.map((scene) => scene.id)).toEqual(['dawn', 'night', 'scene-3'])
    expect(b.now.arrangement.snapshot.perform.scenes[2].dials.energy).toBeCloseTo(0.4)
    expect(b.now.perform.rig.snapshot.scene).toBe('scene-3')
    // The edit was the main station's: this station made no step of its own.
    expect(b.now.arrangement.undoSteps).toHaveLength(steps)
    expect(b.said).toEqual([])
  })

  it('starts the chords on the main station and shows them playing when that station says so', async () => {
    const { a, b } = await controlled()
    act(() => b.now.chords.tools.onPlayingChange(true))
    expect(b.now.chords.tools.playing).toBe(false)
    await settle(300)
    expect(a.host.page.chordsPlaying).toBe(true)
    expect(b.now.chords.tools.playing).toBe(true)
    expect(b.log).toEqual([])
    act(() => b.now.chords.tools.onPlayingChange(false))
    await settle(300)
    expect(a.host.page.chordsPlaying).toBe(false)
    expect(b.now.chords.tools.playing).toBe(false)
  })

  it('auditions a sound on the main station, and stops there only what it started', async () => {
    const { a, b } = await controlled()
    const [sound] = a.host.state().sounds
    // Nothing of this station's is being auditioned there: Stop has nothing to send.
    expect(b.now.presses.stopAudition()).toBe(false)
    let took: boolean | undefined
    act(() => void b.now.presses.audition(sound.id)?.then((did) => (took = did)))
    await settle(300)
    expect(took).toBe(true)
    expect(a.host.page.playingSampleId).toBe(sound.id)
    act(() => void b.now.presses.stopAudition())
    await settle(300)
    expect(a.host.page.playingSampleId).toBeNull()
    expect(b.said).toEqual([])
  })

  it('takes a stroke just painted back out of the main station\'s history, which is left as it was', async () => {
    const { a, b } = await controlled()
    const history = a.arrangement.undoSteps
    const before = b.now.arrangement.undoSteps
    act(() => void b.now.arrangement.commit([...b.now.arrangement.strokes, testStroke('mine', 4)], 'Paint stroke'))
    await settle(300)
    expect(ids(a.arrangement)).toEqual(['theirs', 'mine'])
    expect(a.arrangement.undoSteps).toHaveLength(history.length + 1)
    let taken: boolean | undefined
    act(() => void b.now.presses.takeBack(before)?.then((did) => (taken = did)))
    await settle(300)
    expect(taken).toBe(true)
    expect(ids(a.arrangement)).toEqual(['theirs'])
    expect(ids(b.now.arrangement)).toEqual(['theirs'])
    expect(a.arrangement.undoSteps).toEqual(history)
    // And redo does not bring it back there.
    expect(a.arrangement.snapshot.canRedo).toBe(false)
    expect(b.said).toEqual([])
  })

  it('takes a figure typed and given up back out of the main station\'s history, and leaves that station\'s own last step alone', async () => {
    const { a, b } = await controlled()
    const fadeOf = (arrangement: Arrangement) => arrangement.strokes.find((stroke) => stroke.id === 'theirs')?.fadeOutSec
    /** The keys of "2.25" in a field of the stroke, each handing on what the field reads so far. */
    const type = () => {
      for (const fadeOutSec of [2, 2.2, 2.25]) {
        b.now.arrangement.beginTyping()
        b.now.arrangement.commit(
          b.now.arrangement.strokes.map((stroke) => (stroke.id === 'theirs' ? { ...stroke, fadeOutSec } : stroke)),
          'Edit stroke',
        )
      }
    }
    const was = fadeOf(a.arrangement)
    const history = a.arrangement.undoSteps
    act(type)
    await settle(300)
    // One step on the main station, however many keys.
    expect(fadeOf(a.arrangement)).toBe(2.25)
    expect(a.arrangement.undoSteps).toHaveLength(history.length + 1)

    // Escape: nothing is undone from here, and the steps there were before the first key are handed back.
    let before: readonly number[] | null = null
    act(() => void (before = b.now.arrangement.endTyping(false)))
    expect(before).not.toBeNull()
    expect(a.arrangement.undoSteps).toHaveLength(history.length + 1)
    let taken: boolean | undefined
    act(() => void b.now.presses.takeBack(before!, { tell: true })?.then((did) => (taken = did)))
    await settle(300)
    expect(taken).toBe(true)
    expect(fadeOf(a.arrangement)).toBe(was)
    expect(fadeOf(b.now.arrangement)).toBe(was)
    expect(a.arrangement.undoSteps).toEqual(history)
    expect(a.arrangement.snapshot.canRedo).toBe(false)
    expect(b.said).toEqual([])

    // Typed again, and the main station paints before Escape: its stroke is not what goes.
    act(type)
    await settle(300)
    a.arrangement.commit([...a.arrangement.strokes, testStroke('theirs-2', 12)], 'Paint')
    await settle(300)
    act(() => void (before = b.now.arrangement.endTyping(false)))
    act(() => void b.now.presses.takeBack(before!, { tell: true })?.then((did) => (taken = did)))
    await settle(300)
    expect(taken).toBe(false)
    expect(b.said).toEqual([takeBackRefusedLine(MAIN)])
    expect(ids(a.arrangement)).toEqual(['theirs', 'theirs-2'])
    expect(fadeOf(a.arrangement)).toBe(2.25)
  })

  it('takes a throw back and says when it has gone from the field, and when the main station has done something since leaves it and says so', async () => {
    const { a, b } = await controlled()
    const thrown = (id: string) => {
      const before = b.now.arrangement.undoSteps
      act(() => void b.now.arrangement.commit([...b.now.arrangement.strokes, testStroke(id, 4), testStroke(`${id}-2`, 9)], 'Scatter the hand'))
      return before
    }
    const gone = (id: string) => () => !b.now.arrangement.strokes.some((stroke) => stroke.id === id)
    // One throw, pressed again: it is gone from the field here by the time the answer is given.
    const first = thrown('first')
    await settle(300)
    let fieldThen: string[] | null = null
    act(() => void b.now.presses.takeBack(first, { tell: true, gone: gone('first') })?.then((did) => (fieldThen = did ? ids(b.now.arrangement) : null)))
    await settle(300)
    expect(fieldThen).toEqual(['theirs'])
    expect(ids(a.arrangement)).toEqual(['theirs'])

    // Another throw, and then the main station paints: the throw is its last step no longer.
    const second = thrown('second')
    await settle(300)
    a.arrangement.commit([...a.arrangement.strokes, testStroke('theirs-2', 12)], 'Paint')
    await settle(300)
    let taken: boolean | undefined
    act(() => void b.now.presses.takeBack(second, { tell: true, gone: gone('second') })?.then((did) => (taken = did)))
    await settle(300)
    expect(taken).toBe(false)
    expect(b.said).toEqual([takeBackRefusedLine(MAIN)])
    expect(ids(a.arrangement)).toEqual(['theirs', 'second', 'second-2', 'theirs-2'])
    expect(ids(b.now.arrangement)).toEqual(['theirs', 'second', 'second-2', 'theirs-2'])
  })

  it('sends a tempo to the main station, and moves the playhead with the beats when the change arrives as an edit', async () => {
    const { a, b } = await controlled()
    act(() => b.now.timeline.locate(8))
    await settle(300)
    expect(b.now.clip.playhead.get()).toBe(8)
    act(() => void b.now.presses.send('set_tempo', { bpm: DEFAULT_BPM * 2 }))
    expect(b.now.arrangement.bpm).toBe(DEFAULT_BPM)
    await settle(300)
    expect(a.arrangement.bpm).toBe(DEFAULT_BPM * 2)
    expect(b.now.arrangement.bpm).toBe(DEFAULT_BPM * 2)
    // On the same beat, which is half as many seconds in.
    expect(a.host.page.playheadSec).toBe(4)
    expect(b.now.clip.playhead.get()).toBe(4)
  })

  it('after every line was cut and is back, sounds no key on the main station that the remote let go of meanwhile, and its playhead is in step again', async () => {
    const { a, b } = await controlled()
    act(() => {
      b.now.noteRouter.press('keys', 60, null)
      b.now.noteRouter.press('keys', 64, null)
      b.now.timeline.changeTransport('playing')
    })
    await settle(1000)
    expect(a.notes()).toEqual(['note on 60', 'note on 64'])
    expect(b.now.clip.transport).toBe('playing')

    // The server of the app is updated: every socket closes, and opens again within a second.
    line.cut('a')
    line.cut('b')
    await settle(100)
    act(() => b.now.noteRouter.release('keys', 64))
    await settle(600)
    expect(a.notes()).toEqual(['note on 60', 'note on 64'])
    line.restore('a')
    line.restore('b')
    await settle(HELD_AGAIN_MS + 600)

    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true, line: 'on' })
    // The key let go of while the line was down is let go of there, and the one still down still sounds.
    expect(a.notes().filter((entry) => entry.endsWith(' 64'))).toEqual(['note on 64', 'note off 64'])
    expect(a.notes().filter((entry) => entry.endsWith(' 60'))).toEqual(['note on 60'])
    // The timeline played on there all the while, and the playhead here is where it is.
    expect(a.host.page.transport).toBe('playing')
    expect(b.now.clip.transport).toBe('playing')
    expect(Math.abs(b.now.clip.playhead.elapsed() - a.elapsedSec())).toBeLessThan(0.06)
    // And the key that is still down comes up there when it comes up here.
    act(() => b.now.noteRouter.release('keys', 60))
    await settle(300)
    expect(a.notes().filter((entry) => entry.endsWith(' 60'))).toEqual(['note on 60', 'note off 60'])
    expect(b.log).toEqual([])
  })

  it('plays here again with Play here: its own timeline, its own keys, and nothing more sent', async () => {
    const { a, b } = await controlled()
    act(() => b.now.timeline.changeTransport('playing'))
    await settle(300)
    act(() => void b.now.station.station!.choose('play'))
    await settle(600)
    expect(b.now.station.snapshot).toMatchObject({ follows: false })
    expect(b.now.presses.remote).toBeNull()
    expect(b.now.presses.remotely()).toBe(false)
    // Its own timeline stood stopped all the while.
    expect(b.now.clip.transport).toBe('stopped')
    const sent = line.relayed.length
    act(() => {
      b.now.timeline.changeTransport('playing')
      b.now.noteRouter.press('keys', 62, null)
    })
    await settle(200)
    expect(b.now.clip.transport).toBe('playing')
    expect(b.log).toEqual(['note on 62'])
    expect(line.relayed.slice(sent).filter(({ message }) => message.body.kind === 'call')).toEqual([])
    // The main station plays on: it was not this station's to stop.
    expect(a.host.page.transport).toBe('playing')
  })

  it('stops its own timeline and its own latched keys as it enters control mode, and sends none of that', async () => {
    const a = mainStation()
    await settle(ROSTER_WAIT_MS + 600)
    a.arrangement.commit([testStroke('theirs', 1)], 'Paint')
    const b = open()
    await settle(ROSTER_WAIT_MS + 600)
    act(() => {
      b.now.noteRouter.latch = true
      b.now.noteRouter.press('keys', 60, null)
      b.now.noteRouter.release('keys', 60)
      b.now.timeline.changeTransport('playing')
    })
    expect(b.now.clip.transport).toBe('playing')
    expect(b.log).toEqual(['note on 60'])
    a.host.page.transport = 'paused'
    a.host.page.elapsedSec = 5
    a.host.page.playheadSec = 5
    act(() => void b.now.station.station!.choose('control'))
    await settle(BEAT_MS + 600)
    // Its own note was let go of here, and the timeline it shows is the main station's, where that stands.
    expect(b.log).toEqual(['note on 60', 'note off 60'])
    expect(b.now.clip.transport).toBe('paused')
    expect(b.now.clip.playhead.get()).toBe(5)
    expect(a.host.log.filter((entry) => entry.startsWith('note '))).toEqual([])
    expect(line.relayed.filter(({ message }) => message.body.kind === 'call')).toEqual([])
  })
})

// The hand ------------------------------------------------------------------------------

describe('the sounds and the hand of a remote', () => {
  /** A sound of the bank: one of each kind the hand holds, and a second pad. */
  function bank(number: number, name: string, kind: FactorySampleItem['kind']): FactorySampleItem {
    return { id: 1_000_000_000 + number, name, url: `factory:bank-${number}`, kind, durationSec: 8, description: `${name}, from the bank.` }
  }
  const BANK = [bank(1, 'Low drone', 'drone'), bank(2, 'Slow pad', 'pad'), bank(3, 'Wind', 'texture'), bank(4, 'Bowl', 'oneshot'), bank(5, 'Phrase', 'melodic'), bank(6, 'Wide pad', 'pad')]
  const MADE = MADE_SAMPLE_ID_BASE + 1
  /** What this station made itself: a pad no other station has. */
  const OWN_PAD: FactorySampleItem = { id: MADE, name: 'Warm pad', url: madeSoundUrl(MADE), kind: 'pad', durationSec: 8, description: 'Made here.' }
  const PAD_SLOT = HAND_KINDS.indexOf('pad')
  /** An empty piece, the same one from render to render. */
  const PIECE = new Arrangement()

  /** The station's own hand, kept in its browser, with its made pad in the pad's slot. */
  function ownHand() {
    const storage = memoryStorage()
    const own = new Hand(storage, () => 5)
    own.setSounds([...BANK, OWN_PAD].map(({ id, name, url, kind, durationSec, description }) => ({ id, name, url, kind, durationSec, description })))
    own.put(PAD_SLOT, MADE)
    return { own, storage }
  }

  /** The sounds of a remote of a main station that has the bank and nothing else, with an empty piece on the field. */
  function sounds(): RemoteSounds {
    const { result } = renderHook(() =>
      useRemoteSounds({
        presses: { remote: { looks: createValueStore(new Map()) } as never, main: { packs: [], library: false }, mainName: MAIN },
        say: () => {},
        arrangement: new Arrangement(),
        factory: BANK,
        library: [],
      }),
    )
    return result.current!
  }

  it('is dealt a factory sound of the same kind for a made sound of its own on entering control mode, and is the station\'s own again on leaving', () => {
    const { own, storage } = ownHand()
    const kept = storage.getItem(HAND_STORAGE_KEY)
    const before = own.snapshot
    const remote = sounds()
    const hook = renderHook(({ sounds }: { sounds: RemoteSounds | null }) => useRemoteHand(own, sounds), { initialProps: { sounds: null as RemoteSounds | null } })
    expect(hook.result.current).toBe(own)

    hook.rerender({ sounds: remote })
    const hand = hook.result.current
    expect(hand).not.toBe(own)
    // The pad's slot holds a pad of the bank, and every other slot what it held.
    expect(hand.sound(PAD_SLOT)).toMatchObject({ kind: 'pad' })
    expect(hand.snapshot.ids[PAD_SLOT]).not.toBe(MADE)
    expect(BANK.map((sound) => sound.id)).toContain(hand.snapshot.ids[PAD_SLOT])
    expect(hand.snapshot.ids.filter((_, slot) => slot !== PAD_SLOT)).toEqual(before.ids.filter((_, slot) => slot !== PAD_SLOT))
    // What is dealt on a remote stays the remote's: the station's own hand and what the browser keeps of it are as they were.
    act(() => hand.deal())
    expect(hook.result.current).toBe(hand)
    expect(own.snapshot).toBe(before)
    expect(storage.getItem(HAND_STORAGE_KEY)).toBe(kept)

    hook.rerender({ sounds: null })
    expect(hook.result.current).toBe(own)
    expect(own.sound(PAD_SLOT)).toMatchObject({ id: MADE, name: 'Warm pad' })
  })

  it('says in passing why a sound of this station may not be painted with, and says nothing of one that may', () => {
    const said: string[] = []
    const { result } = renderHook(() =>
      useRemoteSounds({
        presses: { remote: { looks: createValueStore(new Map()) } as never, main: { packs: [], library: false }, mainName: MAIN },
        say: (line) => void said.push(line),
        arrangement: PIECE,
        factory: BANK,
        library: [],
      }),
    )
    const remote = result.current!
    expect(remote.mayPaint(BANK[0].id)).toBe(true)
    expect(said).toEqual([])
    // The station's own made pad: the main station has no sound under that number.
    expect(remote.mayPaint(MADE)).toBe(false)
    expect(said).toEqual([soundRefusedLine('made', MAIN)])
    // What the page lists on a remote is what the lists of a remote hold.
    expect(remote.listed.map((sound) => sound.id)).toEqual(BANK.map((sound) => sound.id))
    expect(remote.entries.map((entry) => entry.source)).toEqual(BANK.map(() => 'factory'))
  })

  it('puts down a brush the other side does not have, as the station enters control mode and as it leaves', () => {
    // The piece of the main station has a made sound of its own, under the number the first made sound of any browser has.
    const theirs = new Arrangement()
    theirs.ensureSound({ sampleId: MADE, name: 'Glass bell', url: madeSoundUrl(MADE), colour: 3, durationSec: 3 })
    const remote = renderHook(() =>
      useRemoteSounds({
        presses: { remote: { looks: createValueStore(new Map()) } as never, main: { packs: [], library: false }, mainName: MAIN },
        say: () => {},
        arrangement: theirs,
        factory: BANK,
        library: [],
      }),
    ).result.current!
    let brush: number | null = MADE
    const putDown = (stays: (soundId: number) => boolean) => {
      if (brush !== null && !stays(brush)) brush = null
    }
    const hook = renderHook(({ sounds }: { sounds: RemoteSounds | null }) => useRemoteBrush(sounds, putDown), { initialProps: { sounds: null as RemoteSounds | null } })
    // Where the station plays its own made sound is its brush.
    expect(brush).toBe(MADE)
    hook.rerender({ sounds: remote })
    expect(brush).toBeNull()
    // A sound of the bank is the same sound on both sides.
    brush = BANK[1].id
    hook.rerender({ sounds: null })
    expect(brush).toBe(BANK[1].id)
    hook.rerender({ sounds: remote })
    expect(brush).toBe(BANK[1].id)
    // The piece's made sound was picked on the remote: it is the main station's, and no sound of this station.
    brush = MADE
    hook.rerender({ sounds: null })
    expect(brush).toBeNull()
  })

  it('offers no sounds of a remote where the station plays', () => {
    const { result } = renderHook(() =>
      useRemoteSounds({ presses: { remote: null, main: null, mainName: null }, say: () => {}, arrangement: new Arrangement(), factory: BANK, library: [] }),
    )
    expect(result.current).toBeNull()
  })
})
