// Stations with a whole page behind each on the line the tests keep in memory
// (`testing.ts`), for the tests of commands and status: a main station whose
// test host (`agent/testing.ts`) the tools run against, and remotes that send
// it their presses and read its status. What the roster tells the two sides in
// the app (who the main station is, a remote's name, the clocks, a remote that
// went) a test says here.

import type { LiveEngine } from '@/audio/live-engine'
import { createTestHost, type TestHost } from '@/agent/testing'
import { MainCommands, RemoteCommands, type MainCommandsOptions } from './commands'
import { Follower } from './follower'
import { Publisher } from './publisher'
import { MainStatus, RemoteStatus, remoteHistory, type MainStatusOptions } from './status'
import { createTestLine, type TestLine, type TestLineOptions } from './testing'
import type { Message, Wire } from './wire'

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
export const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** A station that plays: its page, and what it publishes, runs and says of itself. */
export interface TestMainPage {
  station: string
  run: string
  name: string
  wire: Wire
  host: TestHost
  publisher: Publisher
  commands: MainCommands
  status: MainStatus
  /** The roster's word that a station is this one's remote no longer. */
  lose(station: string): void
  close(): void
}

/** A remote of a main station: its page, its follower, and what it sends and knows of the main station. */
export interface TestRemotePage {
  station: string
  run: string
  name: string
  wire: Wire
  host: TestHost
  follower: Follower
  commands: RemoteCommands
  status: RemoteStatus
  /** How far the main station's clock is ahead of this one's, as the roster would have measured it; null for not yet. */
  offsetMs: number | null
  /** The main station as the roster has it for this remote: a test sets null for one that went, or another. */
  attachedTo: { id: string; name: string } | null
  /** Tells commands that `attachedTo` changed, as the roster's `onChange` does. */
  moved(): void
  close(): void
}

export interface TestMainOptions {
  station?: string
  run?: string
  name?: string
  /** Audio has started on it. True unless said: most tools a remote sends ask for it. */
  audio?: boolean
  check?: MainCommandsOptions['check']
  /** Its clock, in milliseconds: `Date.now` unless said. */
  now?: () => number
  transport?: MainStatusOptions['transport']
}

export interface TestPages {
  line: TestLine
  main(options?: TestMainOptions): TestMainPage
  remote(station: string, main: TestMainPage, name?: string): TestRemotePage
  /** Every message of one kind the line has taken, in the order it took them. */
  said<K extends Message['kind']>(kind: K): Extract<Message, { kind: K }>[]
}

export function createTestPages(options: TestLineOptions = {}): TestPages {
  const line = createTestLine(options)
  /** The names the stations go by, as each one's `hello` would have said. */
  const names = new Map<string, string>()
  /** The remotes each main station has, as its roster would list them. */
  const remotes = new Map<string, Set<string>>()

  return {
    line,
    main({ station = 'main', run = `${station}-run-1`, name = 'Chrome on Mac', audio = true, check, now, transport } = {}) {
      names.set(station, name)
      const wire = line.wire(station, run)
      const host = createTestHost(audio ? { engine: STARTED } : {})
      const lost = new Set<(station: string) => void>()
      const mine = new Set<string>()
      remotes.set(station, mine)
      const status = new MainStatus({
        wire,
        station,
        host: () => host,
        followed: () => mine.size > 0,
        ...(transport ? { transport } : {}),
        ...(now ? { now } : {}),
      })
      const publisher = new Publisher({ wire, arrangement: host.arrangement, station, run, status: () => status.all() })
      const commands = new MainCommands({
        wire,
        station,
        host: () => host,
        name: (id) => names.get(id) ?? null,
        onRemoteLost: (listener) => {
          lost.add(listener)
          return () => void lost.delete(listener)
        },
        retract: (from, fromRun, n) => publisher.retract(from, fromRun, n),
        ...(check ? { check } : {}),
        ...(now ? { now } : {}),
      })
      return {
        station,
        run,
        name,
        wire,
        host,
        publisher,
        commands,
        status,
        lose(id) {
          names.delete(id)
          mine.delete(id)
          for (const listener of [...lost]) listener(id)
        },
        close() {
          commands.close()
          status.close()
          publisher.close()
          wire.close()
        },
      }
    },
    remote(station, main, name = 'iPhone') {
      names.set(station, name)
      remotes.get(main.station)?.add(station)
      const run = `${station}-run-1`
      const wire = line.wire(station, run)
      const host = createTestHost()
      const watchers = new Set<() => void>()
      const remote: TestRemotePage = {
        station,
        run,
        name,
        wire,
        host,
        offsetMs: 0,
        attachedTo: { id: main.station, name: main.name },
        moved() {
          for (const watcher of [...watchers]) watcher()
        },
        close() {
          remote.commands.close()
          remote.status.close()
          remote.follower.close()
          wire.close()
        },
        // Set below: each needs the one before it.
        commands: null as unknown as RemoteCommands,
        status: null as unknown as RemoteStatus,
        follower: null as unknown as Follower,
      }
      const watch = (listener: () => void) => {
        watchers.add(listener)
        return () => void watchers.delete(listener)
      }
      remote.commands = new RemoteCommands({
        wire,
        run,
        main: () => remote.attachedTo,
        clockOffset: () => remote.offsetMs,
        watch,
      })
      remote.status = new RemoteStatus({
        wire,
        main: () => remote.attachedTo?.id ?? null,
        clockOffset: () => remote.offsetMs,
        arrangement: host.arrangement,
      })
      remote.follower = new Follower({
        wire,
        arrangement: host.arrangement,
        station,
        run,
        main: main.station,
        history: remoteHistory(remote.status, remote.commands),
      })
      return remote
    },
    said(kind) {
      return line.relayed.flatMap(({ message }) =>
        message.body.kind === kind ? [message.body as unknown as Extract<Message, { kind: typeof kind }>] : [],
      )
    },
  }
}
