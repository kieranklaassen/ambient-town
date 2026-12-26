// What the page hands every glass it shows, in the Keys chain and in focus mode: the fingers' way to the
// notes, the piece's scale, and what is said of an instrument that hears no fingers.

import { useMemo, useState } from 'react'

import { isKitInstrument } from '@kieranklaassen/live-mix/dsp'

import { FingerHands } from '@/audio/finger-hands'
import { playsLow } from '@/audio/families'
import { hearsFingers } from '@/audio/hears-fingers'
import type { LiveEngine } from '@/audio/live-engine'
import type { NoteRouter, ScaleLock } from '@/audio/play-tools'

import { INSTRUMENT_SKINS } from '../instrument-skins'
import { useRenderCount } from '../use-render-count'
import { GlassPrefsStore } from './glass-prefs'
import type { GlassSurfaceProps } from './glass-surface'
import { playedName } from './played-instrument'

export interface GlassPlay extends Omit<GlassSurfaceProps, 'onLaid'> {
  /** Why a finger bends nothing here; null where it does. */
  quiet: string | null
}

/** One store and one way in for the page's life. */
export function useGlassHands(router: NoteRouter, storage: Pick<Storage, 'getItem' | 'setItem'> | null) {
  return useState(() => ({ prefs: new GlassPrefsStore(storage), hands: new FingerHands(() => router, 'glass') }))[0]
}

export interface GlassPlayOptions {
  glass: ReturnType<typeof useGlassHands>
  /** Null until audio has started, and on a remote. */
  live: LiveEngine | null
  instrumentId: string
  scale: ScaleLock
  /** The scale lock is on. */
  locked: boolean
  latched: readonly number[]
}

export function useGlassPlay({ glass, live, instrumentId, scale, locked, latched }: GlassPlayOptions): GlassPlay {
  // Another instrument or a note maker is heard once the graph has caught up with the piece.
  useRenderCount(live)
  const name = playedName(live, instrumentId)
  const kit = isKitInstrument(instrumentId)
  const maker = live?.makerPlays === true
  const fingers = live ? live.fingers : hearsFingers(instrumentId)
  const quiet = fingers ? null : maker ? 'Notes writes what sounds, so fingers strike and do not bend' : `${name} plays each note as it is struck: no bend, press or slide`
  const low = playsLow(instrumentId)
  const piece = useMemo(() => ({ scale, locked, kit, low }), [scale, locked, kit, low])
  return { ...glass, piece, skin: INSTRUMENT_SKINS[instrumentId] ?? null, latched, name, fingers, quiet }
}
