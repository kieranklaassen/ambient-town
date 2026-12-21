import {
  useEffect,
  useId,
  useImperativeHandle,
  useLayoutEffect,
  useMemo,
  useReducer,
  useRef,
  useState,
  type DragEvent,
  type RefObject,
} from 'react'

import {
  MASTER_OWNER,
  createPatchDevice,
  findDevice,
  findStripHost,
  hasPreset,
  scoreDeviceFromPatch,
  type Device,
  type DeviceCategory,
  type DeviceDescriptor,
  type DeviceRegistry,
  type PatchDevice,
} from '@kieranklaassen/live-mix'
import { isNativeDeviceDescriptor } from '@kieranklaassen/live-mix/native'
import {
  chainDropIndex,
  DEVICE_SKINS,
  DeviceChainView,
  type DeviceChainViewProps,
  deviceSkin,
  groupDevices,
  infoProps,
  infoText,
  type InsertHost,
  isInsertDevice,
  NamedChip,
  resolveInsertHost,
  Star,
  useInserts,
  useMaybeArbiter,
  useMaybeEngine,
} from '@kieranklaassen/live-mix/react'

import { MASTER_LIMITER, addedEffectIndex, freshDeviceId } from '@/audio/arrangement-score'
import { deviceWords } from '@/audio/device-words'
import type { ChainPatch } from '@/audio/factory'
import { BRUSH_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import { ownKey } from '@/audio/own-key'
import { AddModes, ChainGlyph, ChainPanel, useRecentChains, type AddMode } from './chain-picker'
import ChipLines from './chip-lines'
import type { DeviceChannel } from './device-strip'
import { carriesEffect, readEffectDragData } from './effect-drag'
import { Matched, PlayCell } from './browser-list'
import SavePresetCell from './effect-preset-save'
import EffectPresets, {
  effectCanPreview,
  effectPresetPatch,
  effectPresetPreviewId,
  type EffectPreview,
} from './effect-presets'
import { keyLine, keysLine } from './info-keys'
import { useKnobLfo } from './knob-lfo-menu'
import { shortcutLabel } from './keymap'
import { presetSlug } from './instrument-presets'
import type { MadeEffectPreset } from './made-library'
import { deviceKey, presetKey } from './pick-prefs'
import { queryWords, searchRows, searchScore } from './pick-search'
import {
  ActionCell,
  Chip,
  ChipRow,
  Keycap,
  PickGroup,
  PickerPanel,
  PickerSearch,
  PlusGlyph,
  StarCell,
  cursorStep,
  focusCell,
  useRowInView,
} from './picker'
import { effectOnPreset, savedPresetNamed, useSavedEffectPresets } from './saved-effect-presets'
import { useUprightPlates } from './upright-plates'
import { usePickPrefs } from './use-pick-prefs'
import { useRenderCount } from './use-render-count'
import { warmTarget } from './warm-intent'

// The end of every channel's chain: the Add effect cell and the picker it
// opens. The picker searches every effect the registry lists (the library's
// own and, in the desktop app, the plug-ins its host found), puts the ones
// that suit the channel first, and adds the row under the cursor the way the
// kit's own picker did: as an edit of the arrangement where the chain is in
// it (saved, undoable), which every channel's is, the live input's too.
//
// The same picker swaps an effect that is loaded for another: the swap cell
// among an effect's tools opens it aimed at that effect, and the row picked
// takes the effect's place in the chain as one edit. And the chain takes an
// effect dragged out of the browser, in the gap the kit's marker stands in.
//
// The end of a chain adds whole chains as well: a second cell beside Add
// effect opens the same panel on a list of chains (`chain-picker.tsx`), and a
// row at the panel's head goes from one list to the other. A chain picked
// there is added after the effects the channel has, as one edit.

/**
 * The kinds of effect that suit each channel: what "For Keys" and the others
 * put in the first group of results. It is a nudge, not a rule: everything
 * else is still listed under it. Keys and Strokes are sources, so they get
 * what colours a sound; the Mic gets what cleans and tames one first, then an amplifier;
 * the Master gets what is put on a whole mix. Every kind of effect fits at
 * least one channel.
 */
export const CHANNEL_FITS: Record<DeviceChannel, readonly DeviceCategory[]> = {
  instrument: ['reverb', 'delay', 'modulation', 'texture', 'pitch', 'drive'],
  sound: ['reverb', 'delay', 'modulation', 'texture', 'pitch', 'drive'],
  input: ['repair', 'dynamics', 'eq', 'drive', 'reverb', 'delay'],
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

const PANEL = { width: 680, height: 488 } as const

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
  /** Its controls and presets by name: the presets the person saved first, then the ones it came with. */
  controls: readonly string[]
  presets: readonly string[]
  /** How many of those presets, from the first, are the person's own. */
  yours: number
}

/** The effects of a registry list, in the kit's menu order, each with the presets the person saved for it. */
export function effectRows(
  descriptors: readonly DeviceDescriptor[],
  saved: readonly MadeEffectPreset[] = [],
): EffectRow[] {
  return groupDevices(descriptors).flatMap((group) =>
    group.devices.map((descriptor) => {
      const native = isNativeDeviceDescriptor(descriptor) ? descriptor.plugin : null
      const mine = saved.filter((preset) => preset.deviceId === descriptor.id).map((preset) => preset.name)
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
        presets: [...mine, ...Object.keys(descriptor.presets ?? {})],
        yours: mine.length,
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
    rows.map((row) => ({ name: row.name, more: about(row), words: deviceWords(row.id), row })),
    query,
  ).map((entry) => entry.row)
  const taken = new Set(named)
  const words = queryWords(query)
  const deep: FoundEffect[] = []
  for (const row of rows) {
    if (taken.has(row)) continue
    const more = [...about(row), ...row.controls, ...row.presets]
    if (searchScore({ name: row.name, more, words: deviceWords(row.id) }, query) === null) continue
    // The words the name and kind did not have are the ones a control or preset answered. The one
    // that holds the most of them is named: "dark infinite" was found by the preset of that name,
    // not by the first that has "dark". Of two that hold as many, a control leads, then the earlier.
    const lead = `${row.name} ${about(row).join(' ')}`.toLowerCase()
    const left = words.filter((entry) => !lead.includes(entry))
    const asked = left.length > 0 ? left : words.slice(0, 1)
    const holds = (name: string) => asked.filter((entry) => name.toLowerCase().includes(entry)).length
    const best = (names: readonly string[]) =>
      names.reduce<{ text: string; held: number } | null>((kept, name) => {
        const held = holds(name)
        return held > (kept?.held ?? 0) ? { text: name, held } : kept
      }, null)
    const control = best(row.controls)
    const preset = best(row.presets)
    deep.push({
      row,
      found:
        control && control.held >= (preset?.held ?? 0)
          ? { where: 'control', text: control.text }
          : { where: 'preset', text: preset?.text ?? '' },
    })
  }
  return { named, deep }
}

/** One of the picker's filters; a plug-in format is a filter by its name. */
export type EffectContext = 'all' | 'piece' | 'recent' | 'starred' | 'builtin' | `format:${string}`

/** The filters that leave a handful of effects of many kinds. */
const PICKED_FEW: ReadonlySet<EffectContext> = new Set<EffectContext>(['piece', 'recent', 'starred'])

export interface EffectGroup {
  key: string
  label: string
  rows: FoundEffect[]
  /** A kind that usually suits the channel, which leads the list. */
  fits?: boolean
}

interface EffectResultsInput {
  rows: readonly EffectRow[]
  query: string
  channel: DeviceChannel
  /** "For <channel>": what suits the channel comes first. Off, the kinds are in the kit's order. */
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
  const order = CHANNEL_FITS[channel]
  const fits = new Set<DeviceCategory>(order)
  const kindsOf = (from: readonly EffectRow[]) => new Set(from.map((row) => row.kind))
  if (forChannel && queryWords(query).length === 0 && !PICKED_FEW.has(context)) {
    // With nothing typed the whole list is read down kind by kind: the ones that suit the channel in the table's
    // order (a master's dynamics before its reverbs), then the others in the kit's.
    const place = (row: EffectRow) => (fits.has(row.category) ? order.indexOf(row.category) : order.length)
    for (const label of kindsOf([...rows].sort((a, b) => place(a) - place(b)))) {
      const own = named.filter((entry) => entry.row.kind === label)
      groups.push({ key: `kind:${label}`, label, rows: own, fits: own.some((entry) => fits.has(entry.row.category)) })
    }
  } else if (forChannel) {
    // A search keeps best first, and the few that are in the piece, recent or starred need no head for each kind.
    const fitting = named.filter((entry) => fits.has(entry.row.category))
    groups.push(
      { key: 'fits', label: FITS_HEAD[channel], rows: fitting },
      { key: 'rest', label: 'Everything else', rows: named.filter((entry) => !fits.has(entry.row.category)) },
    )
  } else {
    // Under their kinds, in the kit's order, which is the order the rows came in.
    for (const label of kindsOf(rows)) {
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
      return `The effects of one kind, ${group.label}, that the search and the chips leave.${group.fits ? ` It is one of the kinds that usually suit ${channelLabel}, which come first while For ${channelLabel} is on.` : ''}`
  }
}

/** What the info view says about a chip of the first row, by whether it is on. */
function contextInfo(id: EffectContext, on: boolean, counted: boolean): string {
  const number = counted ? ' The number is how many there are.' : ''
  const back = on ? ' It is on: a second press goes back to All.' : ''
  switch (id) {
    case 'all':
      return on
        ? 'On: no chip beside it narrows the list, so it has every effect the search and the kind chips leave.'
        : 'Lists every effect again, in place of the chip beside it that is on.'
    case 'piece':
      return `Narrows the list to effects already on a chain of this piece: the keys, a painted sound, the mic or the master.${number}${back}`
    case 'recent':
      return `Narrows the list to the effects added lately from an Add effect list, as this browser remembers them.${number}${back}`
    case 'starred':
      return `Narrows the list to the effects whose star is on. The star at the end of a row sets it, and this browser remembers it.${number}${back}`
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
    ...live.channelBuses().flatMap(({ bus }) => bus.strip.inserts.map((device) => device.id)),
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

/** How many of the inserts the app pins in front of a chain the arrangement holds: a sound's trim is in it. */
function pinnedInScore(arbiter: NonNullable<ReturnType<typeof useMaybeArbiter>>, host: InsertHost, pinned: number): number {
  return host.inserts.slice(0, pinned).filter((device) => arbiter.deviceIdFor(device) !== undefined).length
}

/**
 * Adds an effect to a chain, as the kit's own picker did, on one of its own
 * presets or on given knob values where it carries them; and puts an effect
 * in the place of one that is there. Left without a place, an added effect
 * goes to the end, which on the master is in front of its limiter, which
 * stays last; `at` is a place among the effects shown (a drop between two).
 * A chain that is in the arrangement gets an edit of its document, which the
 * engine then renders: it is saved, and one undo takes it back. The engine
 * only logs a device it could not make, so a chain that is not as asked once
 * it is rendered says so here. Any other chain gets the device made and
 * inserted here, which can take a moment (a module to compile, a plug-in to
 * load) and can fail.
 */
function useAddEffect(
  host: InsertHost,
  registry: DeviceRegistry | null,
  onAdd: DeviceChainViewProps['onAdd'] | undefined,
  live: LiveEngine | null,
  pinned: number,
) {
  const engine = useMaybeEngine()
  const arbiter = useMaybeArbiter()
  const [adding, setAdding] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function add(effect: PatchDevice, at?: number) {
    if (!registry) return
    setError(null)
    const id = effect.deviceId
    const owner = scoreOwner(arbiter, host, engine?.master ?? null)
    if (arbiter && owner !== null && !onAdd) {
      const index =
        at === undefined ? addedEffectIndex(arbiter.score, owner) : pinnedInScore(arbiter, host, pinned) + at
      const fresh = scoreDeviceFromPatch(freshDeviceId(arbiter.score, id), effect)
      arbiter.apply({ type: 'device.add', owner, device: fresh, ...(index !== undefined ? { index } : {}) })
      if (!live) return
      await live.whenRendered()
      // Undone while it was being made, it is in no piece to be missing from. The chain is not
      // counted for it: another effect may have come or gone while this one was made.
      if (!live.deviceInGraph(fresh.id) && findDevice(arbiter.score, fresh.id)) {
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
      else {
        // The chain only adds at its end: what stands after the place steps out and back in behind it.
        const tail = at === undefined ? [] : host.inserts.slice(pinned + at)
        for (const after of tail) host.removeInsert(after)
        host.addInsert(device)
        for (const after of tail) host.addInsert(after)
      }
    } catch (failure) {
      const name = registry.get(id)?.name ?? id
      setError(`${name} could not be added: ${failure instanceof Error ? failure.message : String(failure)}`)
    } finally {
      setAdding(false)
    }
  }

  /** Puts `effect` where `old` stands in the chain: the swap cell on a loaded effect. */
  async function replace(old: Device, effect: PatchDevice) {
    if (!registry) return
    setError(null)
    const id = effect.deviceId
    const name = registry.get(id)?.name ?? id
    const place = host.inserts.indexOf(old)
    if (place < 0) return
    const scored = arbiter?.deviceIdFor(old)
    if (arbiter && scored !== undefined) {
      // One edit: the new effect takes the place, and one undo brings the old one back as it was.
      const fresh = scoreDeviceFromPatch(freshDeviceId(arbiter.score, id), effect)
      arbiter.apply({ type: 'device.replace', id: scored, device: fresh })
      if (!live) return
      await live.whenRendered()
      // Undone while it was being made, the old one is back and nothing is missing. The place is
      // not looked at for it: it is another once an effect in front of it has come or gone.
      if (!live.deviceInGraph(fresh.id) && findDevice(arbiter.score, fresh.id)) {
        setError(`${name} could not be loaded here, so it makes no sound. Undo brings back what it took the place of.`)
      }
      return
    }
    const context = engine?.context ?? contextOf(host)
    if (!context) return
    setAdding(true)
    try {
      const device = await createPatchDevice(registry, context, effect)
      const at = host.inserts.indexOf(old)
      if (at < 0) {
        device.dispose()
        return
      }
      const tail = host.inserts.slice(at + 1)
      for (const after of tail) host.removeInsert(after)
      host.removeInsert(old)
      old.dispose()
      host.addInsert(device)
      for (const after of tail) host.addInsert(after)
    } catch (failure) {
      setError(`${name} could not be swapped in: ${failure instanceof Error ? failure.message : String(failure)}`)
    } finally {
      setAdding(false)
    }
  }

  // A whole chain goes into the arrangement as one edit, so only a chain that is in it takes one.
  const chainable = live !== null && registry !== null && !onAdd && scoreOwner(arbiter, host, engine?.master ?? null) !== null

  /**
   * Adds a whole chain after the effects there are, in its own order, where
   * `add` would put one effect: on the master in front of the limiter. One
   * edit of the arrangement, so one undo takes the chain out again.
   */
  async function addChain(chain: ChainPatch) {
    const owner = scoreOwner(arbiter, host, engine?.master ?? null)
    if (!live || owner === null) return
    setError(null)
    try {
      await live.addChainTo(owner, chain)
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
    }
  }

  return { add, replace, addChain, chainable, adding, error }
}

// The cell and its panel ---------------------------------------------------------

/** What a chain asks of its picker from outside the Add effect cell. */
export interface EffectPickerHandle {
  /** Opens the picker aimed at an effect of the chain, hung off the cell that asked. A second ask for the same effect closes it. */
  swap: (device: Device, anchor: HTMLElement) => void
  /**
   * Adds an effect at a place among the effects shown, or left without one at
   * the chain's usual end: what a drop does. One of the person's own presets
   * lands by its knob values alone, so Recent is told its name here.
   */
  add: (effect: PatchDevice, at?: number, preset?: string) => void
}

/** The picker's words for what it does with the row picked: it adds one, or swaps one in for the effect it is aimed at. */
interface Wording {
  it: string
  its: string
  ing: string
  does: string
  done: string
  Do: string
  /** What a press that only picks leaves alone. */
  nothing: string
}

const ADDS: Wording = {
  it: 'add it',
  its: 'adds it',
  ing: 'adding it',
  does: 'adds',
  done: 'added',
  Do: 'Add',
  nothing: 'adds nothing yet',
}

const SWAPS: Wording = {
  it: 'swap it in',
  its: 'swaps it in',
  ing: 'swapping it in',
  does: 'swaps in',
  done: 'swapped in',
  Do: 'Swap',
  nothing: 'changes nothing yet',
}

interface AddEffectProps {
  /** The chain's way to the picker: its swap cells and what is dropped on it. */
  handle: RefObject<EffectPickerHandle | null>
  /** Told which effect the picker is open to swap, and null when it no longer is: its swap cell is lit meanwhile. */
  onSwapping: (device: Device | null) => void
  /** An effect dragged from the browser is over the cell: let go, it lands where the cell adds. */
  receiving: boolean
  host: InsertHost
  registry: DeviceRegistry | null
  channel: DeviceChannel
  /** The channel as the person knows it: Keys, Strokes, Mic, Master. */
  channelLabel: string
  pinned: number
  /** What stands in front of an empty chain, by name: the instrument. */
  after?: string
  filter: (descriptor: DeviceDescriptor) => boolean
  onAdd?: DeviceChainViewProps['onAdd']
  live: LiveEngine | null
  /** Hearing an effect on the preset picked for it; left out, there is no play cell. */
  preview: EffectPreview | null
  testId: string
}

/** A recent pick that is a device: an effect, or an instrument the chain's own filter leaves out. */
const DEVICE_KEY = deviceKey('')
/** How many starred effects, how many recent ones and how many recent chains the end of a chain names. */
const QUICK_PICKS = 5

/** What one of the two buttons adds. In a place too narrow for both words the stylesheet leaves the second, beside the button's sign. */
function AddWords({ what }: { what: 'effect' | 'chain' }) {
  return (
    <span>
      <span className="al-add__verb">Add </span>
      <span className="al-add__what">{what}</span>
    </span>
  )
}

function AddEffect({
  handle,
  onSwapping,
  receiving,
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
  const chainCellRef = useRef<HTMLButtonElement>(null)
  const actsRef = useRef<HTMLDivElement>(null)
  // The cell the panel hangs off: the Add effect cell, the Add chain cell, or the swap cell of the effect it is aimed at.
  const anchorRef = useRef<HTMLElement | null>(null)
  const searchRef = useRef<HTMLInputElement>(null)
  const panelId = useId()
  const [open, setOpen] = useState(false)
  // What the list holds while it adds: single effects, or whole chains. A swap is always for one effect.
  const [mode, setMode] = useState<AddMode>('effect')
  // Counts the openings: the list of chains starts each one from its whole list, as the effects do.
  const [opening, setOpening] = useState(0)
  // The list was swapped for the other while open, by the row at its head.
  const swappedRef = useRef(false)
  // The effect the row picked takes the place of; null, the row is added at the end.
  const [target, setTarget] = useState<Device | null>(null)
  const [query, setQuery] = useState('')
  const [forChannel, setForChannel] = useState(true)
  const [context, setContext] = useState<EffectContext>('all')
  const [kind, setKind] = useState<string | null>(null)
  const [cursorId, setCursorId] = useState<string | null>(null)
  // The preset the effect is added on, picked in the pane beside the list; it holds for its own effect only.
  const [picked, setPicked] = useState<{ id: string; preset: string } | null>(null)
  const { starred, recent, prefs } = usePickPrefs()
  const { add, replace, addChain, chainable, adding, error } = useAddEffect(host, registry, onAdd, live, pinned)
  const inserts = useInserts(host)

  // A scan in the desktop app changes what the registry lists; a render of the
  // engine changes what is in the piece.
  const [listed, relist] = useReducer((count: number) => count + 1, 0)
  useEffect(() => registry?.onChange(relist), [registry])
  const rendered = useRenderCount(live)

  const saved = useSavedEffectPresets()
  const rows = useMemo(
    () => (open && registry ? effectRows(registry.list().filter(filter), saved.all) : []),
    [open, registry, filter, listed, saved.all],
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
  // The starred effects and the ones added lately, a press each, where the end of the chain has the
  // room to name them. A starred one is not named again among the recent.
  const quick = useMemo(() => {
    const named = (keys: Iterable<string>, but: readonly DeviceDescriptor[] = []) => {
      const found: DeviceDescriptor[] = []
      for (const key of registry ? keys : []) {
        if (!key.startsWith(DEVICE_KEY)) continue
        const descriptor = registry?.get(key.slice(DEVICE_KEY.length))
        if (descriptor && filter(descriptor) && !found.includes(descriptor) && !but.includes(descriptor)) found.push(descriptor)
        if (found.length === QUICK_PICKS) break
      }
      return found
    }
    const stars = named(starred).sort((a, b) => a.name.localeCompare(b.name))
    return { starred: stars, recent: named(recent, stars) }
  }, [registry, starred, recent, filter, listed])
  // The chains added or loaded lately, a press each beside them.
  const quickChains = useRecentChains(recent, chainable ? QUICK_PICKS : 0)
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
  // The kinds stand beside the list in the order it has them, so the one is found where the other is.
  const kindLabels = useMemo(() => {
    const all = effectResults({ rows, query: '', channel, forChannel, context: 'all', kind: null, inPiece, starred, recent })
    return all.groups.map((group) => group.label)
  }, [rows, channel, forChannel, inPiece, starred, recent])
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
  // Aimed at an effect, the picker swaps: its words say so, and the place is that effect's.
  const targetName = target ? (registry?.get(target.id)?.name ?? target.id) : null
  const words = target ? SWAPS : ADDS
  const adds = open && target === null
  // Which of the two lists is open to add from: a chain's own way in is the Add chain cell.
  const addsEffect = adds && mode === 'effect'
  const addsChain = adds && mode === 'chain'
  // One line over the path says where what is picked in the list goes, or what is held over the place. An empty chain needs none: the two buttons on the path say it.
  const caption = adds
    ? { title: 'Where it lands', says: beforeLimiter ? `The ${mode} lands before ${lastName}.` : `The ${mode} lands here.` }
    : receiving
      ? { title: 'Let go here', says: 'Let go to add it here.' }
      : null
  const puts = target ? `puts it in the place of ${targetName}` : `adds it to ${landing}`
  const action = cursor
    ? target
      ? preset !== null
        ? `Swap in on ${preset} for ${targetName}`
        : `Swap in for ${targetName}`
      : preset !== null
        ? `Add on ${preset} to ${channelLabel}`
        : lastName ? `Add ${place} ${lastName}` : `Add to ${channelLabel}`
    : target
      ? 'Nothing to swap in'
      : 'Nothing to add'

  function close() {
    setOpen(false)
    if (target) {
      setTarget(null)
      onSwapping(null)
    }
  }

  function openFor(next: Device | null, anchor: HTMLElement | null, holds: AddMode = 'effect') {
    // Each opening starts from the whole list, with the channel's own first.
    setMode(holds)
    setOpening((count) => count + 1)
    setQuery('')
    setForChannel(true)
    setContext('all')
    setKind(null)
    setCursorId(null)
    setPicked(null)
    anchorRef.current = anchor
    setTarget(next)
    onSwapping(next)
    setOpen(true)
  }

  function toggle(holds: AddMode = 'effect') {
    if (adds && mode === holds) close()
    else openFor(null, holds === 'chain' ? chainCellRef.current : cellRef.current, holds)
  }

  /** From one list to the other with the panel open: it hangs off the cell of the list it now holds. */
  function hold(next: AddMode) {
    if (next === mode) return
    preview?.stop()
    anchorRef.current = next === 'chain' ? chainCellRef.current : cellRef.current
    swappedRef.current = true
    setMode(next)
  }

  // The keys go to that cell before the other list takes them: a list gives them back to where they
  // were as it opened, and the list that closes would hand them to the cell it hung off.
  useLayoutEffect(() => {
    if (!swappedRef.current) return
    swappedRef.current = false
    focusCell(anchorRef.current)
  }, [mode])

  function pickChain(chain: ChainPatch, keepOpen: boolean) {
    preview?.stop()
    void addChain(chain)
    if (!keepOpen) close()
  }

  const modes = chainable && <AddModes mode={mode} onChange={hold} channelLabel={channelLabel} testId={testId} />

  useImperativeHandle(handle, () => ({
    swap: (device, anchor) => {
      if (open && target === device) close()
      else openFor(device, anchor)
    },
    add: (effect, at, preset = effect.preset) => {
      // What was being heard off to the side stops: the dropped effect is heard on the session instead.
      preview?.stop()
      prefs.noteRecent(deviceKey(effect.deviceId))
      if (preset !== undefined) prefs.noteRecent(presetKey(effect.deviceId, preset))
      void add(effect, at)
    },
  }))

  // The effect it was aimed at left the chain (an undo, the agent): there is no place to swap into.
  const gone = open && target !== null && !inserts.includes(target)
  useEffect(() => {
    if (gone) close()
  })

  function search(value: string) {
    setQuery(value)
    // A new search starts at its best answer.
    setCursorId(null)
  }

  function pick(row: EffectRow, keepOpen: boolean, on: string | null = row === cursor ? preset : null) {
    preview?.stop()
    prefs.noteRecent(deviceKey(row.id))
    if (on !== null) prefs.noteRecent(presetKey(row.id, on))
    // One of the person's own presets goes into the piece as its knob values, never by its name.
    const effect = effectOnPreset(saved.all, row.id, on)
    if (target) {
      // The cell the list hangs off goes with the old effect: the keys go on to the same cell of the new one.
      const item = anchorRef.current?.closest<HTMLElement>('.lm-chain__item') ?? null
      const at = item?.parentElement ? chainItems(item.parentElement).indexOf(item) : -1
      const chain = item?.parentElement ?? null
      // The one place is taken: there is nothing to keep the list open for.
      void replace(target, effect).then(() => {
        if (item && chain && at >= 0) focusSwapped(chain, at, item)
      })
      close()
      return
    }
    void add(effect)
    if (!keepOpen) close()
  }

  const contextChip = (id: EffectContext, label: string, title: string, total?: number) => (
    <Chip
      key={id}
      label={label}
      count={total}
      on={context === id}
      neutral={id === 'all'}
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
      data-open={addsEffect || undefined}
      data-receiving={receiving || undefined}
      data-testid={`${testId}-block`}
      {...infoProps(
        'End of the chain',
        beforeLimiter
          ? `Where the ${channelLabel} chain ends, in front of Out. An effect${chainable ? ' or a chain' : ''} added here goes in front of ${lastName}, which stays the last thing the sound passes, and is heard on ${HEARD_ON[channel]}.`
          : last
            ? `Where the ${channelLabel} chain ends, in front of Out. An effect${chainable ? ' or a chain' : ''} added here is the last the sound passes, and is heard on ${HEARD_ON[channel]}.`
            : `Nothing stands in the ${channelLabel} chain, so the sound goes through to Out as it is. An effect${chainable ? ' or a chain' : ''} added here, or an effect dragged here from the browser, is heard on ${HEARD_ON[channel]}.`,
      )}
    >
      {error ? (
        <p
          role="alert"
          className="al-add__says"
          data-tone="danger"
          title={error}
          data-testid={`${testId}-error`}
          {...infoProps(
            'Could not add',
            'What went wrong with the last effect or chain added here, in its own words. The note goes when the next one is added.',
          )}
        >
          {error}
        </p>
      ) : (
        caption && (
          <p
            className="al-add__says"
            data-testid={`${testId}-says`}
            {...infoProps(
              caption.title,
              adds
                ? beforeLimiter
                  ? `The ${mode} picked in the list goes to ${landingAt}.`
                  : `Marks the place the ${mode} picked in the list goes to: ${landingAt}.`
                : `The effect held over this place is added to ${landingAt} when it is let go.`,
            )}
          >
            {caption.says}
          </p>
        )
      )}
      <div ref={actsRef} className="al-add__acts">
        <button
          ref={cellRef}
          type="button"
          aria-haspopup="dialog"
          aria-expanded={addsEffect}
          aria-controls={addsEffect ? panelId : undefined}
          disabled={!registry || adding}
          onClick={() => toggle()}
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
                  : addsEffect
                    ? `Closes the list of effects without adding one to the ${channelLabel} chain.`
                    : `Opens a list of every effect, with a search, to add one to ${landing}. There it is heard on ${HEARD_ON[channel]}.`,
              addsEffect && keysLine('Escape'),
            ),
          )}
        >
          <PlusGlyph />
          {adding ? <span>Adding…</span> : <AddWords what="effect" />}
        </button>
        {chainable && (
          <button
            ref={chainCellRef}
            type="button"
            aria-haspopup="dialog"
            aria-expanded={addsChain}
            aria-controls={addsChain ? `${panelId}-chains` : undefined}
            disabled={adding}
            onClick={() => toggle('chain')}
            title={`Add a whole chain to ${landing}: opens a list of every chain, with a search`}
            className="al-add__chain"
            data-testid={`${testId}-chain`}
            {...infoProps(
              'Add chain',
              infoText(
                adding
                  ? 'An effect is being made for this chain, which can take a moment. The cell works again once it is in.'
                  : addsChain
                    ? `Closes the list of chains without adding one to the ${channelLabel} chain.`
                    : `Opens a list of every chain, with a search, to add one whole to ${landing}: a few effects set to work together, in their own order. The effects that are there stay, and one undo takes the chain out again.`,
                addsChain && keysLine('Escape'),
              ),
            )}
          >
            <ChainGlyph />
            <AddWords what="chain" />
          </button>
        )}
      </div>
      {quick.starred.length + quick.recent.length + quickChains.length > 0 && !adds && !error && (
        <div className="al-add__quick" data-testid={`${testId}-quick`}>
          {(['starred', 'recent'] as const).map(
            (from) =>
              quick[from].length > 0 && (
                <div
                  key={from}
                  className="al-add__row"
                  data-testid={`${testId}-${from}`}
                  {...infoProps(
                    from === 'starred' ? 'Starred' : 'Recent',
                    from === 'starred'
                      ? `The effects you gave a star in the list, by name. A press on one adds it to ${landing} on its starting settings, without opening the list. They stand here at the end of every chain.`
                      : `The effects added lately, newest first. A press on one adds it to ${landing} on its starting settings, without opening the list.`,
                  )}
                >
                  <span aria-hidden="true" className="al-add__from">
                    {from === 'starred' && <Star on />}
                    {from === 'starred' ? 'Starred' : 'Recent'}
                  </span>
                  {quick[from].map((descriptor) => (
                    <NamedChip
                      key={descriptor.id}
                      disabled={adding}
                      swatch={DEVICE_SKINS[descriptor.id]?.plate ?? 'color-mix(in srgb, var(--lm-text) 34%, var(--lm-panel))'}
                      title={`Add ${descriptor.name} to ${landing}`}
                      onClick={() => {
                        preview?.stop()
                        // It keeps its place among the recent ones: a row that moved under the pointer would be pressed twice.
                        void add({ deviceId: descriptor.id })
                      }}
                      data-testid={`${testId}-${from === 'starred' ? 'starred' : 'quick'}-${descriptor.id}`}
                      {...infoProps(
                        descriptor.name,
                        `Adds ${descriptor.name} to ${landing} on its starting settings: one of the effects ${from === 'starred' ? 'you gave a star' : 'added lately'}. There it is heard on ${HEARD_ON[channel]}.`,
                      )}
                    >
                      {descriptor.name}
                    </NamedChip>
                  ))}
                </div>
              ),
          )}
          {quickChains.length > 0 && (
            <div
              className="al-add__row"
              data-testid={`${testId}-chains`}
              {...infoProps(
                'Recent chains',
                `The chains added here or loaded from the Chains list lately, newest first. A press on one adds it whole to ${landing}, after the effects that are there, without opening the list.`,
              )}
            >
              <span aria-hidden="true" className="al-add__from">
                <ChainGlyph />
                Chains
              </span>
              {quickChains.map((chain) => (
                <NamedChip
                  key={chain.id}
                  disabled={adding}
                  title={`Add the chain ${chain.name} to ${landing}`}
                  onClick={() => {
                    preview?.stop()
                    // It keeps its place among the recent ones: a row that moved under the pointer would be pressed twice.
                    void addChain(chain)
                  }}
                  data-testid={`${testId}-quick-chain-${chain.id}`}
                  {...infoProps(
                    chain.name,
                    `Adds the chain ${chain.name} whole to ${landing}, after the effects that are there: one of the chains added or loaded lately. One undo takes it out again.`,
                  )}
                >
                  {chain.name}
                </NamedChip>
              ))}
            </div>
          )}
        </div>
      )}
      <PickerPanel
        open={open && !addsChain}
        anchorRef={anchorRef}
        besideRef={target ? undefined : actsRef}
        onClose={close}
        label={target ? `Swap ${targetName} for another effect` : `Add an effect to ${channelLabel}`}
        id={panelId}
        width={PANEL.width}
        height={PANEL.height}
        // Over the effect it swaps, as far as there is room; the Add cell's ends where the chain does.
        align={target ? 'start' : 'end'}
        searchRef={searchRef}
        onType={(char) => search(query + char)}
        onMove={(delta) => {
          const next = flat[cursorStep(cursorAt, delta, flat.length)]
          if (next) setCursorId(next.row.id)
        }}
        onEnter={(keepOpen) => cursor && pick(cursor, keepOpen)}
        testId={`${testId}-panel`}
        info={
          target
            ? infoProps(
                'Effects to swap in',
                `Every effect there is to put in the place of ${targetName} in the ${channelLabel} chain: a search and chips on top, the list on the left, and on the right what the row under the cursor is. The one picked takes that place as it starts, or on a preset picked for it, and one undo brings ${targetName} back as it was. Escape or a press outside closes this and leaves ${targetName} where it is.`,
              )
            : infoProps(
                'Effects to add',
                `Every effect there is to add to the ${channelLabel} chain: a search and chips on top, the list on the left, and on the right what the row under the cursor is. Escape or a press outside closes it without adding one.`,
              )
        }
      >
        <div className="al-pick__top">
          {!target && modes}
          <PickerSearch
            inputRef={searchRef}
            value={query}
            onChange={search}
            placeholder="Search effects"
            label="Search effects"
            hint={`Type a name, a kind, a maker, a control or a preset. Up and down move, return ${words.does}.`}
            shown={shown}
            total={rows.length}
            controls={`${panelId}-list`}
            activeId={activeId}
            testId="pick-search"
            info={infoProps(
              'Search effects',
              infoText(
                'Narrows the list as you type to the effects that have every typed word in their name, kind, maker, controls or presets, and lights the letters it found. A letter typed anywhere in the list lands here.',
                `From here up and down move the cursor in the list, and return ${words.does} its row.`,
              ),
            )}
          />
        </div>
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
                ? `What suits ${channelLabel} is listed first, everything else under it. Click for the plain order of kinds.`
                : `The kinds are in their plain order. Click to put what suits ${channelLabel} first.`
            }
            testId={`${testId}-for`}
            className="al-pick-chip--switch"
            info={infoProps(
              `For ${channelLabel}`,
              forChannel
                ? `On: the kinds of effect that usually suit ${channelLabel} lead the list, with everything else under them. A press puts the kinds back in their plain order. No effect is hidden either way.`
                : `Off: the kinds are listed in their plain order. A press puts the kinds that usually suit ${channelLabel} first, with everything else under them. No effect is hidden either way.`,
            )}
          />
          {/* Its number stands in the search, as what is shown of it does. */}
          {contextChip('all', 'All', 'Every effect', undefined)}
          {contextChip('piece', 'In this piece', 'Only effects already on a chain of this piece', count((row) => inPiece.has(row.id)))}
          {contextChip('recent', 'Recent', 'Only effects added lately', count((row) => recent.includes(deviceKey(row.id))) || undefined)}
          {contextChip('starred', 'Starred', 'Only effects you starred', count((row) => starred.has(deviceKey(row.id))) || undefined)}
        </ChipRow>
        <div className="al-pick__body">
          <ChipRow
            label="Kind of effect"
            upright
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
                  here={kind === null && cursor?.kind === label}
                  onClick={() => setKind(kind === label ? null : label)}
                  title={kind === label ? `Only ${label} is listed. Click to list every kind.` : `Only ${label}`}
                  testId={`${testId}-kind-${label.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`}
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
          <div
            id={`${panelId}-list`}
            role="listbox"
            aria-label="Effects"
            // On a panel too narrow for both, the list has the width, and the detail is its name and its action under the list.
            className="al-pick__list"
            data-testid="pick-list"
            // A list that scrolls is a Tab stop of the browser's own making: the keys reach its rows from the search field.
            tabIndex={-1}
            data-warm-list=""
            {...infoProps(
              'Effects',
              infoText(
                `Every effect the search and the chips leave, in groups. The cursor marks the row that is shown on the right and that return ${words.does}; the arrow keys move it a row, Page Up and Page Down a page.`,
                keysLine('↑ / ↓'),
              ),
            )}
          >
            {groups.map((group) => (
              <div key={group.key} role="group" aria-label={group.label}>
                <PickGroup
                  label={group.label}
                  // The kinds beside the list have their numbers.
                  count={group.key.startsWith('kind:') ? undefined : group.rows.length}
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
                          ? `${row.name}: found in a ${found.where}, ${found.text}. Click to see it, double-click to ${words.it}.`
                          : `${row.name}. Click to see it, double-click to ${words.it}.`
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
                          target && row.id === target.id
                            ? `The effect being swapped. A double-click puts a new ${row.name} in its place, as it starts.`
                            : inChain
                              ? target
                                ? `Already in the ${channelLabel} chain. A double-click ${puts} as well.`
                                : `Already in the ${channelLabel} chain. A double-click adds a second one ${beforeLimiter ? 'in front of the limiter' : 'at the end'}.`
                              : selected
                                ? `Shown on the right. A double-click ${puts}.`
                                : `A click shows it on the right, a double-click ${puts}.`,
                          selected && keysLine('Enter'),
                        ),
                      )}
                    >
                      <i
                        aria-hidden="true"
                        className="al-pick__plate"
                        style={DEVICE_SKINS[row.id] ? { background: DEVICE_SKINS[row.id].plate } : undefined}
                        data-testid={`pick-plate-${row.id}`}
                      />
                      <span className="al-pick__name">
                        <Matched text={row.name} query={query} />
                      </span>
                      <span className="al-pick__beside">
                        {found && (
                          <span
                            data-testid={`pick-found-${row.id}`}
                            {...infoProps(
                              `Found in a ${found.where}`,
                              `The search found this effect by its ${found.where} ${found.text}, not by its name, kind or maker. A click on the row shows the effect on the right, a double-click ${words.its}.`,
                            )}
                          >
                            <Matched text={found.text} query={query} />
                            {' · '}
                          </span>
                        )}
                        {/* Under the head of its kind a row has its name alone. */}
                        {group.key.startsWith('kind:') ? null : row.kind}
                      </span>
                      <StarCell
                        on={starred.has(deviceKey(row.id))}
                        onToggle={() => prefs.toggleStar(deviceKey(row.id))}
                        name={row.name}
                        testId={`pick-star-${row.id}`}
                      />
                    </div>
                  )
                })}
              </div>
            ))}
            {flat.length === 0 && (
              <p
                // A long word typed with no space breaks inside the list: the list never scrolls sideways for it.
                className="al-pick__line"
                data-testid="pick-empty"
                {...infoProps(
                  'Nothing to list',
                  query.trim()
                    ? context !== 'all' || kind
                      ? 'No effect that the chips leave has what is typed. All, and a second press on a kind that is on, put every effect back in the search.'
                      : 'No effect has every typed word in its name, kind, maker, controls or presets. Fewer letters find more.'
                    : context === 'starred'
                      ? `Starred lists the effects whose star is on, and none ${kind ? `of the kind ${kind} ` : ''}is. The star at the end of a row puts the effect here. Stars are remembered in this browser.`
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
                    ? 'Nothing starred yet. The star at the end of a row keeps it here.'
                    : context === 'recent'
                      ? 'Nothing added yet. What you add from here shows under Recent.'
                      : context === 'piece'
                        ? 'This piece has no effects yet.'
                        : 'No effects here.'}
              </p>
            )}
            {flat.some((entry) => entry.found) && (
              <p
                className="al-pick__line"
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
            className="al-pick__detail"
            data-testid="pick-detail"
            {...infoProps(
              'About the effect',
              cursor
                ? `What the row under the cursor is, to read before ${words.ing}: its kind, what it does, its controls and its presets, one of which can be picked to ${words.it} on. Nothing here changes the sound until the effect is ${words.done}.`
                : 'Describes the row under the cursor. It is empty now, as the search and the chips leave no effect to list.',
            )}
          >
            {cursor && (
              <>
                <div className="al-pick__title">
                  <span
                    // The name stands on the effect's plate: its colour, in the plate's ink.
                    className={`min-w-0 truncate ${DEVICE_SKINS[cursor.id] ? 'al-pick__on-plate' : ''}`}
                    style={
                      DEVICE_SKINS[cursor.id]
                        ? { background: DEVICE_SKINS[cursor.id].plate, color: DEVICE_SKINS[cursor.id].ink }
                        : undefined
                    }
                    data-testid="pick-detail-head"
                    {...infoProps(
                      'Picked effect',
                      `The effect the cursor is on in the list, on the colour of its plate where it has a look of its own: the square on its row is the same colour. The action at the foot of this pane ${words.does} this one, as return does.`,
                    )}
                  >
                    {cursor.name}
                  </span>
                  <StarCell
                    on={starred.has(deviceKey(cursor.id))}
                    onToggle={() => prefs.toggleStar(deviceKey(cursor.id))}
                    name={cursor.name}
                    testId="pick-detail-star"
                  />
                </div>
                <p
                  className="al-pick__kind"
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
                    className="al-pick__says"
                    title={cursor.description}
                    {...infoProps(
                      'What it does',
                      `What ${cursor.name} does to the sound that passes through it, in the effect's own words. Where five lines cut it short, resting the pointer on it shows the rest.`,
                    )}
                  >
                    <span className="line-clamp-5">{cursor.description}</span>
                  </p>
                )}
                {cursor.controls.length > 0 && (
                  <p
                    className="al-pick__controls"
                    title={cursor.controls.join(', ')}
                    {...infoProps(
                      'Controls',
                      `The knobs and switches ${cursor.name} has on its panel once it is in the chain, by name. Typing one of these names in the search finds the effect.`,
                    )}
                  >
                    <span className="al-pick__word">Controls</span>
                    <span className="line-clamp-2 min-w-0">{cursor.controls.join(', ')}</span>
                  </p>
                )}
                {cursor.presets.length > 0 && (
                  <>
                    <div
                      className="al-pick__play"
                      {...infoProps(
                        'Presets',
                        `How many presets ${cursor.name} has, the ones you saved with the ones it came with, and the one that is picked. Their names are under this line. A press on a name picks it and ${words.nothing}: the play cell plays it, and ${words.Do}, Return or a double-click on the name puts the effect into the chain on it.`,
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
                            else preview.play(effectPresetPatch(cursor, preset, savedPresetNamed(saved.all, cursor.id, preset)?.params))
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
                                : `Hear ${cursor.name} on ${preset} for a few seconds, without ${words.ing}`
                          }
                          testId="pick-preset-play"
                          info={
                            preset === null
                              ? `Plays the preset picked under this line, before the effect is ${words.done}. None is picked, so there is nothing to play: press a name first.`
                              : rendering
                                ? 'Calls the preview off while it is still being rendered.'
                                : playing
                                  ? 'Stops the preview. Nothing else changes.'
                                  : `Plays a few seconds through ${cursor.name} on ${preset} beside the session, without ${words.ing}: on the picked sound in the Strokes channel, else on a dry electric piano.`
                          }
                        />
                      )}
                      <p className="al-pick__play-line">
                        <span className="al-pick__word">Presets</span>
                        <span className="al-pick__tally">{cursor.presets.length}</span>
                        {preset !== null ? (
                          <span className="al-pick__aside" data-testid="pick-preset-picked">
                            picked, not {words.done} yet
                          </span>
                        ) : (
                          <span className="al-pick__aside">press to pick, twice to {target ? 'swap' : 'add'}</span>
                        )}
                      </p>
                    </div>
                    <ChipLines
                      as="ul"
                      className="al-pick__tags"
                      aria-label={`Presets of ${cursor.name}`}
                      data-testid="pick-presets"
                      {...infoProps(
                        'Preset names',
                        `The presets of ${cursor.name}: the ones you saved first, then the ones it came with. A press picks one and ${words.nothing}, so it can be heard first; ${words.Do}, Return or a double-click on the name then puts the effect into the chain on it. A second press lets the preset go again. Typing one of these names in the search finds the effect.`,
                      )}
                    >
                      {cursor.presets.map((name, index) => {
                        const on = name === preset
                        const yours = index < cursor.yours
                        return (
                          <li key={name} className="flex max-w-full min-w-0">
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
                                  ? `${name} is picked and not ${words.done} yet: ${words.Do} or a double-click ${words.does} ${cursor.name} on it. Click to let it go.`
                                  : `${name}${yours ? ', a preset you saved' : ''}: click to pick it and hear it first, double-click to ${target ? 'swap in' : 'add'} ${cursor.name} on it at once`
                              }
                              // A name of your own can be longer than the panel is wide: it is cut short there, and whole in the title.
                              className="al-tag"
                              data-yours={yours || undefined}
                              data-testid={`pick-preset-${presetSlug(name)}`}
                              {...infoProps(
                                'Preset',
                                on
                                  ? `Picked, and nothing is ${words.done} yet. ${words.Do}, Return or a double-click puts ${cursor.name} into the chain on ${name}, every knob where the preset puts it. A second press lets the preset go, and the effect is ${words.done} as it starts.`
                                  : `A press picks ${name}${yours ? ', a preset you saved,' : ''} and ${words.nothing}: the play cell then plays it, and ${words.Do} puts ${cursor.name} into the chain on it. A double-click, or Return with the focus here, ${words.does} the effect on it at once. Once it is in the chain, the preset cell on the effect steps through the others.`,
                              )}
                            >
                              <span className="truncate">{name}</span>
                            </button>
                          </li>
                        )
                      })}
                    </ChipLines>
                  </>
                )}
              </>
            )}
            <div className="al-pick__does">
              <ActionCell
                onClick={() => cursor && pick(cursor, false)}
                disabled={!cursor}
                title={
                  cursor
                    ? target
                      ? `Put ${cursor.name}${preset !== null ? ` on ${preset}` : ''} in the place of ${targetName} and close this`
                      : `Add ${cursor.name}${preset !== null ? ` on ${preset}` : ''} to ${landing} and close this`
                    : 'Nothing is picked'
                }
                testId="pick-action"
                info={infoProps(
                  target ? `Swap in for ${targetName}` : `Add to ${channelLabel}`,
                  cursor
                    ? infoText(
                        target
                          ? `Puts ${cursor.name}${preset !== null ? `, on its preset ${preset},` : ''} in the place of ${targetName} in the ${channelLabel} chain, and closes the list. ${targetName} goes with its settings, and one undo brings it back as it was.`
                          : `Adds ${cursor.name}${preset !== null ? `, on its preset ${preset},` : ''} to ${landingAt}, and closes the list. There it is heard on ${HEARD_ON[channel]}.`,
                        keysLine('Enter'),
                      )
                    : `Nothing to ${target ? 'swap in' : 'add'}: the search and the chips leave no effect in the list.`,
                )}
              >
                {action}
              </ActionCell>
              {!target && (
              <p
                className="al-pick__hint"
                {...infoProps(
                  'Add and keep open',
                  infoText(
                    'Adds the effect under the cursor and leaves the list open, to add several one after another. Return alone adds it and closes the list.',
                    keysLine('Shift+Enter'),
                  ),
                )}
              >
                <Keycap>shift return</Keycap>
                adds and stays open
              </p>
              )}
            </div>
          </div>
        </div>
      </PickerPanel>
      {chainable && (
        <ChainPanel
          key={opening}
          open={addsChain}
          anchorRef={anchorRef}
          besideRef={actsRef}
          onClose={close}
          id={`${panelId}-chains`}
          head={modes}
          channel={channel}
          channelLabel={channelLabel}
          landing={landing}
          landingAt={landingAt}
          lastName={lastName}
          place={place}
          beforeLimiter={beforeLimiter}
          heardOn={HEARD_ON[channel]}
          preview={preview}
          onPick={pickChain}
          testId={`${testId}-chain`}
        />
      )}
    </div>
  )
}

