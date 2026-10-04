// What the top bar's CPU and memory meter reads, and where each figure comes
// from. A page is told little about the machine it runs on, and what it is
// told differs by where it runs, so every figure here is either measured or
// null; nothing is guessed.
//
// Audio load. The share of real time the engine's own devices take, which
// live-mix measures by sampling (`engine.stats`). That needs shared memory:
// it works in the desktop app and in the Rails app, which are cross-origin
// isolated, and not in the static build, where the figure is null. The
// browser's own nodes (sample playback, gains, filters, the room) are in no
// figure a page can get.
//
// Pressure. How pressed the whole computer's processor is, in the four
// steps a browser gives a top-level page (Compute Pressure). It is what the
// meter falls back on where the load cannot be measured, and it is null
// inside a frame that is not allowed to ask.
//
// Memory. A tab cannot see its own size, so it counts what it holds: decoded
// sounds, the devices' memory, and the script heap where the browser tells
// (Chromium). The desktop app asks the system instead.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { DeviceLoad, EngineStatsSnapshot } from '@kieranklaassen/live-mix'

/** The browser's four steps of processor pressure, calmest first. */
export const CPU_PRESSURES = ['nominal', 'fair', 'serious', 'critical'] as const
export type CpuPressure = (typeof CPU_PRESSURES)[number]

/** One process, or several together, as the system sees them. */
export interface ProcessUsage {
  /** Processor time over the last second as a share of one core: 1 is a core kept busy, 2 is two. Null until two readings exist. */
  cpu: number | null
  memoryBytes: number
}

/** What the desktop shell answers when the page asks how the machine is doing. */
export interface DesktopMetrics {
  /** Every process of the app together: the window, its drawing and its helpers. */
  app: ProcessUsage
  /** The plug-in host; null when it is not running. */
  host: ProcessUsage | null
  /** The computer: its cores, its memory, and how busy all of it is (0..1). */
  system: { cores: number; memoryBytes: number; freeMemoryBytes: number; cpu: number | null }
}

export interface PerformanceReading {
  audio: {
    /** The engine's devices' share of real time, 0..1, evened out over the last few seconds; null where it cannot be measured. */
    load: number | null
    /** The busiest second of the last ten; null with `load`. */
    peak: number | null
    /** Which figure the load is: the engine's own devices sampled, the whole render as a browser reports it, or none. */
    source: EngineStatsSnapshot['loadSource']
    /** Times the output ran dry since audio started; null where nothing counts them. */
    dropouts: number | null
    /** How long it ran dry, in seconds; null where the browser does not say. */
    dropoutSec: number | null
    /** The devices by kind, costliest first, with the memory they hold. */
    devices: readonly DeviceLoad[]
    sampleRate: number | null
    /** From a sample leaving the engine to the speaker, in seconds. */
    outputLatencySec: number | null
  }
  /** The whole computer's processor, in the browser's four steps; null where the page may not ask. */
  pressure: CpuPressure | null
  memory: {
    /** Decoded sounds. */
    samplesBytes: number
    sampleCount: number
    /** What the devices hold. */
    devicesBytes: number
    deviceCount: number
    /** The page's script heap, without the decoded sounds in it; null where the browser does not tell. */
    heapBytes: number | null
    /** Those three together: what the page can count of itself. */
    countedBytes: number
  }
  /** The system's own figures; null outside the desktop app. */
  system: DesktopMetrics | null
}

export const EMPTY_PERFORMANCE: PerformanceReading = {
  audio: {
    load: null,
    peak: null,
    source: null,
    dropouts: null,
    dropoutSec: null,
    devices: [],
    sampleRate: null,
    outputLatencySec: null,
  },
  pressure: null,
  memory: {
    samplesBytes: 0,
    sampleCount: 0,
    devicesBytes: 0,
    deviceCount: 0,
    heapBytes: null,
    countedBytes: 0,
  },
  system: null,
}

/** The part of the engine the monitor reads. */
export interface PerformanceEngine {
  stats: {
    subscribe(listener: (snapshot: EngineStatsSnapshot) => void): () => void
    snapshot(): EngineStatsSnapshot
  }
  samples: { metrics: { bytes: number; count: number } }
  context: { sampleRate: number; baseLatency?: number; outputLatency?: number }
}

