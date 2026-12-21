import type { CSSProperties, ReactNode } from 'react'

import { controlTargetKey, type ControlTarget, type Mapping } from '@kieranklaassen/live-mix'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, shortcutKeys } from './keymap'
import { MAP_SKIP, markerMapTargets, shortSourceLabel, type MapKind, type MapTarget } from './map-targets'
import { PanelAction, PanelCross, PanelHeading, PanelStatus } from './panel-parts'
import { connectInfo, type MidiLink, type MidiState } from './midi-controls'
import type { MappingModel } from './use-mapping'

// The list that takes the browser's place while a map mode is on: what the
// mode is waiting for, every mapping there is, and the markers, which can be
// given a key or a pad before there is a marker to click.

const TITLES: Record<MapKind, string> = { key: 'Key Map', midi: 'MIDI Map' }

/** What to do next, by the mode, whether a control is picked and whether that one has something to be taken away. */
export function mapHint(kind: MapKind, picked: string | null, waiting: boolean, mapped = true): string {
  if (picked === null) {
    return kind === 'key'
      ? 'Click a control, then press the key it should have.'
      : 'Click a control, then move a knob or fader or hit a pad on your controller.'
  }
  if (kind === 'key') return `${picked}: press a key.${mapped ? ' Delete takes its key away.' : ''}`
  return waiting
    ? `${picked}: move a knob or fader, or hit a pad.${mapped ? ' Delete takes its controller away.' : ''}`
    : `${picked}: mapped. Click it again to give it another control; Delete takes it away.`
}

/** What MIDI Map says while there is no controller to move, and the one press that mends it, where one does. */
const NO_CONTROLLER: Record<Exclude<MidiState, 'on'>, { says: string; more?: string; does?: string }> = {
  none: { says: 'No MIDI in this browser.', more: 'The desktop app has it. What is mapped stays.' },
  held: { says: 'No controller connected.', does: 'Connect MIDI' },
  off: { says: 'No controller connected.', does: 'Connect MIDI' },
  refused: { says: 'The browser refused MIDI.', more: 'Allow it for this page in the settings of the browser, then connect again.', does: 'Connect MIDI' },
  asking: { says: 'No controller connected.', does: 'Connecting…' },
  empty: { says: 'No controller found.', more: 'One is ready as soon as it is plugged in.' },
  unheard: { says: 'No controller is listened to.', does: 'Listen to all' },
}

const MARKER_TARGETS = markerMapTargets()
const MARKER_KEYS: ReadonlySet<string> = new Set(
  MARKER_TARGETS.map((item) => controlTargetKey(item.target)),
)

