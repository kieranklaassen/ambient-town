import { useEffect, useId, useMemo, useRef, useState, type MouseEvent as ReactMouseEvent, type ReactNode } from 'react'

import { presetParams, resolvePreset, type Device, type DeviceRegistry } from '@kieranklaassen/live-mix'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'
import { infoProps, infoText, useDevice } from '@kieranklaassen/live-mix/react'

import { deviceWords } from '@/audio/device-words'
import { INSTRUMENT_FAMILIES, familyAnswers, instrumentFamily, type InstrumentFamily } from '@/audio/families'
import type { PresetPatch } from '@/audio/factory'
import { clockAt, clockParamOf, withoutClock } from '@/audio/own-clock'
import { TEMPO_BPM, TIME_BASE } from '@/audio/tempo'
import { NOT_IN_THIS_BUILD } from '@/audio/unknown-devices'
import { Matched, PlayCell } from './browser-list'
import { keysLine } from './info-keys'
import type { InstrumentChoice } from './instrument-rack'
import { INSTRUMENT_SKINS } from './instrument-skins'
import {
  atDefaults,
  currentPreset,
  devicePresetPatch,
  presetPreviewId,
  presetSlug,
  stepPreset,
} from './instrument-presets'
import { RECENT_LIMIT, deviceKey, presetKey } from './pick-prefs'
import { matchRanges, queryWords, searchRows, searchScore } from './pick-search'
import {
  ActionCell,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Chip,
  ChipRow,
  KindRail,
  PICKER_SIZE,
  PickGroup,
  PickerPanel,
  PickerSearch,
  PlateSquare,
  PlateTitle,
  SortTick,
  StarCell,
  StaysOpen,
  cursorStep,
  focusCell,
  useRowInView,
} from './picker'
import { usePickPrefs } from './use-pick-prefs'
import { useSwitchedOff } from './use-station-notes'
import { warmTarget } from './warm-intent'

// What the keys play, in one block at the head of the Keys chain: the
// instrument's name and its preset's, the two cells that step through the
// presets, and the picker either name opens. The picker searches the
// instruments and all their presets together, and one return loads an
// instrument and a preset of it in one go. It is laid out as the effect
// picker is: the families beside the list, the instruments, and in the pane at
// the right the instrument in hand with its presets.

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
  /**
   * The family it is listed under and found by (`audio/families.ts`): Drums
   * for a kit, Keys for a piano. Left out, it has none: it is listed after
   * the families, and no family's word finds it.
   */
  family?: InstrumentFamily
  /** What else it is found by, never shown (`audio/device-words.ts`): "theta" finds Binaural. */
  words?: readonly string[]
}

/** The plug-in instruments are a family of their own, after the app's: what a plug-in is cannot be read off it. */
export const PLUGIN_FAMILY: InstrumentFamily = { id: 'plugin', label: 'Plug-ins', words: ['plug-ins', 'plugins'] }

/** The family of the instruments that have none, as the column beside the list and the head over them name it. */
const NO_FAMILY = { id: 'other', label: 'Other' } as const

/** The family an instrument is listed under. */
const familyOf = (instrument: PickInstrument): { id: string; label: string } =>
  instrument.family ?? (instrument.plugin ? PLUGIN_FAMILY : NO_FAMILY)

/** Where a family stands in the list: the bank's order, then the plug-ins, then the instruments with none. */
function familyPlace(family: InstrumentFamily | undefined): number {
  if (!family) return INSTRUMENT_FAMILIES.length + 1
  const at = INSTRUMENT_FAMILIES.findIndex((known) => known.id === family.id)
  return at < 0 ? INSTRUMENT_FAMILIES.length : at
}

/**
 * The instruments of the list with the presets the registry has for each and
 * the family each is listed under, in the list's own order: `soundResults`
 * puts them under their families while nothing is searched for.
 */
export function pickInstruments(
  choices: readonly InstrumentChoice[],
  registry: DeviceRegistry | null,
): PickInstrument[] {
  return choices.map((choice) => {
    const descriptor = registry?.get(choice.id)
    const plugin = descriptor?.kind === 'native' || isNativeDeviceId(choice.id)
    const family = plugin ? PLUGIN_FAMILY : instrumentFamily(choice.id)
    const words = deviceWords(choice.id)
    return {
      ...choice,
      presets: Object.keys(descriptor?.presets ?? {}),
      plugin,
      ...(family ? { family } : {}),
      ...(words.length > 0 ? { words } : {}),
    }
  })
}

/** The most letters of its own words an instrument has over its presets: what stands whole on two lines there. */
const FIRST_WORDS = 96

/**
 * What an instrument says of itself in a few words: its first clause, where that stands whole on two lines,
 * and null where it is longer. The rest of its words are for the info view: the lines are the presets'.
 */
export function firstWords(description: string): string | null {
  const clause = description.split(/[:;.](?:\s|$)/, 1)[0].trim()
  return clause !== '' && clause.length <= FIRST_WORDS ? clause : null
}

/** What the chips under the search narrow the picker to; null narrows nothing. */
export type SoundFilter = 'instruments' | 'presets' | 'recent' | 'starred' | null

