// Markers: places on the timeline to jump the playhead to.
// They are kept in the arrangement's document (`meta.markers`),
// so they are saved, undone and carried by a saved session with the strokes.
//
// A marker has no number of its own: markers are counted from the left, so
// the third from the start is marker 3 wherever it was set from. A key or a
// pad mapped to "marker 3" goes on meaning the third one when a marker is
// moved, added before it or removed.
//
// Pure: no React, no DOM, no audio.

import type { JsonObject, JsonValue } from '@kieranklaassen/live-mix'

import { BEATS_PER_BAR, BEAT_SEC } from '@/audio/tempo'

import { LOOP_LENGTH_SEC, gridSec, snapSec } from './timeline-model'

export interface Marker {
  id: string
  /** Where it stands, in seconds from the start of the timeline. */
  sec: number
  /** What it is called; empty, it goes by its number. */
  name: string
}

/** More than a timeline has room to show, and enough to map a controller's every pad. */
export const MARKER_MAX = 64
/** The longest name the lane has room for. */
export const MARKER_NAME_MAX = 24
/** Two places closer than this are the same place: a marker set there is the one that is there. */
export const MARKER_SAME_SEC = 0.02
/**
 * While it plays, the playhead has always just left the marker it was sent
 * to. Inside this long after one, "previous" means the marker before it, as
 * the back button of a tape deck does.
 */
export const MARKER_BACK_GRACE_SEC = 0.75
/** The markers that can be mapped and jumped to by number. */
export const MARKER_JUMPS = 16

export function createMarkerId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return `marker-${crypto.randomUUID()}`
  }
  return `marker-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`
}

/** A place a marker can stand: on the timeline, short of its very end. */
export function clampMarkerSec(sec: number): number {
  if (!Number.isFinite(sec)) return 0
  // To the millisecond, so a marker dragged with the grid off is not written as a long fraction.
  return Math.round(Math.min(LOOP_LENGTH_SEC - MARKER_SAME_SEC, Math.max(0, sec)) * 1000) / 1000
}

export function cleanMarkerName(name: string): string {
  return name.replace(/\s+/g, ' ').trim().slice(0, MARKER_NAME_MAX)
}

function inOrder(markers: readonly Marker[]): Marker[] {
  // Stable: two markers on one place keep the order they were set in.
  return [...markers].sort((a, b) => a.sec - b.sec)
}

/** The markers as the document keeps them: `{ list: [{ id, sec, name? }] }`. */
export function markersToJson(markers: readonly Marker[]): JsonObject {
  return {
    list: inOrder(markers).map((marker) => {
      const entry: JsonObject = { id: marker.id, sec: marker.sec }
      if (marker.name !== '') entry.name = marker.name
      return entry
    }),
  }
}

/** The markers of a document, in order; whatever is not a marker is left out. */
export function markersFromJson(json: JsonValue | undefined): readonly Marker[] {
  if (typeof json !== 'object' || json === null || Array.isArray(json)) return []
  const list = json.list
  if (!Array.isArray(list)) return []
  const seen = new Set<string>()
  const markers: Marker[] = []
  for (const entry of list) {
    if (typeof entry !== 'object' || entry === null || Array.isArray(entry)) continue
    const { id, sec, name } = entry
    if (typeof id !== 'string' || id === '' || seen.has(id)) continue
    if (typeof sec !== 'number' || !Number.isFinite(sec)) continue
    seen.add(id)
    markers.push({
      id,
      sec: clampMarkerSec(sec),
      name: typeof name === 'string' ? cleanMarkerName(name) : '',
    })
    if (markers.length === MARKER_MAX) break
  }
  return inOrder(markers)
}

/** A marker's number, counted from the left from 1; 0 when it is not among them. */
export function markerNumber(markers: readonly Marker[], id: string): number {
  return markers.findIndex((marker) => marker.id === id) + 1
}

/** Less room than this has no place for three letters of a name and the dots after them. */
const LEAST_NAME_PX = 44

/** About how wide a word is in the lane, with its sides. */
const wordPx = (word: string) => 12 + 6.5 * word.length

/**
 * What the lane writes beside a marker that has `roomPx` to the next one: its
 * name, or its number where it has none or too little of it has room, and
 * nothing where a number would be cut.
 */
