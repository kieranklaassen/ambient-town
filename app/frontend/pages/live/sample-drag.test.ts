import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, loadSoundPacks, packSamples } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { wayTakeUrl } from '@/audio/way-takes'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { DEFAULT_BARS, setFieldBars } from '@/audio/tempo'

import {
  DROP_REACH_PX,
  SAMPLE_DRAG_MIME,
  dropPlace,
  droppedStroke,
  hideDragImage,
  isAllowedSampleUrl,
  noRoomAcross,
  parseSampleDrag,
  readSampleDragData,
  serializeSampleDrag,
  strokeAcross,
} from './sample-drag'
import { MIN_CLIP_SEC, applySourceDuration, clipRepeats } from './timeline-clips'
import { LOOP_LENGTH_SEC, PLACEHOLDER_DURATION_SEC, ROOM_ROWS, SNAP_SEC, createSampleRegion } from './timeline-model'

describe('serializeSampleDrag / parseSampleDrag', () => {
  it('round-trips a sample id payload', () => {
    const payload = { sampleId: 42, name: 'pad', url: '/rails/active_storage/blobs/xyz' }
    expect(parseSampleDrag(serializeSampleDrag(payload))).toEqual(payload)
  })

  it('returns null for empty or malformed drop data', () => {
    expect(parseSampleDrag(null)).toBeNull()
    expect(parseSampleDrag('')).toBeNull()
    expect(parseSampleDrag('not-json')).toBeNull()
    expect(parseSampleDrag('{"sampleId":"x","name":"a","url":"/u"}')).toBeNull()
    expect(parseSampleDrag('{"sampleId":1,"name":1,"url":"/u"}')).toBeNull()
  })

  it('rejects cross-origin and unsafe sample urls', () => {
    const evil = serializeSampleDrag({
      sampleId: 1,
      name: 'x',
      url: 'http://127.0.0.1:8080/secret',
    })
    expect(parseSampleDrag(evil)).toBeNull()
    expect(
      parseSampleDrag(
        serializeSampleDrag({ sampleId: 1, name: 'x', url: 'https://evil.example/a.wav' }),
      ),
    ).toBeNull()
    expect(
      parseSampleDrag(serializeSampleDrag({ sampleId: 1, name: 'x', url: '//evil.example/a.wav' })),
    ).toBeNull()
  })

  it('allows blob urls and same-origin absolute urls', () => {
    expect(isAllowedSampleUrl('blob:https://app.example/uuid-1')).toBe(true)
    expect(isAllowedSampleUrl('https://app.example/rails/blob', 'https://app.example')).toBe(true)
    expect(isAllowedSampleUrl('https://other.example/rails/blob', 'https://app.example')).toBe(false)
  })

  it('allows a path from the root, and none that a browser reads as another site', () => {
    for (const origin of ['https://app.example', '', 'null']) {
      expect(isAllowedSampleUrl('/rails/active_storage/blobs/xyz', origin)).toBe(true)
      expect(isAllowedSampleUrl('/samples/a\\b.wav', origin)).toBe(true)
      expect(isAllowedSampleUrl('//evil.example/a.wav', origin)).toBe(false)
      // To a browser a backslash is a slash, and a tab or a line break is not there at all.
      expect(isAllowedSampleUrl('/\\evil.example/a.wav', origin)).toBe(false)
      expect(isAllowedSampleUrl('/\t/evil.example/a.wav', origin)).toBe(false)
      expect(isAllowedSampleUrl('/\n/evil.example/a.wav', origin)).toBe(false)
      expect(isAllowedSampleUrl('/\r\\evil.example/a.wav', origin)).toBe(false)
    }
  })

  it('allows the url of a take, and nothing that only looks like one', () => {
    const url = takeUrl(takeSampleId(1))
    expect(isAllowedSampleUrl(url)).toBe(true)
    const payload = { sampleId: takeSampleId(1), name: 'Take 1', url }
    expect(parseSampleDrag(serializeSampleDrag(payload))).toEqual(payload)
    expect(isAllowedSampleUrl('take:')).toBe(false)
    expect(isAllowedSampleUrl('take:nope')).toBe(false)
    expect(isAllowedSampleUrl('take:0')).toBe(false)
    expect(isAllowedSampleUrl('take:-1')).toBe(false)
  })

  it('allows a factory sound the bank or a pack has, and no other factory url', async () => {
    // Until the packs' sounds are here a name may be one of theirs (sample-loader-packs.test.ts).
    await loadSoundPacks()
    for (const packed of packSamples().slice(0, 3)) expect(isAllowedSampleUrl(packed.url)).toBe(true)
    const [sample] = FACTORY_SAMPLES
    expect(isAllowedSampleUrl(sample.url)).toBe(true)
    const payload = { sampleId: sample.id, name: sample.name, url: sample.url }
    expect(parseSampleDrag(serializeSampleDrag(payload))).toEqual(payload)
    expect(isAllowedSampleUrl('factory:no-such-sound')).toBe(false)
    expect(isAllowedSampleUrl('factory:')).toBe(false)
    expect(isAllowedSampleUrl(`factory://evil.example/${sample.sound.id}`)).toBe(false)
  })

  it('allows a made sound by its id, and no other made url', () => {
    const sampleId = MADE_SAMPLE_ID_BASE + 3
    const url = madeSoundUrl(sampleId)
    expect(url).toBe('made:2000000003')
    expect(isAllowedSampleUrl(url)).toBe(true)
    expect(isAllowedSampleUrl(madeSoundUrl(MADE_SAMPLE_ID_BASE))).toBe(true)
    const payload = { sampleId, name: 'Glass pad', url }
    expect(parseSampleDrag(serializeSampleDrag(payload))).toEqual(payload)

    // Below the made range, or not a whole number: it names no made sound.
    expect(isAllowedSampleUrl('made:')).toBe(false)
    expect(isAllowedSampleUrl('made:7')).toBe(false)
    expect(isAllowedSampleUrl(`made:${MADE_SAMPLE_ID_BASE - 1}`)).toBe(false)
    expect(isAllowedSampleUrl(`made:${MADE_SAMPLE_ID_BASE}.5`)).toBe(false)
    expect(isAllowedSampleUrl('made:glass-pad')).toBe(false)
    expect(isAllowedSampleUrl(`made://evil.example/${sampleId}`)).toBe(false)
    expect(parseSampleDrag(serializeSampleDrag({ sampleId, name: 'x', url: 'made:7' }))).toBeNull()
  })

  it('allows a pass of a made sound played a way, and no made url that only looks like one', () => {
    const url = madeSoundUrl(MADE_SAMPLE_ID_BASE + 3)
    const pass = wayTakeUrl(url, { way: 'rising', seed: 5, far: 50, take: 2 })
    expect(pass).toBe('made:2000000003@rising@5@50@2')
    expect(isAllowedSampleUrl(pass)).toBe(true)
    expect(isAllowedSampleUrl(wayTakeUrl(url, { way: 'rising', seed: -7, far: 100, take: 0 }))).toBe(true)

    // Not a pass as a pass is written, or of no made sound.
    expect(isAllowedSampleUrl(`${url}@x`)).toBe(false)
    expect(isAllowedSampleUrl(`${url}@rising@5@50`)).toBe(false)
    expect(isAllowedSampleUrl(`${url}@rising@5@50@2@1`)).toBe(false)
    expect(isAllowedSampleUrl(`${url}@rising@5@101@2`)).toBe(false)
    expect(isAllowedSampleUrl(`${url}@Rising@5@50@2`)).toBe(false)
    expect(isAllowedSampleUrl('made:7@rising@5@50@2')).toBe(false)
    expect(isAllowedSampleUrl(`made://evil.example/${MADE_SAMPLE_ID_BASE}@rising@5@50@2`)).toBe(false)
  })
})

