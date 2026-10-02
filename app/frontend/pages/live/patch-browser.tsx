import { useEffect, useMemo, useRef, useState, type ReactNode } from 'react'

import type { Patch, PatchCategory } from '@kieranklaassen/live-mix'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  FilterRow,
  FooterNote,
  FooterTitle,
  GroupHeader,
  ListFooter,
  LOADED_ROW,
  PlayCell,
  ProgressLine,
  useFolds,
  type PreviewModeProps,
} from './browser-list'

/** What one row needs beyond the patch itself. */
export interface PatchRow<T extends Patch> {
  patch: T
  /** Dim text at the row's right edge: a preset's instrument, a chain's effects in order. */
  detail?: string
  /** Dim text at the right of the footer's first line: what kind of thing the row is. */
  meta?: string
  /** A chain's effects by name, in signal order: the footer draws them as the bottom bar does. */
  steps?: readonly string[]
}

export interface PatchGroup<T extends Patch> {
  id: string
  label: string
  rows: PatchRow<T>[]
  /** The group of patches made in the app: its rows can be deleted. */
  made?: boolean
}

/** A group's key in the list: the made group apart from a bank category of the same id. */
function groupKey<T extends Patch>(group: PatchGroup<T>): string {
  return group.made ? 'made' : `bank-${group.id}`
}

/**
 * The jump cell that is lit: All while every group is open, a group's while it
 * is the only one open, none when groups were folded by hand into anything else.
 */
export function litJump(keys: readonly string[], folded: ReadonlySet<string>): string | null {
  const open = keys.filter((key) => !folded.has(key))
  if (open.length === keys.length) return 'all'
  return open.length === 1 ? open[0] : null
}

/** Rows under their category in the bank's order; a category nothing is in is left out. */
export function groupPatches<T extends Patch>(
  rows: readonly PatchRow<T>[],
  categories: readonly PatchCategory[],
): PatchGroup<T>[] {
  const known = new Set(categories.map((category) => category.id))
  const groups = categories.map(({ id, label }) => ({
    id,
    label,
    rows: rows.filter((row) => row.patch.category === id),
  }))
  // A category the list does not name still shows, last, under its own id.
  for (const row of rows) {
    if (known.has(row.patch.category)) continue
    known.add(row.patch.category)
    groups.push({
      id: row.patch.category,
      label: row.patch.category,
      rows: rows.filter((other) => other.patch.category === row.patch.category),
    })
  }
  return groups.filter((group) => group.rows.length > 0)
}

/** True when every word of the query is in the row's name, detail, category or description. */
export function matchesPatch<T extends Patch>(
  row: PatchRow<T>,
  categoryLabel: string,
  query: string,
): boolean {
  const words = query.toLowerCase().split(/\s+/).filter(Boolean)
  if (words.length === 0) return true
  const text = [row.patch.name, row.detail ?? '', categoryLabel, row.patch.description]
    .join(' ')
    .toLowerCase()
  return words.every((word) => text.includes(word))
}

interface PatchBrowserProps<T extends Patch> extends PreviewModeProps {
  /** What the rows are, for labels: "preset" or "chain". */
  noun: string
  rows: readonly PatchRow<T>[]
  categories: readonly PatchCategory[]
  /** False until audio has started: the list reads, nothing loads or plays. */
  enabled: boolean
  /** Whether the picked row can load now (a chain needs a channel to go on). */
  canLoad?: boolean
  /** The rows that are loaded, each with where, as its mark reads: "Keys", "Strokes". */
  loadedOn: ReadonlyMap<string, string>
  loadingId: string | null
  previewingId: string | null
  /** The row whose preview is being rendered. */
  renderingId: string | null
  /** How long the preview that sounds is: the length of the line along its row. */
  previewSec?: number | null
  onLoad: (patch: T) => void
  onPreview: (patch: T) => void
  onStopPreview: () => void
  /** The footer's one action, saying what it does: "Load onto Keys". */
  loadLabel: string
  /** What the action does at more length, for its tooltip. */
  loadHint: string
  error?: string | null
  /** Patches made in the app (by the agent, or saved from a channel): listed first, under "Made". */
  made?: readonly PatchRow<T>[]
  /** Deletes a made patch: the × on its row. */
  onDelete?: (patch: T) => void
  /** A row of cells over the list, one per group: a click shows that group alone. */
  jump?: boolean
  /** A bar between the filter and the list (where a chain goes). */
  children?: ReactNode
  /** For the info view, what a preview of a row is: "Eight seconds of the preset playing a phrase." */
  auditionInfo?: string
  /** For the info view, what the footer's action does; `loadHint` as a sentence when left out. */
  loadInfo?: string
  /** For the info view, why the picked row cannot load while `canLoad` is false. */
  holdInfo?: string
  /** For the info view, what the dim text at a row's right edge is. */
  detailInfo?: string
}