/** An instrument in the left column. */
export interface InstrumentRow {
  instrument: PickInstrument
  /** The search found the instrument itself: by its own name, or by its family's ("drums" finds every kit). */
  byName: boolean
  /** It was found by its family and not by its own name: its name does not have every word typed. */
  byFamily?: boolean
  /** It was found by a word it is asked for by and goes by nowhere ("mixer", "acid"): under the ones named so, and under a family. */
  byWord?: boolean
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
  /** The one family listed, by its id; null, or left out, lists them all. */
  family?: string | null
  /** The instrument whose presets the right column shows; null, or one not listed, takes the first of the left column, and none when a search found nothing. */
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
  /**
   * The preset the cursor starts on, counted through `own` and on into
   * `others`: one of the shown instrument named as typed, else the first the
   * search found; -1 when there is none.
   */
  startAt: number
  /**
   * The best answer of the search is a preset, so the cursor starts among
   * the presets: no instrument was found by its own name, and either none
   * by its family or a preset is named just as typed.
   */
  onPreset: boolean
  /** How many instruments of each family the search and the filter leave, whichever family is the one listed. */
  families: ReadonlyMap<string, number>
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

/** A name is what was typed, word for word, whatever the capitals and however the spaces were typed. */
function namedAsTyped(name: string, query: string): boolean {
  return queryWords(name).join(' ') === queryWords(query).join(' ')
}

/**
 * What the picker lists for a search, a filter and a family. Instruments and presets
 * are searched together: an instrument answers by its name or by any preset,
 * and a preset found in another instrument than the one shown is listed
 * under it, with its instrument's name.
 */
export function soundResults({
  instruments,
  query,
  filter,
  family = null,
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
  const filtered = instruments.filter(
    (instrument) => !keeps || kept.has(deviceKey(instrument.id)) || presetsOf(instrument).length > 0,
  )
  const named = new Set(
    filter === 'presets' ? [] : searchRows(filtered, query).map((instrument) => instrument.id),
  )
  // A family's word finds every instrument of the family: "drums" and "beat" the kits, "piano" the keys.
  const words = queryWords(query)
  const inFamily = new Set(
    filter === 'presets'
      ? []
      : filtered.filter((instrument) => familyAnswers(instrument.family, words)).map((instrument) => instrument.id),
  )
  const foundIn = (instrument: PickInstrument) =>
    filter === 'instruments' ? [] : presetsOf(instrument).filter((preset) => presetFound(instrument, preset, query))

  const answers = filtered.map((instrument, index) => {
    const found = searching ? foundIn(instrument).length : presetsOf(instrument).length
    const inName = words.every((word) => instrument.name.toLowerCase().includes(word))
    const byFamily = searching && !inName && inFamily.has(instrument.id)
    const byName = named.has(instrument.id) || byFamily
    const byWord = searching && !inName && !byFamily && named.has(instrument.id)
    return { instrument, byName, ...(byFamily ? { byFamily } : {}), ...(byWord ? { byWord } : {}), found, match: searching ? byName || found > 0 : true, index }
  })
  const families = new Map<string, number>()
  for (const { instrument, match } of answers) {
    if (match) families.set(familyOf(instrument).id, (families.get(familyOf(instrument).id) ?? 0) + 1)
  }
  const rows = answers.filter(({ instrument }) => family === null || familyOf(instrument).id === family)
  const listed = rows.map(({ instrument }) => instrument)
  // With a search: by name first, then by family, then by what else they are asked for by ("strings" is
  // the strings, and then the synthesizer that plays them), then the ones with the most presets found
  // (of two alike, the one that is playing), each in the list's own order, and the rest in it too. With
  // none: family by family, as the heads over them read.
  const rank = (row: (typeof rows)[number]) =>
    !searching ? 0 : !row.match ? 4 : row.byName ? (row.byFamily ? 1 : row.byWord ? 2 : 0) : 3
  const playing = (row: (typeof rows)[number]) => Number(row.instrument.id === loadedId)
  const left = [...rows].sort(
    (a, b) =>
      rank(a) - rank(b) ||
      (searching
        ? rank(a) === 3
          ? b.found - a.found || playing(b) - playing(a)
          : 0
        : familyPlace(a.instrument.family) - familyPlace(b.instrument.family)) ||
      a.index - b.index,
  )

  // The rows keep their order, and the cursor starts on the best answer. An instrument found by its own
  // name: the one named as typed. Else a preset named as typed, in the first instrument that has one.
  // Else an instrument found by its family: the first that is not playing already, so that Return
  // loads one ("pad" with the sine on is the next pad). Else the first preset found.
  const top = searching && left[0]?.match ? left[0] : undefined
  const presetAsTyped = top
    ? left.find((row) => row.found > 0 && foundIn(row.instrument).some((preset) => namedAsTyped(preset, query)))
    : undefined
  const ownName = top !== undefined && top.byName && !top.byFamily
  const onPreset = top !== undefined && !ownName && (!top.byFamily || presetAsTyped !== undefined)
  const start = !top
    ? undefined
    : ownName
      ? left.find((row) => row.byName && namedAsTyped(row.instrument.name, query))
      : (presetAsTyped ?? (top.byFamily ? left.find((row) => row.byFamily && !playing(row)) : undefined))
  // A search that found nothing has no row to start on. The cursor stays on the instrument it was put on
  // while the chip leaves that one listed, and is on none otherwise: not on the first row under No match.
  const first = searching && !left[0]?.match ? undefined : (start ?? left[0])
  const shown = left.find((row) => row.instrument.id === shownId)?.instrument ?? first?.instrument ?? null
  const own: PresetRow[] = shown
    ? presetsOf(shown).map((preset) => ({
        instrument: shown,
        preset,
        match: !searching || (filter !== 'instruments' && presetFound(shown, preset, query)),
      }))
    : []
  // What the search found leads; the rest of the instrument's presets follow in their own order.
  own.sort((a, b) => Number(b.match) - Number(a.match))
  const namedAt = own.findIndex((row) => row.match && namedAsTyped(row.preset, query))
  const others: PresetRow[] =
    searching || keeps
      ? // In the order the instruments stand in at the left while nothing is searched for: family by family.
        (searching ? listed : left.map((row) => row.instrument))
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
    startAt: namedAt >= 0 ? namedAt : [...own, ...others].findIndex((row) => row.match),
    onPreset,
    families,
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

/** The families there is an instrument of, in the order the list has them. */
export function pickFamilies(instruments: readonly PickInstrument[]): { id: string; label: string }[] {
  const found = new Map(
    [...instruments].sort((a, b) => familyPlace(a.family) - familyPlace(b.family)).map((instrument) => [familyOf(instrument).id, familyOf(instrument)]),
  )
  return [...found.values()]
}

/** A stretch of the left column under one head. */
export interface InstrumentSection {
  /** "match" and "rest" for a search, a family's id, "other" for the instruments with no family, "all" where none has one. */
  key: string
  label: string
  /** False for the rows a search found nothing in: they are drawn dim. */
  match: boolean
  rows: InstrumentRow[]
}

/**
 * The left column under its heads. With a search typed, the instruments that
 * answer it and then the rest; with none, the instruments under their
 * families, in the order they are listed. Rows that were given no family at
 * all stand under one head, Instruments.
 */
export function instrumentSections(left: readonly InstrumentRow[], searching: boolean): InstrumentSection[] {
  if (searching) {
    return [
      { key: 'match', label: 'Match', match: true, rows: left.filter((row) => row.match) },
      { key: 'rest', label: 'No match', match: false, rows: left.filter((row) => !row.match) },
    ].filter((section) => section.rows.length > 0)
  }
  if (left.length === 0) return []
  if (!left.some((row) => row.instrument.family)) return [{ key: 'all', label: 'Instruments', match: true, rows: [...left] }]
  const sections: InstrumentSection[] = []
  for (const row of left) {
    const { id: key, label } = familyOf(row.instrument)
    const last = sections[sections.length - 1]
    if (last?.key === key) last.rows.push(row)
    else sections.push({ key, label, match: true, rows: [row] })
  }
  return sections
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
  /** `params` are what the instrument starts on: one of its presets, loaded in the same step. */
  onInstrumentChange: (id: string, params?: Readonly<Record<string, number>>) => void
  /** The channel as the person knows it. */
  channelLabel?: string
  /** Left out, preset rows have no play cell. */
  preview?: PresetPreview | null
  /**
   * Set while the instrument is one this build does not have, kept in the
   * piece as a stand-in (`audio/unknown-devices.ts`): the preset the piece
   * keeps for it, or null when it names none.
   */
  notHere?: { preset: string | null } | null
  /** What stands under the presets: the tuning of what plays here. */
  tuning?: ReactNode
}

/**
 * The Instrument block: two names, each with a chevron, and the cells that
 * step to the preset before and after. Before audio has started there is no
 * instrument to change, so the names are there and the cells are off.
 */
export default function InstrumentBlock(props: InstrumentBlockProps) {
  // On a remote there is no instrument here to change: it is chosen on the main station.
  const chainOff = useSwitchedOff('chain')
  return props.device ? (
    <LoadedBlock {...props} device={props.device} />
  ) : (
    <BlockView
      name={props.name}
      preset="No preset"
      position=""
      disabled
      offInfo={
        chainOff?.info ??
        'Sound is off, so there is no instrument to change yet. Sound turns on with your first click on the page.'
      }
      tuning={props.tuning}
    />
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
  /** Why the names and the cells are off, for the info view. */
  offInfo?: string
  /** The instrument is not in this build: the preset is the one the piece keeps, shown dim, and there is none to step to. */
  notHere?: boolean
  /** The tuning of what plays here, under the presets. */
  tuning?: ReactNode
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
  offInfo,
  notHere = false,
  tuning,
}: BlockViewProps) {
  // What the cells and the count say of an instrument that is not here.
  const keptInfo = `${name} is not in this build, so its presets are not here to step through. The piece keeps the instrument as it came, and a build that has it plays it again.`
  const popup = {
    'aria-haspopup': 'dialog',
    'aria-expanded': open,
    'aria-controls': open ? panelId : undefined,
    disabled,
  } as const
  return (
    <section
      className="lm-device al-inst shrink-0"
      aria-label="Instrument"
      data-open={open || undefined}
      data-testid="device-instrument"
      {...infoProps(
        'Instrument block',
        infoText(
          `What ${channelLabel} plays: the instrument, and under it the preset it is on. Either name opens the picker for every instrument and preset; the two arrows step through the presets.`,
          offInfo,
        ),
      )}
    >
      <h3 className="al-inst__head">Instrument</h3>
      <div className="al-inst__names">
        <button
          type="button"
          {...popup}
          onClick={(event) => onOpen?.(event, 'left')}
          title={`${name} is what ${channelLabel} plays. Click to search every instrument and preset and pick another.`}
          className="al-inst__name"
          data-testid="instrument-name"
          {...infoProps(
            'Instrument',
            open
              ? `${name} is what ${channelLabel} plays. The picker is open: a press on the name that opened it closes it.`
              : offInfo
                ? infoText(`${name} is what ${channelLabel} plays.`, offInfo)
                : `${name} is what ${channelLabel} plays. A press opens the picker on the instruments, to search every instrument and preset and load another.`,
          )}
        >
          <span className="min-w-0 truncate">{name}</span>
          <ChevronDown />
        </button>
        <button
          type="button"
          {...popup}
          onClick={(event) => onOpen?.(event, 'right')}
          title={`The preset ${name} is on. Click to search every instrument and preset and pick another.`}
          className="al-inst__name"
          data-usual={canStep || notHere ? undefined : ''}
          data-testid="instrument-preset"
          {...infoProps(
            'Preset',
            open
              ? `Names the preset ${name} is on. The picker is open: a press on the name that opened it closes it.`
              : offInfo
                ? infoText(`Names the preset ${name} is on.`, offInfo)
                : notHere
                  ? `${name} is not in this build. Where the piece names a preset for it, the name is shown here and kept with the piece. A press opens the picker, to search every instrument and preset.`
                  : canStep
                    ? `Names the preset ${name} is on: Default while every knob is where the instrument starts, No preset when the knobs fit none. A press opens the picker with the cursor among the presets.`
                    : `${name} has no presets of its own. A press opens the picker, to search every instrument and preset.`,
          )}
        >
          <span className={`min-w-0 truncate${notHere ? ' text-al-dim' : ''}`}>{preset}</span>
          <ChevronDown />
        </button>
      </div>
      {/* Where there is no preset to step to, and nothing else to say, the list over it says so by itself. */}
      <div className="al-inst__steps" data-none={position === '' || position === 'none' ? '' : undefined}>
        <button
          type="button"
          disabled={disabled || !canStep}
          onClick={() => onStep?.(-1)}
          aria-label="Previous preset"
          title={`Step to the preset before this one, without opening the list`}
          className="al-inst__arrow"
          data-testid="preset-previous"
          {...infoProps(
            'Previous preset',
            disabled || !canStep
              ? (offInfo ?? (notHere ? keptInfo : `${name} has no presets to step through.`))
              : `Steps ${name} to the preset before this one, without opening the picker. From the first it goes round to the last, and with no preset on it takes the last.`,
          )}
        >
          <ChevronLeft />
        </button>
        <span
          {...infoProps(
            'Preset position',
            offInfo ??
              (notHere
                ? keptInfo
                : canStep
                  ? `Which of the presets of ${name} is on, counted in the order the two arrows step through, out of how many it has. A dash stands for none of them.`
                  : `${name} has no presets of its own, so there is nothing to count.`),
          )}
          data-testid="preset-position"
        >
          {position}
        </span>
        <button
          type="button"
          disabled={disabled || !canStep}
          onClick={() => onStep?.(1)}
          aria-label="Next preset"
          title={`Step to the next preset, without opening the list`}
          className="al-inst__arrow"
          data-testid="preset-next"
          {...infoProps(
            'Next preset',
            disabled || !canStep
              ? (offInfo ?? (notHere ? keptInfo : `${name} has no presets to step through.`))
              : `Steps ${name} to the next preset, without opening the picker. From the last it goes round to the first, and with no preset on it takes the first.`,
          )}
        >
          <ChevronRight />
        </button>
      </div>
      {tuning}
    </section>
  )
}

/** What a filter chip does now, for the info view; `count` is the number on it, left out when it holds nothing. */
function filterInfo(id: Exclude<SoundFilter, null>, on: boolean, count: number | undefined): string {
  switch (id) {
    case 'instruments':
      return infoText(
        on
          ? 'On now: the search looks at the names of instruments only, so no preset answers it. A press lets it find presets again.'
          : 'Makes the search look at the names of instruments only, not at their presets. With nothing typed the lists stay as they are.',
        'The number counts the instruments the search and the lit chip leave.',
      )
    case 'presets':
      return infoText(
        on
          ? 'On now: the search looks at the names of presets only, so an instrument is found by its presets and not by its own name. A press lets it find instruments by name again.'
          : 'Makes the search look at the names of presets only, not at the names of instruments. With nothing typed the lists stay as they are.',
        'The number counts the presets the search and the lit chip leave.',
      )
    case 'recent':
      return infoText(
        on
          ? 'On now: only the instruments and presets loaded lately are listed, an instrument staying for a preset of its own. A press lists everything again.'
          : count === undefined
            ? 'None of these instruments or presets was loaded lately, so it would list nothing. What is loaded onto the channel shows under it.'
            : 'Narrows both columns to the instruments and presets loaded lately; an instrument stays for a preset of its own.',
        count !== undefined && `The number counts them. The page remembers its last ${RECENT_LIMIT} picks, in this browser.`,
      )
    case 'starred':
      return infoText(
        on
          ? 'On now: only the starred instruments and presets are listed, an instrument staying for a starred preset of its own. A press lists everything again.'
          : count === undefined
            ? 'Nothing here is starred yet, so it would list nothing. The star on a row keeps the row under it.'
            : 'Narrows both columns to the instruments and presets you starred; an instrument stays for a starred preset of its own.',
        count !== undefined && 'The number counts them.',
      )
  }
}

/** An instrument's own line for the info view, where it has one and the box has `room` for it. */
const aboutInstrument = (instrument: PickInstrument, room: number) =>
  instrument.description !== instrument.name && instrument.description.length <= room ? instrument.description : null

/** What the chips narrow the lists to: one of the row under the search, and one of the families beside the list. */
interface Narrowed {
  filter: SoundFilter
  family: string | null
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
  notHere = null,
  tuning,
}: InstrumentBlockProps & { device: Device }) {
  const d = useDevice(device, registry ? { registry } : {})
  const { starred, recent, prefs } = usePickPrefs()
  const panelId = useId()
  const anchorRef = useRef<HTMLElement | null>(null)
  const searchRef = useRef<HTMLInputElement>(null)

  // The preset picked last, for telling two presets apart that fit the knobs at once.
  const [last, setLast] = useState<{ deviceId: string; preset: string } | null>(null)
  // A row of steps runs at the piece's tempo, whatever its preset was made at: it is on that preset all the same.
  const told = withoutClock(device.params)
  const on = currentPreset(d.presets, d.values, told, last?.deviceId === device.id ? last.preset : null)
  const onAt = on ? d.presets.findIndex((preset) => preset.name === on.name) : -1
  // An instrument that is not here has no presets to be on: the block shows the one the piece keeps for it.
  const presetLabel = notHere
    ? (notHere.preset ?? NOT_IN_THIS_BUILD)
    : (on?.name ?? (d.presets.length === 0 ? 'No presets' : atDefaults(d.values, told) ? 'Default' : 'No preset'))

  function applyPreset(preset: string) {
    // The call the panel's own preset list made: through the arrangement where the instrument is in it.
    // One with a clock of its own keeps it with the piece's: the preset's other knobs are what is asked for.
    const clock = clockParamOf(device.params)
    const descriptor = clock === undefined ? undefined : registry?.get(device.id)
    if (clock !== undefined && descriptor && TIME_BASE === 'bpm') {
      const found = resolvePreset(descriptor, preset)
      const params = presetParams(descriptor, found)
      d.applyPreset({ ...found, params: { ...params, [clock]: clockAt(TEMPO_BPM, params[clock], device.params[clock]) } })
    } else d.applyPreset(preset)
    setLast({ deviceId: device.id, preset })
    prefs.noteRecent(presetKey(device.id, preset))
  }

  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [onKeys, setOnKeys] = useState(true)
  const [{ filter, family }, setNarrowed] = useState<Narrowed>({ filter: null, family: null })
  const [pane, setPane] = useState<Pane>('left')
  const [shownId, setShownId] = useState<string | null>(null)
  const [presetCursor, setPresetCursor] = useState<string | null>(null)
  // The column the picker opened on: the cursor is back there when a search is emptied.
  const openedOn = useRef<Pane>('left')

  const instruments = useMemo(
    () => (open ? pickInstruments(choices, registry) : []),
    [open, choices, registry],
  )
  const results = useMemo(
    () => soundResults({ instruments, query, filter, family, shownId, loadedId: device.id, starred, recent }),
    [instruments, query, filter, family, shownId, device.id, starred, recent],
  )
  const families = useMemo(() => pickFamilies(instruments), [instruments])
  const { left, shown, own, others } = results
  const right = [...own, ...others]
  // -1 while no instrument is shown: Down then goes to the first row and Up to the last.
  const leftAt = left.findIndex((row) => row.instrument === shown)
  // The cursor starts on the preset named as typed, else on the first the search found.
  const rightAt = Math.max(
    0,
    presetCursor === null ? results.startAt : right.findIndex((row) => presetRowKey(row) === presetCursor),
  )
  const onPresets = pane === 'right' && right.length > 0
  const target = onPresets ? right[rightAt] : null
  const leftId = (index: number) => `${panelId}-instrument-${index}`
  const rightId = (index: number) => `${panelId}-preset-${index}`
  const activeId = onPresets ? rightId(rightAt) : shown ? leftId(leftAt) : undefined
  useRowInView(activeId, open)
  // Another search, or a chip that leaves other rows or another order of them, is another list: it
  // starts from its top and then shows the cursor's row. A row is named by where it stands, so the first
  // row of one search and of the next are one name, and a list scrolled by hand would stay in the tail
  // of what did not match. A chip that leaves the rows as they are leaves the list where it is, and so
  // does a row that comes or goes under the chip that is lit: a star taken off, a load that is kept.
  const instrumentList = useRef<HTMLDivElement>(null)
  const leftOrder = left.map((row) => row.instrument.id).join()
  const listedAs = useRef({ query, filter, family, leftOrder })
  useEffect(() => {
    const was = listedAs.current
    listedAs.current = { query, filter, family, leftOrder }
    if (was.query === query && ((was.filter === filter && was.family === family) || was.leftOrder === leftOrder)) return
    if (instrumentList.current) instrumentList.current.scrollTop = 0
    if (activeId) document.getElementById(activeId)?.scrollIntoView?.({ block: 'nearest' })
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [query, filter, family, leftOrder])

  const searching = query.trim() !== ''
  const loading = loadingId !== null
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

  // A pick of another instrument holds the names from the moment it is made, and a held cell takes no
  // focus: the panel that shuts on the pick cannot hand the keys back to its cell, and they would stay
  // on nothing. The cell is owed them, and takes them when the instrument is ready, unless a press put
  // them somewhere meanwhile.
  const owedFocus = useRef(false)
  useEffect(() => {
    if (loading || !owedFocus.current) return
    owedFocus.current = false
    const active = document.activeElement
    if (!active || active === document.body) focusCell(anchorRef.current)
  }, [loading, open])
  // A press or a key while it loads is the person going elsewhere, and a press on the field leaves the
  // keys on the page on purpose: the cell is owed nothing then. The pick's own press or key comes before
  // the debt is made (this listens on the way down, the pick is made on the way up), so it lets nothing go.
  useEffect(() => {
    const letGo = () => {
      owedFocus.current = false
    }
    document.addEventListener('pointerdown', letGo, true)
    document.addEventListener('keydown', letGo, true)
    return () => {
      document.removeEventListener('pointerdown', letGo, true)
      document.removeEventListener('keydown', letGo, true)
    }
  }, [])

  function openFrom(event: ReactMouseEvent<HTMLButtonElement>, from: Pane) {
    if (open) {
      close()
      return
    }
    anchorRef.current = event.currentTarget
    setQuery('')
    setOnKeys(true)
    const all: Narrowed = { filter: null, family: null }
    setNarrowed(all)
    openedOn.current = from === 'right' && d.presets.length > 0 ? 'right' : 'left'
    startOver(all)
    setOpen(true)
  }

  /** Each opening starts on what is loaded: the instrument, or its preset. So does a search that is emptied again. */
  function startOver(under: Narrowed) {
    setShownId(device.id)
    setPresetCursor(on ? `${device.id}\u0000${on.name}` : null)
    // A chip can leave what is loaded out of the presets. The cursor keeps to the left then: among the
    // presets it would land on another row, which Return would load over what plays.
    setPane(openedOn.current === 'right' && loadedListed(under) ? 'right' : 'left')
  }

  /** Whether what is loaded is among the presets a chip leaves listed: the preset that is on, or any of the instrument's where none is. */
  function loadedListed(under: Narrowed): boolean {
    // With no chip lit every instrument and every preset is listed, and the picker opens with none lit.
    if (under.filter === null && under.family === null) return true
    const back = soundResults({ instruments, query: '', ...under, shownId: device.id, loadedId: device.id, starred, recent })
    return back.shown?.id === device.id && (on ? back.own.some((row) => row.preset === on.name) : back.own.length > 0)
  }

  function search(value: string) {
    setQuery(value)
    aim(value, { filter, family })
  }

  /** Puts the cursor where a search starts under the chips. */
  function aim(value: string, under: Narrowed) {
    // An emptied field is the list as it opened. Every row answers no word at all, and the first of
    // them is not what was asked for: Return there would load it over what plays.
    if (value.trim() === '') {
      startOver(under)
      return
    }
    // A new search starts at its best answer: an instrument found by name, else a preset found, and of
    // either the one named as typed before the first that only has the words.
    const next = soundResults({ instruments, query: value, ...under, shownId: null, loadedId: device.id, starred, recent })
    // One that finds nothing has no answer to start at: the cursor goes back
    // to what plays, as when the picker opens, and Return there loads nothing.
    const found = next.left[0]?.match ?? false
    setShownId(found ? (next.shown?.id ?? null) : device.id)
    setPresetCursor(null)
    setPane(
      found && next.onPreset && next.own.length + next.others.length > 0
        ? 'right'
        : 'left',
    )
  }

  function loadInstrument(instrument: PickInstrument, keepOpen: boolean) {
    if (instrument.id === device.id) return
    // What was being heard off to the side stops: the loaded one plays from here.
    preview?.stop()
    prefs.noteRecent(deviceKey(instrument.id))
    onInstrumentChange(instrument.id)
    if (!keepOpen) {
      owedFocus.current = true
      close()
    }
  }

  function loadPreset(row: PresetRow, keepOpen: boolean) {
    preview?.stop()
    if (row.instrument.id === device.id) {
      applyPreset(row.preset)
    } else {
      // A preset of another instrument: the instrument starts on the preset's
      // values, in the one edit that swaps it. Nothing is left to do once it
      // has loaded, so it lands whether or not this block is still on screen.
      const descriptor = registry?.get(row.instrument.id)
      if (!descriptor) return
      const params = presetParams(descriptor, resolvePreset(descriptor, row.preset))
      setLast({ deviceId: row.instrument.id, preset: row.preset })
      prefs.noteRecent(presetKey(row.instrument.id, row.preset))
      onInstrumentChange(row.instrument.id, params)
      if (!keepOpen) owedFocus.current = true
    }
    if (!keepOpen) close()
  }

  function load(keepOpen: boolean) {
    if (target) loadPreset(target, keepOpen)
    else if (shown) loadInstrument(shown, keepOpen)
  }

  /** A chip of either row pressed. */
  function narrow(next: Narrowed) {
    setNarrowed(next)
    setPresetCursor(null)
    if (!searching) return
    // With a word typed the chip changes what the search finds. The cursor stays on a row that still
    // answers it. A row the search put it on that no longer does is not left for Return to load: the
    // cursor goes where the search puts it under the chip, and back to what plays when it finds nothing.
    const under = soundResults({ instruments, query, ...next, shownId, loadedId: device.id, starred, recent })
    // A preset the search found is such a row too: its instrument may still answer (by its family,
    // or by a preset kept under the chip) while no preset of the search's is left to be on.
    const presetGone = onPresets && target?.match === true && under.startAt < 0
    if (presetGone || !under.left.find((row) => row.instrument.id === shownId)?.match) aim(query, next)
  }

  const filterChip = (id: Exclude<SoundFilter, null>, label: string, title: string, count?: number) => (
    <Chip
      key={id}
      label={label}
      count={count}
      on={filter === id}
      onClick={() => narrow({ filter: filter === id ? null : id, family })}
      title={title}
      testId={`sound-filter-${id}`}
      info={infoProps(label, filterInfo(id, filter === id, count))}
    />
  )

  const says = shown && shown.description !== shown.name ? firstWords(shown.description) : null

  const action = loading
    ? `Loading ${choices.find((choice) => choice.id === loadingId)?.name ?? 'the instrument'}…`
    : target
      ? (
          <>
            Load{' '}
            {/* Left out on a phone where the head of the pane says it, so the preset is read whole. */}
            <span className={target.instrument === shown ? 'al-pick__of' : undefined}>{target.instrument.name} · </span>
            {target.preset}
          </>
        )
      : shown
        ? shown.id === device.id
          ? `${shown.name} is on ${channelLabel}`
          : `Load ${shown.name}`
        : 'Nothing to load'

  const presetRow = (row: PresetRow, index: number) => {
    const { instrument, preset } = row
    // The head of the pane names the instrument shown: a row names its own only where it is another.
    const elsewhere = instrument !== shown
    const key = presetKey(instrument.id, preset)
    const slug = `${instrument.id}-${presetSlug(preset)}`
    const previewId = presetPreviewId(instrument.id, preset)
    const playing = preview?.playingId === previewId
    const rendering = preview?.renderingId === previewId
    const selected = onPresets && index === rightAt
    const loaded = instrument.id === device.id && preset === on?.name
    // What loading the row does, for the info view.
    const loads =
      instrument.id === device.id
        ? `puts it on ${instrument.name} at once`
        : `loads ${instrument.name} onto ${channelLabel} already on this preset, in one step that one undo takes back`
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
        className={`al-pick__row ${selected ? 'al-pick__row--cursor' : ''} ${loaded ? 'al-pick__row--loaded' : ''}`}
        data-elsewhere={elsewhere || undefined}
        data-testid={`preset-row-${slug}`}
        data-warm={preview ? warmTarget('device-preset', `${instrument.id}:${preset}`) : undefined}
        {...infoProps(
          'Preset',
          infoText(
            loaded
              ? `${instrument.name} is on ${preset} now: it is what ${channelLabel} plays.`
              : selected
                ? `The cursor is on ${preset}: Return ${loads}, as a double-click does, and closes the panel.`
                : `Puts the cursor on ${preset}. A double-click ${loads}, and closes the panel.`,
            !row.match && 'Dimmed: the search did not find it. It is listed with the rest of its instrument.',
          ),
        )}
      >
        {preview && (
          <PlayCell
            playing={playing || rendering}
            rendering={rendering}
            onClick={() => {
              if (playing || rendering) return preview.stop()
              // The cursor goes to what is heard: Return then loads it.
              setPresetCursor(presetRowKey(row))
              setPane('right')
              preview.play(devicePresetPatch(instrument, preset))
            }}
            label={playing || rendering ? `Stop ${preset}` : `Play ${preset}`}
            title={
              playing || rendering
                ? 'Stop'
                : `Hear ${instrument.name} on ${preset} for a few seconds, without loading it`
            }
            testId={`preset-play-${slug}`}
            info={
              rendering
                ? 'Calls the preview off while it is still being rendered.'
                : playing
                  ? 'Stops the preview. Nothing else changes.'
                  : `Plays a short phrase on ${instrument.name} with ${preset}, without loading it: what ${channelLabel} plays stays as it is. The cursor goes to the row, so Return then loads what you are hearing.`
            }
          />
        )}
        <span className={`al-pick__name ${row.match ? '' : 'al-pick__name--off'}`}>
          <Matched text={preset} query={query} />
        </span>
        {(loaded || elsewhere) && (
          <span className="al-pick__beside">
            {loaded && <span className="al-pick__on">on {channelLabel}</span>}{' '}
            {elsewhere && instrument.name}
          </span>
        )}
        <StarCell
          on={starred.has(key)}
          onToggle={() => prefs.toggleStar(key)}
          name={`${instrument.name} · ${preset}`}
          testId={`preset-star-${slug}`}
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
            : notHere
              ? NOT_IN_THIS_BUILD.toLowerCase()
              : d.presets.length === 0
                ? 'none'
                : `${onAt >= 0 ? onAt + 1 : '–'} of ${d.presets.length}`
        }
        disabled={loading}
        open={open}
        panelId={panelId}
        canStep={!notHere && d.presets.length > 0}
        notHere={notHere !== null}
        tuning={tuning}
        channelLabel={channelLabel}
        onOpen={openFrom}
        onStep={(delta) => {
          const next = stepPreset(d.presets, on?.name ?? null, delta)
          if (next) applyPreset(next.name)
        }}
        offInfo={loading ? 'An instrument is loading. The names and the cells are held until it is ready.' : undefined}
      />
      <PickerPanel
        open={open}
        anchorRef={anchorRef}
        onClose={close}
        label={`Instrument and preset for ${channelLabel}`}
        id={panelId}
        width={PICKER_SIZE.width}
        height={PICKER_SIZE.height}
        searchRef={searchRef}
        onType={(char) => search(query + char)}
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
        info={infoProps(
          'Instrument picker',
          `Every instrument and all their presets under one search: a column of families, the instruments, and at the right the one shown with its presets. Return loads what the cursor is on onto ${channelLabel}. Escape or a press outside closes it.`,
        )}
      >
        <div className="al-pick__top">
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
            info={infoProps(
              'Search',
              'Finds instruments and presets by name as you type, both at once, and lights the letters it found. A family finds its instruments too: drums or beat the drums, piano the keys, bass the basses. The cursor goes to the best match: an instrument found by name, else a preset, in each case one named just as typed before the others. A family’s word puts it on an instrument of the family that is not playing yet, unless a preset is named just as typed. Up and Down move it, Left and Right change column, Return loads.',
            )}
            countInfo={infoProps(
              'Count',
              results.instrumentCount + results.presetCount === results.total
                ? `Instruments and presets counted together: ${results.total} in all. With a search typed or a chip lit it counts the ones they leave, out of this number.`
                : `How many instruments and presets the search and the lit chip leave, counted together, out of the ${results.total} there are.`,
            )}
          />
        </div>
        <ChipRow
          label="What to list"
          info={infoProps(
            'What to list',
            'Chips for what the lists hold: one is on at a time, and a second press puts it out. The tick at the end, Show what plays, keeps what plays now at the top of the presets and hides nothing.',
          )}
          end={
            <SortTick
              label="Show what plays"
              on={onKeys}
              onClick={() => setOnKeys(!onKeys)}
              title={
                onKeys
                  ? `What ${channelLabel} plays now stays at the top of the presets. Click to take it away.`
                  : `Click to keep what ${channelLabel} plays now at the top of the presets.`
              }
              testId="sound-on-channel"
              info={infoProps(
                'Show what plays',
                onKeys
                  ? `Keeps what ${channelLabel} plays now in a row at the top of the presets, whatever is searched, to compare against. It is on: a press takes the row away.`
                  : `Puts what ${channelLabel} plays now in a row at the top of the presets and keeps it there whatever is searched. It is off now.`,
              )}
            />
          }
        >
          {filterChip('instruments', 'Instruments', 'Search the names of instruments only', results.instrumentCount)}
          {filterChip('presets', 'Presets', 'Search the names of presets only', results.presetCount)}
          {filterChip('recent', 'Recent', 'Only what was loaded lately', keptCount(recent) || undefined)}
          {filterChip('starred', 'Starred', 'Only what you starred', keptCount(starred) || undefined)}
        </ChipRow>
        <div className="al-pick__body al-pick__body--two">
          <KindRail
            label="Family of instruments"
            one="family"
            many="instruments"
            kinds={families.map(({ id, label }) => ({
              id,
              label,
              testId: id === PLUGIN_FAMILY.id ? 'sound-filter-plugins' : `sound-family-${id}`,
            }))}
            counts={results.families}
            on={family}
            here={shown ? familyOf(shown).id : undefined}
            onChange={(next) => narrow({ filter, family: next })}
          />
          <div
            id={`${panelId}-instruments`}
            role="listbox"
            aria-label="Instrument"
            className="al-pick__list"
            data-testid="instrument-list"
            ref={instrumentList}
            // A list that scrolls is a Tab stop of the browser's own making: the keys reach its rows from the search field.
            tabIndex={-1}
            data-warm-list=""
            {...infoProps(
              'Instruments',
              `The instruments ${channelLabel} can play, under their families: the pads first and the drums last, as the Presets list has its groups. With a search typed the ones that match lead and the rest follow under No match. A press on a row shows it at the right with its presets; the number on a row counts them.`,
            )}
          >
            {instrumentSections(left, searching).map(({ key, label, match, rows }) => {
              return (
                <div key={key} role="group" aria-label={label}>
                  <PickGroup
                    label={label}
                    // The families beside the list have their numbers.
                    count={key === 'match' || key === 'rest' || key === 'all' ? rows.length : undefined}
                    testId={`instrument-group-${key}`}
                    info={
                      key === 'match'
                        ? infoProps(
                            'Instruments that match',
                            'Heads the instruments that answer the search: the ones found by their own name first, then the ones of a family the search names (drums, piano, bass), then the ones with a preset that was found, most presets first. The number counts them.',
                          )
                        : key === 'rest'
                          ? infoProps(
                              'No match',
                              'Heads the instruments the search found nothing in, by name, by family or by preset. They stay listed and can still be shown and loaded. The number counts them.',
                            )
                          : key === 'all'
                            ? infoProps(
                                'Instruments',
                                'Heads the instruments listed now: all of them, or what a lit chip leaves. The number counts them.',
                              )
                            : infoProps(
                                label,
                                `Heads one family of instruments, ${label}: the ones most of whose presets are ${label} in the Presets list. The families stand in the order of that list's groups, and the search finds a family by its name.`,
                              )
                    }
                  />
                  {rows.map((row) => {
                    const { instrument } = row
                    const index = left.indexOf(row)
                    const isShown = instrument === shown
                    const playing = instrument.id === device.id
                    // What the row is and does now, for the info view.
                    const aside =
                      instrument.id === loadingId
                        ? `, which is loading onto ${channelLabel} now,`
                        : playing
                          ? `, which ${channelLabel} plays now,`
                          : ''
                    const does = [
                      isShown
                        ? `The presets of ${instrument.name}${aside} are shown at the right.`
                        : `Shows the presets of ${instrument.name}${aside} at the right.`,
                      aside
                        ? ''
                        : `${isShown && !onPresets ? 'The cursor is on it: Return or a double-click' : 'A double-click'} loads it onto ${channelLabel} as it is, with no preset, and closes the panel.`,
                      searching && !row.byName && instrument.presets.length > 0
                        ? 'The numbers say how many of its presets the search found.'
                        : 'The number counts its presets.',
                    ]
                      .filter(Boolean)
                      .join(' ')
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
                        data-warm={warmTarget('device', instrument.id)}
                        {...infoProps('Instrument', infoText(does, aboutInstrument(instrument, 299 - does.length)))}
                      >
                        <PlateSquare skin={INSTRUMENT_SKINS[instrument.id]} testId={`instrument-plate-${instrument.id}`} />
                        <span className={`al-pick__name ${match ? '' : 'al-pick__name--off'}`}>
                          <Matched text={instrument.name} query={filter === 'presets' ? '' : query} />
                        </span>
                        {playing && <span className="al-pick__on">on {channelLabel}</span>}
                        {instrument.id === loadingId && <span className="al-pick__beside">…</span>}
                        <span className="al-pick__beside">
                          {searching && !row.byName && instrument.presets.length > 0
                            ? `${row.found} of ${instrument.presets.length}`
                            : instrument.presets.length}
                        </span>
                        <StarCell
                          on={starred.has(deviceKey(instrument.id))}
                          onToggle={() => prefs.toggleStar(deviceKey(instrument.id))}
                          name={instrument.name}
                          testId={`instrument-star-${instrument.id}`}
                        />
                      </div>
                    )
                  })}
                </div>
              )
            })}
            {left.length === 0 && (
              <p
                className="al-pick__line"
                data-testid="sound-empty"
                {...(family !== null
                  ? infoProps(
                      'No instruments',
                      'The chips that are on leave no instrument to list. A second press on the family that is on, or on the chip over the lists, brings the others back.',
                    )
                  : filter === 'starred'
                    ? infoProps(
                        'Nothing starred',
                        'No instrument and no preset is starred yet. The star on a row keeps the row under the Starred chip; a second press on the chip lists everything again.',
                      )
                    : filter === 'recent'
                      ? infoProps(
                          'Nothing recent',
                          'No instrument and no preset was loaded lately. What is loaded from this picker, or stepped to with the two preset cells, shows under the Recent chip; a second press on the chip lists everything again.',
                        )
                      : infoProps('No instruments', 'There is no instrument to list here.'))}
              >
                {family !== null
                  ? 'No instruments under these chips.'
                  : filter === 'starred'
                    ? 'Nothing starred yet. The star on a row keeps it here.'
                    : filter === 'recent'
                      ? 'Nothing loaded yet. What you load from here shows under Recent.'
                      : 'No instruments here.'}
              </p>
            )}
          </div>
          <div
            className="al-pick__detail"
            data-testid="sound-detail"
            {...infoProps(
              'About the instrument',
              shown
                ? `The instrument shown in the list, to look through before loading it: what it is, and its presets, each of which can be heard and loaded from its row. Nothing here changes what ${channelLabel} plays until it is loaded.`
                : 'Describes the instrument the cursor is on. It is empty now, as the search and the chips leave none to show.',
            )}
          >
            {shown && (
              <>
                <PlateTitle
                  name={shown.name}
                  skin={INSTRUMENT_SKINS[shown.id]}
                  testId="sound-detail-head"
                  info={infoProps(
                    'Shown instrument',
                    'The instrument whose presets are under this line, on the colour of its plate where it has a look of its own: the square on its row is the same colour.',
                  )}
                  star={
                    <StarCell
                      on={starred.has(deviceKey(shown.id))}
                      onToggle={() => prefs.toggleStar(deviceKey(shown.id))}
                      name={shown.name}
                      testId="sound-detail-star"
                    />
                  }
                />
                {/* The family is lit beside the list, so it is said here only where the instrument has no words of its own. */}
                {(shown.plugin || !says) && (
                  <p
                    className="al-pick__kind"
                    {...infoProps(
                      'Family',
                      shown.plugin
                        ? 'A plug-in is not built in: the desktop app found it on this machine.'
                        : infoText(
                            'Its family, one of those beside the list, and where it is from: built in says the app comes with it.',
                            aboutInstrument(shown, 180),
                          ),
                    )}
                  >
                    {shown.plugin ? 'Plug-in' : `${familyOf(shown).label} · built in`}
                  </p>
                )}
                {says && (
                  <p
                    className="al-pick__says"
                    title={shown.description}
                    data-testid="sound-detail-says"
                    {...infoProps('What it is', shown.description)}
                  >
                    {says}
                  </p>
                )}
              </>
            )}
            {onKeys && (
              <p
                className="al-pick__now"
                title={`What ${channelLabel} plays now`}
                data-testid="sound-on-row"
                {...infoProps(
                  `On ${channelLabel}`,
                  `What ${channelLabel} plays now, kept over the presets while Show what plays is ticked. It is there to read: a press on it does nothing.`,
                )}
              >
                <span className="al-pick__on">on {channelLabel}</span>
                <span className="al-pick__name">{on ? `${name} · ${on.name}` : name}</span>
                {!on && <span className="al-pick__aside">{presetLabel.toLowerCase()}</span>}
              </p>
            )}
            <div
              id={`${panelId}-presets`}
              role="listbox"
              aria-label="Preset"
              className="al-pick__list al-pick__list--in"
              data-testid="preset-list"
              // A list that scrolls is a Tab stop of the browser's own making: the keys reach its rows from the search field.
              tabIndex={-1}
              data-warm-list=""
              {...infoProps(
                'Presets',
                'The presets of the instrument named over them. With a search typed the ones it found lead, the rest follow dimmed, and what it found in other instruments comes under them. A double-click on a row loads it.',
              )}
            >
              {shown && (
                <div role="group" aria-label={shown.name}>
                  {/* The head of the pane names the instrument already: its presets have a head only where others stand under them. */}
                  {others.length > 0 && (
                    <PickGroup
                      label="Presets"
                      count={own.length}
                      testId="preset-group-own"
                      info={infoProps(
                        'Presets',
                        `Heads the presets of ${shown.name}, the instrument named over the list. The number counts them.`,
                      )}
                    />
                  )}
                  {own.map((row, index) => presetRow(row, index))}
                  {own.length === 0 && (
                    <p
                      className="al-pick__line"
                      {...(shown.presets.length === 0
                        ? infoProps(
                            'No presets',
                            `${shown.name} has no presets of its own: it loads as it is, from its row at the left.`,
                          )
                        : infoProps(
                            'No presets here',
                            `${shown.name} is listed for itself: none of its presets is ${filter === 'recent' ? 'among the ones loaded lately' : 'starred'}.`,
                          ))}
                    >
                      {shown.presets.length === 0
                        ? `${shown.name} has no presets of its own.${shown.id === device.id ? '' : ' Return loads it as it is.'}`
                        : `None of ${shown.name}’s presets is ${filter === 'recent' ? 'under Recent' : 'starred'}.`}
                    </p>
                  )}
                </div>
              )}
              {others.length > 0 && (
                <div role="group" aria-label="In other instruments">
                  <PickGroup
                    label="In other instruments"
                    count={others.length}
                    testId="preset-group-others"
                    info={infoProps(
                      'In other instruments',
                      `Heads presets of instruments other than the one shown: ${
                        searching ? 'the ones the search found' : filter === 'recent' ? 'the ones loaded lately' : 'the starred ones'
                      }. Each row names its instrument, and loading one swaps the instrument and puts the preset on in one step.`,
                    )}
                  />
                  {others.map((row, index) => presetRow(row, own.length + index))}
                </div>
              )}
            </div>
            <div className="al-pick__does">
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
                info={infoProps(
                  'Load',
                  infoText(
                    loading
                      ? 'Held while the instrument picked before is still loading.'
                      : target
                        ? target.instrument.id === device.id
                          ? `Puts the preset ${target.preset} on ${target.instrument.name}, which ${channelLabel} plays already, and closes the panel.`
                          : `Loads ${target.instrument.name} onto ${channelLabel} already on its preset ${target.preset}, in one step, and closes the panel.`
                        : shown && shown.id !== device.id
                          ? `Loads ${shown.name} onto ${channelLabel} as it is, with no preset, and closes the panel.`
                          : shown
                            ? `${shown.name} plays on ${channelLabel} already, so there is nothing to load. Move the cursor to another instrument, or to a preset at the right.`
                            : left.length > 0
                              ? 'The search found nothing, and what plays is not in this list, so there is nothing to load. Up or Down puts the cursor on a row under No match.'
                              : 'Nothing is listed, so there is nothing to load.',
                    !loading &&
                      (target || (shown && shown.id !== device.id)) &&
                      `${keysLine('Enter')} With Shift held the panel stays open.`,
                  ),
                )}
              >
                {action}
              </ActionCell>
              <StaysOpen
                info={infoProps(
                  'Load and keep open',
                  infoText(
                    'Loads what the cursor is on and leaves the panel open, to try another after it. Return alone loads it and closes the panel.',
                    keysLine('Shift+Enter'),
                  ),
                )}
              >
                loads and stays open
              </StaysOpen>
            </div>
          </div>
        </div>
      </PickerPanel>
    </>
  )
}