/** Two arrows that pass each other: one thing in the place of another. */
function SwapGlyph() {
  return (
    <svg viewBox="0 0 10 10" width="10" height="10" fill="none" stroke="currentColor" aria-hidden="true">
      <path d="M1 3.5h7M6 1.5l2 2-2 2M9 6.5H2M4 4.5l-2 2 2 2" />
    </svg>
  )
}

interface SwapCellProps {
  name: string
  channelLabel: string
  /** The picker is open, aimed at this effect. */
  open: boolean
  disabled: boolean
  /** The master's limiter: the key does not go to it while another effect is there. */
  limiter: boolean
  onPress: (cell: HTMLElement) => void
  testId: string
}

/**
 * The swap cell among an effect's tools: the picker opens aimed at this
 * effect, and the row picked there takes its place in the chain.
 */
function SwapCell({ name, channelLabel, open, disabled, limiter, onPress, testId }: SwapCellProps) {
  return (
    <button
      type="button"
      className="lm-button lm-button--neutral al-swap"
      aria-label={`Swap ${name} for another effect`}
      aria-haspopup="dialog"
      aria-expanded={open}
      disabled={disabled}
      title={
        open
          ? `Leave ${name} where it is`
          : `Swap ${name} for another effect (${shortcutLabel('device.swap')})`
      }
      onClick={(event) => onPress(event.currentTarget)}
      data-effect-swap={limiter ? 'limiter' : ''}
      data-testid={testId}
      {...infoProps(
        'Swap effect',
        infoText(
          open
            ? `Closes the list of effects and leaves ${name} where it is in the ${channelLabel} chain.`
            : `Opens the list of effects aimed at ${name}: the one picked there takes its place in the ${channelLabel} chain, as it starts or on a preset picked for it. ${name} goes with its settings, and one undo brings it back as it was. Escape leaves it.`,
          `The key swaps the effect under the pointer, else the one the focus is in, else the last of the chain. With the bar folded or on the Mix it brings the chain up first.`,
          keyLine('device.swap'),
        ),
      )}
    >
      <SwapGlyph />
    </button>
  )
}

