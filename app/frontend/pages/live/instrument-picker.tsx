import { useEffect, useId, useMemo, useRef, useState, type MouseEvent as ReactMouseEvent } from 'react'

import type { Device, DeviceRegistry } from '@kieranklaassen/live-mix'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'
import { useDevice } from '@kieranklaassen/live-mix/react'

import type { PresetPatch } from '@/audio/factory'
import { LOADED_ROW, PlayCell } from './browser-list'
import type { InstrumentChoice } from './instrument-rack'
import {
  atDefaults,
  currentPreset,
  devicePresetPatch,
  presetPreviewId,
  presetSlug,
  stepPreset,
} from './instrument-presets'
import { deviceKey, presetKey } from './pick-prefs'
import { matchRanges, searchRows, searchScore } from './pick-search'
import {
  ActionCell,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Chip,
  ChipRow,
  Highlight,
  PickGroup,
  PickerPanel,
  PickerSearch,
  StarCell,
  cursorStep,
  useRowInView,
} from './picker'
import { usePickPrefs } from './use-pick-prefs'

// What the keys play, in one block at the head of the Keys chain: the
// instrument's name and its preset's, the two cells that step through the
// presets, and the picker either name opens. The picker searches the
// instruments and all their presets together, and one return loads an
// instrument and a preset of it in one go.

const PANEL = { width: 640, height: 360 } as const

/** Hearing a preset before it is loaded: the page's preview, as the browser's lists use it. */
export interface PresetPreview {
  /** The preview sounding now, and the one being rendered before it sounds. */
  playingId: string | null
  renderingId: string | null
  play: (patch: PresetPatch) => void
  stop: () => void
}

/** One instrument as the picker lists it. */
export interface PickInstrument {
  id: string
  name: string
  description: string
  presets: readonly string[]
  /** A hosted plug-in, not one of the app's own. */
  plugin: boolean
}

/** The instruments of the list with the presets the registry has for each. */
export function pickInstruments(
  choices: readonly InstrumentChoice[],
  registry: DeviceRegistry | null,
): PickInstrument[] {
  return choices.map((choice) => {
    const descriptor = registry?.get(choice.id)
    return {
      ...choice,
      presets: Object.keys(descriptor?.presets ?? {}),
      plugin: descriptor?.kind === 'native' || isNativeDeviceId(choice.id),
    }
  })
}

/** What narrows the picker besides the search; null narrows nothing. */
export type SoundFilter = 'instruments' | 'presets' | 'recent' | 'starred' | 'plugins' | null

/** An instrument in the left column. */
export interface InstrumentRow {
  instrument: PickInstrument
  /** The search found its own name. */
  byName: boolean
  /** How many of its presets the search found. */
  found: number
  /** It answers the search, by its name or by a preset. */
  match: boolean
}

/** A preset in the right column. */
export interface PresetRow {
  instrument: PickInstrument
  preset: string
  /** The search found it; false for the rest of an instrument's presets, listed under the ones it found. */
  match: boolean
}

interface SoundResultsInput {
  instruments: readonly PickInstrument[]
  query: string
  filter: SoundFilter
  /** The instrument whose presets the right column shows; null takes the first of the left column. */
  shownId: string | null
  /** The instrument that is playing: among equals it comes first. */
  loadedId?: string | null
  starred: ReadonlySet<string>
  recent: readonly string[]
}

export interface SoundResults {
  /** The left column: the instruments that answer the search first, then the rest. */
  left: InstrumentRow[]
  shown: PickInstrument | null
  /** The shown instrument's presets, and what the search found in the others. */
  own: PresetRow[]
  others: PresetRow[]
  /** How many instruments and presets the search and the filter leave, and how many there are. */
  instrumentCount: number
  presetCount: number
  total: number
}

/** A preset answers a search when its own name has one of the words and its name and instrument have them all. */
function presetFound(instrument: PickInstrument, preset: string, query: string): boolean {
  return (
    searchScore({ name: preset, more: [instrument.name] }, query) !== null &&
    matchRanges(preset, query).length > 0
  )
}

/**
 * What the picker lists for a search and a filter. Instruments and presets
 * are searched together: an instrument answers by its name or by any preset,
 * and a preset found in another instrument than the one shown is listed
 * under it, with its instrument's name.
 */
