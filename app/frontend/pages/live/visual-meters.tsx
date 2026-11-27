// Small live bars: what a source of the music reads now, or how much of a visual shows. Drawn on frames, never in a render.

import { useEffect, useRef, useState } from 'react'

import { frameIntervalMs, infoProps, subscribeFrames, useFrameScheduler } from '@kieranklaassen/live-mix/react'
import { VISUAL_SOURCES, type VisualSet, type VisualSource } from '@kieranklaassen/live-mix/visuals'

import type { VisualLive } from './visual-live'

const METER_FPS = 24
/** A bar is not written again for less than this: a still music leaves the page alone. */
const STEP = 0.01

export interface LiveBarProps {
  /** What it reads, 0 to 1. Called on frames. */
  read: () => number
  /** It stands up rather than lies. */
  upright?: boolean
  className?: string
}

/** One bar, as long as what it reads. */
export function LiveBar({ read, upright = false, className = '' }: LiveBarProps) {
  const ref = useRef<HTMLElement>(null)
  const readNow = useRef(read)
  readNow.current = read
  const scheduler = useFrameScheduler()
  useEffect(() => {
    let shown = -1
    return subscribeFrames(scheduler, frameIntervalMs(METER_FPS), () => {
      const bar = ref.current
      if (!bar) return
      const value = Math.min(1, Math.max(0, readNow.current() || 0))
      if (Math.abs(value - shown) < STEP && (value > 0 || shown === 0)) return
      shown = value
      bar.style.transform = upright ? `scaleY(${value.toFixed(3)})` : `scaleX(${value.toFixed(3)})`
    })
  }, [scheduler, upright])
  return (
    <span aria-hidden="true" className={`al-live ${upright ? 'al-live--upright' : ''} ${className}`}>
      <i ref={ref} />
    </span>
  )
}

/** What each source is followed by in the piece, as "Night sea: Glow". */
function usersOf(set: VisualSet, labelOf: (id: string) => string): ReadonlyMap<VisualSource, readonly string[]> {
  const users = new Map<VisualSource, string[]>()
  for (const visual of set.list) {
    for (const [id, knob] of Object.entries(visual.knobs)) {
      if (knob.follows === null) continue
      const names = users.get(knob.follows) ?? []
      names.push(`${labelOf(visual.id)}: ${id[0].toUpperCase()}${id.slice(1)}`)
      users.set(knob.follows, names)
    }
  }
  return users
}

/** The sources the music has, whatever is selected: a visual's own stroke is read beside its knobs. */
const SOURCES = VISUAL_SOURCES.filter(({ id }) => id !== 'stroke')

interface MusicNowProps {
  set: VisualSet
  live: VisualLive
  labelOf: (id: string) => string
}

/** The music as the visuals hear it: one bar for each thing a knob can follow, the ones that are followed lit. Opens into a list with their names. */
export function MusicNow({ set, live, labelOf }: MusicNowProps) {
  const [open, setOpen] = useState(false)
  const users = usersOf(set, labelOf)
  return (
    <div
      className="shrink-0 border-b border-al-line"
      data-testid="visual-music"
      {...infoProps(
        'Music now',
        'What the visuals hear now, one bar for each thing a knob can follow: the mix and its low, mid and high, the kinds of sound, hits, cues, keys, the live input and the dials. Lit are the ones a knob of this piece follows.',
      )}
    >
      <button
        type="button"
        aria-expanded={open}
        onClick={() => setOpen((was) => !was)}
        className="al-music__head"
        data-testid="visual-music-open"
        {...infoProps('Music now', open ? 'Folds the list of what a knob can follow away; the bars stay.' : 'Opens the bars into a list that says what each of them is, and which knobs follow it.')}
      >
        <svg viewBox="0 0 8 8" width="7" height="7" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.2" className="shrink-0">
          <path d={open ? 'M1 2.5L4 5.5L7 2.5' : 'M2.5 1L5.5 4L2.5 7'} />
        </svg>
        <span className="shrink-0">Music now</span>
        <span className="al-music__bars">
          {SOURCES.map(({ id }) => (
            <LiveBar key={id} upright read={() => live.source(id, null)} className={users.has(id) ? 'al-live--on' : ''} />
          ))}
        </span>
      </button>
      {open && (
        <ul role="list" className="al-music__list" data-testid="visual-music-list">
          {SOURCES.map(({ id, name, what }) => {
            const by = users.get(id)
            return (
              <li
                key={id}
                className={`al-music__row ${by ? 'text-al-text' : 'text-al-dim'}`}
                title={what}
                {...infoProps(name, by ? `${what[0].toUpperCase()}${what.slice(1)}. Followed by ${by.slice(0, 4).join(', ')}${by.length > 4 ? ` and ${by.length - 4} more` : ''}.` : `${what[0].toUpperCase()}${what.slice(1)}. No knob of this piece follows it.`)}
              >
                <span className="truncate">{name}</span>
                <LiveBar read={() => live.source(id, null)} className={by ? 'al-live--on' : ''} />
              </li>
            )
          })}
        </ul>
      )}
    </div>
  )
}
