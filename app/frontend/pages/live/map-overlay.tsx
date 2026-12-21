import { useEffect, useRef, useState, type CSSProperties } from 'react'

import { controlTargetKey, type ControlTarget, type MappingTable } from '@kieranklaassen/live-mix'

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
// reach it, so a tab can be switched without leaving the mode; and so does
// the end of a press that was already down when the mode came on.
//
// The control is picked at the click a press ends in, whatever made the
// press: a mouse, a pen, a finger, Return on a focused button. So a finger's
// own events are kept from the control but left to the browser: a touch that
// is cancelled where it starts never ends in a click, and cannot scroll the
// pane it started on either.

/** How often the boxes are put where their controls are now. */
const SCAN_MS = 250

/** Higher than this a fader stands upright: one that lies flat is as low as a cell, with its figure where the mark would be. */
const UPRIGHT_PX = 40

/**
 * Wider than this a pan has its figure under its dial, and the mute beside it lies over its side: its key stands clear of
 * that. No wider than its dial, the key stands at the dial's side, off the line that says where the pan is.
 */
const DIAL_PX = 40

/**
 * True for what holds its key inside its corner: the pan of a strip, and its fader where that stands upright. Neither
 * has a word there, and what stands over them has. Everything else says what it is along its top, a dial and a card as
 * a cell does, so its key is on the edge.
 */
function holdsKey(target: ControlTarget, height: number): boolean {
  if (target.kind !== 'strip' && target.kind !== 'master') return false
  return target.control === 'pan' || (target.control === 'level' && height > UPRIGHT_PX)
}

interface Box {
  key: string
  label: string
  left: number
  top: number
  width: number
  height: number
  /** Its key stands inside its corner, not on its edge. */
  holds: boolean
}

/** What a press is to a mouse or a pen, and the click any press ends in: kept from the control, with what the browser would do of its own. */
const PRESS_EVENTS = ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click', 'dblclick', 'contextmenu'] as const

/** What a finger sends besides: kept from the control and nothing more, so the tap still ends in its click and a drag still scrolls. */
const TOUCH_EVENTS = ['touchstart', 'touchend'] as const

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
  /** The map that is being made: the keys', the controllers', or the voice's (`use-voice-map.ts`). */
  kind: MapKind | 'voice'
  /**
   * With this, only the controls it says yes to are marked and picked: the
   * rest of the page works as it always does.
   */
  only?: (target: ControlTarget) => boolean
  /** The mode's mappings: a control that has one says which key or controller it is. */
  table: MappingTable
  /** The picked control's target key. */
  selectedKey: string | null
  /** MIDI Map is waiting for the controller to be moved. */
  waiting: boolean
  live: LiveEngine | null
  onSelect: (target: MapTarget) => void
}

export default function MapOverlay({ kind, only, table, selectedKey, waiting, live, onSelect }: MapOverlayProps) {
  const [boxes, setBoxes] = useState<readonly Box[]>([])
  const onSelectRef = useRef(onSelect)
  onSelectRef.current = onSelect
  const onlyRef = useRef(only)
  onlyRef.current = only

  // The boxes follow the page: a tab switched, a pane resized, a list scrolled.
  useEffect(() => {
    const root = document.querySelector<HTMLElement>('.workstation-shell') ?? document.body
    let frame = 0
    const scan = () => {
      const next: Box[] = []
      for (const spot of findMapSpots(root, live)) {
        if (onlyRef.current && !onlyRef.current(spot.target)) continue
        const bounds = spot.element.getBoundingClientRect()
        if (!inSight(spot.element, bounds)) continue
        next.push({
          key: spot.key,
          label: spot.label,
          left: Math.round(bounds.left),
          top: Math.round(bounds.top),
          width: Math.round(bounds.width),
          height: Math.round(bounds.height),
          holds: holdsKey(spot.target, bounds.height),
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
    const spotOf = (event: Event) => {
      if ((event as MouseEvent | TouchEvent).shiftKey) return null
      const spot = mapSpotAt(event.target, live)
      return spot && onlyRef.current && !onlyRef.current(spot.target) ? null : spot
    }
    // The presses the mode took as they went down. A press ends where it
    // began: one that is the control's own (it was down before the mode came
    // on, or went down with Shift) has its release left to the control too,
    // which would otherwise stay held: a fader following the pointer with no
    // button down.
    const taken = new Set<string>()
    const pressOf = (event: Event) =>
      event.type.startsWith('mouse') ? 'mouse' : `pointer:${(event as PointerEvent).pointerId}`
    const take = (event: Event) => {
      const spot = spotOf(event)
      if (event.type === 'pointerdown' || event.type === 'mousedown') {
        if (spot) taken.add(pressOf(event))
        else taken.delete(pressOf(event))
      } else if (event.type === 'pointerup' || event.type === 'mouseup') {
        if (!taken.delete(pressOf(event))) return
      }
      if (!spot) return
      event.preventDefault()
      event.stopPropagation()
      if (event.type === 'click') onSelectRef.current(spot)
    }
    const keep = (event: Event) => {
      if (spotOf(event)) event.stopPropagation()
    }
    const taking = { capture: true, passive: false } as const
    const keeping = { capture: true, passive: true } as const
    for (const type of PRESS_EVENTS) window.addEventListener(type, take, taking)
    for (const type of TOUCH_EVENTS) window.addEventListener(type, keep, keeping)
    return () => {
      for (const type of PRESS_EVENTS) window.removeEventListener(type, take, taking)
      for (const type of TOUCH_EVENTS) window.removeEventListener(type, keep, keeping)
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
            // Its place is told to what stands on its corner too, which stops at the window's edge.
            style={{ left: box.left, top: box.top, width: box.width, height: box.height, '--al-box-top': `${box.top}px` } as CSSProperties}
            data-map-key={box.key}
            data-map-label={box.label}
            data-mapped={source ? shortSourceLabel(source) : undefined}
            data-selected={selected || undefined}
            data-holds={box.holds ? (box.width > DIAL_PX ? 'wide' : 'dial') : undefined}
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
