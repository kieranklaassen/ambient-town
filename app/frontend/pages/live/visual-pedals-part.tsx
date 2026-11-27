// The Pedals part of the Visuals tab: every effect of the piece, each of which can lie on the picture as its own plate.

import { useRef } from 'react'

import { Group, infoProps, Knob } from '@kieranklaassen/live-mix/react'
import { PEDAL_FIRST_SIZE, PEDAL_LEAST_SIZE, PEDAL_MOST_SIZE, PEDAL_MOST_TURN, VISUAL_PEDALS_MAX } from '@kieranklaassen/live-mix/visuals'

import { FooterNote, FooterTitle, LOADED_ROW, useListKeys } from './browser-list'
import { STRIP_KNOB_SIZE } from './instrument-rack'
import { keysButSpace } from './visual-list-keys'
import { pedalLabel, shareOfPicture, type LaidPedal, type PedalDevice } from './visual-pedals'
import { PEDALS_FULL_NOTE, type VisualsControl } from './visuals-control'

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
export default function PedalsPart({ control }: { control: VisualsControl }) {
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
