// Stations for the tools' tests: whole stations (`station/station.ts`) on the
// line the tests keep in memory (`station/testing.ts`), each with a test host
// (`testing.ts`) for a page, signed in to one account. The host has its
// station the way the page gives it one (`pages/live/use-station-agent.ts`),
// so a tool run against one station's host is read off the other's.
//
// A test host keeps its engine for good. The page takes its engine down when
// its station says so, so here the host has one only while the station's
// snapshot says `engine`, and its audio status reads `remote` otherwise. Its
// state and its `settle` are a remote's the way the page's are, and the
// station hears of what may have changed whenever the host settles.

import { parseScore, type StorageLike } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { agentStation, settleOnRemote, stateOnRemote, stationState } from '@/pages/live/use-station-agent'
import { createValueStore } from '@/pages/live/value-store'
import type { SoundLook } from '@/audio/sound-look'
import { Station } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY, type StationChoice } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

import { createTestHost, memoryStorage, type TestHost } from './testing'

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** The account every test station is signed in to. */
export const TEST_ACCOUNT = 'person@example.com'

/** One station with its page. */
export interface TestStation {
  id: string
  name: string
  station: Station
  host: TestHost
}

export interface TestStationOptions {
  /** What the stations call it; the id in capitals unless said. */
  name?: string
  /** The choice the browser remembers. */
  choice?: StationChoice
  /** A host a test made itself, with an engine of its own; one whose audio has started unless given. */
  host?: TestHost
  /** Audio has not started on it. */
  silent?: boolean
}

export interface TestStations {
  line: TestLine
  /** Opens a station. The first to open plays once it has decided, which takes the roster's wait. */
  open(id: string, options?: TestStationOptions): TestStation
  /** Closes every station that was opened. */
  close(): void
}

const FACTORY = FACTORY_SAMPLES.map(({ id, name, url, sound }) => ({
  id,
  name,
  url,
  kind: sound.kind,
  durationSec: sound.durationSec,
  description: sound.description,
}))

export function createTestStations(): TestStations {
  const line = createTestLine({ seed: 7 })
  const opened: TestStation[] = []
  return {
    line,
    open(id, options = {}) {
      const name = options.name ?? id.toUpperCase()
      const local: StorageLike = memoryStorage()
      if (options.choice) local.setItem(STATION_CHOICE_KEY, options.choice)
      const session: StorageLike = memoryStorage()
      session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
      const host = options.host ?? createTestHost({ account: TEST_ACCOUNT, ...(options.silent ? {} : { engine: STARTED }) })
      const { arrangement } = host
      const station = new Station({
        line: { join: (as) => line.join(as) },
        arrangement,
        host: () => host,
        looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
        about: { name, kind: 'computer', build: 'build-1', engineReady: !options.silent, packs: [], library: false },
        local,
        session,
        wakes: () => () => {},
        page: {
          ready: () => Promise.resolve(),
          own: () => ({ piece: arrangement.serialize(), link: null, saved: true }),
          swap: (place) => place(),
          restore: (own) => arrangement.replace(parseScore(own.piece)),
        },
      })
      // As the page: no engine, and the status the header shows for that, while the station says so.
      const engine = host.engine
      host.engine = () => (station.snapshot.engine ? engine() : null)
      let own = host.page.audio
      Object.defineProperty(host.page, 'audio', {
        enumerable: true,
        get: () => (station.snapshot.engine ? own : { started: false, status: 'remote', error: null }),
        set: (next: TestHost['page']['audio']) => {
          own = next
        },
      })
      Object.defineProperty(host.page, 'station', { enumerable: true, get: () => stationState(station.snapshot) })
      host.station = agentStation(station, arrangement, () => ({ factory: FACTORY, library: [] }))
      const state = host.state
      host.state = () => stateOnRemote(state(), station.snapshot)
      // As the page after every render: the station hears that its status may be another.
      const drawn = host.settle
      host.settle = settleOnRemote(async () => {
        await drawn()
        station.changed()
      }, () => station)
      arrangement.onChange(() => station.changed())
      station.start()
      const page = { id, name, station, host }
      opened.push(page)
      return page
    },
    close() {
      for (const page of opened.splice(0)) page.station.close()
    },
  }
}
