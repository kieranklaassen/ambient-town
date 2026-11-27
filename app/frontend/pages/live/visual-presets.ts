// The presets of the visual styles as the page asks for them (live-mix's `./visuals`).
//
// A preset is a whole saved look of one style. The presets of a style are a script of their own, fetched when one of
// them is first asked for, and the names of all of them are another, fetched when a search first looks through them.

import { useEffect, useState } from 'react'

import {
  loadPresetWords,
  loadVisualPresets,
  presetName,
  visualPresetNow,
  visualPresetsNow,
  type VisualLook,
  type VisualPreset,
  type VisualPresetWords,
} from '@kieranklaassen/live-mix/visuals'

/** How long after a fetch that failed, as on a line that dropped, the presets are asked for again. */
const AGAIN_MS = 6000

/** A preset that has not come: known by its id and its variation, which is what a visual keeps of it. */
export function presetToCome(id: string, variation: 0 | 1): VisualPreset {
  return { id, name: presetName(id), what: '', variation, world: {} }
}

/**
 * Hands over a preset by its id: at once where its style's presets are here, which they are once the style was
 * looked at, and else when they have come. Null for no preset and for one this version does not have. Where they
 * could not be fetched it is the preset to come, so the choice is kept and is drawn once they are here.
 */
export function withPreset(kind: string, id: string | null | undefined, variation: 0 | 1, then: (preset: VisualPreset | null) => void): void {
  if (id === null || id === undefined) {
    then(null)
    return
  }
  const now = visualPresetNow(kind, id)
  if (now) {
    then(now)
    return
  }
  loadVisualPresets(kind).then(
    (presets) => then(presets.find((preset) => preset.id === id) ?? null),
    () => then(presetToCome(id, variation)),
  )
}

/** The same for what is drawn in a look of its own (`visual-looks.ts`), which needs no fetching: the look itself. */
export function withWorn(
  worn: { kind: string; variation: 0 | 1; preset?: string | null; look?: VisualLook | null },
  then: (worn: VisualPreset | VisualLook | null) => void,
): void {
  if (worn.look) then(worn.look)
  else withPreset(worn.kind, worn.preset, worn.variation, then)
}

/** The presets of a style; null while they are fetched, and none for a kind that has none. */
export function useStylePresets(kind: string | null): readonly VisualPreset[] | null {
  const [come, setCome] = useState<string | null>(null)
  useEffect(() => {
    if (kind === null) return
    let gone = false
    let again: ReturnType<typeof setTimeout> | undefined
    const ask = () => {
      loadVisualPresets(kind).then(
        () => {
          if (!gone) setCome(kind)
        },
        () => {
          if (!gone) again = setTimeout(ask, AGAIN_MS)
        },
      )
    }
    ask()
    return () => {
      gone = true
      clearTimeout(again)
    }
  }, [kind])
  if (kind === null) return null
  const now = visualPresetsNow(kind)
  // None says either that there are none or that they were not fetched, until they have been.
  return now === undefined || (now.length === 0 && come !== kind) ? null : now
}

/** The name and the sentence of every preset of every style, fetched once they are wanted; null until then. */
export function usePresetWords(wanted: boolean): readonly VisualPresetWords[] | null {
  const [words, setWords] = useState<readonly VisualPresetWords[] | null>(null)
  const asks = wanted && words === null
  useEffect(() => {
    if (!asks) return
    let gone = false
    loadPresetWords().then(
      (all) => {
        if (!gone) setWords(all)
      },
      // Not fetched, as on a line that dropped: the search goes through the styles alone, and asks again next time.
      () => {},
    )
    return () => {
      gone = true
    }
  }, [asks])
  return words
}
