// The Visuals tab of the browser: the picture at its top, and under it the visuals the piece has, every style
// there is, or the pedals that lie on the picture.
//
// Piece lists the piece's visuals with the palette and the grain that lie over all of them, and under the list the
// knobs of the one that is selected: where each stands, what each follows, and what links it to a stroke or puts it
// in the Visuals section of the timeline. Styles lists the styles in their groups and the bends: a picked row is
// tried, which is to say the picture shows it alone, and Add, Return or a double-click puts it in the piece. A row
// of either list can be dragged onto the timeline. Pedals lists every effect of the piece: a press lays one on the
// picture as its own plate, and the one that is picked has its place, its size and its turn under the list.
//
// The tab keeps nothing of the piece itself. What it shows and every edit it makes go through the control the page
// hands it (`visuals-control.ts`), and the picture is the page's own, given its place here.

import { useEffect, useMemo, useRef, useState, type DragEvent, type KeyboardEvent, type ReactNode } from 'react'

import { Dropdown, Group, Hint, infoProps, infoText, Knob } from '@kieranklaassen/live-mix/react'
import {
  DEFAULT_GRAIN,
  isVisualKind,
  isVisualSource,
  knobsOf,
  PEDAL_FIRST_SIZE,
  PEDAL_LEAST_SIZE,
  PEDAL_MOST_SIZE,
  PEDAL_MOST_TURN,
  type Visual,
  VISUAL_BENDS,
  VISUAL_GROUPS,
  VISUAL_PALETTES,
  VISUAL_PEDALS_MAX,
  VISUAL_SOURCES,
  VISUAL_STYLES,
  visualById,
  visualKindName,
  type VisualKnob,
  type VisualKnobSpec,
  visualLabel,
  visualPalette,
  visualStyle,
} from '@kieranklaassen/live-mix/visuals'


import {
  FooterNote,
  FooterTitle,
  GroupHeader,
  ListFooter,
  LOADED_ROW,
  Matched,
  SearchRow,
  useDoublePress,
  useFolds,
  useListKeys,
} from './browser-list'
import { keysLine } from './info-keys'
import { STRIP_KNOB_SIZE } from './instrument-rack'
import { queryWords, searchRows, type Searchable } from './pick-search'
import { setVisualDragData, type VisualDragPayload } from './visual-drag'
import { pedalLabel, shareOfPicture, type LaidPedal, type PedalDevice } from './visual-pedals'
import { PEDALS_FULL_NOTE, VISUALS_FULL_NOTE, type VisualsControl } from './visuals-control'

export interface VisualBrowserProps {
  control: VisualsControl
  /** The picture, drawn by the page: the tab only gives it its place at the top. */
  picture: ReactNode
  /** The Sync view of that picture, drawn by the page while it is on: it lies under the picture. */
  sync?: ReactNode
  /** What the stroke a visual is linked to is called (its sound's name); null where that stroke is gone. */
  strokeName(strokeId: string): string | null
  /** The stroke that is selected on the field, for Link; null where none is. */
  selectedStrokeId: string | null
  /** Beats in a bar, for saying where a visual is drawn ("bar 3, 4 bars"). */
  beatsPerBar: number
  /** Told when a row starts being dragged (the payload) and when the drag ends (null). */
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** The three parts of the tab under the picture. */
type Part = 'piece' | 'styles' | 'pedals'

const PARTS: readonly { id: Part; label: string; info: string }[] = [
  {
    id: 'piece',
    label: 'Piece',
    info: 'The visuals this piece has, with the palette and the grain that lie over all of them. Select one for its knobs, and to link it to a stroke or take it out. The picture shows the piece again.',
  },
  {
    id: 'styles',
    label: 'Styles',
    info: 'Every style there is, in its group, and the bends. A picked row is shown alone in the picture; Add puts it in the piece, and a row can be dragged onto the timeline.',
  },
  {
    id: 'pedals',
    label: 'Pedals',
    info: 'The effects of the piece, each of which can lie on the picture as its own plate, the way gear lies on a table that is filmed from above. A press lays one there; on the picture it is dragged to where it should lie.',
  },
]

/** A style or a bend as the Styles list has it. */
interface KindRow extends Searchable {
  id: string
  /** The group it is listed under, by what the list calls it. */
  groupName: string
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
      name: style.name,
      more: [...style.variations, name, style.what, style.follows],
      groupName: name,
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
      name: bend.name,
      more: ['Bends', bend.what],
      groupName: 'Bends',
      what: bend.what,
      follows: null,
      variations: null,
    })),
  },
]

const KIND_ROWS: readonly KindRow[] = KIND_GROUPS.flatMap((group) => group.rows)

const kindRowsById = new Map(KIND_ROWS.map((row) => [row.id, row]))

/** What a row is called with a variation: "b" after a style's second, as a visual of it is named. */
function kindLabel(row: KindRow, variation: 0 | 1): string {
  return row.variations && variation === 1 ? `${row.name} b` : row.name
}

/** A number with its word: "1 bar", "2.5 bars". */
function amountOf(amount: number, one: string): string {
  const shown = Number(amount.toFixed(2))
  return `${shown} ${shown === 1 ? one : `${one}s`}`
}

/** A bar that has no beats cannot be counted in: it is taken as four. */
const barOf = (beatsPerBar: number): number => (beatsPerBar > 0 ? beatsPerBar : 4)

/** The bar a stretch starts in, from 1, and how long it is: in bars, or in beats when it is shorter than one. */
function stretchOf(beat: number, beats: number, beatsPerBar: number): { bar: number; length: string } {
  const bar = barOf(beatsPerBar)
  return { bar: Math.floor(beat / bar) + 1, length: beats >= bar ? amountOf(beats / bar, 'bar') : amountOf(beats, 'beat') }
}

