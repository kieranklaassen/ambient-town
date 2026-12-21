import { memo, useEffect, useMemo, useRef, useState, type ReactNode, type RefObject } from 'react'

import type { Patch, PatchCategory } from '@kieranklaassen/live-mix'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { patchWords } from '@/audio/device-words'

import {
  AddCell,
  CrossMark,
  FoldMark,
  FooterNote,
  FooterTitle,
  GroupHeader,
  KindChips,
  ListFooter,
  Matched,
  EmptyList,
  FootHint,
  MoreRow,
  NothingFound,
  PackLead,
  PlayCell,
  ProgressLine,
  ScopeChips,
  SearchRow,
  ShowAddProvider,
  StarCell,
  countOf,
  groupInReach,
  rowReach,
  scopeInUse,
  useDoublePress,
  useListKeys,
  scopeRows,
  useFolds,
  type ListScope,
  type PreviewModeProps,
  type ScopeChip,
  type ScopeSign,
} from './browser-list'
import { keysLine } from './info-keys'
import { matchRanges, queryWords, searchRows, type Searchable } from './pick-search'
import { usePickPrefs } from './use-pick-prefs'
import { TWO_PRESSES_INFO, useTwoPresses } from './use-two-presses'
import { useSwitchedOff } from './use-station-notes'
import { warmTarget } from './warm-intent'
import { PlateMark, PlateStack } from './plate-mark'

