// What the page hands everything that shows or edits the piece's visuals: the browser's Visuals tab, the Visuals
// section of the timeline, the strokes that carry a linked one, and the agent's tools through the host.
//
// The edits are the model's (live-mix's `./visuals`), each written to the arrangement as one undo step under a name.

import {
  addVisual,
  layPedal,
  liftPedal,
  liftPedals,
  linkVisual,
  movePedal,
  type PedalPlace,
  placeVisual,
  removeVisual,
  setVisualGrain,
  setVisualKind,
  setVisualKnob,
  setVisualPalette,
  setVisualPreset,
  setVisualVariation,
  type Visual,
  VISUAL_MAX,
  VISUAL_PEDALS_MAX,
  visualById,
  visualLabel,
  type VisualLook,
  type VisualPedal,
  type VisualPlace,
  type VisualPreset,
  type VisualSet,
  type VisualSource,
  withoutLostPedals,
} from '@kieranklaassen/live-mix/visuals'

import type { ReactNode } from 'react'

import type { BehindSettings } from './visual-behind'
import type { VisualDragPayload } from './visual-drag'
import { freshLooks, namedLook, withRandomLook, type MadeVisualLook } from './visual-looks'
import type { VisualLive } from './visual-live'
import type { LaidPedal, PedalDevice } from './visual-pedals'

/** Where the visuals are kept: the arrangement, or a stand-in for it in a test. */
export interface VisualsStore {
  readonly visuals: VisualSet
  setVisuals(set: VisualSet, label: string): void
  beginGesture(): void
  endGesture(): void
}

/** The edits of a piece's visuals. Each is one undo step; a drag or a turn between `beginGesture` and `endGesture` is one too. */
export interface VisualEdits {
  /** A new visual of a kind, in a preset or a look of it or as it draws itself: in the Visuals section for the whole piece, at a place there, or linked to a stroke. Null where the piece has all it can hold, or there is no such kind. */
  add(kind: string, place?: VisualPlace, variation?: 0 | 1, preset?: VisualPreset | VisualLook | null): Visual | null
  /** Puts a visual in the Visuals section at a row and a stretch; whatever is left out stays. A linked one lets go of its stroke. */
  place(id: string, place: { lane?: number; beat?: number; beats?: number | null }): void
  /** Links a visual to a stroke: it shows while that stroke sounds. */
  link(id: string, strokeId: string): void
  remove(id: string): void
  setKnob(id: string, knob: string, next: { value?: number; follows?: VisualSource | null }): void
  setVariation(id: string, variation: 0 | 1): void
  /** Draws a visual in a preset or a look of its style, with the knobs where the preset has them; null draws it as the style draws itself. */
  setPreset(id: string, preset: VisualPreset | VisualLook | null): void
  /** Draws a visual in a look made by chance, with the knobs the person turned left where they are (`visual-looks.ts`). */
  setRandomLook(id: string, look: VisualLook, saved: readonly MadeVisualLook[]): void
  /** Says a visual is in a look under its name: what it shows and its knobs stay. */
  nameLook(id: string, look: VisualLook): void
  setKind(id: string, kind: string): void
  setPalette(palette: string): void
  setGrain(grain: number): void
  /**
   * Lays one of the piece's effects on the picture as a pedal (`visual-pedals.ts`), by the id the piece knows it
   * by: at a place, or on the next free spot. One that lies there already is moved instead. `here` is every effect
   * the piece has now: pedals of effects that are gone make room first. Null where the picture holds all it can.
   */
  layPedal(device: string, place?: PedalPlace, here?: ReadonlySet<string>): VisualPedal | null
  /** Moves a pedal, makes it another size or turns it; whatever is left out stays. */
  movePedal(device: string, place: PedalPlace): void
  /** Takes a pedal off the picture. The effect stays where it is. */
  liftPedal(device: string): void
  /** Takes every pedal off the picture. */
  liftPedals(): void
  beginGesture(): void
  endGesture(): void
}

/** A style, in a preset or a look of it or as it draws itself, or a bend being looked at in the browser before it is added: the picture shows it alone. */
export interface TriedVisual {
  kind: string
  variation: 0 | 1
  /** The preset, by its id; left out, the style as it draws itself. */
  preset?: string
  /** The look it is drawn in, where it is no preset's. */
  look?: VisualLook
}

