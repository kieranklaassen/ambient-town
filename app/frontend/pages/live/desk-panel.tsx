import {
  useCallback,
  useContext,
  useEffect,
  useId,
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type KeyboardEvent as ReactKeyboardEvent,
  type ReactNode,
  type RefObject,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { deskLine, deskWord, type DeskId } from '@/audio/desks'
import { Slider } from '@/pro'
import { useShutByPressOutside } from '@/pro/only-shuts'

import { DeskContext, NO_DESK, channelCalled, deskCalled, deskPlate, percentOf, type DeskTools } from './desk-tools'
import { keysLine } from './info-keys'
import { listed } from './listed'
import { Keycap, cursorStep, pickerPlace, tabStops } from './picker'
import { useSwitchedOff } from './use-station-notes'

// The desk of the mix, in the row of tabs over the mixer: the cell that says
// which one it is, the panel it opens, where the desks stand side by side to
// be tried, and the press that holds the last one against this one.

const PANEL_WIDTH = 476

/** What a mix on no desk does, in the line the fronts say theirs in. */
const NO_DESK_LINE = 'Every channel goes straight to the Master, as clean as it came.'

/**
 * What each desk does, drawn: 64 by 26, in the ink of its plate. A desk this
 * file has no drawing for has its word alone.
 */
const DRAWN: Readonly<Record<DeskId, ReactNode>> = {
  // Layers that get heavier towards the ground.
  'iron-desk': (
    <g fill="currentColor">
      <rect y="1" width="64" height="1" />
      <rect y="6" width="64" height="2" />
      <rect y="12" width="64" height="4" />
      <rect y="19" width="64" height="7" />
    </g>
  ),
  // Rings that open from a lamp at the foot.
  'valve-desk': (
    <g fill="none" stroke="currentColor">
      <path strokeWidth="4" d="M26 26a6 6 0 0 1 12 0" />
      <path strokeWidth="2.5" d="M19 26a13 13 0 0 1 26 0" />
      <path strokeWidth="1.5" d="M12.5 26a19.5 19.5 0 0 1 39 0" />
      <path strokeWidth="0.8" d="M6.5 26a25.5 25.5 0 0 1 51 0" />
    </g>
  ),
  // The front of a sound, and what is left of it after.
  'punch-desk': (
    <g fill="currentColor">
      <rect width="9" height="26" />
      <rect x="12" y="9" width="6" height="17" />
      <rect x="21" y="14" width="5" height="12" />
      <rect x="29" y="17" width="4" height="9" />
      <rect x="36" y="19" width="4" height="7" />
      <rect x="43" y="21" width="4" height="5" />
      <rect x="50" y="22" width="4" height="4" />
      <rect x="57" y="23" width="4" height="3" />
    </g>
  ),
  // Many lines that come to be one.
  'glue-desk': (
    <g fill="none" stroke="currentColor" strokeWidth="1.5">
      <path d="M0 1.5C26 1.5 28 12 44 12M0 7C24 7 28 12.5 44 12.5M0 13H44M0 19C24 19 28 13.5 44 13.5M0 24.5C26 24.5 28 14 44 14" />
      <path strokeWidth="6" d="M43 13H64" />
    </g>
  ),
  // One thin line, and air.
  'broadcast-desk': (
    <path
      fill="none"
      stroke="currentColor"
      strokeWidth="1.5"
      d="M0 13C5.3 0 10.7 0 16 13S26.7 26 32 13 42.7 0 48 13 58.7 26 64 13"
    />
  ),
  // The same line, off a tape that has been played a lot.
  'cassette-desk': (
    <path
      fill="none"
      stroke="currentColor"
      strokeWidth="2.5"
      strokeLinecap="round"
      strokeDasharray="9 3.5 4 3 14 4.5 2 4"
      d="M1 14C6 4 9 3 15 12S24 24 30 15 41 5 47 13 58 22 63 11"
    />
  ),
  // Everything up to the top.
  'club-mixer': (
    <g fill="currentColor">
      {[0, 9.2, 18.4, 27.6, 36.8, 46, 55.2].map((x, index) => (
        <path key={x} d={`M${x} ${[4, 0, 0, 2, 0, 0, 5][index]}h7.5V7H${x}zM${x} 9h7.5v5H${x}zM${x} 16h7.5v4H${x}zM${x} 22h7.5v4H${x}z`} />
      ))}
    </g>
  ),
}

/** A desk seen from the front, small: its plate, with what it does drawn on it. */
function Plate({ desk }: { desk: string | null }) {
  const plate = deskPlate(desk)
  return <i aria-hidden="true" className="al-desk-chip" data-none={plate ? undefined : ''} style={plate ? { background: plate.plate } : undefined} />
}

/** Two arrows that pass: one desk in the place of the other. */
function CompareGlyph() {
  return (
    <svg viewBox="0 0 12 10" width="12" height="10" fill="none" stroke="currentColor" strokeWidth="1.3" aria-hidden="true">
      <path d="M1 3h9M7.5 .8 10 3 7.5 5.2M11 7H2M4.5 4.8 2 7l2.5 2.2" />
    </svg>
  )
}

const compareInfo = (tools: DeskTools) => {
  const { desk, last } = tools.state
  if (last === undefined) return 'Goes back and forth between this desk and the one before it. There is no other yet: it works once the mix has been put on a desk.'
  const other = deskCalled(last)
  return canCompare(tools)
    ? `Puts the mix on ${last === null ? 'no desk' : other}, where it was before, and the next press comes back to ${desk === null ? 'no desk' : deskCalled(desk)}: press it back and forth while the piece plays. Each desk comes back as you left it, with its amount and its hiss. However often it is pressed, it is one step of undo.`
    : `The mix was on ${other} before, which this version of the app cannot play, so there is nothing to hold this one against.`
}

const canCompare = ({ state, desks }: DeskTools): boolean =>
  state.last !== undefined && (state.last === null || desks.some((desk) => desk === state.last))

interface DeskPanelProps {
  tools: DeskTools
  anchorRef: RefObject<HTMLButtonElement | null>
  onClose: () => void
  id: string
  /** What the channels of the mix are called, by the owner of their strip. */
  nameOf: (owner: string) => string | null
}

/**
 * The desks, side by side. A press on one puts the mix on it at once, and the
 * panel stays, so that the next can be tried. Under them is what the one in
 * hand does, how much of it there is, and the way back to the one before.
 */
function DeskPanel({ tools, anchorRef, onClose, id, nameOf }: DeskPanelProps) {
  const { state, desks } = tools
  const panelRef = useRef<HTMLDivElement>(null)
  const [place, setPlace] = useState<{ host: HTMLElement; left: number; top: number; width: number } | null>(null)
  /** The front the pointer or the focus is on: its line stands in place of the one in use. */
  const [over, setOver] = useState<DeskId | 'none' | null>(null)
  const shut = useCallback(() => onClose(), [onClose])
  useShutByPressOutside(true, panelRef, anchorRef, shut)

  const measure = useCallback(() => {
    const anchor = anchorRef.current
    if (!anchor?.isConnected) return
    const host = anchor.closest<HTMLElement>('[data-lm-theme]') ?? document.body
    const bar = anchor.closest<HTMLElement>('.workstation-region') ?? anchor
    const cell = anchor.getBoundingClientRect()
    const viewport = {
      width: document.documentElement.clientWidth || PANEL_WIDTH,
      height: document.documentElement.clientHeight || 640,
    }
    const { left, top, width } = pickerPlace({
      anchor: { left: cell.left, right: cell.right },
      barTop: bar.getBoundingClientRect().top,
      size: { width: PANEL_WIDTH, height: panelRef.current?.scrollHeight ?? 0 },
      viewport,
      align: 'end',
    })
    setPlace((was) => (was?.host === host && was.left === left && was.top === top && was.width === width ? was : { host, left, top, width }))
  }, [anchorRef])
  // As tall as what it holds, which changes with it: placed again after every render.
  useLayoutEffect(measure)
  useEffect(() => {
    window.addEventListener('resize', measure)
    return () => window.removeEventListener('resize', measure)
  }, [measure])

  // The keys go to the desk in use as the panel opens, and back to its cell when it goes.
  const shown = place !== null
  useEffect(() => {
    if (!shown) return
    const panel = panelRef.current
    const anchor = anchorRef.current
    panel?.querySelector<HTMLElement>('[data-front][aria-pressed="true"]')?.focus({ preventScroll: true })
    return () => {
      const active = document.activeElement
      if (active && active !== document.body && !panel?.contains(active)) return
      anchor?.focus()
    }
  }, [shown, anchorRef])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // The page's own keys are not for a panel that is open.
    event.stopPropagation()
    const panel = panelRef.current
    if (!panel || event.defaultPrevented) return
    if (event.key === 'Escape') {
      event.preventDefault()
      onClose()
      return
    }
    if (event.key === 'Tab') {
      const stops = tabStops(panel)
      const at = stops.indexOf(document.activeElement as HTMLElement)
      // Tab goes round the panel and does not leave it; between its ends it is the browser's.
      if (at === (event.shiftKey ? 0 : stops.length - 1)) {
        event.preventDefault()
        stops[event.shiftKey ? stops.length - 1 : 0]?.focus()
      }
      return
    }
    const front = (event.target as Element).closest('[data-front]')
    if (!front) return
    const fronts = [...panel.querySelectorAll<HTMLElement>('[data-front]')]
    const step = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: FRONTS_A_ROW, ArrowUp: -FRONTS_A_ROW }[event.key]
    if (step === undefined) return
    event.preventDefault()
    fronts[cursorStep(fronts.indexOf(front as HTMLElement), step, fronts.length)]?.focus()
  }

  const { desk } = state
  const read = over === null ? desk : over === 'none' ? null : over
  const says = read === null ? NO_DESK_LINE : deskLine(read) || 'A desk of a later version of the app.'
  const offNames = state.off.map(nameOf)
  const named = offNames.filter((name): name is string => name !== null)
  const off = named.length === offNames.length && named.length <= 3 ? listed(named) : `${state.off.length} channels`
  const last = state.last

  const front = (which: DeskId | null) => {
    const plate = deskPlate(which)
    const on = desk === which
    const name = deskCalled(which)
    const word = which === null ? 'None' : deskWord(which)
    return (
      <button
        key={which ?? 'none'}
        type="button"
        data-front=""
        aria-pressed={on}
        aria-label={which === null ? NO_DESK : `${name}: ${word}`}
        title={which === null ? NO_DESK : name}
        className="al-desk-front"
        data-none={which === null ? '' : undefined}
        style={plate ? ({ '--al-desk': plate.plate, '--al-desk-ink': plate.ink } as CSSProperties) : undefined}
        onClick={() => tools.onPick(which)}
        onPointerEnter={() => setOver(which ?? 'none')}
        onPointerLeave={() => setOver(null)}
        onFocus={() => setOver(which ?? 'none')}
        onBlur={() => setOver(null)}
        data-testid={`desk-front-${which ?? 'none'}`}
        {...infoProps(
          name,
          which === null
            ? infoText(
                on ? 'The mix is on no desk: every channel goes straight to the Master.' : 'Takes the mix off its desk: every channel goes straight to the Master again, and nothing of the desk is left on it.',
                !on && 'One step of undo puts it back, and so does Compare.',
              )
            : infoText(
                deskLine(which),
                on
                  ? 'The mix is on this desk: each channel ends in a strip of it, and the Master begins with its sum.'
                  : 'Puts the mix on it: each channel gets a strip of this desk at the end of its chain, and the Master begins with its sum. A channel that comes later gets its own by itself. It can be changed while the piece plays, and is one step of undo.',
              ),
        )}
      >
        <span className="al-desk-front__word">{word}</span>
        <svg className="al-desk-front__drawn" viewBox="0 0 64 26" preserveAspectRatio="none" aria-hidden="true">
          {which === null ? <path fill="none" stroke="currentColor" strokeDasharray="2 3" d="M0 13H64" /> : DRAWN[which]}
        </svg>
        <span className="al-desk-front__name">{which === null ? 'As it is' : name}</span>
      </button>
    )
  }

  const panel = (
    <div
      ref={panelRef}
      id={id}
      role="dialog"
      aria-label="Desk of the mix"
      tabIndex={-1}
      className="al-pick al-desk-panel"
      style={place ? { left: place.left, top: place.top, width: place.width } : { visibility: 'hidden' }}
      onKeyDown={handleKeyDown}
      onKeyUp={(event) => event.stopPropagation()}
      data-testid="desk-panel"
      {...infoProps(
        'Desk',
        'A mixing desk under the whole mix. Every channel runs through a strip of it and the Master begins with its sum, so the parts sound as if they had been mixed in one place. Each desk does something else to them: the word on its front says what. Escape or a press outside closes this.',
      )}
    >
      <div className="al-channel-panel__head">
        <span className="min-w-0 flex-1 truncate">Desk</span>
        {desk !== null && (
          <output
            className="al-desk-panel__count"
            data-testid="desk-strips"
            {...infoProps('Channels on the desk', 'How many channels of the mix run through a strip of the desk. The Master has its sum besides.')}
          >
            {state.strips === 1 ? '1 channel' : `${state.strips} channels`} on it
          </output>
        )}
        <Keycap info={infoProps('Escape', infoText('Closes the panel. The desk stays as it is.', keysLine('Escape')))}>esc</Keycap>
      </div>
      <div role="group" aria-label="Desks" className="al-desk-fronts" style={{ '--al-desk-fronts': FRONTS_A_ROW } as CSSProperties}>
        {front(null)}
        {desks.map((which) => front(which))}
      </div>
      <p
        className="al-desk-panel__says"
        data-testid="desk-says"
        {...infoProps('What it does', 'What the desk under the pointer does to the mix, in one line; with none under it, the desk the mix is on.')}
      >
        {read !== null && <b>{deskCalled(read)}. </b>}
        {says}
      </p>
      {desk !== null && !state.here && (
        <p
          className="al-desk-panel__note"
          role="status"
          data-testid="desk-not-here"
          {...infoProps(
            'Not in this version',
            'The piece was put on this desk in a later version of the app. It is kept with the piece, and the sound passes through it unchanged here. Another desk can be picked in its place.',
          )}
        >
          This version of the app cannot play {deskCalled(desk)}. The piece keeps it.
        </p>
      )}
      <div className="al-desk-panel__values">
        <Slider
          inside
          label="Amount"
          value={percentOf(state.amount)}
          min={0}
          max={200}
          step={1}
          usual={100}
          unit="%"
          disabled={desk === null || !state.here}
          onGrab={() => tools.onHeld(true)}
          onMove={(value) => tools.onValue('amount', value / 100)}
          onRelease={() => tools.onHeld(false)}
          data-testid="desk-amount"
          {...infoProps(
            'Amount',
            infoText(
              'How much of the desk there is, on every channel and on the Master at once. At 100 % it is the desk as it was made, at 0 % it adds nothing, and at 200 % it leans on the mix twice as hard.',
              desk === null ? 'Pick a desk first.' : 'One strip can be set by itself in the chain of its channel.',
            ),
          )}
        />
        <Slider
          inside
          label="Hiss"
          value={percentOf(state.hiss)}
          min={0}
          max={100}
          step={1}
          usual={0}
          unit="%"
          disabled={desk === null || !state.here}
          onGrab={() => tools.onHeld(true)}
          onMove={(value) => tools.onValue('hiss', value / 100)}
          onRelease={() => tools.onHeld(false)}
          data-testid="desk-hiss"
          {...infoProps(
            'Hiss',
            infoText(
              'The noise the desk makes by itself, from none to all it has. It is there under the whole mix, in the silences too. A desk starts with none.',
              desk === null && 'Pick a desk first.',
            ),
          )}
        />
      </div>
      {state.off.length > 0 && (
        <div className="al-desk-panel__off" data-testid="desk-off">
          <span
            title={named.join(', ')}
            {...infoProps(
              'Off the desk',
              `${named.length > 0 ? `${listed(named)}: ` : ''}channels whose strip was taken out of their chain. They go to the Master without the desk, and stay off it when the desk is changed, until they are put back.`,
            )}
          >
            {off} {state.off.length === 1 ? 'is' : 'are'} off the desk
          </span>
          <button
            type="button"
            className="al-cell"
            disabled={!state.here}
            onClick={() => tools.onPutBack()}
            data-testid="desk-put-back"
            {...infoProps('Put back', 'Gives every channel that is off the desk its strip again, set as the desk is now. One step of undo.')}
          >
            Put back
          </button>
        </div>
      )}
      <button
        type="button"
        className="al-desk-compare"
        disabled={!canCompare(tools)}
        onClick={tools.onCompare}
        data-testid="desk-compare"
        {...infoProps('Compare', compareInfo(tools))}
      >
        <CompareGlyph />
        {last === undefined ? (
          <span>Compare with the desk before</span>
        ) : (
          <>
            <span>Compare with</span>
            <Plate desk={last} />
            <b>{last === null ? 'no desk' : deskCalled(last)}</b>
          </>
        )}
      </button>
    </div>
  )
  // The panel is drawn once out of sight to be measured, in the shell where its colours are.
  const host = place?.host ?? anchorRef.current?.closest<HTMLElement>('[data-lm-theme]') ?? document.body
  return createPortal(panel, host)
}

