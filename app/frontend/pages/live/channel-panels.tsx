import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText, type InfoProps } from '@kieranklaassen/live-mix/react'

import type { KeptChain } from './channel-merge'
import { keysLine } from './info-keys'
import { Keycap, cursorStep, pickerPlace, type PickerPlace } from './picker'

// The two small panels of a merged channel, in the pickers' own look: the
// question a merge asks when both channels have effects (which chain is
// kept), and the list of sounds a merged channel carries, each with the way
// to split it off again. Either opens upward from the name of the strip it
// is about, takes the keys while it is open, and closes on Escape or a press
// outside it.

/**
 * How high the parts of a panel are, as the bar's sheet draws them
 * (`pro/look/bar.css`): the line at the head, the note under it, a row, and
 * the room under the last one with the edge round it all.
 */
const HEAD_PX = 32
const NOTE_PX = 22
const ROW_PX = 28
const FOOT_PX = 8
const PANEL_WIDTH = 300

/** How many effects of a chain a row names before it counts the rest. */
const NAMED_EFFECTS = 2

/** A chain as a row says it: its first effects by name in signal order, and how many more there are. */
export function chainText(effects: readonly string[]): string {
  const named = effects.slice(0, NAMED_EFFECTS).join(', ')
  const more = effects.length - NAMED_EFFECTS
  return more > 0 ? `${named} +${more}` : named
}

function strokesText(count: number): string {
  return count === 1 ? '1 stroke' : `${count} strokes`
}

interface ChannelPanelProps {
  /** The strip's name: the panel opens over it, and the focus goes back to it. */
  anchor: HTMLElement | null
  label: string
  /** How many rows it holds under its head. */
  rows: number
  /** A note stands between the head and the rows. */
  noted?: boolean
  onClose: () => void
  /** Where the focus goes when the panel does, when not back to the anchor. */
  returnTo?: () => HTMLElement | null
  testId: string
  info: InfoProps
  children: ReactNode
}

/** The rows Up and Down step through: the panel's own buttons, in order. */
function rowsOf(panel: HTMLElement): HTMLElement[] {
  return [...panel.querySelectorAll<HTMLElement>('button[data-row]:not(:disabled)')]
}

