import { endsInTime, factorySoundFromUrl, isFactoryUrl, soundPacksArrived } from '@/audio/factory-sounds'
import { isMadeUrl } from '@/audio/made-sounds'
import { isTakeUrl, takeSampleIdFromUrl } from '@/audio/takes'
import { TIME_BASE } from '@/audio/tempo'
import { madeSoundAt } from '@/audio/way-takes'

import { paintRow } from './paint-tools'
import { MIN_CLIP_SEC, applySourceDuration, openRow, rowLimit } from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  SNAP_SEC,
  clampRows,
  createSampleRegion,
  gridSec,
  lastLineSec,
  snapDropSec,
  snapSec,
  type SampleRegion,
} from './timeline-model'

export const SAMPLE_DRAG_MIME = 'application/x-ambient-sample'

export interface SampleDragPayload {
  sampleId: number
  name: string
  url: string
}

/**
 * Same-origin http(s)/relative paths, blob: URLs, the factory sounds the
 * bank and its packs really have, made sounds and recorded takes — rejects cross-origin
 * drag forgery. A `factory:` or `made:` url is never fetched: it names a
 * sound that is rendered in the page. Nor is a `take:` url: it names a
 * recording kept in this browser.
 */
export function isAllowedSampleUrl(url: string, origin: string = defaultOrigin()): boolean {
  if (url.startsWith('blob:')) return true
  // Until the packs' sounds have arrived, a name nobody knows may be one of theirs: the loader waits to see, and loads nothing if it is not.
  if (isFactoryUrl(url)) return factorySoundFromUrl(url) !== undefined || !soundPacksArrived()
  // A made sound is rendered from its recipe, and so is a pass of it played a way; a url that names neither simply loads nothing.
  if (isMadeUrl(url)) return madeSoundAt(url) !== null
  if (isTakeUrl(url)) return takeSampleIdFromUrl(url) !== null
  // A path from the root is this site's own only where a browser reads it so.
  if (url.startsWith('/')) return staysOnSite(url, origin)
  try {
    const parsed = new URL(url)
    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') return false
    if (!origin) return false
    return parsed.origin === origin
  } catch {
    return false
  }
}

/** What a path is read against where the page has no address of its own: a site that is nowhere. */
const NO_SITE = 'http://nowhere.invalid'

/**
 * Whether a url that begins with a slash is still this site's once a browser
 * has read it. To a browser a backslash is a slash, and a tab or a line break
 * is not there at all: `/\host`, like `//host`, names another site, and a
 * fetch of it goes there.
 */
function staysOnSite(path: string, origin: string): boolean {
  let site: URL
  try {
    site = new URL(origin)
  } catch {
    site = new URL(NO_SITE)
  }
  try {
    const read = new URL(path, site)
    return read.protocol === site.protocol && read.host === site.host
  } catch {
    return false
  }
}

function defaultOrigin(): string {
  if (typeof window === 'undefined' || !window.location?.origin) return ''
  return window.location.origin
}

export function serializeSampleDrag(payload: SampleDragPayload): string {
  return JSON.stringify(payload)
}

export function parseSampleDrag(raw: string | null | undefined): SampleDragPayload | null {
  if (raw == null || raw === '') return null
  try {
    const parsed: unknown = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object') return null
    const record = parsed as Record<string, unknown>
    const sampleId = record.sampleId
    const name = record.name
    const url = record.url
    if (typeof sampleId !== 'number' || !Number.isFinite(sampleId)) return null
    if (typeof name !== 'string' || typeof url !== 'string') return null
    if (!isAllowedSampleUrl(url)) return null
    return { sampleId, name, url }
  } catch {
    return null
  }
}

export function setSampleDragData(dataTransfer: DataTransfer, payload: SampleDragPayload): void {
  const serialized = serializeSampleDrag(payload)
  dataTransfer.setData(SAMPLE_DRAG_MIME, serialized)
  // text/plain helps some browsers surface the drag; readers must not trust it alone
  dataTransfer.setData('text/plain', serialized)
  dataTransfer.effectAllowed = 'copy'
}

export function readSampleDragData(dataTransfer: DataTransfer): SampleDragPayload | null {
  // Only the typed MIME — never text/plain, which any page can forge on drop.
  return parseSampleDrag(dataTransfer.getData(SAMPLE_DRAG_MIME))
}

// The drag as it is seen --------------------------------------------------------
//
// A sample dragged out of the browser is drawn as the stroke it will be, from
// the moment the drag starts: under the pointer on the way to the field, and
// on the field at the place it would land. The browser's own drag image (a
// picture of the row) is put out of sight for it.

/** The sample being dragged out of the browser, as the page knows it while the drag lasts. */
export interface DraggedSample extends SampleDragPayload {
  /** Its length where that is known before it is decoded: a factory sound's, a take's. */
  durationSec: number | null
  /** The brush size its stroke will have. */
  rows: number
  /** The brush colour its stroke will have, 1 … 6. */
  colour: number
  /**
   * Carried by a pointer held down, not by the browser's own drag: a sound
   * of the hand in focus mode, which a pen and a finger take hold of too.
   * It lands where the pointer lifts, if that is on the field.
   */
  byPointer?: boolean
  /** The pointer that carries it, where it is carried by one: no other pointer moves it or lets it go. */
  pointerId?: number
}

/** A place on the field: where a stroke starts and its top row. */
export interface DropPlace {
  startSec: number
  row: number
}

/** A rectangle on screen, as `getBoundingClientRect` gives it. */
type Box = Pick<DOMRect, 'left' | 'right' | 'top' | 'bottom' | 'width'>