/** The fronts stand four in a row: with none, seven desks fill two rows. */
const FRONTS_A_ROW = 4

/** The desk of the mix, in the row of tabs: which one it is, and the way to the others. */
export function DeskCell({ channels }: { channels: readonly { name: string; strip: { name: string } }[] }) {
  const tools = useContext(DeskContext)
  const mixOff = useSwitchedOff('mixer')
  const [open, setOpen] = useState(false)
  const cellRef = useRef<HTMLButtonElement>(null)
  const id = useId()
  const close = useCallback(() => setOpen(false), [])
  const shut = open && mixOff !== null && mixOff !== undefined
  useEffect(() => {
    if (shut) setOpen(false)
  }, [shut])
  if (!tools) return null
  const { desk, last } = tools.state
  const name = deskCalled(desk)
  return (
    <>
      {last !== undefined && (
        <button
          type="button"
          className="al-cell al-bar-tabs__compare"
          disabled={!canCompare(tools) || Boolean(mixOff)}
          aria-label={`Compare with ${last === null ? 'no desk' : deskCalled(last)}`}
          title={`Compare: ${last === null ? 'no desk' : deskCalled(last)}, and back with the next press`}
          onClick={tools.onCompare}
          data-testid="mix-desk-compare"
          {...infoProps('Compare', infoText(compareInfo(tools), mixOff?.info))}
        >
          <CompareGlyph />
          <span>Compare</span>
          <Plate desk={last} />
        </button>
      )}
      <button
        ref={cellRef}
        type="button"
        className="al-cell al-bar-tabs__desk"
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? id : undefined}
        aria-label={`Desk of the mix: ${desk === null ? 'none' : name}`}
        title={desk === null ? 'Put the mix on a desk' : `The mix is on ${name}`}
        disabled={Boolean(mixOff)}
        onClick={() => setOpen((was) => !was)}
        data-none={desk === null ? '' : undefined}
        data-testid="mix-desk"
        {...infoProps(
          'Desk',
          infoText(
            desk === null
              ? 'Puts the whole mix on a mixing desk: opens the desks, side by side, each with a word for what it does. The mix is on none now.'
              : `The mix is on ${name}: ${deskLine(desk).replace(/^./, (first) => first.toLowerCase())} Opens the desks to change it, how much of it there is, and its hiss.`,
            mixOff?.info,
          ),
        )}
      >
        <Plate desk={desk} />
        <span className="al-bar-tabs__desk-name">{desk === null ? 'Desk' : name}</span>
        <span className="al-bar-tabs__desk-short">Desk</span>
      </button>
      {open && !mixOff && (
        <DeskPanel tools={tools} anchorRef={cellRef} onClose={close} id={id} nameOf={(owner) => channelCalled(owner, channels)} />
      )}
    </>
  )
}

