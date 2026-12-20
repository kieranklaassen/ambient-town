import { useEffect, useMemo, useState, type ReactNode } from 'react'

import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
  soundAtTempo,
  transposeFactorySound,
  transposeWords,
  type FactoryPack,
  type FactoryPreset,
  type FactorySound,
} from '@kieranklaassen/live-mix/dsp'
import { Choice, Dropdown, Hint, infoProps, Row } from '@kieranklaassen/live-mix/react'

import {
  CHAINS,
  PRESETS,
  instrumentName,
  type ChainPatch,
  type PresetPatch,
} from '@/audio/factory'
import { CHAIN_PACKS, PACKS, PACK_CHAIN_COUNT, loadPackChains, loadPacks, packById, shelved } from '@/audio/factory-packs'
import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'
import { instrumentIdOfPatch, instrumentPatchId } from '@/audio/instrument-preview'
import type { MadeInstrument } from '@/audio/made-instruments'
import { soundTempo } from '@/audio/render-jobs'
import { CHAIN_GROUPS_FOR, chainSteps } from './chain-rows'
import { DEVICE_CHANNELS, type ActiveSound, type DeviceChannel } from './device-strip'
import { CrossMark, type PreviewModeProps } from './browser-list'
import PatchBrowser, { type PatchContext, type PatchRow } from './patch-browser'
import { chainKey, soundKey } from './pick-prefs'
import type { FactorySampleItem } from './sample-browser'
import type { FactoryPreview } from './use-factory-preview'
import { usePackChains } from './use-pack-chains'
import { usePackPresets } from './use-pack-presets'
import { OWN_GROUP_INFO, instrumentRow } from './your-instruments'

/** The factory sounds as the Samples tab lists them: kind and length are known before one is rendered. */
export const FACTORY_SAMPLE_ITEMS: readonly FactorySampleItem[] = FACTORY_SAMPLES.map(
  ({ id, name, url, sound }) => ({
    id,
    name,
    url,
    kind: sound.kind,
    durationSec: sound.durationSec,
    description: sound.description,
  }),
)

/**
 * The factory sounds as listed when the piece is `shift` semitones from the
 * bank's own key and at `bpm`: each named and described where it then sounds
 * ("Low drone D" is "Low drone A" in E minor), and a sound that keeps time
 * (a drum loop, a pulse) as long as it is at that tempo, which is as many
 * beats as it is written. The id stays, so it is the same sound to the
 * strokes painted with it.
 */
export function factorySampleItems(shift: number, bpm?: number): readonly FactorySampleItem[] {
  const timed = FACTORY_SAMPLES.some(({ sound }) => soundTempo(sound, bpm) !== undefined)
  if (shift === 0 && !timed) return FACTORY_SAMPLE_ITEMS
  return FACTORY_SAMPLES.map(({ id, url, sound }) => {
    const moved = shift === 0 ? sound : transposeFactorySound(sound, shift)
    return {
      id,
      name: moved.name,
      url,
      kind: sound.kind,
      durationSec: soundAtTempo(sound, soundTempo(sound, bpm)).durationSec,
      description: moved.description,
    }
  })
}

/** What a factory sound is called `shift` semitones from the bank's own key. */
export function factorySoundName(sound: FactorySound, shift: number): string {
  return shift !== 0 && sound.words ? transposeWords(sound.words.name, shift) : sound.name
}

/**
 * The packs' sounds as the Samples tab lists them when the piece is `shift`
 * semitones from the bank's own key, each with the pack it is from. There are
 * thousands, so only their words are moved here; the notes and devices of one
 * move when it is rendered.
 */
export function packSampleItems(samples: readonly FactorySample[], shift: number): readonly FactorySampleItem[] {
  return samples.map(({ id, url, sound }) => ({
    id,
    name: factorySoundName(sound, shift),
    url,
    kind: sound.kind,
    durationSec: sound.durationSec,
    description: shift !== 0 && sound.words ? transposeWords(sound.words.description, shift) : sound.description,
    pack: sound.pack,
  }))
}

