// What on the page a key or a controller can be given, and what each such
// thing is to the control surface. Map mode asks this of whatever is under
// the pointer, so a control becomes mappable by what it is on the page (its
// test id, the kit's own marks) and not by code written into it.
//
// A control is one of three things to the surface:
//
//   a value      a knob or a fader the engine or the arrangement holds: a
//                strip's level and pan, an effect's or the instrument's
//                parameter, the reverb, the master. A controller's knob
//                sets it; a pad or a key goes between its two ends.
//   a switch     a strip's mute and solo: a press flips it.
//   an action    anything else that is pressed: a marker to jump to, a
//                button of the page. A press does what a click does.
//
// A button is named by its test id (`ui:<id>`), and the press is a click on
// it: it does nothing while the button is not on the page, as a click could
// not either. What has to work from anywhere (the markers) is an action the
// page registers under a name of its own (`data-map-target`).
//
// A button that works while it is held down (Freeze) is such an action too,
// and a held one: it is down while its key, pad or pedal is, and let go when
// that comes up (`map-holds.ts`).
//
// Reads the DOM; no React.

import {
  controlTargetKey,
  describeSource,
  describeTarget,
  keyCodeLabel,
  type ControlSource,
  type ControlTarget,
} from '@kieranklaassen/live-mix'

import { brushTrackName } from '@/audio/arrangement-score'
import { liveControl, placedDeviceId, type LiveControlId } from '@/audio/live-controls'
import type { LiveEngine } from '@/audio/live-engine'
import { VOICE_SOURCE_LABELS, voiceSourceOf } from '@/audio/voice-map'

import { MARKER_JUMPS } from './markers'
import { PERFORM_DIALS } from './perform'

export type MapKind = 'key' | 'midi'

export interface MapTarget {
  target: ControlTarget
  /** What the control is called in the list of mappings. */
  label: string
}

export interface MapSpot extends MapTarget {
  element: HTMLElement
  /** `controlTargetKey(target)`: one spot per target. */
  key: string
}

/** Nothing inside an element with this attribute is mappable: map mode's own controls. */
export const MAP_SKIP = 'data-map-skip'
/** Names the action a press of this element is: `data-map-target="marker.set"`. */
export const MAP_TARGET = 'data-map-target'
/** Names the macro this element turns: `data-map-macro="perform.energy"`. A controller's knob sets it. */
export const MAP_MACRO = 'data-map-macro'
/** The prefix of an action that is a click on the button with that test id. */
export const UI_ACTION = 'ui:'

/** The workstation's fixed knobs, by the test id each is drawn with. */
const CONTROL_TEST_IDS: Readonly<Record<string, LiveControlId>> = {
  'master-gain': 'master.gain',
}

/**
 * A part of a strip of the mixer: `mixer-strip-<sample id | keys | mic | master>-<part>`.
 * A sample's id may be below zero: a file of a local folder counts down from minus one.
 */
const STRIP_PART = /^mixer-strip-(-?\d+|keys|mic|master)-(fader|pan|mute|solo)$/

const STRIP_CONTROLS = { fader: 'level', pan: 'pan', mute: 'mute', solo: 'solo' } as const

/** What is pressed: these do something on a click, whatever they are drawn as. */
const PRESSED = 'button, [role="button"], [role="switch"], [role="tab"], input[type="checkbox"]'

/** Everything that may be a spot; `mapTargetFor` says which of them are. */
const CANDIDATES = `[${MAP_TARGET}], [${MAP_MACRO}], [data-lm-param], [data-testid]`

function testIdOf(element: Element): string | null {
  return element.getAttribute('data-testid')
}

/** The words written in an element, apart where they are written apart: `All 34`, not `All34`. */
function wordsIn(element: Element): string {
  const words: string[] = []
  const collect = (node: Node) => {
    for (const child of node.childNodes) {
      if (child.nodeType === 3) {
        const word = child.textContent?.replace(/\s+/g, ' ').trim()
        if (word) words.push(word)
      } else if (child.nodeType === 1 && (child as Element).getAttribute('aria-hidden') !== 'true') {
        collect(child)
      }
    }
  }
  collect(element)
  return words.join(' ')
}

