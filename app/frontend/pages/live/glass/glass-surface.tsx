import { useEffect, useRef } from 'react'

import { type DeviceSkin, infoProps } from '@kieranklaassen/live-mix/react'

import type { FingerHands } from '@/audio/finger-hands'

import type { GlassPiece, GlassSheet } from './glass-layout'
import type { GlassPrefsStore } from './glass-prefs'
import { GlassStage } from './glass-stage'
import { useValue } from '../value-store'

export interface GlassSurfaceProps {
  hands: Pick<FingerHands, 'play' | 'cut'>
  prefs: GlassPrefsStore
  piece: GlassPiece
  /** The plate of what plays: the light is in its colour. */
  skin: Pick<DeviceSkin, 'plate' | 'accent'> | null
  /** The notes the latch holds. */
  latched: readonly number[]
  /** What plays, by name. */
  name: string
  /** Whether what plays hears a finger bend, press and slide. */
  fingers: boolean
  /** The light goes a little over the upper edge, onto what lies behind the glass. */
  spill?: boolean
  onLaid?: (sheet: Pick<GlassSheet, 'rows' | 'rowsMost'>) => void
}

/** The glass itself: one canvas that is played (`glass-stage.ts`). What happens on it many times a second stays out of React. */
export default function GlassSurface({ hands, prefs, piece, skin, latched, name, fingers, spill = false, onLaid }: GlassSurfaceProps) {
  const glass = useRef<HTMLDivElement | null>(null)
  const canvas = useRef<HTMLCanvasElement | null>(null)
  const stage = useRef<GlassStage | null>(null)
  const laid = useRef(onLaid)
  laid.current = onLaid
  const chosen = useValue(prefs)

  useEffect(() => {
    if (!glass.current || !canvas.current) return
    const made = new GlassStage(glass.current, canvas.current, {
      hands,
      onFelt: () => prefs.change({ felt: true }),
      onLaid: (sheet) => laid.current?.(sheet),
    })
    stage.current = made
    return () => {
      stage.current = null
      made.dispose()
    }
  }, [hands, prefs])

  const { kit, locked, low } = piece
  const { root, scale } = piece.scale
  useEffect(() => {
    stage.current?.set({ prefs: chosen, piece: { kit, locked, low, scale: { root, scale } }, skin })
  }, [hands, prefs, chosen, kit, locked, low, root, scale, skin])
  useEffect(() => stage.current?.stand(latched), [hands, prefs, latched])

  return (
    <div
      ref={glass}
      className={`al-glass ${spill ? 'al-glass--spill' : ''}`}
      role="group"
      aria-label={`Glass: plays ${name}`}
      data-testid="glass"
      {...infoProps(
        'Glass',
        fingers
          ? `Every finger plays a note of ${name}. Slide sideways to bend that note into the next, press to lean into it, and move up or down the key to change its colour.`
          : `Every finger plays a note of ${name}. It hears no bend, press or slide: a note is as it was struck.`,
      )}
    >
      <canvas ref={canvas} className={`al-glass__keys ${spill ? 'al-glass__keys--spill' : ''}`} aria-hidden="true" />
    </div>
  )
}
