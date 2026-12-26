// What has been made in the app and kept: sounds, instrument presets,
// effect chains and the person's own presets of single effects, as recipes in
// the browser's storage beside the arrangement. The agent's tools write here
// and the browser pane lists what is here, so what the agent makes is a row
// the person can play, paint with, load and delete like any other.

import { isPatch, type Patch, type StorageLike } from '@kieranklaassen/live-mix'

import { currentDeviceId, withCurrentPatchIds } from '@/audio/device-ids'
import { stampedPatch, withCurrentPatchSettings, withCurrentPresetSettings } from '@/audio/device-versions'
import type { ChainPatch, PresetPatch } from '@/audio/factory'
import { areFingers } from '@/audio/finger-notes'
import { instrumentName, isMadeInstrument, withEditedSounds, type MadeInstrument, type SoundEdit } from '@/audio/made-instruments'
import {
  MADE_SAMPLE_ID_BASE,
  isMadeSampleId,
  madeSoundUrl,
  type MadeSound,
} from '@/audio/made-sounds'

import type { FactorySampleItem } from './sample-browser'
import { freeLookName, madeVisualLook, sameLookName, type MadeVisualLook } from './visual-looks'

export const MADE_LIBRARY_KEY = 'ambient-live.made'
export const MADE_LIBRARY_VERSION = 1
/**
 * Where the made instruments are kept: a key of their own, beside the rest of
 * what was made. A tab of a build from before there were instruments writes
 * the whole of `MADE_LIBRARY_KEY` as it knows it, and would write them away.
 */
export const MADE_INSTRUMENTS_KEY = 'ambient-live.instruments'
export const MADE_INSTRUMENTS_VERSION = 1
/** Where the saved looks of visual styles are kept: a key of their own, for the same reason. */
export const MADE_LOOKS_KEY = 'ambient-live.visual-looks'
export const MADE_LOOKS_VERSION = 1

/** A made instrument preset: an instrument with its effects. */
export type MadePreset = PresetPatch
/** A made effect chain: effects only. */
export type MadeChain = ChainPatch

/**
 * A preset of one effect that the person saved: every knob where it stood,
 * under a name of their own. It is the library's `Preset`, so the effect's
 * panel applies it as it applies its own, by value: a piece never names it,
 * and opens the same where this list is not.
 */
export interface MadeEffectPreset {
  name: string
  /** The effect it is a preset of, by registry id. */
  deviceId: string
  /** The version of the effect the values were read from. */
  deviceVersion: number
  params: Readonly<Record<string, number>>
}

/** What the page draws from; a new object on every change. */
export interface MadeLibrarySnapshot {
  sounds: readonly MadeSound[]
  presets: readonly MadePreset[]
  chains: readonly MadeChain[]
  /** Saved presets of single effects, in the order they were saved. */
  effects: readonly MadeEffectPreset[]
  /** Made instruments (`audio/made-instruments.ts`), in the order they were made. */
  instruments: readonly MadeInstrument[]
  /** Saved looks of visual styles (`visual-looks.ts`), in the order they were saved. */
  looks: readonly MadeVisualLook[]
}

const EMPTY: MadeLibrarySnapshot = { sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] }

/** The longest name a saved effect preset takes: a list shows it whole, a plate's preset cell cuts it short. */
export const EFFECT_PRESET_NAME_MAX = 32

const SOUND_KINDS = new Set(['texture', 'pad', 'drone', 'oneshot', 'melodic', 'beat'])