/** Where a visual shows, as its row says it: "on Warm pad", "whole piece", "bar 3, 4 bars". */
export function visualWhere(visual: Visual, strokeName: (strokeId: string) => string | null, beatsPerBar: number): string {
  if (visual.stroke !== null) {
    const name = strokeName(visual.stroke)
    return name === null ? 'on a stroke that is gone' : `on ${name}`
  }
  if (visual.beats === null) return 'whole piece'
  const { bar, length } = stretchOf(visual.beat, visual.beats, beatsPerBar)
  return `bar ${bar}, ${length}`
}

/** The same as a sentence, with the row of the Visuals section it is drawn in. */
function visualPlace(visual: Visual, strokeName: (strokeId: string) => string | null, beatsPerBar: number): string {
  if (visual.stroke !== null) {
    const name = strokeName(visual.stroke)
    return name === null ? 'Linked to a stroke that is gone.' : `Linked to ${name}: it shows while that stroke sounds.`
  }
  const row = `row ${visual.lane + 1} of the Visuals section`
  if (visual.beats === null) return `Drawn for the whole piece, in ${row}.`
  const { bar, length } = stretchOf(visual.beat, visual.beats, beatsPerBar)
  return `Drawn from bar ${bar} for ${length}, in ${row}.`
}

/** What the picture does as it follows a performance, as the Follow cell says it. */
const FOLLOWING = 'fewer sounds in thin it out, Tone filters it as it does the mix, and Space lets its light ring on'

/**
 * The Follow cell's info: how the link stands, and while the performance moves the picture, what it does there
 * in a sentence (`pictureWords`) with the way back.
 */
export function followInfo(on: boolean, says: string | null): string {
  if (!on) return `The picture is drawn as its visuals alone make it, whatever is performed. Pressed, it follows the performance with nothing to set up: ${FOLLOWING}.`
  if (says) return `The picture follows the performance, and the dot says it is moved now. ${says}`
  return `The picture follows the performance, with nothing to set up: ${FOLLOWING}. It is on: a press draws the picture as its visuals alone make it.`
}

/**
 * A list's keys, but for a bare Space on the list itself. In the other lists Space plays the picked row; nothing
 * here is heard, so the key stays the transport's and the music can be started while a picture is looked at.
 */
function keysButSpace(onKeyDown: (event: KeyboardEvent<HTMLElement>) => void) {
  return (event: KeyboardEvent<HTMLElement>) => {
    if (event.key === ' ' && event.target === event.currentTarget) return
    onKeyDown(event)
  }
}

/** The row a press is on, by its key: a row here is one button, pressed anywhere on it. */
const rowPressed = (target: Element) => target.closest<HTMLElement>('[data-row-key]')?.dataset.rowKey ?? null

/** A knob's place in per cent, without the long fraction a product of two floats leaves. */
const percentOf = (value: number): number => Math.round(value * 1000) / 10

interface VariationSwitchProps {
  /** What the two variations are called: a, then b. */
  names: readonly [string, string]
  value: 0 | 1
  onChange: (variation: 0 | 1) => void
  /** What a cell does, for the info view: by the variation's name and whether it is the one that is on. */
  info: (name: string, on: boolean) => string
}

/** The two variations of a style, side by side: the one that is on is lit. */
function VariationSwitch({ names, value, onChange, info }: VariationSwitchProps) {
  return (
    <div className="al-bar flex h-5 shrink-0 border-b border-al-line" role="group" aria-label="Variation">
      {names.map((name, index) => {
        const on = value === index
        return (
          <button
            key={index}
            type="button"
            aria-pressed={on}
            onClick={() => onChange(index === 1 ? 1 : 0)}
            title={name}
            className={`al-cell min-w-0 flex-1 ${on ? 'al-cell--on' : ''} ${index === 1 ? 'border-r-0' : ''}`}
            data-testid={index === 1 ? 'visual-variation-b' : 'visual-variation-a'}
            {...infoProps(name, info(name, on))}
          >
            <span className="truncate">{name}</span>
          </button>
        )
      })}
    </div>
  )
}

interface KnobCellProps {
  control: VisualsControl
  visual: Visual
  spec: VisualKnobSpec
}

/** One knob of the selected visual, and under it what the knob follows. */
function KnobCell({ control, visual, spec }: KnobCellProps) {
  const knob: VisualKnob = visual.knobs[spec.id] ?? { value: spec.first, follows: spec.follows ?? null }
  const source = VISUAL_SOURCES.find((entry) => entry.id === knob.follows)
  // A visual's own stroke can be followed only while it has one. A knob that still follows it after its visual
  // was unlinked goes on saying so, until something else is picked.
  const sources = VISUAL_SOURCES.filter((entry) => entry.id !== 'stroke' || visual.stroke !== null || knob.follows === 'stroke')
  return (
    <div className="flex min-w-0 flex-col items-center gap-1">
      <Knob
        label={spec.name}
        value={percentOf(knob.value)}
        defaultValue={percentOf(spec.first)}
        min={0}
        max={100}
        unit="%"
        size={STRIP_KNOB_SIZE}
        info={`${spec.what} ${source ? `It follows ${source.name} now.` : 'It follows nothing now.'}`}
        onChangeStart={() => control.beginGesture()}
        onChange={(value) => control.setKnob(visual.id, spec.id, { value: value / 100 })}
        onChangeEnd={() => control.endGesture()}
        data-testid={`visual-knob-${spec.id}`}
      />
      <Dropdown
        label={`What ${spec.name} follows`}
        value={knob.follows ?? ''}
        onChange={(event) => {
          const next = event.target.value
          control.setKnob(visual.id, spec.id, { follows: isVisualSource(next) ? next : null })
        }}
        title={`What ${spec.name} follows`}
        className="w-full"
        data-testid={`visual-follows-${spec.id}`}
        {...infoProps(
          'Follows',
          infoText(
            'A knob that follows something is moved by it, and where the knob stands says how far.',
            source
              ? `${spec.name} follows ${source.name} now: ${source.what}.`
              : `${spec.name} follows nothing now: it stays where it stands.`,
          ),
        )}
      >
        <option value="">Nothing</option>
        {sources.map((entry) => (
          <option key={entry.id} value={entry.id}>
            {entry.name}
          </option>
        ))}
      </Dropdown>
    </div>
  )
}

