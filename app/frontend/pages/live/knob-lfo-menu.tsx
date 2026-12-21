// An LFO on any knob of an effect: a right-click on the knob opens the app's
// menu with its one row (Add LFO, or LFO settings and Remove LFO for a knob
// that has one), and the settings are a small panel that opens over the knob
// from that row: the shape, the rate and how far it swings. A knob that is not
// an effect's takes no LFO, and its menu is one note that says so
// (`OtherKnobMenu`): a right-click on a knob never does nothing.
//
// The LFO itself is two things the arrangement has always carried (a
// modulator and a route, `audio/knob-lfo.ts`), so every edit here is an
// operation on the document: saved with the piece, undone and redone with
// everything else. The knob shows it without anything from here: the kit
// draws the swing and the moving value from the effect itself.

import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  useSyncExternalStore,
  type KeyboardEvent as ReactKeyboardEvent,
  type MouseEvent as ReactMouseEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import type { Device, Score } from '@kieranklaassen/live-mix'
import type { ProSlider } from '@kieranklaassen/live-mix/pro-ui'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  KNOB_LFO_DEFAULT,
  KNOB_LFO_RATE,
  KNOB_LFO_SHAPES,
  KNOB_LFO_SHAPE_INFO,
  KNOB_LFO_SHAPE_NAMES,
  describeKnobLfo,
  formatKnobLfoDepth,
  formatKnobLfoRate,
  knobLfoBlock,
  knobLfoOf,
  readKnobLfoRate,
  removeKnobLfoOp,
  setKnobLfoOp,
  type KnobLfo,
  type KnobLfoShape,
} from '@/audio/knob-lfo'
import type { LiveEngine } from '@/audio/live-engine'
import { ownKey } from '@/audio/own-key'
import { Slider } from '@/pro'

import ContextMenu, { MenuItem, MenuNote, type MenuAt } from './context-menu'
import { keysLine } from './info-keys'
import { Keycap, pickerPlace, tabStops, type PickerPlace } from './picker'
import { resetFocusedControl } from './use-live-shortcuts'

/**
 * The rate's slider reads a typed figure as this page writes it: `8 s` is one cycle in eight seconds. A figure
 * says less than the rate it stands for, so one that was opened and left as it stood is none: NaN changes nothing.
 */
function readsRates(slider: ProSlider | null) {
  if (slider) slider.parse = (text) => (text.trim() === formatKnobLfoRate(slider.value) ? NaN : readKnobLfoRate(text, slider.value))
}

/** The depth's slider reads a typed figure with the sign it is written with too: `±65%` is 65. */
function readsDepths(slider: ProSlider | null) {
  if (!slider) return
  const { parse } = Object.getPrototypeOf(slider) as ProSlider
  slider.parse = (text) => parse.call(slider, text.replace('±', ''))
}

const depthText = (percent: number) => formatKnobLfoDepth(percent / 100)

/** The names the panel's cells wear: a cell is narrow, and the info view says the rest. */
const SHAPE_CELLS: Readonly<Record<KnobLfoShape, string>> = {
  sine: 'Sine',
  triangle: 'Tri',
  rampUp: 'Up',
  rampDown: 'Down',
  square: 'Sq',
  steps: 'Step',
  drift: 'Drift',
}

const PANEL_WIDTH = 300
export const PANEL_HEIGHT = 36 + 32 + 3 * 28 + 8

/** A knob of an effect of the chain, as a right-click found it. */
export interface KnobSpot {
  device: Device
  param: string
  /** The knob on the page: the panel opens over it, and the focus goes back to it. */
  element: HTMLElement
}

/** The knob an event landed on, among the devices of a chain, or null when it landed on none. */
export function knobSpotAt(target: EventTarget | null, inserts: readonly Device[]): KnobSpot | null {
  if (typeof Element === 'undefined' || !(target instanceof Element)) return null
  const knob = target.closest<HTMLElement>('[data-lm-param]')
  const slot = knob?.closest('[data-lm-insert]')
  const param = knob?.getAttribute('data-lm-param')
  if (!knob || !slot || !param) return null
  const device = inserts[Number(slot.getAttribute('data-lm-insert'))]
  return device && ownKey(device.params, param) ? { device, param, element: knob } : null
}

