// @vitest-environment jsdom
//
// Down held in the Samples list, with no moment between two presses: the
// machine is busy, and each key is taken before anything else gets a turn.
// Every press still moves the brush one row, and nothing is thrown.
//
// React counts drawings that follow one another with more work left
// waiting, and takes fifty in a row for a loop: "Maximum update depth
// exceeded". A state set in an effect after every pick is such work, one
// more waiting behind each key; so what a pick lets go of is let go as the
// list is drawn. The keys here are sent as the browser sends them, outside
// the test's own batching, which would give React the moment it lacks.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, render, screen } from '@testing-library/react'
import { useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resetPickPrefs } from '@/pages/live/pick-prefs'
import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  localStorage.clear()
  resetPickPrefs()
})

type Props = ComponentProps<typeof SampleBrowser>

const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }
const SOUNDS: SampleItem[] = Array.from({ length: 120 }, (_, at) => ({ id: -1 - at, name: `Sound ${at + 1}.wav`, url: `blob:sound-${at + 1}` }))

/** The list with the brush kept as the page keeps it: a pick draws the list again with the new brush. */
function Held({ picks }: { picks: number[] }) {
  const [brush, setBrush] = useState<number | null>(null)
  const props = {
    samples: [],
    localSamples: SOUNDS,
    localFolderName: 'Sounds',
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: () => {},
    onStop: () => {},
    onLocalSamplesChange: () => {},
    brushSampleId: brush,
    onPickBrush: (sample) => {
      picks.push(sample.id)
      setBrush(sample.id)
    },
    onLayAcross: () => {},
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
  } satisfies Props
  return <SampleBrowser {...props} />
}

/**
 * Sends keys as a busy browser does and gives back what was thrown meanwhile. Between two keys only what is
 * promised gets its turn, as it does between two events; nothing that waits on a timer or a message does.
 */
async function hold(list: HTMLElement, key: string, times: number): Promise<unknown[]> {
  const thrown: unknown[] = []
  const caught = (event: ErrorEvent) => {
    thrown.push(event.error)
    event.preventDefault()
  }
  const scope = globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
  const batching = scope.IS_REACT_ACT_ENVIRONMENT
  // Outside the test's batching: React is told nothing is waiting for it, as in the app.
  scope.IS_REACT_ACT_ENVIRONMENT = false
  window.addEventListener('error', caught)
  try {
    for (let press = 0; press < times; press++) {
      list.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, repeat: press > 0 }))
      await Promise.resolve()
    }
  } finally {
    window.removeEventListener('error', caught)
    scope.IS_REACT_ACT_ENVIRONMENT = batching
  }
  return thrown
}

describe('Down held in the Samples list with no moment between two presses', () => {
  it('moves the brush a row for every press, and nothing is thrown', async () => {
    const before = Element.prototype.scrollIntoView
    Element.prototype.scrollIntoView = () => {}
    try {
      const picks: number[] = []
      render(<Held picks={picks} />)
      const list = screen.getByTestId('sample-keys')
      const thrown = await hold(list, 'ArrowDown', 100)
      // What still waits is drawn now.
      await act(async () => {})
      expect(thrown).toEqual([])
      expect(picks).toEqual(SOUNDS.slice(0, 100).map((sound) => sound.id))
      const current = screen.getAllByTestId('sample-row').findIndex((row) => row.getAttribute('aria-current') === 'true')
      expect(current).toBe(99)
    } finally {
      Element.prototype.scrollIntoView = before
    }
  })
})
