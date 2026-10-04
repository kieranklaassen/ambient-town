import type { EngineStatsSnapshot } from '@kieranklaassen/live-mix'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  EMPTY_PERFORMANCE,
  PerformanceMonitor,
  browserHeapBytes,
  cpuCell,
  desktopMetricsSource,
  formatBytes,
  formatShare,
  performanceNotes,
  scriptBytes,
  shownMemoryBytes,
  watchBrowserPressure,
  type CpuPressure,
  type DesktopMetrics,
  type PerformanceEngine,
  type PerformanceReading,
} from './performance'

const MB = 1024 * 1024

const IDLE: EngineStatsSnapshot = {
  glitches: 0,
  underrunRatio: 0,
  averageLoad: 0,
  peakLoad: 0,
  supported: false,
  loadSource: null,
  glitchSource: null,
  underrunSec: null,
  devices: [],
}

/** An engine whose stats the test moves by hand, one interval at a time. */
function fakeEngine(first: Partial<EngineStatsSnapshot> = {}) {
  let snapshot: EngineStatsSnapshot = { ...IDLE, ...first }
  const listeners = new Set<(snapshot: EngineStatsSnapshot) => void>()
  const engine: PerformanceEngine = {
    stats: {
      subscribe: (listener) => {
        listeners.add(listener)
        return () => listeners.delete(listener)
      },
      snapshot: () => snapshot,
    },
    samples: { metrics: { bytes: 40 * MB, count: 3 } },
    context: { sampleRate: 48_000, baseLatency: 0.004, outputLatency: 0.006 },
  }
  return {
    engine,
    listeners,
    /** What the engine reports at the end of an interval. */
    report(next: Partial<EngineStatsSnapshot>) {
      snapshot = { ...snapshot, ...next }
      for (const listener of listeners) listener(snapshot)
    },
  }
}

const MEASURED: Partial<EngineStatsSnapshot> = {
  supported: true,
  loadSource: 'devices',
  devices: [
    { label: 'hall-reverb', count: 2, load: 0.06, memoryBytes: 32 * MB },
    { label: 'shimmer', count: 1, load: 0.02, memoryBytes: 16 * MB },
  ],
}

const DESKTOP: DesktopMetrics = {
  app: { cpu: 0.4, memoryBytes: 600 * MB },
  host: { cpu: 0.1, memoryBytes: 120 * MB },
  system: { cores: 8, memoryBytes: 16_384 * MB, freeMemoryBytes: 4096 * MB, cpu: 0.25 },
}

function reading(changes: {
  audio?: Partial<PerformanceReading['audio']>
  pressure?: CpuPressure | null
  memory?: Partial<PerformanceReading['memory']>
  system?: DesktopMetrics | null
}): PerformanceReading {
  return {
    audio: { ...EMPTY_PERFORMANCE.audio, ...changes.audio },
    pressure: changes.pressure ?? null,
    memory: { ...EMPTY_PERFORMANCE.memory, ...changes.memory },
    system: changes.system ?? null,
  }
}

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  vi.useRealTimers()
  delete (globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop
  delete (globalThis as { PressureObserver?: unknown }).PressureObserver
})