export function soundResults({
  instruments,
  query,
  filter,
  shownId,
  loadedId = null,
  starred,
  recent,
}: SoundResultsInput): SoundResults {
  const searching = query.trim() !== ''
  const kept = new Set(filter === 'recent' ? recent : filter === 'starred' ? starred : [])
  const keeps = filter === 'recent' || filter === 'starred'
  // Under Starred and Recent only what is kept is listed; an instrument stays for a kept preset of its own.
  const presetsOf = (instrument: PickInstrument) =>
    keeps ? instrument.presets.filter((preset) => kept.has(presetKey(instrument.id, preset))) : instrument.presets
  const listed = instruments.filter((instrument) =>
    filter === 'plugins'
      ? instrument.plugin
      : !keeps || kept.has(deviceKey(instrument.id)) || presetsOf(instrument).length > 0,
  )
  const named = new Set(
    filter === 'presets' ? [] : searchRows(listed, query).map((instrument) => instrument.id),
  )
  const foundIn = (instrument: PickInstrument) =>
    filter === 'instruments' ? [] : presetsOf(instrument).filter((preset) => presetFound(instrument, preset, query))

  const rows = listed.map((instrument, index) => {
    const found = searching ? foundIn(instrument).length : presetsOf(instrument).length
    const byName = named.has(instrument.id)
    return { instrument, byName, found, match: searching ? byName || found > 0 : true, index }
  })
  // By name first, then the ones with the most presets found (of two alike,
  // the one that is playing); the rest keep the list's order.
  const rank = (row: (typeof rows)[number]) => (!searching ? 0 : !row.match ? 2 : row.byName ? 0 : 1)
  const playing = (row: (typeof rows)[number]) => Number(row.instrument.id === loadedId)
  const left = [...rows].sort(
    (a, b) =>
      rank(a) - rank(b) ||
      (searching && rank(a) === 1 ? b.found - a.found || playing(b) - playing(a) : 0) ||
      a.index - b.index,
  )

  const shown = left.find((row) => row.instrument.id === shownId)?.instrument ?? left[0]?.instrument ?? null
  const own: PresetRow[] = shown
    ? presetsOf(shown).map((preset) => ({
        instrument: shown,
        preset,
        match: !searching || (filter !== 'instruments' && presetFound(shown, preset, query)),
      }))
    : []
  // What the search found leads; the rest of the instrument's presets follow in their own order.
  own.sort((a, b) => Number(b.match) - Number(a.match))
  const others: PresetRow[] =
    searching || keeps
      ? listed
          .filter((instrument) => instrument !== shown)
          .flatMap((instrument) =>
            (searching ? foundIn(instrument) : presetsOf(instrument)).map((preset) => ({
              instrument,
              preset,
              match: true,
            })),
          )
      : []

  return {
    left,
    shown,
    own,
    others,
    // Under Starred and Recent an instrument that is only there for a preset of its own is not counted.
    instrumentCount: rows.filter(
      (row) => (!searching || row.byName) && (!keeps || kept.has(deviceKey(row.instrument.id))),
    ).length,
    presetCount:
      filter === 'instruments' && searching
        ? 0
        : rows.reduce((count, row) => count + (searching ? row.found : presetsOf(row.instrument).length), 0),
    total: instruments.reduce((count, instrument) => count + 1 + instrument.presets.length, 0),
  }
}

// The block ----------------------------------------------------------------------

interface InstrumentBlockProps {
  /** The instrument playing; null until audio has started. */
  device: Device | null
  registry: DeviceRegistry | null
  choices: readonly InstrumentChoice[]
  /** The instrument's name as the list has it. */
  name: string
  /** The instrument being loaded, while its module compiles. */
  loadingId: string | null
  onInstrumentChange: (id: string) => void
  /** The channel as the person knows it. */
  channelLabel?: string
  /** Left out, preset rows have no play cell. */
  preview?: PresetPreview | null
}

/**
 * The Instrument block: two names, each with a chevron, and the cells that
 * step to the preset before and after. Before audio has started there is no
 * instrument to change, so the names are there and the cells are off.
 */