function fakeDataTransfer(entries: Record<string, string>): DataTransfer {
  return {
    getData: (type: string) => entries[type] ?? '',
    setData: () => {},
  } as unknown as DataTransfer
}

describe('readSampleDragData', () => {
  it('accepts only the typed MIME type, not text/plain', () => {
    const payload = { sampleId: 7, name: 'kick', url: '/samples/kick.wav' }
    const serialized = serializeSampleDrag(payload)
    expect(readSampleDragData(fakeDataTransfer({ 'text/plain': serialized }))).toBeNull()
    expect(readSampleDragData(fakeDataTransfer({ [SAMPLE_DRAG_MIME]: serialized }))).toEqual(payload)
  })
})

describe('dropPlace', () => {
  // A field 640 px wide (20 px a second) and 24 rows of 20 px, seen whole.
  const lane = { left: 100, right: 740, top: 50, bottom: 530, width: 640 }
  const at = (clientX: number, clientY: number) => ({ clientX, clientY })

  it('is the snapped second and the row a stroke of that size is centred on', () => {
    expect(dropPlace(at(100, 50), lane, lane, 1, 20)).toEqual({ startSec: 0, row: 0 })
    // 8.3 s snaps to the half second; a stroke two rows tall has its top row at the pointer.
    expect(dropPlace(at(266, 255), lane, lane, 2, 20)).toEqual({ startSec: 8.5, row: 10 })
    // Three rows tall, it sits a row higher, around the pointer.
    expect(dropPlace(at(266, 255), lane, lane, 3, 20)).toEqual({ startSec: 8.5, row: 9 })
  })

  it('keeps a tall stroke inside the room at its bottom edge', () => {
    expect(dropPlace(at(300, 529), lane, lane, 4, 20)).toEqual({ startSec: 10, row: ROOM_ROWS - 4 })
  })

  it('is the nearest place on the field just beside it', () => {
    // Left of the start of the loop is the start.
    expect(dropPlace(at(99, 100), lane, lane, 2, 20)).toEqual({ startSec: 0, row: 2 })
    expect(dropPlace(at(100 - DROP_REACH_PX, 100), lane, lane, 2, 20)).toEqual({ startSec: 0, row: 2 })
    // Above and below: the beat under the pointer, in the top row and the bottom ones.
    expect(dropPlace(at(300, 49), lane, lane, 2, 20)).toEqual({ startSec: 10, row: 0 })
    expect(dropPlace(at(300, 530 + DROP_REACH_PX), lane, lane, 2, 20)).toEqual({ startSec: 10, row: ROOM_ROWS - 2 })
    // Off a corner: the corner.
    expect(dropPlace(at(80, 30), lane, lane, 2, 20)).toEqual({ startSec: 0, row: 0 })
    // Past the end of the loop there is no room for a stroke: the last step before it.
    expect(dropPlace(at(741, 100), lane, lane, 2, 20)).toEqual({ startSec: LOOP_LENGTH_SEC - SNAP_SEC, row: 2 })
    // On the field the end itself is still a place, as it was.
    expect(dropPlace(at(740, 100), lane, lane, 2, 20)).toEqual({ startSec: LOOP_LENGTH_SEC, row: 2 })
  })

  it('is nowhere further from the field than the reach', () => {
    expect(dropPlace(at(100 - DROP_REACH_PX - 1, 100), lane, lane, 2, 20)).toBeNull()
    expect(dropPlace(at(740 + DROP_REACH_PX + 1, 100), lane, lane, 2, 20)).toBeNull()
    expect(dropPlace(at(300, 50 - DROP_REACH_PX - 1), lane, lane, 2, 20)).toBeNull()
    expect(dropPlace(at(300, 530 + DROP_REACH_PX + 1), lane, lane, 2, 20)).toBeNull()
    // With no reach asked for, only the field itself.
    expect(dropPlace(at(99, 100), lane, lane, 2, 20, 0)).toBeNull()
    expect(dropPlace(at(100, 100), lane, lane, 2, 20, 0)).toEqual({ startSec: 0, row: 2 })
  })

  it('counts the reach from the part of the field that shows, not from what is scrolled out of its pane', () => {
    // The field is zoomed to twice the pane and scrolled 200 px along.
    const wide = { left: -100, right: 1180, top: 50, bottom: 530, width: 1280 }
    const view = { left: 100, right: 740, top: 50, bottom: 530, width: 640 }
    expect(dropPlace(at(30, 100), wide, view, 2, 20)).toBeNull()
    expect(dropPlace(at(900, 100), wide, view, 2, 20)).toBeNull()
    // Just left of the pane: the first beat that shows, which is where the stroke is drawn.
    expect(dropPlace(at(60, 100), wide, view, 2, 20)).toEqual({ startSec: 5, row: 2 })
    // In the pane, the place counts from the field's own left edge: 300 px in, at 40 px a second.
    expect(dropPlace(at(200, 100), wide, view, 2, 20)).toEqual({ startSec: 7.5, row: 2 })
  })

  it('is nowhere on a field that has not been laid out', () => {
    expect(dropPlace(at(0, 0), { left: 0, right: 0, top: 0, bottom: 0, width: 0 }, lane, 2, 20)).toBeNull()
  })
})