describe('PerformanceMonitor', () => {
  it('reads nothing but the heap before audio has started', () => {
    const monitor = new PerformanceMonitor({ engine: () => null, heapBytes: () => 12 * MB })
    expect(monitor.snapshot).toBe(EMPTY_PERFORMANCE)
    const now = monitor.read()
    expect(now.audio).toEqual(EMPTY_PERFORMANCE.audio)
    expect(now.memory).toEqual({
      samplesBytes: 0,
      sampleCount: 0,
      devicesBytes: 0,
      deviceCount: 0,
      heapBytes: 12 * MB,
      countedBytes: 12 * MB,
    })
  })

  it('shows the mean of the last three seconds of the engine’s load, and the busiest second', () => {
    const { engine, report, listeners } = fakeEngine(MEASURED)
    const monitor = new PerformanceMonitor({ engine: () => engine, heapBytes: () => 20 * MB })
    const heard = vi.fn()
    const stop = monitor.subscribe(heard)
    expect(listeners.size).toBe(1)
    // Measurable, but no interval has ended yet.
    expect(monitor.snapshot.audio.load).toBeNull()
    expect(monitor.snapshot.audio.source).toBe('devices')

    const second = (hall: number, shimmer: number) => [
      { label: 'hall-reverb', count: 2, load: hall, memoryBytes: 32 * MB },
      { label: 'shimmer', count: 1, load: shimmer, memoryBytes: 16 * MB },
    ]
    report({ averageLoad: 0.1, peakLoad: 0.1, devices: second(0.5, 0.5) })
    report({ averageLoad: 0.2, peakLoad: 0.2, devices: second(0.03, 0.06) })
    report({ averageLoad: 0.6, peakLoad: 0.6, devices: second(0.03, 0.03) })
    report({ averageLoad: 0.1, peakLoad: 0.6, devices: second(0.06, 0.06) })
    vi.advanceTimersByTime(1000)
    expect(heard).toHaveBeenCalledTimes(1)
    const now = monitor.snapshot
    expect(now.audio.load).toBeCloseTo((0.2 + 0.6 + 0.1) / 3)
    expect(now.audio.peak).toBe(0.6)
    // Each kind of device is evened out over the same seconds, and listed costliest first.
    expect(now.audio.devices.map((device) => device.label)).toEqual(['shimmer', 'hall-reverb'])
    expect(now.audio.devices[0].load).toBeCloseTo(0.05)
    expect(now.audio.devices[1].load).toBeCloseTo(0.04)
    expect(now.audio.sampleRate).toBe(48_000)
    expect(now.audio.outputLatencySec).toBeCloseTo(0.01)
    // Nothing counts dropouts here.
    expect(now.audio.dropouts).toBeNull()
    expect(now.memory).toEqual({
      samplesBytes: 40 * MB,
      sampleCount: 3,
      devicesBytes: 48 * MB,
      deviceCount: 3,
      heapBytes: 20 * MB,
      countedBytes: 108 * MB,
    })
    // The same reading until the next one: a store React can read.
    expect(monitor.snapshot).toBe(now)
    // A heap smaller than the sounds cannot hold them; one that does is told without them.
    expect(scriptBytes(20 * MB, 40 * MB)).toBe(20 * MB)
    expect(scriptBytes(155 * MB, 138 * MB)).toBe(17 * MB)
    expect(scriptBytes(null, 138 * MB)).toBeNull()

    stop()
    expect(listeners.size).toBe(0)
    vi.advanceTimersByTime(5000)
    expect(heard).toHaveBeenCalledTimes(1)
  })

  it('counts dropouts where the browser has playback statistics', () => {
    const { engine, report } = fakeEngine({ glitchSource: 'playback-stats' })
    const monitor = new PerformanceMonitor({ engine: () => engine })
    monitor.subscribe(() => {})
    expect(monitor.read().audio.dropouts).toBe(0)
    report({ glitches: 2, underrunSec: 0.031 })
    const { audio } = monitor.read()
    expect(audio.dropouts).toBe(2)
    expect(audio.dropoutSec).toBe(0.031)
    // No load without shared memory, though.
    expect(audio.load).toBeNull()
    expect(audio.source).toBeNull()
  })

  it('follows the engine that replaces the first when audio restarts', () => {
    const first = fakeEngine(MEASURED)
    const second = fakeEngine(MEASURED)
    let running = first
    // A fresh object every time, as the page hands it out.
    const monitor = new PerformanceMonitor({ engine: () => ({ ...running.engine }) })
    monitor.subscribe(() => {})
    first.report({ averageLoad: 0.5 })
    vi.advanceTimersByTime(1000)
    expect(first.listeners.size).toBe(1)
    expect(monitor.snapshot.audio.load).toBeCloseTo(0.5)

    running = second
    vi.advanceTimersByTime(1000)
    expect(first.listeners.size).toBe(0)
    expect(second.listeners.size).toBe(1)
    // The old engine's load is not carried over.
    expect(monitor.snapshot.audio.load).toBeNull()
    second.report({ averageLoad: 0.1 })
    expect(monitor.read().audio.load).toBeCloseTo(0.1)
  })

  it('measures the load for a meter that starts watching after a reading nobody watched', () => {
    const { engine, report, listeners } = fakeEngine(MEASURED)
    const monitor = new PerformanceMonitor({ engine: () => ({ ...engine }) })
    // The agent's tool reads while the meter is not on screen: the engine is not asked to measure for it.
    expect(monitor.read().audio.load).toBeNull()
    expect(listeners.size).toBe(0)
    // The meter comes on screen, on the same engine.
    const stop = monitor.subscribe(() => {})
    expect(listeners.size).toBe(1)
    report({ averageLoad: 0.3, peakLoad: 0.3 })
    vi.advanceTimersByTime(1000)
    expect(monitor.snapshot.audio.load).toBeCloseTo(0.3)
    stop()
    expect(listeners.size).toBe(0)
  })

  it('shows the computer’s pressure while it is watched, and stops watching', async () => {
    let tell: ((pressure: CpuPressure) => void) | undefined
    const stopWatching = vi.fn()
    const monitor = new PerformanceMonitor({
      engine: () => null,
      watchPressure: async (onPressure) => {
        tell = onPressure
        return stopWatching
      },
    })
    const stop = monitor.subscribe(() => {})
    await vi.advanceTimersByTimeAsync(0)
    tell?.('serious')
    expect(monitor.read().pressure).toBe('serious')
    stop()
    expect(stopWatching).toHaveBeenCalledTimes(1)
    // What arrives after it stopped is dropped.
    tell?.('critical')
    expect(monitor.read().pressure).toBeNull()
  })

  it('asks the desktop shell each second and shows its answer with the next reading', async () => {
    const desktop = vi.fn(async (): Promise<DesktopMetrics | null> => DESKTOP)
    const monitor = new PerformanceMonitor({ engine: () => null, desktop })
    monitor.subscribe(() => {})
    expect(desktop).toHaveBeenCalledTimes(1)
    expect(monitor.snapshot.system).toBeNull()
    await vi.advanceTimersByTimeAsync(1000)
    expect(desktop).toHaveBeenCalledTimes(2)
    expect(monitor.snapshot.system).toEqual(DESKTOP)
    expect(shownMemoryBytes(monitor.snapshot)).toBe(720 * MB)

    // A shell that stops answering reads as none.
    desktop.mockRejectedValue(new Error('gone'))
    await vi.advanceTimersByTimeAsync(2000)
    expect(monitor.snapshot.system).toBeNull()
  })
})

