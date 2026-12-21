import { createContext, Fragment, useContext, useEffect, useRef, useState, type KeyboardEvent, type MouseEvent, type ReactNode, type RefObject } from 'react'

import { matchRanges } from './pick-search'

import { Choice, Dropdown, infoProps, infoText, NamedChip, SearchField, Tally } from '@kieranklaassen/live-mix/react'

import { keyLine, keysLine } from './info-keys'

// What the browser's lists share: the play cell that leads a row, the
// line that runs along a row while it sounds, the header a group folds under,
// the search row, the scopes and the kinds under it, the star that ends a row,
// the footer the picked row opens in, and the Play on click switch. How they look
// in the browser is in `pro/look/browser.css`.

/** Play on click as a list is given it: whether a click on a row also plays it. */
export interface PreviewModeProps {
  previewMode?: boolean
}

interface PlayCellProps {
  /** Sounding now: the cell shows stop. */
  playing: boolean
  /** Its audio is being rendered before it sounds. */
  rendering?: boolean
  disabled?: boolean
  onClick: () => void
  label: string
  title?: string
  testId?: string
  /** What the cell does now, for the info view; its name there is Play, or Stop while the row sounds. */
  info: string
  tabIndex?: RowReach
}

/** The square cell that leads a row: play, or stop while the row sounds. */
export function PlayCell({ playing, rendering = false, disabled, onClick, label, title, testId, info, tabIndex }: PlayCellProps) {
  return (
    <button
      type="button"
      tabIndex={tabIndex}
      disabled={disabled}
      onClick={(event) => {
        event.stopPropagation()
        onClick()
      }}
      aria-label={label}
      aria-pressed={playing}
      title={title}
      className={`al-cell w-5 px-0 ${playing ? 'al-cell--on' : 'border-al-line'}`}
      data-testid={testId}
      // Return on it is the row's, as on the row's name: Space is the key that plays and stops.
      data-row-play=""
      data-state={rendering ? 'rendering' : playing ? 'playing' : 'idle'}
      {...infoProps(playing || rendering ? 'Stop' : 'Play', info)}
    >
      {rendering ? (
        '…'
      ) : (
        <svg viewBox="0 0 10 10" width="8" height="8" aria-hidden="true" fill="currentColor">
          {playing ? <rect x="1.5" y="1.5" width="7" height="7" /> : <path d="M2 1L9 5L2 9Z" />}
        </svg>
      )}
    </button>
  )
}

/**
 * The line along the foot of a row that sounds, from its start to its end
 * over the length of what plays (`al-progress` in the stylesheet),
 * gone once that has run out. Without a length there
 * is no line. `fromSec` is how far into the sound the play began: the line
 * begins that far along. A sound started again somewhere else is another
 * line, so whoever draws it gives it a `key` that changes with each start.
 */
export function ProgressLine({ durationSec, fromSec = 0 }: { durationSec: number | null | undefined; fromSec?: number }) {
  if (!durationSec || durationSec <= 0) return null
  return (
    <span
      aria-hidden="true"
      className="al-progress"
      style={{ animationDuration: `${durationSec}s`, animationDelay: fromSec > 0 ? `-${Math.min(fromSec, durationSec)}s` : undefined }}
      data-testid="row-progress"
    />
  )
}

interface GroupHeaderProps {
  label: string
  /** How many rows are inside, folded or not. */
  count: number
  open: boolean
  /** Left out, the group cannot be folded now (a filter shows every match). */
  onToggle?: () => void
  testId?: string
  /** What the group holds, for the info view: a sentence after the one on folding. */
  info?: string
  /** Out of the reach of Tab while it is open (`groupInReach`): its rows are walked with the arrows. Folded it is always in reach, since no key of the list opens it. */
  tabIndex?: RowReach
}

/**
 * A group's header: its name, how many rows it holds, and a click to fold it.
 * It stays at the top of the list while its rows scroll under it, and says so
 * (`data-pinned-head`): a list that holds one brings a row into view the
 * header's height short of its top (`.al-list` in the stylesheet), so a row
 * the arrow keys land on going up shows below the header, not under it, and
 * the first row of a group shows with its header.
 */
export function GroupHeader({ label, count, open, onToggle, testId, info, tabIndex }: GroupHeaderProps) {
  return (
    <div
      className="al-group"
      data-pinned-head=""
      {...infoProps(
        'Group',
        infoText(
          !onToggle
            ? 'Stays open while a filter is typed, so every match shows. The number counts the matches in this group.'
            : open
              ? 'Folds the rows of this group away under its header. The number counts them, folded or not.'
              : 'Opens this group again to show its rows. The number counts them, folded or not.',
          info,
        ),
      )}
    >
      <h3>
        <button type="button" tabIndex={open ? tabIndex : undefined} disabled={!onToggle} onClick={onToggle} aria-expanded={open} className="al-group__fold" data-testid={testId}>
          <FoldMark open={open} />
          <span className="truncate">{label}</span>
        </button>
      </h3>
      <span className="al-group__count" data-testid="group-count">{count}</span>
    </div>
  )
}

/** The mark before what folds: it points down over rows that show, and at the name while they are away. */
export function FoldMark({ open }: { open: boolean }) {
  return (
    <svg viewBox="0 0 8 8" width="8" height="8" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round">
      <path d={open ? 'M1.2 2.6L4 5.4L6.8 2.6' : 'M2.6 1.2L5.4 4L2.6 6.8'} />
    </svg>
  )
}

