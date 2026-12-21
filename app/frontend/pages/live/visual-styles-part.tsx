// The Styles part of the Visuals tab: every style in its group and the bends, as tiles with their stills or as rows,
// narrowed by a search and by a group; and at the foot the one that is picked, with what it can be drawn in and Add.

import { useEffect, useMemo, useRef, useState, type DragEvent, type KeyboardEvent } from 'react'

import { Dropdown, infoProps, infoText } from '@kieranklaassen/live-mix/react'
import {
  lookWords,
  VISUAL_BENDS,
  VISUAL_GROUPS,
  VISUAL_STYLES,
  type VisualLook,
  type VisualPresetWords,
} from '@kieranklaassen/live-mix/visuals'

import { CrossMark, FooterNote, GroupHeader, groupInReach, ListFooter, Matched, MoreRow, rowReach, SearchRow, StarCell, useDoublePress, useListKeys, type RowReach } from './browser-list'
import { keysLine } from './info-keys'
import { queryWords, searchRows, type Searchable } from './pick-search'
import { usePickPrefs } from './use-pick-prefs'
import { TWO_PRESSES_INFO, useTwoPresses, type TwoPresses } from './use-two-presses'
import type { VisualLooks } from './use-visual-looks'
import { setVisualDragData, type VisualDragPayload } from './visual-drag'
import { keysButSpace, rowPressed } from './visual-list-keys'
import { LookCells, RandomGlyph } from './visual-look-cells'
import { sameWorld, visualKey, visualLookKey, visualPresetKey, wornName, type MadeVisualLook, type WornLook } from './visual-looks'
import { choiceBeside, choiceOf, choicesOf, drawnChoice, PresetStrip, type LookChoice } from './visual-preset-strip'
import { usePresetWords, useStylePresets, withWorn } from './visual-presets'
import VisualStill from './visual-still'
import { VISUALS_FULL_NOTE, type VisualsControl } from './visuals-control'

/** A style or a bend as the Styles list has it, or a preset or a saved look of a style. */
interface KindRow extends Searchable {
  /** The row's own key: the kind, or the style and the preset. */
  id: string
  /** The style or the bend it adds. */
  kind: string
  /** The preset it adds it in; null for the style as it draws itself. */
  preset: string | null
  /** The variation a preset is of. */
  presetVariation?: 0 | 1
  /** The saved look it adds it in. */
  look?: MadeVisualLook
  /** The group it is listed under, by what the list calls it. */
  groupName: string
  /** The key of that group. */
  group: string
  /** What the picture is, or what a bend does to it. */
  what: string
  /** What in the music a style follows; a bend follows nothing of its own. */
  follows: string | null
  /** What a style's two variations are called; a bend has none. */
  variations: readonly [string, string] | null
}

interface KindGroup {
  key: string
  name: string
  /** What the group holds, for the info view. */
  info: string
  rows: readonly KindRow[]
}

/** The groups of the Styles list: the styles' own in their order, then the bends. */
const KIND_GROUPS: readonly KindGroup[] = [
  ...VISUAL_GROUPS.map(({ id, name }) => ({
    key: id,
    name,
    info: 'One group of styles. Each paints a picture of its own from the piece and follows the music in its own way.',
    rows: VISUAL_STYLES.filter((style) => style.group === id).map((style) => ({
      id: style.id,
      kind: style.id,
      preset: null,
      name: style.name,
      more: [...style.variations, name, style.what, style.follows],
      groupName: name,
      group: id,
      what: style.what,
      follows: style.follows,
      variations: style.variations,
    })),
  })),
  {
    key: 'bends',
    name: 'Bends',
    info: 'The bends paint nothing themselves: each works on what the visuals before it drew.',
    rows: VISUAL_BENDS.map((bend) => ({
      id: bend.id,
      kind: bend.id,
      preset: null,
      name: bend.name,
      more: ['Bends', bend.what],
      groupName: 'Bends',
      group: 'bends',
      what: bend.what,
      follows: null,
      variations: null,
    })),
  },
]

const KIND_ROWS: readonly KindRow[] = KIND_GROUPS.flatMap((group) => group.rows)

const kindRowsById = new Map(KIND_ROWS.map((row) => [row.id, row]))