interface SelectedVisualProps {
  control: VisualsControl
  visual: Visual
  /** Its number in the list, from 1. */
  number: number
  strokeName: (strokeId: string) => string | null
  selectedStrokeId: string | null
  beatsPerBar: number
}

/** The selected visual under the list: where it shows, its variation, its knobs, and what can be done with it. */
function SelectedVisual({ control, visual, number, strokeName, selectedStrokeId, beatsPerBar }: SelectedVisualProps) {
  const style = visualStyle(visual.kind)
  const known = isVisualKind(visual.kind)
  const specs = knobsOf(visual.kind)
  const target = selectedStrokeId === null ? null : strokeName(selectedStrokeId)
  return (
    <div
      className="flex min-h-0 flex-col overflow-y-auto border-t border-al-rule bg-al-panel"
      data-testid="visual-knobs"
      {...infoProps(
        'Selected visual',
        'The visual selected in the list or on the timeline: where it shows, its knobs with what each of them follows, and what links it, moves it or takes it out.',
      )}
    >
      <FooterTitle name={`${number} ${visualLabel(visual)}`} meta={style ? 'style' : known ? 'bend' : 'not in this version'} />
      {known ? (
        <FooterNote>{visualPlace(visual, strokeName, beatsPerBar)}</FooterNote>
      ) : (
        <p
          className="shrink-0 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4 text-al-muted"
          data-testid="visual-unknown"
          {...infoProps(
            'Not in this version',
            'This visual was made in a later version of the app, and this one has no picture for it. It is kept in the piece as it is, so a version that has it draws it again.',
          )}
        >
          This version of the app cannot draw it. It is kept in the piece as it is.
        </p>
      )}
      {style && (
        <VariationSwitch
          names={style.variations}
          value={visual.variation}
          onChange={(variation) => control.setVariation(visual.id, variation)}
          info={(name, on) =>
            on
              ? `This visual is drawn as ${name} now, one of the two variations of ${style.name}.`
              : `Draws this visual as ${name}, the other variation of ${style.name}. Its knobs stay where they stand.`
          }
        />
      )}
      {/* The knobs stand two in a row, and four where the pane is wide enough for what each follows to be read. */}
      {specs.length > 0 && (
        <Group name="Knobs" note="under each, what it follows" className="@container shrink-0 border-b border-al-line px-1.5 py-1">
          <div className="grid grid-cols-2 gap-x-1.5 gap-y-2 @[340px]:grid-cols-4">
            {specs.map((spec) => (
              <KnobCell key={spec.id} control={control} visual={visual} spec={spec} />
            ))}
          </div>
        </Group>
      )}
      <div className="al-bar flex h-5 shrink-0">
        {known && (
          <button
            type="button"
            disabled={selectedStrokeId === null}
            onClick={() => {
              if (selectedStrokeId !== null) control.link(visual.id, selectedStrokeId)
            }}
            className="al-cell min-w-0 flex-1"
            data-testid="visual-link"
            {...infoProps(
              'Link',
              selectedStrokeId === null
                ? 'Select a stroke on the field first. Link then links this visual to it, and it shows while that stroke sounds.'
                : `Links this visual to the stroke selected on the field${target === null ? '' : `, ${target}`}: it then shows while that stroke sounds, and moves and goes with it.`,
            )}
          >
            <span className="truncate">Link</span>
          </button>
        )}
        {known && visual.stroke !== null && (
          <button
            type="button"
            onClick={() => control.place(visual.id, {})}
            className="al-cell min-w-0 flex-1"
            data-testid="visual-unlink"
            {...infoProps(
              'Unlink',
              'Lets go of its stroke and puts the visual in the Visuals section of the timeline, where it is drawn for a stretch of its own or for the whole piece.',
            )}
          >
            <span className="truncate">Unlink</span>
          </button>
        )}
        {known && visual.stroke === null && visual.beats !== null && (
          <button
            type="button"
            onClick={() => control.place(visual.id, { beat: 0, beats: null })}
            className="al-cell min-w-0 flex-1"
            data-testid="visual-whole"
            {...infoProps('Whole piece', 'Draws this visual for the whole piece, from its start to its end, in place of the stretch it has now.')}
          >
            <span className="truncate">Whole piece</span>
          </button>
        )}
        <button
          type="button"
          onClick={() => control.remove(visual.id)}
          className="al-cell min-w-0 flex-1 border-r-0 hover:text-al-danger"
          data-testid="visual-remove"
          {...infoProps('Remove', 'Takes this visual out of the piece. The others keep their places and their knobs, and undo brings it back.')}
        >
          <span className="truncate">Remove</span>
        </button>
      </div>
    </div>
  )
}