/** The plus of a cell that adds one to a list. */
export function PlusMark() {
  return (
    <svg viewBox="0 0 12 12" width="12" height="12" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round">
      <path d="M6 1.5V10.5M1.5 6H10.5" />
    </svg>
  )
}

/** The cross of a cell that takes a choice back. */
export function CrossMark() {
  return (
    <svg viewBox="0 0 12 12" width="10" height="10" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round">
      <path d="M2.5 2.5L9.5 9.5M9.5 2.5L2.5 9.5" />
    </svg>
  )
}

interface AddCellProps {
  /** What it opens, as its name: "Make a new sound". */
  name: string
  open: boolean
  onToggle: () => void
  testId: string
  /** What it shows, for the info view, as a sentence. */
  shows: string
}

/**
 * The plus in a list's head: what adds one to the list waits behind it, so
 * the list has that room until it is asked for. What it shows stays in the
 * page while it is folded away (`data-folds` on it, for the stylesheet).
 */
export function AddCell({ name, open, onToggle, testId, shows }: AddCellProps) {
  return (
    <button
      type="button"
      onClick={onToggle}
      aria-expanded={open}
      aria-label={open ? `Fold ${name} away` : name}
      title={open ? `Fold ${name} away` : name}
      className="al-cell al-head__add"
      data-testid={testId}
      {...infoProps(name, `${shows} ${open ? 'Another press folds it away again, so the list has its room.' : 'It is folded away until it is asked for, so the list has its room.'}`)}
    >
      <PlusMark />
    </button>
  )
}

const ShowAdd = createContext<(() => void) | null>(null)

/** Given by a list to what its plus shows: how that brings itself into view. */
export const ShowAddProvider = ShowAdd.Provider

/** Brings what a plus shows into view while it has something to say. */
export function useShowsItself(says: unknown) {
  const show = useContext(ShowAdd)
  const latest = useRef(show)
  latest.current = show
  useEffect(() => {
    if (says) latest.current?.()
  }, [says])
}

/** Which groups are folded, by key: all open to begin with. */
export function useFolds() {
  const [folded, setFolded] = useState<ReadonlySet<string>>(new Set())
  const toggle = (key: string) =>
    setFolded((previous) => {
      const next = new Set(previous)
      if (!next.delete(key)) next.add(key)
      return next
    })
  return { folded, setFolded, toggle }
}

/** How many of a thing, in words: "1 sample", "79 sounds". */
export function countOf(count: number, one: string, many = `${one}s`): string {
  return `${count} ${count === 1 ? one : many}`
}

interface SearchRowProps {
  value: string
  onChange: (value: string) => void
  /** What is searched and how many there are: "Search 79 sounds". */
  placeholder: string
  /** How many rows the list shows, and how many there are to find among. */
  shown: number
  total: number
  label: string
  testId: string
  countTestId: string
  /** What the search looks through, for the info view. */
  info: string
  /** Return or Down in the field: the keys go to the list under it, on a row of what it shows. Left out, the two keys do nothing here. */
  onInto?: () => void
  /** What ends the row: the plus of a list that can be added to. */
  children?: ReactNode
}

/**
 * The search field that heads a list: a magnifier, the field, then once
 * something is typed how many rows it found and the cross that clears it.
 * Escape in the field clears it too, and Return or Down hands the keys to
 * the list. What adds to the list stands at its end.
 */
export function SearchRow({ value, onChange, placeholder, shown, total, label, testId, countTestId, info, onInto, children }: SearchRowProps) {
  const typed = value !== ''
  return (
    <div className="al-search shrink-0" role="search">
      <SearchField
        label={label}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        onKeyDown={(event) => {
          // With a modifier the key is the field's: Shift+Down selects what was typed to its end.
          const bare = !event.shiftKey && !event.altKey && !event.ctrlKey && !event.metaKey
          const into = onInto && bare && (event.key === 'Enter' || event.key === 'ArrowDown') && !event.nativeEvent.isComposing
          if (!into && (event.key !== 'Escape' || !typed || event.nativeEvent.isComposing)) return
          // Escape empties the field and stays in it; the page's own shortcuts do not see it.
          event.preventDefault()
          event.stopPropagation()
          if (into) onInto()
          else onChange('')
        }}
        placeholder={placeholder}
        title={`${label}: a word finds it by name, kind or what it is made of. Escape clears.`}
        autoComplete="off"
        spellCheck={false}
        data-testid={testId}
        {...infoProps('Search', infoText(info, [onInto && 'Return or Down goes on into the list, where Return puts the picked row to use.', typed && 'Escape empties it.'].filter(Boolean).join(' '), keyLine('browser.focusFilter')))}
        found={
          typed && (
            <Tally title="How many rows the search found, of all there are" data-testid={countTestId} {...infoProps('Found', 'How many rows the search found, of all the list holds. The scopes under the search say how many of them each one shows.')}>
              {shown} of {total}
            </Tally>
          )
        }
        onClear={typed ? () => onChange('') : undefined}
        clearProps={{
          title: 'Clear the search (Escape)',
          'data-testid': `${testId}-clear`,
          ...infoProps('Clear search', infoText('Empties the search, so the list shows everything again.', keysLine('Escape'))),
        }}
      />
      {children}
    </div>
  )
}

/**
 * The Play on click switch, a pair of headphones: its name is its label, its
 * tooltip and its info entry. One setting for every list, so it stands once,
 * at the foot of the pane beside how loud its rows are heard.
 */
