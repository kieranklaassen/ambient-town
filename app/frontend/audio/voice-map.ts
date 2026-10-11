// The voice as a controller. How loud it is and which vowel it shapes are two
// sources a knob can be given to, the way a knob of a MIDI controller is: the
// library's control surface holds which knob each moves and over what part
// of its travel, and what Sing hears is fed to it as the positions of two
// faders.
//
// A source is an OSC address to the surface (`/voice/vowel`), which is the
// kind of source it has for a position that comes from somewhere else; no
// OSC is sent or listened for.
//
// No React, no Web Audio, no window: the table is the surface's, and the
// surface is handed in.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import {
  absoluteEvent,
  controlTargetKey,
  isActionTarget,
  isBooleanTarget,
  type ControlEvent,
  type ControlSource,
  type ControlSurface,
  type ControlTarget,
  type Mapping,
  type MappingInit,
  type MappingRange,
  type MappingTable,
} from '@kieranklaassen/live-mix'

import { liveControlFor, liveControlOutput } from './live-controls'

export type VoiceSource = 'vowel' | 'loudness'

export const VOICE_SOURCES: readonly VoiceSource[] = ['vowel', 'loudness']

/** What each source is called where a mapping is named. */
export const VOICE_SOURCE_LABELS: Readonly<Record<VoiceSource, string>> = { vowel: 'Vowel', loudness: 'Loudness' }

/** Where the knobs the voice moves are kept: in the browser, as the keys' and the controllers' maps are. */
export const VOICE_MAP_STORAGE_KEY = 'ambient-live:voice-map'

const ADDRESS: Readonly<Record<VoiceSource, string>> = { vowel: '/voice/vowel', loudness: '/voice/loudness' }

/** A source as the surface names it. */
export function voiceControlSource(source: VoiceSource): ControlSource {
  return { kind: 'osc', address: ADDRESS[source], arg: 0 }
}

/** The source of the voice a mapping is fed by, or null when it is fed by something else. */
export function voiceSourceOf(source: ControlSource): VoiceSource | null {
  if (source.kind !== 'osc' || source.arg !== 0) return null
  return VOICE_SOURCES.find((one) => ADDRESS[one] === source.address) ?? null
}

/** A source at a position, as an event for the surface. */
export function voiceEvent(source: VoiceSource, value: number): ControlEvent {
  return absoluteEvent(voiceControlSource(source), Math.max(0, Math.min(1, value)))
}

/**
 * What the voice can move: anything that has a position. A button has none,
 * and a switch (mute, solo, the microphone's monitor) has two, which a voice
 * would flip every time it crossed the middle: neither is for the voice.
 */
export function voiceCanMove(target: ControlTarget): boolean {
  return !isActionTarget(target) && !isBooleanTarget(target)
}

/** The part of a knob's travel the voice moves it over, as shares of that travel: `to` below `from` turns it over. */
export interface VoiceRange {
  from: number
  to: number
}

export const WHOLE_RANGE: VoiceRange = { from: 0, to: 1 }

const unit = (value: number) => (Number.isFinite(value) ? Math.max(0, Math.min(1, value)) : 0)

/** The knob's own travel in the surface's terms: a workstation knob may stop short of its target's ends, or run against it. */
function travel(target: ControlTarget): MappingRange {
  const spec = liveControlFor(target)
  return spec ? liveControlOutput(spec) : { min: 0, max: 1 }
}

/** A range of a knob's travel as the span a mapping covers. */
export function voiceOutput(target: ControlTarget, range: VoiceRange): MappingRange {
  const { min, max } = travel(target)
  return { min: min + (max - min) * unit(range.from), max: min + (max - min) * unit(range.to) }
}

/** The range of its knob's travel a mapping covers. */
export function voiceRange(mapping: Pick<Mapping, 'target' | 'output'>): VoiceRange {
  const { min, max } = travel(mapping.target)
  if (max === min) return WHOLE_RANGE
  const share = (value: number) => Math.round(unit((value - min) / (max - min)) * 1000) / 1000
  return { from: share(mapping.output.min), to: share(mapping.output.max) }
}

/** A position on the surface (0 to 1 of the target) as a share of the knob's travel. */
export function voiceShare(target: ControlTarget, position: number): number {
  const { min, max } = travel(target)
  return max === min ? 0 : unit((position - min) / (max - min))
}

/**
 * The range a knob is given when it is picked with none said: from where it
 * stands to the top of its travel, so the knob is set to how the closed
 * vowel (or the soft voice) should sound and the voice opens it from there.
 * A knob that stands at its top already is moved over all of its travel.
 */
export function rangeFrom(standing: number | null): VoiceRange {
  if (standing === null || !Number.isFinite(standing) || standing > 0.9) return WHOLE_RANGE
  return { from: Math.round(unit(standing) * 100) / 100, to: 1 }
}

/** A mapping of a source of the voice onto a knob. */
export function voiceMapping(source: VoiceSource, target: ControlTarget, range: VoiceRange = WHOLE_RANGE): MappingInit {
  return {
    source: voiceControlSource(source),
    target,
    mode: 'set',
    input: { min: 0, max: 1 },
    output: voiceOutput(target, range),
    curve: 'linear',
    pickup: false,
  }
}

/** One knob the voice moves, as it is listed. */
export interface VoiceMove {
  source: VoiceSource
  target: ControlTarget
  /** `controlTargetKey(target)`. */
  key: string
  range: VoiceRange
}

