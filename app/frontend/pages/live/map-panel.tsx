import type { CSSProperties, ReactNode } from 'react'

import { controlTargetKey, type ControlTarget, type Mapping } from '@kieranklaassen/live-mix'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, shortcutKeys } from './keymap'
import { MAP_SKIP, markerMapTargets, shortSourceLabel, type MapKind, type MapTarget } from './map-targets'
import type { MappingModel } from './use-mapping'

// The list that takes the browser's place while a map mode is on: what the
// mode is waiting for, every mapping there is, and the markers, which can be
// given a key or a pad before there is a marker to click.

const TITLES: Record<MapKind, string> = { key: 'Key Map', midi: 'MIDI Map' }

/** What to do next, by the mode and whether a control is picked. */
export function mapHint(kind: MapKind, picked: string | null, waiting: boolean): string {
  if (picked === null) {
    return kind === 'key'
      ? 'Click a control, then press the key it should have.'
      : 'Click a control, then move a knob or fader or hit a pad on your controller.'
  }
  if (kind === 'key') return `${picked}: press a key. Delete takes its key away.`
  return waiting
    ? `${picked}: move a knob or fader, or hit a pad. Delete takes its controller away.`
    : `${picked}: mapped. Click it again to give it another control; Delete takes it away.`
}

const MARKER_TARGETS = markerMapTargets()
const MARKER_KEYS: ReadonlySet<string> = new Set(
  MARKER_TARGETS.map((item) => controlTargetKey(item.target)),
)