interface PiecePartProps {
  control: VisualsControl
  strokeName: (strokeId: string) => string | null
  selectedStrokeId: string | null
  beatsPerBar: number
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** The piece's own visuals: what lies over all of them, the list, and the selected one under it. */
function PiecePart({ control, strokeName, selectedStrokeId, beatsPerBar, onDragChange }: PiecePartProps) {
  const { set } = control
  const list = useRef<HTMLDivElement>(null)
  const selected = visualById(set, control.selectedId)
  const listKeys = useListKeys({
    container: list,
    rows: set.list,
    keyOf: (visual: Visual) => visual.id,
    current: selected?.id ?? null,
    onMove: (visual) => control.select(visual.id),
    // Nothing is heard here: Space on the list is left to the transport (`keysButSpace`).
    onToggle: () => {},
  })

  function drag(visual: Visual, event: DragEvent<HTMLElement>) {
    const payload: VisualDragPayload = { visualId: visual.id, name: visualLabel(visual) }
    setVisualDragData(event.dataTransfer, payload)
    onDragChange?.(payload)
  }

  return (
    <>
      <div className="flex shrink-0 items-end gap-2 border-b border-al-border px-1.5 py-1">
        <label className="flex min-w-0 flex-1 flex-col gap-1">
          <Hint>Palette</Hint>
          <Dropdown
            label="Palette"
            value={set.palette}
            onChange={(event) => control.setPalette(event.target.value)}
            className="w-full"
            data-testid="visual-palette"
            {...infoProps(
              'Palette',
              `A palette lies over every visual alike: it takes the vividness down, and it can fold every colour into one family. The piece is in ${visualPalette(set.palette).name} now.`,
            )}
          >
            {VISUAL_PALETTES.map((palette) => (
              <option key={palette.id} value={palette.id}>
                {palette.name}
              </option>
            ))}
          </Dropdown>
        </label>
        <Knob
          label="Grain"
          value={percentOf(set.grain)}
          defaultValue={percentOf(DEFAULT_GRAIN)}
          min={0}
          max={100}
          unit="%"
          size={STRIP_KNOB_SIZE}
          info="Film grain over the whole picture, whatever the visuals draw: at nothing the picture is clean."
          onChangeStart={() => control.beginGesture()}
          onChange={(value) => control.setGrain(value / 100)}
          onChangeEnd={() => control.endGesture()}
          data-testid="visual-grain"
        />
      </div>
      <div
        ref={list}
        {...listKeys.props}
        onKeyDown={keysButSpace(listKeys.props.onKeyDown)}
        aria-label="The visuals of the piece: up and down select"
        className="al-list relative min-h-10 flex-1 overflow-y-auto bg-al-sunken"
        data-testid="visual-list"
        {...infoProps(
          'Visuals of the piece',
          'The visuals this piece has, numbered in the order they were added. A click selects one and shows its knobs under the list; a click on the selected one lets go of it. With the keys on the list, up and down select.',
        )}
      >
        {set.list.length === 0 ? (
          <p
            className="px-1.5 py-1 text-[10px] leading-4 text-al-muted"
            data-testid="visual-none"
            {...infoProps(
              'No visuals',
              'This piece has no visuals yet. Styles lists every style there is: pick one to see it alone, then add it, or drag its row onto the timeline.',
            )}
          >
            No visuals yet. Pick a style under Styles and add it, or drag it onto the timeline.
          </p>
        ) : (
          <ul role="list">
            {set.list.map((visual, index) => {
              const on = visual.id === selected?.id
              const label = visualLabel(visual)
              const where = visualWhere(visual, strokeName, beatsPerBar)
              return (
                <li key={visual.id} aria-current={on ? 'true' : undefined} className="flex h-5 items-stretch border-b border-al-line text-[11px]">
                  <button
                    type="button"
                    draggable
                    onDragStart={(event) => drag(visual, event)}
                    onDragEnd={() => onDragChange?.(null)}
                    onClick={() => control.select(on ? null : visual.id)}
                    aria-pressed={on}
                    aria-label={`${index + 1} ${label}, ${where}`}
                    className={`flex min-w-0 flex-1 items-center gap-x-1.5 px-1.5 text-left text-al-text ${on ? LOADED_ROW : 'hover:bg-al-raised'}`}
                    data-testid="visual-row"
                    data-row-key={visual.id}
                    {...infoProps(
                      label,
                      infoText(
                        on
                          ? 'Selected: its knobs are under the list, and another click lets go of it.'
                          : 'Selects this visual and shows its knobs under the list.',
                        `${visualPlace(visual, strokeName, beatsPerBar)} Drag it onto a stroke to link it, or into the Visuals section of the timeline to draw it for a stretch.`,
                      ),
                    )}
                  >
                    <span className="w-3 shrink-0 text-right font-mono text-[9px] text-al-dim">{index + 1}</span>
                    <span className="al-list__name max-w-[70%] shrink-0 truncate">{label}</span>
                    <span className="min-w-0 flex-1" />
                    {/* On the selected row's tint the dim ink is too faint to read: there it is the muted one. */}
                    <span className={`al-list__aside min-w-0 truncate text-[9px] ${on ? 'text-al-muted' : 'text-al-dim'}`}>{where}</span>
                  </button>
                </li>
              )
            })}
          </ul>
        )}
      </div>
      {selected && (
        <SelectedVisual
          control={control}
          visual={selected}
          number={set.list.indexOf(selected) + 1}
          strokeName={strokeName}
          selectedStrokeId={selectedStrokeId}
          beatsPerBar={beatsPerBar}
        />
      )}
    </>
  )
}

interface PedalKnobProps {
  control: VisualsControl
  name: string
  value: number
  first: number
  min: number
  max: number
  unit: string
  info: string
  onChange: (value: number) => void
  testId: string
}

/** One of the picked pedal's four knobs. */
function PedalKnob({ control, name, value, first, min, max, unit, info, onChange, testId }: PedalKnobProps) {
  return (
    <Knob
      label={name}
      value={value}
      defaultValue={first}
      min={min}
      max={max}
      unit={unit}
      size={STRIP_KNOB_SIZE}
      info={info}
      onChangeStart={() => control.beginGesture()}
      onChange={onChange}
      onChangeEnd={() => control.endGesture()}
      data-testid={testId}
    />
  )
}

/** The picked pedal under the list: where it lies, how large and how far turned, and taking it off. */
function PickedPedal({ control, laid }: { control: VisualsControl; laid: LaidPedal }) {
  const { pedal, effect } = laid
  const move = control.movePedal
  return (
    <div
      className="flex min-h-0 flex-col overflow-y-auto border-t border-al-rule bg-al-panel"
      data-testid="pedal-knobs"
      {...infoProps('Picked pedal', 'The pedal picked in the list or on the picture: where it lies, how large it is and how far it is turned, and taking it off the picture.')}
    >
      <FooterTitle name={effect.name} meta={effect.where} />
      <FooterNote>On the picture. Drag it there to move it. Its own knobs are turned in the bottom bar.</FooterNote>
      <Group name="Place" className="shrink-0 border-b border-al-line px-1.5 py-1">
        <div className="grid grid-cols-4 gap-x-1.5">
          <PedalKnob
            control={control}
            name="Across"
            value={shareOfPicture(pedal.x)}
            first={50}
            min={0}
            max={100}
            unit="%"
            info="Where the pedal's middle lies across the picture: at nothing on its left edge, at full on its right."
            onChange={(value) => move(pedal.device, { x: value / 100 })}
            testId="pedal-across"
          />
          <PedalKnob
            control={control}
            name="Down"
            value={shareOfPicture(pedal.y)}
            first={50}
            min={0}
            max={100}
            unit="%"
            info="Where the pedal's middle lies down the picture: at nothing on its top edge, at full on its bottom."
            onChange={(value) => move(pedal.device, { y: value / 100 })}
            testId="pedal-down"
          />
          <PedalKnob
            control={control}
            name="Size"
            value={shareOfPicture(pedal.size)}
            first={shareOfPicture(PEDAL_FIRST_SIZE)}
            min={shareOfPicture(PEDAL_LEAST_SIZE)}
            max={shareOfPicture(PEDAL_MOST_SIZE)}
            unit="%"
            info="How tall the pedal is, as a share of the picture's height. It is the same share in the tab, filling the window and on a second screen."
            onChange={(value) => move(pedal.device, { size: value / 100 })}
            testId="pedal-size"
          />
          <PedalKnob
            control={control}
            name="Turn"
            value={pedal.turn}
            first={0}
            min={-PEDAL_MOST_TURN}
            max={PEDAL_MOST_TURN}
            unit="°"
            info="How far the pedal is turned: to the right of the middle clockwise, to the left the other way. Gear put down by hand seldom lies square."
            onChange={(value) => move(pedal.device, { turn: value })}
            testId="pedal-turn"
          />
        </div>
      </Group>
      <div className="al-bar flex h-5 shrink-0">
        <button
          type="button"
          onClick={() => control.liftPedal(pedal.device)}
          className="al-cell min-w-0 flex-1 border-r-0 hover:text-al-danger"
          data-testid="pedal-lift"
          {...infoProps('Take off', 'Takes this pedal off the picture. The effect stays on its channel as it is, and undo lays the pedal back.')}
        >
          <span className="truncate">Take off</span>
        </button>
      </div>
    </div>
  )
}

/** Every effect of the piece, and which of them lie on the picture: a press lays one there or picks the one that lies there. */
function PedalsPart({ control }: { control: VisualsControl }) {
  const { effects, laid } = control
  const list = useRef<HTMLDivElement>(null)
  const lying = new Set(laid.map(({ pedal }) => pedal.device))
  const picked = laid.find(({ pedal }) => pedal.device === control.pickedPedal) ?? null
  const full = laid.length >= VISUAL_PEDALS_MAX

  /** A press on a row: one that lies on the picture is picked (or let go of), another is laid there and picked. */
  function press(effect: PedalDevice) {
    if (lying.has(effect.id)) {
      control.pickPedal(control.pickedPedal === effect.id ? null : effect.id)
      return
    }
    const made = control.layPedal(effect.id, {}, new Set(effects.map((entry) => entry.id)))
    if (made) control.pickPedal(effect.id)
  }
  const listKeys = useListKeys({
    container: list,
    rows: effects,
    keyOf: (effect: PedalDevice) => effect.id,
    current: picked?.effect.id ?? null,
    onMove: (effect) => control.pickPedal(lying.has(effect.id) ? effect.id : null),
    // Nothing is heard here: Space on the list is left to the transport (`keysButSpace`).
    onToggle: () => {},
  })

  return (
    <>
      <div
        ref={list}
        {...listKeys.props}
        onKeyDown={keysButSpace(listKeys.props.onKeyDown)}
        aria-label="The effects of the piece: a press lays one on the picture"
        className="al-list relative min-h-10 flex-1 overflow-y-auto bg-al-sunken"
        data-testid="pedal-list"
        {...infoProps(
          'Effects of the piece',
          `Every effect the piece has, with the channel it is on. A press lays one on the picture as a pedal; one marked with a dot lies there already, and a press picks it for its place, its size and its turn. Up to ${VISUAL_PEDALS_MAX} lie on a picture.`,
        )}
      >
        {effects.length === 0 ? (
          <p
            className="px-1.5 py-1 text-[10px] leading-4 text-al-muted"
            data-testid="pedal-none"
            {...infoProps(
              'No effects',
              'Nothing to lay on the picture yet. An effect on any channel (the Keys, a sound, the Mic or the Master) can lie on the picture as a pedal: add one in the bottom bar, with the audio started, and it is listed here. A station that follows another plays nothing itself, so it lists and draws none.',
            )}
          >
            No effects to lay yet. Add one to a channel in the bottom bar and it is listed here.
          </p>
        ) : (
          <ul role="list">
            {effects.map((effect) => {
              const on = lying.has(effect.id)
              const here = picked?.effect.id === effect.id
              const label = pedalLabel(effect)
              const cannot = !on && full
              return (
                <li key={effect.id} aria-current={here ? 'true' : undefined} className="flex h-5 items-stretch border-b border-al-line text-[11px]">
                  <button
                    type="button"
                    onClick={() => press(effect)}
                    aria-pressed={on}
                    aria-disabled={cannot || undefined}
                    aria-label={`${label}${on ? ', on the picture' : ''}`}
                    className={`flex min-w-0 flex-1 items-center gap-x-1.5 px-1.5 text-left text-al-text ${here ? LOADED_ROW : 'hover:bg-al-raised'} ${cannot ? 'opacity-60' : ''}`}
                    data-testid="pedal-row"
                    data-row-key={effect.id}
                    data-on={on ? '' : undefined}
                    {...infoProps(
                      label,
                      on
                        ? here
                          ? 'It lies on the picture and is picked: its place, its size and its turn are under the list, and another press lets go of it.'
                          : 'It lies on the picture. A press picks it, for its place, its size and its turn.'
                        : cannot
                          ? PEDALS_FULL_NOTE
                          : 'Lays this effect on the picture as a pedal: its own plate, with its knobs where they stand, on the next free spot. Drag it on the picture to move it.',
                    )}
                  >
                    <span className="w-3 shrink-0 text-center text-[9px] text-al-accent" aria-hidden="true">
                      {on ? '●' : ''}
                    </span>
                    <span className="al-list__name max-w-[70%] shrink-0 truncate">{effect.name}</span>
                    <span className="min-w-0 flex-1" />
                    <span className={`al-list__aside min-w-0 truncate text-[9px] ${here ? 'text-al-muted' : 'text-al-dim'}`}>{effect.where}</span>
                  </button>
                </li>
              )
            })}
          </ul>
        )}
      </div>
      {picked && <PickedPedal control={control} laid={picked} />}
    </>
  )
}

interface StylesPartProps {
  control: VisualsControl
  filter: string
  onFilterChange: (filter: string) => void
  /** Which groups are folded: kept by the tab, so a look at the piece and back leaves them as they were. */
  folded: ReadonlySet<string>
  onFold: (key: string) => void
  /** A row was added to the piece: the tab turns to it. */
  onAdded: () => void
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** Every style and bend there is: a search, the list in its groups, and the picked row at the foot with Add. */
function StylesPart({ control, filter, onFilterChange, folded, onFold, onAdded, onDragChange }: StylesPartProps) {
  // The row that is picked is the one the picture shows alone. A tab that comes back while something is still
  // tried (the page put it away and brought it back) starts on that row.
  const [currentId, setCurrentId] = useState<string | null>(() => (control.tried && kindRowsById.has(control.tried.kind) ? control.tried.kind : null))
  const [variation, setVariation] = useState<0 | 1>(() => control.tried?.variation ?? 0)
  // Add was pressed on a piece that holds all it can.
  const [refused, setRefused] = useState(false)
  const list = useRef<HTMLDivElement>(null)
  const current = currentId === null ? null : (kindRowsById.get(currentId) ?? null)
  const searching = queryWords(filter).length > 0
  const found = useMemo(() => searchRows(KIND_ROWS, filter), [filter])
  // The rows as they stand on screen, for the arrow keys: a search is one list, and a folded group's rows are passed over.
  const walkable = searching ? found : KIND_GROUPS.flatMap((group) => (folded.has(group.key) ? [] : group.rows))

  // What the list shows changed under it: it starts from its top again.
  useEffect(() => {
    if (list.current) list.current.scrollTop = 0
  }, [filter])

  /** The variation a row is tried, carried and added in: the one the switch is on for the picked row, the first for any other. */
  const variationOf = (row: KindRow): 0 | 1 => (row.variations && row.id === currentId ? variation : 0)

  function pick(row: KindRow) {
    const as = variationOf(row)
    setCurrentId(row.id)
    setVariation(as)
    setRefused(false)
    control.setTried({ kind: row.id, variation: as })
  }
  const pickNow = useRef(pick)
  pickNow.current = pick

  function vary(next: 0 | 1) {
    if (!current) return
    setVariation(next)
    control.setTried({ kind: current.id, variation: next })
  }

  function add(row: KindRow) {
    const made = control.add(row.id, {}, variationOf(row))
    if (!made) {
      setRefused(true)
      return
    }
    control.select(made.id)
    control.setTried(null)
    onAdded()
  }

  function drag(row: KindRow, event: DragEvent<HTMLElement>) {
    const as = variationOf(row)
    const payload: VisualDragPayload = { kind: row.id, variation: as, name: kindLabel(row, as) }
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
      if (current) add(current)
    },
  })
  // From the search field into the list: the keys are the list's, on the picked row where the search left it in, else on the best match.
  function intoList() {
    listKeys.into()
    if (walkable.length > 0 && !walkable.some((row) => row.id === currentId)) pick(walkable[0])
  }