/** The knobs a table gives to the voice, in the order they were given. */
export function voiceMoves(table: MappingTable): VoiceMove[] {
  const moves: VoiceMove[] = []
  for (const mapping of table) {
    const source = voiceSourceOf(mapping.source)
    if (source) moves.push({ source, target: mapping.target, key: controlTargetKey(mapping.target), range: voiceRange(mapping) })
  }
  return moves
}

/**
 * The moves, each said to be `gone` when its knob is not there to be moved.
 * A mapping outlives its knob (an effect that was removed, a sound that is
 * gone): it waits in the table, as a controller's does, and moves again when
 * an undo brings the knob back, or when something added later is given the
 * same id. So it stays listed, as gone, where it can be seen and taken off.
 * Asked of a surface whose engine runs; before that nothing can be read, and
 * no move is said to be gone.
 */
export function markGone<Move extends Pick<VoiceMove, 'target'>>(
  moves: readonly Move[],
  surface: Pick<ControlSurface, 'read'>,
): (Move & { gone?: true })[] {
  return moves.map((move) => {
    const { target } = move
    const there = (target.kind !== 'device' && target.kind !== 'strip') || surface.read(target) !== null
    return there ? move : { ...move, gone: true as const }
  })
}

/**
 * What a table of the voice's map is made to be: every mapping a plain "the
 * position sets the knob", fed by one of the two sources, onto something
 * that has a position. The span stays as it was given: it is the range.
 * Returns the same table when nothing changed.
 */
export function withVoiceSemantics(table: MappingTable): MappingTable {
  let changed = false
  const next: Mapping[] = []
  for (const mapping of table) {
    if (voiceSourceOf(mapping.source) === null || !voiceCanMove(mapping.target)) {
      changed = true
      continue
    }
    if (mapping.mode === 'set' && !mapping.pickup && mapping.input.min === 0 && mapping.input.max === 1) {
      next.push(mapping)
      continue
    }
    changed = true
    next.push({ ...mapping, mode: 'set', pickup: false, input: { min: 0, max: 1 } })
  }
  return changed ? next : table
}

/**
 * Gives a source a knob on the voice's surface. With no range said, from
 * where the knob stands to the top of its travel. A knob has one source: the
 * one it had lets go of it. False for something the voice cannot move.
 */
export function giveVoiceKnob(surface: ControlSurface, source: VoiceSource, target: ControlTarget, range?: VoiceRange): boolean {
  if (!voiceCanMove(target)) return false
  const standing = surface.read(target)
  surface.map(voiceMapping(source, target, range ?? rangeFrom(standing === null ? null : voiceShare(target, standing))))
  return true
}

/** Sets the part of its travel a knob the voice moves is moved over. False when the voice does not move it. */
export function setVoiceKnobRange(surface: ControlSurface, target: ControlTarget, range: VoiceRange): boolean {
  if (!surface.mappingFor(target)) return false
  surface.update(target, { output: voiceOutput(target, range) })
  return true
}

/** Takes every knob off a source, or off both. */
export function clearVoiceKnobs(surface: ControlSurface, source?: VoiceSource): void {
  if (!source) {
    surface.clear()
    return
  }
  for (const move of voiceMoves(surface.table)) if (move.source === source) surface.unmap(move.target)
}

/** How far a source has to move before the knob is told again: a step of a 7-bit controller. */
export const VOICE_STEP = 1 / 127
/** How often a source says where it is, at most, in seconds. */
export const VOICE_EVERY_SEC = 0.025

/**
 * Says where each source stands, as often as a knob needs to hear it and no
 * more: a voice is read 86 times a second and every write is an edit of the
 * arrangement. A source that comes to rest at an end says so at once, so a
 * knob is never left a step short of where the voice went.
 *
 * A position that came too soon after the last is kept, not dropped: the
 * voice may stop right there (a vowel holds when the note ends), and the
 * knob would be left where the voice was a moment before. `flush` says what
 * was kept once its time has come; whoever feeds the sender calls it a
 * moment after a push that left something waiting (`waits`).
 */
export class VoiceSender {
  private readonly last = new Map<VoiceSource, { value: number; atSec: number }>()
  private readonly waiting = new Map<VoiceSource, number>()

  constructor(
    private readonly send: (source: VoiceSource, value: number) => void,
    private readonly nowSec: () => number,
  ) {}

  /** Whether a position was kept back for coming too soon, and is still to be said. */
  get waits(): boolean {
    return this.waiting.size > 0
  }

  push(source: VoiceSource, value: number): void {
    const next = unit(value)
    const last = this.last.get(source)
    const now = this.nowSec()
    if (last) {
      const end = next === 0 || next === 1
      // Back where the knob already stands, to within a step: nothing waits any more.
      if (next === last.value || (!end && Math.abs(next - last.value) < VOICE_STEP)) {
        this.waiting.delete(source)
        return
      }
      if (!end && now - last.atSec < VOICE_EVERY_SEC) {
        this.waiting.set(source, next)
        return
      }
    }
    this.say(source, next, now)
  }

  /** Says each position that was kept back, where a moment has passed since its source last spoke. */
  flush(): void {
    const now = this.nowSec()
    for (const [source, value] of [...this.waiting]) {
      const last = this.last.get(source)
      if (last && now - last.atSec < VOICE_EVERY_SEC) continue
      this.say(source, value, now)
    }
  }

  private say(source: VoiceSource, value: number, now: number): void {
    this.waiting.delete(source)
    this.last.set(source, { value, atSec: now })
    this.send(source, value)
  }

  /** What was said is forgotten: the next position of each source is said whatever it is. */
  reset(): void {
    this.last.clear()
    this.waiting.clear()
  }
}