// The Add effect place lists chains too, and reads these where it does.
export { CHAIN_GROUPS_FOR, chainSteps }

const CATEGORY_LABELS = new Map(
  [...FACTORY_PRESET_CATEGORIES, ...FACTORY_CHAIN_CATEGORIES].map(({ id, label }) => [id, label]),
)

function presetRow(patch: PresetPatch): PatchRow<PresetPatch> {
  const instrument = instrumentName(patch.instrument.deviceId)
  const category = CATEGORY_LABELS.get(patch.category) ?? patch.category
  return { patch, detail: instrument, meta: `${instrument} · ${category}` }
}

/** A pack's preset as a row: found by its pack's name too, and in an instrument's pack by its direction, which the footer says. */
function packRow(patch: FactoryPreset): PatchRow<PresetPatch> {
  const pack = patch.pack === undefined ? undefined : packById(patch.pack)
  return { ...presetRow(patch), source: [pack?.name, patch.direction].filter(Boolean).join(' · ') }
}

/** A preset inside its instrument's pack: it stands under its direction, and says what kind of preset it is where every other list says the instrument. */
function directionRow(patch: FactoryPreset): PatchRow<PresetPatch> {
  const row = presetRow(patch)
  return { ...row, detail: CATEGORY_LABELS.get(patch.category), also: row.detail, groupId: patch.direction }
}

/** Which presets or chains a list holds: every one, the bank's own, or one pack's by its id. */
export type PackChoice = string
export const ALL_PACKS: PackChoice = 'all'
export const FACTORY_ONLY: PackChoice = 'factory'
export const PACK_CHOICE_STORAGE_KEY = 'ambient-live.preset-pack'
/** The Chains list keeps a choice of its own. */
export const CHAIN_PACK_STORAGE_KEY = 'ambient-live.chain-pack'

/** The pack chosen on the last visit, if it is still one of `packs`: the ones the list has anything of. */
function storedPackChoice(key: string, packs: readonly FactoryPack[]): PackChoice {
  try {
    const stored = window.localStorage.getItem(key)
    if (stored === FACTORY_ONLY || (stored !== null && packs.some((pack) => pack.id === stored))) return stored
  } catch {
    // Storage blocked: the list starts on every pack.
  }
  return ALL_PACKS
}

/** A chain with its devices by name in order: its row draws them as chips, and a search finds it by them. */
function chainRow(patch: ChainPatch): PatchRow<ChainPatch> {
  const steps = chainSteps(patch)
  return {
    patch,
    meta: `${steps.length} ${steps.length === 1 ? 'effect' : 'effects'}`,
    steps,
  }
}

/** A pack's chain as a row: found by its pack's name too, which the footer says. */
function packChainRow(patch: ChainPatch & { pack?: string }): PatchRow<ChainPatch> {
  const pack = patch.pack === undefined ? undefined : packById(patch.pack)
  return { ...chainRow(patch), source: pack?.name }
}

const PRESET_ROWS: PatchRow<PresetPatch>[] = PRESETS.map(presetRow)
const NO_ROWS: PatchRow<PresetPatch>[] = []

const CHAIN_ROWS: PatchRow<ChainPatch>[] = CHAINS.map(chainRow)
const NO_CHAIN_ROWS: PatchRow<ChainPatch>[] = []

const channelLabel = (id: DeviceChannel) => DEVICE_CHANNELS.find((channel) => channel.id === id)!.label

/** What each channel is, as the Onto bar's cells say it in the info view. */
const CHANNEL_INFO: Record<DeviceChannel, string> = {
  instrument: 'the instrument you play from the keys and the chords',
  sound: 'one painted sound, that of the selected stroke or else the brush',
  input: 'the live input',
  master: 'the whole mix, after every other channel',
}

const NOTHING_LOADED: ReadonlyMap<string, string> = new Map()

const NONE_MADE: readonly never[] = []

