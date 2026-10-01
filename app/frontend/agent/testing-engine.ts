// An audio engine for the tools' tests: the real LiveEngine on the library's
// stand-in audio context, with the committed engine.wasm and dattorro.wasm,
// following the test host's arrangement as the page's engine follows the
// page's. Node cannot load a device module into a worklet, so the devices a
// test puts on a channel are swapped for stand-ins first: the same entry in
// the registry (name, parameters, presets) over a gain node that remembers
// what it is set to.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import type { Device, DeviceDescriptor } from '@kieranklaassen/live-mix'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import {
  asAudioContext,
  createMockContext,
  type MockAudioContext,
} from '@kieranklaassen/live-mix/testing'

import { LiveEngine } from '@/audio/live-engine'

import { createTestHost, type TestHost, type TestHostOptions } from './testing'

const here = dirname(fileURLToPath(import.meta.url))
const libraryWasm = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm')

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

let modules: Promise<[WebAssembly.Module, WebAssembly.Module]> | null = null

/** The sine core and the plate, compiled once for every engine a test file makes. */
function compiled(): Promise<[WebAssembly.Module, WebAssembly.Module]> {
  modules ??= Promise.all(
    [join(here, '../audio/engine.wasm'), join(libraryWasm, 'dattorro.wasm')].map(async (path) =>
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

/** A test host whose audio has started: its engine plays the host's own arrangement. */
export async function createAudioTestHost(options: TestHostOptions = {}): Promise<AudioTestHost> {
  const host = createTestHost(options)
  const [engineModule, plateModule] = await compiled()
  const context = createMockContext({ sampleRate: 48_000 })
  const engine = await LiveEngine.create(
    asAudioContext(context),
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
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
}

function standInDevice(
  context: MockAudioContext,
  descriptor: DeviceDescriptor,
  initial: Readonly<Record<string, number>>,
  made: StandIn[],
): Device {
  const node = context.createGain() as unknown as AudioNode
  const values: Record<string, number> = {}
  for (const [name, spec] of Object.entries(descriptor.params)) values[name] = spec.default
  Object.assign(values, initial)
  const entry: StandIn = {
    disposed: false,
    device: {
      id: descriptor.id,
      input: node,
      output: node,
      params: descriptor.params,
      setParam: (name, value) => {
        values[name] = value
      },
      getParam: (name) => values[name] ?? 0,
      bypass: false,
      latencySec: 0,
      dispose: () => {
        entry.disposed = true
      },
      // An instrument has to take notes to go under the keys.
      ...(descriptor.category === 'instrument' ? { noteOn: () => {}, noteOff: () => {} } : {}),
    },
  }
  made.push(entry)
  return entry.device
}

/**
 * Swaps a device of the engine's registry for one that needs no module and
 * remembers its settings. Returns every instance made from then on, in order.
 */
export function standIn(engine: LiveEngine, context: MockAudioContext, deviceId: string): StandIn[] {
  const made: StandIn[] = []
  const descriptor = engine.engine.devices.describe(deviceId)
  engine.engine.devices.register(
    {
      ...descriptor,
      create: (_context, options) => standInDevice(context, descriptor, options.params ?? {}, made),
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
    create: (_context, options) => standInDevice(context, complete, options.params ?? {}, made),
  }
  engine.engine.devices.register(complete, { replace: true })
  return made
}