/** What a control that plays says in the info view before audio has started. */
const SOUND_OFF_INFO = 'Nothing plays or loads while sound is off. Sound turns on with your first click on the page.'

const NOTHING_MADE: readonly PatchRow<never>[] = []

/**
 * A list of patches by category, each group under a header that folds. The
 * cell that leads a row sounds it first, beside the session, without loading
 * anything; a click on the row picks it (and, with Preview on, sounds it), and
 * the footer says what it is and holds the one action that loads it. A
 * double-click loads outright.
 */
export default function PatchBrowser<T extends Patch>({
  noun,
  rows,
  categories,
  enabled,
  canLoad = true,
  loadedOn,
  loadingId,
  previewingId,
  renderingId,
  previewSec,
  onLoad,
  onPreview,
  onStopPreview,
  loadLabel,
  loadHint,
  error,
  made = NOTHING_MADE,
  onDelete,
  jump = false,
  previewMode = false,
  onPreviewModeChange,
  children,
  auditionInfo,
  loadInfo,
  holdInfo,
  detailInfo,
}: PatchBrowserProps<T>) {
  const [filter, setFilter] = useState('')
  const [pickedId, setPickedId] = useState<string | null>(null)
  const { folded, setFolded, toggle } = useFolds()
  const list = useRef<HTMLDivElement>(null)
  // The group a jump cell asked for: scrolled to once the others have folded.
  const [jumped, setJumped] = useState<{ key: string } | null>(null)
  const groups = useMemo((): PatchGroup<T>[] => {
    const factory = groupPatches(rows, categories)
    return made.length > 0
      ? [{ id: 'made', label: 'Made', rows: [...made], made: true }, ...factory]
      : factory
  }, [rows, categories, made])
  const visible = useMemo(
    () =>
      groups
        .map((group) => ({
          ...group,
          rows: group.rows.filter((row) => matchesPatch(row, group.label, filter)),
        }))
        .filter((group) => group.rows.length > 0),
    [groups, filter],
  )
  // A filter shows every match: nothing stays folded away while one is typed.
  const filtering = filter.trim() !== ''
  // What a row is called in the info view: "Preset", "Chain".
  const rowTitle = `${noun.charAt(0).toUpperCase()}${noun.slice(1)}`
  const shown = visible.reduce((count, group) => count + group.rows.length, 0)
  const keys = useMemo(() => groups.map(groupKey), [groups])
  const lit = filtering ? null : litJump(keys, folded)
  const picked = useMemo(() => {
    for (const group of groups) {
      const row = group.rows.find((entry) => entry.patch.id === pickedId)
      if (row) return { ...row, group }
    }
    return null
  }, [groups, pickedId])

  useEffect(() => {
    const pane = list.current
    if (!pane || !jumped) return
    const section = pane.querySelector<HTMLElement>(`[data-group="${jumped.key}"]`)
    pane.scrollTop = section?.offsetTop ?? 0
  }, [jumped])

  function showGroup(key: string) {
    setFolded(new Set(key === 'all' ? [] : keys.filter((other) => other !== key)))
    setJumped({ key })
  }
  // With Preview on, picking a row sounds it too, through the play cell's own path.
  function pick(patch: T) {
    setPickedId(patch.id)
    if (previewMode && enabled) onPreview(patch)
  }
  const loadable = enabled && canLoad && loadingId === null
  const sounding = (id: string) => previewingId === id || renderingId === id
  /** What a play cell or Audition does now, for the info view; `idle` is what it says while nothing of the row sounds. */
  const auditionText = (id: string, idle: string) =>
    !enabled
      ? SOUND_OFF_INFO
      : renderingId === id
        ? 'Calls the preview off while it is still being rendered.'
        : previewingId === id
          ? 'Stops the preview. Nothing else changes.'
          : infoText(idle, auditionInfo)

  return (
    <>
      <FilterRow
        value={filter}
        onChange={setFilter}
        count={shown}
        label={`Filter ${noun}s`}
        testId="patch-filter"
        countTestId="patch-count"
        info={`Narrows the list to the ${noun}s that have every word you type in their name, the dim text on their row, their group or their description. Folded groups open while a filter is typed.`}
        previewMode={previewMode}
        onPreviewModeChange={onPreviewModeChange}
      />
      {jump && groups.length > 1 && (
        <div className="shrink-0 overflow-hidden" role="group" aria-label={`Jump to a group of ${noun}s`}>
          <div className="al-bar -mr-px flex flex-wrap" data-testid={`${noun}-jump`}>
            {[{ key: 'all', label: 'All' }, ...groups.map((group) => ({ key: groupKey(group), label: group.label }))].map(
              ({ key, label }) => (
                <button
                  key={key}
                  type="button"
                  disabled={filtering}
                  onClick={() => showGroup(key)}
                  aria-pressed={lit === key}
                  title={key === 'all' ? 'Open every group' : `Show ${label} alone`}
                  className={`al-cell h-5 flex-auto border-b border-al-border text-[10px] ${lit === key ? 'al-cell--on' : ''}`}
                  data-testid={`${noun}-jump-${key}`}
                  {...infoProps(
                    label,
                    filtering
                      ? 'Held while a filter is typed: every match shows then, whatever its group.'
                      : key === 'all'
                        ? `Opens every group of ${noun}s and scrolls the list to its top. Lit while all of them are open.`
                        : `Shows the ${label} ${noun}s alone: every other group folds and the list scrolls to this one. Lit while it is the only group open.`,
                  )}
                >
                  {label}
                </button>
              ),
            )}
          </div>
        </div>
      )}
      {children}
      {error && (
        <p
          className="shrink-0 border-b border-al-border px-1.5 text-[10px] leading-5 text-al-danger"
          data-testid="patch-error"
          {...infoProps('Error', `What went wrong with the last load or preview of a ${noun}. It clears on the next one.`)}
        >
          {error}
        </p>
      )}
      <div
        ref={list}
        className="relative min-h-0 flex-1 overflow-y-auto bg-al-sunken"
        data-testid={`${noun}-list`}
      >
        {visible.length === 0 ? (
          <p
            className="px-1.5 py-1 text-[10px] leading-4 text-al-dim"
            {...(rows.length + made.length === 0
              ? infoProps('Empty list', `There are no ${noun}s in this build, and none has been made here yet.`)
              : infoProps(
                  'No match',
                  `No ${noun} has every word of the filter in its name, the dim text on its row, its group or its description. Empty the filter to see them all.`,
                ))}
          >
            {rows.length + made.length === 0 ? `No ${noun}s.` : 'No match.'}
          </p>
        ) : (
          visible.map((group) => {
            const key = groupKey(group)
            const open = filtering || !folded.has(key)
            return (
              <section
                key={key}
                aria-label={group.label}
                data-group={key}
                data-testid={group.made ? `${noun}-made` : undefined}
              >
                <GroupHeader
                  label={group.label}
                  count={group.rows.length}
                  open={open}
                  onToggle={filtering ? undefined : () => toggle(key)}
                  testId={`${noun}-group`}
                  info={
                    group.made
                      ? `The ${noun}s made in the app: written by the agent, or saved from a channel as it was set.${onDelete ? ' Their rows can be deleted.' : ''}`
                      : `One category of the factory ${noun}s.`
                  }
                />
                {open && (
                  <ul role="list">
                    {group.rows.map(({ patch, detail }) => {
                      const where = loadedOn.get(patch.id)
                      const loading = loadingId === patch.id
                      const playing = previewingId === patch.id
                      const rendering = renderingId === patch.id
                      const isPicked = pickedId === patch.id
                      return (
                        <li
                          key={patch.id}
                          aria-current={where ? 'true' : undefined}
                          className={`group relative flex h-5 items-stretch border-b border-al-line text-[11px] ${
                            where ? LOADED_ROW : isPicked ? 'bg-al-raised' : 'hover:bg-al-raised'
                          }`}
                          data-testid={`${noun}-row`}
                          data-patch-id={patch.id}
                          data-picked={isPicked || undefined}
                        >
                          <PlayCell
                            playing={playing}
                            rendering={rendering}
                            disabled={!enabled}
                            onClick={() => (playing || rendering ? onStopPreview() : onPreview(patch))}
                            label={playing || rendering ? `Stop ${patch.name}` : `Play ${patch.name}`}
                            title="Hear it first: plays beside what you have, changes nothing"
                            testId={`${noun}-play`}
                            info={auditionText(
                              patch.id,
                              `Plays this ${noun} beside what you have, without loading it: nothing in the session changes.`,
                            )}
                          />
                          <button
                            type="button"
                            onClick={() => pick(patch)}
                            onDoubleClick={() => loadable && onLoad(patch)}
                            aria-pressed={isPicked}
                            title={patch.description}
                            className="flex min-w-0 flex-1 items-center gap-1 px-1.5 text-left text-al-text"
                            data-testid={`${noun}-pick`}
                            {...infoProps(
                              rowTitle,
                              infoText(
                                `${
                                  isPicked
                                    ? `Picked: the foot of the list says what this ${noun} is and holds its actions.`
                                    : `Picks this ${noun}: the foot of the list then says what it is and holds its actions.`
                                }${previewMode && enabled ? ' With Preview on, a click plays it too.' : ''}${
                                  loadable ? ` A double-click loads it outright, as ${loadLabel} at the foot does.` : ''
                                }`,
                                [
                                  where &&
                                    `Loaded on ${where} now: the bar at its left and "on ${where}" stay until what it put there is changed.`,
                                  loading ? 'It is loading now.' : detail && detailInfo,
                                ]
                                  .filter(Boolean)
                                  .join(' '),
                              ),
                            )}
                          >
                            <span className="max-w-[70%] shrink-0 truncate">{patch.name}</span>
                            <span className="min-w-0 flex-1" />
                            {where && (
                              <span className="shrink-0 text-[9px] text-al-accent" data-testid={`${noun}-where`}>
                                on {where}
                              </span>
                            )}
                            {loading ? (
                              <span className="shrink-0 text-[9px] text-al-dim">…</span>
                            ) : (
                              detail && (
                                <span className="min-w-0 truncate text-[9px] text-al-dim">{detail}</span>
                              )
                            )}
                          </button>
                          {group.made && onDelete && (
                            <span className="al-bar flex shrink-0">
                              <button
                                type="button"
                                onClick={() => onDelete(patch)}
                                aria-label={`Delete ${patch.name}`}
                                title={`Delete this ${noun}`}
                                className="al-cell w-5 border-l border-r-0 opacity-0 hover:text-al-danger focus-visible:opacity-100 group-hover:opacity-100"
                                data-testid={`${noun}-delete`}
                                {...infoProps(
                                  `Delete ${noun}`,
                                  `Deletes this made ${noun} from the list for good. Whatever it was loaded onto keeps its devices.`,
                                )}
                              >
                                ×
                              </button>
                            </span>
                          )}
                          {playing && <ProgressLine durationSec={previewSec} />}
                        </li>
                      )
                    })}
                  </ul>
                )}
              </section>
            )
          })
        )}
      </div>
      <ListFooter
        testId={`${noun}-footer`}
        infoTitle={picked ? `Picked ${noun}` : `No ${noun} picked`}
        info={
          picked
            ? `What you picked in the list: its name, what kind of thing it is and a line on how it sounds, with Audition and ${loadLabel} for it.`
            : `Nothing is picked yet. A click on a row picks it and opens it here with its actions; a double-click loads it outright.`
        }
      >
        {picked ? (
          <>
            <FooterTitle name={picked.patch.name} meta={picked.meta} />
            {picked.steps && picked.steps.length > 0 && (
              <div
                className="flex h-5 shrink-0 items-center overflow-hidden border-b border-al-line px-1.5"
                data-testid={`${noun}-steps`}
                {...infoProps(
                  'Effects in order',
                  `What the ${noun} is made of: its effects, left to right in the order the signal runs through them, as the bottom bar draws them once it is loaded.`,
                )}
              >
                {picked.steps.map((step, index) => (
                  <span key={index} className="flex min-w-0 items-center">
                    {index > 0 && <span aria-hidden="true" className="al-arrow text-al-accent" />}
                    <span className="truncate border border-al-hairline px-1 text-[9px] leading-3 text-al-text">
                      {step}
                    </span>
                  </span>
                ))}
              </div>
            )}
            {picked.patch.description && <FooterNote>{picked.patch.description}</FooterNote>}
            <div className="al-bar flex h-5 shrink-0">
              <button
                type="button"
                disabled={!enabled}
                onClick={() => (sounding(picked.patch.id) ? onStopPreview() : onPreview(picked.patch))}
                title="Hear it first: plays beside what you have, changes nothing"
                className="al-cell w-20"
                data-testid={`${noun}-audition`}
                {...infoProps(
                  sounding(picked.patch.id) ? 'Stop' : 'Audition',
                  auditionText(
                    picked.patch.id,
                    `Plays the picked ${noun} before you load it, as the play cell on its row does.`,
                  ),
                )}
              >
                {sounding(picked.patch.id) ? 'Stop' : 'Audition'}
              </button>
              <button
                type="button"
                disabled={!loadable}
                onClick={() => onLoad(picked.patch)}
                title={loadHint}
                className="al-cell al-cell--on min-w-0 flex-1 border-r-0"
                data-testid={`${noun}-load`}
                {...infoProps(
                  loadLabel,
                  loadingId === picked.patch.id
                    ? `Loading this ${noun} now.`
                    : !enabled
                      ? SOUND_OFF_INFO
                      : !canLoad
                        ? (holdInfo ?? `Held for now: the picked ${noun} has nowhere to load.`)
                        : loadingId !== null
                          ? `Held while another ${noun} loads.`
                          : (loadInfo ?? `${loadHint}.`),
                )}
              >
                <span className="truncate">{loadingId === picked.patch.id ? 'Loading…' : loadLabel}</span>
              </button>
            </div>
          </>
        ) : (
          <p className="px-1.5 text-[10px] leading-5 text-al-dim" data-testid={`${noun}-footer-hint`}>
            Pick a {noun} to load it, or double-click one.
          </p>
        )}
      </ListFooter>
    </>
  )
}