/** What a fetch of the packs that failed leaves to do: a press fetches again, or only a reload does. */
type PacksFailed = false | 'press' | 'reload'

/**
 * The Pack field of a list as the list holds it: which pack it is on, kept
 * under `key` for the next visit, and the fetch of what the packs have for it.
 */
function usePackChoice(key: string, packs: readonly FactoryPack[], load: () => Promise<unknown>) {
  const [pack, setPack] = useState<PackChoice>(() => storedPackChoice(key, packs))
  const [failed, setFailed] = useState<PacksFailed>(false)
  // The packs are fetched when the page is up (index.tsx); a list that opens before that, or after a fetch that failed, asks again.
  // A browser that failed to load a script once fails the same one again without asking the network, so a press made with the page online that fetched nothing leaves the reload.
  const fetch = (pressed = false) => {
    setFailed(false)
    load().catch(() => setFailed(pressed && navigator.onLine !== false ? 'reload' : 'press'))
  }
  useEffect(() => fetch(), [])
  const choose = (choice: PackChoice) => {
    setPack(choice)
    try {
      window.localStorage.setItem(key, choice)
    } catch {
      // Storage full or blocked: the choice holds for this visit only.
    }
  }
  return { pack, choose, failed, fetch }
}

const presetsOf = (pack: FactoryPack) => pack.count
const chainsOf = (pack: FactoryPack) => pack.chains

interface PackBarProps {
  /** What the list holds, for the words and the test ids. */
  noun: 'preset' | 'chain'
  /** The packs the field offers: the ones that have any of them. */
  packs: readonly FactoryPack[]
  /** How many of them a pack holds. */
  held: (pack: FactoryPack) => number
  /** How many the bank itself has. */
  bankCount: number
  value: PackChoice
  onChange: (choice: PackChoice) => void
  /** What the packs hold is not here yet. */
  waiting: boolean
  failed: PacksFailed
  /** Fetches it again: the press a fetch that failed offers. */
  onFetch: () => void
  /** For the info view, what the field says while the list holds the bank alone, and what a pack of them is: the bar says after it how many the list holds. */
  bankInfo: string
  allInfo: string
}

/**
 * The Pack bar of the Presets list and of the Chains list: which of them the
 * list holds. Every pack, the factory ones alone, or one pack, which is then
 * described under the field. Until what the packs hold has arrived a line
 * says so, and says what mends a fetch that failed.
 */