function ChannelPanel({ anchor, label, rows, noted = false, onClose, returnTo, testId, info, children }: ChannelPanelProps) {
  const panelRef = useRef<HTMLDivElement | null>(null)
  const [place, setPlace] = useState<(PickerPlace & { host: HTMLElement }) | null>(null)
  const height = HEAD_PX + (noted ? NOTE_PX : 0) + rows * ROW_PX + FOOT_PX

  useLayoutEffect(() => {
    if (!anchor) {
      setPlace(null)
      return
    }
    const measure = () => {
      if (!anchor.isConnected) return
      // Outside the shell (a test renders the mix alone) the page itself hosts the panel.
      const host = anchor.closest<HTMLElement>('[data-lm-theme]') ?? document.body
      const bar = anchor.closest<HTMLElement>('.workstation-region') ?? anchor
      const cell = anchor.getBoundingClientRect()
      const next = pickerPlace({
        anchor: { left: cell.left, right: cell.right },
        barTop: bar.getBoundingClientRect().top,
        size: { width: PANEL_WIDTH, height },
        viewport: {
          width: document.documentElement.clientWidth || PANEL_WIDTH,
          height: document.documentElement.clientHeight || height,
        },
        align: 'start',
      })
      setPlace((was) =>
        was?.host === host && was.left === next.left && was.top === next.top && was.width === next.width && was.height === next.height
          ? was
          : { host, ...next },
      )
    }
    measure()
    // The strips scroll sideways under the panel: it follows its strip.
    window.addEventListener('resize', measure)
    window.addEventListener('scroll', measure, true)
    return () => {
      window.removeEventListener('resize', measure)
      window.removeEventListener('scroll', measure, true)
    }
  }, [anchor, height])

  const shown = place !== null

  const back = useRef(returnTo)
  back.current = returnTo

  // The keys go to the row marked as the one Return takes, and back to the strip when the panel goes.
  useEffect(() => {
    if (!shown) return
    const panel = panelRef.current
    const rowsNow = panel ? rowsOf(panel) : []
    ;(rowsNow.find((row) => row.dataset.row === 'first') ?? rowsNow[0] ?? panel)?.focus()
    return () => {
      const active = document.activeElement
      // A press elsewhere keeps the focus it took.
      if (active && active !== document.body && !panel?.contains(active)) return
      const to = back.current?.() ?? anchor
      if (to?.isConnected) to.focus()
    }
  }, [shown, anchor])

  useEffect(() => {
    if (!shown) return
    const onPointerDown = (event: PointerEvent) => {
      if (panelRef.current?.contains(event.target as Node | null)) return
      onClose()
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [shown, onClose])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // The page's own keys (space, delete, the note keys) are not for a panel that is open.
    event.stopPropagation()
    // Return held down comes again and again, and the browser presses the button in focus for each one: held
    // a moment too long on the line that opens the list, it would go on to split the first sound, and the next.
    if (event.key === 'Enter' && event.repeat && (event.target as Element).closest('button') !== null) {
      event.preventDefault()
      return
    }
    const panel = panelRef.current
    if (!panel) return
    switch (event.key) {
      case 'Escape':
        event.preventDefault()
        onClose()
        return
      case 'ArrowDown':
      case 'ArrowUp': {
        event.preventDefault()
        const stops = rowsOf(panel)
        const at = stops.indexOf(document.activeElement as HTMLElement)
        stops[cursorStep(at, event.key === 'ArrowDown' ? 1 : -1, stops.length)]?.focus()
        return
      }
      case 'Tab': {
        // Tab goes round the panel's rows and does not leave it.
        const stops = rowsOf(panel)
        if (stops.length === 0) return
        event.preventDefault()
        const at = stops.indexOf(document.activeElement as HTMLElement)
        stops[(at + (event.shiftKey ? -1 : 1) + stops.length) % stops.length].focus()
        return
      }
    }
  }

  if (!place) return null
  return createPortal(
    <div
      ref={panelRef}
      role="dialog"
      aria-label={label}
      tabIndex={-1}
      className="al-pick al-channel-panel"
      style={{ left: place.left, top: place.top, width: place.width, height: place.height }}
      onKeyDown={handleKeyDown}
      onKeyUp={(event) => event.stopPropagation()}
      data-testid={testId}
      {...info}
    >
      {children}
    </div>,
    place.host,
  )
}

function PanelHead({ children, testId }: { children: ReactNode; testId: string }) {
  return (
    <div className="al-channel-panel__head" data-testid={testId}>
      <span className="min-w-0 flex-1 truncate">{children}</span>
      <Keycap
        info={infoProps(
          'Escape',
          infoText('Closes the panel and changes nothing. A press outside the panel closes it too.', keysLine('Escape')),
        )}
      >
        esc
      </Keycap>
    </div>
  )
}

function Dot({ colour }: { colour: number }) {
  return (
    <span
      aria-hidden="true"
      className="size-2 shrink-0 rounded-full"
      style={{ background: `var(--lm-brush-${colour})` }}
    />
  )
}

/** One side of a merge as the question shows it. */
export interface MergeAskSide {
  sampleId: number
  name: string
  colour: number
  /** The names of its effects, in chain order. */
  effects: readonly string[]
  /** The plate colour of each, null for one with no look of its own. */
  plates: readonly (string | null)[]
}

/**
 * The question a merge asks when both channels have effects: one chain is
 * kept. Each row says which effects its chain is, so the choice can be made
 * without opening either first; the channel that stays is the row Return takes.
 */
export function MergeAskPanel({
  anchor,
  from,
  into,
  onKeep,
  onClose,
}: {
  anchor: HTMLElement | null
  /** The channel that goes. */
  from: MergeAskSide
  /** The channel that stays. */
  into: MergeAskSide
  onKeep: (keep: KeptChain) => void
  onClose: () => void
}) {
  const row = (keep: KeptChain, side: MergeAskSide, other: MergeAskSide) => (
    <button
      type="button"
      data-row={keep === 'into' ? 'first' : ''}
      className="al-pick__row al-channel-panel__row"
      title={`Keep the effects of ${side.name}: ${side.effects.join(', ')}`}
      onClick={() => onKeep(keep)}
      data-testid={`merge-keep-${keep}`}
      {...infoProps(
        `Keep the effects of ${side.name}`,
        infoText(
          `Merges the two channels and keeps this chain: ${side.effects.join(', ')}. The effects of ${other.name} are taken off.`,
          keep === 'into'
            ? `${into.name} is the channel that stays, so this is the row Return takes.`
            : `They are moved onto ${into.name}, the channel that stays, with their settings.`,
          'One step of undo puts both channels back as they were.',
        ),
      )}
    >
      <Dot colour={side.colour} />
      <span className="al-channel-panel__sound">{side.name}</span>
      <span className="al-channel-panel__plates" aria-hidden="true">
        {side.plates.map((plate, index) => (
          <i key={index} style={plate ? { background: plate } : undefined} />
        ))}
      </span>
      <span className="al-channel-panel__chain text-al-muted" data-testid={`merge-keep-${keep}-chain`}>
        {chainText(side.effects)}
      </span>
    </button>
  )
  return (
    <ChannelPanel
      anchor={anchor}
      label={`Merge ${from.name} into ${into.name}`}
      rows={2}
      noted
      onClose={onClose}
      testId="merge-ask"
      info={infoProps(
        'Merge channels',
        `${from.name} is going into ${into.name}, and both have effects: one chain is kept. Each row names its chain, in the order the sound goes through it. Up and Down move between the two, Return or a click takes one, Escape or a press outside leaves the channels as they are.`,
      )}
    >
      <PanelHead testId="merge-ask-head">
        Merge {from.name} into {into.name}
      </PanelHead>
      <p className="al-channel-panel__note">Both have effects. Keep which chain?</p>
      {row('into', into, from)}
      {row('from', from, into)}
    </ChannelPanel>
  )
}

/** A sound merged into a channel, as the list of them shows it. */
export interface CarriedSound {
  sampleId: number
  name: string
  colour: number
  strokes: number
}

/** The sounds a merged channel carries besides its own, each with the way to split it off again. */
export function CarriedPanel({
  anchor,
  nameAnchor,
  name,
  sounds,
  onSplit,
  onSplitAll,
  onClose,
}: {
  anchor: HTMLElement | null
  /** The strip's name: the keys go there after a split, when the line that opened the list may be no list's any more. */
  nameAnchor: HTMLElement | null
  /** The channel's name. */
  name: string
  sounds: readonly CarriedSound[]
  onSplit: (sampleId: number) => void
  onSplitAll: () => void
  onClose: () => void
}) {
  const several = sounds.length > 1
  const split = useRef(false)
  const splitOff = (act: () => void) => () => {
    split.current = true
    act()
  }
  return (
    <ChannelPanel
      anchor={anchor}
      label={`Sounds merged into ${name}`}
      rows={sounds.length + (several ? 1 : 0)}
      onClose={onClose}
      returnTo={() => (split.current ? nameAnchor : null)}
      testId="merged-sounds"
      info={infoProps(
        'Merged sounds',
        `The sounds whose strokes play through the strip of ${name} besides its own. A row splits its sound off again, onto a strip of its own. Up and Down move between the rows, Escape or a press outside closes the list.`,
      )}
    >
      <PanelHead testId="merged-sounds-head">
        {name} also plays {sounds.length === 1 ? '1 sound' : `${sounds.length} sounds`}
      </PanelHead>
      {sounds.map((sound, index) => (
        <button
          key={sound.sampleId}
          type="button"
          data-row={index === 0 ? 'first' : ''}
          className="al-pick__row al-channel-panel__row"
          title={`Split ${sound.name} off ${name}`}
          onClick={splitOff(() => onSplit(sound.sampleId))}
          data-testid={`split-${sound.sampleId}`}
          {...infoProps(
            `Split ${sound.name} off`,
            `Gives ${sound.name} a strip of its own again: its strokes leave the strip of ${name} and play through its own, which starts at the level and pan of ${name}, so it is as loud as it was. The effects stay with ${name}. One step of undo merges it back.`,
          )}
        >
          <Dot colour={sound.colour} />
          <span className="min-w-0 flex-1 truncate">{sound.name}</span>
          <span className="shrink-0 text-al-muted">{strokesText(sound.strokes)}</span>
          <span className="shrink-0">Split</span>
        </button>
      ))}
      {several && (
        <button
          type="button"
          data-row=""
          className="al-pick__action"
          title={`Split every sound off ${name}`}
          onClick={splitOff(onSplitAll)}
          data-testid="split-all"
          {...infoProps(
            'Split all',
            `Gives every sound merged into ${name} a strip of its own again, each at the level and pan of ${name}, in one step of undo. The effects stay with ${name}.`,
          )}
        >
          <span className="min-w-0 truncate">Split all</span>
        </button>
      )}
    </ChannelPanel>
  )
}
