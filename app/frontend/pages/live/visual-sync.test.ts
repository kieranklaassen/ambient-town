// How far the picture is behind the sound, as the page measures it (`visual-sync.ts`): what is put down for the
// sound, for the strokes a frame is handed and for each picture as it is painted, and what the report makes of it.
// The engine here is a stand-in whose sound is a level over time, and a picture's light is what the test says.

import { describe, expect, it, vi } from 'vitest'

import { quietSignals, type TappedMaster } from '@kieranklaassen/live-mix/visuals'

import { PICTURE_SEC, SCREEN_SEC, syncWords, VisualSync, type SyncPicture } from './visual-sync'

// A picture's light, where no canvas can be read: the test's own.
vi.mock('@kieranklaassen/live-mix/visuals', async (original) => ({
  ...(await original<typeof import('@kieranklaassen/live-mix/visuals')>()),
  lightOf: (canvas: { light?: number }) => canvas.light ?? null,
}))

const RATE = 48_000
const SPEAKERS_SEC = 0.02
/** Where sounds come in, in seconds of the engine's time. */
const STARTS = [1.2, 2.9, 4.1, 6.4, 7.7, 9.3]

/** A sound that comes in at each start, at once, and goes again slowly. */
const swell = (at: number): number => {
  let level = 0
  for (const start of STARTS) if (at >= start) level = Math.max(level, Math.exp(-(at - start) / 0.6))
  return level
}

/** An engine whose master carries `swell`, and the clock of the page it runs on: both at the same time. */
function rig() {
  const time = { now: 0 }
  const taps: unknown[] = []
  const analyser = {
    fftSize: 0,
    smoothingTimeConstant: 0,
    getFloatTimeDomainData(into: Float32Array) {
      const end = Math.round(time.now * RATE)
      for (let index = 0; index < into.length; index++) into[index] = 0.3 * swell((end - into.length + index) / RATE)
    },
  }
  const context = {
    sampleRate: RATE,
    outputLatency: SPEAKERS_SEC,
    get currentTime() {
      return time.now
    },
    createAnalyser: () => analyser,
  } as unknown as BaseAudioContext
  const master: TappedMaster = {
    addTap: (node) => void taps.push(node),
    removeTap: (node) => void taps.splice(taps.indexOf(node), 1),
  }
  const sync = new VisualSync(() => time.now)
  return { time, taps, context, master, sync }
}

const canvasLit = (light: number) => ({ light }) as unknown as HTMLCanvasElement
const told = (level: number) => ({ ...quietSignals(), pad: level })

/**
 * Ten seconds of a piece: the sound read twenty times a second, a frame worked out sixty times a second for what
 * is heard `pieceLateSec` earlier, and each picture painted as it stood `lateSec` before that.
 */
function play(made: ReturnType<typeof rig>, pictures: Partial<Record<SyncPicture, number>>, pieceLateSec = 0) {
  const { time, sync } = made
  for (let frame = 1; frame <= 600; frame++) {
    time.now = frame / 60
    const heardNow = time.now - SPEAKERS_SEC
    sync.told(told(0.8 * swell(heardNow - pieceLateSec)))
    for (const [where, lateSec] of Object.entries(pictures)) {
      sync.painted(where as SyncPicture, canvasLit(0.05 + 0.02 * swell(heardNow - pieceLateSec - lateSec)))
    }
    if (frame % 3 === 0) sync.listen()
  }
}

describe('the measure while it is off', () => {
  it('says nothing, and listens to nothing', () => {
    const { sync, taps } = rig()
    expect(sync.on).toBe(false)
    expect(sync.report()).toEqual({ on: false, hearing: false, speakersMs: 0, screenMs: 25, spanSec: 8, piece: { behindMs: null, sure: false }, pictures: [] })
    // Nothing is put down for a frame or a paint either.
    sync.told(told(1))
    sync.painted('tab', canvasLit(1))
    expect(sync.scope.has('piece')).toBe(false)
    expect(sync.shown()).toEqual([])
    expect(taps).toEqual([])
  })

  it('is wanted before audio runs, and hears once it does', () => {
    const { sync, context, master, taps } = rig()
    sync.want(true)
    expect(sync.report()).toMatchObject({ on: true, hearing: false })
    sync.hear(context, master)
    expect(taps).toHaveLength(1)
    expect(sync.report()).toMatchObject({ on: true, hearing: true, speakersMs: 20 })
  })
})

