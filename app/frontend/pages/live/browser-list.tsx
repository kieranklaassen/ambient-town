import { Fragment, useEffect, useRef, useState, type KeyboardEvent, type MouseEvent, type ReactNode, type RefObject } from 'react'

import { matchRanges } from './pick-search'

import { Choice, Dropdown, infoProps, infoText, NamedChip, SearchField, Tally, Tick } from '@kieranklaassen/live-mix/react'


import { keyLine, keysLine } from './info-keys'

// What the browser's lists share: the play cell that leads a row, the
// line that runs along a row while it sounds, the header a group folds under,
// the search row with the Play on click switch, the chips and the kinds under it, the
// star that ends a row, and the footer the picked row opens in.

/** Play on click as a list is given it: whether a click on a row also plays it, and the switch that turns that on and off. */
export interface PreviewModeProps {
  previewMode?: boolean
  /** Left out, the list has no Play on click switch. */
  onPreviewModeChange?: (on: boolean) => void
}

/** The row's mark for what loaded it: an accent bar on its left edge over the soft accent. */
export const LOADED_ROW = 'bg-al-accent-soft shadow-[inset_2px_0_0_var(--color-al-accent)]'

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
}

/** The square cell that leads a row: play, or stop while the row sounds. */
export function PlayCell({ playing, rendering = false, disabled, onClick, label, title, testId, info }: PlayCellProps) {
  return (
    <button
      type="button"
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
 * The line along the foot of a row that sounds, from the play cell to the
 * row's end over the length of what plays (`al-progress` in the stylesheet),
 * gone once that has run out. The row is `relative`; without a length there
 * is no line. `fromSec` is how far into the sound the play began: the line
 * begins that far along. A sound started again somewhere else is another
 * line, so whoever draws it gives it a `key` that changes with each start.
 */
export function ProgressLine({ durationSec, fromSec = 0 }: { durationSec: number | null | undefined; fromSec?: number }) {
  if (!durationSec || durationSec <= 0) return null
  return (
    <span
      aria-hidden="true"
      className="al-progress pointer-events-none absolute bottom-0 left-5 right-0 h-px bg-al-accent"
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
}

/**
 * A group's header: its name, how many rows it holds, and a click to fold it.
 * It stays at the top of the list while its rows scroll under it, and says so
 * (`data-pinned-head`): a list that holds one brings a row into view the
 * header's height short of its top (`.al-list` in the stylesheet), so a row
 * the arrow keys land on going up shows below the header, not under it, and
 * the first row of a group shows with its header.
 */
export function GroupHeader({ label, count, open, onToggle, testId, info }: GroupHeaderProps) {
  return (
    <div
      className="sticky top-0 z-10 flex h-5 items-stretch border-b border-al-border bg-al-panel text-[10px] text-al-muted"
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
      <h3 className="flex min-w-0 flex-1 font-normal">
        <button
          type="button"
          disabled={!onToggle}
          onClick={onToggle}
          aria-expanded={open}
          className="flex min-w-0 flex-1 items-center gap-1.5 pl-1.5 text-left uppercase tracking-wide hover:text-al-text disabled:cursor-default disabled:hover:text-al-muted"
          data-testid={testId}
        >
          <svg viewBox="0 0 8 8" width="7" height="7" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.2" className="shrink-0">
            <path d={open ? 'M1 2.5L4 5.5L7 2.5' : 'M2.5 1L5.5 4L2.5 7'} />
          </svg>
          <span className="truncate">{label}</span>
        </button>
      </h3>
      <span className="flex shrink-0 items-center px-1.5 font-mono text-[9px] text-al-dim" data-testid="group-count">{count}</span>
    </div>
  )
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

interface SearchRowProps extends PreviewModeProps {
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
}

/**
 * The search field that heads a list: a magnifier, the field, then once
 * something is typed how many rows it found and the cross that clears it,
 * and beside the field the Play on click switch. Escape in the field clears
 * it too, and Return or Down hands the keys to the list.
 */
export function SearchRow({ value, onChange, placeholder, shown, total, label, testId, countTestId, info, onInto, previewMode = false, onPreviewModeChange }: SearchRowProps) {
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
            <Tally title="How many rows the search found, of all there are" data-testid={countTestId} {...infoProps('Found', 'How many rows the search found, of all the list holds. The chips under the search say how many of them each one shows.')}>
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
      {onPreviewModeChange && (
        <Tick
          on={previewMode}
          onChange={onPreviewModeChange}
          title={previewMode ? 'Play on click is on: a click on a row plays it as well as picking it. Click to turn it off.' : 'Play on click is off: a click on a row only picks it, and its play cell still plays it. Click to turn it on.'}
          data-testid="preview-mode"
          {...infoProps(
            'Play on click',
            infoText(
              previewMode
                ? 'Makes a click on a row play it as well as pick it. It is on now: turn it off to pick rows in silence. The play cell at the start of a row plays it either way.'
                : 'Makes a click on a row play it as well as pick it. It is off now, so a click only picks, and the play cell at the start of a row still plays it.',
              'One setting for samples, presets and chains, remembered in this browser.',
            ),
          )}
        >
          Play on click
        </Tick>
      )}
    </div>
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
  /** How many rows it holds for what is typed. */
  count: number
  title: string
  /** Nothing is behind it whatever is typed: dim, and not to be clicked. */
  empty?: boolean
}

interface ScopeChipsProps {
  chips: readonly ScopeChip[]
  value: ListScope
  onChange: (scope: ListScope) => void
  label: string
  testId: string
}

/** What a chip's state adds to what it is, for the info view. */
export function scopeStateInfo(on: boolean, count: number, dead: boolean): string {
  if (on) return `It is on: the list shows its ${countOf(count, 'row')}. One chip is on at a time.`
  if (dead) return 'Nothing is behind it now, so it cannot be picked.'
  return 'The number is how many rows it holds for what is typed. One chip is on at a time.'
}

/** The chips under Show only: one choice, one on at a time, each with how many rows it holds. They go on to a second row where the pane is narrow. */
export function ScopeChips({ chips, value, onChange, label, testId }: ScopeChipsProps) {
  return (
    <Choice
      wrap
      label={label}
      value={value}
      onChange={onChange}
      data-testid={testId}
      options={chips.map(({ id, label: name, count, title, empty }) => ({
        value: id,
        label: (
          <>
            {name}
            <Tally className="al-head__count" data-testid="chip-count">
              {count}
            </Tally>
          </>
        ),
        disabled: value !== id && (empty ?? count === 0),
        props: {
          title,
          'data-testid': `${testId}-${id}`,
          ...infoProps(name, infoText(/[.!?]$/.test(title) ? title : `${title}.`, scopeStateInfo(value === id, count, empty ?? count === 0))),
        },
      }))}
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
  return on ? `Showing ${name} alone. Click to show every ${noun.one} again.` : count === 0 ? `No ${name} here now` : `Show ${name} alone`
}

/** The same for the info view. */
export function kindInfo(name: string, on: boolean, count: number, noun: ChipNoun = KIND_NOUN): string {
  const said = on
    ? `The list shows ${name} alone. Another press shows every ${noun.one} again. The number is how many rows of this ${noun.one} the search and the chips leave.`
    : count === 0
      ? `Nothing of this ${noun.one} is left by the search and the chip that is on, so there is nothing to show.`
      : `Narrows the list to ${name} alone; another press shows every ${noun.one} again. The number is how many rows of this ${noun.one} the search and the chips leave.`
  return noun.about ? `${said} ${noun.about}` : said
}

/** The room at each end of the line of kinds where the chips fade out, at its end under the picker and at its start once it is scrolled on: a chip brought into sight stops short of it. */
const KIND_LINE_END = 14

/**
 * One chip per kind with how many rows it holds now: a press shows that kind
 * alone, another press all again. In a pane with rows to spare they stand in
 * columns, every one in sight. Where the head is folded they are one line
 * that scrolls sideways, under the wheel too, and where that line holds more
 * than is in sight a picker at its end lists every kind with its count: the
 * chip of the one picked there is brought into sight.
 */
export function KindChips({ kinds, value, onChange, label, testId, chipTestId, swatch, noun = KIND_NOUN }: KindChipsProps) {
  const line = useRef<HTMLDivElement>(null)
  // Whether the line holds more than is in sight is the stylesheet's to act on: it is said on the element, not kept in state.
  const says = () => {
    const row = line.current
    row?.parentElement?.toggleAttribute('data-spills', row.scrollWidth > row.clientWidth + 1)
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
  // The chip that is on is in sight: one picked from the list at the line's end may stand past its edge.
  useEffect(() => {
    const row = line.current
    const lit = value === null ? null : row?.querySelector<HTMLElement>('[aria-pressed="true"]')
    if (!row || !lit) return
    const start = lit.offsetLeft - row.offsetLeft
    if (start < row.scrollLeft + KIND_LINE_END) row.scrollLeft = Math.max(0, start - KIND_LINE_END)
    else if (start + lit.offsetWidth > row.scrollLeft + row.clientWidth - KIND_LINE_END) row.scrollLeft = start + lit.offsetWidth - row.clientWidth + KIND_LINE_END
  }, [value])
  return (
    <div className="al-head__kindline">
      <div
        ref={line}
        className="al-head__kinds"
        role="group"
        aria-label={label}
        data-testid={testId}
        // A wheel that turns up and down moves a line that only goes sideways.
        onWheel={(event) => {
          const row = event.currentTarget
          if (row.scrollWidth > row.clientWidth && Math.abs(event.deltaY) > Math.abs(event.deltaX)) row.scrollLeft += event.deltaY
        }}
      >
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
        onChange={(event) => {
          onChange(event.target.value === '' ? null : event.target.value)
          // Every one again: the line is back at its start.
          if (event.target.value === '' && line.current) line.current.scrollLeft = 0
        }}
        className="al-head__kinds-all"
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
  /** What a press does, for the info view, in a list that has no Starred chip. */
  info?: string
}

/** The cell that ends a row: its star. It neither picks the row nor plays it. */
export function StarCell({ on, onToggle, name, testId, info }: StarCellProps) {
  return (
    <button
      type="button"
      onClick={(event) => {
        event.stopPropagation()
        onToggle()
      }}
      onDoubleClick={(event) => event.stopPropagation()}
      aria-label={on ? `Take the star off ${name}` : `Star ${name}`}
      aria-pressed={on}
      title={on ? 'Starred: it is listed under Starred. Click to take the star off.' : 'Star it, to find it again under Starred'}
      className={`al-cell al-star w-5 border-r-0 px-0 ${on ? 'al-star--on' : ''}`}
      data-testid={testId}
      {...infoProps(
        on ? 'Starred' : 'Star',
        infoText(
          info ??
            (on
              ? `${name} is starred: it is listed under the Starred chip. A press takes the star off.`
              : `Stars ${name}, to find it again under the Starred chip.`),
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
      className="flex h-5 w-full items-center justify-between gap-1.5 border-b border-al-line pl-[26px] pr-1.5 text-left text-[10px] text-al-dim hover:bg-al-raised hover:text-al-text"
      data-testid={testId}
      {...infoProps(
        'More matches',
        `The search found ${count} more ${where}, which the chip that is on leaves out. A press switches to All and keeps what is typed.`,
      )}
    >
      <span className="min-w-0 truncate">{count} more {where}</span>
      <span className="al-list__aside shrink-0 text-al-muted">show all</span>
    </button>
  )
}

/** The foot of a list: what the picked row is, under a rule, with its action last. `press` is the list's `useDoublePress`, where it has one. */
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
    <div className="flex shrink-0 flex-col border-t border-al-rule bg-al-panel" data-testid={testId} {...press} {...infoProps(infoTitle, info)}>
      {children}
    </div>
  )
}

/** The footer's first line: the row's name, and dim at the right what kind of thing it is. */
export function FooterTitle({ name, meta }: { name: string; meta?: string }) {
  return (
    <div className="flex h-5 shrink-0 items-center justify-between gap-1.5 border-b border-al-line px-1.5 text-[11px]">
      <span className="min-w-0 truncate text-al-text">{name}</span>
      {meta && <span className="shrink-0 text-[9px] text-al-dim">{meta}</span>}
    </div>
  )
}

/** One line on how the row sounds: two lines of it at most, the rest in its tooltip. */
export function FooterNote({ children }: { children: string }) {
  return (
    <p className="al-foot-note shrink-0 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4 text-al-muted" title={children}>
      <span className="line-clamp-2">{children}</span>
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
    const fit = list && row ? Math.floor(list.clientHeight / row.offsetHeight) : NaN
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
