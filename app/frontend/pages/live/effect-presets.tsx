import { useId, useMemo, useRef, useState } from 'react'

import type { Device, DeviceRegistry, Preset } from '@kieranklaassen/live-mix'
import { infoProps, infoText, useDevice } from '@kieranklaassen/live-mix/react'

import { describeFactoryDevice, type ChainPatch } from '@/audio/factory'
import { LOADED_ROW, PlayCell } from './browser-list'
import { savedAsPreset } from './effect-preset-save'
import { keysLine } from './info-keys'
import { atDefaults, currentPreset, presetSlug, retiredPresets, stepPreset } from './instrument-presets'
import { RECENT_LIMIT, presetKey } from './pick-prefs'
import { matchRanges, searchScore } from './pick-search'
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
import { savedPresetsOf, useSavedEffectPresets } from './saved-effect-presets'
import { usePickPrefs } from './use-pick-prefs'
import { TWO_PRESSES_INFO, useTwoPresses } from './use-two-presses'
import { warmTarget } from './warm-intent'

// An effect's own presets, on the effect itself: the name of the one it is
// on, the two cells that step to the one before and after, and the list the
// name opens, to search, hear and star them. It is the Instrument block's
// preset row and picker, for one effect of a chain. The presets the person
// saved from the effect (the save cell among its tools) lead the list, each
// with a cell that deletes it.

const PANEL = { width: 300, height: 340 } as const

/** Hearing an effect on a preset before it is loaded: the page's chain preview. */
export interface EffectPreview {
  /** The preview sounding now, and the one being rendered before it sounds. */
  playingId: string | null
  renderingId: string | null
  play: (chain: ChainPatch) => void
  stop: () => void
}

/** The id a preview of an effect's own preset goes by: what its play cell lights up for. */
export function effectPresetPreviewId(deviceId: string, preset: string): string {
  return `effect-preset:${deviceId}:${preset}`
}

/**
 * One effect on one of its own presets as a chain: what the preview renders.
 * A preset the person saved is given by its knob values, as it is applied.
 */
export function effectPresetPatch(
  device: { id: string; name: string },
  preset: string,
  params?: Readonly<Record<string, number>>,
): ChainPatch {
  return {
    id: effectPresetPreviewId(device.id, preset),
    name: `${device.name} · ${preset}`,
    category: 'preview',
    description: '',
    effects: [params ? { deviceId: device.id, params: { ...params } } : { deviceId: device.id, preset }],
  }
}

/** Whether a preview can render the effect: the library's own devices can, a hosted plug-in or a browser node cannot. */
export function effectCanPreview(deviceId: string): boolean {
  return describeFactoryDevice(deviceId) !== undefined
}

/** What narrows the list besides the search; null narrows nothing. */
export type EffectPresetFilter = 'recent' | 'starred' | null

export interface EffectPresetRow {
  preset: string
  /** The search found it; the rest follow, dimmed. */
  match: boolean
}

interface EffectPresetRowsInput {
  deviceId: string
  presets: readonly string[]
  query: string
  filter: EffectPresetFilter
  starred: ReadonlySet<string>
  recent: readonly string[]
}

/** An effect's presets as its list shows them: what the search found first, then the rest in their own order. */
export function effectPresetRows({
  deviceId,
  presets,
  query,
  filter,
  starred,
  recent,
}: EffectPresetRowsInput): EffectPresetRow[] {
  const kept = new Set(filter === 'recent' ? recent : filter === 'starred' ? starred : [])
  const listed = filter ? presets.filter((preset) => kept.has(presetKey(deviceId, preset))) : presets
  const searching = query.trim() !== ''
  const rows = listed.map((preset) => ({
    preset,
    match:
      !searching || (searchScore({ name: preset, more: [] }, query) !== null && matchRanges(preset, query).length > 0),
  }))
  return [...rows.filter((row) => row.match), ...rows.filter((row) => !row.match)]
}