export default function InstrumentBlock(props: InstrumentBlockProps) {
  return props.device ? (
    <LoadedBlock {...props} device={props.device} />
  ) : (
    <BlockView name={props.name} preset="No preset" position="" disabled />
  )
}

interface BlockViewProps {
  name: string
  preset: string
  /** "1 of 17", or what stands in its place. */
  position: string
  disabled?: boolean
  /** Either name is lit while the picker it opened shows. */
  open?: boolean
  panelId?: string
  canStep?: boolean
  channelLabel?: string
  onOpen?: (event: ReactMouseEvent<HTMLButtonElement>, pane: 'left' | 'right') => void
  onStep?: (delta: 1 | -1) => void
}

function BlockView({
  name,
  preset,
  position,
  disabled = false,
  open = false,
  panelId,
  canStep = false,
  channelLabel = 'Keys',
  onOpen,
  onStep,
}: BlockViewProps) {
  const popup = {
    'aria-haspopup': 'dialog',
    'aria-expanded': open,
    'aria-controls': open ? panelId : undefined,
    disabled,
  } as const
  return (
    <section
      className="lm-device al-inst w-[160px] shrink-0"
      aria-label="Instrument"
      data-open={open || undefined}
      data-testid="device-instrument"
    >
      <div className="al-inst__head">
        <button
          type="button"
          {...popup}
          onClick={(event) => onOpen?.(event, 'left')}
          title={`${name} is what ${channelLabel} plays. Click to search every instrument and preset and pick another.`}
          className="al-inst__name"
          data-testid="instrument-name"
        >
          <span className="min-w-0 truncate">{name}</span>
          <ChevronDown />
        </button>
        <h3 className="shrink-0 pr-1.5 text-[9px] font-normal text-al-dim">Instrument</h3>
      </div>
      <div className="flex h-5 shrink-0 border-b border-al-line">
        <button
          type="button"
          {...popup}
          onClick={(event) => onOpen?.(event, 'right')}
          title={`The preset ${name} is on. Click to search every instrument and preset and pick another.`}
          className="al-inst__name"
          data-testid="instrument-preset"
        >
          <span className="min-w-0 truncate">{preset}</span>
          <ChevronDown />
        </button>
        <button
          type="button"
          disabled={disabled || !canStep}
          onClick={() => onStep?.(-1)}
          aria-label="Previous preset"
          title={`Step to the preset before this one, without opening the list`}
          className="al-cell w-5 border-r-0 border-l border-al-line px-0"
          data-testid="preset-previous"
        >
          <ChevronLeft />
        </button>
        <button
          type="button"
          disabled={disabled || !canStep}
          onClick={() => onStep?.(1)}
          aria-label="Next preset"
          title={`Step to the next preset, without opening the list`}
          className="al-cell w-5 border-r-0 border-l border-al-line px-0"
          data-testid="preset-next"
        >
          <ChevronRight />
        </button>
      </div>
      <p className="flex h-5 shrink-0 items-center justify-between gap-1.5 border-b border-al-line px-1.5 text-[10px] text-al-muted">
        <span className="shrink-0">Preset</span>
        <span className="min-w-0 truncate font-mono" data-testid="preset-position">
          {position}
        </span>
      </p>
    </section>
  )
}

/** Which column the arrows walk: the instruments, or the presets beside them. */
type Pane = 'left' | 'right'

const presetRowKey = (row: PresetRow) => `${row.instrument.id}\u0000${row.preset}`

