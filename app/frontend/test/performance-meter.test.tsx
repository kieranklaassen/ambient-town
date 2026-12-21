// @vitest-environment jsdom
//
// The CPU and RAM cell and the panel it opens: which figure it shows where,
// and that it says so.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  EMPTY_PERFORMANCE,
  type DesktopMetrics,
  type PerformanceMonitor,
  type PerformanceReading,
} from '@/audio/performance'
import PerformanceMeter, { meterTitle, performanceAdvice } from '@/pages/live/performance-meter'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

const MB = 1024 * 1024

/** A monitor the test moves by hand. */
function fakeMonitor(first: PerformanceReading) {
  let reading = first
  const listeners = new Set<() => void>()
  const monitor = {
    get snapshot() {
      return reading
    },
    subscribe(listener: () => void) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    read: () => reading,
  } as unknown as PerformanceMonitor
  return {
    monitor,
    listeners,
    show(next: PerformanceReading) {
      reading = next
      act(() => {
        for (const listener of listeners) listener()
      })
    },
  }
}

const DESKTOP: DesktopMetrics = {
  app: { cpu: 0.42, memoryBytes: 600 * MB },
  host: { cpu: 0.031, memoryBytes: 120 * MB },
  system: { cores: 8, memoryBytes: 16_384 * MB, freeMemoryBytes: 4096 * MB, cpu: 0.25 },
}

const MEASURED: PerformanceReading = {
  audio: {
    load: 0.124,
    peak: 0.31,
    source: 'devices',
    dropouts: 0,
    dropoutSec: 0,
    devices: [
      { label: 'hall-reverb', count: 2, load: 0.062, memoryBytes: 32 * MB },
      { label: 'shimmer', count: 1, load: 0.02, memoryBytes: 16 * MB },
    ],
    sampleRate: 48_000,
    outputLatencySec: 0.012,
  },
  pressure: null,
  memory: {
    samplesBytes: 40 * MB,
    sampleCount: 3,
    devicesBytes: 48 * MB,
    deviceCount: 3,
    heapBytes: 20 * MB,
    countedBytes: 108 * MB,
  },
  system: null,
}

/** A static page: audio runs, nothing times it. */
const UNMEASURED: PerformanceReading = {
  ...MEASURED,
  audio: { ...MEASURED.audio, load: null, peak: null, source: null, dropouts: null, dropoutSec: null },
}

function setup(first: PerformanceReading, initiallyOpen = false, bare = false) {
  const fake = fakeMonitor(first)
  function Shell() {
    const [open, setOpen] = useState(initiallyOpen)
    return (
      <main data-lm-theme="graphite" data-testid="shell">
        <header className="al-bar" data-testid="header">
          <button type="button" data-testid="elsewhere">
            Elsewhere
          </button>
          <PerformanceMeter monitor={fake.monitor} open={open} onOpenChange={setOpen} bare={bare} />
        </header>
      </main>
    )
  }
  const view = render(<Shell />)
  return { ...fake, view, meter: screen.getByTestId('performance-meter') }
}

const rowText = (testId: string) => screen.getByTestId(testId).textContent