/** Where a knob's menu opens: at the pointer, or at the knob for the menu key, which has no pointer. */
function menuAt(event: { clientX: number; clientY: number }, knob: HTMLElement): MenuAt {
  if (event.clientX !== 0 || event.clientY !== 0) return { x: event.clientX, y: event.clientY }
  const box = knob.getBoundingClientRect()
  return { x: Math.round(box.left + box.width / 2), y: Math.round(box.top + box.height / 2) }
}

function useScore(live: LiveEngine | null): Score | null {
  const subscribe = useCallback(
    (listener: () => void) => live?.document.onChange(() => listener()) ?? (() => {}),
    [live],
  )
  const read = useCallback(() => live?.arbiter.score ?? null, [live])
  return useSyncExternalStore(subscribe, read, read)
}

/** What a knob is called: the effect's name, then the knob's. */
function knobName(live: LiveEngine, { device, param }: KnobSpot): string {
  const effect = live.engine.devices.get(device.id)?.name ?? device.id
  return `${effect} ${device.params[param]?.name || param}`
}

/**
 * The line a knob of the chain says in the info view after what it does:
 * what moves it, or that a right-click can put an LFO on it. Nothing for a
 * knob that cannot take one.
 */
export function knobLfoHint(live: LiveEngine | null, device: Device, param: string): string | undefined {
  if (!live) return undefined
  const id = live.arbiter.deviceIdFor(device)
  if (knobLfoBlock(device, id !== undefined, param) !== null || id === undefined) return undefined
  const lfo = knobLfoOf(live.arbiter.score, id, param)
  return lfo
    ? `An LFO moves it: ${describeKnobLfo(lfo)}. The faint arc is its swing, the bright one the value now. Right-click to change it.`
    : 'Right-click to put an LFO on it.'
}

interface KnobLfoState {
  /** For the chain's own element: opens the menu on a knob. */
  onContextMenu: (event: ReactMouseEvent<HTMLElement>) => void
  /** For the chain's `knobHint`. */
  hint: (device: Device, param: string) => string | undefined
  /** The menu or the panel, while one is open. */
  layer: ReactNode
}

/** The LFO menu and panel of one chain of effects. */
export function useKnobLfo(live: LiveEngine | null, inserts: readonly Device[]): KnobLfoState {
  const [menu, setMenu] = useState<(KnobSpot & { x: number; y: number }) | null>(null)
  const [panel, setPanel] = useState<KnobSpot | null>(null)
  const score = useScore(live)

  const onContextMenu = (event: ReactMouseEvent<HTMLElement>) => {
    if (!live) return
    const spot = knobSpotAt(event.target, inserts)
    if (!spot) return
    event.preventDefault()
    setPanel(null)
    setMenu({ ...spot, ...menuAt(event, spot.element) })
  }

  const hint = useCallback((device: Device, param: string) => knobLfoHint(live, device, param), [live])

  let layer: ReactNode = null
  if (live && score && menu) {
    layer = (
      <KnobLfoMenu
        live={live}
        score={score}
        spot={menu}
        at={{ x: menu.x, y: menu.y }}
        onClose={() => setMenu(null)}
        onSettings={() => setPanel({ device: menu.device, param: menu.param, element: menu.element })}
      />
    )
  } else if (live && score && panel) {
    layer = <KnobLfoPanel live={live} score={score} spot={panel} onClose={() => setPanel(null)} />
  }
  return { onContextMenu, hint, layer }
}

/** One edit of the arrangement, as a step of its own. */
function applyStep(live: LiveEngine, op: ReturnType<typeof setKnobLfoOp>, label: string) {
  if (!op) return
  live.arbiter.apply(op, { label })
  live.arbiter.endGesture()
}