export function PlayOnClickCell({ on, onChange }: { on: boolean; onChange: (on: boolean) => void }) {
  return (
    <button
      type="button"
      onClick={() => onChange(!on)}
      aria-pressed={on}
      aria-label="Play on click"
      title={on ? 'Play on click is on: a click on a row plays it as well as picking it. Click to turn it off.' : 'Play on click is off: a click on a row only picks it, and its play cell still plays it. Click to turn it on.'}
      className={`al-cell ${on ? 'al-cell--on' : ''}`}
      data-testid="preview-mode"
      data-view-switch=""
      {...infoProps(
        'Play on click',
        infoText(
          on
            ? 'Makes a click on a row play it as well as pick it. It is on now: turn it off to pick rows in silence. The play cell at the start of a row plays it either way.'
            : 'Makes a click on a row play it as well as pick it. It is off now, so a click only picks, and the play cell at the start of a row still plays it.',
          'One setting for samples, presets, chains and effects, remembered in this browser.',
        ),
      )}
    >
      <svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3" strokeLinecap="round" strokeLinejoin="round">
        <path d="M2.7 10V8a5.3 5.3 0 0 1 10.6 0v2" />
        <rect x="2.2" y="9" width="2.6" height="4.4" rx="1.1" fill="currentColor" />
        <rect x="11.2" y="9" width="2.6" height="4.4" rx="1.1" fill="currentColor" />
      </svg>
    </button>
  )
}

/** A name with the letters a search found drawn in the accent. */
export function Matched({ text, query }: { text: string; query: string }) {
  const ranges = matchRanges(text, query)
  if (ranges.length === 0) return <>{text}</>
  let at = 0
  return (
    <>
      {ranges.map(([start, end]) => {
        const before = text.slice(at, start)
        at = end
        return (
          <Fragment key={start}>
            {before}
            <mark className="al-match">{text.slice(start, end)}</mark>
          </Fragment>
        )
      })}
      {text.slice(at)}
    </>
  )
}

/**
 * Which rows a list shows: the ones that suit where things stand now (the
 * loaded instrument's, the channel's, the piece's), all of them, the ones
 * loaded lately, or the starred.
 */
export type ListScope = 'context' | 'all' | 'recent' | 'starred'

/** The chip that is on: the one chosen, or the context one until one is; All where the context holds nothing. */
export function scopeInUse(chosen: ListScope | null, fallback: ListScope, contextApplies: boolean): ListScope {
  const scope = chosen ?? fallback
  return scope === 'context' && !contextApplies ? 'all' : scope
}

interface ScopeRowsInput<T> {
  /** The rows the search found, best first. */
  found: readonly T[]
  scope: ListScope
  keyOf: (row: T) => string
  starred: ReadonlySet<string>
  /** Newest first. */
  recent: readonly string[]
  inContext: (row: T) => boolean
  /** The context rows lead the list rather than being the only ones in it. */
  lead?: boolean
  /** A search is typed: Recent keeps the search's order instead of newest first. */
  searching: boolean
}

/** How many of the found rows each chip holds, and the rows of the chip that is on. */
export function scopeRows<T>({ found, scope, keyOf, starred, recent, inContext, lead = false, searching }: ScopeRowsInput<T>): { counts: Record<ListScope, number>; rows: T[] } {
  const rank = new Map(recent.map((key, index) => [key, index]))
  const held: Record<ListScope, T[]> = {
    context: found.filter(inContext),
    all: [...found],
    recent: found.filter((row) => rank.has(keyOf(row))),
    starred: found.filter((row) => starred.has(keyOf(row))),
  }
  if (!searching) held.recent.sort((a, b) => rank.get(keyOf(a))! - rank.get(keyOf(b))!)
  const counts = { context: held.context.length, all: held.all.length, recent: held.recent.length, starred: held.starred.length }
  return { counts, rows: scope === 'context' && lead ? held.all : held[scope] }
}

export interface ScopeChip {
  id: ListScope
  label: string
  /** The end of the label, which says it where the whole is too long beside the pack's field. */
  short?: string
  /** How many rows it holds for what is typed. */
  count: number
  title: string
  /** Nothing is behind it whatever is typed: dim, and not to be clicked. */
  empty?: boolean
  /** The sign the context's chip is drawn by where there is no room for its words; left out, a stroke. */
  sign?: ScopeSign
  /** It puts its rows first and hides none, so it is as quiet as All while it is on. */
  leads?: boolean
}

/** What suits where things stand: a stroke for the piece's own, keys for the loaded instrument's, a target for the channel's. */
export type ScopeSign = 'piece' | 'keys' | 'channel'

interface ScopeChipsProps {
  chips: readonly ScopeChip[]
  value: ListScope
  onChange: (scope: ListScope) => void
  label: string
  testId: string
  /** They have the row to themselves, so each is written out; beside another control each but All is a sign. */
  words?: boolean
}

const SCOPE_SIGNS: Record<ScopeSign | 'recent' | 'starred', ReactNode> = {
  piece: <path d="M2.5 5.2H8M6.5 10.8H13.5" strokeWidth="3" />,
  keys: <path d="M2.5 3.5H13.5V12.5H2.5ZM6.2 3.5V9.2M9.8 3.5V9.2" />,
  channel: (
    <>
      <circle cx="8" cy="8" r="5.3" />
      <circle cx="8" cy="8" r="1.6" fill="currentColor" />
    </>
  ),
  recent: (
    <>
      <circle cx="8" cy="8" r="5.5" />
      <path d="M8 4.9V8L10.2 9.4" />
    </>
  ),
  starred: <path d="M8 2.2L9.8 6L14 6.5L10.9 9.4L11.7 13.6L8 11.5L4.3 13.6L5.1 9.4L2 6.5L6.2 6Z" />,
}

