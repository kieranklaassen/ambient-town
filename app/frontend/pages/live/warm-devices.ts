// The devices' modules, fetched and compiled before a device is asked for.
// An instrument or an effect is a small WASM module the library fetches and
// compiles the first time one is made; made ready here, picking an
// instrument or adding an effect only has to start it. The library compiles
// a module once per page however it is asked for, so this is the same
// compile a device would have waited for, done early.

import { STOCK_WASM_DEVICES, compileWasm, isWasmDescriptor } from '@kieranklaassen/live-mix/dsp'

import { currentDeviceId } from '@/audio/device-ids'

const descriptors = new Map(STOCK_WASM_DEVICES.map((descriptor) => [descriptor.id, descriptor]))
const warmed = new Set<string>()

/** Makes one device's module ready: the pointer is on its row in a picker. */
export function warmDevice(deviceId: string): void {
  // A device named by the id it had before it was renamed is the same module.
  const id = currentDeviceId(deviceId)
  const descriptor = descriptors.get(id)
  if (!descriptor || !isWasmDescriptor(descriptor) || warmed.has(id)) return
  warmed.add(id)
  // A module that cannot be had now is asked for again when the device is made, which says so.
  compileWasm(descriptor.definition.wasm()).catch(() => warmed.delete(id))
}

/** How many modules are compiled in one spare moment. */
const PER_MOMENT = 4

/**
 * Makes every device's module ready, a few at a time in the page's spare
 * moments. Returns the function that stops it.
 */
export function warmDevicesAtLeisure(): () => void {
  const waiting = STOCK_WASM_DEVICES.map((descriptor) => descriptor.id)
  let stopped = false
  const spare =
    typeof requestIdleCallback === 'function'
      ? (run: () => void) => void requestIdleCallback(run, { timeout: 2000 })
      : (run: () => void) => void setTimeout(run, 200)
  const step = () => {
    if (stopped) return
    for (const deviceId of waiting.splice(0, PER_MOMENT)) warmDevice(deviceId)
    if (waiting.length > 0) spare(step)
  }
  spare(step)
  return () => {
    stopped = true
  }
}