  const renderRow = (row: KindRow) => {
    const picked = row.id === currentId
    return (
      <li
        key={row.id}
        className={`group relative flex h-5 items-stretch border-b border-al-line text-[11px] ${picked ? 'bg-al-raised' : 'hover:bg-al-raised'}`}
        data-picked={picked || undefined}
      >
        <button
          type="button"
          draggable
          onDragStart={(event) => drag(row, event)}
          onDragEnd={() => onDragChange?.(null)}
          onClick={(event) => {
            doublePress.began(row, event.detail)
            pick(row)
          }}
          onDoubleClick={() => add(row)}
          aria-pressed={picked}
          title={row.what}
          className="flex min-w-0 flex-1 items-center gap-x-1 px-1.5 text-left text-al-text"
          data-testid="visual-style-row"
          data-row-key={row.id}
          {...infoProps(
            row.name,
            `${
              picked
                ? 'Picked: the picture shows it alone, and the foot of the list says what it is.'
                : 'Picks it: the picture then shows it alone, and the foot of the list says what it is.'
            } A double-click adds it to the piece. Drag it onto the Visuals section of the timeline to draw it for a stretch, or onto a stroke to link it.`,
          )}
        >
          <span className={`al-list__name truncate ${searching ? 'max-w-[70%] shrink-0' : 'min-w-0'}`}>
            <Matched text={row.name} query={filter} />
          </span>
          {/* A search is one list of every group: each row then says which it is of. */}
          {searching && (
            <>
              <span className="min-w-0 flex-1" />
              <span className="al-list__aside min-w-0 truncate text-[9px] text-al-dim">{row.groupName}</span>
            </>
          )}
        </button>
      </li>
    )
  }

