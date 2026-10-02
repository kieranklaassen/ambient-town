// Where the sound goes out, and how small a buffer the device is asked for.
//
// A browser plays to the system's output unless the context is told another
// device, and it picks its own buffer unless it is told a size. `interactive`
// is not the smallest: Chrome on a Mac gives 256 frames for it and 128 when
// asked by number (measured: docs/live-input-latency.md). So the context is
// opened with a number, and on the device the person chose, which also makes
// it run at that device's own rate instead of being resampled on the way out.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

/**
 * The buffer the output device is asked for. `min` is the smallest the device
 * gives (one render quantum, 128 frames, where it can); the numbers are frames
 * at 48 kHz, as a DAW names them. The browser rounds to what the device takes,
 * and `bufferFrames` reads what it gave.
 */
export const BUFFER_CHOICES = ['min', 256, 512, 1024, 2048] as const

export type BufferChoice = (typeof BUFFER_CHOICES)[number]

/** As fast as the device allows; a piece heavy enough to crackle wants more. */
export const DEFAULT_BUFFER: BufferChoice = 'min'

export function isBufferChoice(value: unknown): value is BufferChoice {
  return (BUFFER_CHOICES as readonly unknown[]).includes(value)
}

/** The rate the buffer sizes are named at. */
const NAMED_AT_HZ = 48000

/** `AudioContextOptions.latencyHint` for a buffer: seconds, and 0 for the smallest there is. */
export function latencyHintSec(buffer: BufferChoice): number {
  return buffer === 'min' ? 0 : buffer / NAMED_AT_HZ
}

/** What a context is opened with. */
export interface OutputOptions {
  buffer: BufferChoice
  /** The device to play to; null is the system's own output. */
  sinkId: string | null
}

export const DEFAULT_OUTPUT: OutputOptions = { buffer: DEFAULT_BUFFER, sinkId: null }

/** `sinkId` and `setSinkId` on a context: Chrome has them, the DOM typings do not yet. */
export interface SinkContext {
  readonly sinkId?: string | { type: string }
  setSinkId?: (sinkId: string) => Promise<void>
}

type SinkOptions = AudioContextOptions & { sinkId?: string }

type ContextMaker = (options: SinkOptions) => AudioContext

const makeContext: ContextMaker = (options) => new AudioContext(options)

/** Whether this browser lets a page choose where a context plays. */
export function canChooseOutput(
  prototype: object | null = typeof AudioContext === 'undefined' ? null : AudioContext.prototype,
): boolean {
  return prototype !== null && typeof (prototype as SinkContext).setSinkId === 'function'
}

/**
 * A context on the chosen device with the chosen buffer. A browser that will
 * not open it there (it cannot choose outputs, or refuses the device) gets one
 * on the system's output instead: the sound comes first.
 */
export function openOutputContext(output: OutputOptions, make: ContextMaker = makeContext): AudioContext {
  const latencyHint = latencyHintSec(output.buffer)
  if (output.sinkId) {
    try {
      return make({ latencyHint, sinkId: output.sinkId })
    } catch {
      // Refused: the system's output below.
    }
  }
  return make({ latencyHint })
}

/** The device a context plays to; null while it is the system's own. */
export function sinkOf(context: SinkContext): string | null {
  const sink = context.sinkId
  return typeof sink === 'string' && sink !== '' && sink !== 'default' ? sink : null
}

/** An audio output the browser offers. */
export interface OutputDevice {
  id: string
  label: string
}

/** The entries a browser lists for "whatever the system plays to", which are not devices to choose. */
const SYSTEM_IDS = new Set(['', 'default', 'communications'])

/** The outputs the browser lists; their names are blank until the microphone has been allowed once. */
export function outputDevices(listed: readonly MediaDeviceInfo[]): OutputDevice[] {
  return listed
    .filter((device) => device.kind === 'audiooutput' && !SYSTEM_IDS.has(device.deviceId))
    .map((device, index) => ({ id: device.deviceId, label: device.label || `Output ${index + 1}` }))
}

/** What the system's own output is called now, when the browser says: "MacBook Pro Speakers (Built-in)". */
export function systemOutputLabel(listed: readonly MediaDeviceInfo[]): string | null {
  const entry = listed.find((device) => device.kind === 'audiooutput' && device.deviceId === 'default')
  const label = entry?.label.replace(/^Default\s*-\s*/i, '').trim()
  return label ? label : null
}

/** The buffer the device gave, in frames: `baseLatency` is that buffer's length. */
export function bufferFrames(latency: { sampleRate: number; baseLatencySec: number }): number {
  return Math.round(latency.baseLatencySec * latency.sampleRate)
}

/** A device the browser names as a Bluetooth one, as Chrome does on a Mac: "… (Bluetooth)". */
export function isBluetooth(label: string | null | undefined): boolean {
  return typeof label === 'string' && /bluetooth|airpods/i.test(label)
}

/** Below this an output is not playing music: a headset in call mode runs at 8 or 16 kHz. */
export const CALL_MODE_BELOW_HZ = 32000

export type OutputTrouble = 'call-mode' | 'bluetooth'

/**
 * What stands between the sound and the ear that no buffer setting removes.
 * A Bluetooth headset whose microphone is in use drops to call quality, mono
 * at 16 kHz; and Bluetooth of any kind adds a delay the browser cannot see.
 */
export function outputTrouble(output: { label: string | null; sampleRate: number | null }): OutputTrouble | null {
  if (output.sampleRate !== null && output.sampleRate > 0 && output.sampleRate < CALL_MODE_BELOW_HZ) {
    return 'call-mode'
  }
  return isBluetooth(output.label) ? 'bluetooth' : null
}

/**
 * The rate a device runs at: a context opened on it takes the device's own
 * rate. Null where it cannot be told. The context makes no sound and is
 * closed at once.
 */
export function deviceSampleRate(sinkId: string | null, make: ContextMaker = makeContext): number | null {
  try {
    const context = make(sinkId ? { latencyHint: 'playback', sinkId } : { latencyHint: 'playback' })
    const rate = context.sampleRate
    void context.close().catch(() => {})
    return Number.isFinite(rate) && rate > 0 ? rate : null
  } catch {
    return null
  }
}

export function formatRate(hz: number): string {
  const khz = hz / 1000
  return `${Number.isInteger(khz) ? khz : khz.toFixed(1)} kHz`
}