/** The longest name a chip has the room to say beside the pack's field, in letters: a longer one is its sign there. */
const SHORT_NAME = 11

/** What a chip's state adds to what it is, for the info view: with how many rows it holds, which its sign has no room to say. */
export function scopeStateInfo(on: boolean, count: number, dead: boolean): string {
  if (on) return `It is on: the list shows its ${countOf(count, 'row')}. One of them is on at a time.`
  if (dead) return 'Nothing is behind it now, so it cannot be picked.'
  return `It holds ${countOf(count, 'row')} for what is typed. One of them is on at a time.`
}

/**
 * Which rows a list shows, one choice in one joined row: All, then what suits
 * where things stand, then the lately used and the starred. Beside the pack's
 * field there is room for a short name or two, and the rest are drawn as a
 * sign; the name and the count stay in the page for a screen reader, in the
 * tooltip and in the info view. With the row to themselves they are written out.
 */
export function ScopeChips({ chips, value, onChange, label, testId, words = false }: ScopeChipsProps) {
  return (
    <Choice
      label={label}
      value={value}
      onChange={onChange}
      data-testid={testId}
      className="al-scopes"
      data-words={words ? '' : undefined}
      options={chips.map(({ id, label: name, short, count, title, empty, sign, leads }) => {
        const dead = empty ?? count === 0
        // The start of a name too long for the row is for a screen reader alone.
        const cut = !words && short !== undefined && name.length > SHORT_NAME && name.endsWith(short) ? name.length - short.length : 0
        return {
          value: id,
          label: (
            <>
              {id !== 'all' && (
                <svg viewBox="0 0 16 16" width="14" height="14" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3" strokeLinecap="round" strokeLinejoin="round">
                  {SCOPE_SIGNS[id === 'context' ? (sign ?? 'piece') : id]}
                </svg>
              )}
              <span className="al-scopes__name">{cut > 0 && <span className="sr-only">{name.slice(0, cut)}</span>}{name.slice(cut)}</span>{' '}
              <Tally className="al-scopes__count" data-testid="chip-count">
                {count}
              </Tally>
            </>
          ),
          disabled: value !== id && dead,
          props: {
            title: id === 'all' ? title : `${name}: ${countOf(count, 'row')}. ${title}`,
            'data-neutral': id === 'all' || leads ? '' : undefined,
            'data-says': id === 'context' && name.length - cut <= SHORT_NAME ? '' : undefined,
            'data-testid': `${testId}-${id}`,
            ...infoProps(name, infoText(/[.!?]$/.test(title) ? title : `${title}.`, scopeStateInfo(value === id, count, dead))),
          },
        }
      })}
    />
  )
}

export interface KindCell {
  key: string
  label: string
  /** How many rows of this kind the search and the chip leave. */
  count: number
}

interface KindChipsProps {
  kinds: readonly KindCell[]
  /** The kind the list is narrowed to, if any. */
  value: string | null
  onChange: (key: string | null) => void
  label: string
  testId: string
  /** The test id of one chip, from its key. */
  chipTestId: (key: string) => string
  /** A CSS colour for the mark at each chip's left, where the kinds have colours of their own. */
  swatch?: string
  /** What the chips are of, where they are not kinds of sound: the list's files by the colour they are tagged with. */
  noun?: ChipNoun
}

/** What a line of chips narrows by, in the words its tooltips and the info view use. */
export interface ChipNoun {
  /** One of them: `kind`. */
  one: string
  /** All of them, as the list's first entry says it: `Every kind`. */
  every: string
  /** A sentence on what they are, for the info view, where that needs saying. */
  about?: string
}

const KIND_NOUN: ChipNoun = { one: 'kind', every: 'Every kind' }

/** What a kind's chip says in its tooltip, by whether it is on and whether anything is behind it. */
export function kindTitle(name: string, on: boolean, count: number, noun: ChipNoun = KIND_NOUN): string {
  return on ? `Showing ${name} alone. Click to show every ${noun.one} again.` : count === 0 ? `No ${name} here now` : `Show ${name} alone: ${count}`
}

/** The same for the info view. */
export function kindInfo(name: string, on: boolean, count: number, noun: ChipNoun = KIND_NOUN): string {
  const said = on
    ? `The list shows ${name} alone. Another press shows every ${noun.one} again. The search and the scope leave ${countOf(count, 'row')} of this ${noun.one}.`
    : count === 0
      ? `Nothing of this ${noun.one} is left by the search and the scope that is on, so there is nothing to show.`
      : `Narrows the list to ${name} alone; another press shows every ${noun.one} again. The search and the scope leave ${countOf(count, 'row')} of this ${noun.one}.`
  return noun.about ? `${said} ${noun.about}` : said
}

/**
 * One chip per kind: a press shows that kind alone, another press all again.
 * They stand on one line (three in a very tall pane), each whole. What the
 * line has no room for is on lines of its own under it: the wheel and Tab
 * bring those up a line at a time, and the cell at the line's end lists every
 * kind with its count. The chip of the one picked there is brought into sight.
 */
