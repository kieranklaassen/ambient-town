import { useEffect, useMemo, useRef, useState, type ReactNode, type RefObject, type UIEvent } from 'react'

import { FACTORY_CHAIN_CATEGORIES } from '@kieranklaassen/live-mix/dsp'
import { Choice, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { MASTER_LIMITER } from '@/audio/arrangement-score'
import { patchWords } from '@/audio/device-words'
import { CHAINS, chainById, type ChainPatch } from '@/audio/factory'
import { CHAIN_PACKS, PACK_CHAIN_COUNT, loadPackChains, packById } from '@/audio/factory-packs'
import { PlayCell } from './browser-list'
import { CHAIN_GROUPS_FOR, chainSteps } from './chain-rows'
import type { DeviceChannel } from './device-strip'
import type { EffectPreview } from './effect-presets'
import { keysLine } from './info-keys'
import { chainKey } from './pick-prefs'
import { queryWords, searchRows } from './pick-search'
import {
  ActionCell,
  Chip,
  ChipRow,
  Highlight,
  Keycap,
  PickGroup,
  PickerPanel,
  PickerSearch,
  StarCell,
  cursorStep,
  useRowInView,
} from './picker'
import { useMadeChains } from './saved-effect-presets'
import { usePackChains } from './use-pack-chains'
import { usePickPrefs } from './use-pick-prefs'
import { warmTarget } from './warm-intent'

// The other thing the end of a chain adds: a whole chain. The Add effect
// place opens one list of effects and one of chains, and this is the second:
// every chain there is (the ones made here, the factory bank's and the
// packs'), under a search, with the ones that suit the channel first. The row
// picked is added after the effects the channel has, all of it as one edit:
// nothing comes off, where the Chains list of the browser loads a chain in
// the place of what is there.

/** What the list at the end of a chain holds: single effects, or whole chains. */
export type AddMode = 'effect' | 'chain'

/** One chain as the list has it. */
export interface ChainPick {
  patch: ChainPatch
  /** Its effects by name, in the order the signal runs through them. */
  steps: readonly string[]
  /** The group it is in: a category of the bank by id, or `made`. */
  kind: string
  /** That group as it is named. */
  kindLabel: string
  /** The pack it is from, by name; null for one of the bank's own and for one made here. */
  pack: string | null
  made: boolean
}

/** The group of the chains made in the app. */
export const MADE_KIND = 'made'

const CATEGORY_LABELS = new Map<string, string>(FACTORY_CHAIN_CATEGORIES.map(({ id, label }) => [id, label]))

function chainPick(patch: ChainPatch & { pack?: string }, made: boolean): ChainPick {
  return {
    patch,
    steps: chainSteps(patch),
    kind: made ? MADE_KIND : patch.category,
    kindLabel: made ? 'Made' : (CATEGORY_LABELS.get(patch.category) ?? patch.category),
    pack: made || patch.pack === undefined ? null : (packById(patch.pack)?.name ?? null),
    made,
  }
}

const BANK_PICKS: readonly ChainPick[] = CHAINS.map((chain) => chainPick(chain, false))

/** Every chain there is to add: the ones made here first, then the bank's, then the packs' once they have arrived. */
export function chainPicks(made: readonly ChainPatch[], packs: readonly ChainPatch[]): ChainPick[] {
  return [...made.map((chain) => chainPick(chain, true)), ...BANK_PICKS, ...packs.map((chain) => chainPick(chain, false))]
}

/** One of the list's filters. */
export type ChainContext = 'all' | 'recent' | 'starred'

export interface FoundChain {
  row: ChainPick
  /** The effect of it a typed word was found in, where its name does not have every word. */
  step?: string
}

export interface ChainGroup {
  key: string
  label: string
  rows: FoundChain[]
}

/** The one group a search lists, best match first, and the one Recent lists, newest first. */
export const FOUND_GROUP = 'found'
export const RECENT_GROUP = 'recent'

/** The head over the chains that suit a channel. */
const FITS_HEAD: Record<DeviceChannel, string> = {
  instrument: 'Fits keys',
  sound: 'Fits strokes',
  input: 'Fits a mic',
  master: 'Fits a master',
}

interface ChainResultsInput {
  rows: readonly ChainPick[]
  query: string
  channel: DeviceChannel
  /** "For <channel>": the groups that suit the channel come first. Off, the rows are under their groups. */
  forChannel: boolean
  context: ChainContext
  /** Narrow to one group (a category's id, or `made`), or null. */
  kind: string | null
  starred: ReadonlySet<string>
  recent: readonly string[]
}

/**
 * What the list shows: the groups of rows, and how many rows each group has
 * for this search and filter. At rest the ones made here lead, as they do in
 * the browser, then what suits the channel or the bank's groups. A search is
 * one list, best match first: a chain is found by its name first, then by its
 * group, its effects, its pack and what it says of itself. Recent is one list
 * too, newest first.
 */
export function chainResults({
  rows,
  query,
  channel,
  forChannel,
  context,
  kind,
  starred,
  recent,
}: ChainResultsInput): { groups: ChainGroup[]; kinds: ReadonlyMap<string, number>; shown: number } {
  const lately = new Set(recent)
  const inContext =
    context === 'all'
      ? rows
      : rows.filter((row) =>
          context === 'recent' ? lately.has(chainKey(row.patch.id)) : starred.has(chainKey(row.patch.id)),
        )
  const words = queryWords(query)
  const found = searchRows(
    inContext.map((row) => ({
      name: row.patch.name,
      more: [row.kindLabel, ...row.steps, row.pack ?? '', row.patch.description],
      words: patchWords(row.patch),
      row,
    })),
    query,
  ).map((entry) => entry.row)
  const kinds = new Map<string, number>()
  for (const row of found) kinds.set(row.kind, (kinds.get(row.kind) ?? 0) + 1)
  const listed = found
    .filter((row) => kind === null || row.kind === kind)
    .map((row): FoundChain => {
      const name = row.patch.name.toLowerCase()
      if (words.every((word) => name.includes(word))) return { row }
      // The effect that answered a word the name does not have, where one did: the row says which.
      const step = row.steps.find((entry) => words.some((word) => !name.includes(word) && entry.toLowerCase().includes(word)))
      return step === undefined ? { row } : { row, step }
    })

  const groups: ChainGroup[] = []
  if (words.length > 0) {
    // A search is one list, best match first, as it is in the browser's Chains list: among thousands the name typed leads, whatever group it is in.
    groups.push({ key: FOUND_GROUP, label: 'Found', rows: listed })
  } else if (context === 'recent') {
    // And so is Recent, newest first.
    const at = new Map(recent.map((key, index) => [key, index]))
    const age = (entry: FoundChain) => at.get(chainKey(entry.row.patch.id)) ?? recent.length
    groups.push({ key: RECENT_GROUP, label: 'Recent', rows: [...listed].sort((a, b) => age(a) - age(b)) })
  } else {
    groups.push({ key: MADE_KIND, label: 'Made', rows: listed.filter((entry) => entry.row.made) })
    const bank = listed.filter((entry) => !entry.row.made)
    if (forChannel) {
      const lead = CHAIN_GROUPS_FOR[channel]
      // The groups that fit come in the table's order (tape before texture for strokes).
      const fitting = bank
        .filter((entry) => lead.includes(entry.row.kind))
        .sort((a, b) => lead.indexOf(a.row.kind) - lead.indexOf(b.row.kind))
      groups.push(
        { key: 'fits', label: FITS_HEAD[channel], rows: fitting },
        { key: 'rest', label: 'Everything else', rows: bank.filter((entry) => !lead.includes(entry.row.kind)) },
      )
    } else {
      // Under their groups in the bank's order; a category the bank does not name follows, under its own id.
      const order = [...new Set([...FACTORY_CHAIN_CATEGORIES.map(({ id }) => id), ...bank.map((entry) => entry.row.kind)])]
      for (const id of order) {
        groups.push({
          key: `kind:${id}`,
          label: CATEGORY_LABELS.get(id) ?? id,
          rows: bank.filter((entry) => entry.row.kind === id),
        })
      }
    }
  }
  const filled = groups.filter((group) => group.rows.length > 0)
  return { groups: filled, kinds, shown: filled.reduce((count, group) => count + group.rows.length, 0) }
}

/**
 * The effects of a chain that are added to a channel: all of them, but on a
 * master that ends in its limiter the limiter a chain itself ends in, which
 * is left out there (`chainAddOps`).
 */
export function chainStepsAdded(patch: ChainPatch, beforeLimiter: boolean): number {
  const last = patch.effects[patch.effects.length - 1]
  return beforeLimiter && last?.deviceId === MASTER_LIMITER ? patch.effects.length - 1 : patch.effects.length
}

/** The chains added or loaded lately that are still there, newest first: what the end of a chain names, a press each. */
export function useRecentChains(recent: readonly string[], limit: number): ChainPatch[] {
  const made = useMadeChains()
  // Read again once the packs' chains have arrived: a recent one of theirs is not known before.
  const packs = usePackChains()
  return useMemo(() => {
    const prefix = chainKey('')
    const found: ChainPatch[] = []
    for (const key of limit > 0 ? recent : []) {
      if (!key.startsWith(prefix)) continue
      const id = key.slice(prefix.length)
      const chain = made.find((entry) => entry.id === id) ?? chainById(id)
      if (chain && !found.includes(chain)) found.push(chain)
      if (found.length === limit) break
    }
    return found
  }, [recent, limit, made, packs])
}

/** Two blocks joined: a chain of effects. */
export function ChainGlyph() {
  return (
    <svg
      viewBox="0 0 10 10"
      width="10"
      height="10"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.1"
      strokeLinejoin="round"
      aria-hidden="true"
      className="block shrink-0"
    >
      <path d="M0.75 3.25h3v3.5h-3zM6.25 3.25h3v3.5h-3zM3.75 5h2.5" />
    </svg>
  )
}

interface AddModesProps {
  mode: AddMode
  onChange: (mode: AddMode) => void
  channelLabel: string
  testId: string
}

/** The first row of the list at the end of a chain: whether it holds single effects or whole chains. */
export function AddModes({ mode, onChange, channelLabel, testId }: AddModesProps) {
  return (
    <div
      className="flex shrink-0 border-b border-al-border bg-al-sunken px-1.5 py-[3px]"
      data-testid={`${testId}-modes`}
      {...infoProps(
        'Effect or chain',
        `What this list holds to add to the ${channelLabel} chain: single effects, or whole chains of them. Either goes after the effects that are there.`,
      )}
    >
      <Choice
        fill
        label="What to add"
        value={mode}
        onChange={onChange}
        options={[
          {
            value: 'effect',
            label: 'Effects',
            props: {
              'data-testid': `${testId}-mode-effect`,
              ...infoProps(
                'Effects',
                mode === 'effect'
                  ? 'On: the list holds every single effect, to add one at a time.'
                  : `Lists every single effect in place of the chains, to add one to the ${channelLabel} chain.`,
              ),
            },
          },
          {
            value: 'chain',
            label: 'Chains',
            props: {
              'data-testid': `${testId}-mode-chain`,
              ...infoProps(
                'Chains',
                mode === 'chain'
                  ? 'On: the list holds every chain, each a few effects set to work together, to add whole.'
                  : `Lists every chain in place of the single effects. A chain is a few effects set to work together: the one picked is added whole, after the effects the ${channelLabel} chain has.`,
              ),
            },
          },
        ]}
      />
    </div>
  )
}

const PANEL = { width: 560, height: 360 } as const

/** How many rows the list draws at first, and how many more each time its end nears: there are thousands of chains. */
const ROWS_AT_FIRST = 120
/** How near the end of what is drawn the view or the cursor comes before more is drawn. */
const DRAW_AHEAD_PX = 400
const DRAW_AHEAD_ROWS = 20

/** What the info view says about a group's head in the list. */
function groupInfo(group: ChainGroup, channelLabel: string): string {
  switch (group.key) {
    case MADE_KIND:
      return 'The chains made in the app: written by the agent, or saved from a channel as it was set. They lead the list. The number counts the rows of the group.'
    case 'fits':
      return `The groups of chains that usually suit ${channelLabel}, listed first while For ${channelLabel} is on. A suggestion, not a rule. The number counts the rows of the group.`
    case 'rest':
      return `Every other chain the chips leave. They work on ${channelLabel} as well, and are only less usual there. The number counts the rows of the group.`
    case FOUND_GROUP:
      return 'Every chain that has what is typed, best match first: a name that has the words leads one found by its group, its effects, its pack or what it says of itself. A search is one list, whatever group a chain is in. The number counts the rows.'
    case RECENT_GROUP:
      return 'The chains added from here or loaded from the Chains list lately, newest first, as this browser remembers them. The number counts the rows.'
    default:
      return `The chains of one group, ${group.label}, that the search and the chips leave. The list goes by group while For ${channelLabel} is off. The number counts the rows of the group.`
  }
}

/** What the info view says about a chip of the first row, by whether it is on. */
function contextInfo(id: ChainContext, on: boolean, counted: boolean): string {
  const number = counted ? ' The number is how many there are.' : ''
  const back = on ? ' It is on: a second press goes back to All.' : ''
  switch (id) {
    case 'all':
      return on
        ? 'On: no chip beside it narrows the list, so it has every chain the search and the group chips leave. The number is how many chains there are in all.'
        : 'Lists every chain again, in place of the chip beside it that is on. The number is how many chains there are in all.'
    case 'recent':
      return `Narrows the list to the chains added from here or loaded from the Chains list lately, as this browser remembers them.${number}${back}`
    case 'starred':
      return `Narrows the list to the chains whose star is on. The star at the start of a row sets it, here and in the Chains list, and this browser remembers it.${number}${back}`
  }
}

interface ChainPanelProps {
  open: boolean
  /** The cell the panel hangs off. */
  anchorRef: RefObject<HTMLElement | null>
  onClose: () => void
  id: string
  /** The row at the panel's head that goes over to the single effects. */
  head: ReactNode
  channel: DeviceChannel
  /** The channel as the person knows it: Keys, Strokes, Mic, Master. */
  channelLabel: string
  /** Where what is added lands, in the words of the info view: short for a row, whole for the cell that adds. */
  landing: string
  landingAt: string
  /** The effect it lands beside, by name, and on which side of it. */
  lastName: string | undefined
  place: 'before' | 'after'
  /** The master's limiter is the last thing there: a chain goes in front of it, without a limiter it ends in. */
  beforeLimiter: boolean
  /** What an effect of this channel is heard on. */
  heardOn: string
  /** Hearing a chain before it is added; left out, there is no play cell. */
  preview: EffectPreview | null
  onPick: (chain: ChainPatch, keepOpen: boolean) => void
  testId: string
}

/**
 * The list of chains the end of a chain opens: a search and chips on top, the
 * chains on the left and on the right what the one under the cursor is made
 * of. Return, a double-click or the cell at the foot adds it.
 */
export function ChainPanel({
  open,
  anchorRef,
  onClose,
  id: panelId,
  head,
  channel,
  channelLabel,
  landing,
  landingAt,
  lastName,
  place,
  beforeLimiter,
  heardOn,
  preview,
  onPick,
  testId,
}: ChainPanelProps) {
  const searchRef = useRef<HTMLInputElement>(null)
  const listRef = useRef<HTMLDivElement>(null)
  const [query, setQuery] = useState('')
  const [forChannel, setForChannel] = useState(true)
  const [context, setContext] = useState<ChainContext>('all')
  const [kind, setKind] = useState<string | null>(null)
  const [cursorId, setCursorId] = useState<string | null>(null)
  // How many rows past the first lot are drawn: back to none when the search or a chip makes it another list.
  const [more, setMore] = useState(0)
  // The packs' chains could not be fetched for this list.
  const [failed, setFailed] = useState(false)
  const { starred, recent, prefs } = usePickPrefs()
  const made = useMadeChains()
  const packs = usePackChains()
  const waiting = CHAIN_PACKS.length > 0 && packs.length === 0

  // The packs' chains are fetched once the page is up; a list opened before that, or after a fetch that failed, asks again.
  useEffect(() => {
    if (!open || !waiting) return
    let live = true
    setFailed(false)
    loadPackChains().catch(() => {
      if (live) setFailed(true)
    })
    return () => {
      live = false
    }
  }, [open, waiting])

  const rows = useMemo(() => (open ? chainPicks(made, packs) : []), [open, made, packs])
  const { groups, kinds, shown } = useMemo(
    () => chainResults({ rows, query, channel, forChannel, context, kind, starred, recent }),
    [rows, query, channel, forChannel, context, kind, starred, recent],
  )
  const flat = useMemo(() => groups.flatMap((group) => group.rows), [groups])
  const placeOf = useMemo(() => new Map(flat.map((entry, index) => [entry.row.patch.id, index])), [flat])
  const cursorAt = (cursorId === null ? undefined : placeOf.get(cursorId)) ?? 0
  const cursor = flat[cursorAt]?.row ?? null
  // The cursor's row is always drawn, with some after it: the keys never walk off what is in the page.
  const drawn = Math.min(flat.length, Math.max(ROWS_AT_FIRST + more, cursorAt + DRAW_AHEAD_ROWS))
  const rowId = (index: number) => `${panelId}-chain-${index}`
  const activeId = cursor ? rowId(cursorAt) : undefined
  useRowInView(activeId, open)

  const canPreview = preview !== null
  const playing = cursor !== null && preview?.playingId === cursor.patch.id
  const rendering = cursor !== null && preview?.renderingId === cursor.patch.id
  const adds = cursor ? chainStepsAdded(cursor.patch, beforeLimiter) : 0
  const count = (test: (row: ChainPick) => boolean) => rows.filter(test).length
  const kindChips = [
    ...(rows.some((row) => row.made) ? [{ id: MADE_KIND, label: 'Made' }] : []),
    ...[...new Set([...FACTORY_CHAIN_CATEGORIES.map((category) => category.id), ...rows.filter((row) => !row.made).map((row) => row.kind)])].map(
      (id) => ({ id, label: CATEGORY_LABELS.get(id) ?? id }),
    ),
  ]

  /** The list is another one: it starts at its best answer, with its first lot of rows, from its top. */
  function anew() {
    setCursorId(null)
    setMore(0)
    // The cursor is on the first row again, which a list left scrolled down would not show.
    if (listRef.current) listRef.current.scrollTop = 0
  }

  function search(value: string) {
    setQuery(value)
    anew()
  }

  function pick(row: ChainPick, keepOpen: boolean) {
    prefs.noteRecent(chainKey(row.patch.id))
    onPick(row.patch, keepOpen)
  }

  function scrolled(event: UIEvent<HTMLDivElement>) {
    const list = event.currentTarget
    if (drawn < flat.length && list.scrollTop + list.clientHeight > list.scrollHeight - DRAW_AHEAD_PX) {
      // As many again as the first lot, past what is drawn now (the cursor may have drawn further than was asked).
      setMore(drawn)
    }
  }

  const contextChip = (id: ChainContext, label: string, title: string, total?: number) => (
    <Chip
      key={id}
      label={label}
      count={total}
      on={context === id}
      // "All" is what the others fall back to; pressing one that is on goes back to it.
      onClick={() => {
        setContext(context === id ? 'all' : id)
        anew()
      }}
      title={title}
      testId={`${testId}-context-${id}`}
      info={infoProps(label, contextInfo(id, context === id, total !== undefined))}
    />
  )

  const action = cursor ? `Add to ${channelLabel}${lastName ? `, ${place} ${lastName}` : ''}` : 'Nothing to add'
  const effects = (number: number) => `${number} ${number === 1 ? 'effect' : 'effects'}`
  // What of the picked chain goes in, in a sentence: all of it, or all but the limiter it ends in.
  const goesIn = cursor
    ? adds < cursor.patch.effects.length
      ? `Its ${effects(adds)} in front of its own limiter go to ${landingAt}. The limiter the chain ends in is left out: the Master keeps its own.`
      : `Its ${effects(adds)} go to ${landingAt}, in the chain's order.`
    : ''

  // The rows as they are drawn: a group the drawn rows have not reached waits with them.
  let room = drawn
  let at = 0
  const sections = groups.map((group) => {
    const from = at
    const entries = group.rows.slice(0, Math.max(0, room))
    room -= group.rows.length
    at += group.rows.length
    return { group, from, entries }
  })

  return (
    <PickerPanel
      open={open}
      anchorRef={anchorRef}
      onClose={onClose}
      label={`Add a chain to ${channelLabel}`}
      id={panelId}
      width={PANEL.width}
      height={PANEL.height}
      align="end"
      searchRef={searchRef}
      onType={(char) => search(query + char)}
      onMove={(delta) => {
        const next = flat[cursorStep(cursorAt, delta, flat.length)]
        if (next) setCursorId(next.row.patch.id)
      }}
      onEnter={(keepOpen) => cursor && pick(cursor, keepOpen)}
      testId={`${testId}-panel`}
      info={infoProps(
        'Chains to add',
        `Every chain there is to add to the ${channelLabel} chain: a search and chips on top, the list on the left, and on the right what the row under the cursor is made of. The one picked is added whole after the effects that are there, and nothing comes off. Escape or a press outside closes it without adding one.`,
      )}
    >
      {head}
      <PickerSearch
        inputRef={searchRef}
        value={query}
        onChange={search}
        placeholder="Search chains"
        label="Search chains"
        hint="Type a name, a group, an effect or a pack. Up and down move, return adds."
        shown={shown}
        total={rows.length}
        controls={`${panelId}-list`}
        activeId={activeId}
        testId="pick-chain-search"
        info={infoProps(
          'Search chains',
          infoText(
            'Narrows the list as you type to the chains that have every typed word in their name, their group, their effects, their pack or what they say of themselves, and lights the letters it found. A letter typed anywhere in the list lands here.',
            'From here up and down move the cursor in the list, and return adds its row.',
          ),
        )}
      />
      <ChipRow
        label="Which chains"
        info={infoProps(
          'Which chains',
          `Chips that choose which chains are listed. For ${channelLabel} sets their order and hides none. Of the others one is on at a time, and All is what they go back to.`,
        )}
      >
        <Chip
          label={`For ${channelLabel}`}
          on={forChannel}
          onClick={() => {
            setForChannel(!forChannel)
            anew()
          }}
          title={
            forChannel
              ? `What suits ${channelLabel} is listed first, everything else under it. Click to list the chains by group.`
              : `The chains are listed by group. Click to put what suits ${channelLabel} first.`
          }
          testId={`${testId}-for`}
          info={infoProps(
            `For ${channelLabel}`,
            forChannel
              ? `On: the groups of chains that usually suit ${channelLabel} lead the list, with everything else under them. A press lists the chains under their groups. No chain is hidden either way, and a search is one list, best match first, whichever this is.`
              : `Off: the chains are listed under their groups. A press puts the groups that usually suit ${channelLabel} first, with everything else under them. No chain is hidden either way, and a search is one list, best match first, whichever this is.`,
          )}
        />
        {contextChip('all', 'All', 'Every chain', rows.length)}
        {contextChip('recent', 'Recent', 'Only chains added or loaded lately', count((row) => recent.includes(chainKey(row.patch.id))) || undefined)}
        {contextChip('starred', 'Starred', 'Only chains you starred', count((row) => starred.has(chainKey(row.patch.id))) || undefined)}
      </ChipRow>
      <ChipRow
        label="Group of chains"
        wrap
        info={infoProps(
          'Group of chains',
          'A chip for each group of chains. One that is on narrows the list to its group, and a second press lists every group again. The numbers count what the search and the chips above leave of each group.',
        )}
      >
        {kindChips.map(({ id, label }) => {
          const total = kinds.get(id) ?? 0
          return (
            <Chip
              key={id}
              label={label}
              count={total}
              on={kind === id}
              disabled={total === 0 && kind !== id}
              onClick={() => {
                setKind(kind === id ? null : id)
                anew()
              }}
              title={kind === id ? `Only ${label} is listed. Click to list every group.` : `Only ${label}`}
              testId={`${testId}-kind-${id.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`}
              className="al-pick-chip--kind"
              info={infoProps(
                label,
                kind === id
                  ? `Only ${label} is listed now. A second press lists every group again. The number counts the chains of this group the search and the chips above leave.`
                  : total === 0
                    ? 'The search and the chips that are on leave no chain of this group, so there is nothing to narrow the list to.'
                    : `Narrows the list to ${label} alone. The number counts the chains of this group the search and the chips above leave.`,
              )}
            />
          )
        })}
      </ChipRow>
      <div className="flex min-h-0 flex-1 @max-[479px]:flex-col">
        <div
          ref={listRef}
          id={`${panelId}-list`}
          role="listbox"
          aria-label="Chains"
          // On a panel too narrow for both, the list has the width, and the detail is its name and its action under the list.
          className="al-pick__list w-[320px] shrink-0 border-r border-al-border @max-[479px]:w-auto @max-[479px]:flex-1 @max-[479px]:shrink @max-[479px]:border-r-0"
          data-testid="pick-chain-list"
          // A list that scrolls is a Tab stop of the browser's own making: the keys reach its rows from the search field.
          tabIndex={-1}
          onScroll={scrolled}
          data-warm-list=""
          {...infoProps(
            'Chains',
            infoText(
              'Every chain the search and the chips leave, in groups. The cursor marks the row that is shown on the right and that return adds; the arrow keys move it a row, Page Up and Page Down a page.',
              keysLine('↑ / ↓'),
            ),
          )}
        >
          {sections.map(({ group, from, entries }) =>
            // A group the drawn rows have not reached yet waits with them.
            from > 0 && entries.length === 0 ? null : (
              <div key={group.key} role="group" aria-label={group.label}>
                <PickGroup
                  label={group.label}
                  count={group.rows.length}
                  testId={`pick-chain-group-${group.key}`}
                  info={infoProps(group.label, groupInfo(group, channelLabel))}
                />
                {entries.map(({ row, step }, offset) => {
                  const index = from + offset
                  const selected = row === cursor
                  const key = chainKey(row.patch.id)
                  return (
                    <div
                      key={row.patch.id}
                      id={rowId(index)}
                      role="option"
                      aria-selected={selected}
                      title={`${row.patch.name}: ${row.steps.join(', ')}. Click to see it, double-click to add it.`}
                      onClick={() => setCursorId(row.patch.id)}
                      onDoubleClick={() => pick(row, false)}
                      className={`al-pick__row ${selected ? 'al-pick__row--cursor' : ''}`}
                      data-testid={`pick-chain-row-${row.patch.id}`}
                      data-warm={warmTarget('chain', row.patch.id)}
                      {...infoProps(
                        'Chain',
                        infoText(
                          row.patch.description || `A chain of ${effects(row.steps.length)}: ${row.steps.join(', ')}.`,
                          selected
                            ? `Shown on the right. A double-click adds it to ${landing}, after the effects that are there.`
                            : `A click shows it on the right, a double-click adds it to ${landing}, after the effects that are there.`,
                          selected && keysLine('Enter'),
                        ),
                      )}
                    >
                      <StarCell
                        on={starred.has(key)}
                        onToggle={() => prefs.toggleStar(key)}
                        name={row.patch.name}
                        testId={`pick-chain-star-${row.patch.id}`}
                      />
                      <span className="min-w-0 flex-1 truncate px-1.5 text-al-text">
                        <Highlight text={row.patch.name} query={query} />
                      </span>
                      <span className="shrink-0 pr-1.5 text-[9px] text-al-dim">
                        {step !== undefined && (
                          <span
                            data-testid={`pick-chain-found-${row.patch.id}`}
                            {...infoProps(
                              'Found in an effect',
                              `The search found this chain by its effect ${step}, not by its name. A click on the row shows the chain on the right, a double-click adds it.`,
                            )}
                          >
                            <Highlight text={step} query={query} />
                            {' · '}
                          </span>
                        )}
                        {row.kindLabel}
                      </span>
                    </div>
                  )
                })}
              </div>
            ),
          )}
          {drawn < flat.length && (
            <button
              type="button"
              // The arrows and the scroll draw the next rows by themselves: the press is for a hand that would rather not scroll.
              tabIndex={-1}
              onClick={() => setMore(drawn)}
              title="Draws the next rows; scrolling toward here does the same"
              className="flex h-5 w-full shrink-0 items-center justify-between gap-1.5 border-b border-al-line pl-[26px] pr-1.5 text-left text-[10px] text-al-dim hover:bg-al-raised hover:text-al-text"
              data-testid="pick-chain-rest"
              {...infoProps(
                'More rows',
                `The list draws its first ${ROWS_AT_FIRST} rows and the rest as you scroll or walk toward them; ${flat.length - drawn} are still waiting below. A press draws the next ${ROWS_AT_FIRST} at once. The search and the counts always go by every chain.`,
              )}
            >
              <span className="min-w-0 truncate">{flat.length - drawn} more below</span>
              <span className="shrink-0 text-al-muted">show more</span>
            </button>
          )}
          {flat.length === 0 && (
            <p
              // A long word typed with no space breaks inside the list: the list never scrolls sideways for it.
              className="p-1.5 text-[10px] leading-4 text-al-dim [overflow-wrap:anywhere]"
              data-testid="pick-chain-empty"
              {...infoProps(
                'Nothing to list',
                query.trim()
                  ? context !== 'all' || kind
                    ? 'No chain that the chips leave has what is typed. All, and a second press on a group that is on, put every chain back in the search.'
                    : 'No chain has every typed word in its name, its group, its effects or its pack. Fewer letters find more.'
                  : context === 'starred'
                    ? 'Starred lists the chains whose star is on, and none is. The star at the start of a row puts the chain here. Stars are remembered in this browser.'
                    : context === 'recent'
                      ? 'Recent lists the chains added from here or loaded from the Chains list lately, and none was. Recent picks are remembered in this browser.'
                      : 'The chips that are on leave no chain to list. All, and a second press on a group that is on, bring the others back.',
              )}
            >
              {query.trim()
                ? `No chain answers “${query.trim()}”${context !== 'all' || kind ? ' under these chips' : ''}.`
                : context === 'starred'
                  ? 'Nothing starred yet. The star at the left of a row keeps it here.'
                  : context === 'recent'
                    ? 'Nothing added yet. What you add from here shows under Recent.'
                    : 'No chains here.'}
            </p>
          )}
          {waiting && (
            <p
              className="py-1 pl-[26px] pr-1.5 text-[9px] leading-3 text-al-dim"
              data-testid="pick-chain-packs"
              {...infoProps(
                'Chains of the packs',
                failed
                  ? `The ${PACK_CHAIN_COUNT} chains of the packs could not be fetched, so the list holds the ${CHAINS.length} factory chains and the ones made here. The Pack bar of the Chains list in the browser fetches them again.`
                  : `The ${PACK_CHAIN_COUNT} chains of the packs are fetched after the page is up and join the list once they are here. Until then it holds the ${CHAINS.length} factory chains and the ones made here.`,
              )}
            >
              {failed ? 'The chains of the packs could not be fetched.' : 'The chains of the packs are on their way.'}
            </p>
          )}
        </div>
        <div
          // Under the list on a narrow panel: the picked chain's name and the cell that adds it, which a finger has no return key for.
          className="flex min-w-0 flex-1 flex-col overflow-hidden @max-[479px]:flex-none @max-[479px]:border-t @max-[479px]:border-al-border @max-[479px]:[&>:not(:first-child):not(:last-child)]:hidden"
          data-testid="pick-chain-detail"
          {...infoProps(
            'About the chain',
            cursor
              ? 'What the row under the cursor is, to read before adding it: its group, what it does and the effects it is made of, in order. Nothing here changes the sound until the chain is added.'
              : 'Describes the row under the cursor. It is empty now, as the search and the chips leave no chain to list.',
          )}
        >
          {cursor && (
            <>
              <div
                className="flex h-5 shrink-0 items-center justify-between border-b border-al-border bg-al-panel pl-1.5 text-[11px] text-al-text"
                data-testid="pick-chain-detail-head"
              >
                <span
                  className="min-w-0 truncate"
                  {...infoProps(
                    'Picked chain',
                    'The chain the cursor is on in the list. The action at the foot of this pane adds this one, as return does.',
                  )}
                >
                  {cursor.patch.name}
                </span>
                <StarCell
                  on={starred.has(chainKey(cursor.patch.id))}
                  onToggle={() => prefs.toggleStar(chainKey(cursor.patch.id))}
                  name={cursor.patch.name}
                  testId="pick-chain-detail-star"
                  className="border-r-0"
                />
              </div>
              <p
                className="flex h-5 shrink-0 items-center truncate border-b border-al-line px-1.5 text-[10px] text-al-muted"
                data-testid="pick-chain-from"
                {...infoProps(
                  'Group',
                  cursor.made
                    ? 'A chain made in the app: written by the agent, or saved from a channel as it was set. It is kept in this browser.'
                    : cursor.pack
                      ? 'Its group, one of those the group chips above narrow the list to, and the pack it belongs to: a pack is a hundred chains in one idea of sound. Typing the name of a pack in the search lists its chains.'
                      : 'Its group, one of those the group chips above narrow the list to, and where it is from: factory says it is one of the chains the app comes with.',
                )}
              >
                {cursor.made ? 'Made here' : `${cursor.kindLabel} · ${cursor.pack ?? 'factory'}`}
              </p>
              {cursor.patch.description && (
                <p
                  className="shrink-0 border-b border-al-line px-1.5 py-1 text-[10px] leading-4 text-al-muted"
                  title={cursor.patch.description}
                  {...infoProps(
                    'What it does',
                    `What ${cursor.patch.name} does to the sound that passes through it, in the chain's own words. Where three lines cut it short, resting the pointer on it shows the rest.`,
                  )}
                >
                  <span className="line-clamp-3">{cursor.patch.description}</span>
                </p>
              )}
              <div
                className="flex h-5 shrink-0 items-stretch border-b border-al-line text-[10px]"
                {...infoProps(
                  'Effects',
                  `How many effects ${cursor.patch.name} is made of. They are named under this line, in the order the sound passes them. The play cell plays the chain without adding it.`,
                )}
              >
                {canPreview && preview && (
                  <PlayCell
                    playing={playing || rendering}
                    rendering={rendering}
                    onClick={() => {
                      if (playing || rendering) preview.stop()
                      else preview.play(cursor.patch)
                    }}
                    label={playing || rendering ? `Stop ${cursor.patch.name}` : `Play ${cursor.patch.name}`}
                    title={playing || rendering ? 'Stop' : `Hear ${cursor.patch.name} for a few seconds, without adding it`}
                    testId="pick-chain-play"
                    info={
                      rendering
                        ? 'Calls the preview off while it is still being rendered.'
                        : playing
                          ? 'Stops the preview. Nothing else changes.'
                          : `Plays a few seconds through ${cursor.patch.name} beside the session, without adding it: on the picked sound in the Strokes channel, else on a dry electric piano. It is the chain alone that plays, not after the effects the ${channelLabel} chain has.`
                    }
                  />
                )}
                <p className="flex min-w-0 flex-1 items-center gap-2 px-1.5">
                  <span className={`${canPreview ? 'w-8' : 'w-11'} shrink-0 text-al-muted`}>Effects</span>
                  <span className="shrink-0 font-mono text-al-text">{cursor.steps.length}</span>
                  <span className="min-w-0 truncate text-al-dim">in the order the sound passes them</span>
                </p>
              </div>
              <div
                className="flex min-h-0 shrink flex-wrap content-start items-center gap-y-[3px] overflow-y-auto px-1.5 py-[3px]"
                data-testid="pick-chain-steps"
                {...infoProps(
                  'Effects in order',
                  infoText(
                    `What ${cursor.patch.name} is made of: its effects, left to right in the order the sound passes them, as the bottom bar draws them once the chain is added.`,
                    adds < cursor.patch.effects.length &&
                      'The limiter it ends in is struck through: on the Master it is left out, as the piece keeps its own limiter as the last thing the mix passes.',
                  ),
                )}
              >
                {cursor.steps.map((step, index) => {
                  const leftOut = index >= adds
                  return (
                    <span key={index} className="flex h-[15px] max-w-full min-w-0 items-center">
                      {index > 0 && <span aria-hidden="true" className="al-arrow al-arrow--tight text-al-accent" />}
                      <span
                        className={`al-step ${leftOut ? 'line-through opacity-50' : ''}`}
                        data-left-out={leftOut || undefined}
                        title={leftOut ? `${step}: left out, the Master keeps its own limiter` : step}
                      >
                        {step}
                      </span>
                    </span>
                  )
                })}
              </div>
            </>
          )}
          <div className="mt-auto flex shrink-0 flex-col">
            {cursor && (
              <p
                className="border-t border-al-line px-1.5 py-[3px] text-[9px] leading-[13px] text-al-dim @max-[479px]:hidden"
                data-testid="pick-chain-says"
                {...infoProps(
                  'What adding does',
                  `${goesIn} The effects the ${channelLabel} chain has stay as they are. In the browser, Load in the Chains list is the other way: it puts a chain in the place of the effects a channel has.`,
                )}
              >
                {adds < cursor.patch.effects.length
                  ? `Adds ${effects(adds)} ${place} ${lastName}; the Master keeps its own limiter.`
                  : beforeLimiter
                    ? `Adds its ${effects(adds)} before ${lastName}. Nothing comes off.`
                    : `Adds its ${effects(adds)} after the ones here. Nothing comes off.`}
              </p>
            )}
            <ActionCell
              onClick={() => cursor && pick(cursor, false)}
              disabled={!cursor}
              title={cursor ? `Add ${cursor.patch.name} to ${landing} and close this` : 'Nothing is picked'}
              testId="pick-chain-action"
              info={infoProps(
                `Add to ${channelLabel}`,
                cursor
                  ? infoText(
                      `Adds ${cursor.patch.name} to the ${channelLabel} chain, and closes the list. ${goesIn} There they are heard on ${heardOn}. It is one step: one undo takes the whole chain out again.`,
                      keysLine('Enter'),
                    )
                  : 'Nothing to add: the search and the chips leave no chain in the list.',
              )}
            >
              {action}
            </ActionCell>
            <p
              className="flex h-5 items-center gap-[5px] px-1.5 text-[9px] text-al-dim @max-[479px]:hidden"
              {...infoProps(
                'Add and keep open',
                infoText(
                  'Adds the chain under the cursor and leaves the list open, to add another after it. Return alone adds it and closes the list.',
                  keysLine('Shift+Enter'),
                ),
              )}
            >
              <Keycap>shift</Keycap>
              <Keycap>return</Keycap>
              adds and keeps this open
            </p>
          </div>
        </div>
      </div>
    </PickerPanel>
  )
}