function PackBar({ noun, packs, held, bankCount, value, onChange, waiting, failed, onFetch, bankInfo, allInfo }: PackBarProps) {
  const plural = `${noun}s`
  const chosen = packs.find((pack) => pack.id === value)
  const packCount = packs.reduce((sum, pack) => sum + held(pack), 0)
  // More than a screen of packs is listed by its shelves; the ones with chains all stand on one.
  const shelves = shelved(packs)
  const option = (pack: FactoryPack) => (
    <option key={pack.id} value={pack.id}>
      {waiting ? pack.name : `${pack.name} · ${held(pack)}`}
    </option>
  )
  return (
    <div className="al-head__pack" data-testid={`${noun}-packs`} data-pack={value}>
      <div className="al-head__field" data-one={value === ALL_PACKS ? undefined : ''} title={`Which ${plural} the list holds: every pack, the factory ${plural}, or one pack`}>
        <Dropdown
          label="Pack"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          // As the Samples' Pack field: a name and count wider than the field end in dots, so a count is never read short.
          data-testid={`${noun}-pack`}
          {...infoProps(
            'Pack',
            chosen
              ? `The list ${waiting ? 'will hold' : 'holds'} the ${held(chosen)} ${plural} of ${chosen.name}${waiting ? ' once the packs have arrived' : ''}: ${chosen.description} All packs shows every ${noun} again.`
              : value === FACTORY_ONLY
                ? bankInfo
                : `${allInfo} ${waiting ? `They have not arrived yet, so the list holds the ${bankCount} factory ${plural}; with them it holds ${bankCount + packCount}.` : `All packs shows them with the factory ${plural}, ${bankCount + packCount} in all.`}`,
          )}
        >
          {/* A count is of what is here, as in the Samples' Pack field: until the packs' have arrived every pack's list is the factory ones alone and one pack's is empty. */}
          <option value={ALL_PACKS}>All packs · {waiting ? bankCount : bankCount + packCount}</option>
          <option value={FACTORY_ONLY}>Factory · {bankCount}</option>
          {shelves.length > 1
            ? shelves.map((shelf) => (
                <optgroup key={shelf.name} label={shelf.name}>
                  {shelf.packs.map(option)}
                </optgroup>
              ))
            : packs.map(option)}
        </Dropdown>
        {/* On one pack the list is a few hundred of thousands, and the field alone does not say so: a cross in the place of the field's arrow is the way back to all of them. */}
        {value !== ALL_PACKS && (
          <button
            type="button"
            className="al-cell"
            onClick={() => onChange(ALL_PACKS)}
            data-testid={`${noun}-pack-all`}
            {...infoProps(
              'All packs',
              `The list holds ${chosen ? `one pack's ${plural}` : `the factory ${plural} alone`}. A press shows every ${noun} again${waiting ? '' : `, ${bankCount + packCount} in all`}.`,
            )}
          >
            <CrossMark />
            <span className="sr-only">All{!waiting && ` ${bankCount + packCount}`}</span>
          </button>
        )}
      </div>
      {chosen && (
        <Hint
          className="al-head__line"
          title={chosen.description}
          data-testid={`${noun}-pack-note`}
          {...infoProps(chosen.name, `What this pack is: ${chosen.description}`)}
        >
          <span className="line-clamp-2">{chosen.description}</span>
        </Hint>
      )}
      {waiting && value !== FACTORY_ONLY && (
        // The words of a fetch that failed are what says how it is mended, so where the pane is too narrow for them on one row they take a second.
        <Hint className="al-head__line" data-testid={`${noun}-packs-waiting`}>
          {failed === 'reload' ? (
            <span
              data-testid={`${noun}-packs-reload`}
              {...infoProps(
                'Reload for the packs',
                `The ${plural} of the packs did not arrive, and a press did not fetch them: a browser that failed to load them once does not ask again until the page is loaded anew. Reload the page to fetch them. The factory ${plural} are here meanwhile.`,
              )}
            >
              The packs did not arrive. Reload the page to fetch them.
            </span>
          ) : failed ? (
            <button
              type="button"
              onClick={onFetch}
              className="al-head__retry"
              data-testid={`${noun}-packs-retry`}
              {...infoProps(
                'Fetch the packs',
                `The ${plural} of the packs did not arrive, as when the page is offline. A press fetches them again. The factory ${plural} are here meanwhile.`,
              )}
            >
              The packs did not arrive. Press to fetch them again.
            </button>
          ) : (
            <span
              {...infoProps('Fetching the packs', `The ${plural} of the packs are fetched once the page is up, and kept from then on. The factory ${plural} are here meanwhile.`)}
            >
              Fetching the packs…
            </span>
          )}
        </Hint>
      )}
    </div>
  )
}