/**
 * How far outside the field a sample may be let go and still land: three cells
 * of the grid. A drop that close was meant for the field, at the place on it
 * nearest the pointer; one further off is a drag called off.
 */
export const DROP_REACH_PX = 60

/**
 * Where a sample let go at this point of the screen would land, or null when
 * the point is neither on the part of the field that shows nor within
 * `reachPx` of it. `lane` is the whole field, `view` the pane it is seen
 * through. A point beside the field lands at the nearest place on it: left of
 * the start of the loop is the start. The answer is what the drop itself
 * works out, so the stroke drawn during the drag is the one that lands.
 */
export function dropPlace(
  point: { clientX: number; clientY: number },
  lane: Box,
  view: Box,
  rows: number,
  rowPx: number,
  reachPx: number = DROP_REACH_PX,
): DropPlace | null {
  if (lane.width <= 0) return null
  const left = Math.max(lane.left, view.left)
  const right = Math.min(lane.right, view.right)
  const top = Math.max(lane.top, view.top)
  const bottom = Math.min(lane.bottom, view.bottom)
  if (right < left || bottom < top) return null
  if (
    point.clientX < left - reachPx ||
    point.clientX > right + reachPx ||
    point.clientY < top - reachPx ||
    point.clientY > bottom + reachPx
  ) {
    return null
  }
  const x = Math.min(right, Math.max(left, point.clientX))
  const y = Math.min(bottom, Math.max(top, point.clientY))
  const startSec = snapDropSec(((x - lane.left) / lane.width) * LOOP_LENGTH_SEC)
  // Past the end there is no room for a stroke: one let go beyond it lands on the last step before it, which
  // on a grid is its last line inside the piece.
  const last = TIME_BASE === 'bpm' && gridSec() > 0 ? lastLineSec() : Math.max(0, snapSec(LOOP_LENGTH_SEC - SNAP_SEC))
  return {
    startSec: point.clientX > right ? Math.min(startSec, last) : startSec,
    row: paintRow(y - lane.top, rows, rowPx),
  }
}

/**
 * The stroke a sample dropped at a place becomes. Decoded, it takes its real
 * length (cut to the room the loop has left). Not yet decoded, it takes the
 * length known for it, so it does not change size when its audio arrives; a
 * sample nothing is known of lands at a placeholder length until it is read.
 */
export function droppedStroke(
  sample: SampleDragPayload,
  place: DropPlace & { rows: number },
  length: { decodedSec: number | null; knownSec: number | null },
  id?: string,
): SampleRegion {
  const region = createSampleRegion({
    sampleId: sample.sampleId,
    name: sample.name,
    url: sample.url,
    startSec: place.startSec,
    row: place.row,
    rows: place.rows,
    ...(id === undefined ? {} : { id }),
  })
  if (length.decodedSec != null) return applySourceDuration(region, length.decodedSec)
  if (length.knownSec == null) return region
  const room = Math.max(MIN_CLIP_SEC, LOOP_LENGTH_SEC - region.startSec)
  return { ...region, durationSec: Math.max(MIN_CLIP_SEC, Math.min(length.knownSec, room)) }
}

/**
 * The stroke a sample laid across the whole piece becomes: Return on its row
 * in the browser. It runs from the start to the end on the first rows nothing
 * lies on over that stretch, so it does not land on a stroke that is there,
 * and it keeps that length whatever its sound's own turns out to be: a
 * shorter sound comes round again inside it, a longer one is cut at the end.
 * A sound that keeps time and ends (a fill, a rise) is not played again: it
 * is laid once, from the start, on the first rows free for as long as it is.
 * Null when no rows of that height are free the whole way: it is not put on
 * top of a stroke that is there.
 */
export function strokeAcross(
  sample: SampleDragPayload,
  strokes: readonly SampleRegion[],
  rows: number,
  decodedSec: number | null,
  id?: string,
): SampleRegion | null {
  const tall = clampRows(rows)
  const durationSec = decodedSec != null && endsInTime(sample.sampleId) ? Math.min(decodedSec, LOOP_LENGTH_SEC) : LOOP_LENGTH_SEC
  const row = openRow(strokes, 0, durationSec, tall, rowLimit(tall))
  if (row === null) return null
  return createSampleRegion({
    sampleId: sample.sampleId,
    name: sample.name,
    url: sample.url,
    startSec: 0,
    durationSec,
    ...(decodedSec == null ? {} : { sourceDurationSec: decodedSec }),
    row,
    rows: tall,
    fixedLength: true,
    ...(id === undefined ? {} : { id }),
  })
}

/** What the browser says when Return laid nothing because `strokeAcross` found no room. */
export function noRoomAcross(rows: number): string {
  const tall = clampRows(rows)
  return tall === 1
    ? 'Nothing laid: no row is free across the whole piece. Erase a stroke first.'
    : `Nothing laid: no ${tall} rows together are free across the whole piece. Erase a stroke, or pick a smaller brush.`
}

/** A drag image nobody sees: one clear pixel, made once so it is loaded by the time a drag starts. */
const BLANK_DRAG_IMAGE: HTMLImageElement | null = (() => {
  if (typeof Image === 'undefined') return null
  const image = new Image()
  image.src = 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'
  return image
})()

/** Puts the browser's own picture of what is dragged out of sight: the page draws the stroke instead. */
export function hideDragImage(dataTransfer: DataTransfer): void {
  if (!BLANK_DRAG_IMAGE || typeof dataTransfer.setDragImage !== 'function') return
  dataTransfer.setDragImage(BLANK_DRAG_IMAGE, 0, 0)
}