export function KindChips({ kinds, value, onChange, label, testId, chipTestId, swatch, noun = KIND_NOUN }: KindChipsProps) {
  const line = useRef<HTMLDivElement>(null)
  // Whether more lines wait than are in sight is the stylesheet's to act on: it is said on the element, not kept in
  // state. Asked with the cell away, since the chips may fit in the room the cell takes.
  const says = () => {
    const row = line.current
    row?.parentElement?.removeAttribute('data-spills')
    row?.parentElement?.toggleAttribute('data-spills', row.scrollHeight > row.clientHeight + 1)
  }
  // The counts change with what is typed, and the pane is dragged wider and narrower. Asked only then, and by the
  // watch on the sizes, which speaks once the page is laid out and at its start too: asking lays the page out.
  const said = kinds.map(({ key, label: name, count }) => `${key} ${name} ${count}`).join('\n')
  useEffect(() => {
    if (typeof ResizeObserver === 'undefined') says()
  }, [said, value])
  useEffect(() => {
    if (!line.current || typeof ResizeObserver === 'undefined') return
    const watch = new ResizeObserver(says)
    watch.observe(line.current)
    // Each chip too: another typeface makes them wider in a line as wide as it was.
    for (const chip of line.current.children) watch.observe(chip)
    return () => watch.disconnect()
  }, [said])
  // The line of the chip that is on is the one in sight: one picked from the list may stand on another.
  // With none on it is the first line, whichever way the last one was let go.
  useEffect(() => {
    const row = line.current
    if (row && value === null) row.scrollTop = 0
    const lit = value === null ? null : row?.querySelector<HTMLElement>('[aria-pressed="true"]')
    if (!row || !lit) return
    const top = lit.offsetTop - row.offsetTop
    if (top < row.scrollTop || top + lit.offsetHeight > row.scrollTop + row.clientHeight) row.scrollTop = top
  }, [value])
  return (
    <div className="al-kinds">
      <div ref={line} className="al-kinds__line" role="group" aria-label={label} data-testid={testId}>
        {kinds.map(({ key, label: name, count }) => {
          const on = value === key
          return (
            <NamedChip
              key={key}
              swatch={swatch}
              count={<span data-testid="kind-count">{count}</span>}
              on={on}
              disabled={!on && count === 0}
              onClick={() => onChange(on ? null : key)}
              title={kindTitle(name, on, count, noun)}
              data-testid={chipTestId(key)}
              {...infoProps(name, kindInfo(name, on, count, noun))}
            >
              {name}
            </NamedChip>
          )
        })}
      </div>
      <Dropdown
        label={`${label}, as a list`}
        title={`${noun.every}, as a list`}
        value={value ?? ''}
        onChange={(event) => onChange(event.target.value === '' ? null : event.target.value)}
        className="al-kinds__all"
        data-testid={`${testId}-menu`}
        {...infoProps(noun.every, `Lists every ${noun.one} with how many rows it holds now, for the ones the line has no room to show. Picking one narrows the list to it, as a press on its chip does; ${noun.every} shows them all again.`)}
      >
        <option value="">{noun.every}</option>
        {kinds.map(({ key, label: name, count }) => (
          <option key={key} value={key} disabled={value !== key && count === 0}>
            {name} · {count}
          </option>
        ))}
      </Dropdown>
    </div>
  )
}

interface StarCellProps {
  on: boolean
  onToggle: () => void
  /** The row's name, for the label. */
  name: string
  testId: string
  /** What a press does, for the info view, in a list with no Starred. */
  info?: string
  tabIndex?: RowReach
}