interface PresetBrowserProps extends PreviewModeProps {
  enabled: boolean
  /** False while an instrument is loading: a preset waits its turn. */
  canLoad?: boolean
  /** The preset on the instrument channel, until the instrument is changed by hand. */
  loadedId: string | null
  /** The instrument on Keys now: its sounds are the first chip. Left out, the chips start at All. */
  instrumentId?: string
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (preset: PresetPatch) => void
  onPreview: (preset: PresetPatch) => void
  /** Presets made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly PresetPatch[]
  onDelete?: (preset: PresetPatch) => void
  /** The preset just made, by id: the list picks it. */
  reveal?: string | null
  /** The row that makes a new preset in words: it heads the list, where what it makes is kept. */
  make?: ReactNode
  /**
   * The instruments of the person's own: rows of the list like any preset,
   * first under Made, ahead of the presets made in the app.
   */
  instruments?: readonly MadeInstrument[]
  /** The one of them this piece plays, by id: its row is the loaded one, and its cross refuses. */
  playingInstrumentId?: string | null
  onLoadInstrument?: (id: string) => void
  onPreviewInstrument?: (id: string) => void
  /** The cross on an instrument's row; left out, their rows have none (a remote). */
  onDeleteInstrument?: (id: string) => void
  /** What a picked instrument has at the foot of the list beyond Audition and Load: Edit, Rename, and writing it out. */
  instrumentActions?: (instrument: MadeInstrument) => ReactNode
  /** Under the list: what the last thing done to an instrument had to say. */
  note?: ReactNode
}

const NO_INSTRUMENTS: readonly MadeInstrument[] = []

/**
 * Instrument presets: the picked one loads, instrument and effects, onto the
 * Keys channel. The instruments of the person's own are rows of the same
 * list, at its head under Made with the presets made in the app.
 */