/**
 * The edge of a strip in the colour of the desk it stands on. Beside each
 * other they are one edge under the whole mix, with the desk's name on it at
 * the Master; a channel that is off the desk leaves a gap in it. A press on
 * it opens what the desk has on that channel, as its plate.
 */
export function DeskEdge({
  owner,
  name,
  named = false,
  disabled = false,
  onOpen,
  testId,
}: {
  owner: string
  /** The channel, as the person knows it. */
  name: string
  /** The desk's name is written on it. */
  named?: boolean
  disabled?: boolean
  onOpen: () => void
  testId: string
}) {
  const tools = useContext(DeskContext)
  if (!tools || tools.state.desk === null) return null
  const { desk } = tools.state
  const plate = deskPlate(desk)
  const called = deskCalled(desk)
  const off = tools.state.off.includes(owner)
  const sum = named
  return (
    <button
      type="button"
      className="al-strip__desk"
      data-off={off ? '' : undefined}
      disabled={disabled}
      style={plate ? ({ '--al-desk': plate.plate, '--al-desk-ink': plate.ink } as CSSProperties) : undefined}
      aria-label={off ? `${name} is off the desk: open its chain` : `Open the strip of ${called} on ${name}`}
      title={off ? `${name} is off ${called}` : `${called}: open its ${sum ? 'sum' : 'strip'} on ${name}`}
      onClick={onOpen}
      data-testid={testId}
      {...infoProps(
        off ? 'Off the desk' : called,
        off
          ? `${name} goes to the ${sum ? 'speakers' : 'Master'} without ${called}: ${sum ? 'its sum was taken off the Master' : 'its strip was taken out of the chain'}. A press opens the chain, where it can be put back.`
          : `${sum ? `The Master begins with the sum of ${called}, where its channels come together.` : `${name} ends in a strip of ${called}, the desk the mix is on.`} A press opens it as its plate, with every knob it has, in the chain of this channel.`,
      )}
    >
      {named && <span>{off ? 'Off the desk' : called}</span>}
    </button>
  )
}

