// The pedals on the picture, drawn: each of them the effect's own plate, where the piece says it lies.
//
// The layer lies over a picture and is as large as it. A pedal's middle is a share of the layer across and down,
// and its height a share of the layer's, so the same table shows in the tab, filling the window and in the window
// on a second screen. A plate here is the real effect (`DevicePlate` on the effect in the graph): its knobs stand
// where they stand and move as they are turned, its lamp is its bypass, its display shows what it does. It is
// only shown here: nothing on it takes a press, and it is turned in the bottom bar as ever.
//
// Where the page hands `edits`, a pedal is moved by dragging it and picked by a press. The window on a second
// screen is another document: the layer is rendered into it from this page, and asks that window for its size and
// its frames (`frame`), so it keeps moving while this page is covered.

import { useContext, useEffect, useRef, useState, type CSSProperties, type PointerEvent as ReactPointerEvent } from 'react'

import { deviceSkin, DevicePlate, type FrameScheduler, infoProps, LiveMixContext, LiveMixProvider, QUIET_SKIN } from '@kieranklaassen/live-mix/react'
import type { PedalPlace } from '@kieranklaassen/live-mix/visuals'

import type { LiveEngine } from '@/audio/live-engine'

import { pedalLabel, pedalZoom, type LaidPedal } from './visual-pedals'

/** How far the pointer goes before a press on a pedal is a drag, in px. */
const DRAG_FROM_PX = 3

export interface PedalMoves {
  /** A drag began: every move until `end` is one step. */
  begin(): void
  move(device: string, place: PedalPlace): void
  end(): void
  /** A pedal was pressed without being dragged. */
  pick(device: string): void
}

export interface VisualPedalLayerProps {
  live: LiveEngine | null
  pedals: readonly LaidPedal[]
  /** The pedal that is picked, by its effect's id: it is outlined where pedals can be moved. */
  picked?: string | null
  /** Handed where pedals can be moved here; left out, they are only shown. */
  moves?: PedalMoves
  /** The frames of the window the layer is drawn in, where that is not this page's. */
  frame?: FrameScheduler
  /** The theme the plates are lettered and shaded in, where the layer is not inside the page that says it. */
  theme?: string
  testId?: string
}

interface Drag {
  device: string
  pointer: number
  fromX: number
  fromY: number
  /** Where the pedal's middle was, in shares of the layer. */
  x: number
  y: number
  moved: boolean
}

export default function VisualPedalLayer({ live, pedals, picked = null, moves, frame, theme, testId = 'visual-pedals' }: VisualPedalLayerProps) {
  const layer = useRef<HTMLDivElement>(null)
  const around = useContext(LiveMixContext)
  // The layer's height in px: a pedal's size is a share of it.
  const [height, setHeight] = useState(0)
  useEffect(() => {
    const element = layer.current
    if (!element) return
    const measure = () => setHeight(element.clientHeight)
    measure()
    // Watched by the window the layer is in, which is another's on a second screen. That window's own change of
    // size is listened for too: it is what changes the layer there, and a browser without the watcher still has it.
    const view = element.ownerDocument.defaultView ?? window
    view.addEventListener('resize', measure)
    const Watcher = view.ResizeObserver
    const watched = typeof Watcher === 'function' ? new Watcher(measure) : null
    watched?.observe(element)
    return () => {
      view.removeEventListener('resize', measure)
      watched?.disconnect()
    }
  }, [])

  const drag = useRef<Drag | null>(null)
  const movesNow = useRef(moves)
  movesNow.current = moves

  function press(event: ReactPointerEvent<HTMLDivElement>, laid: LaidPedal) {
    if (!moves || event.button !== 0) return
    // The picture under it closes on a press where it fills the window: a pedal is not the picture.
    event.stopPropagation()
    event.currentTarget.setPointerCapture?.(event.pointerId)
    drag.current = { device: laid.pedal.device, pointer: event.pointerId, fromX: event.clientX, fromY: event.clientY, x: laid.pedal.x, y: laid.pedal.y, moved: false }
  }
  function carry(event: ReactPointerEvent<HTMLDivElement>) {
    const held = drag.current
    const box = layer.current?.getBoundingClientRect()
    if (!held || held.pointer !== event.pointerId || !box || box.width === 0 || box.height === 0) return
    const dx = event.clientX - held.fromX
    const dy = event.clientY - held.fromY
    if (!held.moved) {
      if (Math.hypot(dx, dy) < DRAG_FROM_PX) return
      held.moved = true
      movesNow.current?.begin()
    }
    movesNow.current?.move(held.device, { x: held.x + dx / box.width, y: held.y + dy / box.height })
  }
  function letGo(event: ReactPointerEvent<HTMLDivElement>) {
    const held = drag.current
    if (!held || held.pointer !== event.pointerId) return
    drag.current = null
    if (held.moved) movesNow.current?.end()
    else if (event.type === 'pointerup') movesNow.current?.pick(held.device)
  }
  // Taken away mid-drag (the tab put away, the picture closed): the step ends with it.
  useEffect(
    () => () => {
      if (drag.current?.moved) movesNow.current?.end()
      drag.current = null
    },
    [],
  )

  return (
    <div ref={layer} className="al-pedals lm-dense" data-lm-theme={theme} data-moves={moves ? '' : undefined} data-testid={testId}>
      {live !== null &&
        height > 0 &&
        pedals.map(({ pedal, effect }) => {
          const label = pedalLabel(effect)
          const place: CSSProperties = {
            left: `${pedal.x * 100}%`,
            top: `${pedal.y * 100}%`,
            transform: `translate(-50%, -50%) rotate(${pedal.turn}deg)`,
          }
          return (
            <div
              key={pedal.device}
              className="al-pedal"
              style={place}
              data-pedal={pedal.device}
              data-picked={moves && picked === pedal.device ? '' : undefined}
              data-map-skip=""
              onPointerDown={(event) => press(event, { pedal, effect })}
              onPointerMove={carry}
              onPointerUp={letGo}
              onPointerCancel={letGo}
              // A press on a pedal is its own: the picture under it does not take it for a click on itself.
              onClick={moves ? (event) => event.stopPropagation() : undefined}
              role={moves ? 'img' : undefined}
              aria-label={moves ? `${label}, on the picture` : undefined}
              {...(moves
                ? infoProps(
                    label,
                    'A pedal on the picture: the effect itself, with its knobs where they stand. Drag it to move it; a press picks it, and its size and its turn are under Pedals in the Visuals tab. It is turned in the bottom bar, where its channel is.',
                  )
                : {})}
            >
              {/* Shown, never played here: nothing on the plate takes a press or the focus. */}
              <div inert>
                {/* The master's effects are told by the master's own engine, as its chain is in the bottom bar. */}
                <LiveMixProvider
                  engine={effect.channel === 'master' ? live.effectsEngine : live.engine}
                  arbiter={live.arbiter}
                  frame={frame ?? around?.frame}
                  versions={around?.versions}
                >
                  <DevicePlate
                    device={effect.device}
                    skin={deviceSkin(effect.device) ?? QUIET_SKIN}
                    source={effect.source}
                    upright
                    showPresets={false}
                    style={{ zoom: pedalZoom(pedal.size, height) }}
                    data-testid="visual-pedal"
                  />
                </LiveMixProvider>
              </div>
            </div>
          )
        })}
    </div>
  )
}