export function PresetBrowser({
  enabled,
  canLoad,
  loadedId,
  instrumentId,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
  reveal,
  make,
  instruments = NO_INSTRUMENTS,
  playingInstrumentId = null,
  onLoadInstrument,
  onPreviewInstrument,
  onDeleteInstrument,
  instrumentActions,
  note,
  previewMode,
  onPreviewModeChange,
}: PresetBrowserProps) {
  // What was made here, in one group: the person's instruments as the library keeps them, then the presets made in the app.
  const fixed = onDeleteInstrument === undefined
  const madeRows = useMemo(
    () => [...instruments.map((instrument) => instrumentRow(instrument, { playing: instrument.id === playingInstrumentId, fixed })), ...made.map(presetRow)],
    [instruments, playingInstrumentId, fixed, made],
  )
  /** The instrument a row is, where it is one. */
  const instrumentOf = (patch: PresetPatch) => {
    const id = instrumentIdOfPatch(patch.id)
    return id === null ? undefined : instruments.find((instrument) => instrument.id === id)
  }
  const keys = channelLabel('instrument')
  const packPresets = usePackPresets()
  const { pack, choose: choosePack, failed: packsFailed, fetch: fetchPacks } = usePackChoice(PACK_CHOICE_STORAGE_KEY, PACKS, loadPacks)
  const rows = useMemo(() => {
    if (pack === FACTORY_ONLY || packPresets.length === 0) return pack === FACTORY_ONLY || pack === ALL_PACKS ? PRESET_ROWS : NO_ROWS
    if (pack === ALL_PACKS) return [...PRESET_ROWS, ...packPresets.map(packRow)]
    // Inside one pack every row is from it: the footer need not say so.
    return packPresets.filter((preset) => preset.pack === pack).map(packById(pack)?.directions ? directionRow : presetRow)
  }, [pack, packPresets])
  // An instrument's pack lists its presets by its directions, every other list by what kind of preset each is.
  const categories = useMemo(
    () => packById(pack)?.directions?.map(({ name }) => ({ id: name, label: name })) ?? FACTORY_PRESET_CATEGORIES,
    [pack],
  )
  const packsWaiting = PACKS.length > 0 && packPresets.length === 0
  // The sounds made for the instrument that is loaded: the chip is on until another is picked.
  const context = useMemo((): PatchContext<PresetPatch> | undefined => {
    if (instrumentId === undefined) return undefined
    const name = instrumentName(instrumentId)
    return {
      label: name,
      sign: 'keys',
      title: `The sounds made for ${name}, the instrument on ${keys} now`,
      has: (row) => row.patch.instrument.deviceId === instrumentId,
      rest: 'in other instruments',
    }
  }, [instrumentId, keys])
  // The instrument the piece plays is the loaded row; a preset loaded since is, in its place.
  const loadedRow = loadedId ?? (playingInstrumentId !== null ? instrumentPatchId(playingInstrumentId) : null)
  const loadedOn = useMemo(
    () => (loadedRow ? new Map([[loadedRow, keys]]) : NOTHING_LOADED),
    [loadedRow, keys],
  )
  return (
    <PatchBrowser
      noun="preset"
      thing="sound"
      pickKey={soundKey}
      context={context}
      rows={rows}
      made={madeRows}
      madeInfo={OWN_GROUP_INFO}
      onDelete={
        onDelete || onDeleteInstrument
          ? (preset) => {
              const id = instrumentIdOfPatch(preset.id)
              if (id === null) onDelete?.(preset)
              else onDeleteInstrument?.(id)
            }
          : undefined
      }
      reveal={reveal}
      head={make}
      footerActions={instrumentActions ? (row) => {
        const instrument = instrumentOf(row.patch)
        return instrument ? instrumentActions(instrument) : null
      } : undefined}
      note={note}
      categories={categories}
      groupInfo={categories === FACTORY_PRESET_CATEGORIES ? undefined : 'One of the ten directions this instrument is played in, with the presets written for it.'}
      enabled={enabled}
      canLoad={canLoad}
      loadedOn={loadedOn}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      previewSec={preview.durationSec}
      onLoad={(preset) => {
        const id = instrumentIdOfPatch(preset.id)
        if (id === null) onLoad(preset)
        else onLoadInstrument?.(id)
      }}
      onPreview={(preset) => {
        const id = instrumentIdOfPatch(preset.id)
        if (id === null) onPreview(preset)
        else onPreviewInstrument?.(id)
      }}
      onStopPreview={preview.stop}
      loadLabel={`Load onto ${keys}`}
      addName="Make a new preset"
      addShows="Shows the ways to add an instrument preset: in words, which the agent makes, and from an instrument file of another tool."
      loadHint={`Puts this instrument and its effects on ${keys}, in place of what is there`}
      auditionInfo="Eight seconds of the preset playing a phrase. A granular synth or sampler is heard on the brush."
      loadInfo={`Puts this instrument, with its settings and its effects, on ${keys} in place of what is there. The bottom bar turns to ${keys} to show it, and undo takes it back.`}
      holdInfo="Held while another instrument is loading. The preset can load once that one has landed."
      detailInfo={categories === FACTORY_PRESET_CATEGORIES ? 'At the right is its instrument.' : 'At the right is what kind of preset it is.'}
      error={error ?? preview.error}
      previewMode={previewMode}
      onPreviewModeChange={onPreviewModeChange}
      pack={PACKS.length > 0 ? (
        <PackBar
          noun="preset"
          packs={PACKS}
          held={presetsOf}
          bankCount={PRESETS.length}
          value={pack}
          onChange={choosePack}
          waiting={packsWaiting}
          failed={packsFailed}
          onFetch={() => fetchPacks(true)}
          bankInfo={`The list holds the ${PRESETS.length} factory presets alone, twenty or more for each instrument. All packs adds the ${PACKS.length} packs: a hundred presets each, and five hundred in an instrument's own.`}
          allInfo={`Which presets the list holds. A pack is a hundred presets that share one idea: a scene carried across every instrument, or one thing in harmony, melody, time or playing, on the instruments it is for. A pack under Instruments is one instrument's own five hundred, in ten directions. There are ${PACKS.length}. Typing the name of a pack in the search lists its presets.`}
        />
      ) : undefined}
    />
  )
}

interface OntoBarProps {
  /** What goes onto the channel, for the words and the test ids. */
  noun: 'chain' | 'effect'
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Strokes channel edits, if there is one. */
  sound: ActiveSound | null
}

/**
 * The Onto bar of a list of chains or of effects: the channel what is picked
 * goes on, which is the channel the bottom bar shows. On Strokes it names the
 * sound, or says that there is none to go onto yet.
 */