describe('what the browser tells', () => {
  it('reads the script heap where there is one', () => {
    const real = Object.getOwnPropertyDescriptor(globalThis, 'performance')
    Object.defineProperty(globalThis, 'performance', {
      configurable: true,
      value: { memory: { usedJSHeapSize: 5 * MB } },
    })
    expect(browserHeapBytes()).toBe(5 * MB)
    Object.defineProperty(globalThis, 'performance', { configurable: true, value: {} })
    expect(browserHeapBytes()).toBeNull()
    if (real) Object.defineProperty(globalThis, 'performance', real)
  })

  it('watches processor pressure, and reads a refusal as none', async () => {
    expect(await watchBrowserPressure(() => {})).toBeNull()

    let callback: ((records: { state: string }[]) => void) | undefined
    const disconnect = vi.fn()
    class Observer {
      constructor(heard: (records: { state: string }[]) => void) {
        callback = heard
      }
      observe = vi.fn(async () => {})
      disconnect = disconnect
    }
    ;(globalThis as { PressureObserver?: unknown }).PressureObserver = Observer
    const heard = vi.fn()
    const stop = await watchBrowserPressure(heard)
    callback?.([{ state: 'nominal' }, { state: 'fair' }])
    callback?.([{ state: 'something new' }])
    expect(heard.mock.calls).toEqual([['fair']])
    stop?.()
    expect(disconnect).toHaveBeenCalledTimes(1)

    // A frame that may not ask.
    class Refused {
      observe = async () => {
        throw new DOMException('not allowed', 'NotAllowedError')
      }
      disconnect = () => {}
    }
    ;(globalThis as { PressureObserver?: unknown }).PressureObserver = Refused
    expect(await watchBrowserPressure(() => {})).toBeNull()
  })

  it('finds the desktop shell only in the desktop app', async () => {
    expect(desktopMetricsSource()).toBeUndefined()
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = { platform: 'darwin' }
    expect(desktopMetricsSource()).toBeUndefined()
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = {
      metrics: async () => DESKTOP,
    }
    expect(await desktopMetricsSource()?.()).toEqual(DESKTOP)
  })
})