/**
 * What the swap key does: it presses the swap cell of the effect the pointer
 * is on in the chain that shows, else of the one the focus is in, else of the
 * chain's last effect (the one before a master's limiter, which is not what a
 * key pressed in passing should take off the mix). An effect scrolled out of
 * the bar is brought into it first, so the list opens beside what it is
 * about. False when no chain with an effect shows: a chain in a bar that is
 * folded, or under the mix, is not one to swap in unseen.
 */
export function pressSwapCell(root: ParentNode = document): boolean {
  const item = (cell: HTMLElement) => cell.closest<HTMLElement>('.lm-chain__item')
  const cells = [...root.querySelectorAll<HTMLButtonElement>('[data-effect-swap]')].filter(
    (cell) => !cell.disabled && isShown(item(cell) ?? cell),
  )
  if (cells.length === 0) return false
  const free = cells.filter((cell) => cell.dataset.effectSwap !== 'limiter')
  const last = free[free.length - 1] ?? cells[cells.length - 1]
  const cell =
    cells.find((entry) => item(entry)?.matches(':hover')) ??
    cells.find((entry) => item(entry)?.contains(document.activeElement)) ??
    last
  item(cell)?.scrollIntoView?.({ block: 'nearest', inline: 'nearest' })
  cell.click()
  return true
}