describe('the measure while a piece plays', () => {
  it('reads a picture that is painted with the strokes as with them, and the strokes as with the sound', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    play(made, { tab: 0 })
    const report = made.sync.report()
    expect(report.piece.sure).toBe(true)
    expect(Math.abs(report.piece.behindMs!)).toBeLessThanOrEqual(15)
    const [tab] = report.pictures
    expect(report.pictures).toHaveLength(1)
    expect(tab.where).toBe('tab')
    expect(tab.afterPiece).toEqual({ behindMs: expect.any(Number), sure: true })
    expect(Math.abs(tab.afterPiece.behindMs!)).toBeLessThanOrEqual(10)
    // Seen: the two together, and what the screen is taken to add.
    expect(tab.seen).toEqual({ behindMs: report.piece.behindMs! + tab.afterPiece.behindMs! + 25, sure: true })
    // Every paint is counted, though how lit the picture is is read less often.
    expect(tab.paintedPerSecond).toBe(60)
    expect(tab.longestMs).toBe(17)
  })

  it('finds strokes that are handed over late, and a picture that shows them later still', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    play(made, { screen: 0.2 }, 0.3)
    const report = made.sync.report()
    expect(report.piece.behindMs).toBeGreaterThan(280)
    expect(report.piece.behindMs).toBeLessThan(320)
    const [screen] = report.pictures
    expect(screen.where).toBe('screen')
    expect(screen.afterPiece.behindMs).toBeGreaterThan(180)
    expect(screen.afterPiece.behindMs).toBeLessThan(220)
    expect(screen.behindMs).toBeGreaterThan(480)
    expect(screen.behindMs).toBeLessThan(520)
    expect(screen.seen.behindMs).toBe(report.piece.behindMs! + screen.afterPiece.behindMs! + 25)
  })

  it('reads the strokes before the sound where they are handed over early', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    play(made, { tab: 0 }, -PICTURE_SEC)
    const { piece, pictures } = made.sync.report()
    expect(piece.behindMs).toBeLessThan(-25)
    expect(piece.behindMs).toBeGreaterThan(-55)
    // Early by what the screen takes and the wait for a paint at thirty frames a second: seen with the sound, a
    // few milliseconds before it where the picture is painted sixty times a second, as here.
    expect(Math.abs(pictures[0].seen.behindMs!)).toBeLessThanOrEqual(20)
    expect(SCREEN_SEC).toBeLessThan(PICTURE_SEC)
  })

  it('lists the pictures that are painted now, each on its own line, and drops one that stopped', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    play(made, { tab: 0, full: 0 })
    expect(made.sync.report().pictures.map((line) => line.where)).toEqual(['tab', 'full'])
    // Full is left: only the tab is painted for a second more.
    for (let frame = 601; frame <= 660; frame++) {
      made.time.now = frame / 60
      made.sync.painted('tab', canvasLit(0.05))
    }
    expect(made.sync.shown()).toEqual(['tab'])
  })

  it('forgets everything when it is switched off, and stops listening', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    play(made, { tab: 0 })
    made.sync.want(false)
    expect(made.taps).toEqual([])
    expect(made.sync.scope.has('sound')).toBe(false)
    expect(made.sync.report()).toMatchObject({ on: false, hearing: false, pictures: [] })
  })

  it('takes the loudest kind of sound among the strokes for what a frame was handed', () => {
    const made = rig()
    made.sync.want(true)
    made.sync.hear(made.context, made.master)
    made.time.now = 1
    made.sync.told({ ...quietSignals(), drone: 0.2, melodic: 0.7, hits: 0.4, mix: 1 })
    expect(Array.from(made.sync.scope.line('piece', 1, 1, 1))).toEqual([Math.fround(0.7)])
  })
})

describe('a line in words', () => {
  it('says how long after or before, and with for what is as good as together', () => {
    expect(syncWords({ behindMs: 180, sure: true }, true)).toBe('180 ms after the sound')
    expect(syncWords({ behindMs: -40, sure: true }, true)).toBe('40 ms before the sound')
    expect(syncWords({ behindMs: 14, sure: true }, true)).toBe('with the sound')
    expect(syncWords({ behindMs: -14, sure: true }, true, 'the strokes')).toBe('with the strokes')
    expect(syncWords({ behindMs: 60, sure: true }, true, 'the strokes')).toBe('60 ms after the strokes')
  })

  it('says where it is not sure, and why there is nothing to say', () => {
    expect(syncWords({ behindMs: 300, sure: false }, true)).toBe('300 ms after the sound, not sure')
    expect(syncWords({ behindMs: null, sure: false }, true)).toBe('nothing came in yet')
    expect(syncWords({ behindMs: 300, sure: true }, false)).toBe('not measured')
  })
})
