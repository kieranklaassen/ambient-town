// Stations with real arrangements on the line the tests keep in memory
// (`testing.ts`), for the tests of publishing and following the piece: a main
// station that publishes, remotes that follow it, and the beat between them
// that the roster sends in the app.

import { serializeScore, type Score } from '@kieranklaassen/live-mix'

import { Arrangement, type MainStation } from '@/pages/live/arrangement'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { pieceForLine } from './digest'
import { Follower } from './follower'
import { Publisher } from './publisher'
import { createTestLine, type TestLine, type TestLineOptions } from './testing'
import type { Back, Beat, Message, Wire } from './wire'

/** How often a remote beats its main station, as the roster does. */
export const TEST_BEAT_MS = 4000

/** A station that plays: its arrangement, its wire and its publisher. */
export interface TestMain {
  station: string
  run: string
  wire: Wire
  arrangement: Arrangement
  publisher: Publisher
  /** The page goes: nothing more is published and no beat is answered. */
  close(): void
}

/** A remote of a main station: its arrangement, its wire and its follower. */
export interface TestRemote {
  station: string
  run: string
  wire: Wire
  arrangement: Arrangement
  follower: Follower
  /** Says what this remote holds to its main station now, as the roster does every few seconds. */
  beat(): void
  /** The page goes: its follower and its beat with it. */
  close(): void
}

export interface TestStations {
  line: TestLine
  /** A station that plays `score`, or a new piece. A station that joins again is its page loaded again: give it another run. */
  main(station?: string, run?: string, score?: Score): TestMain
  /** A remote of the station named, beating it every `TEST_BEAT_MS`. Undo and redo pressed on it go straight to `main`'s arrangement. */
  remote(station: string, main: TestMain, run?: string): TestRemote
  /** Every message of one kind the line has taken, in the order it took them. */
  said<K extends Message['kind']>(kind: K): Extract<Message, { kind: K }>[]
}

/** The piece as a remote is given it, for comparing what two stations hold to the byte. */
export function pieceText(arrangement: Arrangement): string {
  return serializeScore(JSON.parse(JSON.stringify(pieceForLine(arrangement.score))) as Score)
}

/** A stroke of one sound, 4 s long from `startSec`, under the id given. */
export function testStroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
    ...overrides,
  }
}

export function createTestStations(options: TestLineOptions = {}): TestStations {
  const line = createTestLine(options)
  const runs = new Map<string, number>()
  const nextRun = (station: string) => {
    const count = (runs.get(station) ?? 0) + 1
    runs.set(station, count)
    return `${station}-run-${count}`
  }

  return {
    line,
    main(station = 'main', run = nextRun(station), score) {
      const wire = line.wire(station, run)
      const arrangement = score ? new Arrangement(score) : new Arrangement()
      const publisher = new Publisher({ wire, arrangement, station, run })
      // The roster's part: every beat is answered with where the piece stands.
      wire.onMessage(({ from, body }) => {
        if (body.kind !== 'beat') return
        wire.send({ kind: 'back', clock: body.clock, mainClock: Date.now(), ...publisher.stands() } as Back, from)
      })
      return {
        station,
        run,
        wire,
        arrangement,
        publisher,
        close() {
          publisher.close()
          wire.close()
        },
      }
    },
    remote(station, main, run = nextRun(station)) {
      const wire = line.wire(station, run)
      const arrangement = new Arrangement()
      const history: Pick<MainStation, 'canUndo' | 'canRedo' | 'undo' | 'redo'> = {
        get canUndo() {
          return main.arrangement.snapshot.canUndo
        },
        get canRedo() {
          return main.arrangement.snapshot.canRedo
        },
        undo: () => void main.arrangement.undo(),
        redo: () => void main.arrangement.redo(),
      }
      const follower = new Follower({ wire, arrangement, station, run, main: main.station, history })
      const beat = () => {
        if (wire.line.status !== 'on') return
        wire.send({ kind: 'beat', clock: Date.now(), ...follower.holds() } as Beat, main.station)
      }
      const beats = setInterval(beat, TEST_BEAT_MS)
      return {
        station,
        run,
        wire,
        arrangement,
        follower,
        beat,
        close() {
          clearInterval(beats)
          follower.close()
          wire.close()
        },
      }
    },
    said(kind) {
      return line.relayed.flatMap(({ message }) =>
        message.body.kind === kind ? [message.body as unknown as Extract<Message, { kind: typeof kind }>] : [],
      )
    },
  }
}