export interface VisualsControl extends VisualEdits {
  /** The piece's visuals as they are now. */
  set: VisualSet
  /** The visual that is picked, by its id. */
  selectedId: string | null
  select(id: string | null): void
  /** What the picture shows in place of the piece's own, while a row of the browser is looked at. */
  tried: TriedVisual | null
  setTried(tried: TriedVisual | null): void
  /** Whether the timeline shows its Visuals section. */
  sectionShown: boolean
  setSectionShown(shown: boolean): void
  /** Whether the picture fills the window. */
  full: boolean
  setFull(full: boolean): void
  /**
   * Whether the picture shows in a window of its own (`visual-screen.ts`): one this page opened and that is still
   * there, or one that listens for the picture now.
   */
  screen: boolean
  /** Whether the browser let no window open the last time one was asked for. */
  screenRefused: boolean
  /**
   * Opens the picture in a window of its own, or brings the one that is open forward. False where the browser
   * did not let a window open, which it does only on the person's own press.
   */
  openScreen(): boolean
  /** Closes the window this page opened for the picture. */
  closeScreen(): void
  /** Whether the Sync view is on: sound and picture drawn against each other, and how far apart they move (`visual-sync.ts`). */
  syncShown: boolean
  setSyncShown(shown: boolean): void
  /** Whether the picture follows the performance (`perform-picture.ts`): the Follow cell. Kept in the browser, and on until switched off. */
  perform: boolean
  setPerform(on: boolean): void
  /** What the performance is doing to the picture now, in words, with the way back; null while it does nothing, or the link is off. */
  performSays: string | null
  /** The picture behind the strokes: whether, for how long and how strong (`visual-behind.ts`). Kept in the browser. */
  behind: BehindSettings
  setBehind(next: Partial<BehindSettings>): void
  /** Whether the Visuals tab lists the styles as tiles with their stills, or as rows. Kept in the browser. */
  tiles: boolean
  setTiles(tiles: boolean): void
  /** What moves the picture now, read on frames: the levels of the music, the knobs that follow them, how much of each visual shows. */
  live: VisualLive
  /** Every effect of the piece that is in the graph now and could lie on the picture, in the channels' order. */
  effects: readonly PedalDevice[]
  /** The pedals that lie on the picture now, each with its effect, in the order they are drawn. */
  laid: readonly LaidPedal[]
  /** The pedal that is picked, by its effect's id. */
  pickedPedal: string | null
  pickPedal(device: string | null): void
  /** Whether this browser can draw the picture at all. */
  drawn: boolean
}

/** What the timeline needs to show the visuals: their section under the ruler, and the strokes that carry a linked one. */
export interface TimelineVisuals {
  control: VisualsControl
  /** A place in beats put on the grid the timeline snaps to. */
  snapBeat: (beat: number) => number
  /** The visuals linked to each stroke that has any, by the stroke's id: their names, joined. */
  linked: ReadonlyMap<string, string>
  /** A visual let go on the field: on a stroke, by its id, or on the open field (null). */
  onDrop: (payload: VisualDragPayload, strokeId: string | null) => void
  /** Draws the picture behind the strokes, from that many pixels down the pane; null while there is none there. */
  behind: ((top: number) => ReactNode) | null
}

/** The most visuals a piece holds, for what a control says when it is full. */
export const VISUALS_FULL_NOTE = `A piece holds up to ${VISUAL_MAX} visuals: remove one first.`

export function visualEdits(store: VisualsStore): VisualEdits {
  const named = (id: string): string => {
    const visual = visualById(store.visuals, id)
    return visual ? visualLabel(visual) : 'visual'
  }
  return {
    add(kind, place = {}, variation = 0, preset = null) {
      const edit = addVisual(store.visuals, kind, place, variation, preset)
      if (edit.visual) store.setVisuals(edit.set, `Add ${visualLabel(edit.visual)}`)
      return edit.visual
    },
    place: (id, place) => store.setVisuals(placeVisual(store.visuals, id, place), `Move ${named(id)}`),
    link: (id, strokeId) => store.setVisuals(linkVisual(store.visuals, id, strokeId), `Link ${named(id)}`),
    remove: (id) => store.setVisuals(removeVisual(store.visuals, id), `Remove ${named(id)}`),
    setKnob: (id, knob, next) => store.setVisuals(setVisualKnob(store.visuals, id, knob, next), `Change ${named(id)}`),
    setVariation: (id, variation) => store.setVisuals(setVisualVariation(store.visuals, id, variation), `Change ${named(id)}`),
    setPreset: (id, preset) => store.setVisuals(setVisualPreset(store.visuals, id, preset), `Change ${named(id)}`),
    setRandomLook: (id, look, saved) =>
      store.setVisuals(withRandomLook(store.visuals, id, look, freshLooks().getSnapshot(), saved), `Randomize ${named(id)}`),
    nameLook: (id, look) => store.setVisuals(namedLook(store.visuals, id, look), `Save ${named(id)}`),
    setKind: (id, kind) => store.setVisuals(setVisualKind(store.visuals, id, kind), `Change ${named(id)}`),
    setPalette: (palette) => store.setVisuals(setVisualPalette(store.visuals, palette), 'Change palette'),
    setGrain: (grain) => store.setVisuals(setVisualGrain(store.visuals, grain), 'Change grain'),
    layPedal(device, place = {}, here) {
      const lying = store.visuals.pedals.some((pedal) => pedal.device === device)
      const edit = layPedal(here ? withoutLostPedals(store.visuals, here) : store.visuals, device, place)
      if (edit.pedal) store.setVisuals(edit.set, lying ? 'Move pedal' : 'Lay pedal on the picture')
      return edit.pedal
    },
    movePedal: (device, place) => store.setVisuals(movePedal(store.visuals, device, place), 'Move pedal'),
    liftPedal: (device) => store.setVisuals(liftPedal(store.visuals, device), 'Take pedal off the picture'),
    liftPedals: () => store.setVisuals(liftPedals(store.visuals), 'Take pedals off the picture'),
    beginGesture: () => store.beginGesture(),
    endGesture: () => store.endGesture(),
  }
}

/** The most pedals a picture holds, for what a control says when it is full. */
export const PEDALS_FULL_NOTE = `A picture holds up to ${VISUAL_PEDALS_MAX} pedals: take one off first.`