/** What one row needs beyond the patch itself. */
export interface PatchRow<T extends Patch> {
  patch: T
  /** Dim text at the row's right edge: a preset's instrument, a chain's effects in order. */
  detail?: string
  /** Dim text at the right of the footer's first line: what kind of thing the row is. */
  meta?: string
  /** A chain's effects by name, in signal order: the footer draws them as the bottom bar does. */
  steps?: readonly string[]
  /** The same effects by device id: the row draws their pedals before its name. */
  board?: readonly string[]
  /** The device the row is of, drawn as its plate before the name: a preset's instrument, an effect. */
  plate?: { deviceId: string; shape: 'instrument' | 'effect' }
  /** The group the row stands in, by its id among the list's categories, where that is not the patch's own category: the direction of a preset in its instrument's pack. */
  groupId?: string
  /** Where the row comes from, when the list holds rows from several places: the name of its pack, with its direction in an instrument's pack. A search finds it by this, and the footer says it. */
  source?: string
  /** What a search finds it by besides what is drawn of it: the instrument, where every row of the list is for one and none says so. */
  also?: string
  /**
   * The row this one stands under, by its patch id: an effect's own preset
   * under the effect. At rest it is set in a step and shows once that row is
   * unfolded; a search, Recent and Starred list it like any other row.
   */
  under?: string
  /** The person's own, in a list that is not all made here: its row can be deleted, as a made one can. */
  own?: boolean
  /** A row of the person's own whose cross is left out: a list that deletes nothing of theirs from where it is shown. */
  fixed?: boolean
  /** What this row is, in the info view and on its cells, where it is not one of the list's noun: "instrument", among presets. */
  what?: string
  /** For the info view, what a preview of this row is, where it is not the list's. */
  auditionInfo?: string
  /** For the info view, what loading this row does, where it is not what the list's rows do. */
  loadInfo?: string
  /** What the cross on this row says it deletes, and for the info view what it takes away, where they are not the list's. */
  deleteNoun?: string
  deleteInfo?: string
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

/** Rows under their category in the bank's order; a category nothing is in is left out. */
export function groupPatches<T extends Patch>(
  rows: readonly PatchRow<T>[],
  categories: readonly PatchCategory[],
): PatchGroup<T>[] {
  const inGroup = new Map<string, PatchGroup<T>>(categories.map(({ id, label }) => [id, { id, label, rows: [] }]))
  for (const row of rows) {
    const id = row.groupId ?? row.patch.category
    let group = inGroup.get(id)
    // A category the list does not name still shows, last, under its own id.
    if (!group) inGroup.set(id, (group = { id, label: id, rows: [] }))
    group.rows.push(row)
  }
  return [...inGroup.values()].filter((group) => group.rows.length > 0)
}

/** What a row is found by: its name first, then its group, its instrument or effects, and how it sounds. */
export function patchSearchable<T extends Patch>(row: PatchRow<T>, groupLabel: string): Searchable {
  return {
    name: row.patch.name,
    more: [groupLabel, row.detail ?? '', ...(row.steps ?? []), row.source ?? '', row.also ?? '', row.patch.description],
    words: patchWords(row.patch),
    ...(row.under !== undefined ? { nested: true } : {}),
  }
}

/** The chip after All: the rows that suit where things stand now. */
export interface PatchContext<T extends Patch> {
  /** What the chip reads: "For Sine", "For Master". */
  label: string
  /** What it reads where that is too long beside the pack's field. */
  short?: string
  title: string
  has: (row: PatchRow<T>) => boolean
  /**
   * The groups that lead the list while the chip is on, by category id, first
   * one first. Given, the chip puts its rows ahead of the others; left out, it
   * shows its rows alone and the last row offers the rest.
   */
  lead?: readonly string[]
  /** Where the rows it leaves out are, for that last row: "in other instruments". */
  rest?: string
  /** The sign it is drawn by where there is no room for its words. */
  sign?: ScopeSign
}

interface PatchBrowserProps<T extends Patch> extends PreviewModeProps {
  /** What the rows are, for labels and test ids: "preset" or "chain". */
  noun: string
  /** What the search and the chips call them all, where that is not the noun with an s: "effects and presets". A list of two things says no number of them, which would be a number of neither. */
  things?: string
  /** For the info view, what one group of the list is; left out, a category of the factory bank. */
  groupInfo?: string
  /** Given, a row can be dragged out of the list: this writes what the drag carries. */
  onDragRow?: (patch: T, dataTransfer: DataTransfer) => void
  /** For the info view, where a row dragged out of the list can be let go. */
  dragInfo?: string
  /** For the info view, what the × on a row of the person's own takes away; left out, it is worded for a made patch. */
  deleteInfo?: string
  /** What the cross on a row says it deletes, where that is not the list's noun: a preset among effects. */
  deleteNoun?: string
  rows: readonly PatchRow<T>[]
  categories: readonly PatchCategory[]
  /** A row's key among the stars and recent picks, from its patch id. */
  pickKey: (id: string) => string
  /** The chip after All; one that only puts its rows first is on until another is chosen. */
  context?: PatchContext<T>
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
  /** The same as a double-click does it, in the foot until a row is picked: "adds". */
  loadWord?: string
  /** What the action does at more length, for its tooltip. */
  loadHint: string
  /** For the info view, what a preview of a row is: "Eight seconds of the preset playing a phrase." */
  auditionInfo?: string
  /** For the info view, what the footer's action does; `loadHint` as a sentence when left out. */
  loadInfo?: string
  /** For the info view, why the picked row cannot load while `canLoad` is false. */
  holdInfo?: string
  /** For the info view, what the dim text or the chips at a row's right edge are. */
  detailInfo?: string
  error?: string | null
  /** Patches made in the app (by the agent, or saved from a channel): listed first, under "Made". */
  made?: readonly PatchRow<T>[]
  /** Deletes a made patch: the × on its row. */
  onDelete?: (patch: T) => void
  /** A row picked from outside the list, by id: the one just made, so the foot of the list says what it is. */
  reveal?: string | null
  /** A row between the search and the scopes (where a chain goes). */
  children?: ReactNode
  /** The field that narrows the list to one pack: it shares its row with the scopes, and has one of its own once it does (`onePack`). */
  pack?: ReactNode
  onePack?: boolean
  /** The pack it is narrowed to: what it is stands over the first of its rows. */
  packLead?: { name: string; description: string }
  /** What adds one to the list: the rows that make a new one. They wait behind a plus at the end of the search. */
  head?: ReactNode
  /** What that plus is called, and for the info view what it shows. */
  addName?: string
  addShows?: string
  /** For the info view, what the Made group holds, where that is more than patches made in the app. */
  madeInfo?: string
  /** More actions for the picked row, on a line of their own at the foot of the list over Audition; nothing for a row that has none. */
  footerActions?: (row: PatchRow<T>) => ReactNode
  /** A line under the list, over its foot: what the last thing done to the list had to say. Under the list, so no row moves for it. */
  note?: ReactNode
}

const NOTHING_MADE: readonly PatchRow<never>[] = []

/**
 * How many rows a list draws at first, and how many more a press on its last
 * row draws. A list of thousands is searched and counted whole, but only
 * what is being looked at is in the page.
 */
export const ROWS_AT_A_TIME = 200

/**
 * How many rows a search draws at first. What it found stands best first and
 * is one list in place of the groups, so every row of it is made anew: fewer
 * of them are drawn before the first frame than at rest, and the rest as the
 * view nears them, as everywhere.
 */
export const ROWS_FOUND_AT_FIRST = 100

/**
 * How many more rows are drawn each time the end of what is drawn nears the
 * view: few enough to draw inside one frame, so scrolling never waits on it.
 */
export const ROWS_A_STEP = 10

/** How far below the view the end of what is drawn is when more rows are drawn: sixty rows ahead. */
const DRAW_AHEAD_PX = 1200

/** What a run of rows all say at their end is said by the first of them and by every so many-th, so one that says it is always in sight. */
const SAID_AGAIN = 8

/** One row with the group it is in, as the search reads it. */
interface Entry<T extends Patch> extends Searchable {
  row: PatchRow<T>
  group: PatchGroup<T>
}

/** What a control that plays says in the info view before audio has started. */
const SOUND_OFF_INFO = 'Nothing plays or loads while sound is off. Sound turns on with your first click on the page.'

/** The same on a remote, which has no sound of its own to turn on: where presets and chains are loaded. */
function useSoundOffInfo(): string {
  return useSwitchedOff('chain')?.info ?? SOUND_OFF_INFO
}

/**
 * What a chain is made of, at the end of its row: its first effect by name and
 * how many more there are, or all of them in order where the pane has the
 * room. In a search the one that was found is named, since it is why the row
 * is there. A screen reader has all of them at any width.
 */
function MadeOf({ steps, query, testId }: { steps: readonly string[]; query: string; testId: string }) {
  const found = query === '' ? -1 : steps.findIndex((step) => matchRanges(step, query).length > 0)
  const first = <Matched text={steps[Math.max(found, 0)]} query={query} />
  return (
    <span className="al-list__aside al-row__detail" data-testid={testId}>
      {steps.length === 1 ? first : (
        <>
          <span className="al-made-of__short" aria-hidden="true">{first}{` +${steps.length - 1}`}</span>
          <span className="al-made-of__all"><Steps steps={steps} query={query} /></span>
        </>
      )}
    </span>
  )
}

/** A chain's effects in order, as words with the chain's arrow between two: each whole, on to another line where the row is too narrow. */
function Steps({ steps, query = '' }: { steps: readonly string[]; query?: string }) {
  return (
    <>
      {steps.map((step, index) => (
        <span key={index} className="al-steps__one">
          {index > 0 && <span aria-hidden="true" className="al-steps__to" />}
          <Matched text={step} query={query} />
        </span>
      ))}
    </>
  )
}

/** What a row calls when it is pressed. The list keeps one for its whole life, so a row is drawn again only when what it shows changes. */
interface RowActs<T extends Patch> {
  preview: (patch: T) => void
  stopPreview: () => void
  /** A press on the row's name, with the count the browser gives the click. */
  press: (patch: T, count: number) => void
  load: (patch: T) => void
  toggleStar: (patch: T) => void
  pressDelete: (patch: T) => void
  toggleFold: (patch: T) => void
  drag: (patch: T, dataTransfer: DataTransfer) => void
}

interface ListRowProps<T extends Patch> {
  row: PatchRow<T>
  noun: string
  rowTitle: string
  /** Where the row is loaded now, when it is. */
  where: string | undefined
  loading: boolean
  playing: boolean
  rendering: boolean
  picked: boolean
  starred: boolean
  /** Its × has been pressed once and asks again. */
  armed: boolean
  deletable: boolean
  enabled: boolean
  loadable: boolean
  loadLabel: string
  previewMode: boolean
  filter: string
  previewSec: number | null | undefined
  auditionInfo: string | undefined
  detailInfo: string | undefined
  /** How many rows stand under this one where the list nests them; 0 for a row with none, or a list that is flat. */
  rowsUnder: number
  /** Those rows show. */
  unfolded: boolean
  /** It stands under another row that shows above it: set in a step. */
  nested: boolean
  /** The rows above say the same at their end: this one says it once it is in hand. */
  said: boolean
  draggable: boolean
  dragInfo: string | undefined
  deleteInfo: string | undefined
  deleteNoun: string
  acts: RefObject<RowActs<T>>
}

function ListRow<T extends Patch>({
  row: { patch, detail, steps, board, plate, own, what, auditionInfo: rowAuditionInfo, deleteNoun: rowDeleteNoun, deleteInfo: rowDeleteInfo },
  noun,
  rowTitle: listRowTitle,
  where,
  loading,
  playing,
  rendering,
  picked: isPicked,
  starred,
  armed,
  deletable,
  enabled,
  loadable,
  loadLabel,
  previewMode,
  filter,
  previewSec,
  auditionInfo: listAuditionInfo,
  detailInfo,
  rowsUnder,
  unfolded,
  nested,
  said,
  draggable,
  dragInfo,
  deleteInfo: listDeleteInfo,
  deleteNoun: listDeleteNoun,
  acts,
}: ListRowProps<T>) {
  const soundOff = useSoundOffInfo()
  // A row that is not one of the list's noun says what it is, and what its own preview and its own cross do.
  const one = what ?? noun
  const rowTitle = what ? `${what.charAt(0).toUpperCase()}${what.slice(1)}` : listRowTitle
  const auditionInfo = rowAuditionInfo ?? listAuditionInfo
  const deleteNoun = rowDeleteNoun ?? listDeleteNoun
  const deleteInfo = rowDeleteInfo ?? listDeleteInfo
  // Under its effect a preset need not say whose it is, only that it is the person's own; how many an effect has is on the cell that opens them.
  const aside = nested ? (own ? 'yours' : undefined) : rowsUnder > 0 ? undefined : detail
  const reach = rowReach(isPicked)
  return (
    <li
      aria-current={where ? 'true' : undefined}
      className={`al-row al-row--patch group ${isPicked ? 'al-row--chosen' : ''}`}
      data-testid={`${noun}-row`}
      data-patch-id={patch.id}
      data-row-key={patch.id}
      data-picked={isPicked || undefined}
      data-nested={nested || undefined}
      data-holds={rowsUnder > 0 || undefined}
      data-cells={deletable || undefined}
      data-warm={warmTarget(noun, patch.id)}
      draggable={draggable || undefined}
      onDragStart={draggable ? (event) => acts.current.drag(patch, event.dataTransfer) : undefined}
    >
      <PlayCell
        tabIndex={reach}
        playing={playing}
        rendering={rendering}
        disabled={!enabled}
        onClick={() => (playing || rendering ? acts.current.stopPreview() : acts.current.preview(patch))}
        label={playing || rendering ? `Stop ${patch.name}` : `Play ${patch.name}`}
        title="Hear it first: plays beside what you have, changes nothing"
        testId={`${noun}-play`}
        info={
          !enabled
            ? soundOff
            : rendering
              ? 'Calls the preview off while it is still being rendered.'
              : playing
                ? 'Stops the preview. Nothing else changes.'
                : infoText(
                    `Plays this ${one} beside what you have, without loading it: nothing in the session changes. It picks the row too${
                      loadable ? ', so Return then loads what you are hearing' : ''
                    }.`,
                    auditionInfo,
                  )
        }
      />
      {rowsUnder > 0 && (
        <button
          type="button"
          tabIndex={reach}
          onClick={() => acts.current.toggleFold(patch)}
          aria-expanded={unfolded}
          aria-label={unfolded ? `Fold the presets of ${patch.name} away` : `Show the presets of ${patch.name}`}
          title={unfolded ? 'Fold its presets away' : `Show its ${rowsUnder === 1 ? 'preset' : `${rowsUnder} presets`}`}
          className="al-row__fold"
          data-testid={`${noun}-fold`}
          {...infoProps(
            'Presets',
            infoText(
              unfolded
                ? `Folds the ${rowsUnder === 1 ? 'preset' : `${rowsUnder} presets`} of ${patch.name} away under its row.`
                : `Shows the ${rowsUnder === 1 ? 'preset' : `${rowsUnder} presets`} of ${patch.name} under its row, each a row to hear and to load like this one.`,
              'With the keys on the list, Right opens the picked row and Left folds it. A search finds a preset whether its row is open or not.',
            ),
          )}
        >
          <FoldMark open={unfolded} />
          <span>{rowsUnder}</span>
          {(!said || unfolded) && <span>{rowsUnder === 1 ? 'preset' : 'presets'}</span>}
        </button>
      )}
      <button
        type="button"
        // The list has the keys that pick a row: Tab has no need of its name.
        tabIndex={-1}
        onClick={(event) => acts.current.press(patch, event.detail)}
        onDoubleClick={() => loadable && acts.current.load(patch)}
        aria-pressed={isPicked}
        title={steps && steps.length > 0 ? `${steps.join(' > ')}. ${patch.description}` : patch.description}
        className="al-row__text"
        data-testid={`${noun}-pick`}
        data-row-name=""
        {...infoProps(
          rowTitle,
          infoText(
            `${
              isPicked
                ? `Picked: the foot of the list says what this ${one} is.`
                : `A click picks this ${one}${previewMode && enabled ? ' and plays it' : ''}: the foot of the list says what it is.`
            }${loadable ? ` A double-click loads it, as ${loadLabel} does.` : ''}`,
            [
              where &&
                `Loaded on ${where} now, until what it put there is changed.`,
              steps && steps.length > 0 && `It runs through ${steps.join(', then ')}.`,
              loading ? 'It is loading now.' : (aside || steps || rowsUnder > 0) && detailInfo,
              draggable && dragInfo,
            ]
              .filter(Boolean)
              .join(' '),
          ),
        )}
      >
        {plate && !nested && <PlateMark {...plate} className="al-row__glyph" />}
        {board && <PlateStack deviceIds={board} className="al-row__glyph" />}
        <span className="al-row__line">
          <span className="al-row__name al-list__name">
            <Matched text={patch.name} query={filter} />
          </span>
          {where && (
            <span className="al-row__where" data-testid={`${noun}-where`}>
              on {where}
            </span>
          )}
          {loading ? (
            <span className="al-list__aside al-row__detail">…</span>
          ) : steps && steps.length > 0 ? (
            <MadeOf steps={steps} query={filter} testId={`${noun}-row-steps`} />
          ) : (
            aside && <span className="al-list__aside al-row__detail" data-said={said || undefined}>{aside}</span>
          )}
        </span>
      </button>
      <span className="al-row__cells">
        {deletable && (
          <button
            type="button"
            tabIndex={reach}
            onClick={() => acts.current.pressDelete(patch)}
            aria-label={armed ? `Delete ${patch.name}: press again` : `Delete ${patch.name}`}
            title={`Delete this ${deleteNoun}`}
            className={`al-cell al-row__takes-away ${armed ? 'al-cell--armed' : ''}`}
            data-testid={`${noun}-delete`}
            {...infoProps(
              `Delete ${deleteNoun}`,
              infoText(
                deleteInfo ?? `Deletes this made ${one} from the list for good. Whatever it was loaded onto keeps its devices.`,
                TWO_PRESSES_INFO,
              ),
            )}
          >
            <CrossMark />
          </button>
        )}
        <StarCell
          tabIndex={reach}
          on={starred}
          onToggle={() => acts.current.toggleStar(patch)}
          name={patch.name}
          testId={`${noun}-star`}
        />
      </span>
      {playing && <ProgressLine durationSec={previewSec} />}
    </li>
  )
}

/** A row of the list. Thousands may be drawn, so one is drawn again only when what it shows has changed. */
const Row = memo(ListRow) as typeof ListRow

/**
 * A list of patches under a search. The chips say which of them show: the
 * ones that suit where things stand now, all, the ones loaded lately or the
 * starred; the kind chips count each group and narrow to one. At rest the
 * rows sit by category, each group under a header that folds; while a search
 * is typed they are one flat list, best match first. The cell that leads a
 * row sounds it first, beside the session, without loading anything; a click
 * on the row picks it (and, with Play on click on, sounds it), and the footer says
 * what it is and holds the one action that loads it. A double-click loads
 * outright, and the cell that ends a row stars it.
 */
export default function PatchBrowser<T extends Patch>({
  noun,
  things,
  groupInfo,
  onDragRow,
  dragInfo,
  deleteInfo,
  deleteNoun = noun,
  rows,
  categories,
  pickKey,
  context,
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
  auditionInfo,
  loadInfo,
  holdInfo,
  detailInfo,
  error,
  made = NOTHING_MADE,
  onDelete,
  reveal = null,
  previewMode = false,
  children,
  pack,
  onePack = false,
  packLead,
  head,
  addName = `Make a new ${noun}`,
  addShows = `Shows the ways to make a new ${noun}.`,
  madeInfo,
  footerActions,
  note,
  loadWord = 'loads',
}: PatchBrowserProps<T>) {
  const soundOff = useSoundOffInfo()
  const plural = things ?? `${noun}s`
  // "a chain", "an effect".
  const aNoun = `${/^[aeiou]/.test(noun) ? 'an' : 'a'} ${noun}`
  // What a row is called in the info view: "Preset", "Chain".
  const rowTitle = `${noun.charAt(0).toUpperCase()}${noun.slice(1)}`
  const [filter, setFilter] = useState('')
  const [pickedId, setPickedId] = useState<string | null>(null)
  // The chip clicked last. Until one is, a context that only puts its own first
  // is on, and one that would hide the rest waits to be asked for: All is on.
  const [chosen, setChosen] = useState<ListScope | null>(null)
  const [kind, setKind] = useState<string | null>(null)
  // The rows that make a new one show: the plus was pressed, or one of them has something to say.
  const [adding, setAdding] = useState(false)
  const { folded, toggle } = useFolds()
  // The rows whose own rows show under them, by patch id: none to begin with.
  const { folded: unfolded, toggle: toggleUnder } = useFolds()
  // How many rows are drawn, for the list as it stood when more were asked for: another search, chip, kind or set of rows starts from the first lot again.
  const [more, setMore] = useState<{ rows: readonly PatchRow<T>[]; filter: string; scope: ListScope; kind: string | null; count: number } | null>(null)
  const rest = useRef<HTMLButtonElement>(null)
  const { starred, recent, prefs } = usePickPrefs()
  // With a finger, the × of a made row asks twice.
  const twoPresses = useTwoPresses()
  const list = useRef<HTMLDivElement>(null)
  const groups = useMemo((): PatchGroup<T>[] => {
    const factory = groupPatches(rows, categories)
    return made.length > 0
      ? [{ id: 'made', label: 'Made', rows: [...made], made: true }, ...factory]
      : factory
  }, [rows, categories, made])
  const contextApplies = useMemo(
    () => context !== undefined && groups.some((group) => group.rows.some(context.has)),
    [groups, context],
  )
  const scope = scopeInUse(chosen, context?.lead ? 'context' : 'all', contextApplies)
  const lead = scope === 'context' ? context?.lead : undefined
  // The groups in the order they show: the bank's, or with the context's own first.
  const ordered = useMemo(() => {
    if (!lead) return groups
    // What was made stays first, as it is everywhere.
    const place = (group: PatchGroup<T>) => {
      if (group.made) return -1
      const at = lead.indexOf(group.id)
      return at < 0 ? lead.length : at
    }
    return [...groups].sort((a, b) => place(a) - place(b))
  }, [groups, lead])
  const entries = useMemo(
    (): Entry<T>[] =>
      ordered.flatMap((group) =>
        group.rows.map((row) => ({ ...patchSearchable(row, group.label), row, group })),
      ),
    [ordered],
  )
  const searching = queryWords(filter).length > 0
  const found = useMemo(() => searchRows(entries, filter), [entries, filter])
  const { counts, rows: scoped } = useMemo(
    () =>
      scopeRows({
        found,
        scope,
        keyOf: (entry) => pickKey(entry.row.patch.id),
        starred,
        recent,
        inContext: (entry) => context?.has(entry.row) ?? false,
        lead: context?.lead !== undefined,
        searching,
      }),
    [found, scope, pickKey, starred, recent, context, searching],
  )
  // A kind whose group is gone (the last made row deleted) narrows nothing.
  const narrowed = kind !== null && groups.some((group) => groupKey(group) === kind) ? kind : null
  const shown = narrowed ? scoped.filter((entry) => groupKey(entry.group) === narrowed) : scoped
  // What the context chip leaves out of what was found: the last row offers it.
  const hidden =
    context && scope === 'context' && !context.lead
      ? found.filter(
          (entry) => !context.has(entry.row) && (!narrowed || groupKey(entry.group) === narrowed),
        ).length
      : 0
  // A search is one list, best match first, and so is Recent, newest first.
  const flat = searching || scope === 'recent'
  // At rest a row that stands under another waits for that one to be unfolded. Starred lists every starred row, wherever it stands.
  const nesting = !flat && scope !== 'starred'
  // A kind counts what stands in it by itself: its effects, each of which says how many presets it holds.
  const countIn = (entries: readonly Entry<T>[]) =>
    nesting ? entries.filter((entry) => entry.row.under === undefined).length : entries.length
  // How many rows stand under each row, among what the chips and the kind leave.
  const under = useMemo(() => {
    const counts = new Map<string, number>()
    for (const { row } of shown) {
      if (row.under !== undefined) counts.set(row.under, (counts.get(row.under) ?? 0) + 1)
    }
    return counts
  }, [shown])
  // The list is one whose rows hold rows of their own, whatever of them shows now.
  const nests = useMemo(() => groups.some((group) => group.rows.some((row) => row.under !== undefined)), [groups])
  const total = rows.length + made.length
  const picked = useMemo(() => {
    for (const group of groups) {
      const row = group.rows.find((entry) => entry.patch.id === pickedId)
      if (row) return { ...row, group }
    }
    return null
  }, [groups, pickedId])

  // What was just made is picked as if it had been clicked: it is at the head of the list, under Made.
  useEffect(() => {
    if (reveal !== null) setPickedId(reveal)
  }, [reveal])

  // What the list shows changed under it: it starts from its top again.
  useEffect(() => {
    if (list.current) list.current.scrollTop = 0
  }, [filter, scope, narrowed, rows])

  // With Preview on, picking a row sounds it too, through the play cell's own path.
  function pick(patch: T) {
    setPickedId(patch.id)
    if (previewMode && enabled) onPreview(patch)
  }
  // What is loaded goes to the head of Recent.
  function load(patch: T) {
    prefs.noteRecent(pickKey(patch.id))
    onLoad(patch)
  }
  const loadable = enabled && canLoad && loadingId === null
  // The second press of a double press loads the row the first was on, wherever it lands by then.
  const doublePress = useDoublePress<T>(
    (patch) => patch.id,
    (patch) => {
      if (loadable) load(patch)
    },
  )
  const sounding = (id: string) => previewingId === id || renderingId === id
  /** What a play cell or Audition does now, for the info view; `idle` is what it says while nothing of the row sounds. */
  const auditionText = (id: string, idle: string, own?: string) =>
    !enabled
      ? soundOff
      : renderingId === id
        ? 'Calls the preview off while it is still being rendered.'
        : previewingId === id
          ? 'Stops the preview. Nothing else changes.'
          : infoText(idle, own ?? auditionInfo)
  const drawn =
    more && more.rows === rows && more.filter === filter && more.scope === scope && more.kind === narrowed
      ? more.count
      : searching
        ? ROWS_FOUND_AT_FIRST
        : ROWS_AT_A_TIME
  // The groups as they are drawn: each with all it holds, for its count, and the rows of it that are in the page.
  let room = drawn
  // What the groups above hold back. A group's header shows as soon as nothing before it waits, folded or open, so unfolding one never takes its header away; one still out of reach keeps all it holds waiting.
  let held = 0
  const sections = flat
    ? []
    : ordered.map((group) => {
        const inside = shown.filter((entry) => entry.group === group)
        // What of it stands in the list: a row under a folded row does not.
        const standing = nesting
          ? inside.filter((entry) => entry.row.under === undefined || unfolded.has(entry.row.under))
          : inside
        const open = !folded.has(groupKey(group))
        const reached = held === 0
        const entries = open ? standing.slice(0, room) : []
        room -= entries.length
        if (open || !reached) held += standing.length - entries.length
        return { group, inside, standing, open, reached, entries }
      })
  // Among the heads that are in the page: a group with nothing left in it has none, and one far down not yet.
  const headInReach = groupInReach(sections.filter(({ inside, reached }) => reached && inside.length > 0), ({ group }) => group === picked?.group)
  // The rows as they stand on screen, for the arrow keys: a folded group's are passed over, and so is what is not drawn yet.
  const walkable = flat ? shown.slice(0, drawn) : sections.flatMap((section) => section.entries)
  const waiting = flat ? shown.length - walkable.length : held
  const drawMore = (by: number) => setMore({ rows, filter, scope, kind: narrowed, count: drawn + by })
  const drawMoreRef = useRef(drawMore)
  drawMoreRef.current = drawMore
  // The end of what is drawn nearing the view draws a few more rows, a frame's worth at a time and well ahead, so scrolling never meets it or waits on it.
  useEffect(() => {
    const row = rest.current
    if (!row || typeof IntersectionObserver === 'undefined') return
    const observer = new IntersectionObserver(
      (seen) => {
        const near = seen.find((entry) => entry.isIntersecting)
        if (!near) return
        // The end is in the view itself: a fling or the scrollbar outran the steps, so a whole lot is drawn at once.
        const reached = near.rootBounds !== null && near.boundingClientRect.top < near.rootBounds.bottom - DRAW_AHEAD_PX
        drawMoreRef.current(reached ? ROWS_AT_A_TIME : ROWS_A_STEP)
      },
      { root: list.current, rootMargin: `${DRAW_AHEAD_PX}px 0px` },
    )
    observer.observe(row)
    return () => observer.disconnect()
  }, [waiting > 0, drawn])
  const listKeys = useListKeys({
    container: list,
    rows: walkable,
    keyOf: (entry: Entry<T>) => entry.row.patch.id,
    current: pickedId,
    onMove: (entry) => pick(entry.row.patch),
    // End is the last row there is, drawn yet or not: what waits is drawn first, so the row is there to be shown.
    onEnd: () => {
      if (waiting > 0) drawMore(shown.length)
      const all = flat ? shown : sections.flatMap((section) => (section.open ? section.standing : []))
      return all[all.length - 1]
    },
    // The walk never waits on the view to draw what comes next: near the last drawn row a whole lot more is drawn.
    onNearEnd: () => {
      if (waiting > 0) drawMore(ROWS_AT_A_TIME)
    },
    onToggle: (entry) => {
      if (!enabled) return
      // Whatever sounds is stopped, the picked row or one started from its play cell; in silence the picked row plays.
      if (previewingId !== null || renderingId !== null) return onStopPreview()
      if (!entry) return
      setPickedId(entry.row.patch.id)
      onPreview(entry.row.patch)
    },
    // A play cell's own row, else the picked one, on show or not: its group may be folded, and the footer still has it.
    onEnter: (entry, own) => {
      const patch = own && entry ? entry.row.patch : picked?.patch
      if (!loadable || !patch) return
      setPickedId(patch.id)
      load(patch)
    },
    // Right opens the picked row's own rows; Left folds them, and from one of them goes back to the row they stand under.
    // A list none of whose rows holds rows has no use for the two keys: there they nudge a stroke, as anywhere.
    onSide: !nests ? undefined : (entry, side) => {
      if (!nesting || !entry) return false
      const { patch, under: parent } = entry.row
      const open = unfolded.has(patch.id)
      if (side === 'right') {
        if (open || !under.has(patch.id)) return false
        toggleUnder(patch.id)
        return true
      }
      if (open && under.has(patch.id)) {
        toggleUnder(patch.id)
        return true
      }
      if (parent === undefined) return false
      setPickedId(parent)
      return true
    },
  })
  // From the search field into the list: the keys are the list's, on the picked row where the search left it in, else on the best match.
  function intoList() {
    listKeys.into()
    if (walkable.length > 0 && !walkable.some((entry) => entry.row.patch.id === pickedId)) pick(walkable[0].row.patch)
  }

  const chips: ScopeChip[] = [
    { id: 'all', label: 'All', count: counts.all, title: `Every one of the ${plural}`, empty: false },
    ...(context
      ? [{ id: 'context' as const, label: context.label, short: context.short, count: counts.context, title: context.title, empty: !contextApplies, sign: context.sign, leads: context.lead !== undefined }]
      : []),
    { id: 'recent', label: 'Recent', count: counts.recent, title: `The ${plural} loaded lately, newest first` },
    { id: 'starred', label: 'Starred', count: counts.starred, title: `The ${plural} you gave a star` },
  ]

  // What the rows call, kept in one place that outlives every draw of the list.
  const acts = useRef<RowActs<T>>(null as never)
  acts.current = {
    // What is heard is what is picked: Return then loads it, and the footer says what it is.
    preview: (patch) => {
      setPickedId(patch.id)
      onPreview(patch)
    },
    stopPreview: onStopPreview,
    press: (patch, count) => {
      doublePress.began(patch, count)
      pick(patch)
    },
    load,
    toggleStar: (patch) => prefs.toggleStar(pickKey(patch.id)),
    pressDelete: (patch) => {
      if (onDelete) twoPresses.press(pickKey(patch.id), () => onDelete(patch))
    },
    toggleFold: (patch) => toggleUnder(patch.id),
    drag: (patch, dataTransfer) => {
      onDragRow?.(patch, dataTransfer)
      // What is carried is what is picked: the footer says what it is while it is on its way. Picked once
      // the carry is under way, not as it begins: with nothing picked yet the foot opens over the last rows
      // in sight, and a browser calls off a carry whose row is no longer under the pointer as it starts.
      setTimeout(() => setPickedId(patch.id), 0)
    },
  }

  const renderRow = ({ row, group }: Entry<T>, said: boolean) => {
    const id = row.patch.id
    const key = pickKey(id)
    const playing = previewingId === id
    return (
      <Row
        key={id}
        row={row}
        noun={noun}
        rowTitle={rowTitle}
        where={loadedOn.get(id)}
        loading={loadingId === id}
        playing={playing}
        rendering={renderingId === id}
        picked={pickedId === id}
        starred={starred.has(key)}
        armed={twoPresses.armed === key}
        deletable={Boolean((group.made || row.own) && !row.fixed && onDelete)}
        enabled={enabled}
        loadable={loadable}
        loadLabel={loadLabel}
        previewMode={previewMode}
        filter={filter}
        previewSec={playing ? previewSec : undefined}
        auditionInfo={auditionInfo}
        detailInfo={detailInfo}
        rowsUnder={nesting ? (under.get(id) ?? 0) : 0}
        unfolded={unfolded.has(id)}
        nested={nesting && row.under !== undefined}
        said={said}
        draggable={onDragRow !== undefined}
        dragInfo={dragInfo}
        deleteInfo={deleteInfo}
        deleteNoun={deleteNoun}
        acts={acts}
      />
    )
  }
  // How far a row is into a run of rows that say the same at their end. The rows under an effect that is open are not of the run it stands in.
  const renderRows = (drawnRows: readonly Entry<T>[]) => {
    let says: string | undefined
    let run = 0
    return drawnRows.map((entry) => {
      const { row } = entry
      if (nesting && row.under !== undefined) return renderRow(entry, false)
      const end = nesting && under.has(row.patch.id) ? 'presets' : row.detail
      run = end !== undefined && end === says ? run + 1 : 0
      says = end
      return renderRow(entry, run % SAID_AGAIN !== 0)
    })
  }

  return (
    <>
      {/* The head reads as the Samples list's does: the search, where a pick goes, then what the list holds and which of it shows. */}
      <div className="al-head shrink-0" data-testid={`${noun}-head`}>
        <SearchRow
          value={filter}
          onChange={setFilter}
          placeholder={`Search ${total === 0 || things ? plural : countOf(total, noun)}`}
          shown={shown.length}
          total={total}
          label={`Search ${plural}`}
          testId="patch-filter"
          countTestId="patch-count"
          info={`Finds the ${plural} that have every word you type in their name, their kind or what they are made of. The best match comes first, in one list.`}
          onInto={intoList}
        >
          {head && <AddCell name={addName} open={adding} onToggle={() => setAdding(!adding)} testId={`${noun}-unfold`} shows={addShows} />}
        </SearchRow>
        {head && (
          <div className="al-make" data-folds={adding ? 'open' : 'shut'} data-testid={`${noun}-adds`}>
            <ShowAddProvider value={() => setAdding(true)}>{head}</ShowAddProvider>
          </div>
        )}
        {children}
        <div className="al-head__narrow">
          {pack}
          <ScopeChips chips={chips} value={scope} onChange={setChosen} label={`Which ${plural} show`} testId={`${noun}-scope`} words={!pack || onePack} />
        </div>
          {groups.length > 1 && (
            <KindChips
              kinds={groups.map((group) => ({
                key: groupKey(group),
                label: group.label,
                count: countIn(scoped.filter((entry) => entry.group === group)),
              }))}
              value={narrowed}
              onChange={setKind}
              label={`Kinds of ${plural}`}
              testId={`${noun}-jump`}
              chipTestId={(key) => `${noun}-jump-${key}`}
            />
          )}
      </div>
      <div
        ref={list}
        {...listKeys.props}
        onClickCapture={(event) => {
          listKeys.props.onClickCapture()
          doublePress.props.onClickCapture(event)
        }}
        onDoubleClickCapture={doublePress.props.onDoubleClickCapture}
        aria-label={`The ${plural}: up and down pick, Space or Shift+Return plays and stops, Return loads`}
        className="al-list"
        data-testid={`${noun}-list`}
        data-warm-list=""
        {...infoProps(
          `${rowTitle}s`,
          infoText(
            `The ${plural} the search, the scopes and the kinds leave. A click on a row picks it and opens it at the foot of the list; a double-click loads it outright. The list then has the keys: up and down pick a row, Space or Shift+Return plays and stops it.`,
            `${keysLine('Enter')} It loads the picked ${noun}: the row you clicked or are hearing.`,
          ),
        )}
      >
        {packLead && !searching && <PackLead {...packLead} testId={`${noun}-pack-note`} />}
        {shown.length === 0 ? (
          total === 0 ? (
            <EmptyList says={`No ${plural} here yet.`} title="Empty list" info={`There are no ${plural} in this build, and none has been made here yet.`} />
          ) : (
            <NothingFound
              plural={plural}
              typed={searching ? filter.trim() : ''}
              narrowed={narrowed !== null || (scope !== 'all' && !lead)}
              offered={hidden > 0}
              scope={scope}
              lately="loaded"
              onAll={() => {
                setChosen('all')
                setKind(null)
              }}
              onClear={() => setFilter('')}
            />
          )
        ) : flat ? (
          <ul role="list" data-testid={`${noun}-found`}>
            {renderRows(walkable)}
          </ul>
        ) : (
          sections.map(({ group, inside, open, reached, entries }) => {
            // A group the drawn rows have not reached yet waits with them.
            if (inside.length === 0 || !reached) return null
            const key = groupKey(group)
            return (
              <section
                key={key}
                aria-label={group.label}
                data-group={key}
                data-testid={group.made ? `${noun}-made` : undefined}
              >
                <GroupHeader
                  label={group.label}
                  count={countIn(inside)}
                  open={open}
                  tabIndex={rowReach(group === headInReach?.group)}
                  onToggle={() => toggle(key)}
                  testId={`${noun}-group`}
                  info={
                    group.made
                      ? (madeInfo ?? `The ${plural} made in the app: written by the agent, or saved from a channel as it was set.${onDelete ? ' Their rows can be deleted.' : ''}`)
                      : (groupInfo ?? `One category of the factory ${plural}.`)
                  }
                />
                {open && <ul role="list">{renderRows(entries)}</ul>}
              </section>
            )
          })
        )}
        {waiting > 0 && (
          <button
            ref={rest}
            type="button"
            // As the samples' own (`RestRow`): the arrows and End draw what waits.
            tabIndex={-1}
            onClick={() => drawMore(ROWS_AT_A_TIME)}
            title="Draws the next rows; scrolling toward here does the same"
            className="al-row-more"
            data-testid={`${noun}-rest`}
            {...infoProps(
              'More rows',
              `The list draws its first rows at once and the rest as you scroll toward them; ${waiting} are still waiting below. A press draws the next ${ROWS_AT_A_TIME} at once. The search and the counts always go by every one of the ${plural}.`,
            )}
          >
            <span className="min-w-0 truncate">{waiting} more below</span>
            <span className="al-row-more__does">show more</span>
          </button>
        )}
        {hidden > 0 && (
          <MoreRow
            count={hidden}
            where={context?.rest ?? 'elsewhere'}
            onShowAll={() => setChosen('all')}
            testId={`${noun}-more`}
          />
        )}
      </div>
      {/* Under the list, not above it: the line comes and goes with a press, and no row moves from under the pointer for it. */}
      {error && (
        <p
          className="al-list__line al-list__line--alarm"
          data-testid="patch-error"
          {...doublePress.props}
          {...infoProps('Error', `What went wrong with the last load or preview of ${aNoun}. It clears on the next one.`)}
        >
          {error}
        </p>
      )}
      {note}
      {!picked && shown.length > 0 && (
        <FootHint testId={`${noun}-footer-hint`} press={doublePress.props}>
          {`A click ${previewMode && enabled ? 'plays' : 'picks'} it${enabled && canLoad ? `, a double-click ${loadWord} it` : ''}.`}
        </FootHint>
      )}
      {picked && (
        <ListFooter
          testId={`${noun}-footer`}
          press={doublePress.props}
          infoTitle={`Picked ${picked.what ?? noun}`}
          info={`What you picked in the list: its name, what kind of thing it is and a line on how it sounds, with Audition and ${loadLabel} for it.`}
        >
            <FooterTitle name={picked.patch.name} meta={picked.meta} />
            {picked.source && (
              <p
                className="al-list-foot__line"
                data-testid={`${noun}-source`}
                {...infoProps('Pack', `The pack this ${noun} belongs to. The pack field above the list narrows the list to one pack and says what the pack is.`)}
              >
                Pack: {picked.source}
              </p>
            )}
            {picked.steps && picked.steps.length > 0 && (
              <div
                className="al-steps"
                data-testid={`${noun}-steps`}
                {...infoProps(
                  'Effects in order',
                  `What the ${noun} is made of: its effects, left to right in the order the signal runs through them, as the bottom bar draws them once it is loaded.`,
                )}
              >
                <Steps steps={picked.steps} />
              </div>
            )}
            {picked.patch.description && <FooterNote>{picked.patch.description}</FooterNote>}
            {footerActions?.(picked)}
            <div className="al-list-foot__does">
              <button
                type="button"
                disabled={!enabled}
                onClick={() => {
                  if (sounding(picked.patch.id)) onStopPreview()
                  else onPreview(picked.patch)
                  // The keys go back to the list: Return loads what is being heard, and does not press this again.
                  listKeys.focus()
                }}
                title="Hear it first: plays beside what you have, changes nothing"
                className="al-cell al-list-foot__hear"
                data-testid={`${noun}-audition`}
                {...infoProps(
                  sounding(picked.patch.id) ? 'Stop' : 'Audition',
                  auditionText(
                    picked.patch.id,
                    `Plays the picked ${picked.what ?? noun} before you load it, as the play cell on its row does.${loadable ? ' Return then loads it.' : ''}`,
                    picked.auditionInfo,
                  ),
                )}
              >
                {sounding(picked.patch.id) ? 'Stop' : 'Audition'}
              </button>
              <button
                type="button"
                disabled={!loadable}
                onClick={() => load(picked.patch)}
                title={loadHint}
                className="al-cell al-cell--on"
                data-testid={`${noun}-load`}
                {...infoProps(
                  loadLabel,
                  loadingId === picked.patch.id
                    ? `Loading this ${noun} now.`
                    : !enabled
                      ? soundOff
                      : !canLoad
                        ? (holdInfo ?? `Held for now: the picked ${noun} has nowhere to load.`)
                        : loadingId !== null
                          ? `Held while another ${noun} loads.`
                          : (picked.loadInfo ?? loadInfo ?? `${loadHint}.`),
                )}
              >
                <span className="truncate">{loadingId === picked.patch.id ? 'Loading…' : loadLabel}</span>
              </button>
            </div>
        </ListFooter>
      )}
    </>
  )
}
