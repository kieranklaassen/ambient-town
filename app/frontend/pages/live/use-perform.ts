import { useCallback, useEffect, useMemo, useState, useSyncExternalStore, type RefObject } from 'react'

import {
  withScene,
  type ControlSurface,
  type PerformScene,
  type PerformSet,
  type SoundKind,
} from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'

import type { Arrangement, ArrangementSound } from './arrangement'
import { performDialMacro } from './map-targets'
import { DialMacro, PERFORM_DIALS, PerformRig, followPiece, ladderOf, storableSet, type RigMain } from './perform'
import { rigEngineOf } from './perform-engine'
import { deckSounds, nextSceneName, sceneIdFor, silentTracks, type DeckSound } from './perform-view'

// The page's performance: one rig for the page's life, fed the piece's set
// as the arrangement changes and handed the engine once there is one.

interface UsePerformOptions {
  arrangement: Arrangement
  engineRef: RefObject<LiveEngine | null>
  /** The engine exists: the rig plays on it from then on. */
  started: boolean
  /** The piece's sounds, in the order they were first used. */
  sounds: readonly ArrangementSound[]
  /** The colour each sound's strokes have on the field. */
  colours: ReadonlyMap<number, number>
  /** What kind of sound a sample is, where the page knows. */
  kindOf: (sampleId: number) => SoundKind | null
  /** The surfaces a key or a controller is mapped on: each dial is a macro there. */
  surfaces: readonly ControlSurface[]
  /** While this station is a remote: the main station's performance, and how a move is sent to it. */
  main?: RigMain | null
}

export interface Perform {
  rig: PerformRig
  /** The sounds a scene brings in and out: every painted sound with a stroke on the field, then the keys. */
  sounds: readonly DeckSound[]
  /** Something is not as the piece has it. */
  performing: boolean
  /** The tracks nothing is heard of right now, as one text that changes only when a sound crosses over. */
  silent: string
  /** Writes the set into the piece: one undo step. The three dials every piece has are not kept. */
  change: (next: PerformSet, label: string) => void
  /** Keeps what is sounding now as a new scene at the end of the row, and the music is in it from then. One undo step. */
  capture: () => PerformScene
}

export function usePerform({
  arrangement,
  engineRef,
  started,
  sounds,
  colours,
  kindOf,
  surfaces,
  main = null,
}: UsePerformOptions): Perform {
  const [rig] = useState(() => {
    const made = new PerformRig(arrangement.snapshot.perform, {
      bpm: () => arrangement.bpm,
      seed: () => arrangement.snapshot.seed,
    })
    made.setPiece(arrangement.snapshot.perform, ladderOf(arrangement.snapshot.sounds))
    return made
  })
  useEffect(() => followPiece(rig, arrangement), [arrangement, rig])
  useEffect(() => {
    const live = started ? engineRef.current : null
    if (!live) return
    rig.attach(rigEngineOf(live))
    // A track the graph made anew is ridden as the one before it was.
    const stop = live.onRendered(() => rig.refresh())
    return () => {
      stop()
      rig.detach()
    }
  }, [started, engineRef, rig])
  useEffect(() => {
    rig.setMain(main)
    return () => rig.setMain(null)
  }, [rig, main])
  useEffect(() => () => rig.dispose(), [rig])
  // A controller's knob given to a dial turns it, whatever the bottom bar shows.
  useEffect(() => {
    const stops = surfaces.flatMap((surface) =>
      PERFORM_DIALS.map((dial) =>
        surface.registerMacro(performDialMacro(dial.id), new DialMacro(rig, dial.id, dial.rest)),
      ),
    )
    return () => {
      for (const stop of stops) stop()
    }
  }, [surfaces, rig])

  const performing = useSyncExternalStore(rig.subscribe, () => rig.snapshot.performing)
  const silent = useSyncExternalStore(rig.subscribe, () => silentTracks(rig.snapshot))
  const deck: readonly DeckSound[] = useMemo(() => deckSounds(sounds, colours, kindOf), [sounds, colours, kindOf])
  const change = useCallback(
    (next: PerformSet, label: string) => arrangement.setPerform(storableSet(next), label),
    [arrangement],
  )
  const capture = useCallback(() => {
    const { set } = rig.snapshot
    const name = nextSceneName(set)
    const scene = rig.capture({ id: sceneIdFor(set, name), name })
    // On a remote the piece is the main station's to write: it keeps what sounds there under the same
    // name and id and goes to it, and the scene is in this piece when that edit arrives.
    if (main?.send('capture_scene', {})) return scene
    change(withScene(set, scene), 'Capture scene')
    // It is what is sounding: the music is in it from now, with nothing to morph.
    rig.go(scene.id, { quantize: 'none', morphBars: 0 })
    return scene
  }, [rig, change, main])
  return { rig, sounds: deck, performing, silent, change, capture }
}
