// The saved looks of the visual styles and the ones made in this visit, for the Visuals tab.

import { useCallback, useEffect, useMemo, useRef, useSyncExternalStore } from 'react'

import type { VisualLook } from '@kieranklaassen/live-mix/visuals'

import type { MadeLibrary } from './made-library'
import { pickPrefs } from './pick-prefs'
import { freshLooks, randomLook, visualLookKey, type FreshLook, type MadeVisualLook, type WornLook } from './visual-looks'

export interface VisualLooks {
  /** Every saved look of every style, in the order they were saved. */
  all: readonly MadeVisualLook[]
  /** The looks made by chance in this visit, the latest last. */
  fresh: readonly FreshLook[]
  /** False once a save could not be written: what is saved then lasts for this visit only. */
  kept: boolean
  /** Keeps a look of a style under a name, in the place of the one the style has under it. */
  save(kind: string, name: string, look: VisualLook): MadeVisualLook
  remove(id: string): void
  /** Makes a new look by chance: a variation of what is drawn (`randomLook`). Null where none could be made. */
  randomize(worn: WornLook): Promise<VisualLook | null>
}

export function useVisualLooks(made: MadeLibrary): VisualLooks {
  // The whole snapshot, not its looks: a write of anything else can turn `saved` off, and that note belongs here too.
  const snapshot = useSyncExternalStore(
    useCallback((listener: () => void) => made.onChange(listener), [made]),
    () => made.snapshot,
  )
  const all = snapshot.looks
  const fresh = useSyncExternalStore(freshLooks().subscribe, freshLooks().getSnapshot)
  // A look that is gone takes its star with it, however it went: its cross, the agent, or another tab.
  const before = useRef(all)
  useEffect(() => {
    for (const { id } of before.current) if (!all.some((look) => look.id === id)) pickPrefs().forget(visualLookKey(id))
    before.current = all
  }, [all])
  return useMemo(
    (): VisualLooks => ({
      all,
      fresh,
      kept: made.saved,
      save: (kind, name, look) => made.saveLook(kind, name, look),
      remove: (id) => {
        made.removeLook(id)
      },
      randomize: (worn) => randomLook(worn, made.snapshot.looks),
    }),
    // The snapshot too: `kept` is read from the library as each change is told.
    [made, snapshot, all, fresh],
  )
}