export interface PerformanceSources {
  /** The running engine, or null before audio has started. */
  engine: () => PerformanceEngine | null
  /** Asks the desktop shell; absent in a browser tab. */
  desktop?: () => Promise<DesktopMetrics | null>
  /** The page's script heap in bytes, where the browser tells. */
  heapBytes?: () => number | null
  /** Watches the computer's processor pressure; returns the function that stops, or null where the page may not ask. */
  watchPressure?: (onPressure: (pressure: CpuPressure) => void) => Promise<(() => void) | null>
  /** Milliseconds between readings (default 1000). */
  intervalMs?: number
}

/** How many seconds of load the shown figure is the mean of: enough to still a sampled figure, short enough to follow playing. */
const LOAD_WINDOW = 3

function mean(values: readonly number[]): number {
  return values.reduce((sum, value) => sum + value, 0) / Math.max(1, values.length)
}

/**
 * Gathers the reading once a second while somebody watches it. One for the
 * page: the header's meter subscribes, and the agent's tool reads the same
 * figures the person sees.
 */
export class PerformanceMonitor {
  private readonly sources: PerformanceSources
  private readonly listeners = new Set<() => void>()
  private reading: PerformanceReading = EMPTY_PERFORMANCE
  private engine: PerformanceEngine | null = null
  private unsubscribeStats: (() => void) | null = null
  private loads: number[] = []
  // Each kind of device's load over the same seconds, by its label.
  private deviceLoads: Map<string, number>[] = []
  private pressure: CpuPressure | null = null
  private system: DesktopMetrics | null = null
  private stopPressure: (() => void) | null = null
  private timer: ReturnType<typeof setInterval> | null = null
  // Counts each start, so what a stopped run still had in flight is dropped.
  private run = 0

  constructor(sources: PerformanceSources) {
    this.sources = sources
  }

  /** The latest reading; the same object until the next one is gathered. */
  get snapshot(): PerformanceReading {
    return this.reading
  }

  /** Called after each new reading; the monitor runs while there is a listener. */
  subscribe(listener: () => void): () => void {
    this.listeners.add(listener)
    if (this.listeners.size === 1) this.start()
    return () => {
      if (!this.listeners.delete(listener)) return
      if (this.listeners.size === 0) this.stop()
    }
  }

  /** The reading as it is now, gathered fresh: for a caller that does not subscribe. */
  read(): PerformanceReading {
    this.gather()
    return this.reading
  }

  private start(): void {
    this.run += 1
    const run = this.run
    this.timer = setInterval(() => this.tick(), this.sources.intervalMs ?? 1000)
    void this.sources
      .watchPressure?.((pressure) => {
        if (run === this.run) this.pressure = pressure
      })
      .then((stop) => {
        if (run === this.run) this.stopPressure = stop
        else stop?.()
      })
    this.askDesktop()
    this.gather()
  }

  private stop(): void {
    this.run += 1
    if (this.timer !== null) clearInterval(this.timer)
    this.timer = null
    this.stopPressure?.()
    this.stopPressure = null
    this.unsubscribeStats?.()
    this.unsubscribeStats = null
    this.engine = null
    this.loads = []
    this.deviceLoads = []
    this.pressure = null
  }

  private tick(): void {
    this.askDesktop()
    this.gather()
    for (const listener of this.listeners) listener()
  }

  /** The shell answers a moment later; its figures show with the next reading. */
  private askDesktop(): void {
    const run = this.run
    void this.sources.desktop?.().then(
      (system) => {
        if (run === this.run) this.system = system
      },
      () => {
        if (run === this.run) this.system = null
      },
    )
  }

