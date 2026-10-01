import { useMemo, useState, type ReactNode } from 'react'

import type { Patch, PatchCategory } from '@kieranklaassen/live-mix'

/** What one row needs beyond the patch itself. */
export interface PatchRow<T extends Patch> {
  patch: T
  /** Dim text at the row's right edge: a preset's instrument. */
  detail?: string
}

export interface PatchGroup<T extends Patch> {
  id: string
  label: string
  rows: PatchRow<T>[]
  /** The group of patches made in the app: its rows can be deleted. */
  made?: boolean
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

interface PatchBrowserProps<T extends Patch> {
  /** What the rows are, for labels: "preset" or "chain". */
  noun: string
  rows: readonly PatchRow<T>[]
  categories: readonly PatchCategory[]
  /** False until audio has started: the list reads, nothing loads or plays. */
  enabled: boolean
  /** Whether a click on a row can load it now (a chain needs a channel to go on). */
  canLoad?: boolean
  /** The row last loaded where rows load to. */
  loadedId: string | null
  loadingId: string | null
  previewingId: string | null
  /** The row whose preview is being rendered. */
  renderingId: string | null
  onLoad: (patch: T) => void
  onPreview: (patch: T) => void
  onStopPreview: () => void
  /** What a click on a row does, for its tooltip, e.g. "Click to load". */
  loadHint: string
  error?: string | null
  /** Patches made in the app (by the agent, or saved from a channel): listed first, under "Made". */
  made?: readonly PatchRow<T>[]
  /** Deletes a made patch: the × on its row. */
  onDelete?: (patch: T) => void
  /** A bar between the filter and the list (where a chain goes). */
  children?: ReactNode
}

const NOTHING_MADE: readonly PatchRow<never>[] = []

/**
 * A list of patches by category. A click on a row loads it; Play sounds it
 * first, beside the session, without loading anything.
 */
export default function PatchBrowser<T extends Patch>({
  noun,
  rows,
  categories,
  enabled,
  canLoad = true,
  loadedId,
  loadingId,
  previewingId,
  renderingId,
  onLoad,
  onPreview,
  onStopPreview,
  loadHint,
  error,
  made = NOTHING_MADE,
  onDelete,
  children,
}: PatchBrowserProps<T>) {
  const [filter, setFilter] = useState('')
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

  return (
    <>
      <div className="h-5 shrink-0 border-b border-al-border">
        <input
          type="search"
          value={filter}
          onChange={(event) => setFilter(event.target.value)}
          placeholder="Filter"
          className="al-field"
          aria-label={`Filter ${noun}s`}
          data-testid="patch-filter"
        />
      </div>
      {children}
      {error && (
        <p
          className="shrink-0 border-b border-al-border px-1.5 text-[10px] leading-5 text-al-danger"
          data-testid="patch-error"
        >
          {error}
        </p>
      )}
      <div className="min-h-0 flex-1 overflow-y-auto bg-al-sunken" data-testid={`${noun}-list`}>
        {visible.length === 0 ? (
          <p className="px-1.5 py-1 text-[10px] leading-4 text-al-dim">
            {rows.length + made.length === 0 ? `No ${noun}s.` : 'No match.'}
          </p>
        ) : (
          visible.map((group) => (
            <section
              key={group.made ? 'made' : `bank-${group.id}`}
              aria-label={group.label}
              data-testid={group.made ? `${noun}-made` : undefined}
            >
              <h3 className="sticky top-0 z-10 flex h-5 items-center border-b border-al-line bg-al-panel px-1.5 text-[10px] font-normal uppercase tracking-wide text-al-muted">
                {group.label}
              </h3>
              <ul role="list">
                {group.rows.map(({ patch, detail }) => {
                  const loaded = loadedId === patch.id
                  const loading = loadingId === patch.id
                  const playing = previewingId === patch.id
                  const rendering = renderingId === patch.id
                  return (
                    <li
                      key={patch.id}
                      aria-current={loaded ? 'true' : undefined}
                      className={`group flex h-5 items-stretch border-b border-al-line text-[11px] ${
                        loaded ? 'bg-al-accent-soft' : 'hover:bg-al-raised'
                      }`}
                      data-testid={`${noun}-row`}
                      data-patch-id={patch.id}
                    >
                      <button
                        type="button"
                        disabled={!enabled || !canLoad || loadingId !== null}
                        onClick={() => onLoad(patch)}
                        title={`${loadHint}. ${patch.description}`}
                        className="flex min-w-0 flex-1 items-center gap-1.5 pl-1.5 pr-1 text-left text-al-text disabled:cursor-default"
                        data-testid={`${noun}-load`}
                      >
                        <span className="min-w-0 flex-1 truncate">{patch.name}</span>
                        {loading ? (
                          <span className="shrink-0 text-[9px] text-al-dim">…</span>
                        ) : (
                          detail && (
                            <span className="max-w-[45%] shrink-0 truncate text-[9px] text-al-dim">
                              {detail}
                            </span>
                          )
                        )}
                      </button>
                      <span className="al-bar flex shrink-0">
                        {group.made && onDelete && (
                          <button
                            type="button"
                            onClick={() => onDelete(patch)}
                            aria-label={`Delete ${patch.name}`}
                            title={`Delete this ${noun}`}
                            className="al-cell w-5 border-l border-r-0 opacity-0 hover:text-al-danger focus-visible:opacity-100 group-hover:opacity-100"
                            data-testid={`${noun}-delete`}
                          >
                            ×
                          </button>
                        )}
                        <button
                          type="button"
                          disabled={!enabled}
                          onClick={() => (playing || rendering ? onStopPreview() : onPreview(patch))}
                          aria-label={playing || rendering ? `Stop ${patch.name}` : `Play ${patch.name}`}
                          aria-pressed={playing}
                          title="Hear it first: plays beside what you have, changes nothing"
                          className={`al-cell w-10 border-l border-r-0 ${playing ? 'al-cell--on' : ''}`}
                          data-testid={`${noun}-play`}
                        >
                          {rendering ? '…' : playing ? 'Stop' : 'Play'}
                        </button>
                      </span>
                    </li>
                  )
                })}
              </ul>
            </section>
          ))
        )}
      </div>
    </>
  )
}