function LoadedBlock({
  device,
  registry,
  choices,
  name,
  loadingId,
  onInstrumentChange,
  channelLabel = 'Keys',
  preview = null,
}: InstrumentBlockProps & { device: Device }) {
  const d = useDevice(device, registry ? { registry } : {})
  const { starred, recent, prefs } = usePickPrefs()
  const panelId = useId()
  const anchorRef = useRef<HTMLElement | null>(null)
  const searchRef = useRef<HTMLInputElement>(null)

  // The preset picked last, for telling two presets apart that fit the knobs at once.
  const [last, setLast] = useState<{ device: Device; preset: string } | null>(null)
  const on = currentPreset(d.presets, d.values, device.params, last?.device === device ? last.preset : null)
  const onAt = on ? d.presets.findIndex((preset) => preset.name === on.name) : -1
  const presetLabel =
    on?.name ?? (d.presets.length === 0 ? 'No presets' : atDefaults(d.values, device.params) ? 'Default' : 'No preset')

  function applyPreset(preset: string) {
    // The call the panel's own preset list made: through the arrangement where the instrument is in it.
    d.applyPreset(preset)
    setLast({ device, preset })
    prefs.noteRecent(presetKey(device.id, preset))
  }

  // A preset of another instrument: the instrument is swapped first, and the
  // preset goes on once the new one is the one playing.
  const [pending, setPending] = useState<{ deviceId: string; preset: string; from: Device } | null>(null)
  const sawLoading = useRef(false)
  useEffect(() => {
    if (!pending) return
    if (device.id === pending.deviceId) {
      if (loadingId !== null) return
      setPending(null)
      applyPreset(pending.preset)
    } else if (device !== pending.from) {
      // Something else was loaded meanwhile: that decides.
      setPending(null)
    } else if (loadingId === pending.deviceId) {
      sawLoading.current = true
    } else if (sawLoading.current && loadingId === null) {
      // The instrument did not load; the strip says why.
      setPending(null)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [pending, device, loadingId])

  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [onKeys, setOnKeys] = useState(true)
  const [filter, setFilter] = useState<SoundFilter>(null)
  const [pane, setPane] = useState<Pane>('left')
  const [shownId, setShownId] = useState<string | null>(null)
  const [presetCursor, setPresetCursor] = useState<string | null>(null)

  const instruments = useMemo(
    () => (open ? pickInstruments(choices, registry) : []),
    [open, choices, registry],
  )
  const results = useMemo(
    () => soundResults({ instruments, query, filter, shownId, loadedId: device.id, starred, recent }),
    [instruments, query, filter, shownId, device.id, starred, recent],
  )
  const { left, shown, own, others } = results
  const right = [...own, ...others]
  const leftAt = Math.max(0, left.findIndex((row) => row.instrument === shown))
  // The cursor starts on the first preset the search found.
  const rightAt = Math.max(
    0,
    presetCursor === null
      ? right.findIndex((row) => row.match)
      : right.findIndex((row) => presetRowKey(row) === presetCursor),
  )
  const onPresets = pane === 'right' && right.length > 0
  const target = onPresets ? right[rightAt] : null
  const leftId = (index: number) => `${panelId}-instrument-${index}`
  const rightId = (index: number) => `${panelId}-preset-${index}`
  const activeId = onPresets ? rightId(rightAt) : shown ? leftId(leftAt) : undefined
  useRowInView(activeId, open)

  const searching = query.trim() !== ''
  const loading = loadingId !== null || pending !== null
  const plugins = instruments.filter((instrument) => instrument.plugin).length
  const keptCount = (keys: Iterable<string>) => {
    const kept = new Set(keys)
    return instruments.reduce(
      (count, instrument) =>
        count +
        Number(kept.has(deviceKey(instrument.id))) +
        instrument.presets.filter((preset) => kept.has(presetKey(instrument.id, preset))).length,
      0,
    )
  }

  function close() {
    setOpen(false)
  }

  function openFrom(event: ReactMouseEvent<HTMLButtonElement>, from: Pane) {
    if (open) {
      close()
      return
    }
    anchorRef.current = event.currentTarget
    // Each opening starts on what is loaded: the instrument, or its preset.
    setQuery('')
    setOnKeys(true)
    setFilter(null)
    setShownId(device.id)
    setPresetCursor(on ? `${device.id}\u0000${on.name}` : null)
    setPane(from === 'right' && d.presets.length > 0 ? 'right' : 'left')
    setOpen(true)
  }

  function search(value: string) {
    setQuery(value)
    // A new search starts at its best answer: an instrument found by name, else the first preset found.
    const next = soundResults({ instruments, query: value, filter, shownId: null, loadedId: device.id, starred, recent })
    setShownId(next.shown?.id ?? null)
    setPresetCursor(null)
    setPane(value.trim() !== '' && !next.left[0]?.byName && next.own.length + next.others.length > 0 ? 'right' : 'left')
  }

  function loadInstrument(instrument: PickInstrument, keepOpen: boolean) {
    if (loading || instrument.id === device.id) return
    prefs.noteRecent(deviceKey(instrument.id))
    onInstrumentChange(instrument.id)
    if (!keepOpen) close()
  }

  function loadPreset(row: PresetRow, keepOpen: boolean) {
    if (loading) return
    if (row.instrument.id === device.id) {
      applyPreset(row.preset)
    } else {
      sawLoading.current = false
      setPending({ deviceId: row.instrument.id, preset: row.preset, from: device })
      onInstrumentChange(row.instrument.id)
    }
    if (!keepOpen) close()
  }

  function load(keepOpen: boolean) {
    if (target) loadPreset(target, keepOpen)
    else if (shown) loadInstrument(shown, keepOpen)
  }

  const filterChip = (id: Exclude<SoundFilter, null>, label: string, title: string, count?: number) => (
    <Chip
      key={id}
      label={label}
      count={count}
      on={filter === id}
      onClick={() => {
        setFilter(filter === id ? null : id)
        setPresetCursor(null)
      }}
      title={title}
      testId={`sound-filter-${id}`}
    />
  )

  const action = loading
    ? `Loading ${choices.find((choice) => choice.id === (pending?.deviceId ?? loadingId))?.name ?? 'the instrument'}…`
    : target
      ? `Load ${target.instrument.name} · ${target.preset} onto ${channelLabel}`
      : shown
        ? shown.id === device.id
          ? `${shown.name} is on ${channelLabel}`
          : `Load ${shown.name} onto ${channelLabel}`
        : 'Nothing to load'

  const presetRow = (row: PresetRow, index: number) => {
    const { instrument, preset } = row
    const key = presetKey(instrument.id, preset)
    const slug = `${instrument.id}-${presetSlug(preset)}`
    const previewId = presetPreviewId(instrument.id, preset)
    const playing = preview?.playingId === previewId
    const rendering = preview?.renderingId === previewId
    const selected = onPresets && index === rightAt
    const loaded = instrument.id === device.id && preset === on?.name
    return (
      <div
        key={presetRowKey(row)}
        id={rightId(index)}
        role="option"
        aria-selected={selected}
        title={`${instrument.name} · ${preset}. Click to pick it, double-click to load it onto ${channelLabel}.`}
        onClick={() => {
          setPresetCursor(presetRowKey(row))
          setPane('right')
        }}
        onDoubleClick={(event) => {
          if (!(event.target as HTMLElement).closest('button')) loadPreset(row, false)
        }}
        className={`al-pick__row ${selected ? 'al-pick__row--cursor' : ''} ${loaded ? LOADED_ROW : ''}`}
        data-testid={`preset-row-${slug}`}
      >
        {preview && (
          <PlayCell
            playing={playing || rendering}
            rendering={rendering}
            onClick={() => (playing || rendering ? preview.stop() : preview.play(devicePresetPatch(instrument, preset)))}
            label={playing || rendering ? `Stop ${preset}` : `Play ${preset}`}
            title={
              playing || rendering
                ? 'Stop'
                : `Hear ${instrument.name} on ${preset} for a few seconds, without loading it`
            }
            testId={`preset-play-${slug}`}
          />
        )}
        <span className={`min-w-0 flex-1 truncate px-1.5 ${row.match ? 'text-al-text' : 'text-al-muted'}`}>
          <Highlight text={preset} query={query} />
        </span>
        <span className="flex shrink-0 items-center gap-1.5 pr-1.5 text-[9px] text-al-dim">
          {loaded && <span className="text-al-accent">on {channelLabel}</span>}
          {instrument.name}
        </span>
        <StarCell
          on={starred.has(key)}
          onToggle={() => prefs.toggleStar(key)}
          name={`${instrument.name} · ${preset}`}
          testId={`preset-star-${slug}`}
          className="border-r-0 border-l"
        />
      </div>
    )
  }

  return (
    <>
      <BlockView
        name={name}
        preset={presetLabel}
        position={
          loading
            ? 'loading…'
            : d.presets.length === 0
              ? 'none'
              : `${onAt >= 0 ? onAt + 1 : '–'} of ${d.presets.length}`
        }
        disabled={loading}
        open={open}
        panelId={panelId}
        canStep={d.presets.length > 0}
        channelLabel={channelLabel}
        onOpen={openFrom}
        onStep={(delta) => {
          const next = stepPreset(d.presets, on?.name ?? null, delta)
          if (next) applyPreset(next.name)
        }}
      />
      <PickerPanel
        open={open}
        anchorRef={anchorRef}
        onClose={close}
        label={`Instrument and preset for ${channelLabel}`}
        id={panelId}
        width={PANEL.width}
        height={PANEL.height}
        searchRef={searchRef}
        onMove={(delta) => {
          if (onPresets) {
            const next = right[cursorStep(rightAt, delta, right.length)]
            if (next) setPresetCursor(presetRowKey(next))
          } else {
            const next = left[cursorStep(leftAt, delta, left.length)]
            if (next) {
              setShownId(next.instrument.id)
              setPresetCursor(null)
            }
          }
        }}
        onSide={(side) => {
          // Right goes into the presets, left comes back; the other way the key is the field's.
          if (side === 'right' && pane === 'left' && right.length > 0) setPane('right')
          else if (side === 'left' && pane === 'right') setPane('left')
          else return false
          return true
        }}
        onEnter={load}
        testId="sound-picker"
      >
        <PickerSearch
          inputRef={searchRef}
          value={query}
          onChange={search}
          placeholder="Search instruments and presets"
          label="Search instruments and presets"
          hint="Type the name of an instrument or of a preset. Up and down move, left and right change column, return loads."
          shown={results.instrumentCount + results.presetCount}
          total={results.total}
          controls={`${panelId}-instruments ${panelId}-presets`}
          activeId={activeId}
          testId="sound-search"
        />
        <ChipRow
          label="What to list"
          end={
            plugins > 0 &&
            filterChip('plugins', 'Plug-ins', 'Only the plug-in instruments found on this machine', plugins)
          }
        >
          <Chip
            label={`On ${channelLabel}`}
            on={onKeys}
            onClick={() => setOnKeys(!onKeys)}
            title={
              onKeys
                ? `What ${channelLabel} plays now stays at the top of the presets. Click to take it away.`
                : `Click to keep what ${channelLabel} plays now at the top of the presets.`
            }
            testId="sound-on-channel"
          />
          {filterChip('instruments', 'Instruments', 'Search the names of instruments only', results.instrumentCount)}
          {filterChip('presets', 'Presets', 'Search the names of presets only', results.presetCount)}
          {filterChip('recent', 'Recent', 'Only what was loaded lately', keptCount(recent) || undefined)}
          {filterChip('starred', 'Starred', 'Only what you starred', keptCount(starred) || undefined)}
        </ChipRow>
        <div className="flex min-h-0 flex-1">
          <div
            id={`${panelId}-instruments`}
            role="listbox"
            aria-label="Instrument"
            className="al-pick__list w-[220px] shrink-0 border-r border-al-border"
            data-testid="instrument-list"
          >
            {[true, false].map((match) => {
              const rows = left.filter((row) => row.match === match)
              if (rows.length === 0) return null
              return (
                <div key={String(match)} role="group">
                  <PickGroup
                    label={!searching ? 'Instruments' : match ? 'Instruments that match' : 'No match'}
                    count={rows.length}
                  />
                  {rows.map((row) => {
                    const { instrument } = row
                    const index = left.indexOf(row)
                    const isShown = instrument === shown
                    const playing = instrument.id === device.id
                    return (
                      <div
                        key={instrument.id}
                        id={leftId(index)}
                        role="option"
                        aria-selected={isShown}
                        title={`${instrument.description} Click to see its presets, double-click to load it onto ${channelLabel}.`}
                        onClick={() => {
                          setShownId(instrument.id)
                          setPresetCursor(null)
                          setPane('left')
                        }}
                        onDoubleClick={(event) => {
                          if (!(event.target as HTMLElement).closest('button')) loadInstrument(instrument, false)
                        }}
                        className={`al-pick__row ${isShown ? (onPresets ? 'al-pick__row--shown' : 'al-pick__row--cursor') : ''}`}
                        data-loaded={playing || undefined}
                        data-testid={`instrument-${instrument.id}`}
                      >
                        <StarCell
                          on={starred.has(deviceKey(instrument.id))}
                          onToggle={() => prefs.toggleStar(deviceKey(instrument.id))}
                          name={instrument.name}
                          testId={`instrument-star-${instrument.id}`}
                        />
                        <span className={`min-w-0 truncate pl-1.5 ${match ? 'text-al-text' : 'text-al-dim'}`}>
                          <Highlight text={instrument.name} query={filter === 'presets' ? '' : query} />
                        </span>
                        {playing && <span className="shrink-0 pl-1.5 text-[9px] text-al-accent">on {channelLabel}</span>}
                        {instrument.id === loadingId && <span className="shrink-0 pl-1.5 text-[9px] text-al-dim">…</span>}
                        <span className="ml-auto flex shrink-0 items-center gap-1 pl-1.5 pr-1.5 font-mono text-[9px] text-al-dim">
                          {searching && !row.byName && instrument.presets.length > 0
                            ? `${row.found} of ${instrument.presets.length}`
                            : instrument.presets.length}
                          {isShown && <ChevronRight />}
                        </span>
                      </div>
                    )
                  })}
                </div>
              )
            })}
            {left.length === 0 && (
              <p className="p-1.5 text-[10px] leading-4 text-al-dim" data-testid="sound-empty">
                {filter === 'starred'
                  ? 'Nothing starred yet. The star on a row keeps it here.'
                  : filter === 'recent'
                    ? 'Nothing loaded yet. What you load from here shows under Recent.'
                    : 'No instruments here.'}
              </p>
            )}
          </div>
          <div
            id={`${panelId}-presets`}
            role="listbox"
            aria-label="Preset"
            className="al-pick__list min-w-0 flex-1"
            data-testid="preset-list"
          >
            {onKeys && (
              <div
                role="presentation"
                className={`al-pick__row cursor-default ${LOADED_ROW}`}
                title={`What ${channelLabel} plays now`}
                data-testid="sound-on-row"
              >
                <span className="min-w-0 flex-1 truncate px-1.5 text-al-text">{on?.name ?? name}</span>
                <span className="flex shrink-0 items-center gap-1.5 pr-1.5 text-[9px] text-al-dim">
                  <span className="text-al-accent">on {channelLabel}</span>
                  {on ? `${name} · playing now` : presetLabel.toLowerCase()}
                </span>
              </div>
            )}
            {shown && (
              <div role="group" aria-label={shown.name}>
                <PickGroup label={shown.name} count={own.length} testId="preset-group-own" />
                {own.map((row, index) => presetRow(row, index))}
                {own.length === 0 && (
                  <p className="border-b border-al-line p-1.5 text-[10px] leading-4 text-al-dim">
                    {shown.presets.length === 0
                      ? `${shown.name} has no presets of its own. Return loads it as it is.`
                      : `None of ${shown.name}’s presets is ${filter === 'recent' ? 'under Recent' : 'starred'}.`}
                  </p>
                )}
              </div>
            )}
            {others.length > 0 && (
              <div role="group" aria-label="In other instruments">
                <PickGroup label="In other instruments" count={others.length} testId="preset-group-others" />
                {others.map((row, index) => presetRow(row, own.length + index))}
              </div>
            )}
          </div>
        </div>
        <div className="flex h-5 shrink-0 items-stretch justify-between border-t border-al-rule bg-al-panel">
          <p className="flex min-w-0 items-center px-1.5 text-[9px] text-al-dim">
            <span className="truncate">
              Type to search instruments and their presets together. Up and down move, return loads.
            </span>
          </p>
          <ActionCell
            onClick={() => load(false)}
            disabled={loading || (!target && (!shown || shown.id === device.id))}
            title={
              target
                ? `Put ${target.instrument.name} under ${channelLabel} on its preset ${target.preset}, and close this`
                : shown && shown.id !== device.id
                  ? `Put ${shown.name} under ${channelLabel} as it is, and close this`
                  : 'Pick another instrument or a preset to load'
            }
            testId="sound-action"
            className="max-w-[60%] shrink-0"
          >
            {action}
          </ActionCell>
        </div>
      </PickerPanel>
    </>
  )
}
