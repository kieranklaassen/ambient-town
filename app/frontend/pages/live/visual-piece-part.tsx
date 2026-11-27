// The In piece part of the Visuals tab: what lies over the whole picture, the visuals the piece has, what the music
// does now, and under them the knobs of the one that is selected, each with what moves it.

import { useMemo, useRef, type DragEvent } from 'react'

import { Dropdown, Fader, Hint, infoProps, infoText, Knob } from '@kieranklaassen/live-mix/react'
import {
  DEFAULT_GRAIN,
  isVisualKind,
  isVisualSource,
  knobsOf,
  type Visual,
  VISUAL_PALETTES,
  VISUAL_SOURCES,
  visualById,
  type VisualKnob,
  type VisualKnobSpec,
  visualLabel,
  visualLook,
  visualPalette,
  visualStyle,
} from '@kieranklaassen/live-mix/visuals'

import { LOADED_ROW, useListKeys } from './browser-list'
import { STRIP_KNOB_SIZE } from './instrument-rack'
import { usePickPrefs } from './use-pick-prefs'
import type { VisualLooks } from './use-visual-looks'
import { setVisualDragData, type VisualDragPayload } from './visual-drag'
import { keysButSpace } from './visual-list-keys'
import { knobReach } from './visual-live'
import { LookCells } from './visual-look-cells'
import { wornBy } from './visual-looks'
import { LiveBar, MusicNow } from './visual-meters'
import { choiceOf, choicesOf, drawnChoice, PresetStrip } from './visual-preset-strip'
import { useStylePresets } from './visual-presets'
import VisualStill from './visual-still'
import { visualPlace, visualWhere } from './visual-where'
import type { VisualsControl } from './visuals-control'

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

interface KnobRowProps {
  control: VisualsControl
  visual: Visual
  spec: VisualKnobSpec
}

/** One knob of the selected visual on a line of its own: the knob, its name and where it stands, and beside it what moves it, with what that reads now. */
function KnobRow({ control, visual, spec }: KnobRowProps) {
  const knob: VisualKnob = visual.knobs[spec.id] ?? { value: spec.first, follows: spec.follows ?? null }
  const { follows } = knob
  const source = VISUAL_SOURCES.find((entry) => entry.id === follows)
  // A visual's own stroke can be followed only while it has one. A knob that still follows it after its visual
  // was unlinked goes on saying so, until something else is picked.
  const sources = VISUAL_SOURCES.filter((entry) => entry.id !== 'stroke' || visual.stroke !== null || follows === 'stroke')
  const now = useRef({ visual, knob })
  now.current = { visual, knob }
  const { live } = control
  const { below, above } = knobReach(knob)
  const modulation = useMemo(
    () => (follows === null ? undefined : { reach: { below, above }, valueNow: () => live.knob(now.current.visual, now.current.knob) * 100 }),
    [follows, below, above, live],
  )
  return (
    <div className="al-vknob" data-followed={follows !== null || undefined}>
      <Knob
        label={spec.name}
        value={percentOf(knob.value)}
        defaultValue={percentOf(spec.first)}
        min={0}
        max={100}
        unit="%"
        size={STRIP_KNOB_SIZE}
        hideLabel
        hideValue
        modulation={modulation}
        info={`${spec.what} ${source ? `It follows ${source.name} now.` : 'It follows nothing now.'}`}
        onChangeStart={() => control.beginGesture()}
        onChange={(value) => control.setKnob(visual.id, spec.id, { value: value / 100 })}
        onChangeEnd={() => control.endGesture()}
        data-testid={`visual-knob-${spec.id}`}
      />
      <span className="al-vknob__name">
        <span className="truncate text-al-text">{spec.name}</span>
        <span className="font-mono text-[9px] text-al-muted">{`${Math.round(knob.value * 100)} %`}</span>
      </span>
      <span className="al-vknob__by">
        <Dropdown
          label={`What ${spec.name} follows`}
          value={follows ?? ''}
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
              source ? `${spec.name} follows ${source.name} now: ${source.what}.` : `${spec.name} follows nothing now: it stays where it stands.`,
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
        {follows === null ? <span className="al-live" aria-hidden="true" /> : <LiveBar read={() => live.source(follows, now.current.visual.stroke)} className="al-live--on" />}
      </span>
    </div>
  )
}

