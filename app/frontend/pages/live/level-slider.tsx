import { useRef } from 'react'

import { FADER_MIN_DB, faderDbToLevel, levelToFaderDb } from '@kieranklaassen/live-mix/react'

import { Slider, type SliderProps } from '@/pro'

const inParts = (level: number, parts: number): number => Math.round(levelToFaderDb(level) * parts) / parts

/** A level in dB to a tenth, which is what one is read to. */
export const shownDb = (level: number): number => inParts(level, 10)

/** A level in dB as it is read out: "−6.0 dB", "+1.5 dB", and "−∞ dB" at the bottom. */
export function dbText(db: number): string {
  if (db <= FADER_MIN_DB) return '−∞ dB'
  const tenths = Math.round(db * 10) / 10
  return `${tenths < 0 ? '−' : tenths > 0 ? '+' : ''}${Math.abs(tenths).toFixed(1)} dB`
}

/** What a level the page keeps as a factor (1 is 0 dB) reads and is set to in dB. */
export interface LevelInDb {
  db: number
  /** The hand takes it: until it lets go, `levelAt` knows the level that was there. */
  take: () => void
  levelAt: (db: number) => number
}

/**
 * The two ways over between a level and its figure in dB, in tenths, or in hundredths for a control that has finer
 * steps with Shift. A level a session holds may lie between two of those, and so may its usual one and the most it
 * takes: where a control comes back to one of them, it is that level to the last digit, so a move that is called off
 * leaves nothing to undo.
 */
export function useLevelInDb(level: number, usual: number, most: number, parts: 10 | 100 = 10): LevelInDb {
  // The usual level and the most have a tenth to themselves: it is what a hand stops at on the way.
  const db = level === usual || level === most ? shownDb(level) : inParts(level, parts)
  const taken = useRef({ db, level })
  return {
    db,
    take: () => {
      taken.current = { db, level }
    },
    levelAt: (at) => {
      if (at === taken.current.db) return taken.current.level
      if (at === shownDb(usual)) return usual
      return at >= shownDb(most) ? most : faderDbToLevel(at)
    },
  }
}

export type LevelSliderProps = Omit<
  SliderProps,
  'value' | 'min' | 'max' | 'step' | 'whole' | 'unit' | 'format' | 'taper' | 'origin' | 'onMove' | 'onDone'
> & {
  /** As a factor: 1 is 0 dB, 0 is silent. */
  level: number
  /** The most it takes, as a factor. */
  most: number
  onLevel: (level: number) => void
}

/**
 * A level as a line to move along, read and typed in dB as the fader of a strip is. The page, the agent's tools and
 * the undo history keep the factor. It stands muted at its usual level.
 */
export function LevelSlider({ level, most, usual, onLevel, onGrab, ...slider }: LevelSliderProps) {
  const { db, take, levelAt } = useLevelInDb(level, usual, most, 100)
  return (
    <Slider
      {...slider}
      // More of its line is near 0 dB, where a level is set, and it is filled from silence up.
      taper="db"
      origin={FADER_MIN_DB}
      value={db}
      min={FADER_MIN_DB}
      max={shownDb(most)}
      step={0.1}
      usual={shownDb(usual)}
      unit="dB"
      format={dbText}
      data-usual={level === usual ? '' : undefined}
      onGrab={() => {
        take()
        onGrab?.()
      }}
      onMove={(at) => onLevel(levelAt(at))}
    />
  )
}