export function OntoBar({ noun, channel, onChannelChange, sound }: OntoBarProps) {
  const needsSound = channel === 'sound' && !sound
  const chain = noun === 'chain'
  const one = chain ? 'a chain' : 'an effect'
  return (
    <div className="al-head__under">
      <Row
        name="Onto"
        title={`The channel ${one} goes on: the one shown in the device strip`}
        data-testid={`${noun}-target`}
        data-channel={channel}
        {...infoProps(
          'Onto',
          `The channel ${one} goes on. It is the channel the bottom bar shows, so a pick here turns the bottom bar to it as well.`,
        )}
      >
        <Choice
          fill
          label="Onto"
          value={channel}
          onChange={onChannelChange}
          className="al-head__onto"
          options={DEVICE_CHANNELS.map(({ id, label }) => ({
            value: id,
            label,
            props: {
              'data-testid': `${noun}-target-${id}`,
              ...infoProps(
                label,
                channel === id
                  ? `${chain ? 'Chains load onto' : 'Effects are added to'} ${label} now: ${CHANNEL_INFO[id]}. The bottom bar shows the same channel.`
                  : `Aims the ${noun}s at ${label}: ${CHANNEL_INFO[id]}. The bottom bar turns to ${label} too.`,
              ),
            },
          }))}
        />
      </Row>
      {channel === 'sound' && sound && (
        <Hint
          className="al-head__line al-head__line--one al-head__sound"
          data-testid={`${noun}-onto-sound`}
          {...infoProps(
            'Sound',
            `What ${one} goes onto here: the sound of the selected stroke, or else the brush. The dot is its colour on the field.`,
          )}
        >
          <i aria-hidden="true" style={sound.colour ? { background: `var(--lm-brush-${sound.colour})`, borderColor: 'transparent' } : undefined} />
          {sound.name}
        </Hint>
      )}
      {needsSound && (
        <Hint
          className="al-head__line"
          data-testid={`${noun}-needs-sound`}
          {...infoProps(
            'No sound yet',
            `Strokes has no sound to put ${one} on. Pick a sample as the brush, or select a stroke on the field, and ${one} can ${chain ? 'load onto' : 'go onto'} it.`,
          )}
        >
          Pick a sound first, then {chain ? 'load a chain onto' : 'add an effect to'} it.
        </Hint>
      )}
    </div>
  )
}

interface ChainBrowserProps extends PreviewModeProps {
  enabled: boolean
  /** The channel shown in the device strip: where a chain goes. */
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Sound channel edits, if there is one. */
  sound: ActiveSound | null
  /** The chain on each channel now, where one was loaded and is still there. */
  loadedOn: Readonly<Partial<Record<DeviceChannel, string>>>
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (chain: ChainPatch) => void
  onPreview: (chain: ChainPatch) => void
  /** Chains made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly ChainPatch[]
  onDelete?: (chain: ChainPatch) => void
  /** The chain just made, by id: the list picks it. */
  reveal?: string | null
  /** The row that makes a new chain in words: it heads the list, where what it makes is kept. */
  make?: ReactNode
}

