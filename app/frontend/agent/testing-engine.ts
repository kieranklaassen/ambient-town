// An audio engine for the tools' tests: the real LiveEngine on the library's
// stand-in audio context, with the committed engine.wasm and plate-reverb.wasm,
// following the test host's arrangement as the page's engine follows the
// page's. Node cannot load a device module into a worklet, so the devices a
// test puts on a channel are swapped for stand-ins first: the same entry in
// the registry (name, parameters, presets) over a gain node that remembers
// what it is set to. The master's limiter is in every arrangement from the
// start, so it is a stand-in before the engine reads its first one.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import type {
  Device,
  DeviceChange,
  DeviceChangeListener,
  DeviceDescriptor,
  DeviceRegistry,
  ObservableDevice,
  ParamModulation,
} from '@kieranklaassen/live-mix'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import {
  asAudioContext,
  createMockContext,
  type MockAudioContext,
} from '@kieranklaassen/live-mix/testing'

import type { TakeRecorderHostMessage, TakeRecorderMessage } from '@/audio/take-recorder'

import { MASTER_LIMITER } from '@/audio/arrangement-score'
import { LiveEngine } from '@/audio/live-engine'
import { playedDocumentOf } from '@/pages/live/played-piece'

import { createTestHost, type TestHost, type TestHostOptions } from './testing'

const here = dirname(fileURLToPath(import.meta.url))
const libraryWasm = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm')

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

/** As long a silence as any listen asks for, in the chunks an ear is handed. */
const SILENT_EAR_FRAMES = 61 * 48_000
const SILENT_EAR_CHUNK = 4096

/**
 * An ear that hears at once: the moment it is told to start it is handed a
 * minute of silence, which a stand-in context would otherwise never send.
 */
const silentEarFactory: WorkletNodeFactory = (context, name, options) => {
  const node = (context as unknown as MockAudioContext).createWorkletNode(name, options)
  const post = node.port.postMessage.bind(node.port)
  const quiet = new Float32Array(SILENT_EAR_CHUNK)
  node.port.postMessage = (message: unknown, transfer?: unknown[]) => {
    post(message, transfer)
    if ((message as TakeRecorderMessage).type !== 'start') return
    queueMicrotask(() => {
      for (let startFrame = 0; startFrame < SILENT_EAR_FRAMES; startFrame += SILENT_EAR_CHUNK) {
        node.port.receive({ type: 'chunk', startFrame, channels: [quiet, quiet] } satisfies TakeRecorderHostMessage)
      }
    })
  }
  return node as unknown as AudioWorkletNode
}

let modules: Promise<[WebAssembly.Module, WebAssembly.Module]> | null = null

/** The sine core and the plate, compiled once for every engine a test file makes. */
function compiled(): Promise<[WebAssembly.Module, WebAssembly.Module]> {
  modules ??= Promise.all(
    [join(here, '../audio/engine.wasm'), join(libraryWasm, 'plate-reverb.wasm')].map(async (path) =>
      WebAssembly.compile(await readFile(path)),
    ),
  ) as Promise<[WebAssembly.Module, WebAssembly.Module]>
  return modules
}

export interface AudioTestHost {
  host: TestHost
  engine: LiveEngine
  context: MockAudioContext
}

export interface AudioTestHostOptions extends TestHostOptions {
  /**
   * Start with nothing on the master: a piece whose limiter was taken off,
   * for a test about chains that counts what is on one.
   */
  bareMaster?: boolean
  /**
   * Ears that hear a silence the moment they are started, for a test that
   * calls `listen` and hands its ears nothing itself. Without it an ear hears
   * only what a test hands it, and a listen waits for that.
   */
  silentEars?: boolean
}

/** A test host whose audio has started: its engine plays the host's own arrangement. */
export async function createAudioTestHost(options: AudioTestHostOptions = {}): Promise<AudioTestHost> {
  const host = createTestHost(options)
  if (options.bareMaster) {
    // Its plate too: nothing is on it.
    for (const device of [...host.arrangement.document.score.master.inserts]) {
      host.arrangement.document.apply({ type: 'device.remove', id: device.id }, { history: false })
    }
  }
  const [engineModule, plateModule] = await compiled()
  const context = createMockContext({ sampleRate: 48_000 })
  const engine = await LiveEngine.create(
    asAudioContext(context),
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register: (devices) => standInFor(devices, MASTER_LIMITER),
      played: playedDocumentOf(host.arrangement),
      // What `listen` hears through: a test hands these the chunks a worklet would post.
      ears: { createNode: options.silentEars ? silentEarFactory : mockNodeFactory, processorUrl: '/take-recorder.js' },
    },
    host.arrangement.document,
  )
  host.attach(engine)
  return { host, engine, context }
}