/**
 * After the effects of a chain, while the mix is on a desk: that the channel
 * stands on it, whose the plate before this is, and the way off it for this
 * channel alone; or that it is off the desk, and the way back.
 */
export function DeskSeat({ owner, channelLabel, sum = false, testId }: { owner: string; channelLabel: string; sum?: boolean; testId: string }) {
  const tools = useContext(DeskContext)
  if (!tools || tools.state.desk === null) return null
  const { desk, here } = tools.state
  const plate = deskPlate(desk)
  const called = deskCalled(desk)
  const off = tools.state.off.includes(owner)
  return (
    <div
      className="al-desk-seat"
      style={plate ? ({ '--al-desk': plate.plate } as CSSProperties) : undefined}
      data-off={off ? '' : undefined}
      data-testid={testId}
      {...(off
        ? infoProps(
            'Off the desk',
            `The mix is on ${called}, and ${channelLabel} is not: its place on the desk was taken out of this chain. The other channels stand on it as they did.`,
          )
        : infoProps(
            'On the desk',
            `The desk put ${sum ? `its sum, where the channels come together, at the head of this chain` : `the plate before this in the chain`}: the whole mix is on ${called}. Its knobs can be turned for ${channelLabel} alone. Another desk is picked in the Mix, for every channel at once.`,
          ))}
    >
      <p className="al-desk-seat__says">
        <span className="al-desk-seat__head">
          <Plate desk={desk} />
          {off ? 'Off the desk' : 'Desk of the mix'}
        </span>
        {off
          ? `${channelLabel} is off ${called}. The rest of the mix is on it.`
          : sum
            ? 'The first plate is its sum.'
            : `This plate is its strip for ${channelLabel}.`}
      </p>
      {off ? (
        <button
          type="button"
          className="al-cell"
          disabled={!here}
          onClick={() => tools.onPutBack([owner])}
          data-testid={`${testId}-put-back`}
          {...infoProps('Put back on the desk', `Gives ${channelLabel} its place on ${called} again, set as the desk is now. One step of undo.`)}
        >
          Put back
        </button>
      ) : (
        <button
          type="button"
          className="al-cell"
          onClick={() => tools.onTakeOff(owner)}
          data-testid={`${testId}-take-off`}
          {...infoProps(
            'Take off the desk',
            `Takes ${channelLabel} alone off ${called}, as the cross on its plate does. The rest of the mix stays on it, and ${channelLabel} stays off when the desk is changed. Put back brings it back, and so does one step of undo.`,
          )}
        >
          Take off
        </button>
      )}
    </div>
  )
}