describe('droppedStroke', () => {
  const sample = { sampleId: 7, name: 'Warm pad', url: '/warm-pad' }
  const place = { startSec: 4, row: 6, rows: 3 }

  it('is the sample at the place, at the brush size', () => {
    const stroke = droppedStroke(sample, place, { decodedSec: null, knownSec: null })
    expect(stroke).toMatchObject({ sampleId: 7, name: 'Warm pad', url: '/warm-pad', startSec: 4, row: 6, rows: 3 })
  })

  it('takes its real length once the sound has been read', () => {
    const stroke = droppedStroke(sample, place, { decodedSec: 12.25, knownSec: 16 })
    expect(stroke.durationSec).toBe(12.25)
    expect(stroke.sourceDurationSec).toBe(12.25)
  })

  it('takes the length known for it before it has been read, and still waits for its source', () => {
    const stroke = droppedStroke(sample, place, { decodedSec: null, knownSec: 16 })
    expect(stroke.durationSec).toBe(16)
    // The source's length is set when the audio arrives, which is what shows its waveform.
    expect(stroke.sourceDurationSec).toBeNull()
  })

  it('is cut to the room the loop has left, read or not', () => {
    const late = { ...place, startSec: LOOP_LENGTH_SEC - 5 }
    expect(droppedStroke(sample, late, { decodedSec: null, knownSec: 16 }).durationSec).toBe(5)
    expect(droppedStroke(sample, late, { decodedSec: 16, knownSec: null }).durationSec).toBe(5)
    const end = { ...place, startSec: LOOP_LENGTH_SEC }
    expect(droppedStroke(sample, end, { decodedSec: null, knownSec: 16 }).durationSec).toBe(MIN_CLIP_SEC)
  })

  it('is a placeholder when nothing is known of its length', () => {
    expect(droppedStroke(sample, place, { decodedSec: null, knownSec: null }).durationSec).toBe(PLACEHOLDER_DURATION_SEC)
  })

  it('keeps the id it is given, and has its own otherwise', () => {
    expect(droppedStroke(sample, place, { decodedSec: null, knownSec: null }, 'dragged').id).toBe('dragged')
    const one = droppedStroke(sample, place, { decodedSec: null, knownSec: null })
    const two = droppedStroke(sample, place, { decodedSec: null, knownSec: null })
    expect(one.id).not.toBe(two.id)
  })
})

