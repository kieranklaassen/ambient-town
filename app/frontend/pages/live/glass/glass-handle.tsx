import { useRef, type PointerEvent as ReactPointerEvent } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { GLASS_HEIGHT_MIN, type GlassPrefsStore } from './glass-prefs'

/** What is left of the screen over the glass, at the least: the field is still seen, and its handle still reached. */
const LEFT_OVER_PX = 150
const KEY_STEP_PX = 24

/** The upper edge of the glass: dragged, the glass is taller or lower, and pressed twice it is as tall as it was by itself. */
export function GlassHandle({ prefs }: { prefs: GlassPrefsStore }) {
  const drag = useRef<{ id: number; from: number; height: number } | null>(null)
  const heightOf = (handle: Element) => handle.parentElement?.getBoundingClientRect().height ?? GLASS_HEIGHT_MIN
  const put = (height: number) =>
    prefs.change({ height: Math.round(Math.min(Math.max(GLASS_HEIGHT_MIN, window.innerHeight - LEFT_OVER_PX), Math.max(GLASS_HEIGHT_MIN, height))) })
  const end = (event: ReactPointerEvent) => {
    if (drag.current?.id === event.pointerId) drag.current = null
  }
  return (
    <div
      role="separator"
      aria-orientation="horizontal"
      aria-label="Height of the glass"
      tabIndex={0}
      className="al-glassbar__handle"
      data-testid="glass-height"
      onPointerDown={(event) => {
        if (event.button !== 0) return
        drag.current = { id: event.pointerId, from: event.clientY, height: heightOf(event.currentTarget) }
        try {
          event.currentTarget.setPointerCapture(event.pointerId)
        } catch {
          // No such pointer to hold: its moves over the handle are enough.
        }
      }}
      onPointerMove={(event) => {
        const held = drag.current
        if (held?.id === event.pointerId) put(held.height + held.from - event.clientY)
      }}
      onPointerUp={end}
      onPointerCancel={end}
      onDoubleClick={() => prefs.change({ height: null })}
      onKeyDown={(event) => {
        const by = event.key === 'ArrowUp' ? KEY_STEP_PX : event.key === 'ArrowDown' ? -KEY_STEP_PX : 0
        if (by === 0) return
        event.preventDefault()
        put(heightOf(event.currentTarget) + by)
      }}
      {...infoProps(
        'Height of the glass',
        'Drag the upper edge of the glass to make it taller or lower; more rows of keys come as there is room for them. Pressed twice quickly it is as tall as it is by itself. The arrow keys move it too.',
      )}
    />
  )
}
