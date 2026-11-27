// The presets of the visual styles as the page asks for them (live-mix's `./visuals`).
//
// A preset is a whole saved look of one style. The presets of a style are a script of their own, fetched when one of
// them is first asked for, and the names of all of them are another, fetched when a search first looks through them.

import { useEffect, useState } from 'react'

import {
  loadPresetWords,
  loadVisualPresets,
  visualPresetNow,
  visualPresetsNow,
  type VisualLook,
  type VisualPreset,
  type VisualPresetWords,
} from '@kieranklaassen/live-mix/visuals'

/**
 * Hands over a preset by its id: at once where its style's presets are here, which they are once the style was
 * looked at, and else when they have come. Null for no preset, for one this version does not have, and where they
 * could not be fetched: the style is then as it draws itself.
 */
export function withPreset(kind: string, id: string | null | undefined, then: (preset: VisualPreset | null) => void): void {
  if (id === null || id === undefined) {
    then(null)
    return
  }
  const now = visualPresetNow(kind, id)
  if (now !== undefined) {
    then(now)
    return
  }
  loadVisualPresets(kind).then(
    (presets) => then(presets.find((preset) => preset.id === id) ?? null),
    () => then(null),
  )
}

/** The same for what is drawn in a look of its own (`visual-looks.ts`), which needs no fetching: the look itself. */
export function withWorn(
  worn: { kind: string; preset?: string | null; look?: VisualLook | null },
  then: (worn: VisualPreset | VisualLook | null) => void,
): void {
  if (worn.look) then(worn.look)
  else withPreset(worn.kind, worn.preset, then)
}

/** The presets of a style; null while they are fetched, and none for a kind that has none. */
export function useStylePresets(kind: string | null): readonly VisualPreset[] | null {
  const [, came] = useState(0)
  useEffect(() => {
    if (kind === null) return
    let gone = false
    const told = () => {
      if (!gone) came((count) => count + 1)
    }
    loadVisualPresets(kind).then(told, told)
    return () => {
      gone = true
    }
  }, [kind])
  return kind === null ? null : (visualPresetsNow(kind) ?? null)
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
