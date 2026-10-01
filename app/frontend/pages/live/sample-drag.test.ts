import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'

import {
  SAMPLE_DRAG_MIME,
  isAllowedSampleUrl,
  parseSampleDrag,
  readSampleDragData,
  serializeSampleDrag,
} from './sample-drag'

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

  it('allows a factory sound the bank has, and no other factory url', () => {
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