/** Effect chains: the picked one replaces the effects of the channel lit in the Onto bar. */
export function ChainBrowser({
  enabled,
  channel,
  onChannelChange,
  sound,
  loadedOn,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
  reveal,
  make,
  previewMode,
  onPreviewModeChange,
}: ChainBrowserProps) {
  const needsSound = channel === 'sound' && !sound
  const madeRows = useMemo(() => made.map(chainRow), [made])
  const packChains = usePackChains()
  const { pack, choose: choosePack, failed: packsFailed, fetch: fetchPacks } = usePackChoice(CHAIN_PACK_STORAGE_KEY, CHAIN_PACKS, loadPackChains)
  const rows = useMemo(() => {
    if (pack === FACTORY_ONLY || packChains.length === 0) return pack === FACTORY_ONLY || pack === ALL_PACKS ? CHAIN_ROWS : NO_CHAIN_ROWS
    if (pack === ALL_PACKS) return [...CHAIN_ROWS, ...packChains.map(packChainRow)]
    // Inside one pack every row is from it: the footer need not say so.
    return packChains.filter((chain) => chain.pack === pack).map(chainRow)
  }, [pack, packChains])
  const packsWaiting = CHAIN_PACKS.length > 0 && packChains.length === 0
  // A chain on two channels says both: "on Keys, Master".
  const where = useMemo(() => {
    const places = new Map<string, string>()
    for (const { id, label } of DEVICE_CHANNELS) {
      const chainId = loadedOn[id]
      if (!chainId) continue
      const before = places.get(chainId)
      places.set(chainId, before ? `${before}, ${label}` : label)
    }
    return places
  }, [loadedOn])
  const target = channelLabel(channel)
  const onto = channel === 'sound' && sound ? `${target} (${sound.name})` : target
  // The groups that suit the channel lit in Onto lead the list; the others follow, none is hidden.
  const context = useMemo((): PatchContext<ChainPatch> => {
    const lead = CHAIN_GROUPS_FOR[channel]
    return {
      label: `For ${target}`,
      sign: 'channel',
      title: `Puts the chains that suit ${target} first: ${lead.map((id) => CATEGORY_LABELS.get(id) ?? id).join(', ')}`,
      has: (row) => lead.includes(row.patch.category),
      lead,
    }
  }, [channel, target])
  return (
    <PatchBrowser
      noun="chain"
      pickKey={chainKey}
      context={context}
      rows={rows}
      made={madeRows}
      onDelete={onDelete}
      reveal={reveal}
      head={make}
      categories={FACTORY_CHAIN_CATEGORIES}
      enabled={enabled}
      canLoad={!needsSound}
      loadedOn={where}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      previewSec={preview.durationSec}
      onLoad={onLoad}
      onPreview={onPreview}
      onStopPreview={preview.stop}
      loadLabel={`Load onto ${target}`}
      addName="Make a new chain"
      addShows="Shows the row that makes a chain of effects from a few words: the agent picks the effects and their settings."
      loadHint={`Replaces the effects on ${channel === 'sound' && sound ? `${target} (${sound.name})` : target} with this chain`}
      auditionInfo={
        channel === 'sound' && sound
          ? `Eight seconds of the chain at work on ${sound.name}, the sound it would go onto.`
          : needsSound
            ? 'Eight seconds of the chain at work on a dry electric piano, as there is no sound to hear it on.'
            : 'Eight seconds of the chain at work on a dry electric piano. With Onto on Strokes, it is heard on the painted sound instead.'
      }
      loadInfo={`Replaces the effects on ${onto} with the effects of this chain. Undo takes it back.`}
      holdInfo={`Held until there is a sound: ${target} has none to put a chain on. Pick a sample as the brush, or select a stroke on the field.`}
      detailInfo="Its effects are beside its name, or under it in the order the signal runs through them."
      error={error ?? preview.error}
      previewMode={previewMode}
      onPreviewModeChange={onPreviewModeChange}
      // Only the packs that have chains are offered; with none, the list is the factory chains and has no pack field.
      pack={CHAIN_PACKS.length > 0 ? (
        <PackBar
          noun="chain"
          packs={CHAIN_PACKS}
          held={chainsOf}
          bankCount={CHAINS.length}
          value={pack}
          onChange={choosePack}
          waiting={packsWaiting}
          failed={packsFailed}
          onFetch={() => fetchPacks(true)}
          bankInfo={`The list holds the ${CHAINS.length} factory chains alone. All packs adds the ${PACK_CHAIN_COUNT} chains of the packs.`}
          allInfo={`Which chains the list holds. A pack's chains are effect chains in the pack's own idea of sound, for any channel; ${CHAIN_PACKS.length === 1 ? 'one pack has' : `${CHAIN_PACKS.length} packs have`} them.`}
        />
      ) : undefined}
    >
      <OntoBar noun="chain" channel={channel} onChannelChange={onChannelChange} sound={sound} />
    </PatchBrowser>
  )
}
