// An instrument of the person's own as the preset list takes it: a row among
// the presets, and a preview to hear before it is put under the keys.
//
// The row is the instrument dressed as a preset of the Zone Sampler, under
// an id that tells it from every bank and made preset (`instrumentPatchId`).
// The preview is the instrument itself, rendered offline through the Zone
// Sampler the keys would play it through: its sampled keys one after the
// other, lowest first, with its sounds as they are edited now.
//
//   recipe + take ──→ zones + sounds (made-instruments.ts) ──→ Zone Sampler, offline ──→ a few seconds of audio
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_PEAK_DB, PREVIEW_SECONDS, prepareZoneLoad, renderPatch, type Phrase } from '@kieranklaassen/live-mix/dsp'

import { describeFactoryDevice, type FactoryRenderContext, type PresetPatch } from './factory'
import { INSTRUMENT_KEY_GAIN } from './key-gain'
import { ZONE_CAPACITY, ZONE_INSTRUMENT, instrumentMap, instrumentSamples, instrumentSummary, type InstrumentOrigin, type MadeInstrument } from './made-instruments'

/** The group of the preset list that holds what is the person's own, by the id its rows carry as their category. */
export const OWN_CATEGORY = 'yours'

const PATCH_PREFIX = 'instrument:'

/** The id an instrument's row goes by in the preset list: no bank or made preset has one like it. */
export function instrumentPatchId(instrumentId: string): string {
  return `${PATCH_PREFIX}${instrumentId}`
}

/** The instrument a row of the preset list is, by id; null for a preset. */
export function instrumentIdOfPatch(patchId: string): string | null {
  return patchId.startsWith(PATCH_PREFIX) ? patchId.slice(PATCH_PREFIX.length) : null
}

/** How an instrument came to be, as a sentence says it. */
export const ORIGIN_WORDS: Record<InstrumentOrigin, string> = {
  played: 'played into the live input',
  pulled: 'pulled out of a recording',
  imported: 'opened from an instrument file',
}

/** The Zone Sampler's Attack and Release as a file set them for the whole instrument, held inside the knobs' ranges. */
export function instrumentParams(instrument: Pick<MadeInstrument, 'attackSec' | 'releaseSec'>): Record<string, number> {
  const params: Record<string, number> = {}
  if (instrument.attackSec !== undefined) params.attack = Math.min(8, Math.max(0.001, instrument.attackSec))
  if (instrument.releaseSec !== undefined) params.release = Math.min(12, Math.max(0.01, instrument.releaseSec))
  return params
}

/** An instrument as a preset of the Zone Sampler: what its row in the preset list is made of. */
export function instrumentPatch(instrument: MadeInstrument): PresetPatch {
  return {
    id: instrumentPatchId(instrument.id),
    name: instrument.name,
    category: OWN_CATEGORY,
    description: `An instrument of your own, ${ORIGIN_WORDS[instrument.from]}: ${instrumentSummary(instrument)}. Its sounds are one recording under Takes.`,
    instrument: { deviceId: ZONE_INSTRUMENT, params: instrumentParams(instrument) },
    effects: [],
  }
}

/** The most sampled keys a preview plays: of more, these many spread evenly from the lowest to the highest. */
export const PREVIEW_KEYS_MAX = 8
/** How long after its last note starts a preview runs on, for the note to ring. */
const PREVIEW_TAIL_SEC = 1.5

/** The keys a preview plays: the instrument's sampled keys, lowest first, thinned evenly where there are many. */
export function previewKeys(instrument: Pick<MadeInstrument, 'zones'>): number[] {
  const roots = [...new Set(instrument.zones.map((zone) => Math.round(zone.rootKey)))].sort((a, b) => a - b)
  if (roots.length <= PREVIEW_KEYS_MAX) return roots
  return Array.from({ length: PREVIEW_KEYS_MAX }, (_, index) => roots[Math.round((index * (roots.length - 1)) / (PREVIEW_KEYS_MAX - 1))]!)
}

/**
 * What a preview of an instrument plays, and for how long: each sampled key
 * once, lowest first, as the keys would strike it, a little apart so one can
 * be told from the next. At most `PREVIEW_SECONDS`, as every preview.
 */
export function instrumentPhrase(instrument: Pick<MadeInstrument, 'zones'>): { phrase: Phrase; durationSec: number } {
  const keys = previewKeys(instrument)
  const count = Math.max(1, keys.length)
  const step = Math.min(1.2, Math.max(0.4, (PREVIEW_SECONDS - PREVIEW_TAIL_SEC) / count))
  return {
    phrase: { notes: keys.map((note, index) => ({ atSec: index * step, durSec: step * 0.9, note, gain: INSTRUMENT_KEY_GAIN })) },
    durationSec: Math.min(PREVIEW_SECONDS, (count - 1) * step + PREVIEW_TAIL_SEC),
  }
}

/**
 * Tells an instrument from itself as it was before an edit, for the preview
 * cache: one whose sounds were cut or faded must not play as it did.
 */
export function instrumentStamp(instrument: Pick<MadeInstrument, 'id' | 'take' | 'sounds' | 'zones' | 'attackSec' | 'releaseSec'>): string {
  const text = JSON.stringify([instrument.take, instrument.sounds, instrument.zones, instrument.attackSec ?? null, instrument.releaseSec ?? null])
  let hash = 5381
  for (let index = 0; index < text.length; index += 1) hash = ((hash << 5) + hash + text.charCodeAt(index)) | 0
  return `${instrument.id}:${(hash >>> 0).toString(36)}`
}

/**
 * A few seconds of an instrument playing its sampled keys: what Play on its
 * row sounds. `take` is the recording that holds its sounds. One too large
 * for the Zone Sampler's memory is heard thinned, as it would load. Throws
 * what to tell the person when nothing of it can be played.
 */
export function renderInstrumentPreview(instrument: MadeInstrument, take: PlanarAudio, context: FactoryRenderContext): Promise<PlanarAudio> {
  const { plan, load } = prepareZoneLoad(instrumentMap(instrument), instrumentSamples(instrument, take), ZONE_CAPACITY, { overBudget: 'thin' })
  if (!load) throw new Error(`“${instrument.name}” cannot be heard: ${plan.ok ? 'none of its sounds could be read' : plan.reason}.`)
  if (plan.ok && plan.zones.length === 0) throw new Error(`“${instrument.name}” cannot be heard: its sounds are not whole in its recording.`)
  const { phrase, durationSec } = instrumentPhrase(instrument)
  return renderPatch(instrumentPatch(instrument), {
    ...context,
    describe: describeFactoryDevice,
    phrase,
    durationSec,
    zones: load,
    fadeOutSec: 0.25,
    normalizePeakDb: FACTORY_PEAK_DB,
  })
}