  /** Follow the engine that runs now: it appears when audio starts and is replaced when audio is restarted. */
  private follow(): PerformanceEngine | null {
    const engine = this.sources.engine()
    // The source may hand out a fresh object each time; its stats are the engine's own.
    if (engine?.stats !== this.engine?.stats) {
      this.unsubscribeStats?.()
      this.unsubscribeStats = null
      this.loads = []
      this.deviceLoads = []
    }
    this.engine = engine
    // An engine first met by a reading nobody watched (`read`) is not being
    // measured yet when somebody starts to watch: it is asked to here.
    if (engine && this.listeners.size > 0 && !this.unsubscribeStats) {
      // The engine measures only while it is watched; each of its readings is one second's load.
      this.unsubscribeStats = engine.stats.subscribe((snapshot) => {
        if (!snapshot.supported) return
        this.loads.push(snapshot.averageLoad)
        if (this.loads.length > LOAD_WINDOW) this.loads.shift()
        this.deviceLoads.push(new Map(snapshot.devices.map((device) => [device.label, device.load])))
        if (this.deviceLoads.length > LOAD_WINDOW) this.deviceLoads.shift()
      })
    }
    return engine
  }

  /**
   * The devices with each kind's load evened out like the total: one second
   * of a small load rests on a handful of looks. Costliest first, as the
   * engine lists them.
   */
  private evened(devices: readonly DeviceLoad[]): readonly DeviceLoad[] {
    const seconds = this.deviceLoads
    if (seconds.length === 0) return devices
    return devices
      .map((device) => ({
        ...device,
        load: mean(seconds.map((loads) => loads.get(device.label) ?? 0)),
      }))
      .sort(
        (a, b) => b.load - a.load || b.memoryBytes - a.memoryBytes || a.label.localeCompare(b.label),
      )
  }

  private gather(): void {
    const engine = this.follow()
    const stats = engine?.stats.snapshot() ?? null
    const measured = stats?.supported === true && this.loads.length > 0
    const devices = this.evened(stats?.devices ?? [])
    const samples = engine?.samples.metrics ?? { bytes: 0, count: 0 }
    const devicesBytes = devices.reduce((sum, device) => sum + device.memoryBytes, 0)
    const heapBytes = scriptBytes(this.sources.heapBytes?.() ?? null, samples.bytes)
    const context = engine?.context ?? null
    this.reading = {
      audio: {
        load: measured ? mean(this.loads) : null,
        peak: measured && stats ? Math.max(stats.peakLoad, ...this.loads) : null,
        source: stats?.loadSource ?? null,
        dropouts: stats?.glitchSource ? stats.glitches : null,
        dropoutSec: stats?.underrunSec ?? null,
        devices,
        sampleRate: context?.sampleRate ?? null,
        outputLatencySec: context
          ? (context.baseLatency ?? 0) + (context.outputLatency ?? 0)
          : null,
      },
      pressure: this.pressure,
      memory: {
        samplesBytes: samples.bytes,
        sampleCount: samples.count,
        devicesBytes,
        deviceCount: devices.reduce((sum, device) => sum + device.count, 0),
        heapBytes,
        countedBytes: samples.bytes + devicesBytes + (heapBytes ?? 0),
      },
      system: this.system,
    }
  }
}

/**
 * The script heap without the decoded sounds. Chromium's figure takes in a
 * sound's audio once the page has read it, and the page reads every sound
 * for its waveform: left in, each sound would be counted twice.
 */
export function scriptBytes(heapBytes: number | null, samplesBytes: number): number | null {
  if (heapBytes === null) return null
  return heapBytes >= samplesBytes ? heapBytes - samplesBytes : heapBytes
}

/** The script heap as Chromium tells it; null elsewhere. */
export function browserHeapBytes(): number | null {
  const memory = (globalThis.performance as { memory?: { usedJSHeapSize?: unknown } } | undefined)
    ?.memory
  return typeof memory?.usedJSHeapSize === 'number' ? memory.usedJSHeapSize : null
}

interface PressureObserverLike {
  observe(source: 'cpu', options?: { sampleInterval?: number }): Promise<void>
  disconnect(): void
}

/** Watches the browser's processor pressure; resolves to null where there is none or the page may not ask (a frame). */
export async function watchBrowserPressure(
  onPressure: (pressure: CpuPressure) => void,
): Promise<(() => void) | null> {
  const Observer = (
    globalThis as {
      PressureObserver?: new (
        callback: (records: { state: string }[]) => void,
      ) => PressureObserverLike
    }
  ).PressureObserver
  if (!Observer) return null
  try {
    const observer = new Observer((records) => {
      const state = records[records.length - 1]?.state
      const pressure = CPU_PRESSURES.find((step) => step === state)
      if (pressure) onPressure(pressure)
    })
    await observer.observe('cpu', { sampleInterval: 1000 })
    return () => observer.disconnect()
  } catch {
    return null
  }
}

