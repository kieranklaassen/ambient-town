import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { type ControlSurface, type ControlTarget, type MappingTable } from '@kieranklaassen/live-mix'
import { useControlSurface } from '@kieranklaassen/live-mix/react'

import {
  VOICE_EVERY_SEC,
  VOICE_SOURCE_LABELS,
  VoiceSender,
  clearVoiceKnobs,
  giveVoiceKnob,
  setVoiceKnobRange,
  voiceCanMove,
  voiceEvent,
  voiceMoves,
  type VoiceMove,
  type VoiceRange,
  type VoiceSource,
} from '@/audio/voice-map'

import { isTextEntryTarget } from './keymap'
import type { MapTarget } from './map-targets'

// The knobs the voice moves. Sing hears how loud a voice is and which vowel
// it shapes; each can be given knobs to move, as a knob of a controller is
// given one in MIDI Map: press Pick, click the knob. The table is a control
// surface of its own (`audio/voice-map.ts`), kept in the browser beside the
// keys' and the controllers'.
//
// While a source is being given a knob, every knob and fader that can take
// one is marked and a click on one picks it; buttons work as they always do.

/** Whether Esc is something else's first: an open menu closes on it, and a field that is typed in keeps it. */
function escapeIsTaken(target: EventTarget | null): boolean {
  if (isTextEntryTarget(target)) return true
  return typeof document !== 'undefined' && document.querySelector('[role="menu"]') !== null
}

/** A knob the voice moves, with what it is called. */
export interface VoiceMoveShown extends VoiceMove {
  label: string
  /** Its knob is not in the piece any more (its effect was removed): it waits, and moves nothing until the knob is back. */
  gone?: boolean
}

export interface VoiceMapModel {
  /** The table itself: which knob each source moves. */
  table: MappingTable
  /** Every knob the voice moves, in the order they were given. */
  moves: readonly VoiceMoveShown[]
  /** The source that is being given a knob: the next knob clicked is its. Null while none is. */
  picking: VoiceSource | null
  /** Starts giving a source a knob, or stops (null). */
  pick: (source: VoiceSource | null) => void
  /** The knob that was clicked while picking: it is given to the source, over the range from where it stands to its top. */
  choose: (target: MapTarget) => void
  /** Gives a source a knob outright. With no range, from where the knob stands to the top of its travel. */
  map: (source: VoiceSource, target: MapTarget, range?: VoiceRange) => void
  /** The part of its travel a knob is moved over. */
  setRange: (target: ControlTarget, range: VoiceRange) => void
  unmap: (target: ControlTarget) => void
  /** Takes every knob off a source, or off both. */
  clear: (source?: VoiceSource) => void
  /** Where a source stands now, 0 to 1: its knobs follow. */
  send: (source: VoiceSource, value: number) => void
  /** Whether something can be moved by the voice: it has a position. */
  takes: (target: ControlTarget) => boolean
}

interface UseVoiceMapOptions {
  surface: ControlSurface
  /** What a control is called: as it was called when it was picked. */
  labelFor: (target: ControlTarget) => string
  /** Keeps what a control is called, for when it is not on the page. */
  remember: (target: MapTarget) => void
  /** The clock a source is timed on, in seconds. */
  nowSec?: () => number
}

export function useVoiceMap({ surface, labelFor, remember, nowSec }: UseVoiceMapOptions): VoiceMapModel {
  const table = useControlSurface(surface).mappings
  const [picking, setPicking] = useState<VoiceSource | null>(null)
  const pickingRef = useRef(picking)
  pickingRef.current = picking
  const clock = useRef(nowSec)
  clock.current = nowSec
  const [sender] = useState(
    () =>
      new VoiceSender(
        (source, value) => surface.handle(voiceEvent(source, value)),
        () => clock.current?.() ?? performance.now() / 1000,
      ),
  )

  const pick = useCallback((source: VoiceSource | null) => {
    pickingRef.current = source
    setPicking(source)
  }, [])

  const map = useCallback(
    (source: VoiceSource, target: MapTarget, range?: VoiceRange) => {
      if (!giveVoiceKnob(surface, source, target.target, range)) return
      remember(target)
      // The knob hears where the source stands at its next move, whatever it last heard.
      sender.reset()
    },
    [remember, sender, surface],
  )

  const choose = useCallback(
    (target: MapTarget) => {
      const source = pickingRef.current
      if (!source) return
      map(source, target)
      pick(null)
    },
    [map, pick],
  )

  const setRange = useCallback(
    (target: ControlTarget, range: VoiceRange) => {
      if (setVoiceKnobRange(surface, target, range)) sender.reset()
    },
    [sender, surface],
  )

  const unmap = useCallback((target: ControlTarget) => surface.unmap(target), [surface])

  const clear = useCallback((source?: VoiceSource) => clearVoiceKnobs(surface, source), [surface])

  // A position that came too soon after the last waits in the sender: it is said a moment later, so that a
  // voice that stops right there leaves its knob where it went.
  const late = useRef<ReturnType<typeof setTimeout> | null>(null)
  const send = useCallback(
    (source: VoiceSource, value: number) => {
      sender.push(source, value)
      if (!sender.waits || late.current !== null) return
      const sayLate = () => {
        late.current = null
        sender.flush()
        if (sender.waits) late.current = setTimeout(sayLate, VOICE_EVERY_SEC * 1000)
      }
      late.current = setTimeout(sayLate, VOICE_EVERY_SEC * 1000)
    },
    [sender],
  )
  useEffect(
    () => () => {
      if (late.current !== null) clearTimeout(late.current)
      late.current = null
    },
    [],
  )

  // Esc leaves the picking, before it is the page's. A menu that is open has it first and closes on it,
  // as it always does; a field that is typed in keeps it, and Leave, or Esc from anywhere else, leaves
  // the picking.
  useEffect(() => {
    if (picking === null) return
    const heard = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || event.defaultPrevented) return
      if (escapeIsTaken(event.target)) return
      event.preventDefault()
      event.stopPropagation()
      pick(null)
    }
    window.addEventListener('keydown', heard, true)
    return () => window.removeEventListener('keydown', heard, true)
  }, [picking, pick])

  const moves = useMemo(() => voiceMoves(table).map((move) => ({ ...move, label: labelFor(move.target) })), [table, labelFor])

  return useMemo<VoiceMapModel>(
    () => ({ table, moves, picking, pick, choose, map, setRange, unmap, clear, send, takes: voiceCanMove }),
    [table, moves, picking, pick, choose, map, setRange, unmap, clear, send],
  )
}

/**
 * What a source's knobs are called, said in a line: "Filter Frequency",
 * "Filter Frequency and 1 more", or nothing. Of the knobs that are there:
 * one that is gone is moved by nothing.
 */
export function movesLine(moves: readonly VoiceMoveShown[], source: VoiceSource): string | null {
  const own = moves.filter((move) => move.source === source && !move.gone)
  if (own.length === 0) return null
  return own.length === 1 ? own[0]!.label : `${own[0]!.label} and ${own.length - 1} more`
}

export { VOICE_SOURCE_LABELS }