interface SelectedVisualProps {
  control: VisualsControl
  looks: VisualLooks
  visual: Visual
  strokeName: (strokeId: string) => string | null
  selectedStrokeId: string | null
}

/** The selected visual under the list: where it shows, its variation, its knobs, and what can be done with it. */
function SelectedVisual({ control, looks, visual, strokeName, selectedStrokeId }: SelectedVisualProps) {
  const style = visualStyle(visual.kind)
  const known = isVisualKind(visual.kind)
  const specs = knobsOf(visual.kind)
  const presets = useStylePresets(style ? visual.kind : null)
  const { starred } = usePickPrefs()
  const worn = wornBy(visual)
  const preset = presets?.find((entry) => entry.id === worn.preset) ?? null
  const drawn = style ? [drawnChoice(visual.variation, 'As drawn', `${style.name} as it draws itself.`)] : []
  const choices = choicesOf(visual.kind, drawn, presets ?? [], looks, starred)
  const now = useRef({ control, visual })
  now.current = { control, visual }
  const target = selectedStrokeId === null ? null : strokeName(selectedStrokeId)
  return (
    <div
      className="flex min-h-0 flex-1 flex-col overflow-y-auto border-t border-al-rule bg-al-panel"
      data-testid="visual-knobs"
      {...infoProps(
        'Selected visual',
        'The visual selected in the list or on the timeline: where it shows, its knobs with what each of them follows, and what links it, moves it or takes it out.',
      )}
    >
      {!known && (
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
      <div className="al-bar flex h-5 shrink-0 border-b border-al-line">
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
      {style && (
        <PresetStrip
          kind={visual.kind}
          styleName={style.name}
          here={presets !== null}
          choices={choices}
          worn={worn}
          value={choiceOf(worn, looks)}
          onChange={(next) => control.setPreset(visual.id, next.worn)}
          does="Draws this visual in it"
        />
      )}
      {style && (
        <LookCells
          key={visual.id}
          looks={looks}
          worn={worn}
          styleName={style.name}
          lookNow={() => (preset === null && worn.preset !== null ? null : visualLook(visual, preset))}
          nothingToSave={
            preset === null && worn.preset !== null
              ? presets === null
                ? 'The presets of this style are still being fetched: a moment, and it can be saved.'
                : 'This version does not have the preset this visual is drawn in, so it cannot be saved here.'
              : null
          }
          does="Draws this visual anew, as one undo step"
          onRandom={(look, of) => {
            // The visual may have gone, or be of another style by now: the look is still among those just made.
            const { control: doing, visual: is } = now.current
            if (is.id === visual.id && is.kind === of.kind) doing.setRandomLook(is.id, look, looks.all)
          }}
          onSaved={(saved) => control.nameLook(visual.id, saved.look)}
        />
      )}
      {style && (
        <VariationSwitch
          names={style.variations}
          value={visual.variation}
          onChange={(variation) => control.setVariation(visual.id, variation)}
          info={(name, on) =>
            on
              ? `This visual is drawn as ${name} now, one of the two variations of ${style.name}.`
              : `Draws this visual as ${name}, the other variation of ${style.name}. Its knobs stay where they stand, and so does its preset.`
          }
        />
      )}
      {specs.length > 0 && (
        <div className="al-vknobs" role="group" aria-label="Knobs" data-testid="visual-knob-rows">
          <p className="al-vknobs__head" {...infoProps('Knobs', 'Each knob of this visual, and beside it what in the music moves it. The bar under what moves it is that thing now, and the arc on the knob is how far it is moved.')}>
            <span>Knobs</span>
            <span>moved by</span>
          </p>
          {specs.map((spec) => (
            <KnobRow key={spec.id} control={control} visual={visual} spec={spec} />
          ))}
        </div>
      )}
    </div>
  )
}

interface PiecePartProps {
  control: VisualsControl
  looks: VisualLooks
  strokeName: (strokeId: string) => string | null
  selectedStrokeId: string | null
  beatsPerBar: number
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** The piece's own visuals: what lies over all of them, the list, and the selected one under it. */
export default function PiecePart({ control, looks, strokeName, selectedStrokeId, beatsPerBar, onDragChange }: PiecePartProps) {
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
      <div className="al-vtone">
        <label className="flex min-w-0 flex-1 items-center gap-1.5">
          <Hint>Palette</Hint>
          <Dropdown
            label="Palette"
            value={set.palette}
            onChange={(event) => control.setPalette(event.target.value)}
            className="min-w-0 flex-1"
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
        <span className="flex w-[42%] shrink-0 items-center gap-1.5">
          <Hint>Grain</Hint>
          <span className="min-w-0 flex-1">
            <Fader
              label="Grain"
              value={percentOf(set.grain)}
              defaultValue={percentOf(DEFAULT_GRAIN)}
              min={0}
              max={100}
              unit="%"
              orientation="horizontal"
              wheel={false}
              hideLabel
              hideValue
              info="Film grain over the whole picture, whatever the visuals draw: at nothing the picture is clean."
              onChangeStart={() => control.beginGesture()}
              onChange={(value) => control.setGrain(value / 100)}
              onChangeEnd={() => control.endGesture()}
              data-testid="visual-grain"
            />
          </span>
        </span>
      </div>
      <MusicNow set={set} live={control.live} labelOf={(id) => visualLabel(visualById(set, id)!)} />
      <div
        ref={list}
        {...listKeys.props}
        onKeyDown={keysButSpace(listKeys.props.onKeyDown)}
        aria-label="The visuals of the piece: up and down select"
        className={`al-list relative min-h-10 overflow-y-auto bg-al-sunken ${selected ? 'max-h-[40%] shrink-0' : 'flex-1'}`}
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
            No visuals yet. Press Styles, pick one and add it, or drag it onto the timeline.
          </p>
        ) : (
          <ul role="list">
            {set.list.map((visual, index) => {
              const on = visual.id === selected?.id
              const label = visualLabel(visual)
              const where = visualWhere(visual, strokeName, beatsPerBar)
              const worn = wornBy(visual)
              return (
                <li key={visual.id} aria-current={on ? 'true' : undefined} className="group al-layer">
                  <button
                    type="button"
                    draggable
                    onDragStart={(event) => drag(visual, event)}
                    onDragEnd={() => onDragChange?.(null)}
                    onClick={() => control.select(on ? null : visual.id)}
                    aria-pressed={on}
                    aria-label={`${index + 1} ${label}, ${where}`}
                    className={`al-layer__press ${on ? LOADED_ROW : 'hover:bg-al-raised'}`}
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
                    <span className="al-layer__still">
                      <VisualStill kind={visual.kind} variation={visual.variation} worn={worn.look} preset={worn.preset} />
                    </span>
                    <span className="al-layer__words">
                      <span className="flex min-w-0 items-baseline gap-1">
                        <span className="shrink-0 font-mono text-[9px] text-al-dim">{index + 1}</span>
                        <span className="al-list__name truncate">{label}</span>
                      </span>
                      <span className={`truncate text-[9px] ${on ? 'text-al-muted' : 'text-al-dim'}`}>{where}</span>
                      <LiveBar read={() => control.live.shows(visual)} className="al-live--on" />
                    </span>
                  </button>
                  <button
                    type="button"
                    onClick={() => control.remove(visual.id)}
                    aria-label={`Remove ${label}`}
                    title="Take it out of the piece"
                    className="al-cell al-on-hover w-5 shrink-0 border-l border-r-0 px-0 hover:text-al-danger"
                    data-testid="visual-row-remove"
                    {...infoProps('Remove', `Takes ${label} out of the piece. Undo brings it back.`)}
                  >
                    ×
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
          looks={looks}
          visual={selected}
          strokeName={strokeName}
          selectedStrokeId={selectedStrokeId}
        />
      )}
    </>
  )
}