interface EffectPresetsProps {
  device: Device
  registry: DeviceRegistry | null
  /** The channel the effect is on, as the person knows it. */
  channelLabel: string
  /** Left out, the rows have no play cell. */
  preview?: EffectPreview | null
  /** The cell's test id; its parts are `<id>-name`, `<id>-previous`, `<id>-next`. */
  testId: string
}

/**
 * The preset cell of one effect: nothing for an effect with no presets of
 * its own (a hosted plug-in keeps its own in its window).
 */
export default function EffectPresets({ device, registry, channelLabel, preview = null, testId }: EffectPresetsProps) {
  const d = useDevice(device, registry ? { registry } : {})
  const { starred, recent, prefs } = usePickPrefs()
  const saved = useSavedEffectPresets()
  const twoPresses = useTwoPresses()
  const panelId = useId()
  const anchorRef = useRef<HTMLButtonElement | null>(null)
  const searchRef = useRef<HTMLInputElement>(null)

  // The preset picked last, for telling two presets apart that put the knobs in the same place.
  // One saved from this effect counts as picked: a copy kept under a new name is what the effect is on.
  const lastSaved = saved.last?.deviceId === device.id ? saved.last : null
  const [last, setLast] = useState<string | null>(lastSaved?.name ?? null)
  const [heardOf, setHeardOf] = useState(lastSaved)
  if (lastSaved !== heardOf) {
    setHeardOf(lastSaved)
    if (lastSaved) setLast(lastSaved.name)
  }
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [filter, setFilter] = useState<EffectPresetFilter>(null)
  const [cursor, setCursor] = useState<string | null>(null)

  const name = d.descriptor?.name ?? device.id
  // The person's own lead, in the order they were saved, then the ones the effect came with.
  const mine = useMemo(() => savedPresetsOf(saved.all, device.id).map(savedAsPreset), [saved.all, device.id])
  const presets = useMemo((): readonly Preset[] => (mine.length > 0 ? [...mine, ...d.presets] : d.presets), [mine, d.presets])
  const names = useMemo(() => presets.map((preset) => preset.name), [presets])
  const own = (preset: string) => mine.find((entry) => entry.name === preset)
  const rows = useMemo(
    () => (open ? effectPresetRows({ deviceId: device.id, presets: names, query, filter, starred, recent }) : []),
    [open, device.id, names, query, filter, starred, recent],
  )

  // A piece saved on a preset that was since retuned opens on the settings it had: the cell names it, the list does not.
  const retired = useMemo(() => retiredPresets(d.descriptor), [d.descriptor])
  const on =
    currentPreset(presets, d.values, device.params, last) ?? currentPreset(retired, d.values, device.params, last)
  const onAt = on ? names.indexOf(on.name) : -1
  const label = on?.name ?? (atDefaults(d.values, device.params) ? 'Default' : 'No preset')
  const position = `${onAt >= 0 ? onAt + 1 : '–'} of ${names.length}`
  const canPreview = preview !== null && effectCanPreview(device.id)

  // The row Return acts on: the one the cursor was put on, else the first the search found. A search that
  // found nothing leaves none: the presets stay listed, dimmed, and Up or Down puts the cursor on one.
  const cursorAt = cursor === null ? -1 : rows.findIndex((row) => row.preset === cursor)
  const at = cursorAt >= 0 ? cursorAt : rows.findIndex((row) => row.match)
  const target = rows[at] ?? null
  const rowId = (index: number) => `${panelId}-preset-${index}`
  const activeId = target ? rowId(at) : undefined
  useRowInView(activeId, open)

  const found = rows.filter((row) => row.match).length
  const searching = query.trim() !== ''
  const keptCount = (keys: Iterable<string>) => {
    const kept = new Set(keys)
    return names.filter((preset) => kept.has(presetKey(device.id, preset))).length
  }

  function apply(preset: string) {
    // Every knob in one step: through the arrangement where the effect is in it, so one undo takes it back.
    const kept = own(preset)
    if (kept) {
      // One of the person's own goes by value, never by name: a knob the effect gained since is where it starts.
      const params = Object.fromEntries(
        Object.entries(device.params).map(([key, spec]) => [key, kept.params[key] ?? spec.default]),
      )
      d.applyPreset({ ...kept, params })
    } else d.applyPreset(preset)
    setLast(preset)
    prefs.noteRecent(presetKey(device.id, preset))
  }

  function close() {
    setOpen(false)
  }

  function toggle() {
    if (open) {
      close()
      return
    }
    // Each opening starts on the preset the effect is on.
    setQuery('')
    setFilter(null)
    setCursor(on?.name ?? null)
    setOpen(true)
  }

  function load(row: EffectPresetRow | null, keepOpen: boolean) {
    if (!row) return
    preview?.stop()
    apply(row.preset)
    if (!keepOpen) close()
  }

  const filterChip = (id: Exclude<EffectPresetFilter, null>, chip: string, title: string, count: number) => (
    <Chip
      key={id}
      label={chip}
      count={count || undefined}
      on={filter === id}
      onClick={() => {
        setFilter(filter === id ? null : id)
        setCursor(null)
      }}
      title={title}
      testId={`${testId}-filter-${id}`}
      info={infoProps(
        chip,
        id === 'recent'
          ? infoText(
              filter === id
                ? `On now: only the presets of ${name} loaded lately are listed. A press lists them all again.`
                : count === 0
                  ? `No preset of ${name} was loaded lately, so it would list nothing.`
                  : `Narrows the list to the presets of ${name} loaded lately.`,
              count > 0 && `The number counts them. The page remembers its last ${RECENT_LIMIT} picks, in this browser.`,
            )
          : infoText(
              filter === id
                ? `On now: only the starred presets of ${name} are listed. A press lists them all again.`
                : count === 0
                  ? `No preset of ${name} is starred yet, so it would list nothing. The star on a row keeps the row under it.`
                  : `Narrows the list to the presets of ${name} you starred.`,
              count > 0 && 'The number counts them.',
            ),
      )}
    />
  )

  if (presets.length === 0) return null

  // With nothing typed and no chip lit the list is in its own order, the saved ones first: each part has its head.
  const parted = mine.length > 0 && !searching && filter === null

  return (
    <>
      <div
        className="al-fxp"
        // On a plate in the Studio look the cell is a second pane of glass (the kit puts one under it).
        data-lm-pane=""
        data-open={open || undefined}
        data-testid={testId}
        {...infoProps(
          'Presets',
          `The preset ${name} is on, and the two cells that step through its ${names.length} presets${mine.length > 0 ? `, the ${mine.length === 1 ? 'one' : mine.length} you saved first` : ''}: on a narrow plate they are there while it is pointed at. The name opens the list, to search them, hear them and star them; where the name has no room, the chevron alone does.`,
        )}
      >
        <button
          ref={anchorRef}
          type="button"
          aria-haspopup="dialog"
          aria-expanded={open}
          aria-controls={open ? panelId : undefined}
          aria-label={`${name} preset: ${label}`}
          onClick={toggle}
          title={`${label}: the preset ${name} is on (${position}). Click to see them all.`}
          className="al-fxp__name"
          data-testid={`${testId}-name`}
          {...infoProps(
            'Preset',
            open
              ? `Names the preset ${name} is on. The list is open: a press on the name closes it.`
              : `Names the preset ${name} is on, ${position}: Default while every knob is where the effect starts, No preset when the knobs fit none. A press opens the list of them.`,
          )}
        >
          <span className="al-fxp__label">{label}</span>
          <ChevronDown />
        </button>
        <button
          type="button"
          onClick={() => {
            const next = stepPreset(presets, on?.name ?? null, -1)
            if (next) apply(next.name)
          }}
          aria-label={`Previous preset of ${name}`}
          title="Step to the preset before this one, without opening the list"
          className="al-fxp__step"
          data-testid={`${testId}-previous`}
          {...infoProps(
            'Previous preset',
            `Steps ${name} to the preset before this one, without opening the list. From the first it goes round to the last, and with no preset on it takes the last.`,
          )}
        >
          <ChevronLeft />
        </button>
        <button
          type="button"
          onClick={() => {
            const next = stepPreset(presets, on?.name ?? null, 1)
            if (next) apply(next.name)
          }}
          aria-label={`Next preset of ${name}`}
          title="Step to the next preset, without opening the list"
          className="al-fxp__step"
          data-testid={`${testId}-next`}
          {...infoProps(
            'Next preset',
            `Steps ${name} to the next preset, without opening the list. From the last it goes round to the first, and with no preset on it takes the first.`,
          )}
        >
          <ChevronRight />
        </button>
      </div>
      <PickerPanel
        open={open}
        anchorRef={anchorRef}
        onClose={close}
        label={`Presets of ${name}`}
        id={panelId}
        width={PANEL.width}
        height={PANEL.height}
        align="end"
        searchRef={searchRef}
        onType={(char) => {
          setQuery(query + char)
          setCursor(null)
        }}
        onMove={(delta) => {
          const next = rows[cursorStep(at, delta, rows.length)]
          if (next) setCursor(next.preset)
        }}
        onEnter={(keepOpen) => load(target, keepOpen)}
        testId={`${testId}-picker`}
        info={infoProps(
          'Preset list',
          `The presets of ${name} on ${channelLabel}, to search, hear and star. Return puts the one the cursor is on onto the effect. Escape or a press outside closes the list.`,
        )}
      >
        <PickerSearch
          inputRef={searchRef}
          value={query}
          onChange={(value) => {
            setQuery(value)
            // A search starts on the first row it finds. Emptied again, the list is as it opened: on the
            // preset the effect is on, not on the first row, which Return would load over it.
            setCursor(value.trim() === '' ? (on?.name ?? null) : null)
          }}
          placeholder={`Search presets of ${name}`}
          label={`Search presets of ${name}`}
          hint="Type part of a preset's name. Up and down move, return loads."
          shown={searching || filter ? found : names.length}
          total={names.length}
          controls={`${panelId}-presets`}
          activeId={activeId}
          testId={`${testId}-search`}
          info={infoProps(
            'Search',
            `Finds presets of ${name} by name as you type and lights the letters it found. The ones found lead the list and the cursor goes to the first. Up and Down move it, Return loads.`,
          )}
          countInfo={infoProps(
            'Count',
            searching || filter
              ? `How many presets of ${name} the search and the lit chip leave, out of the ${names.length} it has.`
              : `How many presets ${name} has: ${names.length}. With a search typed or a chip lit it counts the ones they leave.`,
          )}
        />
        <ChipRow
          label="What to list"
          info={infoProps(
            'What to list',
            'Chips for what the list shows. One is on at a time, and a second press puts it out and lists every preset again.',
          )}
        >
          {filterChip('recent', 'Recent', 'Only the presets loaded lately', keptCount(recent))}
          {filterChip('starred', 'Starred', 'Only the presets you starred', keptCount(starred))}
        </ChipRow>
        <div
          id={`${panelId}-presets`}
          role="listbox"
          aria-label={`Presets of ${name}`}
          className="al-pick__list min-h-0 flex-1"
          data-testid={`${testId}-list`}
          // A list that scrolls is a Tab stop of the browser's own making: the keys reach its rows from the search field.
          tabIndex={-1}
          data-warm-list=""
          {...infoProps(
            'Presets',
            `The presets of ${name}. With a search typed the ones it found lead and the rest follow dimmed. A press puts the cursor on a row; a double-click loads it.`,
          )}
        >
          {!parted && (
            <PickGroup
              label={name}
              count={rows.length}
              info={infoProps(
                'Effect',
                `Heads the presets of ${name} listed now: all of them, or what a lit chip leaves. The number counts them.`,
              )}
            />
          )}
          {rows.map((row, index) => {
            const { preset } = row
            const yours = own(preset) !== undefined
            const key = presetKey(device.id, preset)
            const slug = presetSlug(preset)
            const previewId = effectPresetPreviewId(device.id, preset)
            const playing = preview?.playingId === previewId
            const rendering = preview?.renderingId === previewId
            const selected = index === at
            const loaded = preset === on?.name
            const armed = twoPresses.armed === `preset:${preset}`
            const head =
              parted && index === 0 ? (
                <PickGroup
                  key="head-yours"
                  label="Yours"
                  count={mine.length}
                  info={infoProps(
                    'Your presets',
                    `Heads the presets of ${name} you saved, with the save cell among its tools. The number counts them. They are kept in this browser, and the cross on a row deletes one.`,
                  )}
                />
              ) : parted && index === mine.length ? (
                <PickGroup
                  key="head-own"
                  label={name}
                  count={rows.length - mine.length}
                  info={infoProps('Effect', `Heads the presets ${name} came with. The number counts them.`)}
                />
              ) : null
            return [
              head,
              <div
                key={`row-${preset}`}
                id={rowId(index)}
                role="option"
                aria-selected={selected}
                title={`${name} · ${preset}${yours ? ', a preset you saved' : ''}. Click to pick it, double-click to load it.`}
                onClick={() => setCursor(preset)}
                onDoubleClick={(event) => {
                  if (!(event.target as HTMLElement).closest('button')) load(row, false)
                }}
                className={`al-pick__row ${selected ? 'al-pick__row--cursor' : ''} ${loaded ? LOADED_ROW : ''}`}
                data-testid={`${testId}-row-${slug}`}
                data-warm={canPreview ? warmTarget('effect-preset', `${device.id}:${preset}`) : undefined}
                {...infoProps(
                  'Preset',
                  infoText(
                    loaded
                      ? `${name} is on ${preset} now.`
                      : selected
                        ? `The cursor is on ${preset}: Return puts it on ${name} at once, every knob in one step that one undo takes back, and closes the list. A double-click does the same.`
                        : `Puts the cursor on ${preset}. A double-click puts it on ${name} at once, every knob in one step that one undo takes back, and closes the list.`,
                    yours && 'You saved this one: it is kept in this browser.',
                    !row.match && 'Dimmed: the search did not find it.',
                  ),
                )}
              >
                {canPreview && preview && (
                  <PlayCell
                    playing={playing || rendering}
                    rendering={rendering}
                    onClick={() => {
                      if (playing || rendering) return preview.stop()
                      // The cursor goes to what is heard: Return then loads it.
                      setCursor(preset)
                      preview.play(effectPresetPatch({ id: device.id, name }, preset, own(preset)?.params))
                    }}
                    label={playing || rendering ? `Stop ${preset}` : `Play ${preset}`}
                    title={playing || rendering ? 'Stop' : `Hear ${name} on ${preset} for a few seconds, without loading it`}
                    testId={`${testId}-play-${slug}`}
                    info={
                      rendering
                        ? 'Calls the preview off while it is still being rendered.'
                        : playing
                          ? 'Stops the preview. Nothing else changes.'
                          : `Plays a few seconds through ${name} on ${preset} beside the session, without loading it: on the picked sound in the Strokes channel, else on a dry electric piano. The cursor goes to the row, so Return then loads what you are hearing.`
                    }
                  />
                )}
                <span className={`min-w-0 flex-1 truncate px-1.5 ${row.match ? 'text-al-text' : 'text-al-muted'}`}>
                  <Highlight text={preset} query={query} />
                </span>
                {loaded && <span className="shrink-0 pr-1.5 text-[9px] text-al-accent">on now</span>}
                {yours && !parted && <span className="shrink-0 pr-1.5 text-[9px] text-al-dim">yours</span>}
                {yours && (
                  <button
                    type="button"
                    onClick={(event) => {
                      event.stopPropagation()
                      twoPresses.press(`preset:${preset}`, () => saved.remove(device.id, preset))
                    }}
                    aria-label={armed ? `Delete ${preset}: press again` : `Delete your preset ${preset}`}
                    title={armed ? 'Press again to delete it' : `Delete your preset ${preset}`}
                    className={`al-cell w-5 shrink-0 border-r-0 border-l hover:text-al-danger ${armed ? 'al-cell--armed' : ''}`}
                    data-testid={`${testId}-delete-${slug}`}
                    {...infoProps(
                      'Delete preset',
                      infoText(
                        `Deletes your preset ${preset} of ${name} for good: undo does not bring it back. ${name} stays as it is set, and a piece that used the preset keeps its knob values.`,
                        TWO_PRESSES_INFO,
                      ),
                    )}
                  >
                    ×
                  </button>
                )}
                <StarCell
                  on={starred.has(key)}
                  onToggle={() => prefs.toggleStar(key)}
                  name={`${name} · ${preset}`}
                  testId={`${testId}-star-${slug}`}
                  className="border-r-0 border-l"
                />
              </div>,
            ]
          })}
          {rows.length === 0 && (
            <p
              className="p-1.5 text-[10px] leading-4 text-al-dim"
              data-testid={`${testId}-empty`}
              {...(filter === 'starred'
                ? infoProps(
                    'Nothing starred',
                    `No preset of ${name} is starred yet. The star on a row keeps the row under the Starred chip; a second press on the chip lists every preset again.`,
                  )
                : infoProps(
                    'Nothing recent',
                    `No preset of ${name} was loaded lately. What is loaded from this list, or stepped to with the two cells, shows under the Recent chip; a second press on the chip lists every preset again.`,
                  ))}
            >
              {filter === 'starred'
                ? 'Nothing starred yet. The star on a row keeps it here.'
                : 'Nothing loaded yet. What you load from here shows under Recent.'}
            </p>
          )}
        </div>
        <div className="al-pick__foot flex h-5 shrink-0 items-stretch justify-between border-t border-al-rule bg-al-panel">
          <p
            className="flex min-w-0 items-center px-1.5 text-[9px] text-al-dim"
            {...infoProps(
              'Keys of the list',
              'Up and Down move the cursor a row, Page Up and Page Down a page. Return loads the preset it is on and closes the list; with Shift held the list stays open, to try one after another. A letter typed anywhere goes to the search, Tab goes round the controls of the list, and Escape closes the list.',
            )}
          >
            <span className="truncate">Up and down move, return loads.</span>
          </p>
          <ActionCell
            onClick={() => load(target, false)}
            disabled={!target || target.preset === on?.name}
            title={
              target
                ? target.preset === on?.name
                  ? `${name} is on ${target.preset} already`
                  : `Put ${target.preset} on ${name} and close this`
                : 'Nothing to load'
            }
            testId={`${testId}-action`}
            className="max-w-[70%] shrink-0"
            info={infoProps(
              'Load',
              infoText(
                target
                  ? target.preset === on?.name
                    ? `${name} is on ${target.preset} already, so there is nothing to load. Move the cursor to another preset.`
                    : `Puts the preset ${target.preset} on ${name}, every knob in one step, and closes the list.`
                  : rows.length > 0
                    ? `The search found no preset of ${name}, so there is nothing to load. Up or Down puts the cursor on one of the dimmed rows.`
                    : 'Nothing is listed, so there is nothing to load.',
                target && target.preset !== on?.name && `${keysLine('Enter')} With Shift held the list stays open.`,
              ),
            )}
          >
            {target ? (target.preset === on?.name ? `On ${target.preset}` : `Load ${target.preset}`) : 'Nothing to load'}
          </ActionCell>
        </div>
      </PickerPanel>
    </>
  )
}