describe('PerformanceMeter', () => {
  it('shows the engine’s load and the memory the page counts, and follows the monitor', () => {
    const { meter, show, listeners } = setup(MEASURED)
    expect(listeners.size).toBe(1)
    expect(screen.getByTestId('performance-cpu').textContent).toBe('12%')
    expect(screen.getByTestId('performance-ram').textContent).toBe('108M')
    expect(meter.dataset.tone).toBe('calm')
    expect(meter.title).toMatch(/share of real time the audio engine takes/)
    expect(meter.title).toMatch(/what the page can count of itself/)

    show({ ...MEASURED, audio: { ...MEASURED.audio, load: 0.86 } })
    expect(screen.getByTestId('performance-cpu').textContent).toBe('86%')
    expect(meter.dataset.tone).toBe('over')
  })

  it('shows the computer’s pressure where the load cannot be measured, and n/a where neither can', () => {
    const { meter, show } = setup({ ...UNMEASURED, pressure: 'serious' })
    expect(screen.getByTestId('performance-cpu').textContent).toBe('high')
    expect(meter.dataset.tone).toBe('busy')
    // The middle step is the bar's colour alone: as a word its yellow cannot be read on the light themes.
    expect(screen.getByTestId('performance-cpu').className).toContain('text-al-text')
    expect(meter.querySelector('[aria-hidden="true"]')?.className).toContain('bg-al-solo')
    expect(meter.title).toMatch(/how busy the whole computer is/)

    show(UNMEASURED)
    expect(screen.getByTestId('performance-cpu').textContent).toBe('n/a')
    expect(meter.title).toMatch(/CPU: not available on this page/)
  })

  it('is the load alone in the status bar, with its name, and the memory is in its panel', () => {
    const { meter, show } = setup(MEASURED, false, true)
    expect(meter.textContent).toBe('CPU12%')
    // The name is to be seen, and the line along the cell's foot is as long as the load.
    expect(screen.getByText('CPU').className).not.toContain('sr-only')
    expect(meter.querySelector<HTMLElement>('.al-load__line')?.style.width).toBe('12.4%')
    expect(screen.queryByTestId('performance-ram')).toBeNull()
    expect(meter.title).toMatch(/share of real time the audio engine takes/)
    expect(resolveInfo(meter, document.body)).toMatchObject({
      title: 'CPU',
      text: expect.stringMatching(/load of the audio engine.*opens the figures behind it, and the memory/s),
    })

    show({ ...MEASURED, audio: { ...MEASURED.audio, load: 0.86 } })
    expect(screen.getByTestId('performance-cpu').textContent).toBe('86%')
    expect(meter.dataset.tone).toBe('over')

    fireEvent.click(meter)
    expect(meter.getAttribute('aria-expanded')).toBe('true')
    expect(rowText('performance-sounds')).toBe('Sounds (3)40 MB')
  })

  it('shows the system’s memory in the desktop app', () => {
    const { meter } = setup({ ...MEASURED, system: DESKTOP })
    expect(screen.getByTestId('performance-ram').textContent).toBe('720M')
    expect(meter.title).toMatch(/what the system holds for the app/)
  })

  it('marks the cell when the output ran dry', () => {
    const { meter, show } = setup(MEASURED)
    show({ ...MEASURED, audio: { ...MEASURED.audio, dropouts: 1, dropoutSec: 0.02 } })
    expect(meter.dataset.tone).toBe('over')
  })

  it('takes the mark away after a moment, also when the count starts over meanwhile', () => {
    vi.useFakeTimers()
    try {
      const { meter, show } = setup(MEASURED)
      const dropouts = (count: number) =>
        show({ ...MEASURED, audio: { ...MEASURED.audio, dropouts: count, dropoutSec: count * 0.02 } })

      dropouts(1)
      act(() => void vi.advanceTimersByTime(1000))
      expect(meter.dataset.tone).toBe('over')
      // The audio was restarted: the count is back at nothing, the mark still runs out.
      dropouts(0)
      act(() => void vi.advanceTimersByTime(2100))
      expect(meter.dataset.tone).toBe('calm')

      // A second dropout while the mark shows keeps it for its own three seconds.
      dropouts(1)
      act(() => void vi.advanceTimersByTime(2000))
      dropouts(2)
      act(() => void vi.advanceTimersByTime(2000))
      expect(meter.dataset.tone).toBe('over')
      act(() => void vi.advanceTimersByTime(1100))
      expect(meter.dataset.tone).toBe('calm')
    } finally {
      vi.useRealTimers()
    }
  })

  it('opens a panel in the themed shell with the load, the devices and the memory', () => {
    const { meter } = setup(MEASURED)
    expect(screen.queryByTestId('performance-panel')).toBeNull()
    expect(meter.className).not.toContain('al-cell--on')
    expect(meter.querySelectorAll('.text-al-dim')).toHaveLength(2)
    fireEvent.click(meter)
    const panel = screen.getByTestId('performance-panel')
    // In the shell, not in the header, which clips what hangs out of it.
    expect(panel.parentElement).toBe(screen.getByTestId('shell'))
    expect(meter.getAttribute('aria-expanded')).toBe('true')
    // Lit as every cell of a bar is while its panel is open, and its two names in the cell's ink on that tint.
    expect(meter.className).toContain('al-cell--on')
    expect(meter.querySelector('.text-al-dim')).toBeNull()

    expect(rowText('performance-load')).toBe('Load12 %')
    expect(rowText('performance-dropouts')).toBe('Dropouts0')
    const devices = within(panel).getAllByTestId('performance-device')
    expect(devices.map((row) => row.textContent)).toEqual([
      'hall-reverb × 26.2 %32 MB',
      'shimmer2.0 %16 MB',
    ])
    expect(rowText('performance-sounds')).toBe('Sounds (3)40 MB')
    // No system figures in a tab, and no pressure row beside a measured load.
    expect(screen.queryByTestId('performance-app-memory')).toBeNull()
    expect(screen.queryByTestId('performance-pressure')).toBeNull()
    // Where a figure comes from is said by the figure, in the info view.
    const says = (testId: string) => resolveInfo(within(panel).getByTestId(testId), document.body)?.text
    expect(says('performance-load')).toMatch(/Load is measured/)
    expect(says('performance-memory')).toMatch(/A browser tab cannot see its true size/)
    // All is well: there is nothing to do about it.
    expect(screen.queryByTestId('performance-advice')).toBeNull()

    // A press anywhere else closes it; one on the panel does not.
    fireEvent.pointerDown(panel)
    expect(screen.queryByTestId('performance-panel')).not.toBeNull()
    fireEvent.pointerDown(screen.getByTestId('elsewhere'))
    expect(screen.queryByTestId('performance-panel')).toBeNull()
  })

  // The window is drawn narrower with the panel open, and the cell goes from the status bar to behind the top bar's More.
  it('hangs its panel from the bar’s More while its cell is behind it and has no place of its own', () => {
    vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(900)
    vi.spyOn(HTMLElement.prototype, 'getClientRects').mockReturnValue([] as unknown as DOMRectList)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this.dataset.testid === 'performance-meter') return new DOMRect(0, 0, 0, 0)
      return this.hasAttribute('data-more') ? new DOMRect(860, 8, 32, 24) : new DOMRect(0, 0, 900, 40)
    })
    render(
      <main data-lm-theme="graphite">
        <header className="al-bar">
          <PerformanceMeter monitor={fakeMonitor(MEASURED).monitor} open onOpenChange={() => {}} bare />
          <button type="button" data-more="" />
        </header>
      </main>,
    )
    // Under the bar, its right edge that of the three dots.
    const { top, right } = screen.getByTestId('performance-panel').style
    expect([top, right]).toEqual(['44px', '8px'])
  })

  it('is shut by a press on the field that lays nothing there', () => {
    const { view } = setup(MEASURED, true)
    const heard = vi.fn()
    const field = document.createElement('div')
    field.setAttribute('data-painted-on', '')
    field.addEventListener('pointerdown', heard)
    field.addEventListener('click', heard)
    view.container.append(field)
    fireEvent.pointerDown(field)
    fireEvent.click(field, { detail: 1 })
    expect(screen.queryByTestId('performance-panel')).toBeNull()
    expect(heard).not.toHaveBeenCalled()
  })

  it('is pressed once by a Return that is held: the panel does not open and shut for every repeat', () => {
    for (const bare of [false, true]) {
      const { meter, view } = setup(MEASURED, false, bare)
      expect(fireEvent.keyDown(meter, { key: 'Enter', repeat: true }), bare ? 'bare' : 'wide').toBe(false)
      // Let go and pressed again, Return is the cell's own press. Space held is the browser's, which presses once as it comes up.
      expect(fireEvent.keyDown(meter, { key: 'Enter' })).toBe(true)
      expect(fireEvent.keyDown(meter, { key: ' ', repeat: true })).toBe(true)
      view.unmount()
    }
  })

  it('says what is missing on a page that cannot measure', () => {
    const { show } = setup({ ...UNMEASURED, pressure: 'fair' }, true)
    // The computer stands where the load would: a load that cannot be read has no row of its own.
    expect(screen.queryByTestId('performance-load')).toBeNull()
    expect(rowText('performance-dropouts')).toBe('Dropoutsnot counted')
    expect(rowText('performance-pressure')).toBe('CPUfair')
    // In the cell's own words, not the browser's.
    show({ ...UNMEASURED, pressure: 'nominal' })
    expect(rowText('performance-pressure')).toBe('CPUlow')
    show({ ...UNMEASURED, pressure: 'fair' })
    // The devices are still listed with what they hold, without a load.
    expect(screen.getAllByTestId('performance-device')[0].textContent).toBe('hall-reverb × 232 MB')
    expect(resolveInfo(screen.getByTestId('performance-pressure'), document.body)?.text).toMatch(/This page cannot time its audio/)
  })

  it('adds the system’s rows in the desktop app', () => {
    setup({ ...MEASURED, system: DESKTOP }, true)
    expect(rowText('performance-app-memory')).toBe('App, as the system sees it600 MB')
    expect(rowText('performance-app-cpu')).toBe('App, of one core42 %')
    const text = screen.getByTestId('performance-panel').textContent
    expect(text).toMatch(/Plug-in host120 MB/)
    expect(text).toMatch(/Plug-in host, of one core3\.1 %/)
    expect(text).toMatch(/Computer, 8 cores25 %/)
    expect(text).toMatch(/Computer, of 16\.0 GB12\.0 GB/)
    expect(resolveInfo(screen.getByTestId('performance-memory'), document.body)?.text).toMatch(/the system’s own figures/)
  })

  it('sums the devices past the first six', () => {
    const devices = Array.from({ length: 8 }, (_, index) => ({
      label: `device-${index}`,
      count: 1,
      load: 0.01,
      memoryBytes: 4 * MB,
    }))
    setup({ ...MEASURED, audio: { ...MEASURED.audio, devices } }, true)
    expect(screen.getAllByTestId('performance-device')).toHaveLength(6)
    expect(screen.getByTestId('performance-panel').textContent).toMatch(/2 more2\.0 %8\.0 MB/)
  })

  it('says what helps when the sound is short of time, and which of the two it is', () => {
    const { show } = setup({ ...MEASURED, audio: { ...MEASURED.audio, load: 0.95 } }, true)
    expect(screen.getByTestId('performance-advice').textContent).toContain('The devices below are what it goes to.')
    // Time to spare, and the output ran dry all the same: that is the buffer.
    show({ ...MEASURED, audio: { ...MEASURED.audio, load: 0.12, dropouts: 9 } })
    expect(screen.getByTestId('performance-advice').textContent).toBe('A larger Buffer helps, under Audio in Settings.')
    expect(performanceAdvice(MEASURED)).toBeNull()
  })

  it('reads nothing before audio has started', () => {
    setup(EMPTY_PERFORMANCE, true)
    expect(screen.getByTestId('performance-cpu').textContent).toBe('n/a')
    expect(screen.getByTestId('performance-ram').textContent).toBe('0.0M')
    expect(screen.getByTestId('performance-panel').textContent).toMatch(/Audio has not started/)
    expect(meterTitle(EMPTY_PERFORMANCE)).toMatch(/Click for the detail/)
  })
})
