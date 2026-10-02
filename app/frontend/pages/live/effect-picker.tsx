import { useEffect, useId, useMemo, useReducer, useRef, useState } from 'react'

import {
  MASTER_OWNER,
  createPatchDevice,
  findStripHost,
  scoreDeviceFromPatch,
  type DeviceCategory,
  type DeviceDescriptor,
  type DeviceRegistry,
  type PatchDevice,
} from '@kieranklaassen/live-mix'
import { isNativeDeviceDescriptor } from '@kieranklaassen/live-mix/native'
import {
  DEVICE_SKINS,
  DeviceChainView,
  deviceSkin,
  freshDeviceId,
  groupDevices,
  infoProps,
  infoText,
  isInsertDevice,
  resolveInsertHost,
  useInserts,
  useMaybeArbiter,
  useMaybeEngine,
  type DeviceChainViewProps,
  type InsertHost,
} from '@kieranklaassen/live-mix/react'

import { MASTER_LIMITER, addedEffectIndex } from '@/audio/arrangement-score'
import { BRUSH_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from './device-strip'
import { PlayCell } from './browser-list'
import EffectPresets, {
  effectCanPreview,
  effectPresetPatch,
  effectPresetPreviewId,
  type EffectPreview,
} from './effect-presets'
import { keysLine } from './info-keys'
import { presetSlug } from './instrument-presets'
import { deviceKey, presetKey } from './pick-prefs'
import { queryWords, searchRows, searchScore } from './pick-search'
import {
  ActionCell,
  Chip,
  ChipRow,
  Highlight,
  Keycap,
  PickGroup,
  PickerPanel,
  PickerSearch,
  PlusGlyph,
  StarCell,
  cursorStep,
  useRowInView,
} from './picker'
import { Flow } from './signal-flow'
import { usePickPrefs } from './use-pick-prefs'
import { useRenderCount } from './use-render-count'
import { warmTarget } from './warm-intent'

// The end of every channel's chain: the Add effect cell and the picker it
// opens. The picker searches every effect the registry lists (the library's
// own and, in the desktop app, the plug-ins its host found), puts the ones
// that suit the channel first, and adds the row under the cursor the way the
// kit's own picker did: as an edit of the arrangement where the chain is in
// it (saved, undoable), which every channel's is, the live input's too.

/**
 * The kinds of effect that suit each channel: what "For Keys" and the others
 * put in the first group of results. It is a nudge, not a rule: everything
 * else is still listed under it. Keys and Strokes are sources, so they get
 * what colours a sound; the Mic gets what tames one first, then an amplifier;
 * the Master gets what is put on a whole mix. Every kind of effect fits at
 * least one channel.
 */
export const CHANNEL_FITS: Record<DeviceChannel, readonly DeviceCategory[]> = {
  instrument: ['reverb', 'delay', 'modulation', 'texture', 'pitch', 'drive'],
  sound: ['reverb', 'delay', 'modulation', 'texture', 'pitch', 'drive'],
  input: ['dynamics', 'eq', 'drive', 'reverb', 'delay'],
  master: ['dynamics', 'eq', 'spatial', 'utility', 'reverb'],
}

/** The head over the effects that suit a channel. */
const FITS_HEAD: Record<DeviceChannel, string> = {
  instrument: 'Fits keys',
  sound: 'Fits strokes',
  input: 'Fits a mic',
  master: 'Fits a master',
}

/** A kind's name where a chip has to be short; the full name is in its tooltip. */
const SHORT_KIND: Record<string, string> = { 'EQ and filters': 'EQ' }

/** What an effect at the end of each channel's chain is heard on, for the info view. */
const HEARD_ON: Record<DeviceChannel, string> = {
  instrument: 'everything the instrument plays',
  sound: 'every stroke of this sound',
  input: 'the live input',
  master: 'the whole mix',
}

const PANEL = { width: 560, height: 340 } as const

/** One effect as the picker lists it. */
export interface EffectRow {
  id: string
  name: string
  category: DeviceCategory
  /** The kit's name for its kind: Reverb, Delay, Plug-ins… */
  kind: string
  description: string | null
  /** A hosted plug-in, not one of the app's own. */
  plugin: boolean
  /** A plug-in's format and maker, where the host reported them. */
  format: string | null
  maker: string | null
  /** Its controls and presets by name. */
  controls: readonly string[]
  presets: readonly string[]
}

/** The effects of a registry list, in the kit's menu order. */
export function effectRows(descriptors: readonly DeviceDescriptor[]): EffectRow[] {
  return groupDevices(descriptors).flatMap((group) =>
    group.devices.map((descriptor) => {
      const native = isNativeDeviceDescriptor(descriptor) ? descriptor.plugin : null
      return {
        id: descriptor.id,
        name: descriptor.name,
        category: descriptor.category,
        kind: group.label,
        description: descriptor.description ?? null,
        // The category is what the old list filed plug-ins under.
        plugin: descriptor.category === 'plugin' || native !== null,
        // Worded as the Plug-ins tab words it.
        format: native ? (native.format === 'AudioUnit' ? 'AU' : native.format) : null,
        maker: native?.vendor || null,
        controls: Object.entries(descriptor.params).map(([key, spec]) => spec.name || key),
        presets: Object.keys(descriptor.presets ?? {}),
      }
    }),
  )
}

/** Where a row was found when it was not by its name or kind. */
export interface FoundIn {
  where: 'control' | 'preset'
  text: string
}

export interface FoundEffect {
  row: EffectRow
  found?: FoundIn
}

/**
 * The rows a query finds. First the ones found by name, kind or maker, best
 * first; then the ones only a control or a preset of theirs answers, each
 * with the control or preset that did.
 */
export function findEffects(rows: readonly EffectRow[], query: string): { named: EffectRow[]; deep: FoundEffect[] } {
  const about = (row: EffectRow) => [row.kind, row.format ?? '', row.maker ?? '']
  const named = searchRows(
    rows.map((row) => ({ name: row.name, more: about(row), row })),
    query,
  ).map((entry) => entry.row)
  const taken = new Set(named)
  const words = queryWords(query)
  const deep: FoundEffect[] = []
  for (const row of rows) {
    if (taken.has(row)) continue
    const more = [...about(row), ...row.controls, ...row.presets]
    if (searchScore({ name: row.name, more }, query) === null) continue
    // The word the name and kind did not have is the one a control or preset answered.
    const lead = `${row.name} ${about(row).join(' ')}`.toLowerCase()
    const word = words.find((entry) => !lead.includes(entry)) ?? words[0]
    const control = row.controls.find((name) => name.toLowerCase().includes(word))
    const preset = row.presets.find((name) => name.toLowerCase().includes(word))
    deep.push({
      row,
      found: control ? { where: 'control', text: control } : { where: 'preset', text: preset ?? '' },
    })
  }
  return { named, deep }
}

/** One of the picker's filters; a plug-in format is a filter by its name. */
export type EffectContext = 'all' | 'piece' | 'recent' | 'starred' | 'builtin' | `format:${string}`

export interface EffectGroup {
  key: string
  label: string
  rows: FoundEffect[]
}

interface EffectResultsInput {
  rows: readonly EffectRow[]
  query: string
  channel: DeviceChannel
  /** "For <channel>": what suits the channel comes first. Off, the rows are under their kinds. */
  forChannel: boolean
  context: EffectContext
  /** Narrow to one kind (its kit name), or null. */
  kind: string | null
  inPiece: ReadonlySet<string>
  starred: ReadonlySet<string>
  recent: readonly string[]
}

/** What the picker shows: the groups of rows, and how many rows each kind has for this search and filter. */
export function effectResults({
  rows,
  query,
  channel,
  forChannel,
  context,
  kind,
  inPiece,
  starred,
  recent,
}: EffectResultsInput): { groups: EffectGroup[]; kinds: ReadonlyMap<string, number>; shown: number } {
  const inContext = rows.filter((row) => {
    switch (context) {
      case 'all':
        return true
      case 'piece':
        return inPiece.has(row.id)
      case 'recent':
        return recent.includes(deviceKey(row.id))
      case 'starred':
        return starred.has(deviceKey(row.id))
      case 'builtin':
        return !row.plugin
      default:
        return row.plugin && pluginFormat(row) === context.slice('format:'.length)
    }
  })
  const found = findEffects(inContext, query)
  const kinds = new Map<string, number>()
  for (const row of [...found.named, ...found.deep.map((entry) => entry.row)]) {
    kinds.set(row.kind, (kinds.get(row.kind) ?? 0) + 1)
  }
  const ofKind = (row: EffectRow) => kind === null || row.kind === kind
  const named = found.named.filter(ofKind).map((row) => ({ row }))
  const deep = found.deep.filter((entry) => ofKind(entry.row))

  const groups: EffectGroup[] = []
  if (forChannel) {
    const order = CHANNEL_FITS[channel]
    const fits = new Set<DeviceCategory>(order)
    const fitting = named.filter((entry) => fits.has(entry.row.category))
    // With nothing typed the kinds come in the table's order (a master's dynamics before its reverbs); a search keeps best first.
    if (queryWords(query).length === 0) {
      fitting.sort((a, b) => order.indexOf(a.row.category) - order.indexOf(b.row.category))
    }
    groups.push(
      { key: 'fits', label: FITS_HEAD[channel], rows: fitting },
      { key: 'rest', label: 'Everything else', rows: named.filter((entry) => !fits.has(entry.row.category)) },
    )
  } else {
    // Under their kinds, in the kit's order, which is the order the rows came in.
    for (const label of new Set(rows.map((row) => row.kind))) {
      groups.push({ key: `kind:${label}`, label, rows: named.filter((entry) => entry.row.kind === label) })
    }
  }
  if (deep.length > 0) {
    const places = new Set(deep.map((entry) => entry.found?.where))
    groups.push({
      key: 'deep',
      label: places.size > 1 ? 'Found in a control or preset' : `Found in a ${[...places][0]}`,
      rows: deep,
    })
  }
  const filled = groups.filter((group) => group.rows.length > 0)
  return { groups: filled, kinds, shown: filled.reduce((count, group) => count + group.rows.length, 0) }
}

/** What the info view says about a group's head in the list. */
function groupInfo(group: EffectGroup, channelLabel: string): string {
  switch (group.key) {
    case 'fits':
      return `The kinds of effect that usually suit ${channelLabel}, listed first while For ${channelLabel} is on. A suggestion, not a rule. The number counts the rows of the group.`
    case 'rest':
      return `Every other effect the search and the chips leave. They work on ${channelLabel} as well, and are only less usual there. The number counts the rows of the group.`
    case 'deep':
      return 'Effects that have the typed word in a control or a preset of theirs, not in their name, kind or maker. Each row says what was found, in front of its kind. The number counts the rows of the group.'
    default:
      return `The effects of one kind, ${group.label}, that the search and the chips leave. The list goes by kind while For ${channelLabel} is off. The number counts the rows of the group.`
  }
}

/** What the info view says about a chip of the first row, by whether it is on. */
function contextInfo(id: EffectContext, on: boolean, counted: boolean): string {
  const number = counted ? ' The number is how many there are.' : ''
  const back = on ? ' It is on: a second press goes back to All.' : ''
  switch (id) {
    case 'all':
      return on
        ? 'On: no chip beside it narrows the list, so it has every effect the search and the kind chips leave. The number is how many effects there are in all.'
        : 'Lists every effect again, in place of the chip beside it that is on. The number is how many effects there are in all.'
    case 'piece':
      return `Narrows the list to effects already on a chain of this piece: the keys, a painted sound, the mic or the master.${number}${back}`
    case 'recent':
      return `Narrows the list to the effects added lately from an Add effect list, as this browser remembers them.${number}${back}`
    case 'starred':
      return `Narrows the list to the effects whose star is on. The star at the start of a row sets it, and this browser remembers it.${number}${back}`
    case 'builtin':
      return `Narrows the list to the effects the app comes with, leaving out the plug-ins found on this machine.${number}${back}`
    default: {
      const format = id.slice('format:'.length)
      return `Narrows the list to the ${format === 'Plug-ins' ? 'plug-ins' : `${format} plug-ins`} the desktop app found on this machine, leaving out the effects the app comes with.${number}${back}`
    }
  }
}

/** A plug-in's format as its chip names it; one the host did not describe is just a plug-in. */
function pluginFormat(row: EffectRow): string {
  return row.format ?? 'Plug-ins'
}

/**
 * The effects on any chain of the piece that is open, by registry id: the
 * keys', every sound's, the mic's and the master's, after what the app pins
 * there itself.
 */
export function effectsInPiece(live: LiveEngine | null): ReadonlySet<string> {
  if (!live) return new Set()
  return new Set([
    ...live.effectIds('instrument'),
    ...live.effectIds('input'),
    ...live.effectIds('master'),
    ...live
      .brushTracks()
      .flatMap((brush) => brush.track.strip.inserts.slice(BRUSH_PINNED_INSERTS).map((device) => device.id)),
  ])
}

// Adding -----------------------------------------------------------------------

/** The id the arrangement knows a chain's owner by, or null when the chain is not in it. */
function scoreOwner(
  arbiter: ReturnType<typeof useMaybeArbiter>,
  host: InsertHost,
  master: InsertHost | null,
): string | null {
  if (!arbiter) return null
  if (host === master) return MASTER_OWNER
  return findStripHost(arbiter.score, host.name) ? host.name : null
}

function contextOf(host: InsertHost): BaseAudioContext | null {
  const nodes = host as { destination?: AudioNode; gainNode?: AudioNode }
  return (nodes.destination ?? nodes.gainNode)?.context ?? null
}

/**
 * Adds an effect to the end of a chain, as the kit's own picker did, on one of
 * its own presets where one is named; on the master that is in front of its
 * limiter, which stays last. A chain that is
 * in the arrangement gets an edit of its document, which the engine then
 * renders: it is saved, and one undo takes it off. The engine only logs a
 * device it could not make, so a chain that has not grown once it is
 * rendered says so here. Any other chain gets the device made and inserted
 * here, which can take a moment (a module to compile, a plug-in to load) and
 * can fail.
 */
function useAddEffect(
  host: InsertHost,
  registry: DeviceRegistry | null,
  onAdd: DeviceChainViewProps['onAdd'] | undefined,
  live: LiveEngine | null,
) {
  const engine = useMaybeEngine()
  const arbiter = useMaybeArbiter()
  const [adding, setAdding] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function add(id: string, preset?: string) {
    if (!registry) return
    setError(null)
    // On one of its own presets where one was picked, else as the effect starts.
    const effect: PatchDevice = { deviceId: id, ...(preset !== undefined ? { preset } : {}) }
    const owner = scoreOwner(arbiter, host, engine?.master ?? null)
    if (arbiter && owner !== null && !onAdd) {
      const index = addedEffectIndex(arbiter.score, owner)
      const before = host.inserts.length
      arbiter.apply({
        type: 'device.add',
        owner,
        device: scoreDeviceFromPatch(freshDeviceId(arbiter, id), effect),
        ...(index !== undefined ? { index } : {}),
      })
      if (!live) return
      await live.whenRendered()
      if (host.inserts.length <= before) {
        const name = registry.get(id)?.name ?? id
        setError(`${name} could not be loaded here, so it makes no sound. Undo takes it out of the piece.`)
      }
      return
    }
    const context = engine?.context ?? contextOf(host)
    if (!context) return
    setAdding(true)
    try {
      const device = await createPatchDevice(registry, context, effect)
      if (onAdd) onAdd(device)
      else host.addInsert(device)
    } catch (failure) {
      const name = registry.get(id)?.name ?? id
      setError(`${name} could not be added: ${failure instanceof Error ? failure.message : String(failure)}`)
    } finally {
      setAdding(false)
    }
  }

  return { add, adding, error }
}

// The cell and its panel ---------------------------------------------------------

interface AddEffectProps {
  host: InsertHost
  registry: DeviceRegistry | null
  channel: DeviceChannel
  /** The channel as the person knows it: Keys, Strokes, Mic, Master. */
  channelLabel: string
  pinned: number
  /** What stands in front of an empty chain, by name: the instrument, the master's reverb. */
  after?: string
  filter: (descriptor: DeviceDescriptor) => boolean
  onAdd?: DeviceChainViewProps['onAdd']
  live: LiveEngine | null
  /** Hearing an effect on the preset picked for it; left out, there is no play cell. */
  preview: EffectPreview | null
  testId: string
}

function AddEffect({
  host,
  registry,
  channel,
  channelLabel,
  pinned,
  after,
  filter,
  onAdd,
  live,
  preview,
  testId,
}: AddEffectProps) {
  const cellRef = useRef<HTMLButtonElement>(null)
  const searchRef = useRef<HTMLInputElement>(null)
  const panelId = useId()
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [forChannel, setForChannel] = useState(true)
  const [context, setContext] = useState<EffectContext>('all')
  const [kind, setKind] = useState<string | null>(null)
  const [cursorId, setCursorId] = useState<string | null>(null)
  // The preset the effect is added on, picked in the pane beside the list; it holds for its own effect only.
  const [picked, setPicked] = useState<{ id: string; preset: string } | null>(null)
  const { starred, recent, prefs } = usePickPrefs()
  const { add, adding, error } = useAddEffect(host, registry, onAdd, live)
  const inserts = useInserts(host)

  // A scan in the desktop app changes what the registry lists; a render of the
  // engine changes what is in the piece.
  const [listed, relist] = useReducer((count: number) => count + 1, 0)
  useEffect(() => registry?.onChange(relist), [registry])
  const rendered = useRenderCount(live)

  const rows = useMemo(
    () => (open && registry ? effectRows(registry.list().filter(filter)) : []),
    [open, registry, filter, listed],
  )
  const inPiece = useMemo(
    () => (open ? effectsInPiece(live) : new Set<string>()),
    // The chain shown is one of them, and tells when it changes.
    [open, live, rendered, inserts],
  )
  const { groups, kinds, shown } = useMemo(
    () => effectResults({ rows, query, channel, forChannel, context, kind, inPiece, starred, recent }),
    [rows, query, channel, forChannel, context, kind, inPiece, starred, recent],
  )
  const flat = groups.flatMap((group) => group.rows)
  const cursorAt = Math.max(0, flat.findIndex((entry) => entry.row.id === cursorId))
  const cursor = flat[cursorAt]?.row ?? null
  const preset = cursor && picked?.id === cursor.id && cursor.presets.includes(picked.preset) ? picked.preset : null
  const canPreview = preview !== null && cursor !== null && effectCanPreview(cursor.id)
  const previewId = cursor && preset !== null ? effectPresetPreviewId(cursor.id, preset) : null
  const playing = previewId !== null && preview?.playingId === previewId
  const rendering = previewId !== null && preview?.renderingId === previewId
  const rowId = (index: number) => `${panelId}-row-${index}`
  const activeId = cursor ? rowId(cursorAt) : undefined
  useRowInView(activeId, open)

  const formats = [...new Set(rows.filter((row) => row.plugin).map(pluginFormat))]
  const kindLabels = [...new Set(rows.map((row) => row.kind))]
  const count = (test: (row: EffectRow) => boolean) => rows.filter(test).length

  const shownInserts = inserts.slice(pinned)
  const last = shownInserts[shownInserts.length - 1]
  const lastName = last ? (registry?.get(last.id)?.name ?? last.id) : after
  // On the master an effect goes in front of the limiter while that is last (`addedEffectIndex`).
  const beforeLimiter = channel === 'master' && last?.id === MASTER_LIMITER
  const place = beforeLimiter ? 'before' : 'after'
  // The same in the words of the info view: short for a row, whole for the cell that adds.
  const landing = beforeLimiter
    ? `the ${channelLabel} chain, in front of its limiter`
    : `the end of the ${channelLabel} chain`
  const landingAt = beforeLimiter
    ? `the ${channelLabel} chain, in front of ${lastName}, which stays the last thing the sound passes`
    : `the end of the ${channelLabel} chain${lastName ? `, after ${lastName}` : ''}`
  const action = cursor
    ? preset !== null
      ? `Add on ${preset} to ${channelLabel}`
      : `Add to ${channelLabel}${lastName ? `, ${place} ${lastName}` : ''}`
    : 'Nothing to add'

  function close() {
    setOpen(false)
  }

  function toggle() {
    if (open) {
      close()
      return
    }
    // Each opening starts from the whole list, with the channel's own first.
    setQuery('')
    setForChannel(true)
    setContext('all')
    setKind(null)
    setCursorId(null)
    setPicked(null)
    setOpen(true)
  }

  function search(value: string) {
    setQuery(value)
    // A new search starts at its best answer.
    setCursorId(null)
  }

  function pick(row: EffectRow, keepOpen: boolean, on: string | null = row === cursor ? preset : null) {
    preview?.stop()
    prefs.noteRecent(deviceKey(row.id))
    if (on !== null) prefs.noteRecent(presetKey(row.id, on))
    void add(row.id, on ?? undefined)
    if (!keepOpen) close()
  }

  const contextChip = (id: EffectContext, label: string, title: string, total?: number) => (
    <Chip
      key={id}
      label={label}
      count={total}
      on={context === id}
      // "All" is what the others fall back to; pressing one that is on goes back to it.
      onClick={() => setContext(context === id ? 'all' : id)}
      title={title}
      testId={`${testId}-context-${id}`}
      info={infoProps(label, contextInfo(id, context === id, total !== undefined))}
    />
  )

  return (
    <div
      className="al-add"
      data-open={open || undefined}
      data-testid={`${testId}-block`}
      {...infoProps(
        'End of the chain',
        beforeLimiter
          ? `Where the ${channelLabel} chain ends, in front of Out. An effect added here goes in front of ${lastName}, which stays the last thing the sound passes, and is heard on ${HEARD_ON[channel]}.`
          : `Where the ${channelLabel} chain ends, in front of Out. An effect added here is the last one the sound passes, and is heard on ${HEARD_ON[channel]}.`,
      )}
    >
      <button
        ref={cellRef}
        type="button"
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? panelId : undefined}
        disabled={!registry || adding}
        onClick={toggle}
        title={`Add an effect to ${landing}: opens a list of every effect, with a search`}
        className="al-add__cell"
        data-testid={testId}
        {...infoProps(
          'Add effect',
          infoText(
            !registry
              ? 'Waits for the audio engine: the effects are listed once it runs.'
              : adding
                ? 'An effect is being made for this chain, which can take a moment: a module to compile, a plug-in to load. The cell works again once it is in.'
                : open
                  ? `Closes the list of effects without adding one to the ${channelLabel} chain.`
                  : `Opens a list of every effect, with a search, to add one to ${landing}. There it is heard on ${HEARD_ON[channel]}.`,
            open && keysLine('Escape'),
          ),
        )}
      >
        <span className="min-w-0 truncate">{adding ? 'Adding…' : 'Add effect'}</span>
        <PlusGlyph />
      </button>
      {error ? (
        <p
          role="alert"
          className="p-1.5 text-[10px] leading-4 text-al-danger"
          data-testid={`${testId}-error`}
          {...infoProps(
            'Could not add',
            'The effect could not be made, so the chain is as it was. After the colon is the reason it gave. The note goes when the next effect is added.',
          )}
        >
          {error}
        </p>
      ) : (
        open && (
          <p
            className="p-1.5 text-[9px] leading-[14px] text-al-dim"
            {...infoProps(
              'Where it lands',
              beforeLimiter
                ? `The effect picked in the list goes to ${landingAt}.`
                : `Marks the place the effect picked in the list goes to: ${landingAt}.`,
            )}
          >
            {beforeLimiter ? `The effect lands before ${lastName}.` : 'The effect lands here.'}
          </p>
        )
      )}
      <PickerPanel
        open={open}
        anchorRef={cellRef}
        onClose={close}
        label={`Add an effect to ${channelLabel}`}
        id={panelId}
        width={PANEL.width}
        height={PANEL.height}
        align="end"
        searchRef={searchRef}
        onType={(char) => search(query + char)}
        onMove={(delta) => {
          const next = flat[cursorStep(cursorAt, delta, flat.length)]
          if (next) setCursorId(next.row.id)
        }}
        onEnter={(keepOpen) => cursor && pick(cursor, keepOpen)}
        testId={`${testId}-panel`}
        info={infoProps(
          'Effects to add',
          `Every effect there is to add to the ${channelLabel} chain: a search and chips on top, the list on the left, and on the right what the row under the cursor is. Escape or a press outside closes it without adding one.`,
        )}
      >
        <PickerSearch
          inputRef={searchRef}
          value={query}
          onChange={search}
          placeholder="Search effects"
          label="Search effects"
          hint="Type a name, a kind, a maker, a control or a preset. Up and down move, return adds."
          shown={shown}
          total={rows.length}
          controls={`${panelId}-list`}
          activeId={activeId}
          testId="pick-search"
          info={infoProps(
            'Search effects',
            infoText(
              'Narrows the list as you type to the effects that have every typed word in their name, kind, maker, controls or presets, and lights the letters it found. A letter typed anywhere in the list lands here.',
              'From here up and down move the cursor in the list, and return adds its row.',
            ),
          )}
        />
        <ChipRow
          label="Which effects"
          info={infoProps(
            'Which effects',
            `Chips that choose which effects are listed. For ${channelLabel} sets their order and hides none. Of the others one is on at a time, and All is what they go back to.`,
          )}
          end={
            formats.length > 0 && (
              <>
                {contextChip('builtin', 'Built in', 'Only the effects the app comes with', count((row) => !row.plugin))}
                {formats.map((format) =>
                  contextChip(
                    `format:${format}`,
                    format,
                    `Only the ${format === 'Plug-ins' ? 'plug-ins' : `${format} plug-ins`} found on this machine`,
                    count((row) => row.plugin && pluginFormat(row) === format),
                  ),
                )}
              </>
            )
          }
        >
          <Chip
            label={`For ${channelLabel}`}
            on={forChannel}
            onClick={() => setForChannel(!forChannel)}
            title={
              forChannel
                ? `What suits ${channelLabel} is listed first, everything else under it. Click to list the effects by kind.`
                : `The effects are listed by kind. Click to put what suits ${channelLabel} first.`
            }
            testId={`${testId}-for`}
            info={infoProps(
              `For ${channelLabel}`,
              forChannel
                ? `On: the kinds of effect that usually suit ${channelLabel} lead the list, with everything else under them. A press lists the effects under their kinds. No effect is hidden either way.`
                : `Off: the effects are listed under their kinds. A press puts the kinds that usually suit ${channelLabel} first, with everything else under them. No effect is hidden either way.`,
            )}
          />
          {contextChip('all', 'All', 'Every effect', rows.length)}
          {contextChip('piece', 'In this piece', 'Only effects already on a chain of this piece', count((row) => inPiece.has(row.id)))}
          {contextChip('recent', 'Recent', 'Only effects added lately', count((row) => recent.includes(deviceKey(row.id))) || undefined)}
          {contextChip('starred', 'Starred', 'Only effects you starred', count((row) => starred.has(deviceKey(row.id))) || undefined)}
        </ChipRow>
        <ChipRow
          label="Kind of effect"
          wrap
          info={infoProps(
            'Kind of effect',
            'A chip for each kind of effect. One that is on narrows the list to its kind, and a second press lists every kind again. The numbers count what the search and the chips above leave of each kind.',
          )}
        >
          {kindLabels.map((label) => {
            const total = kinds.get(label) ?? 0
            return (
              <Chip
                key={label}
                label={SHORT_KIND[label] ?? label}
                count={total}
                on={kind === label}
                disabled={total === 0 && kind !== label}
                onClick={() => setKind(kind === label ? null : label)}
                title={kind === label ? `Only ${label} is listed. Click to list every kind.` : `Only ${label}`}
                testId={`${testId}-kind-${label.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`}
                className="al-pick-chip--kind"
                info={infoProps(
                  label,
                  kind === label
                    ? `Only ${label} is listed now. A second press lists every kind again. The number counts the effects of this kind the search and the chips above leave.`
                    : total === 0
                      ? 'The search and the chips that are on leave no effect of this kind, so there is nothing to narrow the list to.'
                      : `Narrows the list to ${label} alone. The number counts the effects of this kind the search and the chips above leave.`,
                )}
              />
            )
          })}
        </ChipRow>
        <div className="flex min-h-0 flex-1 @max-[479px]:flex-col">
          <div
            id={`${panelId}-list`}
            role="listbox"
            aria-label="Effects"
            // On a panel too narrow for both, the list has the width, and the detail is its name and its action under the list.
            className="al-pick__list w-[320px] shrink-0 border-r border-al-border @max-[479px]:w-auto @max-[479px]:flex-1 @max-[479px]:shrink @max-[479px]:border-r-0"
            data-testid="pick-list"
            data-warm-list=""
            {...infoProps(
              'Effects',
              infoText(
                'Every effect the search and the chips leave, in groups. The cursor marks the row that is shown on the right and that return adds; the arrow keys move it.',
                keysLine('↑ / ↓'),
              ),
            )}
          >
            {groups.map((group) => (
              <div key={group.key} role="group" aria-label={group.label}>
                <PickGroup
                  label={group.label}
                  count={group.rows.length}
                  testId={`pick-group-${group.key}`}
                  info={infoProps(group.label, groupInfo(group, channelLabel))}
                />
                {group.rows.map(({ row, found }) => {
                  const index = flat.findIndex((entry) => entry.row === row)
                  const selected = row === cursor
                  const inChain = shownInserts.some((device) => device.id === row.id)
                  return (
                    <div
                      key={row.id}
                      id={rowId(index)}
                      role="option"
                      aria-selected={selected}
                      title={
                        found
                          ? `${row.name}: found in a ${found.where}, ${found.text}. Click to see it, double-click to add it.`
                          : `${row.name}. Click to see it, double-click to add it.`
                      }
                      onClick={() => setCursorId(row.id)}
                      onDoubleClick={() => pick(row, false)}
                      className={`al-pick__row ${selected ? 'al-pick__row--cursor' : ''}`}
                      data-testid={`pick-row-${row.id}`}
                      data-warm={warmTarget('device', row.id)}
                      {...infoProps(
                        'Effect',
                        infoText(
                          row.description ??
                            (row.plugin
                              ? `A plug-in found on this machine${row.format ? ` (${row.format})` : ''}${row.maker ? `, by ${row.maker}` : ''}.`
                              : `One of the app's own effects, of the kind ${row.kind}.`),
                          inChain
                            ? `Already in the ${channelLabel} chain. A double-click adds a second one ${beforeLimiter ? 'in front of the limiter' : 'at the end'}.`
                            : selected
                              ? `Shown on the right. A double-click adds it to ${landing}.`
                              : `A click shows it on the right, a double-click adds it to ${landing}.`,
                          selected && keysLine('Enter'),
                        ),
                      )}
                    >
                      <StarCell
                        on={starred.has(deviceKey(row.id))}
                        onToggle={() => prefs.toggleStar(deviceKey(row.id))}
                        name={row.name}
                        testId={`pick-star-${row.id}`}
                      />
                      <i
                        aria-hidden="true"
                        className="al-pick__plate"
                        style={DEVICE_SKINS[row.id] ? { background: DEVICE_SKINS[row.id].plate } : undefined}
                        data-testid={`pick-plate-${row.id}`}
                      />
                      <span className="min-w-0 flex-1 truncate px-1.5 text-al-text">
                        <Highlight text={row.name} query={query} />
                      </span>
                      <span className="shrink-0 pr-1.5 text-[9px] text-al-dim">
                        {found && (
                          <span
                            data-testid={`pick-found-${row.id}`}
                            {...infoProps(
                              `Found in a ${found.where}`,
                              `The search found this effect by its ${found.where} ${found.text}, not by its name, kind or maker. A click on the row shows the effect on the right, a double-click adds it.`,
                            )}
                          >
                            <Highlight text={found.text} query={query} />
                            {' · '}
                          </span>
                        )}
                        {row.kind}
                      </span>
                    </div>
                  )
                })}
              </div>
            ))}
            {flat.length === 0 && (
              <p
                className="p-1.5 text-[10px] leading-4 text-al-dim"
                data-testid="pick-empty"
                {...infoProps(
                  'Nothing to list',
                  query.trim()
                    ? context !== 'all' || kind
                      ? 'No effect that the chips leave has what is typed. All, and a second press on a kind that is on, put every effect back in the search.'
                      : 'No effect has every typed word in its name, kind, maker, controls or presets. Fewer letters find more.'
                    : context === 'starred'
                      ? `Starred lists the effects whose star is on, and none ${kind ? `of the kind ${kind} ` : ''}is. The star at the start of a row puts the effect here. Stars are remembered in this browser.`
                      : context === 'recent'
                        ? `Recent lists the effects added lately from an Add effect list, and none ${kind ? `of the kind ${kind} ` : ''}was. Recent picks are remembered in this browser.`
                        : context === 'piece'
                          ? `No chain of this piece has an effect ${kind ? `of the kind ${kind} ` : ''}yet: not the keys, a painted sound, the mic or the master. All lists every effect again.`
                          : 'The chips that are on leave no effect to list. All, and a second press on a kind that is on, bring the others back.',
                )}
              >
                {query.trim()
                  ? `No effect answers “${query.trim()}”${context !== 'all' || kind ? ' under these chips' : ''}.`
                  : context === 'starred'
                    ? 'Nothing starred yet. The star at the left of a row keeps it here.'
                    : context === 'recent'
                      ? 'Nothing added yet. What you add from here shows under Recent.'
                      : context === 'piece'
                        ? 'This piece has no effects yet.'
                        : 'No effects here.'}
              </p>
            )}
            {flat.some((entry) => entry.found) && (
              <p
                className="py-1 pl-[26px] pr-1.5 text-[9px] leading-3 text-al-dim"
                {...infoProps(
                  'Order of the results',
                  'Effects found by name, kind or maker come first, the best match on top. After them come the ones that have the typed word only in a control or a preset, each saying which.',
                )}
              >
                Names first, then controls and presets that match.
              </p>
            )}
          </div>
          <div
            // Under the list on a narrow panel: the picked effect's name and the cell that adds it, which a finger has no return key for.
            className="flex min-w-0 flex-1 flex-col overflow-hidden @max-[479px]:flex-none @max-[479px]:border-t @max-[479px]:border-al-border @max-[479px]:[&>:not(:first-child):not(:last-child)]:hidden"
            data-testid="pick-detail"
            {...infoProps(
              'About the effect',
              cursor
                ? 'What the row under the cursor is, to read before adding it: its kind, what it does, its controls and its presets, one of which can be picked to add it on. Nothing here changes the sound until the effect is added.'
                : 'Describes the row under the cursor. It is empty now, as the search and the chips leave no effect to list.',
            )}
          >
            {cursor && (
              <>
                <div
                  // The head wears the effect's plate: its colour, and the name in the plate's ink.
                  className="flex h-5 shrink-0 items-center justify-between border-b border-al-border bg-al-panel pl-1.5 text-[11px] text-al-text"
                  style={
                    DEVICE_SKINS[cursor.id]
                      ? { background: DEVICE_SKINS[cursor.id].plate, color: DEVICE_SKINS[cursor.id].ink }
                      : undefined
                  }
                  data-testid="pick-detail-head"
                >
                  <span
                    className="min-w-0 truncate"
                    {...infoProps(
                      'Picked effect',
                      'The effect the cursor is on in the list, on the colour of its plate where it has a look of its own: the square on its row is the same colour. The action at the foot of this pane adds this one, as return does.',
                    )}
                  >
                    {cursor.name}
                  </span>
                  <StarCell
                    on={starred.has(deviceKey(cursor.id))}
                    onToggle={() => prefs.toggleStar(deviceKey(cursor.id))}
                    name={cursor.name}
                    testId="pick-detail-star"
                    className={`border-r-0 ${DEVICE_SKINS[cursor.id] ? 'text-inherit' : ''}`}
                  />
                </div>
                <p
                  className="flex h-5 shrink-0 items-center truncate border-b border-al-line px-1.5 text-[10px] text-al-muted"
                  {...infoProps(
                    'Kind',
                    cursor.plugin
                      ? 'Its kind, then its format and its maker where the plug-in host reported them. A plug-in is not built in: the desktop app found it on this machine.'
                      : 'Its kind, one of those the kind chips above narrow the list to, and where it is from: built in says the app comes with it.',
                  )}
                >
                  {cursor.plugin
                    ? [cursor.kind === 'Plug-ins' ? 'Plug-in' : cursor.kind, cursor.format, cursor.maker].filter(Boolean).join(' · ')
                    : `${cursor.kind} · built in`}
                </p>
                {cursor.description && (
                  <p
                    className="shrink-0 border-b border-al-line px-1.5 py-1 text-[10px] leading-4 text-al-muted"
                    title={cursor.description}
                    {...infoProps(
                      'What it does',
                      `What ${cursor.name} does to the sound that passes through it, in the effect's own words. Where three lines cut it short, resting the pointer on it shows the rest.`,
                    )}
                  >
                    <span className="line-clamp-3">{cursor.description}</span>
                  </p>
                )}
                {cursor.controls.length > 0 && (
                  <p
                    className="flex shrink-0 gap-2 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4"
                    title={cursor.controls.join(', ')}
                    {...infoProps(
                      'Controls',
                      `The knobs and switches ${cursor.name} has on its panel once it is in the chain, by name. Typing one of these names in the search finds the effect.`,
                    )}
                  >
                    <span className="w-11 shrink-0 text-al-muted">Controls</span>
                    <span className="line-clamp-2 min-w-0 text-al-text">{cursor.controls.join(', ')}</span>
                  </p>
                )}
                {cursor.presets.length > 0 && (
                  <>
                    <div
                      className="flex h-5 shrink-0 items-stretch border-b border-al-line text-[10px]"
                      {...infoProps(
                        'Presets',
                        `How many presets ${cursor.name} comes with, and the one that is picked. Their names are under this line. A press on a name picks it and adds nothing yet: the play cell plays it, and Add, Return or a double-click on the name puts the effect into the chain on it.`,
                      )}
                    >
                      {canPreview && preview && (
                        <PlayCell
                          playing={playing || rendering}
                          rendering={rendering}
                          disabled={preset === null}
                          onClick={() => {
                            if (preset === null) return
                            if (playing || rendering) preview.stop()
                            else preview.play(effectPresetPatch(cursor, preset))
                          }}
                          label={
                            preset === null
                              ? 'Play the picked preset'
                              : playing || rendering
                                ? `Stop ${preset}`
                                : `Play ${preset}`
                          }
                          title={
                            preset === null
                              ? 'Pick a preset under this line to hear it'
                              : playing || rendering
                                ? 'Stop'
                                : `Hear ${cursor.name} on ${preset} for a few seconds, without adding it`
                          }
                          testId="pick-preset-play"
                          info={
                            preset === null
                              ? `Plays the preset picked under this line, before the effect is added. None is picked, so there is nothing to play: press a name first.`
                              : rendering
                                ? 'Calls the preview off while it is still being rendered.'
                                : playing
                                  ? 'Stops the preview. Nothing else changes.'
                                  : `Plays a few seconds through ${cursor.name} on ${preset} beside the session, without adding it: on the picked sound in the Strokes channel, else on a dry electric piano.`
                          }
                        />
                      )}
                      <p className="flex min-w-0 flex-1 items-center gap-2 px-1.5">
                        <span className="w-11 shrink-0 text-al-muted">Presets</span>
                        <span className="shrink-0 font-mono text-al-text">{cursor.presets.length}</span>
                        <span className="min-w-0 truncate text-al-dim" data-testid="pick-preset-picked">
                          {preset !== null ? `${preset} picked, not added yet` : 'press one to pick it, twice to add'}
                        </span>
                      </p>
                    </div>
                    <ul
                      className="flex min-h-0 flex-wrap content-start gap-[3px] overflow-y-auto px-1.5 py-[3px]"
                      aria-label={`Presets of ${cursor.name}`}
                      data-testid="pick-presets"
                      {...infoProps(
                        'Preset names',
                        `The presets ${cursor.name} comes with. A press picks one and adds nothing yet, so it can be heard first; Add, Return or a double-click on the name then puts the effect into the chain on it. A second press lets the preset go again. Typing one of these names in the search finds the effect.`,
                      )}
                    >
                      {cursor.presets.map((name) => {
                        const on = name === preset
                        return (
                          <li key={name} className="flex">
                            <button
                              type="button"
                              aria-pressed={on}
                              onClick={() => setPicked(on ? null : { id: cursor.id, preset: name })}
                              onDoubleClick={() => pick(cursor, false, name)}
                              onKeyDown={(event) => {
                                // Return adds, as it does from the list: on this preset, whether or not it was picked.
                                if (event.key !== 'Enter') return
                                event.preventDefault()
                                event.stopPropagation()
                                pick(cursor, event.shiftKey, name)
                              }}
                              title={
                                on
                                  ? `${name} is picked and not added yet: Add or a double-click adds ${cursor.name} on it. Click to let it go.`
                                  : `${name}: click to pick it and hear it first, double-click to add ${cursor.name} on it at once`
                              }
                              className="al-tag"
                              data-testid={`pick-preset-${presetSlug(name)}`}
                              {...infoProps(
                                'Preset',
                                on
                                  ? `Picked, and nothing is added yet. Add, Return or a double-click puts ${cursor.name} into the chain on ${name}, every knob where the preset puts it. A second press lets the preset go, and the effect is added as it starts.`
                                  : `A press picks ${name} and adds nothing yet: the play cell then plays it, and Add puts ${cursor.name} into the chain on it. A double-click, or Return with the focus here, adds the effect on it at once. Once it is in the chain, the preset cell on the effect steps through the others.`,
                              )}
                            >
                              {name}
                            </button>
                          </li>
                        )
                      })}
                    </ul>
                  </>
                )}
              </>
            )}
            <div className="mt-auto flex shrink-0 flex-col">
              <ActionCell
                onClick={() => cursor && pick(cursor, false)}
                disabled={!cursor}
                title={
                  cursor
                    ? `Add ${cursor.name}${preset !== null ? ` on ${preset}` : ''} to ${landing} and close this`
                    : 'Nothing is picked'
                }
                testId="pick-action"
                info={infoProps(
                  `Add to ${channelLabel}`,
                  cursor
                    ? infoText(
                        `Adds ${cursor.name}${preset !== null ? `, on its preset ${preset},` : ''} to ${landingAt}, and closes the list. There it is heard on ${HEARD_ON[channel]}.`,
                        keysLine('Enter'),
                      )
                    : 'Nothing to add: the search and the chips leave no effect in the list.',
                )}
              >
                {action}
              </ActionCell>
              <p
                className="flex h-5 items-center gap-[5px] px-1.5 text-[9px] text-al-dim @max-[479px]:hidden"
                {...infoProps(
                  'Add and keep open',
                  infoText(
                    'Adds the effect under the cursor and leaves the list open, to add several one after another. Return alone adds it and closes the list.',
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
    </div>
  )
}

interface EffectChainProps
  extends Pick<DeviceChainViewProps, 'strip' | 'pinned' | 'filter' | 'onRemove' | 'onAdd' | 'panelProps'> {
  /** Null only where the chain is drawn without the engine at hand. */
  live: LiveEngine | null
  /** Hearing an effect on one of its presets before it is loaded; left out, the preset rows have no play cell. */
  preview?: EffectPreview | null
  channel: DeviceChannel
  channelLabel: string
  /** What stands in front of the chain, by name, for the picker's action. */
  after?: string
  /** The chain's test id; the Add effect cell is `<id>-add`. */
  'data-testid': string
}

/**
 * A channel's effects and, after them, the Add effect cell: the kit draws the
 * devices, and the picker stands where the kit's own drop-down was.
 */
export default function EffectChain({
  strip,
  pinned = 0,
  filter = isInsertDevice,
  onRemove,
  onAdd,
  panelProps,
  live,
  preview = null,
  channel,
  channelLabel,
  after,
  'data-testid': testId,
}: EffectChainProps) {
  const host = resolveInsertHost(strip)
  const engine = useMaybeEngine()
  const inserts = useInserts(host)
  const registry = engine?.devices ?? null
  return (
    <>
      <DeviceChainView
        strip={strip}
        pinned={pinned}
        filter={filter}
        onRemove={onRemove}
        onAdd={onAdd}
        panelProps={panelProps}
        // Each effect's presets in a cell of their own on it, in the place of the kit's list of names.
        presetPicker={(device, index) => (
          <EffectPresets
            device={device}
            registry={registry}
            channelLabel={channelLabel}
            preview={preview}
            testId={`${testId}-device-${index}-presets`}
          />
        )}
        skin={deviceSkin}
        showAdd={false}
        className="shrink-0"
        data-testid={testId}
      />
      {/* The kit joins its devices; the cell after the last of them gets the same connector. */}
      {inserts.length > Math.max(0, Math.floor(pinned)) && <Flow kind="audio" />}
      <AddEffect
        host={host}
        registry={registry}
        channel={channel}
        channelLabel={channelLabel}
        pinned={Math.max(0, Math.floor(pinned))}
        after={after}
        filter={filter}
        onAdd={onAdd}
        live={live}
        preview={preview}
        testId={`${testId}-add`}
      />
    </>
  )
}