/** The kit's cell on an effect that takes it out of the chain. */
const REMOVE_CELL = '.lm-device__remove'

/** The effects a chain shows, in order. */
const chainItems = (chain: Element) => [...chain.querySelectorAll<HTMLElement>(':scope > .lm-chain__item')]

/**
 * An effect that leaves the chain takes the focus on one of its cells with it,
 * and the focus falls to the page: the keys are then about nothing, and Tab
 * starts over. Once `old` is gone the focus goes to `next()`; a focus that
 * went elsewhere meanwhile stays there.
 */
function focusOnceGone(old: Element, next: () => HTMLElement | null | undefined, frames = 30): void {
  if (old.isConnected) {
    // Not drawn yet (or the change was refused, and the old effect stays with the focus it has).
    if (frames > 0) requestAnimationFrame(() => focusOnceGone(old, next, frames - 1))
    return
  }
  const active = document.activeElement
  if (active !== null && active !== document.body) return
  focusCell(next())
}

/** After a swap: the swap cell of the effect now in that place. */
function focusSwapped(chain: Element, at: number, old: Element): void {
  focusOnceGone(old, () => chainItems(chain)[at]?.querySelector<HTMLElement>('[data-effect-swap]'))
}

/**
 * After an effect is taken out by keys: the cross of the effect that moved
 * into its place, else of the nearest one before it, else the cell that adds.
 */