/** The cell that ends a row: its star. It neither picks the row nor plays it. Not given, it shows only on the row in hand (`al-row` in the stylesheet). */
export function StarCell({ on, onToggle, name, testId, info, tabIndex }: StarCellProps) {
  return (
    <button
      type="button"
      tabIndex={tabIndex}
      onClick={(event) => {
        event.stopPropagation()
        onToggle()
      }}
      onDoubleClick={(event) => event.stopPropagation()}
      aria-label={on ? `Take the star off ${name}` : `Star ${name}`}
      aria-pressed={on}
      title={on ? 'Starred: it is listed under Starred. Click to take the star off.' : 'Star it, to find it again under Starred'}
      className={`al-cell al-star ${on ? 'al-star--on' : ''}`}
      data-testid={testId}
      {...infoProps(
        on ? 'Starred' : 'Star',
        infoText(
          info ??
            (on
              ? `${name} is starred: it is listed under Starred. A press takes the star off.`
              : `Stars ${name}, to find it again under Starred.`),
          info === undefined
            ? 'The star neither picks the row nor plays it. Stars are remembered in this browser.'
            : 'Stars are remembered in this browser.',
        ),
      )}
    >
      <svg viewBox="0 0 10 10" width="9" height="9" aria-hidden="true" fill={on ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="0.9" strokeLinejoin="round">
        <path d="M5 0.9L6.25 3.6L9.2 3.95L7 5.95L7.6 8.9L5 7.4L2.4 8.9L3 5.95L0.8 3.95L3.75 3.6Z" />
      </svg>
    </button>
  )
}

interface MoreRowProps {
  /** How many matches the chip that is on leaves out. */
  count: number
  /** Where they are: "in other instruments". */
  where: string
  onShowAll: () => void
  testId: string
}

/** The last row while the context chip hides matches: how many, and a click that shows them all and keeps the search. */
export function MoreRow({ count, where, onShowAll, testId }: MoreRowProps) {
  return (
    <button
      type="button"
      onClick={onShowAll}
      title="Show every match: switches to All and keeps what is typed"
      className="al-row-more"
      data-testid={testId}
      {...infoProps(
        'More matches',
        `The search found ${count} more ${where}, which the scope that is on leaves out. A press switches to All and keeps what is typed.`,
      )}
    >
      <span className="min-w-0 truncate">{count} {where}</span>
      <span className="al-row-more__does">show all</span>
    </button>
  )
}

/** The foot of a list: what the picked row is, with its action last. `press` is the list's `useDoublePress`, where it has one. */
export function ListFooter({
  children,
  testId,
  infoTitle,
  info,
  press,
}: {
  children: ReactNode
  testId?: string
  infoTitle: string
  info: string
  press?: DoublePressProps
}) {
  return (
    <div className="al-list-foot" data-testid={testId} {...press} {...infoProps(infoTitle, info)}>
      {children}
    </div>
  )
}

interface FootHintProps {
  /** One line: what a click on a row does, and what a double-click does. */
  children: string
  testId: string
  press?: DoublePressProps
}

/** What a click does, at the foot of a list until something of it is picked: what that is then has the place. */
export function FootHint({ children, testId, press }: FootHintProps) {
  return (
    <div className="al-list-foot" data-hint="" {...press} {...infoProps('Nothing picked', infoText('What you pick in the list opens here: what it is, and what can be done with it.', children))}>
      <p className="al-list-foot__line" data-testid={testId}>{children}</p>
    </div>
  )
}

interface EmptyListProps {
  /** What is so, in a sentence. */
  says: string
  /** The one thing to do about it: what its button says and what it does. Left out, the sentence says how. */
  way?: { does: string; info: string; act: () => void }
  /** What the info view calls it, and says of it. */
  title: string
  info: string
  testId?: string
}

/** What stands in a list with no row in it: what is so, and the one thing to do about it. */
export function EmptyList({ says, way, title, info, testId }: EmptyListProps) {
  return (
    <div className="al-list__empty" data-testid={testId} {...infoProps(title, info)}>
      <p className="al-list__line">{says}</p>
      {way && (
        <button type="button" onClick={way.act} className="al-cell" data-testid="empty-list-way" {...infoProps(way.does, way.info)}>
          {way.does}
        </button>
      )}
    </div>
  )
}

interface NothingFoundProps {
  plural: string
  /** What is typed in the search, or nothing. */
  typed: string
  /** A scope, a kind or a group is on beside the search. */
  narrowed: boolean
  /** The row under it already offers what the search found elsewhere (`MoreRow`). */
  offered?: boolean
  scope: ListScope
  /** What puts a row under Recent: "picked", "loaded". */
  lately: string
  onAll: () => void
  onClear: () => void
}

/**
 * The same for a list that has rows and shows none of them: what was looked
 * for, and the way back to more. A search under a scope or a kind is let out
 * of those first and keeps its words; one over the whole list is emptied.
 */
export function NothingFound({ plural, typed, narrowed, offered = false, scope, lately, onAll, onClear }: NothingFoundProps) {
  const showAll = { does: 'Show all', info: `Switches to All and to every kind, so the list shows every one of the ${plural}.`, act: onAll }
  if (typed === '') {
    if (scope === 'starred') return <EmptyList says="Nothing starred yet. The star at the end of a row puts it here." way={showAll} title="Nothing starred" info={`None of the ${plural} has a star yet. The star at the end of a row puts it here.`} />
    if (scope === 'recent') return <EmptyList says={`Nothing ${lately} lately.`} way={showAll} title="Nothing recent" info={`None of the ${plural} has been ${lately} lately. All shows every one.`} />
    return <EmptyList says={`No ${plural} of this kind here.`} way={showAll} title="No match" info={`None of the ${plural} is of the kind that is on, under the scope that is on. All shows every one.`} />
  }
  return (
    <EmptyList
      says={narrowed ? `No “${typed}” among these ${plural}.` : `No “${typed}” in the ${plural}.`}
      way={
        offered
          ? undefined
          : narrowed
            ? { does: 'Search them all', info: `Looks for the same words in every one of the ${plural}: the scope and the kind that are on are let go.`, act: onAll }
            : { does: 'Clear the search', info: 'Empties the search, so the list shows everything again.', act: onClear }
      }
      title="No match"
      info={`None of the ${plural} has every word of the search${narrowed ? ', under the scope and the kind that are on' : ''}.`}
    />
  )
}

/** What the pack is that the list is narrowed to, over its first row: it is read once and goes up with the rows. */
export function PackLead({ name, description, testId }: { name: string; description: string; testId: string }) {
  return (
    <p className="al-list__lead" data-testid={testId} {...infoProps(name, `What this pack is: ${description}`)}>
      {description}
    </p>
  )
}

/** The footer's first line: the row's name, and quieter at the right what kind of thing it is. */
export function FooterTitle({ name, meta }: { name: string; meta?: string }) {
  return (
    <div className="al-list-foot__title">
      <span className="al-list-foot__name">{name}</span>
      {meta && <span className="al-list-foot__meta">{meta}</span>}
    </div>
  )
}

/** One line on how the row sounds: two lines of it at most, the rest in its tooltip. An `alarm` says what went wrong. */
export function FooterNote({ children, alarm = false, ...rest }: { children: string; alarm?: boolean; role?: 'status'; 'data-testid'?: string }) {
  return (
    <p className={alarm ? 'al-foot-note al-foot-note--alarm' : 'al-foot-note'} title={children} {...rest}>
      <span>{children}</span>
    </p>
  )
}

/** What goes on everything the second press of a double press can land on: the list, and what stands around it. */
export interface DoublePressProps {
  onClickCapture: (event: MouseEvent<HTMLElement>) => void
  onDoubleClickCapture: (event: MouseEvent<HTMLElement>) => void
}

/** The row whose name holds a press. */
const rowNamePressed = (target: Element) =>
  target.closest('[data-row-name]')?.closest<HTMLElement>('[data-row-key]')?.dataset.rowKey ?? null

/**
 * A double press is the row's its first press was on. That press can change
 * what stands under the pointer (the foot opens over the last rows, a line
 * comes up above the list), so the second lands on another row or on no row
 * at all: it is not a press of what it lands on, and what it uses is the row
 * the two began on. A row's name reports its presses with `began`, with the
 * count the browser gives a click (1 for a first press, 2 for the second of a
 * double press); `props` go on the list and on what stands around it. A double
 * click that no counted press came before (a script's) is left to the row.
 * `pressed` says which row a press is on, by the key in its `data-row-key`,
 * and null where it is on no row or on a cell of one: left out, a row is
 * pressed on its name.
 */
export function useDoublePress<T>(
  keyOf: (row: T) => string,
  onDouble: (row: T) => void,
  pressed: (target: Element) => string | null = rowNamePressed,
) {
  const first = useRef<T | null>(null)
  const act = useRef(onDouble)
  act.current = onDouble
  const props: DoublePressProps = {
    onClickCapture: (event) => {
      const began = first.current
      if (began === null) return
      const on = pressed(event.target as Element)
      if (event.detail === 2) {
        // On the row it began on, the press is the row's own. Anywhere else it presses nothing.
        if (on === keyOf(began)) return
        event.preventDefault()
        event.stopPropagation()
      } else if (on === null) {
        // A press of something else: no double press of a row is under way.
        first.current = null
      }
    },
    onDoubleClickCapture: (event) => {
      const began = first.current
      if (began === null) return
      first.current = null
      event.stopPropagation()
      act.current(began)
    },
  }
  return {
    /** A press on a row's name. */
    began: (row: T, count: number) => {
      if (count <= 1) first.current = count === 1 ? row : null
    },
    props,
  }
}

interface ListKeysInput<T> {
  /** The scrolling element that holds the rows: it takes the focus and the keys. */
  container: RefObject<HTMLElement | null>
  /** The rows on show, top to bottom; a folded group's are left out. */
  rows: readonly T[]
  /** Names a row: its element carries the same value in `data-row-key`. */
  keyOf: (row: T) => string
  /** The key of the row the arrows start from: the picked one. */
  current: string | null
  /** Up or down landed on a row, or a page key did: pick it, as a click on it does. */
  onMove: (row: T) => void
  /**
   * End, in a list that draws its rows a part at a time: has the rest drawn,
   * and gives the last row there is. Left out, End lands on the last of `rows`.
   */
  onEnd?: () => T | undefined
  /**
   * In a list that draws its rows a part at a time: a step down or a page
   * down came within a page of the last row that is drawn. The view nearing
   * that row draws more by itself, but only once the browser has a moment
   * between two keys to say so; with a key held on a machine that has none,
   * the walk would stand still on the last drawn row. Left out, nothing is asked.
   */
  onNearEnd?: () => void
  /** Space: stop what sounds, or start the row's preview. No row when the list is empty: there is still something to stop. */
  onToggle: (row: T | undefined) => void
  /**
   * Return: a row put to use, a preset or a chain loaded, a sample laid on
   * the field. It is the picked row, or with the focus on a play cell that
   * cell's own row (`own`). No row when the picked one is not on show (its
   * group is folded, a search left it out): the list knows what it picked.
   * Left out, Return does nothing.
   */
  onEnter?: (row: T | undefined, own: boolean) => void
  /**
   * Left or right on the picked row, for a list whose rows hold rows of their
   * own: true when the key was used (a row opened or folded, or the pick moved
   * to the row above). Given, the two keys are the list's whenever it has the
   * keys: a press with nothing to open or fold does nothing, and goes no
   * further. Left out, they are not the list's.
   */
  onSide?: (row: T | undefined, side: 'left' | 'right') => boolean
}

/** How many rows a page key moves where the list cannot be measured: it is not laid out. */
const ROWS_A_PAGE = 10

/** The `tabIndex` of what stands in a list: -1 is out of the reach of Tab. */
export type RowReach = -1 | undefined

/**
 * Tab stops at a list once: the arrows walk its rows, and on from the list
 * Tab comes to what the picked row can do and to nothing of any other row. A
 * list of thousands would else hold the keyboard for as many presses.
 */
export function rowReach(picked: boolean): RowReach {
  return picked ? undefined : -1
}

/** The group whose head Tab comes to while every group is open: the one the picked row is in, else the first. */
export function groupInReach<G>(groups: readonly G[], holdsPicked: (group: G) => boolean): G | undefined {
  return groups.find(holdsPicked) ?? groups[0]
}

/**
 * A list's own keys while it has the focus: up and down walk the rows, each
 * picked as it is landed on (so with Play on click on it is heard), Page Up and
 * Page Down do the same a page of rows at a time, Home and End go to the
 * first row and the last, Space starts and stops the picked row's preview
 * (and so does Shift+Return), Return puts the
 * picked row to use. A click anywhere in the list gives it
 * the focus, and `focus` gives it from outside (the search field, a cell of
 * the footer). The keys it takes stop here: Space elsewhere is the
 * transport's, the arrows nudge a stroke, and Home is the playhead's.
 */
export function useListKeys<T>({ container, rows, keyOf, current, onMove, onEnd, onNearEnd, onToggle, onEnter, onSide }: ListKeysInput<T>) {
  const rowElement = (key: string) =>
    [...(container.current?.querySelectorAll<HTMLElement>('[data-row-key]') ?? [])].find((element) => element.dataset.rowKey === key)
  // Only a move by key brings the row into view: a click is already on it.
  const moved = useRef(false)
  useEffect(() => {
    if (!moved.current || current === null) return
    moved.current = false
    rowElement(current)?.scrollIntoView?.({ block: 'nearest' })
  }, [container, current])

  /** A page of rows: as many as fit in the list's height, less one, so a page on still shows the row it began on. */
  function rowsAPage(): number {
    const list = container.current
    const row = (current === null ? undefined : rowElement(current)) ?? list?.querySelector<HTMLElement>('[data-row-key]')
    // A list that scrolls with what stands round it is as tall as all its rows: what holds it is the height in sight.
    const inSight = list && Math.min(list.clientHeight, list.parentElement?.clientHeight || Infinity)
    const fit = inSight && row ? Math.floor(inSight / row.offsetHeight) : NaN
    return Number.isFinite(fit) && fit > 0 ? Math.max(fit - 1, 1) : ROWS_A_PAGE
  }

  function onKeyDown(event: KeyboardEvent<HTMLElement>) {
    // With a modifier the key is someone else's: Shift+Space is still the transport's.
    if (event.metaKey || event.ctrlKey || event.altKey) return
    // Bar Shift+Return, a second key to hear the picked row: it does what Space does here.
    const hear = event.shiftKey && event.key === 'Enter'
    if (event.shiftKey && !hear) return
    // A cell reached with Tab keeps its own Space and Return; the row's own
    // name is not such a cell: on it the two mean what they mean on the list.
    // A play cell keeps its Space, and its Return is the row's: Space hears, Return uses.
    const target = event.target as HTMLElement
    const onControl = target !== event.currentTarget && !target.hasAttribute('data-row-name')
    const onPlay = target.hasAttribute('data-row-play')
    const at = rows.findIndex((row) => keyOf(row) === current)
    const take = () => {
      event.preventDefault()
      event.stopPropagation()
    }
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      take()
      const down = event.key === 'ArrowDown'
      // An empty list still has the keys: nothing moves, and no stroke is nudged behind it.
      const next = at < 0 ? (down ? 0 : rows.length - 1) : at + (down ? 1 : -1)
      if (down && next >= rows.length - ROWS_A_PAGE) onNearEnd?.()
      if (next < 0 || next >= rows.length) return
      moved.current = true
      onMove(rows[next])
    } else if (event.key === 'PageDown' || event.key === 'PageUp' || event.key === 'Home' || event.key === 'End') {
      // Left alone, Page Up, Page Down and End scroll the list away from the picked row without moving it, and Home goes on to the page and puts the playhead at the start.
      take()
      const last = event.key === 'End' ? onEnd?.() : undefined
      if (rows.length === 0) return
      const down = event.key === 'PageDown'
      const to =
        event.key === 'Home'
          ? 0
          : event.key === 'End'
            ? rows.length - 1
            : at < 0
              ? (down ? 0 : rows.length - 1)
              : Math.min(Math.max(at + (down ? rowsAPage() : -rowsAPage()), 0), rows.length - 1)
      if (down && to >= rows.length - ROWS_A_PAGE) onNearEnd?.()
      const row = last ?? rows[to]
      // On that row already, at the top or the end: nothing is picked again.
      if (keyOf(row) === current) return
      moved.current = true
      onMove(row)
    } else if ((event.key === 'ArrowRight' || event.key === 'ArrowLeft') && onSide) {
      // A list that opens and folds rows with these two keeps them: a press too many, on a row with nothing to open, nudges no stroke behind it.
      take()
      if (onSide(rows[at], event.key === 'ArrowRight' ? 'right' : 'left')) moved.current = true
    } else if (event.key === ' ' && onControl) {
      // The cell's own Space, and only that: it does not go on to start the transport.
      event.stopPropagation()
    } else if (hear && onControl) {
      // A cell keeps its own Return, shifted too.
      return
    } else if (event.key === ' ' || hear) {
      take()
      if (!event.repeat) onToggle(rows[Math.max(at, 0)])
    } else if (event.key === 'Enter' && (!onControl || onPlay) && onEnter) {
      take()
      // A key held down is one Return: a sample is laid once, not once for every repeat.
      if (event.repeat) return
      const key = onPlay ? target.closest<HTMLElement>('[data-row-key]')?.dataset.rowKey : undefined
      const own = key === undefined ? undefined : rows.find((row) => keyOf(row) === key)
      onEnter(own ?? rows[at], own !== undefined)
    }
  }

  const focus = () => container.current?.focus({ preventScroll: true })
  return {
    /** What goes on the list's element. */
    props: {
      tabIndex: 0,
      onKeyDown,
      // After a click on a row or a cell in it the keys are the list's. Taken on
      // the way down: the play cell and the star keep their clicks from the row.
      onClickCapture: focus,
    },
    /** Hands the list the keys from outside it. */
    focus,
    /**
     * Hands the list the keys from the search field over it, with the row they
     * start from in sight: the picked row where the search left it on show,
     * else the row the list picks next, its best match.
     */
    into: () => {
      focus()
      const row = current === null ? undefined : rowElement(current)
      if (row) row.scrollIntoView?.({ block: 'nearest' })
      else moved.current = true
    },
  }
}