interface MapPanelProps {
  model: MappingModel
  kind: MapKind
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

export default function MapPanel({ model, kind, className = '', style, children }: MapPanelProps) {
  const table = model.table(kind)
  const mapped = new Map<string, Mapping>(
    table.map((mapping) => [controlTargetKey(mapping.target), mapping]),
  )
  const others = table.filter((mapping) => !MARKER_KEYS.has(controlTargetKey(mapping.target)))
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
        className={`flex h-5 items-stretch border-b border-al-line text-[10px] ${selected ? 'bg-al-accent-soft' : ''}`}
        data-testid="map-row"
        data-map-key={key}
        data-selected={selected || undefined}
      >
        <button
          type="button"
          onClick={() => model.select({ target, label })}
          aria-pressed={selected}
          title={`Pick ${label}: the next ${kind === 'key' ? 'key pressed' : 'thing moved on the controller'} is given to it`}
          className={`flex min-w-0 flex-1 items-center justify-between gap-1.5 pl-1.5 pr-1 text-left hover:bg-al-raised ${
            selected ? 'text-al-text' : 'text-al-muted hover:text-al-text'
          }`}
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
          <span className="min-w-0 truncate">{label}</span>
          {/* The mark of the row that waits for its key is read: it has the row's ink, not the dim of a row with nothing. */}
          <span
            className={`shrink-0 font-mono text-[9px] ${mapping ? 'text-al-accent' : selected ? '' : 'text-al-dim'}`}
            data-testid="map-row-source"
          >
            {mapping ? shortSourceLabel(mapping.source) : selected ? '…' : '—'}
          </span>
        </button>
        <button
          type="button"
          onClick={() => model.unmap(kind, target)}
          disabled={!mapping}
          aria-label={`Take the ${kind === 'key' ? 'key' : 'controller'} off ${label}`}
          title="Remove this mapping"
          className="al-cell w-5 border-l border-r-0 border-al-line px-0 disabled:opacity-30"
          data-testid="map-row-unmap"
          {...infoProps(
            'Remove mapping',
            mapping
              ? `Takes ${shortSourceLabel(mapping.source)} off ${label}.${kind === 'key' ? ' The key is its shortcut and its note again.' : ''}`
              : `${label} has no ${kind === 'key' ? 'key' : 'controller'} to take off.`,
          )}
        >
          ×
        </button>
      </li>
    )
  }

  return (
    <aside
      className={`workstation-region lm-pane flex flex-col border-r border-al-border bg-al-panel ${className}`}
      style={style}
      aria-label={TITLES[kind]}
      data-testid="map-panel"
      data-map-kind={kind}
      {...{ [MAP_SKIP]: '' }}
      {...infoProps(
        TITLES[kind],
        kind === 'key'
          ? 'Every key that was given to a control, and the markers, which can be given a key before one is set. Click a boxed control on the page or a row here, then press its key.'
          : 'Every knob, fader and pad that was given to a control, and the markers. Click a boxed control on the page or a row here, then move the controller.',
      )}
    >
      <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-rule text-[10px]">
        <h2 className="flex min-w-0 flex-1 items-center truncate pl-1.5 font-normal text-al-text">
          {TITLES[kind]}
        </h2>
        <button
          type="button"
          onClick={model.leave}
          className="al-cell border-l border-r-0 border-al-border"
          title={`Leave ${TITLES[kind]} (${modeKeys}, or Esc)`}
          data-testid="map-done"
          {...infoProps(
            'Done',
            infoText(
              `Leaves ${TITLES[kind]}: the boxes go, the browser comes back, and what was mapped does what it was given.`,
              keyLine(kind === 'key' ? 'view.keyMap' : 'view.midiMap'),
              'Esc leaves too.',
            ),
          )}
        >
          Done
        </button>
      </div>
      <p
        className="shrink-0 border-b border-al-border bg-al-sunken px-1.5 py-1 text-[10px] leading-[14px] text-al-muted"
        role="status"
        data-testid="map-hint"
      >
        {mapHint(kind, model.selected?.label ?? null, model.waiting)}
        <span className="block text-al-dim">Shift and a click works a control as usual.</span>
        {kind === 'midi' && (
          <span className="block text-al-dim">
            The controller has to be connected: Connect MIDI, in the sheet What plays the Keys. Set up inputs, in the Play block of the Keys, opens it.
          </span>
        )}
      </p>
      <div className="min-h-0 flex-1 overflow-y-auto">
        <h3 className="sticky top-0 z-10 flex h-5 items-center border-b border-al-border bg-al-panel pl-1.5 text-[10px] font-normal uppercase tracking-wide text-al-muted">
          Markers
        </h3>
        <ul data-testid="map-markers">{MARKER_TARGETS.map((item: MapTarget) => row(item.target, item.label))}</ul>
        <h3 className="sticky top-0 z-10 flex h-5 items-center justify-between border-b border-al-border bg-al-panel px-1.5 text-[10px] font-normal uppercase tracking-wide text-al-muted">
          <span>Mapped</span>
          <span className="font-mono text-[9px] text-al-dim" data-testid="map-count">
            {table.length}
          </span>
        </h3>
        {others.length === 0 ? (
          <p className="px-1.5 py-1 text-[10px] leading-[14px] text-al-dim" data-testid="map-empty">
            Nothing else is mapped yet. Every boxed control on the page can be.
          </p>
        ) : (
          <ul data-testid="map-mapped">
            {others.map((mapping) => row(mapping.target, model.labelFor(mapping.target)))}
          </ul>
        )}
      </div>
      <div className="al-bar flex h-5 shrink-0 items-stretch border-t border-al-rule text-[10px]">
        {kind === 'key' && (
          <button
            type="button"
            onClick={model.mapDigitsToMarkers}
            className="al-cell min-w-0 flex-1"
            title="Give the keys 1 to 9 to markers 1 to 9: each then sends the playhead to its marker, and is no longer a tool key"
            data-testid="map-digits-to-markers"
            {...infoProps(
              '1–9 to markers',
              'Gives the keys 1 to 9 to markers 1 to 9, counted from the left: each then sends the playhead to its marker. 1 to 5 stop being the tool keys; the tools keep their buttons.',
            )}
          >
            <span className="truncate">1–9 to markers</span>
          </button>
        )}
        <button
          type="button"
          onClick={() => model.clear(kind)}
          disabled={table.length === 0}
          className={`al-cell border-r-0 ${kind === 'key' ? '' : 'flex-1'}`}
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
        </button>
      </div>
      {children}
    </aside>
  )
}