function focusAfterRemoved(zone: Element, chain: Element, at: number, old: Element): void {
  focusOnceGone(old, () => {
    const crosses = chainItems(chain).map((item) => item.querySelector<HTMLElement>(REMOVE_CELL))
    return (
      crosses.slice(at).find((cross) => cross !== null) ??
      crosses.slice(0, at).reverse().find((cross) => cross !== null) ??
      zone.querySelector<HTMLElement>('.al-add__cell')
    )
  })
}

/** Whether an element is drawn at all: false under anything put away with `hidden` or `display: none`. */
function isShown(element: HTMLElement): boolean {
  return typeof element.checkVisibility !== 'function' || element.checkVisibility()
}

/** Where an effect dragged over a chain would land: a gap among the effects shown, or the chain's usual end. */
type DropAt = number | 'end'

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
  /** Drawn as it is, and out of reach of the pointer and the keys: the chain of a strip that is about to be another's. */
  inert?: boolean
  /** The chain's test id; the Add effect cell is `<id>-add`. */
  'data-testid': string
}

/**
 * A channel's effects and, after them, the Add effect cell: the kit draws the
 * devices, and the picker stands where the kit's own drop-down was. Each
 * effect has a swap cell among its tools, and the chain takes an effect
 * dragged out of the browser: between two of its effects, where the marker
 * stands, or on the Add effect cell for the end.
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
  inert = false,
  'data-testid': testId,
}: EffectChainProps) {
  const host = resolveInsertHost(strip)
  const engine = useMaybeEngine()
  const inserts = useInserts(host)
  const registry = engine?.devices ?? null
  const skip = Math.max(0, Math.floor(pinned))
  const picker = useRef<EffectPickerHandle | null>(null)
  const zone = useRef<HTMLDivElement>(null)
  const [swapping, setSwapping] = useState<Device | null>(null)
  const [dropAt, setDropAt] = useState<DropAt | null>(null)
  // A right-click on a knob of the chain: the menu with its LFO, and the LFO's settings.
  const knobLfo = useKnobLfo(live, inserts)
  const upright = useUprightPlates()

  const shown = inserts.slice(skip)
  // The master's limiter stays the last thing the mix passes: what is let go after it lands in front of it.
  const limited = channel === 'master' && shown[shown.length - 1]?.id === MASTER_LIMITER

  /** Where a drag at this point would land. Over the Add effect cell, or with no effect in the chain, that is where the cell adds. */
  function placeOf(event: DragEvent<HTMLDivElement>): DropAt {
    const chain = zone.current?.querySelector<HTMLElement>('.lm-chain')
    if (!chain || shown.length === 0 || (event.target as Element).closest('.al-add') !== null) return 'end'
    const at = chainDropIndex(chain, event.clientX)
    return limited ? Math.min(at, shown.length - 1) : at
  }

  function over(event: DragEvent<HTMLDivElement>) {
    if (!registry || !carriesEffect(event)) return
    event.preventDefault()
    event.dataTransfer.dropEffect = 'copy'
    const next = placeOf(event)
    setDropAt((current) => (current === next ? current : next))
  }

  function leave(event: DragEvent<HTMLDivElement>) {
    const to = event.relatedTarget
    if (to instanceof Node && zone.current?.contains(to)) return
    setDropAt(null)
  }

  function drop(event: DragEvent<HTMLDivElement>) {
    if (!registry || !carriesEffect(event)) return
    event.preventDefault()
    const at = placeOf(event)
    setDropAt(null)
    const effect = readEffectDragData(event.dataTransfer)
    const descriptor = effect ? registry.get(effect.deviceId) : undefined
    // Only what this chain's own list offers: an instrument, or a device it does not know, lands nowhere.
    if (!effect || !descriptor || !filter(descriptor)) return
    // Nor does a preset the effect does not have (a row out of another build of the app), and a knob it
    // does not have is left out, as from a saved preset: a piece that names either does not render.
    if (effect.preset !== undefined && !hasPreset(descriptor, effect.preset)) return
    const params =
      effect.params === undefined || descriptor.dynamicParams
        ? effect.params
        : Object.fromEntries(Object.entries(effect.params).filter(([name]) => ownKey(descriptor.params, name)))
    picker.current?.add(
      {
        deviceId: effect.deviceId,
        ...(effect.preset !== undefined ? { preset: effect.preset } : {}),
        ...(params !== undefined ? { params } : {}),
      },
      at === 'end' ? undefined : at,
      // One of the person's own presets came as knob values: the row's name is the name it was saved under.
      effect.preset ?? (effect.params !== undefined ? effect.name : undefined),
    )
  }

  // A drag called off over the chain (Escape, the window left) sends no leave: its end anywhere clears the place.
  const receiving = dropAt !== null
  useEffect(() => {
    if (!receiving) return
    const clear = () => setDropAt(null)
    window.addEventListener('dragend', clear, true)
    window.addEventListener('drop', clear, true)
    return () => {
      window.removeEventListener('dragend', clear, true)
      window.removeEventListener('drop', clear, true)
    }
  }, [receiving])

  return (
    // No box of its own: the chain and the cell stay cells of the row they stand in.
    <div
      ref={zone}
      className="contents"
      onDragOver={over}
      onDragLeave={leave}
      onDrop={drop}
      // A key held down is one press. Return leaned on over a cell of the chain does not walk a plate to
      // the chain's end and back, or switch a lamp once for every repeat.
      onKeyDownCapture={(event) => {
        if (event.repeat && event.key === 'Enter' && (event.target as HTMLElement).closest('button')) event.preventDefault()
      }}
      // The cross pressed by keys (a click no pointer made): the focus stays in the chain afterwards.
      onClickCapture={(event) => {
        if (event.detail !== 0) return
        const item = (event.target as HTMLElement).closest(REMOVE_CELL)?.closest<HTMLElement>('.lm-chain__item')
        const chain = item?.parentElement
        if (!item || !chain || !zone.current) return
        focusAfterRemoved(zone.current, chain, chainItems(chain).indexOf(item), item)
      }}
      onContextMenu={knobLfo.onContextMenu}
      data-receiving={receiving || undefined}
      data-testid={`${testId}-zone`}
      inert={inert}
    >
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
        deviceActions={(device, index) => (
          <>
            <SwapCell
              name={registry?.get(device.id)?.name ?? device.id}
              channelLabel={channelLabel}
              open={swapping === device}
              disabled={!registry}
              limiter={channel === 'master' && device.id === MASTER_LIMITER}
              onPress={(cell) => picker.current?.swap(device, cell)}
              testId={`${testId}-swap-${index}`}
            />
            <SavePresetCell
              device={device}
              registry={registry}
              channelLabel={channelLabel}
              testId={`${testId}-save-${index}`}
            />
          </>
        )}
        dropAt={typeof dropAt === 'number' ? dropAt : null}
        knobHint={knobLfo.hint}
        skin={deviceSkin}
        upright={upright}
        showAdd={false}
        className="shrink-0"
        data-testid={testId}
      />
      <AddEffect
        handle={picker}
        onSwapping={setSwapping}
        receiving={dropAt === 'end'}
        host={host}
        registry={registry}
        channel={channel}
        channelLabel={channelLabel}
        pinned={skip}
        after={after}
        filter={filter}
        onAdd={onAdd}
        live={live}
        preview={preview}
        testId={`${testId}-add`}
      />
      {knobLfo.layer}
    </div>
  )
}
