import { useCallback, useEffect, useRef } from 'react'

import type { WorkstationPanes } from './use-workstation-panes'
import type { StripView } from './workstation-layout'

/**
 * The mixer on one key (M), in focus mode and out of it.
 *
 * Out of focus mode the mixer is the bottom bar open on the mix. The key
 * shows it from wherever the bar was, and at the next press puts the bar
 * back as it was before: on its chain, on the perform deck, or folded. A
 * mixer that was there all along has nothing to go back to, so it is folded
 * away and the field has its rows.
 *
 * In focus mode the bar is put away with every other pane. The key brings it
 * up under the field on the mix, and puts it away again; the bar is then on
 * what it showed before, so the mode is left as it was entered.
 */
export interface MixerKey {
  /** Whether the mixer is on screen: the bar there to look at, and on the mix. */
  shown: boolean
  show: (shown: boolean) => void
}

type MixerPanes = Pick<
  WorkstationPanes,
  'layout' | 'stripView' | 'barView' | 'setStripView' | 'barOpen' | 'setBarOpen' | 'focusMixer' | 'setFocusMixer'
>

export function useMixerKey({
  layout,
  stripView,
  barView,
  setStripView,
  barOpen,
  setBarOpen,
  focusMixer,
  setFocusMixer,
}: MixerPanes): MixerKey {
  const focus = layout.focus
  // What the bottom bar was on before the key brought the mixer up, for the press that puts it back.
  const fromRef = useRef<{ view: StripView; open: boolean } | null>(null)
  // Whether the bar is there to look at: open, or in focus mode brought up under the field.
  const up = focus ? focusMixer : barOpen
  // In focus mode the bar is the device strip's alone, on the chain or the mix.
  const shown = up && (focus ? barView : stripView) === 'mix'

  const show = useCallback(
    (next: boolean) => {
      if (next === shown) return
      if (next) {
        // In focus mode the bar stays up from the press that brought it to the one that puts it away, whatever it showed between.
        if (!(focus && focusMixer)) fromRef.current = { view: stripView, open: up }
        setStripView('mix')
        if (focus) setFocusMixer(true)
        else setBarOpen(true)
        return
      }
      if (focus) {
        // What it showed before is put back as it goes (below), whichever way it goes.
        setFocusMixer(false)
        return
      }
      const from = fromRef.current
      fromRef.current = null
      if (from) setStripView(from.view)
      setBarOpen(from?.open ?? false)
    },
    [shown, focus, focusMixer, stripView, up, setStripView, setFocusMixer, setBarOpen],
  )

  // In focus mode the mixer goes away by its key, its fold cell, Esc, a drag of its edge or with the mode itself:
  // whichever, the bar is left on what it showed before, for when the mode is left.
  const focusMixerWas = useRef(false)
  useEffect(() => {
    if (focusMixerWas.current && !focusMixer) {
      const from = fromRef.current
      fromRef.current = null
      if (from) setStripView(from.view)
    }
    focusMixerWas.current = focusMixer
  }, [focusMixer, setStripView])
  // Once the bar shows something else by another hand (a strip's Chain door, Perform, the fold), there is nothing to put back.
  useEffect(() => {
    if (!focus && !(stripView === 'mix' && barOpen)) fromRef.current = null
  }, [focus, stripView, barOpen])

  return { shown, show }
}