function KnobLfoMenu({
  live,
  score,
  spot,
  at,
  onClose,
  onSettings,
}: {
  live: LiveEngine
  score: Score
  spot: KnobSpot
  at: { x: number; y: number }
  onClose: () => void
  onSettings: () => void
}) {
  const id = live.arbiter.deviceIdFor(spot.device)
  const name = knobName(live, spot)
  const block = knobLfoBlock(spot.device, id !== undefined, spot.param)
  const lfo = id !== undefined ? knobLfoOf(score, id, spot.param) : null

  return (
    <ContextMenu at={at} label={`${name} menu`} onClose={onClose} testId="knob-menu">
      <MenuNote>{name}</MenuNote>
      {block !== null || id === undefined ? (
        <MenuItem
          label="Add LFO"
          held={block ?? 'This effect is not kept with the piece.'}
          info={{ title: 'Add LFO', text: 'Puts an LFO on this knob: something that turns it up and down by itself.' }}
          onPick={() => {}}
          testId="knob-menu-add-lfo"
        />
      ) : lfo ? (
        <>
          <MenuItem
            label={`LFO: ${describeKnobLfo(lfo)}`}
            info={{
              title: 'LFO settings',
              text: 'Opens the settings of the LFO on this knob: its shape, how fast it goes and how far it swings.',
            }}
            onPick={onSettings}
            testId="knob-menu-lfo-settings"
          />
          <MenuItem
            label="Remove LFO"
            info={{
              title: 'Remove LFO',
              text: 'Takes the LFO off this knob. The knob stays where it is set, and undo brings the LFO back.',
            }}
            onPick={() => {
              const at = live.arbiter.deviceIdFor(spot.device)
              if (at !== undefined) applyStep(live, removeKnobLfoOp(live.arbiter.score, at, spot.param), 'Remove LFO')
            }}
            testId="knob-menu-remove-lfo"
          />
        </>
      ) : (
        <MenuItem
          label="Add LFO"
          info={{
            title: 'Add LFO',
            text: `Puts an LFO on this knob: it swings the value around where the knob is set, by itself, and is saved with the piece. It starts as ${describeKnobLfo(KNOB_LFO_DEFAULT).toLowerCase()} and its settings open at once.`,
          }}
          onPick={() => {
            // The piece as it is at the press, not as the menu was drawn: an agent may have taken the effect out meanwhile.
            const at = live.arbiter.deviceIdFor(spot.device)
            if (at === undefined) return
            applyStep(live, setKnobLfoOp(live.arbiter.score, at, spot.param), 'Add LFO')
            onSettings()
          }}
          testId="knob-menu-add-lfo"
        />
      )}
    </ContextMenu>
  )
}

/**
 * The menu of a knob that takes no LFO: an instrument's own, the reverb's, an
 * input's. A chain of effects answers for its own knobs first (`useKnobLfo`);
 * a right-click on any other knob of the page comes here, and the menu says
 * in one note where LFOs go. Rendered once, anywhere in the page.
 */
export function OtherKnobMenu() {
  const [menu, setMenu] = useState<(MenuAt & { name: string }) | null>(null)

  useEffect(() => {
    const onContextMenu = (event: MouseEvent) => {
      // Answered already: a chain of effects opened its own menu, or an open menu took the press.
      if (event.defaultPrevented || !(event.target instanceof Element)) return
      // Pro UI's knob keeps its parts to itself: what is pressed in it is seen as a press on the whole.
      const knob = event.target.closest<HTMLElement>('.lm-knob, pro-knob')
      if (!knob) return
      event.preventDefault()
      const name = (knob.shadowRoot ?? knob).querySelector('[role="slider"]')?.getAttribute('aria-label') || 'This knob'
      setMenu({ ...menuAt(event, knob), name })
    }
    document.addEventListener('contextmenu', onContextMenu)
    return () => document.removeEventListener('contextmenu', onContextMenu)
  }, [])

  if (!menu) return null
  return (
    <ContextMenu at={menu} label={`${menu.name} menu`} onClose={() => setMenu(null)} testId="knob-menu">
      <MenuNote testId="knob-menu-no-lfo">{menu.name} takes no LFO. LFOs go on the knobs of effects.</MenuNote>
    </ContextMenu>
  )
}