/** A short name for what an element is, as the page itself says it. */
function spokenName(element: Element): string {
  const label = element.getAttribute('aria-label')
  if (label) return label
  const text = wordsIn(element)
  if (text !== '' && text.length <= 32) return text
  // A title opens with what the control is, then says more: the first clause is its name.
  const title = element.getAttribute('title')?.split(/[.:(]/)[0].trim()
  return title || text.slice(0, 32) || testIdOf(element) || 'Control'
}

function stripTarget(id: string, part: keyof typeof STRIP_CONTROLS): ControlTarget | null {
  const control = STRIP_CONTROLS[part]
  // The master has a level and nothing else to map.
  if (id === 'master') return part === 'fader' ? { kind: 'master', control: 'level' } : null
  const track = id === 'keys' ? 'synth' : id === 'mic' ? 'input' : brushTrackName(Number(id))
  return { kind: 'strip', track, control }
}

/**
 * The parameter a kit knob turns, as the surface names it: by the device's
 * id in the arrangement, so the mapping follows the device when the chain is
 * reordered and comes back with a saved session. A device the arrangement
 * does not hold is named by its place on its strip.
 */
function paramTarget(knob: Element, live: LiveEngine | null): MapTarget | null {
  const param = knob.getAttribute('data-lm-param')
  if (!param || !live) return null
  const frame = knob.closest('[data-lm-device]')
  const title = frame?.getAttribute('aria-label') ?? 'Device'
  const label = `${title} ${spokenName(knob.querySelector('[role="slider"]') ?? knob)}`
  const slot = knob.closest('[data-lm-insert]')
  const chain = knob.closest('[data-lm-strip]')
  if (slot && chain) {
    const strip = chain.getAttribute('data-lm-strip') ?? ''
    const index = Number(slot.getAttribute('data-lm-insert'))
    // The master's chain is drawn from its effects alone, and counts its places among them.
    const device = live.engine.master.name === strip ? live.masterEffects.inserts[index] : stripDevice(live, strip, index)
    if (!device) return null
    const id = live.renderer.deviceIdFor(device) ?? placedDeviceId(strip, index)
    return { target: { kind: 'device', device: id, param }, label }
  }
  // The instrument's own panel: the device the keys play.
  if (knob.closest('[data-testid="instrument-panel"]')) {
    const id = live.renderer.deviceIdFor(live.synth.device)
    return id ? { target: { kind: 'device', device: id, param }, label } : null
  }
  return null
}

function stripDevice(live: LiveEngine, strip: string, index: number) {
  const hosts = [
    live.synth,
    live.input,
    ...live.brushTracks().map((brush) => brush.track),
    // A merged channel's effects are on the bus its sounds share.
    ...live.channelBuses().map(({ bus }) => bus),
  ]
  return hosts.find((host) => host.strip.name === strip)?.strip.inserts[index]
}

/** What an element is to the surface, or null when it is not something to map. */
export function mapTargetFor(element: Element, live: LiveEngine | null): MapTarget | null {
  if (element.closest(`[${MAP_SKIP}]`)) return null

  const named = element.getAttribute(MAP_TARGET)
  if (named) {
    // A cell that is held reads what it is doing ("Holding"): its row in the list keeps its name.
    const fixed = recordMapTargets().find((item) => item.target.kind === 'action' && item.target.id === named)
    return fixed ?? { target: { kind: 'action', id: named }, label: spokenName(element) }
  }

  const macro = element.getAttribute(MAP_MACRO)
  if (macro) {
    return {
      target: { kind: 'macro', macro },
      label: element.getAttribute('aria-label') ?? spokenName(element.querySelector('[role="slider"]') ?? element),
    }
  }

  if (element.hasAttribute('data-lm-param')) return paramTarget(element, live)

  const testId = testIdOf(element)
  if (!testId) return null

  const control = CONTROL_TEST_IDS[testId]
  if (control) {
    const spec = liveControl(control)
    return { target: spec.target, label: `${spec.group} ${spec.label}` }
  }

  const part = STRIP_PART.exec(testId)
  if (part) {
    const target = stripTarget(part[1], part[2] as keyof typeof STRIP_CONTROLS)
    if (!target) return null
    const strip = element.closest('.al-strip')?.getAttribute('aria-label')?.replace(/ strip$/, '') ?? 'Strip'
    return { target, label: `${strip} ${part[2] === 'fader' ? 'level' : part[2]}` }
  }

  if (element.matches(PRESSED)) {
    return { target: { kind: 'action', id: `${UI_ACTION}${testId}` }, label: spokenName(element) }
  }
  return null
}

/** The spot an event landed in: the nearest thing around its target that can be mapped. */
export function mapSpotAt(target: EventTarget | null, live: LiveEngine | null): MapSpot | null {
  if (typeof Element === 'undefined' || !(target instanceof Element)) return null
  for (
    let element: Element | null = target.closest(CANDIDATES);
    element !== null;
    element = element.parentElement?.closest(CANDIDATES) ?? null
  ) {
    const found = mapTargetFor(element, live)
    if (found && element instanceof HTMLElement) {
      return { ...found, element, key: controlTargetKey(found.target) }
    }
  }
  return null
}

/** Every mappable thing under `root`, the first element found for each target. */
export function findMapSpots(root: ParentNode, live: LiveEngine | null): MapSpot[] {
  const spots = new Map<string, MapSpot>()
  for (const element of root.querySelectorAll<HTMLElement>(CANDIDATES)) {
    const found = mapTargetFor(element, live)
    if (!found) continue
    const key = controlTargetKey(found.target)
    if (!spots.has(key)) spots.set(key, { ...found, element, key })
  }
  return [...spots.values()]
}

/**
 * Where a button stands now that a key or a pad kept in the browser names as it was called before. The folded
 * bar was opened by a button of its own, `bar-open`; the fold at the end of the bar's tabs does it now. It folds an
 * open bar too, which the old button never did, so it is found while the bar is folded alone.
 */
const STANDS_NOW: Readonly<Record<string, string>> = {
  'bar-open': '[data-testid="bar-fold"][aria-expanded="false"]',
}

/** What a `ui:` action does: a click on the button with that test id, while it is there to be clicked. */
export function uiAction(id: string, root: ParentNode = document): (() => void) | undefined {
  if (!id.startsWith(UI_ACTION)) return undefined
  const testId = id.slice(UI_ACTION.length)
  const element = STANDS_NOW[testId]
    ? root.querySelector<HTMLElement>(STANDS_NOW[testId])
    : [...root.querySelectorAll<HTMLElement>('[data-testid]')].find((candidate) => candidate.dataset.testid === testId)
  if (!element || (element as HTMLButtonElement).disabled) return undefined
  // One of two choices that is the picked one already: the press goes to the other, so a pad flips between them.
  const other = element.getAttribute('aria-pressed') === 'true' ? otherOfTwo(element) : null
  return () => (other ?? element).click()
}

/** The other option where `option` is one of exactly two in a choice, and can be pressed. */
function otherOfTwo(option: HTMLElement): HTMLElement | null {
  const options = [...(option.closest('.lm-choice')?.querySelectorAll<HTMLButtonElement>('.lm-choice__option') ?? [])]
  if (options.length !== 2) return null
  const other = options.find((one) => one !== option)
  return other && !other.disabled ? other : null
}

/** The way of recording a `ui:` action names, whose row is in the list behind the way that shows. */
export function uiRecordMode(id: string): string | null {
  return /^ui:record-mode-([a-z]+)$/.exec(id)?.[1] ?? null
}

/**
 * The window a `ui:` action of a sound's row names. Clean and Pull instrument were cells on a row of the
 * browser's samples and are rows of the sound's menu now, which is on the page only while it is open: a key
 * or pad given to one of the cells opens that window for the sound in hand.
 */
export function uiSoundWindow(id: string): 'clean' | 'pull' | null {
  return id === `${UI_ACTION}sample-clean` ? 'clean' : id === `${UI_ACTION}sample-pull` ? 'pull' : null
}

/** The place and the chord a `ui:` action of the row of swaps names: the row shows for one place at a time. */
export function uiChordSwap(id: string): { slot: number; degree: number } | null {
  const match = /^ui:chord-cell-(\d+)-(\d+)$/.exec(id)
  return match ? { slot: Number(match[1]), degree: Number(match[2]) } : null
}

// Marker actions ---------------------------------------------------------------

export const MARKER_SET_ACTION = 'marker.set'
export const MARKER_PREVIOUS_ACTION = 'marker.previous'
export const MARKER_NEXT_ACTION = 'marker.next'

/** The action that sends the playhead to marker `number`, counted from the left from 1. */
export function markerJumpAction(number: number): string {
  return `marker.jump.${number}`
}

/** The marker a jump action names, or null when the id is not one. */
export function markerJumpNumber(id: string): number | null {
  const match = /^marker\.jump\.(\d+)$/.exec(id)
  if (!match) return null
  const number = Number(match[1])
  return number >= 1 && number <= MARKER_JUMPS ? number : null
}

/** The targets the list of mappings always offers, on the page or not: the markers. */
export function markerMapTargets(count = 9): MapTarget[] {
  const action = (id: string, label: string): MapTarget => ({ target: { kind: 'action', id }, label })
  return [
    ...Array.from({ length: count }, (_, index) =>
      action(markerJumpAction(index + 1), `Marker ${index + 1}`),
    ),
    action(MARKER_SET_ACTION, 'Set marker'),
    action(MARKER_PREVIOUS_ACTION, 'Previous marker'),
    action(MARKER_NEXT_ACTION, 'Next marker'),
  ]
}

// Record actions ---------------------------------------------------------------

/**
 * The Freeze cell of the Record panel, which works while it is held down: a
 * key, a pad or a pedal given to it holds the moment for as long as it is
 * down, whatever the page shows. A sustain pedal is the plain case: the foot
 * holds the sound and the hands go on playing.
 */
export const FREEZE_HOLD_ACTION = 'freeze.hold'

/** The targets of the Record panel the list of mappings always offers, the panel showing or not. */
export function recordMapTargets(): MapTarget[] {
  return [{ target: { kind: 'action', id: FREEZE_HOLD_ACTION }, label: 'Freeze hold' }]
}

// Perform actions --------------------------------------------------------------

/** How many scenes and cues a key or a pad can be given by their place: `perform.scene.<n>`. */
export const PERFORM_PLACES = 16
/** How many of those places a list of what can be mapped names when the deck is not showing. */
export const PERFORM_PLACES_LISTED = 8
export const PERFORM_SCENE_ACTION = 'perform.scene.'
export const PERFORM_CUE_ACTION = 'perform.cue.'
/** The piece as composed again, from a key or a pad wherever the page is. */
export const PERFORM_RESET_ACTION = 'perform.reset'

/** The macro a dial of the performance is to the surface: `perform.energy`. */
export function performDialMacro(dial: string): string {
  return `perform.${dial}`
}

/**
 * The targets of a performance the list of mappings always offers, the deck
 * showing or not: the scenes and the cues by their place in the row, Reset,
 * and the three dials.
 */
export function performMapTargets(places = PERFORM_PLACES_LISTED): MapTarget[] {
  const action = (id: string, label: string): MapTarget => ({ target: { kind: 'action', id }, label })
  const numbered = (prefix: string, label: string) =>
    Array.from({ length: places }, (_, index) => action(`${prefix}${index + 1}`, `${label} ${index + 1}`))
  return [
    ...numbered(PERFORM_SCENE_ACTION, 'Scene'),
    ...numbered(PERFORM_CUE_ACTION, 'Cue'),
    action(PERFORM_RESET_ACTION, 'Reset the performance'),
    ...PERFORM_DIALS.map(
      (dial): MapTarget => ({ target: { kind: 'macro', macro: performDialMacro(dial.id) }, label: `${dial.name} dial` }),
    ),
  ]
}

/**
 * The place a perform action names, counted from 1: `perform.scene.3` under
 * the prefix `perform.scene.` is 3. Null when the id is not such an action.
 */
export function performActionPlace(id: string, prefix: string): number | null {
  if (!id.startsWith(prefix)) return null
  const rest = id.slice(prefix.length)
  if (!/^\d+$/.test(rest)) return null
  const place = Number(rest)
  return place >= 1 ? place : null
}

const PERFORM_LABELS: readonly { prefix: string; label: string }[] = [
  { prefix: PERFORM_SCENE_ACTION, label: 'Scene' },
  { prefix: PERFORM_CUE_ACTION, label: 'Cue' },
]

function performLabel(target: ControlTarget): string | null {
  if (target.kind === 'macro' && target.macro.startsWith('perform.')) {
    const dial = target.macro.slice('perform.'.length)
    return `${dial.charAt(0).toUpperCase()}${dial.slice(1)} dial`
  }
  if (target.kind !== 'action') return null
  if (target.id === PERFORM_RESET_ACTION) return 'Reset the performance'
  for (const { prefix, label } of PERFORM_LABELS) {
    const place = performActionPlace(target.id, prefix)
    if (place !== null) return `${label} ${place}`
  }
  return null
}

// Names --------------------------------------------------------------------------

/** A target's name when the page has none for it: the markers by number, else the surface's own words. */
export function fallbackTargetLabel(target: ControlTarget): string {
  const perform = performLabel(target)
  if (perform) return perform
  if (target.kind === 'action') {
    const jump = markerJumpNumber(target.id)
    if (jump !== null) return `Marker ${jump}`
    const fixed = [...markerMapTargets(0), ...recordMapTargets()].find(
      (item) => controlTargetKey(item.target) === controlTargetKey(target),
    )
    if (fixed) return fixed.label
    if (target.id.startsWith(UI_ACTION)) return target.id.slice(UI_ACTION.length).replace(/[-_]/g, ' ')
  }
  return describeTarget(target)
}

/** A source as a box on a control has room for it: `1`, `CC 21`, `Note 36`, `Vowel`. */
export function shortSourceLabel(source: ControlSource): string {
  if (source.kind === 'key') return keyCodeLabel(source.code)
  const voice = voiceSourceOf(source)
  if (voice) return VOICE_SOURCE_LABELS[voice]
  return describeSource(source).split(' · ')[0]
}

// Keys ---------------------------------------------------------------------------

/** Keys that are never given to a control: they hold other keys, leave the mode, or take a mapping away. */
const UNMAPPABLE_KEYS = new Set([
  'Escape',
  'Tab',
  'Enter',
  'NumpadEnter',
  'Backspace',
  'Delete',
  'CapsLock',
  'ShiftLeft',
  'ShiftRight',
  'ControlLeft',
  'ControlRight',
  'AltLeft',
  'AltRight',
  'MetaLeft',
  'MetaRight',
  'ContextMenu',
])

export interface KeyPress {
  code: string
  metaKey: boolean
  ctrlKey: boolean
  altKey: boolean
  shiftKey: boolean
}

/**
 * The key a press is, as a mapping names it (`Digit1`, `KeyQ`, `F5`: where
 * it sits, so the same key on every layout), or null when the press is not
 * one that can be mapped: a held modifier makes it a shortcut of the app's
 * or the browser's. Every key's code starts with a capital, so a word that
 * does not ("space", as a tool may be told) is no key and is not mapped.
 */
export function mappableKeyCode(press: KeyPress): string | null {
  if (press.metaKey || press.ctrlKey || press.altKey || press.shiftKey) return null
  if (!/^[A-Z][A-Za-z0-9]{0,31}$/.test(press.code) || UNMAPPABLE_KEYS.has(press.code)) return null
  return press.code
}

// Remembered names ---------------------------------------------------------------

/** Where the names of mapped controls are kept, so the list can name one that is not on the page now. */
export const MAP_LABELS_STORAGE_KEY = 'ambient-live:map-labels'

export function readMapLabels(storage: Pick<Storage, 'getItem'> | null): Record<string, string> {
  try {
    const parsed: unknown = JSON.parse(storage?.getItem(MAP_LABELS_STORAGE_KEY) ?? '{}')
    if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) return {}
    const labels: Record<string, string> = {}
    for (const [key, value] of Object.entries(parsed)) {
      if (typeof value === 'string') labels[key] = value
    }
    return labels
  } catch {
    return {}
  }
}

export function storeMapLabels(
  storage: Pick<Storage, 'setItem'> | null,
  labels: Readonly<Record<string, string>>,
): void {
  try {
    storage?.setItem(MAP_LABELS_STORAGE_KEY, JSON.stringify(labels))
  } catch {
    // A full or closed store: the names last for this visit.
  }
}