describe('the cell', () => {
  it('shows the measured load first, and warns as it nears real time', () => {
    expect(cpuCell(reading({ audio: { load: 0.124 }, pressure: 'critical' }))).toEqual({
      text: '12%',
      level: 0.124,
      tone: 'calm',
    })
    expect(cpuCell(reading({ audio: { load: 0.5 } })).tone).toBe('busy')
    expect(cpuCell(reading({ audio: { load: 0.8 } })).tone).toBe('over')
    expect(cpuCell(reading({ audio: { load: 1.3 } }))).toEqual({
      text: '130%',
      level: 1,
      tone: 'over',
    })
  })

  it('falls back on the computer’s pressure, then on nothing', () => {
    expect(cpuCell(reading({ pressure: 'nominal' }))).toEqual({
      text: 'low',
      level: 0.25,
      tone: 'calm',
    })
    expect(cpuCell(reading({ pressure: 'fair' })).text).toBe('fair')
    expect(cpuCell(reading({ pressure: 'serious' }))).toEqual({
      text: 'high',
      level: 0.75,
      tone: 'busy',
    })
    expect(cpuCell(reading({ pressure: 'critical' }))).toEqual({
      text: 'full',
      level: 1,
      tone: 'over',
    })
    expect(cpuCell(EMPTY_PERFORMANCE)).toEqual({ text: 'n/a', level: 0, tone: 'calm' })
  })

  it('shows the system’s figure for memory in the desktop app, the page’s own count elsewhere', () => {
    expect(shownMemoryBytes(reading({ memory: { countedBytes: 90 * MB } }))).toBe(90 * MB)
    expect(shownMemoryBytes(reading({ memory: { countedBytes: 90 * MB }, system: DESKTOP }))).toBe(
      720 * MB,
    )
    expect(
      shownMemoryBytes(reading({ system: { ...DESKTOP, host: null } })),
    ).toBe(600 * MB)
  })

  it('words bytes and shares', () => {
    expect(formatBytes(0)).toBe('0.0 MB')
    expect(formatBytes(3.24 * MB)).toBe('3.2 MB')
    expect(formatBytes(212.4 * MB)).toBe('212 MB')
    expect(formatBytes(999.4 * MB)).toBe('999 MB')
    expect(formatBytes(1434 * MB)).toBe('1.4 GB')
    expect(formatBytes(212.4 * MB, true)).toBe('212M')
    expect(formatBytes(1434 * MB, true)).toBe('1.4G')
    expect(formatShare(0.0342)).toBe('3.4 %')
    expect(formatShare(0.42)).toBe('42 %')
  })
})

describe('performanceNotes', () => {
  it('says where the load comes from, or why there is none', () => {
    const [measured] = performanceNotes(reading({ audio: { source: 'devices', sampleRate: 48_000 } }))
    expect(measured).toMatch(/^Load is measured/)
    const [whole] = performanceNotes(reading({ audio: { source: 'render-capacity' } }))
    expect(whole).toMatch(/whole audio render/)
    const [silent] = performanceNotes(EMPTY_PERFORMANCE)
    expect(silent).toMatch(/^Audio has not started/)
    const [pressed] = performanceNotes(
      reading({ audio: { sampleRate: 48_000 }, pressure: 'fair' }),
    )
    expect(pressed).toMatch(/how busy the whole computer is/)
    const [blind] = performanceNotes(reading({ audio: { sampleRate: 48_000 } }))
    expect(blind).toMatch(/can neither time its audio nor ask/)
  })

  it('says whose figure the memory is', () => {
    expect(performanceNotes(EMPTY_PERFORMANCE)[1]).toMatch(/what the page can count of itself/)
    expect(performanceNotes(reading({ system: DESKTOP }))[1]).toMatch(/the system’s own figures/)
  })
})
