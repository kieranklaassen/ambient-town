// One still of a visual, as a tile or a small picture beside a name.

import { useEffect, useRef, useState } from 'react'

import { isVisualKind, visualStyle } from '@kieranklaassen/live-mix/visuals'

import { useStylePresets } from './visual-presets'
import { styleStill, useDrawnStill, type StillOf } from './visual-stills'

/** What a bend does, as a mark: it paints nothing of its own to show. */
const BEND_MARKS: Readonly<Record<string, string>> = {
  trails: 'M4 14c4-6 8-6 12 0M8 14c4-6 8-6 12 0M12 14c4-6 8-6 12 0M16 14c4-6 8-6 12 0',
  mirror: 'M16 2v14M13 5L5 13h8zM19 5l8 8h-8z',
  spin: 'M24 9a8 5 0 1 1-3-4M21 1v4h-4',
  grain: 'M6 5h1M11 8h1M8 12h1M15 4h1M19 10h1M14 14h1M24 6h1M22 13h1M26 10h1M4 9h1',
}

export interface VisualStillProps extends StillOf {
  /** A preset that is known by its id alone: fetched once the still is in sight. */
  preset?: string | null
  className?: string
}

/** Whether an element has come into sight, or near it. Once it has, it stays so. */
function useSeen(wanted: boolean) {
  const ref = useRef<HTMLSpanElement>(null)
  const [seen, setSeen] = useState(false)
  useEffect(() => {
    const element = ref.current
    if (!wanted || seen || !element) return
    if (typeof IntersectionObserver !== 'function') return
    const watch = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) setSeen(true)
    })
    watch.observe(element)
    return () => watch.disconnect()
  }, [wanted, seen])
  return { ref, seen }
}

/** The still: what was drawn beforehand, or is drawn once it is in sight, over the style's own until then. */
export default function VisualStill({ kind, variation, worn: given, preset = null, className = '' }: VisualStillProps) {
  const style = visualStyle(kind) !== undefined
  const named = given === null ? preset : null
  const kept = style && given === null && named === null ? styleStill(kind, variation) : null
  const { ref, seen } = useSeen(style && kept === null)
  const presets = useStylePresets(style && named !== null && seen ? kind : null)
  const worn = given ?? presets?.find((entry) => entry.id === named) ?? null
  const drawn = useDrawnStill({ kind, variation, worn }, style && kept === null && seen && (named === null || worn !== null))
  const own = kept ?? drawn
  const under = own === null && style ? styleStill(kind, worn?.variation ?? variation) : null
  return (
    <span ref={ref} aria-hidden="true" className={`al-still ${className}`} data-drawn={own === null ? undefined : ''}>
      {own !== null ? (
        <img src={own} alt="" draggable={false} loading="lazy" decoding="async" />
      ) : under !== null ? (
        <img src={under} alt="" draggable={false} loading="lazy" decoding="async" className="al-still__under" />
      ) : isVisualKind(kind) && !style ? (
        <svg viewBox="0 0 32 18" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinecap="round" strokeLinejoin="round">
          <path d={BEND_MARKS[kind] ?? 'M6 9h20'} />
        </svg>
      ) : null}
    </span>
  )
}