interface MapPanelProps {
  model: MappingModel
  kind: MapKind
  /** How MIDI stands, for MIDI Map: until a controller is listened to, the panel offers to connect one. */
  midi?: MidiLink | null
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

export default function MapPanel({ model, kind, midi = null, className = '', style, children }: MapPanelProps) {
  const table = model.table(kind)
  const mapped = new Map<string, Mapping>(
    table.map((mapping) => [controlTargetKey(mapping.target), mapping]),
  )
  const others = table.filter((mapping) => !MARKER_KEYS.has(controlTargetKey(mapping.target)))
  const missing = kind === 'midi' && midi && midi.state !== 'on' ? NO_CONTROLLER[midi.state] : null
  const isMac = isMacPlatform()
  const modeKeys = formatShortcutKeys(
    shortcutKeys(kind === 'key' ? 'view.keyMap' : 'view.midiMap'),
    isMac,
  )

  const row = (target: ControlTarget, label: string) => {
    const key = controlTargetKey(target)
    const mapping = mapped.get(key)
    const selected = model.selected?.key === key
    return (
      <li
        key={key}
        className="al-map__row"
        data-testid="map-row"
        data-map-key={key}
        data-selected={selected || undefined}
      >
        <button
          type="button"
          onClick={() => model.select({ target, label })}
          aria-pressed={selected}
          title={`Pick ${label}: the next ${kind === 'key' ? 'key pressed' : 'thing moved on the controller'} is given to it`}
          className="al-map__pick"
          data-testid="map-row-pick"
          {...infoProps(
            label,
            infoText(
              mapping
                ? `Has ${shortSourceLabel(mapping.source)}. Click to pick it, then ${kind === 'key' ? 'press another key' : 'move something else on the controller'} to change that.`
                : `Click to pick it, then ${kind === 'key' ? 'press the key it should have' : 'move a knob or fader or hit a pad on the controller'}.`,
              selected && mapping && 'Delete takes it away.',
            ),
          )}
        >
          <span className="al-panel__words">{label}</span>
          <span
            className="al-map__source"
            data-stands={mapping ? 'mapped' : selected ? 'waiting' : 'none'}
            data-testid="map-row-source"
          >
            {mapping ? shortSourceLabel(mapping.source) : selected ? '…' : ''}
          </span>
        </button>
        <PanelCross
          onClick={() => model.unmap(kind, target)}
          disabled={!mapping}
          aria-label={`Take the ${kind === 'key' ? 'key' : 'controller'} off ${label}`}
          title="Remove this mapping"
          data-testid="map-row-unmap"
          {...infoProps(
            'Remove mapping',
            mapping
              ? `Takes ${shortSourceLabel(mapping.source)} off ${label}.${kind === 'key' ? ' The key is its shortcut and its note again.' : ''}`
              : `${label} has no ${kind === 'key' ? 'key' : 'controller'} to take off.`,
          )}
        />
      </li>
    )
  }

  return (
    <aside
      className={`workstation-region lm-pane al-parts al-map ${className}`}
      style={style}
      aria-label={TITLES[kind]}
      data-testid="map-panel"
      data-map-kind={kind}
      {...{ [MAP_SKIP]: '' }}
      {...infoProps(
        TITLES[kind],
        kind === 'key'
          ? 'Every key that was given to a control, and the markers, which can be given a key before one is set. Click a marked control on the page or a row here, then press its key.'
          : 'Every knob, fader and pad that was given to a control, and the markers. Click a marked control on the page or a row here, then move the controller.',
      )}
    >
      <div className="al-map__head">
        <h2>{TITLES[kind]}</h2>
      </div>
      <div className="al-map__hint">
        <p role="status" data-testid="map-hint">
          {missing ? missing.says : mapHint(kind, model.selected?.label ?? null, model.waiting, model.selected !== null && mapped.has(model.selected.key))}
          {/* With no controller there is one thing to do, and nothing else is said. */}
          {missing ? (
            missing.more && <span>{missing.more}</span>
          ) : (
            <span>
              <i className="al-map__dot" aria-hidden="true" />A dot marks what can be given {kind === 'key' ? 'a key' : 'a controller'}. Shift and a click works a control as usual.
            </span>
          )}
        </p>
        {missing?.does && midi && (
          <PanelAction
            tone="main"
            onClick={midi.connect}
            disabled={midi.state === 'held' || midi.state === 'asking'}
            data-testid="map-connect"
            {...infoProps(
              midi.state === 'unheard' ? 'Listen to all' : 'Connect MIDI',
              midi.state === 'unheard'
                ? 'A controller is plugged in, and the MIDI input of the Keys stands at None. This listens to whatever is plugged in, now or later.'
                : connectInfo(midi.state),
            )}
          >
            {missing.does}
          </PanelAction>
        )}
      </div>
      <div className="al-map__list">
        <PanelHeading aside={<span data-testid="map-count">{table.length}</span>}>Mapped</PanelHeading>
        {others.length === 0 ? (
          <PanelStatus data-testid="map-empty">Nothing yet.</PanelStatus>
        ) : (
          <ul data-testid="map-mapped">
            {others.map((mapping) => row(mapping.target, model.labelFor(mapping.target)))}
          </ul>
        )}
        <PanelHeading>Markers</PanelHeading>
        <ul className="al-map__markers" data-testid="map-markers">{MARKER_TARGETS.map((item: MapTarget) => row(item.target, item.label))}</ul>
      </div>
      <div className="al-map__foot">
        {kind === 'key' && (
          <PanelAction
            onClick={model.mapDigitsToMarkers}
            title="Give the keys 1 to 9 to markers 1 to 9: each then sends the playhead to its marker, and is no longer a tool key"
            data-testid="map-digits-to-markers"
            {...infoProps(
              '1–9 to markers',
              'Gives the keys 1 to 9 to markers 1 to 9, counted from the left: each then sends the playhead to its marker. 1 to 5 stop being the tool keys; the tools keep their buttons.',
            )}
          >
            1–9 to markers
          </PanelAction>
        )}
        <PanelAction
          onClick={() => model.clear(kind)}
          disabled={table.length === 0}
          title={`Remove every ${kind === 'key' ? 'key' : 'MIDI'} mapping`}
          data-testid="map-clear"
          {...infoProps(
            'Clear all',
            table.length === 0
              ? 'Removes every mapping of this map. Nothing is mapped yet.'
              : kind === 'key'
                ? `Removes ${table.length === 1 ? 'the one key mapping' : `all ${table.length} key mappings`}. Every key is its shortcut and its note again.`
                : `Removes ${table.length === 1 ? 'the one MIDI mapping' : `all ${table.length} MIDI mappings`}. The pads play notes again.`,
          )}
        >
          Clear all
        </PanelAction>
        {/* At the foot, since the line that More of the top bar opens lies over the head. */}
        <PanelAction
          className="al-map__done"
          onClick={model.leave}
          title={`Leave ${TITLES[kind]} (${modeKeys}, or Esc)`}
          data-testid="map-done"
          {...infoProps(
            'Done',
            infoText(
              `Leaves ${TITLES[kind]}: the marks go, the browser comes back, and what was mapped does what it was given.`,
              keyLine(kind === 'key' ? 'view.keyMap' : 'view.midiMap'),
              'Esc leaves too.',
            ),
          )}
        >
          Done
        </PanelAction>
      </div>
      {children}
    </aside>
  )
}