/** The desktop shell's answer, when the page runs in it. */
export function desktopMetricsSource(): (() => Promise<DesktopMetrics | null>) | undefined {
  const desktop = (
    globalThis as { ambientLiveDesktop?: { metrics?: () => Promise<DesktopMetrics | null> } }
  ).ambientLiveDesktop
  const metrics = desktop?.metrics
  return typeof metrics === 'function' ? () => metrics() : undefined
}

/** What the page shows as its memory: the system's figure for the app and its plug-in host, or what the page can count. */
export function shownMemoryBytes(reading: PerformanceReading): number {
  const { system } = reading
  if (!system) return reading.memory.countedBytes
  return system.app.memoryBytes + (system.host?.memoryBytes ?? 0)
}

/** How the four steps read in a cell. */
export const PRESSURE_WORDS: Record<CpuPressure, string> = {
  nominal: 'low',
  fair: 'fair',
  serious: 'high',
  critical: 'full',
}

export type PerformanceTone = 'calm' | 'busy' | 'over'

/** What the CPU cell says and how full its bar is. */
export interface CpuCell {
  text: string
  /** 0..1 of the bar; 0 where there is nothing to show. */
  level: number
  tone: PerformanceTone
}

/** Above this share of real time the engine has little room left for a busy moment. */
export const LOAD_BUSY = 0.5
export const LOAD_OVER = 0.8

export function cpuCell(reading: PerformanceReading): CpuCell {
  const { load } = reading.audio
  if (load !== null) {
    return {
      text: `${Math.round(load * 100)}%`,
      level: Math.min(1, Math.max(0, load)),
      tone: load >= LOAD_OVER ? 'over' : load >= LOAD_BUSY ? 'busy' : 'calm',
    }
  }
  if (reading.pressure) {
    const step = CPU_PRESSURES.indexOf(reading.pressure)
    return {
      text: PRESSURE_WORDS[reading.pressure],
      level: (step + 1) / CPU_PRESSURES.length,
      tone: step >= 3 ? 'over' : step === 2 ? 'busy' : 'calm',
    }
  }
  return { text: 'n/a', level: 0, tone: 'calm' }
}

/** Bytes for a readout: `212 MB`, `1.4 GB`; `compact` drops the space and the B for a narrow cell. */
export function formatBytes(bytes: number, compact = false): string {
  const megabytes = bytes / (1024 * 1024)
  const [value, unit] =
    megabytes >= 1000
      ? [(megabytes / 1024).toFixed(1), 'GB']
      : [megabytes >= 10 ? Math.round(megabytes).toString() : megabytes.toFixed(1), 'MB']
  return compact ? `${value}${unit[0]}` : `${value} ${unit}`
}

/** A share of real time for the panel: one decimal under ten percent, where the difference shows. */
export function formatShare(share: number): string {
  const percent = share * 100
  return `${percent < 10 ? percent.toFixed(1) : Math.round(percent).toString()} %`
}

/** The lines under the panel's figures: where they come from, and what is missing here and why. */
export function performanceNotes(reading: PerformanceReading): string[] {
  const { audio, pressure, system } = reading
  const notes: string[] = []
  if (audio.source === 'devices') {
    notes.push(
      'Load is measured: the share of real time the engine’s own instruments and effects take. The browser’s sample playback and filters are not in it.',
    )
  } else if (audio.source === 'render-capacity') {
    notes.push('Load is the whole audio render, as the browser reports it.')
  } else if (audio.sampleRate === null) {
    notes.push('Audio has not started, so there is no load to show yet.')
  } else if (pressure) {
    notes.push(
      'This page cannot time its audio, so the bar shows how busy the whole computer is, in the four steps a browser gives. The desktop app measures the engine’s load.',
    )
  } else {
    notes.push(
      'This page can neither time its audio nor ask how busy the computer is. The desktop app measures both.',
    )
  }
  notes.push(
    system
      ? 'Memory and processor are the system’s own figures for the app and its plug-in host.'
      : 'Memory is what the page can count of itself. A browser tab cannot see its true size.',
  )
  return notes
}
