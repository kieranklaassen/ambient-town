// What the agent's tools have of the page's station (`use-station.ts`).
//
// The tools reach the page through its host (`agent/host.ts`), and the host
// has two things of the station: what the page last drew of it, in the page
// state, and the station itself, to read as it stands now, to switch between
// control mode and playing here, to say that something was done here, and on
// a remote to ask whether a sound may be painted. Both are made here from the
// station and its snapshot, so the page adds a line for each where it builds
// the host, and the tools' tests make the same two for a station of their own.
//
// What a remote may paint is worked out from the piece, from what the main
// station says it can play and from this page's own factory sounds and
// Library list (`remote-sounds.ts`), when it is asked and one of those is
// another than the last time: the piece is another one after every edit, and
// a tool that lists the sounds asks about each of them in one go.
//
// Two more of the host's are a remote's in their own way. Its state says the
// sound, the transport, the chord loop and the unsaved mark as the main
// station last said them (`stateOnRemote`): the page's own stand still while
// it follows. And its `settle` waits for the main station to answer the edits
// made here (`settleOnRemote`), so a tool that edits and reads back reads
// what the main station made of it.

import { useCallback, useMemo, useRef } from 'react'

import type { AgentPageState, AgentStation, AgentStationState } from '@/agent/host'
import type { Follower } from '@/station/follower'
import type { Station, StationSnapshot } from '@/station/station'
import type { Arrangement } from './arrangement'
import { remoteMayPaint, remoteOffer, type RemoteOffer, type RemoteOfferInput } from './remote-sounds'
import type { PageStation } from './use-station'

/** This page's own factory sounds and its Library list: what a remote's offer is worked out from beside the piece and the main station. */
export type OwnSounds = Pick<RemoteOfferInput, 'factory' | 'library'>

/** The station as the page state has it (`AgentPageState.station`). */
export function stationState(snapshot: StationSnapshot): AgentStationState {
  const { role, self, main, stations, follows, engine } = snapshot
  return {
    role,
    name: self.name,
    main: main?.name ?? null,
    // A station with an engine sounds. One without follows a main station that is there, or has nobody to sound for it.
    heard: engine ? 'here' : follows && role === 'remote' ? 'main' : 'nowhere',
    open: stations.filter((station) => station.self || station.here).length,
    offered: role === 'offered',
    remotes: stations.filter((station) => station.remote && station.here).map((station) => station.name),
  }
}

/** The station as the host has it (`AgentHost.station`). */
export function agentStation(station: Station, arrangement: Arrangement, own: () => OwnSounds): AgentStation {
  // The offer last worked out, and what it was worked out from: it stands while each of the four is the one it was.
  let last: { from: RemoteOfferInput; offer: RemoteOffer } | null = null
  const offer = (): RemoteOffer => {
    const { factory, library } = own()
    const from: RemoteOfferInput = { sources: arrangement.score.sources, main: station.snapshot.main, factory, library }
    if (
      last &&
      last.from.sources === from.sources &&
      last.from.main === from.main &&
      last.from.factory === from.factory &&
      last.from.library === from.library
    ) {
      return last.offer
    }
    last = { from, offer: remoteOffer(from) }
    return last.offer
  }
  return {
    snapshot: () => station.snapshot,
    // As the switch in the station cell: the browser keeps the answer.
    choose: (choice) => station.choose(choice, { remember: true }),
    // As a pointer or a key on the page (`use-station.ts`): what an agent changed here was done here.
    pressed: () => station.pressed(),
    mayPaint: (soundId) => remoteMayPaint(offer(), soundId),
  }
}

/**
 * The page state as a tool reads it (`AgentHost.state`). On a remote the
 * sound, the transport, the chord loop and the unsaved mark are the main
 * station's, as its status last said them; a part it has not said yet stays
 * as the page has it. On any other station the state is the page's own.
 */
export function stateOnRemote(state: AgentPageState, snapshot: StationSnapshot | null | undefined): AgentPageState {
  if (!snapshot?.follows || !snapshot.remote) return state
  const { status } = snapshot.remote
  const audio = status.audio.get()
  const transport = status.transport.get()
  const chords = status.chords.get()
  const session = status.session.get()
  return {
    ...state,
    ...(audio ? { audio } : {}),
    ...(transport
      ? {
          transport: transport.state,
          // Run on from the last word by the main station's clock, as the playhead is drawn.
          elapsedSec: status.elapsedSec() ?? transport.elapsedSec,
          pass: transport.pass,
          tapeSpeed: transport.rate,
        }
      : {}),
    ...(chords ? { chordsPlaying: chords.playing, chordStep: chords.step, chordHold: chords.hold } : {}),
    ...(session ? { session: { ...state.session, unsaved: session.unsaved } } : {}),
  }
}

/** How long `settle` on a remote waits for the main station to answer the edits made here. */
const PENDING_WAIT_MS = 3000

/**
 * The host's `settle` on a page with a station. On a remote it waits, after
 * the page has drawn, until the main station has answered every edit made
 * here, for three seconds at most, and then for the page to draw what came
 * of them. A main station that did not answer in that time is not waited
 * for again until it has: a tool settles more than once, and a line that is
 * down stays down for them all. On any other station it is `settle` itself.
 */
export function settleOnRemote(settle: () => Promise<void>, station: () => Station | null): () => Promise<void> {
  /** The follower whose edits were waited for in vain, until the main station has answered them. */
  let unanswered: Follower | null = null
  return async () => {
    await settle()
    const follower = station()?.snapshot.remote?.follower
    if (!follower || follower.status.pending === 0 || follower === unanswered) return
    const answered = await new Promise<boolean>((resolve) => {
      const waited = setTimeout(() => {
        unanswered = follower
        resolve(false)
      }, PENDING_WAIT_MS)
      const stop = follower.onChange(() => {
        if (follower.status.pending > 0) return
        clearTimeout(waited)
        stop()
        // Answered, late or in time: the next edit is waited for again.
        if (unanswered === follower) unanswered = null
        resolve(true)
      })
    })
    if (answered) await settle()
  }
}

/** What the page puts into the agent's page state and host. */
export interface StationAgent {
  /** For `AgentPageState.station`. */
  state: AgentStationState | null
  /** For `AgentHost.station`. */
  station: AgentStation | null
  /** For `AgentHost.state`: the page state as a tool reads it (`stateOnRemote`). */
  read: (state: AgentPageState) => AgentPageState
  /** For `AgentHost.settle` (`settleOnRemote`). */
  settle: () => Promise<void>
}

export interface UseStationAgentOptions extends OwnSounds {
  arrangement: Arrangement
  /** The page's own `settle`: resolves once it has drawn. */
  settle: () => Promise<void>
}

/** The page's station for the agent: no station twice, the page's own state and its own `settle`, where the page has no station. */
export function useStationAgent({ station, snapshot }: PageStation, options: UseStationAgentOptions): StationAgent {
  const { arrangement, settle: drawn } = options
  // The lists as the page has them when a tool asks, not as they were when the station was made.
  const latest = useRef(options)
  latest.current = options
  const state = useMemo(() => (snapshot ? stationState(snapshot) : null), [snapshot])
  const forAgent = useMemo(
    () => (station ? agentStation(station, arrangement, () => latest.current) : null),
    [station, arrangement],
  )
  // Read off the station as it stands when a tool asks: the status moves between two renders.
  const read = useCallback((page: AgentPageState) => stateOnRemote(page, station?.snapshot), [station])
  const settle = useMemo(() => settleOnRemote(drawn, () => station), [drawn, station])
  return { state, station: forAgent, read, settle }
}
