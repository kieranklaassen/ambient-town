// What the Push tests share: a stand-in Push driven by the real driver, over
// the tools' test page with a real engine on the library's stand-in audio
// context, and the chord control wired to that page as `useChords` wires it.

import {
  PUSH_DISPLAY_HEIGHT,
  PUSH_DISPLAY_WIDTH,
  PushDevice,
  findPushPorts,
  type PushModel,
} from '@kieranklaassen/live-mix'
import { VirtualPush, type VirtualPushOptions } from '@kieranklaassen/live-mix/testing'

import { memoryStorage, type TestHost } from '@/agent/testing'
import { createAudioTestHost, type AudioTestHost } from '@/agent/testing-engine'
import { generateChords, nudgeChord, withChord, withColour, withFeel } from '@/audio/chords'
import type { ChordTools } from '@/pages/live/chords-panel'

import { PUSH_LED_COLORS } from './colors'
import { PushConnection, type PushMidiAccess } from './connection'
import type { PushSettings } from './model'
import type { PushCanvas } from './screen'
import { PushScript, type PushHands } from './script'

/** The chord control over a test page: the page's state, and edits through its own functions. */
export function testChordTools(host: TestHost): ChordTools {
  const setup = host.arrangement.snapshot.chords
  const scale = host.arrangement.snapshot.key
  const state = host.state()
  const target = state.chordTarget
  const change = (next: typeof setup, label: string) => {
    if (next !== setup) host.setChords(next, label)
  }
  return {
    setup,
    scale,
    playing: state.chordsPlaying,
    step: state.chordsPlaying ? (state.chordHold ?? state.chordStep) : -1,
    hold: state.chordHold,
    target,
    drift: state.chordDrift,
    progress: () => 0,
    onPlayingChange: host.setChordsPlaying,
    onHoldChange: host.setChordHold,
    onDriftChange: host.setChordDrift,
    onPick: host.pickChord,
    onAim: () => {},
    onGenerate: (replace) =>
      change({ ...setup, degrees: generateChords(setup, scale, replace, () => 0.3) }, 'New chords'),
    onSwap: (degree, slot = target) => change(withChord(setup, slot, degree), 'Swap chord'),
    onNudge: (direction) => change(nudgeChord(setup, target, direction), 'Swap chord'),
    onColourChange: (slot, colour) => change(withColour(setup, slot, colour), 'Chord colour'),
    onFeelChange: (feel) => change(withFeel(setup, feel), 'Chord feel'),
    onSetupChange: (patch) => change({ ...setup, ...patch }, 'Chord settings'),
  }
}

/** The person's hand over a test page: straight onto the engine, in nobody's name. */
export function testHands(host: TestHost): PushHands {
  return {
    changeInstrument: (id) => void host.engine()?.setInstrument(id),
    loadPreset: (preset) => void host.engine()?.loadPreset(preset),
    loadChain: (chain) => {
      const { deviceChannel, activeSound } = host.state()
      void host.engine()?.loadChain(deviceChannel, chain, activeSound?.sampleId ?? null)
    },
  }
}

export interface PushRig extends AudioTestHost {
  push: VirtualPush
  device: PushDevice
  script: PushScript
  /** The settings the script last asked to have stored. */
  stored: PushSettings[]
  /** The script's clock: what it says for a moment and its taps are timed by it. */
  clock: { ms: number }
}

/** A Push plugged into a page whose audio runs, opened and with the script on it. */
export async function createPushRig(
  options: { model?: PushModel; settings?: PushSettings } & Parameters<typeof createAudioTestHost>[0] = {},
): Promise<PushRig> {
  const { model, settings, ...hostOptions } = options
  const audio = await createAudioTestHost(hostOptions)
  const push = new VirtualPush({ model: model ?? 3 })
  const ports = findPushPorts(push.midiAccess())
  if (!ports) throw new Error('no Push among the ports')
  const device = new PushDevice({ ...ports, replyTimeoutMs: 20 })
  await device.open({ colors: PUSH_LED_COLORS, touchStrip: { hostLeds: true }, aftertouch: 'mpe' })
  const stored: PushSettings[] = []
  const clock = { ms: 0 }
  const script = new PushScript(
    device,
    { page: () => audio.host, chords: () => testChordTools(audio.host), hands: () => testHands(audio.host) },
    { settings, onSettingsChange: (next) => stored.push(next), now: () => clock.ms },
  )
  return { ...audio, push, device, script, stored, clock }
}