/** One stand-in a registry entry made: the device, and whether it has been disposed since. */
export interface StandIn {
  device: Device
  disposed: boolean
  /** What moves its parameters by itself, by parameter, as the engine last handed it over (an LFO on a knob). */
  modulations: Record<string, ParamModulation>
}

function standInDevice(
  context: MockAudioContext,
  descriptor: DeviceDescriptor,
  initial: Readonly<Record<string, number>>,
  made: StandIn[],
  // One of the app's own effects moves its parameters on the audio thread (an LFO on a knob); a plug-in does not.
  moves: Readonly<Record<string, ParamModulation>> | null,
): Device {
  const node = context.createGain() as unknown as AudioNode
  const values: Record<string, number> = {}
  for (const [name, spec] of Object.entries(descriptor.params)) values[name] = spec.default
  Object.assign(values, initial)
  // It says when it changes, as the library's own devices do, so what is drawn from it follows.
  const listeners = new Set<DeviceChangeListener>()
  const tell = (change: DeviceChange) => listeners.forEach((listener) => listener(change))
  let bypassed = false
  const device: ObservableDevice = {
    id: descriptor.id,
    input: node,
    output: node,
    params: descriptor.params,
    setParam: (name, value) => {
      values[name] = value
      tell({ type: 'param', name, value })
    },
    getParam: (name) => values[name] ?? 0,
    get bypass() {
      return bypassed
    },
    set bypass(enabled: boolean) {
      bypassed = enabled
      tell({ type: 'bypass', bypass: enabled })
    },
    latencySec: 0,
    onChange: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    dispose: () => {
      entry.disposed = true
    },
    // An instrument has to take notes to go under the keys.
    ...(descriptor.category === 'instrument' ? { noteOn: () => {}, noteOff: () => {} } : {}),
    ...(moves === null
      ? {}
      : {
          modulates: true,
          modulate: (name: string, modulation: ParamModulation | null) => {
            if (modulation && modulation.routes.length > 0) entry.modulations[name] = modulation
            else delete entry.modulations[name]
            tell({ type: 'modulation', name })
          },
          modulationOf: (name: string) => entry.modulations[name],
          paramAt: (name: string) => values[name] ?? 0,
        }),
  }
  const entry: StandIn = { disposed: false, device, modulations: { ...moves } }
  made.push(entry)
  return entry.device
}

/**
 * Swaps a device of the engine's registry for one that needs no module and
 * remembers its settings. Returns every instance made from then on, in order.
 */
export function standIn(engine: LiveEngine, context: MockAudioContext, deviceId: string): StandIn[] {
  return swap(engine.engine.devices, deviceId, () => context)
}

/**
 * The same on a registry, for a device the engine makes while it is being
 * built. Each instance is made on the context that asks for it, so an export's
 * offline engine gets its own and leaves the live graph alone.
 */
export function standInFor(devices: DeviceRegistry, deviceId: string): StandIn[] {
  return swap(devices, deviceId, (context) => context as unknown as MockAudioContext)
}

function swap(
  devices: DeviceRegistry,
  deviceId: string,
  on: (asked: BaseAudioContext) => MockAudioContext,
): StandIn[] {
  const made: StandIn[] = []
  const descriptor = devices.describe(deviceId)
  devices.register(
    {
      ...descriptor,
      create: (context, options) =>
        standInDevice(on(context), descriptor, options.params ?? {}, made, options.modulations ?? {}),
    },
    { replace: true },
  )
  return made
}

/**
 * Adds a device the app does not ship to the engine's registry, as the
 * desktop app's plug-in host does with what it finds. Returns every instance
 * made of it, in order.
 */
export function registerStandIn(
  engine: LiveEngine,
  context: MockAudioContext,
  descriptor: Omit<DeviceDescriptor, 'create'>,
): StandIn[] {
  const made: StandIn[] = []
  const complete: DeviceDescriptor = {
    ...descriptor,
    create: (_context, options) => standInDevice(context, complete, options.params ?? {}, made, null),
  }
  engine.engine.devices.register(complete, { replace: true })
  return made
}
