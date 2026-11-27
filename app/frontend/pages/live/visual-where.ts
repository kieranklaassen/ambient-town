// Where a visual of the piece shows, in words.

import type { Visual } from '@kieranklaassen/live-mix/visuals'

/** A number with its word: "1 bar", "2.5 bars". */
function amountOf(amount: number, one: string): string {
  const shown = Number(amount.toFixed(2))
  return `${shown} ${shown === 1 ? one : `${one}s`}`
}

/** A bar that has no beats cannot be counted in: it is taken as four. */
const barOf = (beatsPerBar: number): number => (beatsPerBar > 0 ? beatsPerBar : 4)

/** The bar a stretch starts in, from 1, and how long it is: in bars, or in beats when it is shorter than one. */
function stretchOf(beat: number, beats: number, beatsPerBar: number): { bar: number; length: string } {
  const bar = barOf(beatsPerBar)
  return { bar: Math.floor(beat / bar) + 1, length: beats >= bar ? amountOf(beats / bar, 'bar') : amountOf(beats, 'beat') }
}

/** Where a visual shows, as its row says it: "on Warm pad", "whole piece", "bar 3, 4 bars". */
export function visualWhere(visual: Visual, strokeName: (strokeId: string) => string | null, beatsPerBar: number): string {
  if (visual.stroke !== null) {
    const name = strokeName(visual.stroke)
    return name === null ? 'on a stroke that is gone' : `on ${name}`
  }
  if (visual.beats === null) return 'whole piece'
  const { bar, length } = stretchOf(visual.beat, visual.beats, beatsPerBar)
  return `bar ${bar}, ${length}`
}

/** The same as a sentence, with the row of the Visuals section it is drawn in. */
export function visualPlace(visual: Visual, strokeName: (strokeId: string) => string | null, beatsPerBar: number): string {
  if (visual.stroke !== null) {
    const name = strokeName(visual.stroke)
    return name === null ? 'Linked to a stroke that is gone.' : `Linked to ${name}: it shows while that stroke sounds.`
  }
  const row = `row ${visual.lane + 1} of the Visuals section`
  if (visual.beats === null) return `Drawn for the whole piece, in ${row}.`
  const { bar, length } = stretchOf(visual.beat, visual.beats, beatsPerBar)
  return `Drawn from bar ${bar} for ${length}, in ${row}.`
}