function isNumber(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

function isNote(value: unknown): boolean {
  if (typeof value !== 'object' || value === null) return false
  const note = value as Record<string, unknown>
  return (
    isNumber(note.atSec) &&
    isNumber(note.durSec) &&
    isNumber(note.note) &&
    (note.gain === undefined || isNumber(note.gain)) &&
    (note.fingers === undefined || areFingers(note.fingers))
  )
}

const MODES = new Set(['major', 'minor', 'dorian', 'phrygian', 'lydian', 'mixolydian'])

/** What a generated sound was made from, when a stored sound says it was. */
function isGeneratedFrom(value: unknown): boolean {
  if (typeof value !== 'object' || value === null) return false
  const from = value as Record<string, unknown>
  const key = from.key as Record<string, unknown> | null | undefined
  return (
    isNumber(from.seed) &&
    typeof from.kind === 'string' &&
    SOUND_KINDS.has(from.kind) &&
    isNumber(from.degree) &&
    typeof from.chord === 'string' &&
    typeof from.pitched === 'boolean' &&
    typeof key === 'object' &&
    key !== null &&
    isNumber(key.root) &&
    typeof key.mode === 'string' &&
    MODES.has(key.mode)
  )
}

/** Structural check for a sound read back from storage. */
export function isMadeSound(value: unknown): value is MadeSound {
  if (typeof value !== 'object' || value === null) return false
  const sound = value as Record<string, unknown>
  return (
    isNumber(sound.sampleId) &&
    isMadeSampleId(sound.sampleId) &&
    typeof sound.name === 'string' &&
    typeof sound.kind === 'string' &&
    SOUND_KINDS.has(sound.kind) &&
    typeof sound.description === 'string' &&
    isPatch(sound.patch) &&
    Array.isArray(sound.notes) &&
    sound.notes.every(isNote) &&
    (sound.source === null || isNumber(sound.source)) &&
    isNumber(sound.durationSec) &&
    isNumber(sound.skipSec) &&
    isNumber(sound.loopCrossfadeSec) &&
    isNumber(sound.fadeOutSec) &&
    isNumber(sound.peakDb) &&
    (sound.generated === undefined || isGeneratedFrom(sound.generated))
  )
}

/** Structural check for a saved effect preset read back from storage. */
export function isMadeEffectPreset(value: unknown): value is MadeEffectPreset {
  if (typeof value !== 'object' || value === null) return false
  const preset = value as Record<string, unknown>
  const params = preset.params
  return (
    typeof preset.name === 'string' &&
    preset.name.trim() !== '' &&
    typeof preset.deviceId === 'string' &&
    preset.deviceId !== '' &&
    isNumber(preset.deviceVersion) &&
    typeof params === 'object' &&
    params !== null &&
    !Array.isArray(params) &&
    Object.values(params).every(isNumber)
  )
}

/**
 * A saved effect preset under its effect's id of today, with its numbers
 * written for the effect as it is today (`audio/device-versions.ts`); the
 * same object when the effect was not renamed and means what it meant.
 */
function currentEffectPreset(preset: MadeEffectPreset): MadeEffectPreset {
  const deviceId = currentDeviceId(preset.deviceId)
  return withCurrentPresetSettings(deviceId === preset.deviceId ? preset : { ...preset, deviceId })
}

/**
 * A made preset or chain as it is read: its devices under their ids of today,
 * and its numbers written for them as they are today, which it says from
 * then on (`audio/device-versions.ts`).
 */
function currentPatch<T extends Patch>(patch: T): T {
  return withCurrentPatchSettings(withCurrentPatchIds(patch))
}

/** A preset's name as it is kept: no space around it, and one space where several were typed. */
export function effectPresetName(name: string): string {
  return name.trim().replace(/\s+/g, ' ')
}

/** Two names of presets of one effect are the same name whatever their case and however their spaces were typed. */
export function sameEffectPresetName(a: string, b: string): boolean {
  return effectPresetName(a).toLowerCase() === effectPresetName(b).toLowerCase()
}

/** The saved effect presets with each name of an effect once: the one saved first stays, as a name finds only that one. */
function onePerName(presets: readonly MadeEffectPreset[]): MadeEffectPreset[] {
  return presets.filter(
    (preset, index) =>
      presets.findIndex(
        (entry) => entry.deviceId === preset.deviceId && sameEffectPresetName(entry.name, preset.name),
      ) === index,
  )
}

/**
 * A sound's recipe with its devices under their ids of today and its numbers
 * written for them as they are today; the same object when no device was
 * renamed and the recipe says it is written for today's.
 */
export function currentMadeSound(sound: MadeSound): MadeSound {
  const patch = currentPatch(sound.patch)
  return patch === sound.patch ? sound : { ...sound, patch }
}

function readList<T>(value: unknown, keep: (entry: unknown) => entry is T): T[] {
  return Array.isArray(value) ? value.filter(keep) : []
}

function readSaved(storage: StorageLike | null): Record<string, unknown> | null {
  try {
    const text = storage?.getItem(MADE_LIBRARY_KEY)
    if (!text) return null
    const saved = JSON.parse(text) as Record<string, unknown>
    return saved?.version === MADE_LIBRARY_VERSION ? saved : null
  } catch {
    // Unreadable or blocked storage: start with nothing made.
    return null
  }
}

/** The made instruments storage holds, each id once; none where there are none or they cannot be read. */
export function readMadeInstruments(storage: StorageLike | null): MadeInstrument[] {
  try {
    const text = storage?.getItem(MADE_INSTRUMENTS_KEY)
    if (!text) return []
    const saved = JSON.parse(text) as Record<string, unknown>
    if (saved?.version !== MADE_INSTRUMENTS_VERSION) return []
    const listed = readList(saved.instruments, isMadeInstrument)
    return listed.filter((instrument, index) => listed.findIndex((entry) => entry.id === instrument.id) === index)
  } catch {
    return []
  }
}

/** The saved looks storage holds, each id once; none where there are none or they cannot be read. */
export function readMadeLooks(storage: StorageLike | null): MadeVisualLook[] {
  try {
    const text = storage?.getItem(MADE_LOOKS_KEY)
    if (!text) return []
    const saved = JSON.parse(text) as Record<string, unknown>
    if (saved?.version !== MADE_LOOKS_VERSION || !Array.isArray(saved.looks)) return []
    const listed = saved.looks.map(madeVisualLook).filter((look): look is MadeVisualLook => look !== null)
    return listed.filter((look, index) => listed.findIndex((entry) => entry.id === look.id) === index)
  } catch {
    return []
  }
}

/** What storage holds, with anything this build cannot read left out. */
export function readMadeLibrary(storage: StorageLike | null): MadeLibrarySnapshot {
  const apart = { instruments: readMadeInstruments(storage), looks: readMadeLooks(storage) }
  try {
    const saved = readSaved(storage)
    if (!saved) return { ...EMPTY, ...apart }
    // What was made while a device went by another id names it by the id of today (`audio/device-ids.ts`),
    // and what was made while its numbers meant something else has them rewritten (`audio/device-versions.ts`).
    // Storage is left as it is until the next thing is kept or deleted here.
    return {
      sounds: readList(saved.sounds, isMadeSound).map(currentMadeSound),
      presets: readList(
        saved.presets,
        (entry): entry is MadePreset => isPatch(entry) && entry.instrument !== undefined,
      ).map(currentPatch),
      chains: readList(
        saved.chains,
        (entry): entry is MadeChain => isPatch(entry) && entry.instrument === undefined,
      ).map(currentPatch),
      // A library kept before effects could be saved has no such list.
      effects: onePerName(readList(saved.effects, isMadeEffectPreset).map(currentEffectPreset)),
      ...apart,
    }
  } catch {
    return { ...EMPTY, ...apart }
  }
}

/** A made sound as the browser's Made tab lists it: kind and length come from its recipe until it is rendered. */
export function madeSampleItem(sound: MadeSound): FactorySampleItem {
  return {
    id: sound.sampleId,
    name: sound.name,
    url: madeSoundUrl(sound.sampleId),
    kind: sound.kind,
    durationSec: sound.durationSec,
    description: sound.description,
  }
}

/** A patch id from a name: `made-warm-tape-pad`, with a number when that is taken. */
export function madePatchId(name: string, taken: ReadonlySet<string>): string {
  const slug =
    name
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .slice(0, 40) || 'patch'
  let id = `made-${slug}`
  for (let n = 2; taken.has(id); n += 1) id = `made-${slug}-${n}`
  return id
}

export class MadeLibrary {
  private value: MadeLibrarySnapshot
  // An id is never given twice, so a stroke that an undo brings back cannot
  // come to name a sound made after the one it was painted with was deleted.
  private nextId: number
  /** Ids taken for sounds that are still being rendered: each is kept under its own when the render ends. */
  private readonly claims = new Set<number>()
  private readonly listeners = new Set<() => void>()
  /** False once a write to storage failed: what is made then lasts for this visit only. */
  saved = true
  /**
   * The effect preset saved last in this visit, for a plate to name where two
   * presets put the knobs in the same place: a copy saved under a new name is
   * the one the effect is on.
   */
  lastEffectSaved: MadeEffectPreset | null = null

  constructor(private readonly storage: StorageLike | null = null) {
    this.value = readMadeLibrary(storage)
    this.nextId = this.nextIdFrom(MADE_SAMPLE_ID_BASE)
  }

  /** One past the highest sample id storage knows of, and never under `floor`. */
  private nextIdFrom(floor: number): number {
    const stored = readSaved(this.storage)?.nextSampleId
    return this.value.sounds.reduce(
      (next, sound) => Math.max(next, sound.sampleId + 1),
      Math.max(floor, isNumber(stored) && isMadeSampleId(stored) ? stored : MADE_SAMPLE_ID_BASE),
    )
  }

  /**
   * Takes up what storage holds now: another tab of the app wrote to it. Left
   * alone once a write of this tab failed, as what was made here since is in
   * no storage to read back.
   */
  reload(): void {
    if (!this.saved) return
    this.value = readMadeLibrary(this.storage)
    this.nextId = this.nextIdFrom(this.nextId)
    if (this.lastEffectSaved && !this.value.effects.some((preset) => samePreset(preset, this.lastEffectSaved!))) {
      this.lastEffectSaved = null
    }
    for (const listener of [...this.listeners]) listener()
  }

  get snapshot(): MadeLibrarySnapshot {
    return this.value
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  sound(sampleId: number): MadeSound | undefined {
    return this.value.sounds.find((sound) => sound.sampleId === sampleId)
  }

  preset(id: string): MadePreset | undefined {
    return this.value.presets.find((preset) => preset.id === id)
  }

  chain(id: string): MadeChain | undefined {
    return this.value.chains.find((chain) => chain.id === id)
  }

  /** The person's presets of one effect, in the order they were saved. */
  effectPresets(deviceId: string): MadeEffectPreset[] {
    return this.value.effects.filter((preset) => preset.deviceId === deviceId)
  }

  effectPreset(deviceId: string, name: string): MadeEffectPreset | undefined {
    return this.value.effects.find(
      (preset) => preset.deviceId === deviceId && sameEffectPresetName(preset.name, name),
    )
  }

  /** The id the next made sound takes: one past the highest ever given here. */
  nextSampleId(): number {
    return this.nextId
  }

  /**
   * The id of a sound that is about to be rendered, taken now: the render
   * takes a while, and a sound started meanwhile must not be given the same
   * one.
   */
  claimSampleId(): number {
    const id = this.nextId
    this.nextId += 1
    this.claims.add(id)
    return id
  }

  /**
   * True while an id is taken for a sound that is still being rendered. A
   * session opened meanwhile may bring a sound another browser saved under
   * the same id: that one is not put there, or the render would replace it.
   */
  isClaimed(sampleId: number): boolean {
    return this.claims.has(sampleId)
  }

  /**
   * Gives back an id taken for a sound that was not kept after all, so it is
   * not used up. Only the last one taken goes back: once a later sound has
   * its id, this one stays out of use. So does one a sound was kept under,
   * though that sound has been deleted since: it is no longer only taken.
   */
  releaseSampleId(sampleId: number): void {
    if (!this.claims.delete(sampleId)) return
    if (this.nextId === sampleId + 1 && !this.sound(sampleId)) this.nextId = sampleId
  }

  /**
   * Adds a sound, or replaces the one with the same sample id. Its recipe is
   * kept as written for the devices of today: what is handed here was made
   * on them, or was carried over as it came in (`currentMadeSound`).
   */
  saveSound(made: MadeSound): void {
    const patch = stampedPatch(made.patch)
    const sound: MadeSound = patch === made.patch ? made : { ...made, patch }
    this.claims.delete(sound.sampleId)
    const others = this.value.sounds.filter((entry) => entry.sampleId !== sound.sampleId)
    const at = this.value.sounds.findIndex((entry) => entry.sampleId === sound.sampleId)
    const sounds = at < 0 ? [...others, sound] : [...others.slice(0, at), sound, ...others.slice(at)]
    this.nextId = Math.max(this.nextId, sound.sampleId + 1)
    this.commit({ ...this.value, sounds })
  }

  removeSound(sampleId: number): boolean {
    if (!this.sound(sampleId)) return false
    this.commit({
      ...this.value,
      sounds: this.value.sounds.filter((sound) => sound.sampleId !== sampleId),
    })
    return true
  }

  /** Adds a preset or a chain, or replaces the one with the same id. It is kept as written for the devices of today. */
  savePatch(made: Patch): void {
    const patch = stampedPatch(made)
    const list = patch.instrument ? 'presets' : 'chains'
    const current: readonly Patch[] = this.value[list]
    const at = current.findIndex((entry) => entry.id === patch.id)
    const next = at < 0 ? [...current, patch] : current.map((entry, index) => (index === at ? patch : entry))
    this.commit({ ...this.value, [list]: next })
  }

  removePatch(id: string): boolean {
    if (!this.preset(id) && !this.chain(id)) return false
    this.commit({
      ...this.value,
      presets: this.value.presets.filter((preset) => preset.id !== id),
      chains: this.value.chains.filter((chain) => chain.id !== id),
    })
    return true
  }

  /**
   * Keeps a preset of an effect, in the place of the one that effect has under
   * the same name. Whether the name is free of the effect's own presets is the
   * caller's to check (`effectPresetNameFault`): this list knows no effect.
   */
  saveEffectPreset(preset: MadeEffectPreset): void {
    const kept: MadeEffectPreset = { ...preset, name: effectPresetName(preset.name), params: { ...preset.params } }
    const at = this.value.effects.findIndex(
      (entry) => entry.deviceId === kept.deviceId && sameEffectPresetName(entry.name, kept.name),
    )
    const effects =
      at < 0 ? [...this.value.effects, kept] : this.value.effects.map((entry, index) => (index === at ? kept : entry))
    this.lastEffectSaved = kept
    this.commit({ ...this.value, effects })
  }

  removeEffectPreset(deviceId: string, name: string): boolean {
    const gone = this.effectPreset(deviceId, name)
    if (!gone) return false
    // Not the same object once another tab's write was read back under that name.
    if (this.lastEffectSaved && samePreset(this.lastEffectSaved, gone)) this.lastEffectSaved = null
    this.commit({ ...this.value, effects: this.value.effects.filter((preset) => preset !== gone) })
    return true
  }

  instrument(id: string): MadeInstrument | undefined {
    return this.value.instruments.find((instrument) => instrument.id === id)
  }

  /** A name no instrument here has: the name itself, or with the first count after it that is free ("Felt 2"). */
  freeInstrumentName(name: string): string {
    const wanted = instrumentName(name) || 'Instrument'
    const taken = new Set(this.value.instruments.map((instrument) => instrument.name.toLowerCase()))
    if (!taken.has(wanted.toLowerCase())) return wanted
    for (let count = 2; ; count += 1) {
      const counted = `${wanted} ${count}`
      if (!taken.has(counted.toLowerCase())) return counted
    }
  }

  /** Adds an instrument, or replaces the one with the same id. */
  saveInstrument(instrument: MadeInstrument): void {
    const at = this.value.instruments.findIndex((entry) => entry.id === instrument.id)
    const instruments =
      at < 0 ? [...this.value.instruments, instrument] : this.value.instruments.map((entry, index) => (index === at ? instrument : entry))
    this.commit({ ...this.value, instruments }, 'instruments')
  }

  /** Gives an instrument another name; false where there is no such instrument or the name is empty. */
  renameInstrument(id: string, name: string): boolean {
    const kept = this.instrument(id)
    const next = instrumentName(name)
    if (!kept || next === '') return false
    if (next !== kept.name) this.saveInstrument({ ...kept, name: next })
    return true
  }

  /**
   * Changes how one sound of an instrument plays (`SoundEdit`), or every
   * sound of it when `sound` is null; a null `change` puts a sound back as it
   * was made. The instrument is the same one, by its id, so every piece that
   * plays it plays it as edited. Answers the instrument as it now is, or
   * undefined where there is no such instrument or no such sound.
   */
  editInstrumentSounds(id: string, sound: string | null, change: SoundEdit | null, now = Date.now()): MadeInstrument | undefined {
    const kept = this.instrument(id)
    if (!kept || (sound !== null && !kept.sounds.some((one) => one.name === sound))) return undefined
    const next = withEditedSounds(kept, sound, change, now)
    if (next !== kept) this.saveInstrument(next)
    return next
  }

  removeInstrument(id: string): boolean {
    if (!this.instrument(id)) return false
    this.commit({ ...this.value, instruments: this.value.instruments.filter((instrument) => instrument.id !== id) }, 'instruments')
    return true
  }

  look(id: string): MadeVisualLook | undefined {
    return this.value.looks.find((look) => look.id === id)
  }

  /** The saved look of a style that goes by this name. */
  lookNamed(kind: string, name: string): MadeVisualLook | undefined {
    return this.value.looks.find((look) => look.kind === kind && sameLookName(look.name, name))
  }

  /** Keeps a look of a style under a name, in the place of the one the style has under it. An empty name becomes a free one. */
  saveLook(kind: string, name: string, look: MadeVisualLook['look']): MadeVisualLook {
    const called = freeLookName([], kind, name)
    const before = this.lookNamed(kind, called)
    const kept: MadeVisualLook = {
      id: before?.id ?? this.newLookId(),
      kind,
      name: before?.name ?? called,
      look: { ...look, called: before?.name ?? called },
    }
    const looks = before ? this.value.looks.map((entry) => (entry === before ? kept : entry)) : [...this.value.looks, kept]
    this.commit({ ...this.value, looks }, 'looks')
    return kept
  }

  private newLookId(): string {
    // A page over plain http on a local network has no randomUUID.
    if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return `look-${crypto.randomUUID()}`
    return `look-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`
  }

  removeLook(id: string): boolean {
    if (!this.look(id)) return false
    this.commit({ ...this.value, looks: this.value.looks.filter((look) => look.id !== id) }, 'looks')
    return true
  }

  private commit(next: MadeLibrarySnapshot, apart: 'instruments' | 'looks' | null = null): void {
    this.value = next
    try {
      // What has a key of its own is written there, and only when it changed: the rest is not written again for it.
      if (apart === 'instruments') {
        this.storage?.setItem(
          MADE_INSTRUMENTS_KEY,
          JSON.stringify({ version: MADE_INSTRUMENTS_VERSION, instruments: next.instruments }),
        )
      } else if (apart === 'looks') {
        this.storage?.setItem(MADE_LOOKS_KEY, JSON.stringify({ version: MADE_LOOKS_VERSION, looks: next.looks }))
      } else {
        const { instruments: _instruments, looks: _looks, ...rest } = next
        this.storage?.setItem(
          MADE_LIBRARY_KEY,
          JSON.stringify({ version: MADE_LIBRARY_VERSION, nextSampleId: this.nextId, ...rest }),
        )
      }
      this.saved = true
    } catch {
      // Storage full or blocked: what was made holds for this visit only.
      this.saved = false
    }
    for (const listener of [...this.listeners]) listener()
  }
}

function samePreset(a: MadeEffectPreset, b: MadeEffectPreset): boolean {
  return a.deviceId === b.deviceId && sameEffectPresetName(a.name, b.name)
}

const OWN_KEYS: ReadonlySet<string> = new Set([MADE_LIBRARY_KEY, MADE_INSTRUMENTS_KEY, MADE_LOOKS_KEY])

/** What tells of a write to storage from another tab: the window. */
interface StorageEvents {
  addEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
  removeEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
}

/**
 * Keeps a library in step with the other tabs of the app: each writes the
 * whole of what it knows, so a tab that did not hear of another's save would
 * write over it with its next one. A storage event comes only from another
 * tab, with the key that was written, or none when everything was cleared.
 * Returns what stops it.
 */
export function followOtherTabs(made: MadeLibrary, events: StorageEvents): () => void {
  const heard = (event: { key: string | null }) => {
    if (event.key === null || OWN_KEYS.has(event.key)) made.reload()
  }
  events.addEventListener('storage', heard)
  return () => events.removeEventListener('storage', heard)
}
