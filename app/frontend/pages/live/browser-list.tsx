import { useState, type ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'

// What the browser's three lists share: the play cell that leads a row, the
// line that runs along a row while it sounds, the header a group folds under,
// the filter row with the Preview cell, and the footer the picked row opens in.

/** Preview mode as a list is given it: whether a click on a row also plays it, and the cell that turns that on and off. */
export interface PreviewModeProps {
  previewMode?: boolean
  /** Left out, the list has no Preview cell. */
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
 * is no line.
 */
export function ProgressLine({ durationSec }: { durationSec: number | null | undefined }) {
  if (!durationSec || durationSec <= 0) return null
  return (
    <span
      aria-hidden="true"
      className="al-progress pointer-events-none absolute bottom-0 left-5 right-0 h-px bg-al-accent"
      style={{ animationDuration: `${durationSec}s` }}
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

/** A group's header: its name, how many rows it holds, and a click to fold it. */
export function GroupHeader({ label, count, open, onToggle, testId, info }: GroupHeaderProps) {
  return (
    <div
      className="sticky top-0 z-10 flex h-5 items-stretch border-b border-al-border bg-al-panel text-[10px] text-al-muted"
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

interface FilterRowProps extends PreviewModeProps {
  value: string
  onChange: (value: string) => void
  /** How many rows the list shows. */
  count: number
  label: string
  testId: string
  countTestId: string
  /** What the filter matches against, for the info view. */
  info: string
}

/** The filter box with, at its right, how many rows the list shows and the Preview cell. */
export function FilterRow({ value, onChange, count, label, testId, countTestId, info, previewMode = false, onPreviewModeChange }: FilterRowProps) {
  return (
    <div className="flex h-5 shrink-0 border-b border-al-border bg-al-sunken">
      <input
        type="search"
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder="Filter"
        className="al-field min-w-0 flex-1"
        aria-label={label}
        data-testid={testId}
        {...infoProps('Filter', infoText(info, keyLine('browser.focusFilter')))}
      />
      <span
        className="flex shrink-0 items-center px-1.5 font-mono text-[9px] text-al-dim"
        data-testid={countTestId}
        {...infoProps('Count', 'How many rows the list holds, or with a filter typed how many match. Rows in folded groups count too.')}
      >
        {count}
      </span>
      {onPreviewModeChange && (
        <button
          type="button"
          aria-pressed={previewMode}
          onClick={() => onPreviewModeChange(!previewMode)}
          title={previewMode ? 'Preview is on: a click on a row plays it as well as picking it. Click to turn it off.' : 'Preview is off: a click on a row only picks it, and its play cell still plays it. Click to turn it on.'}
          className={`al-cell border-l border-r-0 border-al-border text-[10px] ${previewMode ? 'al-cell--on' : ''}`}
          data-testid="preview-mode"
          {...infoProps(
            'Preview',
            infoText(
              previewMode
                ? 'Makes a click on a row play it as well as pick it. It is on now: turn it off to pick rows in silence. The play cell at the start of a row plays it either way.'
                : 'Makes a click on a row play it as well as pick it. It is off now, so a click only picks, and the play cell at the start of a row still plays it.',
              'One setting for samples, presets and chains, remembered in this browser.',
            ),
          )}
        >
          Preview
        </button>
      )}
    </div>
  )
}

/** The foot of a list: what the picked row is, under a rule, with its action last. */
export function ListFooter({ children, testId, infoTitle, info }: { children: ReactNode; testId?: string; infoTitle: string; info: string }) {
  return (
    <div className="flex shrink-0 flex-col border-t border-al-rule bg-al-panel" data-testid={testId} {...infoProps(infoTitle, info)}>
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
    <p className="shrink-0 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4 text-al-muted" title={children}>
      <span className="line-clamp-2">{children}</span>
    </p>
  )
}
