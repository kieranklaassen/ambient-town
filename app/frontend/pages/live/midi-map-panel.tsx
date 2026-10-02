import type { ControlSurface } from '@kieranklaassen/live-mix'
import { infoProps, useControlSurface, useLearn } from '@kieranklaassen/live-mix/react'

import { LIVE_CONTROLS, type LiveControlGroup, type LiveControlSpec } from '@/audio/live-controls'

const GROUPS: readonly [LiveControlGroup, readonly LiveControlSpec[]][] = (() => {
  const byGroup = new Map<LiveControlGroup, LiveControlSpec[]>()
  for (const spec of LIVE_CONTROLS) {
    const list = byGroup.get(spec.group)
    if (list) list.push(spec)
    else byGroup.set(spec.group, [spec])
  }
  return [...byGroup.entries()]
})()

/** What each group of rows drives, for the info view: the groups go by the engine's names. */
const GROUP_INFO: Record<LiveControlGroup, string> = {
  Reverb: 'The plate reverb on the Master: its mix, decay, damping and predelay.',
  Master: 'How loud everything together leaves for the speakers: the master gain.',
  Synth: 'The Keys channel: the level and pan of the instrument.',
  Clips: 'Everything painted on the field as one group: the level and pan of all strokes together.',
  'Live input': 'The Mic channel: its level and pan, and Monitor, which lets the live input be heard.',
}

interface MidiMapPanelProps {
  enabled: boolean
  surface: ControlSurface
}

/** Learn-lite mapping table: arm a row, move a knob or hit a pad, done. */
export default function MidiMapPanel({ enabled, surface }: MidiMapPanelProps) {
  const { mappings, learning, clear } = useControlSurface(surface)
  return (
    <details
      className="group text-xs text-al-muted"
      data-testid="midi-map"
      {...infoProps(
        'MIDI map',
        'Ties the knobs, faders, pedals and pads of a MIDI controller to controls of the page. A mapped pad or key drives its control and no longer plays a note. The table is kept in this browser.',
      )}
    >
      <summary
        className="cursor-pointer select-none text-[10px] text-al-dim hover:text-al-text"
        {...infoProps(
          'Map',
          `Opens and closes the mapping table: a row for each control of the page that a MIDI controller can drive. ${
            learning !== null
              ? 'A row is waiting: the next knob moved or pad hit is tied to it.'
              : mappings.length > 0
                ? `The number counts the controls that are mapped, ${mappings.length} now.`
                : 'Nothing is mapped yet.'
          }`,
        )}
      >
        Map
        {mappings.length > 0 && <span className="ml-1 text-al-accent">· {mappings.length}</span>}
        {learning !== null && <span className="ml-1 text-al-accent">· learning…</span>}
      </summary>
      <div className="mt-1 max-h-40 overflow-y-auto">
        {GROUPS.map(([group, specs]) => (
          <section key={group} aria-label={`${group} mappings`} {...infoProps(group, GROUP_INFO[group])}>
            <h4 className="mt-1 px-1 text-[10px] text-al-dim">{group}</h4>
            <ul className="space-y-px">
              {specs.map((spec) => (
                <MapRow key={spec.id} enabled={enabled} surface={surface} spec={spec} />
              ))}
            </ul>
          </section>
        ))}
      </div>
      {mappings.length > 0 && (
        <button
          type="button"
          disabled={!enabled}
          onClick={clear}
          className="mt-1 text-[10px] text-al-dim hover:text-al-danger disabled:opacity-40"
          data-testid="midi-map-clear"
          {...infoProps(
            'Clear all',
            `Removes ${
              mappings.length === 1 ? 'the one mapping' : `all ${mappings.length} mappings`
            } at once. Each control keeps the value it has, and a pad or key that was mapped plays notes again.`,
          )}
        >
          Clear all
        </button>
      )}
    </details>
  )
}

interface MapRowProps {
  enabled: boolean
  surface: ControlSurface
  spec: LiveControlSpec
}

function MapRow({ enabled, surface, spec }: MapRowProps) {
  const learn = useLearn(surface, spec.target)
  const name = `${spec.group} ${spec.label}`
  // How a hardware control moves this one: the monitor is a switch, the rest have a range.
  const driven =
    spec.id === 'input.monitor'
      ? 'A pad turns it on and off in turn; a knob, switch or pedal turns it on in the upper half of its travel.'
      : 'A knob or fader sets it across its whole range; a pad sets it by how hard it is hit.'
  return (
    <li
      className="flex items-center gap-1 rounded-[1px] px-1 py-0.5 hover:bg-al-sunken"
      data-testid={`midi-map-${spec.id}`}
      data-learning={learn.armed || undefined}
      {...infoProps(
        name,
        learn.armed
          ? 'Waiting for the controller: the next knob or fader moved, or pad hit, is tied to this control.'
          : learn.label
            ? `Driven by ${learn.label} of the MIDI controller. ${driven}`
            : `No MIDI control drives it yet; Learn ties one to it. ${driven}`,
      )}
    >
      <span className="min-w-0 flex-1 truncate">{spec.label}</span>
      <span
        className={`shrink-0 truncate text-right tabular-nums ${
          learn.mapping ? 'text-al-text' : 'text-al-dim'
        }`}
        data-testid={`midi-map-${spec.id}-source`}
        {...infoProps(
          'MIDI source',
          learn.armed
            ? `Nothing is tied to ${name} until a control of the MIDI controller is moved. Cancel stops waiting.`
            : learn.label
              ? `What drives ${name}: ${learn.label}. CC is a knob, fader or pedal by its controller number, Note a pad or key, and ch the MIDI channel it sends on.`
              : `The dash says that no MIDI control drives ${name}.`,
        )}
      >
        {learn.armed ? 'move a control' : (learn.label ?? '—')}
      </span>
      <button
        type="button"
        disabled={!enabled}
        aria-pressed={learn.armed}
        onClick={() => learn.toggle()}
        className={`lm-button lm-button--accent h-4 shrink-0 ${learn.armed ? 'lm-button--on' : ''}`}
        data-testid={`midi-map-${spec.id}-learn`}
        {...infoProps(
          learn.armed ? 'Cancel' : 'Learn',
          learn.armed
            ? `Stops waiting for a control. ${learn.label ? `${name} stays on ${learn.label}.` : `${name} stays unmapped.`}`
            : !enabled
              ? `Waits for the audio engine. Once it runs, this ties a control of the MIDI controller to ${name}.`
              : `Waits for the next knob or fader moved, or pad hit, on the MIDI controller and ties it to ${name}${
                  learn.label ? `, in place of ${learn.label}` : ''
                }. One row waits at a time.`,
        )}
      >
        {learn.armed ? 'Cancel' : 'Learn'}
      </button>
      <button
        type="button"
        disabled={!enabled || !learn.mapping}
        aria-label={`Unmap ${spec.group} ${spec.label}`}
        onClick={learn.unmap}
        className="shrink-0 rounded-[1px] px-1 text-al-dim hover:text-al-danger disabled:opacity-30"
        data-testid={`midi-map-${spec.id}-unmap`}
        {...infoProps(
          'Unmap',
          learn.label
            ? `Cuts ${learn.label} loose from ${name}: the hardware control no longer moves it, and it keeps the value it has.`
            : `Nothing is mapped to ${name}, so there is nothing to remove.`,
        )}
      >
        ×
      </button>
    </li>
  )
}