/** A preset's row, by its style and its id: the key of a search's row. */
const presetKey = (kind: string, preset: string): string => `${kind}/${preset}`

/** A preset as a search lists it: under its style, so a style answers before its presets where both do. */
function presetRow({ style, id, name, what, variation }: VisualPresetWords): KindRow | null {
  const of = kindRowsById.get(style)
  if (!of) return null
  return {
    ...of,
    id: presetKey(style, id),
    preset: id,
    presetVariation: variation,
    name,
    more: [of.name, what],
    groupName: of.name,
    what,
    nested: true,
  }
}

/** A saved look as it is listed: under its style, as a preset is. A look of a style this version does not have is not listed. */
function lookRow(made: MadeVisualLook): KindRow | null {
  const of = kindRowsById.get(made.kind)
  if (!of?.variations) return null
  const what = lookWords(made.look.world)
  return { ...of, id: visualLookKey(made.id), look: made, name: made.name, more: [of.name, 'Yours', what], groupName: of.name, what, nested: true }
}

/** The key of a row's star. */
const starOf = (row: KindRow): string =>
  row.look ? visualLookKey(row.look.id) : row.preset !== null ? visualPresetKey(row.kind, row.preset) : visualKey(row.kind)

/** The most rows a search shows: a letter or two finds hundreds, and each row is drawn. */
const FOUND_SHOWN = 200

const rowElement = (list: HTMLElement | null, key: string) =>
  [...(list?.querySelectorAll<HTMLElement>('[data-row-key]') ?? [])].find((element) => element.dataset.rowKey === key)

/** The tile above or below the picked one, as they stand on screen; where they were not laid out, the one before or after it. */
function tileBeside(list: HTMLElement | null, rows: readonly KindRow[], current: string | null, by: 1 | -1): KindRow | undefined {
  const at = rows.findIndex((row) => row.id === current)
  if (at < 0) return rows[by === 1 ? 0 : rows.length - 1]
  const from = rowElement(list, rows[at].id)?.getBoundingClientRect()
  if (!from || from.width === 0) return rows[at + by]
  let best: KindRow | undefined
  let line = Infinity
  let nearest = Infinity
  for (let next = at + by; next >= 0 && next < rows.length; next += by) {
    const place = rowElement(list, rows[next].id)?.getBoundingClientRect()
    if (!place) continue
    const down = (place.top - from.top) * by
    if (down < from.height / 2) continue
    // Only the first line of tiles that is wholly past the picked one is looked at.
    if (line === Infinity) line = down
    if (down > line + from.height / 2) break
    const across = Math.abs(place.left - from.left)
    if (across < nearest) {
      best = rows[next]
      nearest = across
    }
  }
  return best
}

/** What a row is called with a preset or a variation: "b" after a style's second, as a visual of it is named. */
function kindLabel(row: KindRow, variation: 0 | 1, preset: string | null, look: VisualLook | null = null): string {
  const worn = wornName({ preset, look })
  if (worn !== null) return `${kindRowsById.get(row.kind)?.name ?? row.kind}: ${worn}`
  return row.variations && variation === 1 ? `${row.name} b` : row.name
}

