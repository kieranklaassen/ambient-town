import { useEffect, useRef, useState } from 'react'

import { controlTargetKey, type MappingTable } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'

import {
  MAP_SKIP,
  findMapSpots,
  mapSpotAt,
  shortSourceLabel,
  type MapKind,
  type MapTarget,
} from './map-targets'

// What a map mode lays over the page: a box on every control that can be
// given a key or a controller, with what it has written in it. The boxes are
// only drawn; the page under them is what is pressed. While the mode is on,
// a press on a control picks it and never reaches it. Shift and a press does
// reach it, so a tab can be switched without leaving the mode.

/** How often the boxes are put where their controls are now. */
const SCAN_MS = 250

interface Box {
  key: string
  label: string
  left: number
  top: number
  width: number
  height: number
}

/** The pointer events of a press, start to finish: all of them are kept from the control. */
const PRESS_EVENTS = [
  'pointerdown',
  'mousedown',
  'pointerup',
  'mouseup',
  'click',
  'dblclick',
  'contextmenu',
  'touchstart',
  'touchend',
] as const

/** True when the element is what is seen at its own middle: not scrolled out of its pane, nor under a sheet. */
function inSight(element: HTMLElement, bounds: DOMRect): boolean {
  if (bounds.width <= 0 || bounds.height <= 0) return false
  const x = bounds.left + bounds.width / 2
  const y = bounds.top + bounds.height / 2
  if (x < 0 || y < 0 || x > window.innerWidth || y > window.innerHeight) return false
  const top = document.elementFromPoint(x, y)
  return top !== null && (element === top || element.contains(top) || top.contains(element))
}

function sameBoxes(a: readonly Box[], b: readonly Box[]): boolean {
  return (
    a.length === b.length &&
    a.every((box, index) => {
      const other = b[index]
      return (
        box.key === other.key &&
        box.left === other.left &&
        box.top === other.top &&
        box.width === other.width &&
        box.height === other.height
      )
    })
  )
}

interface MapOverlayProps {
  kind: MapKind
  /** The mode's mappings: a control that has one says which key or controller it is. */
  table: MappingTable
  /** The picked control's target key. */
  selectedKey: string | null
  /** MIDI Map is waiting for the controller to be moved. */
  waiting: boolean
  live: LiveEngine | null
  onSelect: (target: MapTarget) => void
}

export default function MapOverlay({ kind, table, selectedKey, waiting, live, onSelect }: MapOverlayProps) {
  const [boxes, setBoxes] = useState<readonly Box[]>([])
  const onSelectRef = useRef(onSelect)
  onSelectRef.current = onSelect

  // The boxes follow the page: a tab switched, a pane resized, a list scrolled.
  useEffect(() => {
    const root = document.querySelector<HTMLElement>('.workstation-shell') ?? document.body
    let frame = 0
    const scan = () => {
      const next: Box[] = []
      for (const spot of findMapSpots(root, live)) {
        const bounds = spot.element.getBoundingClientRect()
        if (!inSight(spot.element, bounds)) continue
        next.push({
          key: spot.key,
          label: spot.label,
          left: Math.round(bounds.left),
          top: Math.round(bounds.top),
          width: Math.round(bounds.width),
          height: Math.round(bounds.height),
        })
      }
      setBoxes((previous) => (sameBoxes(previous, next) ? previous : next))
    }
    const soon = () => {
      cancelAnimationFrame(frame)
      frame = requestAnimationFrame(scan)
    }
    scan()
    const timer = setInterval(scan, SCAN_MS)
    window.addEventListener('scroll', soon, true)
    window.addEventListener('resize', soon)
    return () => {
      clearInterval(timer)
      cancelAnimationFrame(frame)
      window.removeEventListener('scroll', soon, true)
      window.removeEventListener('resize', soon)
    }
  }, [live])

  // A press on a control picks it. Taken before the page hears of it, so the control does nothing.
  useEffect(() => {
    // The control is picked where the press opens, not at its click: keeping
    // the first event of a press from the page is what keeps the click from
    // ever coming after it. A click of its own, which no press was behind (a
    // key on a focused control, `element.click()`), picks where it comes: its
    // `detail` is the press it came of, 0 when there was none.
    const opens = 'PointerEvent' in window ? 'pointerdown' : 'mousedown'
    const take = (event: Event) => {
      if ((event as MouseEvent).shiftKey) return
      const spot = mapSpotAt(event.target, live)
      if (!spot) return
      event.preventDefault()
      event.stopPropagation()
      const picks = event.type === opens || (event.type === 'click' && (event as MouseEvent).detail === 0)
      if (picks) onSelectRef.current(spot)
    }
    const options = { capture: true, passive: false } as const
    for (const type of PRESS_EVENTS) window.addEventListener(type, take, options)
    return () => {
      for (const type of PRESS_EVENTS) window.removeEventListener(type, take, options)
    }
  }, [live])

  const sources = new Map(table.map((mapping) => [controlTargetKey(mapping.target), mapping.source]))

  return (
    <div
      className="al-map-layer"
      aria-hidden="true"
      data-testid="map-overlay"
      data-map-kind={kind}
      data-map-spots={boxes.length}
      {...{ [MAP_SKIP]: '' }}
    >
      {boxes.map((box) => {
        const source = sources.get(box.key)
        const selected = box.key === selectedKey
        return (
          <div
            key={box.key}
            className={`al-map-box ${source ? 'al-map-box--mapped' : ''} ${selected ? 'al-map-box--selected' : ''}`}
            style={{ left: box.left, top: box.top, width: box.width, height: box.height }}
            data-map-key={box.key}
            data-map-label={box.label}
            data-mapped={source ? shortSourceLabel(source) : undefined}
            data-selected={selected || undefined}
          >
            {(source || (selected && waiting)) && (
              <span className="al-map-box__source">{source ? shortSourceLabel(source) : '…'}</span>
            )}
          </div>
        )
      })}
    </div>
  )
}