// The connection -----------------------------------------------------------------

export interface ConnectionRig extends AudioTestHost {
  push: VirtualPush
  connection: PushConnection
  storage: ReturnType<typeof memoryStorage>
  /** How often MIDI access was asked for, and with what. */
  asked: { sysex: boolean }[]
  /** Runs the timer's handler once, as 40 ms passing would. */
  tick(): void
  texts(): string[]
}

/** A stand-in Push next to a page whose audio runs, and the connection between them, not yet made. */
export async function createConnectionRig(
  options: {
    push?: VirtualPushOptions
    plugged?: boolean
    usb?: boolean
    allowed?: boolean
    storage?: ReturnType<typeof memoryStorage>
    /** The browser refuses MIDI with sysex, as a page without that permission gets. */
    refuseSysex?: boolean
    /** How long the device waits for an answer while it is opened: short, for a test in which none comes. */
    replyTimeoutMs?: number
  } = {},
): Promise<ConnectionRig> {
  const audio = await createAudioTestHost()
  const push = new VirtualPush(options.push)
  if (options.plugged === false) push.unplug()
  const storage = options.storage ?? memoryStorage()
  const asked: { sysex: boolean }[] = []
  const ticks: (() => void)[] = []
  const drawn = recorder()
  const connection = new PushConnection({
    host: {
      page: () => audio.host,
      chords: () => testChordTools(audio.host),
      hands: () => testHands(audio.host),
    },
    storage,
    requestMidiAccess: (request) => {
      asked.push(request)
      if (request.sysex && options.refuseSysex) return Promise.reject(new Error('SecurityError'))
      return Promise.resolve(push.midiAccess() as unknown as PushMidiAccess)
    },
    usb: options.usb === false ? null : push.usb(),
    midiAllowed: () => Promise.resolve(options.allowed ?? true),
    createSurface: () => ({
      context: drawn.context,
      pixels: () => new Uint8ClampedArray(PUSH_DISPLAY_WIDTH * PUSH_DISPLAY_HEIGHT * 4).fill(255),
      source: null,
    }),
    setInterval: (handler) => ticks.push(handler),
    clearInterval: (handle) => void (ticks[(handle as number) - 1] = () => undefined),
    replyTimeoutMs: options.replyTimeoutMs,
  })
  audio.host.push = connection
  return {
    ...audio,
    push,
    connection,
    storage,
    asked,
    tick: () => ticks.forEach((handler) => handler()),
    texts: () => drawn.texts.map((entry) => entry.text),
  }
}

// The display --------------------------------------------------------------------

/** A context that keeps what was drawn: each rectangle and each text with the style it had. */
export function recorder() {
  const rects: { x: number; y: number; w: number; h: number; fill: string }[] = []
  const texts: { text: string; x: number; y: number; fill: string; font: string; align: string }[] = []
  const context: PushCanvas = {
    fillStyle: '#000',
    font: '10px sans-serif',
    textAlign: 'left',
    textBaseline: 'alphabetic',
    fillRect(x, y, w, h) {
      rects.push({ x, y, w, h, fill: String(context.fillStyle) })
    },
    fillText(text, x, y) {
      texts.push({ text, x, y, fill: String(context.fillStyle), font: context.font, align: context.textAlign })
    },
    // Seven pixels a letter at 12px, in proportion at other sizes.
    measureText: (text) => ({ width: text.length * (parseInt(context.font, 10) * 0.58) }) as TextMetrics,
  }
  return { context, rects, texts }
}
