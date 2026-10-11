import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import {
  controlTargetKey,
  isMapped,
  triggerEvent,
  type ControlSource,
  type ControlSurface,
  type ControlTarget,
  type Mapping,
  type MappingTable,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import { useControlSurface } from '@kieranklaassen/live-mix/react'

import { isTypingTarget } from './keymap'
import {
  MAP_LABELS_STORAGE_KEY,
  fallbackTargetLabel,
  mappableKeyCode,
  markerJumpAction,
  readMapLabels,
  storeMapLabels,
  type MapKind,
  type MapTarget,
} from './map-targets'

// Key Map and MIDI Map, as Ableton Live has them. In a map mode a click on a
// control picks it instead of working it, and the next key pressed (Key Map)
// or the next thing moved on a controller (MIDI Map) is given to it. Out of
// the mode, a key that was given to something does that and nothing else: it
// is no longer its shortcut, and no longer a note of the computer keyboard.
//
// The keys and the controllers are two tables (two control surfaces over one
// engine), because a control may have one of each, as in Live.

export interface MapSelection extends MapTarget {
  /** `controlTargetKey(target)`. */
  key: string
}

export interface MappingModel {
  /** The map mode that is on, or null while the page is played as usual. */
  mode: MapKind | null
  /** The control picked in the mode: what the next key or controller move is given to. */
  selected: MapSelection | null
  keyTable: MappingTable
  midiTable: MappingTable
  /** MIDI Map is waiting for the controller: the picked control takes its next move. */
  waiting: boolean
  /** The table of a mode. */
  table: (kind: MapKind) => MappingTable
  /** What a control is called in the list: as it was called when it was picked, else by what it is. */
  labelFor: (target: ControlTarget) => string
  /** Keeps what a control is called, so it can be named while it is not on the page. */
  remember: (target: MapTarget) => void
  enter: (kind: MapKind) => void
  leave: () => void
  /** The mode's key and its header cell: into the mode, or out of it again. */
  toggle: (kind: MapKind) => void
  select: (target: MapTarget | null) => void
  /** Gives a source to a control outright: what a press or a move does while the control is picked. */
  map: (kind: MapKind, source: ControlSource, target: MapTarget) => void
  unmap: (kind: MapKind, target: ControlTarget) => void
  clear: (kind: MapKind) => void
  /** The digits 1 to 9 each send the playhead to the marker of that number. */
  mapDigitsToMarkers: () => void
  /**
   * Every key press goes through here before it is a shortcut or a note:
   * true when it was the mapping's (a key being given to a control, or a
   * mapped key doing what it was given).
   */
  takeKey: (event: KeyboardEvent) => boolean
  /**
   * Every key coming up goes through here: a mapped key says so to its
   * surface, which is how a button that is held down by a key (Freeze) hears
   * that it was let go (`map-holds.ts`).
   */
  liftKey: (event: KeyboardEvent) => void
}

interface UseMappingOptions {
  /** The surface the computer's keys go through. */
  keys: ControlSurface
  /** The surface the MIDI controllers go through. */
  midi: ControlSurface
  storage: StorageLike | null
  /** A sheet or a dialog is open: mapped keys wait, as shortcuts do. */
  blocked: boolean
}

function mappingFor(table: MappingTable, key: string): Mapping | undefined {
  return table.find((mapping) => controlTargetKey(mapping.target) === key)
}

export function useMapping({ keys, midi, storage, blocked }: UseMappingOptions): MappingModel {
  const keyTable = useControlSurface(keys).mappings
  const { mappings: midiTable, learning } = useControlSurface(midi)
  const [mode, setMode] = useState<MapKind | null>(null)
  const [selected, setSelected] = useState<MapSelection | null>(null)
  const [labels, setLabels] = useState(() => readMapLabels(storage))
  // Another tab of the app keeps the same names, and each writes all it knows: one that did not hear of
  // a name given there would not show it, and would write over it with the next one given here.
  useEffect(() => {
    const heard = (event: StorageEvent) => {
      if (event.key === MAP_LABELS_STORAGE_KEY || event.key === null) setLabels(readMapLabels(storage))
    }
    window.addEventListener('storage', heard)
    return () => window.removeEventListener('storage', heard)
  }, [storage])

  // The key handler is one listener for the page's life: it reads these as they stand.
  const modeRef = useRef(mode)
  modeRef.current = mode
  const selectedRef = useRef(selected)
  selectedRef.current = selected
  const blockedRef = useRef(blocked)
  blockedRef.current = blocked

  const surface = useCallback((kind: MapKind) => (kind === 'key' ? keys : midi), [keys, midi])

  const remember = useCallback(
    (target: MapTarget) => {
      const key = controlTargetKey(target.target)
      setLabels((previous) => {
        if (previous[key] === target.label) return previous
        const next = { ...previous, [key]: target.label }
        storeMapLabels(storage, next)
        return next
      })
    },
    [storage],
  )

  const select = useCallback(
    (target: MapTarget | null) => {
      const next = target ? { ...target, key: controlTargetKey(target.target) } : null
      selectedRef.current = next
      setSelected(next)
      if (target) remember(target)
      // The click that picks a control does not move the keys (the box keeps the press): a field or a list that had them would take the key meant for the control.
      const focused = document.activeElement
      if (target && focused instanceof HTMLElement && isTypingTarget(focused)) focused.blur()
      if (modeRef.current !== 'midi') return
      // The controller's next move is this control's; the mode a pad or a knob implies goes with it.
      if (target) midi.beginLearn(target.target, { inferMode: true })
      else midi.cancelLearn()
    },
    [midi, remember],
  )

  const enter = useCallback(
    (kind: MapKind) => {
      midi.cancelLearn()
      modeRef.current = kind
      selectedRef.current = null
      setMode(kind)
      setSelected(null)
      // A field that had the keys would take the next press as typing.
      const focused = document.activeElement
      if (focused instanceof HTMLElement && focused !== document.body) focused.blur()
    },
    [midi],
  )

  const leave = useCallback(() => {
    midi.cancelLearn()
    modeRef.current = null
    selectedRef.current = null
    setMode(null)
    setSelected(null)
  }, [midi])

  const toggle = useCallback(
    (kind: MapKind) => {
      if (modeRef.current === kind) leave()
      else enter(kind)
    },
    [enter, leave],
  )

  const map = useCallback(
    (kind: MapKind, source: ControlSource, target: MapTarget) => {
      remember(target)
      surface(kind).map({ source, target: target.target })
    },
    [remember, surface],
  )

  const unmap = useCallback(
    (kind: MapKind, target: ControlTarget) => surface(kind).unmap(target),
    [surface],
  )

  const clear = useCallback((kind: MapKind) => surface(kind).clear(), [surface])

  // In MIDI Map the picked control waits for the controller whenever it has none: its controller taken off
  // (the × of its row, Clear all, a tool, another tab of the app) leaves it armed, as Delete does. Left idle
  // it would still be marked as waiting in its row, and be called mapped in the line over the list. Whoever
  // takes the controller off, the table says so, and that is what is gone by.
  useEffect(() => {
    const picked = selectedRef.current
    if (mode !== 'midi' || !picked || learning !== null || mappingFor(midiTable, picked.key)) return
    midi.beginLearn(picked.target, { inferMode: true })
  }, [mode, midiTable, learning, midi])

  const mapDigitsToMarkers = useCallback(() => {
    for (let number = 1; number <= 9; number += 1) {
      map(
        'key',
        { kind: 'key', code: `Digit${number}` },
        { target: { kind: 'action', id: markerJumpAction(number) }, label: `Marker ${number}` },
      )
    }
  }, [map])

  // A control left armed would take the controller's next move after the page is gone.
  useEffect(() => () => midi.cancelLearn(), [midi])

  const takeKey = useCallback(
    (event: KeyboardEvent): boolean => {
      if (isTypingTarget(event.target)) return false
      // A sheet or a panel open over the page has the keys, in a map mode too: its Esc closes it, not the mode under it.
      if (blockedRef.current) return false
      const kind = modeRef.current
      if (kind !== null) {
        if (event.key === 'Escape') {
          leave()
          return true
        }
        const picked = selectedRef.current
        if (!picked) return false
        if (event.key === 'Delete' || event.key === 'Backspace') {
          surface(kind).unmap(picked.target)
          // In MIDI Map the control stays armed for the controller's next move.
          if (kind === 'midi') midi.beginLearn(picked.target, { inferMode: true })
          return true
        }
        if (kind !== 'key') return false
        const code = mappableKeyCode(event)
        // With a modifier held the press is a shortcut still: Mod+Shift+K leaves the mode.
        if (code === null) return false
        if (!event.repeat) map('key', { kind: 'key', code }, picked)
        return true
      }
      const code = mappableKeyCode(event)
      if (code === null) return false
      const press = triggerEvent({ kind: 'key', code }, true)
      if (!isMapped(keys.table, press)) return false
      // A held key repeats: it is still the mapping's, and does its thing once.
      if (!event.repeat) keys.handle(press)
      return true
    },
    [keys, midi, leave, map, surface],
  )

  const liftKey = useCallback(
    (event: KeyboardEvent) => {
      // Whatever has the keys by now (a field, a sheet that opened meanwhile): a key that went down as the mapping's comes up as the mapping's.
      const lift = triggerEvent({ kind: 'key', code: event.code }, false)
      if (isMapped(keys.table, lift)) keys.handle(lift)
    },
    [keys],
  )

  return useMemo<MappingModel>(
    () => ({
      mode,
      selected,
      keyTable,
      midiTable,
      waiting: learning !== null,
      table: (kind) => (kind === 'key' ? keyTable : midiTable),
      labelFor: (target) => labels[controlTargetKey(target)] ?? fallbackTargetLabel(target),
      remember,
      enter,
      leave,
      toggle,
      select,
      map,
      unmap,
      clear,
      mapDigitsToMarkers,
      takeKey,
      liftKey,
    }),
    [
      mode,
      selected,
      keyTable,
      midiTable,
      learning,
      labels,
      remember,
      enter,
      leave,
      toggle,
      select,
      map,
      unmap,
      clear,
      mapDigitsToMarkers,
      takeKey,
      liftKey,
    ],
  )
}

export { mappingFor }