function KnobLfoPanel({
  live,
  score,
  spot,
  onClose,
}: {
  live: LiveEngine
  score: Score
  spot: KnobSpot
  onClose: () => void
}) {
  const panelRef = useRef<HTMLDivElement | null>(null)
  const [place, setPlace] = useState<(PickerPlace & { host: HTMLElement }) | null>(null)
  const anchor = spot.element
  const id = live.arbiter.deviceIdFor(spot.device)
  const lfo = id !== undefined ? knobLfoOf(score, id, spot.param) : null
  const name = knobName(live, spot)
  /** Counts the drags of the two faders, so each is an undo step of its own. */
  const drags = useRef(0)
  /** The depth a hand on its slider found. It may lie between two of the percents the slider shows. */
  const found = useRef(lfo?.depth ?? 0)

  // The LFO went (undone, or its effect was taken out): there is nothing left to set.
  const gone = lfo === null
  useEffect(() => {
    if (gone) onClose()
  }, [gone, onClose])

  useLayoutEffect(() => {
    const measure = () => {
      if (!anchor.isConnected) {
        onClose()
        return
      }
      const host = anchor.closest<HTMLElement>('[data-lm-theme]') ?? document.body
      const bar = anchor.closest<HTMLElement>('.workstation-region') ?? anchor
      const cell = anchor.getBoundingClientRect()
      const next = pickerPlace({
        anchor: { left: cell.left, right: cell.right },
        barTop: bar.getBoundingClientRect().top,
        size: { width: PANEL_WIDTH, height: PANEL_HEIGHT },
        viewport: {
          width: document.documentElement.clientWidth || PANEL_WIDTH,
          height: document.documentElement.clientHeight || PANEL_HEIGHT,
        },
        align: 'start',
      })
      setPlace((was) =>
        was?.host === host && was.left === next.left && was.top === next.top && was.width === next.width
          ? was
          : { host, ...next },
      )
    }
    measure()
    // The chain scrolls sideways under the panel: it follows its knob.
    window.addEventListener('resize', measure)
    window.addEventListener('scroll', measure, true)
    return () => {
      window.removeEventListener('resize', measure)
      window.removeEventListener('scroll', measure, true)
    }
  }, [anchor, onClose])

  const shown = place !== null

  // The keys go to the shape that is on, and back to the knob when the panel goes.
  useEffect(() => {
    if (!shown) return
    const panel = panelRef.current
    ;(panel?.querySelector<HTMLElement>('[aria-pressed="true"]') ?? panel)?.focus()
    return () => {
      const active = document.activeElement
      // A press elsewhere keeps the focus it took.
      if (active && active !== document.body && !panel?.contains(active)) return
      const to = anchor.querySelector<HTMLElement>('[role="slider"]') ?? anchor
      if (to.isConnected) to.focus()
    }
  }, [shown, anchor])

  useEffect(() => {
    if (!shown) return
    const outside = (event: Event) => {
      if (panelRef.current?.contains(event.target as Node | null)) return
      onClose()
    }
    document.addEventListener('pointerdown', outside, true)
    return () => document.removeEventListener('pointerdown', outside, true)
  }, [shown, onClose])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // The page's own keys (space, delete, the note keys) are not for a panel that is open.
    event.stopPropagation()
    const panel = panelRef.current
    if (!panel) return
    if (event.key === 'Escape') {
      event.preventDefault()
      onClose()
      return
    }
    if (event.key === 'Tab') {
      // Tab goes round the panel and does not leave it: past either end it comes in at the other. Between them it is the
      // browser's, which knows the stops inside a slider.
      const stops = tabStops(panel)
      const [first, last] = [stops[0], stops[stops.length - 1]]
      const [from, to] = event.shiftKey ? [first, last] : [last, first]
      const active = document.activeElement
      if (!to || (active !== from && !(event.shiftKey && active === panel))) return
      event.preventDefault()
      to.focus()
      return
    }
    // A drag of a slider leaves the keys with the panel, and Delete is still about that slider.
    if ((event.key === 'Delete' || event.key === 'Backspace') && event.target === panel) {
      event.preventDefault()
      resetFocusedControl()
      return
    }
    // Left and Right step through the shapes while one of them has the keys.
    const cell = (event.target as HTMLElement).closest<HTMLElement>('[data-lfo-shape]')
    if (cell && (event.key === 'ArrowLeft' || event.key === 'ArrowRight')) {
      event.preventDefault()
      const cells = [...panel.querySelectorAll<HTMLElement>('[data-lfo-shape]')]
      const to = cells.indexOf(cell) + (event.key === 'ArrowRight' ? 1 : -1)
      cells[Math.max(0, Math.min(cells.length - 1, to))]?.focus()
    }
  }

  if (!place || !lfo || id === undefined) return null

  /** A change of one setting; `drag` names the drag it is part of, so the whole drag is one undo step. */
  const change = (patch: Partial<KnobLfo>, drag?: string) => {
    const op = setKnobLfoOp(live.arbiter.score, id, spot.param, patch)
    if (!op) return
    if (drag === undefined) {
      applyStep(live, op, 'Change LFO')
    } else {
      live.arbiter.apply(op, { label: 'Change LFO', gesture: `knob-lfo:${id}:${spot.param}:${drag}#${drags.current}` })
    }
  }
  const percent = Math.round(lfo.depth * 100)
  const dragStart = () => {
    drags.current += 1
    found.current = lfo.depth
  }
  const dragEnd = () => live.arbiter.endGesture()

  return createPortal(
    <div
      ref={panelRef}
      role="dialog"
      aria-label={`LFO on ${name}`}
      tabIndex={-1}
      className="al-pick al-channel-panel al-lfo"
      style={{ left: place.left, top: place.top, width: place.width, height: place.height }}
      onKeyDown={handleKeyDown}
      onKeyUp={(event) => event.stopPropagation()}
      onBlur={(event) => {
        // A slider gives the keyboard up when a drag of it ends. Here it goes to the panel, whose keys are Escape and Tab.
        const panel = event.currentTarget
        if (event.relatedTarget !== null) return
        setTimeout(() => {
          if (panel.isConnected && document.activeElement === document.body) panel.focus()
        })
      }}
      data-testid="knob-lfo-panel"
      {...infoProps(
        'LFO',
        infoText(
          `The LFO on ${name}: it swings the value around where the knob is set, by itself, on the clock and not on the tempo. It is saved with the piece and is in an export.`,
          keysLine('Escape'),
        ),
      )}
    >
      <div className="al-channel-panel__head" data-testid="knob-lfo-head">
        <span className="min-w-0 flex-1 truncate">LFO on {name}</span>
        <Keycap
          info={infoProps(
            'Escape',
            infoText('Closes the panel. What was set stays: every change is made as it is set.', keysLine('Escape')),
          )}
        >
          esc
        </Keycap>
      </div>
      <div className="al-lfo__shapes" role="group" aria-label="Shape">
        {KNOB_LFO_SHAPES.map((shape) => (
          <button
            key={shape}
            type="button"
            data-lfo-shape={shape}
            aria-pressed={lfo.shape === shape}
            aria-label={KNOB_LFO_SHAPE_NAMES[shape]}
            className={`al-cell${lfo.shape === shape ? ' al-cell--on' : ''}`}
            onClick={() => change({ shape })}
            data-testid={`knob-lfo-shape-${shape}`}
            {...infoProps(KNOB_LFO_SHAPE_NAMES[shape], KNOB_LFO_SHAPE_INFO[shape])}
          >
            {SHAPE_CELLS[shape]}
          </button>
        ))}
      </div>
      <div className="al-lfo__row">
        <span aria-hidden="true" className="al-lfo__name">
          Rate
        </span>
        <Slider
          ref={readsRates}
          label="LFO rate"
          bare
          value={lfo.rateHz}
          usual={KNOB_LFO_DEFAULT.rateHz}
          min={KNOB_LFO_RATE.min}
          max={KNOB_LFO_RATE.max}
          step={0.001}
          taper="log"
          format={formatKnobLfoRate}
          onGrab={dragStart}
          onMove={(rateHz) => change({ rateHz }, 'rate')}
          onRelease={dragEnd}
          data-testid="knob-lfo-rate"
          {...infoProps(
            'LFO rate',
            'How fast the LFO goes round: from one cycle in 100 seconds to 20 a second. It runs on the clock, not on the tempo, so it drifts against the piece. Drag it, or click the figure and type one: seconds for a cycle, or how many a second with Hz behind it.',
          )}
        />
      </div>
      <div className="al-lfo__row">
        <span aria-hidden="true" className="al-lfo__name">
          Depth
        </span>
        <Slider
          ref={readsDepths}
          label="LFO depth"
          bare
          value={percent}
          usual={KNOB_LFO_DEFAULT.depth * 100}
          min={0}
          max={100}
          step={1}
          whole
          format={depthText}
          onGrab={dragStart}
          // Back where the hand took it, it is the depth that was there.
          onMove={(to) => change({ depth: to === Math.round(found.current * 100) ? found.current : to / 100 }, 'depth')}
          onRelease={dragEnd}
          data-testid="knob-lfo-depth"
          {...infoProps(
            'LFO depth',
            "How far the value swings each way from where the knob is set, as a share of the knob's whole travel. It stops at the knob's ends. Drag it, or click the figure and type one.",
          )}
        />
      </div>
      <button
        type="button"
        className="al-pick__row al-channel-panel__row"
        onClick={() => {
          applyStep(live, removeKnobLfoOp(live.arbiter.score, id, spot.param), 'Remove LFO')
          onClose()
        }}
        data-testid="knob-lfo-remove"
        {...infoProps(
          'Remove LFO',
          'Takes the LFO off this knob and closes the panel. The knob stays where it is set, and undo brings the LFO back.',
        )}
      >
        Remove LFO
      </button>
    </div>,
    place.host,
  )
}