  return (
    <>
      <div className="al-head shrink-0" data-testid="visual-head">
        <SearchRow
          value={filter}
          onChange={onFilterChange}
          placeholder={`Search ${KIND_ROWS.length} visuals`}
          shown={found.length}
          total={KIND_ROWS.length}
          label="Search visuals"
          testId="visual-filter"
          countTestId="visual-count"
          info="Finds styles and bends by every word you type: in the name, the variations, the group, what the picture is or what it follows. The best match comes first, in one list."
          onInto={intoList}
        />
      </div>
      <div
        ref={list}
        {...listKeys.props}
        onKeyDown={keysButSpace(listKeys.props.onKeyDown)}
        onClickCapture={(event) => {
          listKeys.props.onClickCapture()
          doublePress.props.onClickCapture(event)
        }}
        onDoubleClickCapture={doublePress.props.onDoubleClickCapture}
        aria-label="The styles and bends: up and down pick, Return adds"
        className="al-list relative min-h-0 flex-1 overflow-y-auto bg-al-sunken"
        data-testid="visual-style-list"
        {...infoProps(
          'Styles',
          infoText(
            'Every style in its group, then the bends. A click on the list gives it the keys: up and down pick a row, and the picture shows the picked one alone.',
            `${keysLine('Enter')} It adds the picked row to the piece.`,
          ),
        )}
      >
        {found.length === 0 ? (
          <p
            className="px-1.5 py-1 text-[10px] leading-4 text-al-dim"
            {...infoProps('No match', 'No style and no bend has every word of the search. Empty the search to see them all again.')}
          >
            No match.
          </p>
        ) : searching ? (
          <ul role="list" data-testid="visual-found">
            {found.map(renderRow)}
          </ul>
        ) : (
          KIND_GROUPS.map((group) => {
            const open = !folded.has(group.key)
            return (
              <section key={group.key} aria-label={group.name} data-group={group.key}>
                <GroupHeader label={group.name} count={group.rows.length} open={open} onToggle={() => onFold(group.key)} testId="visual-group" info={group.info} />
                {open && <ul role="list">{group.rows.map(renderRow)}</ul>}
              </section>
            )
          })
        )}
      </div>
      {/* Under the list, not above it: the line comes with a press, and no row moves from under the pointer for it. */}
      {refused && (
        <p
          role="status"
          className="shrink-0 px-1.5 py-0.5 text-[10px] leading-4 text-al-danger shadow-[inset_0_1px_0_var(--color-al-border)]"
          data-testid="visual-full-note"
          {...doublePress.props}
          {...infoProps('Piece is full', `${VISUALS_FULL_NOTE} Select one under Piece and press Remove; Add then has room again.`)}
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
            ? 'What you picked in the list, which the picture shows alone: its name, what the picture is and what it follows, with its two variations and Add.'
            : 'Nothing is picked yet. A click on a row picks it: the picture shows it alone, and it opens here with Add. A double-click adds it outright.'
        }
      >
        {current ? (
          <>
            <FooterTitle name={current.name} meta={current.groupName} />
            <FooterNote>{current.what}</FooterNote>
            {current.follows !== null && <FooterNote>{`Follows: ${current.follows}`}</FooterNote>}
            {current.variations && (
              <VariationSwitch
                names={current.variations}
                value={variation}
                onChange={vary}
                info={(name, on) =>
                  on
                    ? `${name} is the variation of ${current.name} the picture shows now, and the one Add adds.`
                    : `Shows ${current.name} as ${name}, its other variation: that is then the one that is tried, added and dragged.`
                }
              />
            )}
            <div className="al-bar flex h-5 shrink-0">
              <button
                type="button"
                onClick={() => add(current)}
                title="Add it to the piece, for the whole piece"
                className="al-cell al-cell--on min-w-0 flex-1 border-r-0"
                data-testid="visual-add"
                {...infoProps(
                  'Add',
                  'Adds it to the piece for the whole piece, and turns to Piece with it selected. Drag the row onto the Visuals section of the timeline to draw it for a stretch, or onto a stroke to link it.',
                )}
              >
                <span className="truncate">Add</span>
              </button>
            </div>
          </>
        ) : (
          <p className="px-1.5 text-[10px] leading-5 text-al-dim" data-testid="visual-footer-hint">
            Pick a style to see it alone.
          </p>
        )}
      </ListFooter>
    </>
  )
}

/**
 * The body of the browser's Visuals tab: the picture, what it shows and the two cells that make it fill the window
 * and show the Visuals section, then the piece's own visuals or the styles there are.
 */
export default function VisualBrowser({ control, picture, sync, strokeName, selectedStrokeId, beatsPerBar, onDragChange }: VisualBrowserProps) {
  // A piece with nothing in it starts where something can be picked. So does a tab that comes back while a style
  // is still tried: its row is the picked one.
  const [part, setPart] = useState<Part>(() => (control.tried !== null || control.set.list.length === 0 ? 'styles' : 'piece'))
  const [filter, setFilter] = useState('')
  const { folded, toggle } = useFolds()

  /** Turns to a part. Leaving Styles ends the look at one style alone: the picture is the piece's again. */
  function show(next: Part) {
    if (part === 'styles' && next !== 'styles') control.setTried(null)
    setPart(next)
  }
  const showNow = useRef(show)
  showNow.current = show

  // A visual picked elsewhere, in the timeline or by the agent, is shown where its knobs are. Only a change of
  // what is picked turns the tab, and only once the piece has that visual: a pick may be told before its visual is.
  const selectedWas = useRef(control.selectedId)
  useEffect(() => {
    if (selectedWas.current === control.selectedId) return
    if (control.selectedId !== null && visualById(control.set, control.selectedId) === null) return
    selectedWas.current = control.selectedId
    if (control.selectedId !== null) showNow.current('piece')
  }, [control.selectedId, control.set])

  // A pedal picked on the picture, or by the agent, is shown where its knobs are.
  const pickedWas = useRef(control.pickedPedal)
  useEffect(() => {
    if (pickedWas.current === control.pickedPedal) return
    pickedWas.current = control.pickedPedal
    if (control.pickedPedal !== null) showNow.current('pedals')
  }, [control.pickedPedal])

  // Put away with a style still being tried: the try ends with the tab, so nothing goes on listening for it.
  const endTry = useRef(control.setTried)
  endTry.current = control.setTried
  useEffect(() => () => endTry.current(null), [])

  const tried = control.tried
  return (
    <div className="flex min-h-0 flex-1 flex-col" data-testid="visual-browser" data-part={part}>
      {!control.drawn && (
        <p
          role="status"
          className="shrink-0 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4 text-al-muted"
          data-testid="visual-not-drawn"
          {...infoProps(
            'No picture here',
            'Drawing the picture needs WebGL 2, which this browser does not have or has turned off. All else about visuals works: they are added, set and saved with the piece, and show wherever the picture can be drawn.',
          )}
        >
          This browser cannot draw the picture (it needs WebGL 2). Visuals can still be added and are kept in the piece.
        </p>
      )}
      {/* One cell that is the box's size whatever the picture asks for, so the picture fills it and never makes it taller. */}
      <div
        className="relative grid min-h-0 w-full shrink-0 grid-cols-[minmax(0,1fr)] grid-rows-[minmax(0,1fr)] overflow-hidden bg-al-sunken"
        style={{ aspectRatio: '16 / 9' }}
        data-testid="visual-picture-box"
      >
        {picture}
      </div>
      <div className="al-bar flex h-5 shrink-0 border-b border-al-rule">
        <span
          className="flex min-w-0 flex-1 items-center px-1.5 text-[10px] text-al-muted"
          data-testid="visual-shows"
          {...infoProps(
            'Picture',
            tried
              ? `The picture shows ${visualKindName(tried.kind)} alone. While the piece plays it follows the piece; while it stands still, a small piece of its own, so it is seen moving. Piece, or adding it, brings the picture of the piece back.`
              : 'The picture shows the visuals of the piece as they follow the music now. While the piece stands still it shows the place of the playhead, and is dark where nothing sounds. A row picked under Styles is shown alone in their place.',
          )}
        >
          <span className="truncate">{tried ? `Trying: ${visualKindName(tried.kind)}` : 'Piece'}</span>
        </span>
        <button
          type="button"
          aria-pressed={control.full}
          onClick={() => control.setFull(!control.full)}
          className={`al-cell border-l border-r-0 ${control.full ? 'al-cell--on' : ''}`}
          data-testid="visual-full"
          {...infoProps(
            'Full',
            control.full
              ? 'The picture fills the window now. Escape or a click on the picture brings the page back.'
              : 'Makes the picture fill the window. Escape or a click on the picture brings the page back.',
          )}
        >
          Full
        </button>
        <button
          type="button"
          aria-pressed={control.screen}
          onClick={() => control.openScreen()}
          className={`al-cell border-l border-r-0 ${control.screen ? 'al-cell--on' : ''}`}
          data-testid="visual-screen"
          {...infoProps(
            'Screen',
            control.screen
              ? 'The picture shows in a window of its own now. A press brings that window forward; closing the window ends it. It shows the visuals of the piece, never a style that is only being tried here.'
              : `${control.screenRefused ? 'The browser did not let a window open here. ' : ''}Opens the picture in a window of its own, to put on a second screen or to share in a call. It shows the visuals of the piece as they follow the music, never a style that is only being tried here. In that window a double click or F fills the screen.`,
          )}
        >
          Screen
        </button>
        <button
          type="button"
          aria-pressed={control.sectionShown}
          onClick={() => control.setSectionShown(!control.sectionShown)}
          className={`al-cell border-l border-r-0 ${control.sectionShown ? 'al-cell--on' : ''}`}
          data-testid="visual-section"
          {...infoProps(
            'Section',
            `Shows the Visuals section in the timeline, under the ruler, where visuals are drawn for a stretch of the piece. ${
              control.sectionShown ? 'It shows now: a press puts it away.' : 'It is put away now.'
            }`,
          )}
        >
          Section
        </button>
        <button
          type="button"
          aria-pressed={control.syncShown}
          onClick={() => control.setSyncShown(!control.syncShown)}
          className={`al-cell border-l border-r-0 ${control.syncShown ? 'al-cell--on' : ''}`}
          data-testid="visual-sync"
          {...infoProps(
            'Sync',
            infoText(
              `Measures how far the picture is behind the sound on this machine while the piece plays. ${control.syncShown ? 'It is on: a press puts it away.' : 'It is off now.'}`,
              'Draws the sound, the strokes and the picture against each other and says how far apart they move. It needs sounds that come in. Shows in Full and in the Screen window too.',
            ),
          )}
        >
          Sync
        </button>
        <button
          type="button"
          aria-pressed={control.perform}
          onClick={() => control.setPerform(!control.perform)}
          className={`al-cell gap-1 border-l border-r-0 ${control.perform ? 'al-cell--on' : ''}`}
          data-testid="visual-perform"
          data-performing={control.performSays ? '' : undefined}
          {...infoProps('Follow', followInfo(control.perform, control.performSays))}
        >
          {/* The dot keeps its room whether or not the picture is moved now (`al-perform-dot--kept`), so the cells before this one never move under a finger aimed at them. */}
          <span aria-hidden="true" className="al-perform-dot al-perform-dot--on al-perform-dot--kept" />
          Follow
        </button>
      </div>
      {control.syncShown && sync}
      <div className="al-bar flex h-5 shrink-0 border-b border-al-rule" role="tablist" aria-label="Visuals">
        {PARTS.map(({ id, label, info }, index) => (
          <button
            key={id}
            type="button"
            role="tab"
            aria-selected={part === id}
            onClick={() => show(id)}
            className={`al-cell flex-1 ${part === id ? 'al-cell--on' : ''} ${index === PARTS.length - 1 ? 'border-r-0' : ''}`}
            data-testid={`visual-part-${id}`}
            {...infoProps(label, info)}
          >
            {label}
          </button>
        ))}
      </div>
      {part === 'piece' ? (
        <PiecePart control={control} strokeName={strokeName} selectedStrokeId={selectedStrokeId} beatsPerBar={beatsPerBar} onDragChange={onDragChange} />
      ) : part === 'pedals' ? (
        <PedalsPart control={control} />
      ) : (
        <StylesPart
          control={control}
          filter={filter}
          onFilterChange={setFilter}
          folded={folded}
          onFold={toggle}
          onAdded={() => setPart('piece')}
          onDragChange={onDragChange}
        />
      )}
    </div>
  )
}