interface StylesPartProps {
  control: VisualsControl
  looks: VisualLooks
  filter: string
  onFilterChange: (filter: string) => void
  /** The one group that is listed; null for all of them. Kept by the tab, as the search is. */
  group: string | null
  onGroup: (group: string | null) => void
  /** Which groups are folded: kept by the tab, so a look at the piece and back leaves them as they were. */
  folded: ReadonlySet<string>
  onFold: (key: string) => void
  /** A row was added to the piece: the tab turns to it. */
  onAdded: () => void
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** Every style and bend there is: a search, the list in its groups, and the picked row at the foot with Add. */
export default function StylesPart({ control, looks, filter, onFilterChange, group: only, onGroup, folded, onFold, onAdded, onDragChange }: StylesPartProps) {
  // The row that is picked is the one the picture shows alone. A tab that comes back while something is still
  // tried (the page put it away and brought it back) starts on that row.
  const [currentKind, setCurrentKind] = useState<string | null>(() => (control.tried && kindRowsById.has(control.tried.kind) ? control.tried.kind : null))
  const [variation, setVariation] = useState<0 | 1>(() => control.tried?.variation ?? 0)
  // The preset the picked style is tried, carried and added in; null as it draws itself.
  const [preset, setPreset] = useState<string | null>(() => control.tried?.preset ?? null)
  // The look it is tried, carried and added in, where it is no preset's.
  const [worn, setWorn] = useState<VisualLook | null>(() => control.tried?.look ?? null)
  // The row it was picked on: a style may be listed in its group, under Starred, and by its looks under Yours.
  const [rowId, setRowId] = useState<string | null>(null)
  // Add was pressed on a piece that holds all it can.
  const [refused, setRefused] = useState(false)
  const adding = useRef(false)
  const list = useRef<HTMLDivElement>(null)
  const { tiles } = control
  const current = currentKind === null ? null : (kindRowsById.get(currentKind) ?? null)
  const presets = useStylePresets(current?.variations ? current.kind : null)
  const presetNow = presets?.find((entry) => entry.id === preset) ?? null
  const { starred, prefs } = usePickPrefs()
  const twoPresses = useTwoPresses()
  // A style as it draws itself leads what it can be drawn in, once for each of its two variations.
  const drawn = current?.variations ? current.variations.map((name, index) => drawnChoice(index === 1 ? 1 : 0, name, `${current.name} as it draws itself.`)) : []
  const choices = current?.variations ? choicesOf(current.kind, drawn, presets ?? [], looks, starred) : []
  const wornNow: WornLook | null = current?.variations ? { kind: current.kind, variation, preset, look: worn } : null
  const searching = queryWords(filter).length > 0
  // The presets are looked through once something is typed, and the starred ones are listed: their names come then.
  const starredPresets = useMemo(() => [...starred].some((key) => key.startsWith(visualPresetKey('', '').slice(0, -1))), [starred])
  const words = usePresetWords(searching || starredPresets)
  const presetRows = useMemo(() => words?.map(presetRow).filter((row): row is KindRow => row !== null) ?? [], [words])
  const lookRows = useMemo(() => looks.all.map(lookRow).filter((row): row is KindRow => row !== null), [looks.all])
  const rows = useMemo(() => (presetRows.length + lookRows.length > 0 ? [...lookRows, ...KIND_ROWS, ...presetRows] : KIND_ROWS), [lookRows, presetRows])
  const foundAll = useMemo(() => (searching ? searchRows(rows, filter) : KIND_ROWS), [rows, searching, filter])
  const inGroup = (row: KindRow) => only === null || (only === 'starred' ? starred.has(starOf(row)) : only === 'yours' ? row.look !== undefined : row.group === only)
  const found = searching ? foundAll.filter(inGroup) : foundAll
  const foundShown = found.slice(0, FOUND_SHOWN)
  // What is starred and what was saved lead the list, where there is any.
  const groups = useMemo((): readonly KindGroup[] => {
    const byStar = new Map(rows.map((row) => [starOf(row), row]))
    const stars = [...starred].flatMap((key): KindRow[] => {
      const row = byStar.get(key)
      return row ? [{ ...row, id: `starred:${row.id}` }] : []
    })
    return [
      ...(stars.length > 0
        ? [{ key: 'starred', name: 'Starred', info: 'The styles, presets and looks you starred, in the order you did. The star that ends a row takes it off again.', rows: stars }]
        : []),
      ...(lookRows.length > 0
        ? [{ key: 'yours', name: 'Yours', info: 'The looks you saved, each of one style. They are kept in this browser, for every piece.', rows: lookRows }]
        : []),
      ...KIND_GROUPS,
    ]
  }, [rows, lookRows, starred])
  // The group that is listed alone; one that is gone, as Yours with its last look, lists all of them again.
  const alone = only === null ? null : (groups.find((group) => group.key === only) ?? null)
  useEffect(() => {
    if (only !== null && alone === null && !searching) onGroup(null)
  }, [only, alone, searching, onGroup])
  // The rows as they stand on screen, for the arrow keys: a search is one list, and a folded group's rows are passed over.
  const walkable = searching ? foundShown : alone ? alone.rows : groups.flatMap((group) => (folded.has(group.key) ? [] : group.rows))
  /** Whether a row stands for what is picked: a preset or a look only while it is the one shown, a style whatever it is drawn in. */
  const isPicked = (row: KindRow) =>
    row.kind === currentKind &&
    (row.look ? worn !== null && sameWorld(row.look.look.world, worn.world) : row.preset === null || (worn === null && row.preset === preset))
  // The row that is lit: the one that was picked while it stands for what is shown, else where a search lists the preset or the look itself, else its style's.
  const currentId =
    (rowId !== null ? walkable.find((row) => row.id === rowId && isPicked(row))?.id : undefined) ??
    (searching ? foundShown.find((row) => (row.look || row.preset !== null) && isPicked(row))?.id : undefined) ??
    currentKind

  // What the list shows changed under it: it starts from its top again.
  useEffect(() => {
    if (list.current) list.current.scrollTop = 0
  }, [filter, only])

  /** What a row is tried, carried and added in: a preset or a saved look, what the foot has for the picked row, and the style as it draws itself for any other. */
  const lookOf = (row: KindRow): Pick<WornLook, 'variation' | 'preset' | 'look'> =>
    row.look
      ? { variation: row.look.look.variation, preset: null, look: row.look.look }
      : row.preset !== null
        ? { variation: row.presetVariation ?? 0, preset: row.preset, look: null }
        : row.variations && row.id === currentId
          ? { variation, preset, look: worn }
          : { variation: 0, preset: null, look: null }

  function look(kind: string, next: Pick<WornLook, 'variation' | 'preset' | 'look'>) {
    setCurrentKind(kind)
    setVariation(next.variation)
    setPreset(next.preset)
    setWorn(next.look)
    control.setTried({
      kind,
      variation: next.variation,
      ...(next.preset === null ? {} : { preset: next.preset }),
      ...(next.look ? { look: next.look } : {}),
    })
  }

  function pick(row: KindRow) {
    setRefused(false)
    setRowId(row.id)
    look(row.kind, lookOf(row))
  }
  const pickNow = useRef(pick)
  pickNow.current = pick

  /** Looks at the picked style in one of the things it can be drawn in. */
  function choose({ variation: as, worn: next }: LookChoice) {
    if (!current) return
    if (next === null) look(current.kind, { variation: as, preset: null, look: null })
    else if ('id' in next) look(current.kind, { variation: as, preset: next.id, look: null })
    else look(current.kind, { variation: as, preset: null, look: next })
  }
  /** Goes to what the picked style can be drawn in beside what it is. */
  function chooseBeside(by: 1 | -1): boolean {
    if (!wornNow || choices.length < 2) return false
    choose(choiceBeside(choices, choiceOf(wornNow, looks), by))
    return true
  }

  // A look takes about a second to be made: by then another row may be picked, and the look is then only among those just made.
  const picked = useRef({ kind: currentKind, look })
  picked.current = { kind: currentKind, look }
  const randomShown = (made: VisualLook, of: WornLook) => {
    if (picked.current.kind === of.kind) picked.current.look(of.kind, { variation: made.variation, preset: null, look: made })
  }

  // A style by chance, in a look by chance: shown unless another was picked while it was made.
  const [surprising, setSurprising] = useState(false)
  async function surprise() {
    if (surprising) return
    setSurprising(true)
    const was = picked.current.kind
    try {
      const style = VISUAL_STYLES[Math.floor(Math.random() * VISUAL_STYLES.length)]
      const of: WornLook = { kind: style.id, variation: Math.random() < 0.5 ? 0 : 1, preset: null, look: null }
      const made = await looks.randomize(of)
      if (made && picked.current.kind === was) {
        picked.current.look(of.kind, { variation: made.variation, preset: null, look: made })
        rowElement(list.current, of.kind)?.scrollIntoView?.({ block: 'nearest' })
      }
    } finally {
      setSurprising(false)
    }
  }

  function add(row: KindRow) {
    addAs(row.kind, lookOf(row))
  }

  function addAs(kind: string, as: Pick<WornLook, 'variation' | 'preset' | 'look'>) {
    // A second press while the preset is on its way adds nothing more.
    if (adding.current) return
    adding.current = true
    withWorn({ kind, ...as }, (made) => {
      adding.current = false
      const visual = control.add(kind, {}, as.variation, made)
      if (!visual) {
        setRefused(true)
        return
      }
      control.select(visual.id)
      control.setTried(null)
      onAdded()
    })
  }

  function drag(row: KindRow, event: DragEvent<HTMLElement>) {
    const as = lookOf(row)
    const payload: VisualDragPayload = {
      kind: row.kind,
      variation: as.variation,
      ...(as.preset === null ? {} : { preset: as.preset }),
      ...(as.look ? { look: as.look } : {}),
      name: kindLabel(row, as.variation, as.preset, as.look),
    }
    setVisualDragData(event.dataTransfer, payload)
    onDragChange?.(payload)
    // What is carried is what is picked: the picture shows it while it is on its way. Picked once the carry is
    // under way, not as it begins: the foot then opens over the last rows in sight, and a browser calls off a
    // carry whose row is no longer under the pointer as it starts.
    setTimeout(() => pickNow.current(row), 0)
  }

  // The second press of a double press adds the row the first was on, wherever it lands by then.
  const doublePress = useDoublePress<KindRow>((row) => row.id, add, rowPressed)
  const listKeys = useListKeys({
    container: list,
    rows: walkable,
    keyOf: (row: KindRow) => row.id,
    current: currentId,
    onMove: pick,
    // Nothing is heard here: Space on the list is left to the transport (`keysButSpace`).
    onToggle: () => {},
    // The picked row, on show or not: its group may be folded, and the foot still has it.
    onEnter: () => {
      const row = walkable.find((entry) => entry.id === currentId) ?? current
      if (row) add(row)
    },
    // In the rows left and right go through what the picked style can be drawn in; among the tiles they are the tiles' own (`onListKey`).
    onSide: (_row, side) => chooseBeside(side === 'right' ? 1 : -1),
  })
  // Among the tiles the arrows go where they point: to the tile beside, and to the one above or below. With Shift,
  // left and right go through what the picked style can be drawn in, in tiles as in rows.
  function onListKey(event: KeyboardEvent<HTMLElement>) {
    const side = event.key === 'ArrowLeft' ? -1 : event.key === 'ArrowRight' ? 1 : 0
    const down = event.key === 'ArrowUp' ? -1 : event.key === 'ArrowDown' ? 1 : 0
    if (event.metaKey || event.ctrlKey || event.altKey || (side === 0 && down === 0)) return false
    if (event.shiftKey ? side === 0 : !tiles) return false
    event.preventDefault()
    event.stopPropagation()
    if (event.shiftKey) {
      chooseBeside(side === 1 ? 1 : -1)
      return true
    }
    const to = side !== 0 ? walkable[walkable.findIndex((row) => row.id === currentId) + side] : tileBeside(list.current, walkable, currentId, down === 1 ? 1 : -1)
    if (!to || (side !== 0 && currentId === null)) {
      if (currentId === null && walkable.length > 0) pick(walkable[0])
      return true
    }
    pick(to)
    rowElement(list.current, to.id)?.scrollIntoView?.({ block: 'nearest' })
    return true
  }
  const keys = keysButSpace(listKeys.props.onKeyDown)
  // From the search field into the list: the keys are the list's, on the picked row where the search left it in, else on the best match.
  function intoList() {
    listKeys.into()
    if (walkable.length > 0 && !walkable.some((row) => row.id === currentId)) pick(walkable[0])
  }

  // A press may be on one that stands half under the foot, or under the one that opens with it: it is brought whole into sight.
  const pressed = useRef(false)
  useEffect(() => {
    if (!pressed.current || currentId === null) return
    pressed.current = false
    rowElement(list.current, currentId)?.scrollIntoView?.({ block: 'nearest' })
  }, [currentId])

  const renderRow = (row: KindRow) => {
    const lit = row.id === currentId
    const key = starOf(row)
    const isStarred = starred.has(key)
    // A row that is not in its own group says which style it is of, or which group.
    const apart = searching || row.look !== undefined || row.preset !== null || row.id !== row.kind
    const cells = (
      <>
        <StarCell
          tabIndex={rowReach(lit)}
          on={isStarred}
          onToggle={() => prefs.toggleStar(key)}
          name={row.name}
          testId="visual-row-star"
          info={
            isStarred
              ? `${row.name} is starred: it is listed under Starred at the top of Styles. A press takes the star off.`
              : `Stars ${row.name}, to find it again under Starred at the top of Styles. The star neither picks the row nor adds it.`
          }
        />
        {row.look && !row.id.startsWith('starred:') && <DeleteLookCell tabIndex={rowReach(lit)} look={row.look} looks={looks} twoPresses={twoPresses} />}
      </>
    )
    const press = {
      type: 'button' as const,
      // The list has the keys that pick one.
      tabIndex: -1,
      draggable: true,
      onDragStart: (event: DragEvent<HTMLElement>) => drag(row, event),
      onDragEnd: () => onDragChange?.(null),
      onClick: (event: { detail: number }) => {
        doublePress.began(row, event.detail)
        pressed.current = row.id !== currentId
        pick(row)
      },
      onDoubleClick: () => add(row),
      'aria-pressed': lit,
      title: `${row.name}: ${row.what}`,
      'data-testid': 'visual-style-row',
      'data-row-key': row.id,
      ...infoProps(
        row.name,
        `${
          lit
            ? 'Picked: the picture shows it alone, and the foot of the list says what it is.'
            : 'Picks it: the picture then shows it alone, and the foot of the list says what it is.'
        }${row.look ? ` It is a look of ${row.groupName} you saved.` : row.preset === null ? '' : ` It is a preset of ${row.groupName}.`} A double-click adds it to the piece. Drag it onto the Visuals section of the timeline to draw it for a stretch, or onto a stroke to link it.`,
      ),
    }
    const still = (
      <VisualStill
        kind={row.kind}
        variation={row.look?.look.variation ?? row.presetVariation ?? 0}
        worn={row.look?.look ?? null}
        preset={row.preset}
      />
    )
    if (tiles) {
      return (
        <li key={row.id} className="al-tile" data-picked={lit || undefined}>
          <button {...press} className="al-tile__press">
            {still}
            <span className="al-tile-name">
              {apart && <span className="al-tile-of">{row.groupName}</span>}
              <span className="al-list__name">
                <Matched text={row.name} query={filter} />
              </span>
            </span>
          </button>
          <span className="al-tile__cells">
            {cells}
          </span>
        </li>
      )
    }
    return (
      <li
        key={row.id}
        className={`al-row al-row--still ${lit ? 'al-row--chosen' : ''}`}
        data-picked={lit || undefined}
        data-cells=""
      >
        <button {...press} className="al-row__text">
          <span className="al-row__still">{still}</span>
          <span className="al-row__line">
            <span className="al-row__name al-list__name">
              <Matched text={row.name} query={filter} />
            </span>
            {apart && <span className="al-list__aside al-row__detail">{row.groupName}</span>}
          </span>
        </button>
        <span className="al-row__cells">{cells}</span>
      </li>
    )
  }
  const rowList = (of: readonly KindRow[], testId?: string) => (
    <ul role="list" className={tiles ? 'al-tiles' : undefined} data-testid={testId}>
      {of.map(renderRow)}
    </ul>
  )
  const headInReach = groupInReach(groups, (group) => group.rows.some((row) => row.id === currentId))
  const elsewhere = searching ? foundAll.length - found.length : 0
  // What moves it is said and not what it looks like: the still and the picture show that.
  const note = current ? (current.follows ?? current.what) : ''

  return (
    <>
      <div className="al-head" data-testid="visual-head">
        <SearchRow
          value={filter}
          onChange={onFilterChange}
          placeholder={`Search ${KIND_ROWS.length} visuals and their presets`}
          shown={found.length}
          total={rows.length}
          label="Search visuals"
          testId="visual-filter"
          countTestId="visual-count"
          info="Finds styles, bends, presets and the looks you saved by every word you type: in the name, the group or what the picture is or follows. Best match first; presets and looks say their style."
          onInto={intoList}
        />
        <div className="al-head__row">
          <Dropdown
            label="Group"
            value={alone || (only !== null && searching) ? (only ?? '') : ''}
            onChange={(event) => onGroup(event.target.value === '' ? null : event.target.value)}
            className="al-vgroups"
            data-testid="visual-group-pick"
            {...infoProps(
              'Group',
              alone
                ? `Lists ${alone.name} alone, and a search looks there alone too. All groups lists every style again.`
                : 'Lists one group of styles alone, or what you starred or saved. A search then looks there alone too.',
            )}
          >
            <option value="">{`All groups (${KIND_ROWS.length})`}</option>
            {groups.map((group) => (
              <option key={group.key} value={group.key}>{`${group.name} (${group.rows.length})`}</option>
            ))}
          </Dropdown>
          <button
            type="button"
            aria-pressed={tiles}
            aria-label={tiles ? 'Show as rows' : 'Show as tiles'}
            title={tiles ? 'Show as rows' : 'Show as tiles'}
            onClick={() => control.setTiles(!tiles)}
            className={`al-cell al-head__icon ${tiles ? 'al-cell--on' : ''}`}
            data-testid="visual-tiles"
            {...infoProps(
              'Tiles',
              tiles
                ? 'The styles are tiles now, each with a still of its picture. A press lists them as rows, with more of them in sight.'
                : 'The styles are rows now. A press makes each of them a tile, with a larger still of its picture.',
            )}
          >
            <svg viewBox="0 0 10 10" width="11" height="11" aria-hidden="true" fill="currentColor">
              {tiles ? <path d="M0 0h4.4v4.4H0zM5.6 0H10v4.4H5.6zM0 5.6h4.4V10H0zM5.6 5.6H10V10H5.6z" /> : <path d="M0 1h10v1.6H0zM0 4.2h10v1.6H0zM0 7.4h10V9H0z" />}
            </svg>
          </button>
          <button
            type="button"
            aria-disabled={surprising || undefined}
            aria-busy={surprising || undefined}
            aria-label="Pick a style by chance"
            onClick={() => void surprise()}
            title="A style by chance, in a look by chance"
            className={`al-cell al-head__icon ${surprising ? 'al-cell--on' : ''}`}
            data-testid="visual-surprise"
            {...infoProps(
              'By chance',
              'Picks one of the styles by chance and shows it in a look made by chance, to add, save or star. It takes about a second. Randomize, at the foot, makes a new look of the style that is picked.',
            )}
          >
            <RandomGlyph />
          </button>
        </div>
      </div>
      <div
        ref={list}
        {...listKeys.props}
        onKeyDown={(event) => {
          if (!onListKey(event)) keys(event)
        }}
        onClickCapture={(event) => {
          listKeys.props.onClickCapture()
          doublePress.props.onClickCapture(event)
        }}
        onDoubleClickCapture={doublePress.props.onDoubleClickCapture}
        aria-label={
          tiles
            ? 'The styles and bends: the arrows pick, with Shift left and right go through the presets, Return adds'
            : 'The styles and bends: up and down pick, left and right go through the presets, Return adds'
        }
        className="al-list"
        data-testid="visual-style-list"
        data-tiles={tiles || undefined}
        {...infoProps(
          'Styles',
          infoText(
            tiles
              ? 'Every style with a still of its picture, in its group, then the bends. A click gives the list the keys: the arrows pick a tile, and Shift with left and right goes through its presets.'
              : 'Every style in its group, then the bends. A click on the list gives it the keys: up and down pick a row, left and right go through its presets, and the picture shows the picked one alone.',
            `${keysLine('Enter')} It adds the picked one to the piece.`,
          ),
        )}
      >
        {searching ? (
          <>
            {found.length === 0 && (
              <p
                className="al-list__line"
                {...infoProps('No match', 'No style, no bend and no preset has every word of the search. Empty the search to see them all again.')}
              >
                No match.
              </p>
            )}
            {foundShown.length > 0 && rowList(foundShown, 'visual-found')}
            {found.length > foundShown.length && (
              <p
                className="al-list__line"
                data-testid="visual-found-more"
                {...infoProps('More', 'The search found more than the list shows. Another word, or a longer one, narrows it.')}
              >
                {`The first ${FOUND_SHOWN} are shown: type more to narrow it.`}
              </p>
            )}
            {elsewhere > 0 && <MoreRow count={elsewhere} where="in other groups" onShowAll={() => onGroup(null)} testId="visual-found-elsewhere" />}
          </>
        ) : alone ? (
          <section aria-label={alone.name} data-group={alone.key}>
            {rowList(alone.rows)}
          </section>
        ) : (
          groups.map((group) => {
            const open = !folded.has(group.key)
            return (
              <section key={group.key} aria-label={group.name} data-group={group.key}>
                <GroupHeader label={group.name} count={group.rows.length} open={open} tabIndex={rowReach(group === headInReach)} onToggle={() => onFold(group.key)} testId="visual-group" info={group.info} />
                {open && rowList(group.rows)}
              </section>
            )
          })
        )}
      </div>
      {/* Under the list, not above it: the line comes with a press, and no row moves from under the pointer for it. */}
      {refused && (
        <p
          role="status"
          className="al-list__line al-list__line--alarm"
          data-testid="visual-full-note"
          {...doublePress.props}
          {...infoProps('Piece is full', `${VISUALS_FULL_NOTE} Select one under In piece and press Remove; Add then has room again.`)}
        >
          {VISUALS_FULL_NOTE}
        </p>
      )}
      <ListFooter
        testId="visual-footer"
        press={doublePress.props}
        infoTitle={current ? 'Picked visual' : 'Nothing picked'}
        info={
          current
            ? 'What you picked in the list, which the picture shows alone: its name with Add, what in the music moves it, its presets and the looks you made of it, and a new look of it by chance.'
            : 'Nothing is picked yet. A click on a style picks it: the picture shows it alone, and it opens here with Add. A double-click adds it outright.'
        }
      >
        {current ? (
          <>
            <div className="al-list-foot__title">
              <span className="al-list-foot__name" title={current.what}>
                {kindLabel(current, 0, preset, worn)}
              </span>
              <span className="al-list-foot__meta">{current.groupName}</span>
              <button
                type="button"
                // What the foot shows: in a search the row that is lit may be a preset's own.
                onClick={() => addAs(current.kind, { variation, preset, look: worn })}
                title="Add it to the piece, for the whole piece"
                className="al-cell al-cell--on al-list-foot__add"
                data-testid="visual-add"
                {...infoProps(
                  'Add',
                  'Adds it to the piece for the whole piece, and turns to In piece with it selected. Drag it onto the Visuals section of the timeline to draw it for a stretch, or onto a stroke to link it.',
                )}
              >
                Add
              </button>
            </div>
            <FooterNote>{worn ? lookWords(worn.world) : presetNow ? presetNow.what : note}</FooterNote>
            {wornNow && (
              <PresetStrip
                kind={current.kind}
                styleName={current.name}
                here={presets !== null}
                choices={choices}
                worn={wornNow}
                value={choiceOf(wornNow, looks)}
                onChange={choose}
                does={`Shows ${current.name} in it`}
              />
            )}
            {wornNow && (
              <LookCells
                key={current.kind}
                looks={looks}
                worn={wornNow}
                styleName={current.name}
                lookNow={() => worn}
                nothingToSave={
                  worn
                    ? null
                    : 'Nothing to save: this is the style as it draws itself, or a preset it came with. Randomize makes a look to save; the star keeps a style or a preset at the top of Styles.'
                }
                does="Shows it anew"
                onRandom={randomShown}
                onSaved={(saved) => look(saved.kind, { variation: saved.look.variation, preset: null, look: saved.look })}
              />
            )}
          </>
        ) : (
          <p className="al-list-foot__line" data-testid="visual-footer-hint">
            Press a style to see it alone. Double-click adds it.
          </p>
        )}
      </ListFooter>
    </>
  )
}

/** The cross on the row of a saved look. */
function DeleteLookCell({ look, looks, twoPresses, tabIndex }: { look: MadeVisualLook; looks: VisualLooks; twoPresses: TwoPresses; tabIndex: RowReach }) {
  const armed = twoPresses.armed === look.id
  return (
    <button
      type="button"
      tabIndex={tabIndex}
      onClick={(event) => {
        event.stopPropagation()
        twoPresses.press(look.id, () => looks.remove(look.id))
      }}
      onDoubleClick={(event) => event.stopPropagation()}
      aria-label={armed ? `Delete ${look.name}: press again` : `Delete ${look.name}`}
      title="Delete this look"
      className={`al-cell al-row__takes-away ${armed ? 'al-cell--armed' : ''}`}
      data-testid="visual-look-delete"
      {...infoProps(
        'Delete look',
        infoText(`Deletes ${look.name} from your looks for good: undo does not bring it back. A visual that is drawn in it keeps it.`, TWO_PRESSES_INFO),
      )}
    >
      <CrossMark />
    </button>
  )
}