describe('strokeAcross', () => {
  const sample = { sampleId: 7, name: 'Warm pad', url: '/warm-pad' }
  const lying = (row: number, rows: number, startSec = 0, durationSec = 4) =>
    createSampleRegion({ sampleId: 3, name: 'Rain', url: '/rain', startSec, durationSec, row, rows })

  afterEach(() => setFieldBars(DEFAULT_BARS))

  it('runs from the start of the piece to its end, in the top rows of an empty field', () => {
    const stroke = strokeAcross(sample, [], 2, null)
    expect(stroke).toMatchObject({ sampleId: 7, name: 'Warm pad', url: '/warm-pad', startSec: 0, durationSec: LOOP_LENGTH_SEC, row: 0, rows: 2, offsetSec: 0 })
  })

  it('is as long as the piece is now, not sixteen bars', () => {
    const sixteen = LOOP_LENGTH_SEC
    setFieldBars(DEFAULT_BARS * 2)
    expect(strokeAcross(sample, [], 2, null)!.durationSec).toBe(sixteen * 2)
  })

  it('keeps that length when its sound is read later, and a shorter sound comes round inside it', () => {
    const stroke = strokeAcross(sample, [], 2, null)!
    expect(stroke.sourceDurationSec).toBeNull()
    const read = applySourceDuration(stroke, 5)
    expect(read.durationSec).toBe(LOOP_LENGTH_SEC)
    expect(read.sourceDurationSec).toBe(5)
    // Read already, it knows its sound's length from the first.
    const known = strokeAcross(sample, [], 2, 5)!
    expect(known).toMatchObject({ durationSec: LOOP_LENGTH_SEC, sourceDurationSec: 5 })
    expect(clipRepeats(known)).toBe(LOOP_LENGTH_SEC / 5)
  })

  it('is cut at the end of the piece when its sound is longer', () => {
    expect(strokeAcross(sample, [], 2, LOOP_LENGTH_SEC * 3)!.durationSec).toBe(LOOP_LENGTH_SEC)
  })

  it('lays a sound that keeps time and ends once, from the start: a fill or a rise does not come round inside it', () => {
    const banked = (number: number) => FACTORY_SAMPLES.find((entry) => entry.sound.number === number)!
    const of = (number: number) => ({ sampleId: banked(number).id, name: banked(number).name, url: banked(number).url })
    for (const number of [437, 471]) {
      const once = strokeAcross(of(number), [], 2, 2)!
      expect(once, String(number)).toMatchObject({ startSec: 0, durationSec: 2, sourceDurationSec: 2, offsetSec: 0, row: 0 })
      expect(clipRepeats(once), String(number)).toBe(1)
      // It needs rows free only for as long as it is: a stroke further on in the top rows is not in its way.
      expect(strokeAcross(of(number), [lying(0, 2, 8)], 2, 2)!.row, String(number)).toBe(0)
      expect(strokeAcross(of(number), [lying(0, 2, 1)], 2, 2)!.row, String(number)).toBe(2)
      // Longer than the piece, it is cut at the end like any sound.
      expect(strokeAcross(of(number), [], 2, LOOP_LENGTH_SEC * 3)!.durationSec, String(number)).toBe(LOOP_LENGTH_SEC)
      // Not read yet, it is laid across and ends with its sound once that is read.
      const unread = strokeAcross(of(number), [], 2, null)!
      expect(unread.durationSec, String(number)).toBe(LOOP_LENGTH_SEC)
      expect(applySourceDuration(unread, 2).durationSec, String(number)).toBe(2)
    }
    // The groove beside them comes round across the whole piece, and so does a single hit.
    for (const number of [401, 451]) {
      const across = strokeAcross(of(number), [], 2, 2)!
      expect(across.durationSec, String(number)).toBe(LOOP_LENGTH_SEC)
      expect(clipRepeats(across), String(number)).toBe(LOOP_LENGTH_SEC / 2)
    }
  })

  it('lands on the first rows nothing lies on anywhere along the piece', () => {
    // One short stroke near the end of the top rows is in the way of the whole stretch.
    expect(strokeAcross(sample, [lying(0, 2, LOOP_LENGTH_SEC - 4)], 2, null)!.row).toBe(2)
    expect(strokeAcross(sample, [lying(0, 2), lying(2, 2)], 2, null)!.row).toBe(4)
    // A gap one row tall is too small for a stroke two rows tall.
    expect(strokeAcross(sample, [lying(0, 1), lying(2, 2)], 2, null)!.row).toBe(4)
    expect(strokeAcross(sample, [lying(0, 1), lying(2, 2)], 1, null)!.row).toBe(1)
  })

  it('is no stroke at all when no rows of its height are free the whole way: it never lands on one that is there', () => {
    const full = Array.from({ length: ROOM_ROWS }, (_, row) => lying(row, 1))
    expect(strokeAcross(sample, full, 2, null)).toBeNull()
    expect(strokeAcross(sample, full, 1, null)).toBeNull()
    // Twelve strokes two rows tall, as twelve Returns at the brush's size leave the room.
    const twelve = Array.from({ length: ROOM_ROWS / 2 }, (_, at) => lying(at * 2, 2, 0, LOOP_LENGTH_SEC))
    expect(strokeAcross(sample, twelve, 2, null)).toBeNull()
    // One row free is room for a stroke one row tall, and none for one two rows tall.
    expect(strokeAcross(sample, full.slice(0, -1), 1, null)?.row).toBe(ROOM_ROWS - 1)
    expect(strokeAcross(sample, full.slice(0, -1), 2, null)).toBeNull()
    // Strokes that are not in the way anywhere along the piece do not fill it.
    expect(strokeAcross(sample, full.slice(2), 2, null)?.row).toBe(0)
  })

  it('says why nothing was laid, by the height of the brush', () => {
    expect(noRoomAcross(1)).toBe('Nothing laid: no row is free across the whole piece. Erase a stroke first.')
    expect(noRoomAcross(2)).toBe('Nothing laid: no 2 rows together are free across the whole piece. Erase a stroke, or pick a smaller brush.')
  })

  it('takes the id it is given, and one of its own each time it is given none', () => {
    expect(strokeAcross(sample, [], 2, null, 'laid')!.id).toBe('laid')
    expect(strokeAcross(sample, [], 2, null)!.id).not.toBe(strokeAcross(sample, [], 2, null)!.id)
  })
})

describe('hideDragImage', () => {
  it('does nothing where there is no image to put in its place', () => {
    // Node has no Image: the drag keeps the browser's own picture.
    const setDragImage = vi.fn()
    hideDragImage({ setDragImage } as unknown as DataTransfer)
    expect(setDragImage).not.toHaveBeenCalled()
    expect(() => hideDragImage({} as DataTransfer)).not.toThrow()
  })
})