export function markerLabel(marker: Marker, number: number, roomPx = Infinity): string {
  if (marker.name !== '' && roomPx >= Math.min(LEAST_NAME_PX, wordPx(marker.name))) return marker.name
  const digits = String(number)
  return roomPx >= wordPx(digits) ? digits : ''
}

/** What a marker is called in a sentence: `marker 3`, or `marker 3 (Bridge)`. */
export function describeMarker(marker: Marker, number: number): string {
  return marker.name !== '' ? `marker ${number} (${marker.name})` : `marker ${number}`
}

/** The marker standing at a place, if one does. */
export function markerAt(markers: readonly Marker[], sec: number): Marker | null {
  return markers.find((marker) => Math.abs(marker.sec - sec) <= MARKER_SAME_SEC) ?? null
}

/** The marker with this number, counted from the left from 1. */
export function markerByNumber(markers: readonly Marker[], number: number): Marker | null {
  return Number.isInteger(number) ? (markers[number - 1] ?? null) : null
}

/**
 * Where Set puts a marker for a playhead at `sec`: where the playhead stands
 * when it is stopped, and on the nearest grid line while it plays, since a
 * press never lands on the moment that was meant.
 */
export function markerPlaceFor(sec: number, playing: boolean): number {
  if (!playing) return clampMarkerSec(sec)
  // A bar at the widest: a grid of several bars would put it far from the moment.
  const stepSec = Math.min(gridSec(), BEATS_PER_BAR * BEAT_SEC)
  return clampMarkerSec(snapSec(sec, stepSec))
}

export interface MarkerEdit {
  markers: readonly Marker[]
  /** The marker the edit was about: the one added, or the one already standing there. */
  marker: Marker | null
}

/**
 * Sets a marker at a place. A place that has one keeps it (and, given a name,
 * renames it); a timeline that is full takes no more.
 */
export function addMarker(
  markers: readonly Marker[],
  sec: number,
  options: { id?: string; name?: string } = {},
): MarkerEdit {
  const at = clampMarkerSec(sec)
  const there = markerAt(markers, at)
  if (there) {
    if (options.name === undefined) return { markers, marker: there }
    const renamed = renameMarker(markers, there.id, options.name)
    return { markers: renamed, marker: renamed.find((marker) => marker.id === there.id) ?? null }
  }
  if (markers.length >= MARKER_MAX) return { markers, marker: null }
  const marker: Marker = {
    id: options.id ?? createMarkerId(),
    sec: at,
    name: cleanMarkerName(options.name ?? ''),
  }
  return { markers: inOrder([...markers, marker]), marker }
}

export function removeMarker(markers: readonly Marker[], id: string): readonly Marker[] {
  const next = markers.filter((marker) => marker.id !== id)
  return next.length === markers.length ? markers : next
}

/** Moves a marker; it may pass its neighbours, and then takes the number of where it lands. */
export function moveMarker(markers: readonly Marker[], id: string, sec: number): readonly Marker[] {
  const at = clampMarkerSec(sec)
  const marker = markers.find((item) => item.id === id)
  if (!marker || marker.sec === at) return markers
  return inOrder(markers.map((item) => (item.id === id ? { ...item, sec: at } : item)))
}

export function renameMarker(markers: readonly Marker[], id: string, name: string): readonly Marker[] {
  const cleaned = cleanMarkerName(name)
  const marker = markers.find((item) => item.id === id)
  if (!marker || marker.name === cleaned) return markers
  return markers.map((item) => (item.id === id ? { ...item, name: cleaned } : item))
}

/** The first marker after a place; none at the last one. */
export function nextMarker(markers: readonly Marker[], sec: number): Marker | null {
  return markers.find((marker) => marker.sec > sec + MARKER_SAME_SEC) ?? null
}

/**
 * The marker before a place. Playing, a playhead that has only just left a
 * marker goes to the one before that; with none before, it goes back to the
 * one it just left.
 */
export function previousMarker(
  markers: readonly Marker[],
  sec: number,
  playing = false,
): Marker | null {
  const before = markers.filter((marker) => marker.sec < sec - MARKER_SAME_SEC)
  if (before.length === 0) return null
  const last = before[before.length - 1]
  if (playing && sec - last.sec < MARKER_BACK_GRACE_SEC && before.length > 1) {
    return before[before.length - 2]
  }
  return last
}
