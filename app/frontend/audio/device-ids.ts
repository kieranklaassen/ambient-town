// A device keeps the id it shipped with for as long as anything names it: a
// saved piece, an `.ambient` file, a piece in an account, a sound or a preset
// somebody made, a star, a call from an agent. The library renamed three of
// its devices (`dattorro`, `zita-rev1`, `limiter-1176`) and still finds each
// under the old id, so all of those load what they loaded. What this file
// adds is the other half: everything the page keeps by device id of its own
// is moved on to the id of today as it comes in, so nothing downstream has to
// know there ever was another.

import { withCurrentDeviceIds, type PatchDevice, type PatchMaker, type Score } from '@kieranklaassen/live-mix'
import { describeStockWasmDevice } from '@kieranklaassen/live-mix/dsp'

/** The id a device goes by today; an id that was never renamed, or is not the library's, is its own answer. */
export function currentDeviceId(deviceId: string): string {
  return describeStockWasmDevice(deviceId)?.id ?? deviceId
}

const CURRENT = { resolveId: currentDeviceId }

/** The score with every device under its id of today; the same object when none was renamed. Instance ids stay. */
export function withCurrentIds(score: Score): Score {
  return withCurrentDeviceIds(score, CURRENT)
}

/** One device of a patch under its id of today; the same object when it was not renamed. */
export function currentPatchDevice<T extends PatchDevice>(device: T): T {
  const deviceId = currentDeviceId(device.deviceId)
  return deviceId === device.deviceId ? device : { ...device, deviceId }
}

/** A patch (or anything shaped like one) with its devices under their ids of today; the same object when none was renamed. */
export function withCurrentPatchIds<T extends { instrument?: PatchDevice; maker?: PatchMaker; effects: readonly PatchDevice[] }>(patch: T): T {
  const maker = patch.maker && currentMaker(patch.maker)
  const instrument = patch.instrument && currentPatchDevice(patch.instrument)
  const effects = patch.effects.map(currentPatchDevice)
  const same = instrument === patch.instrument && maker === patch.maker && effects.every((effect, index) => effect === patch.effects[index])
  return same ? patch : { ...patch, ...(instrument ? { instrument } : {}), ...(maker ? { maker } : {}), effects }
}

/** A note maker with the instruments of its voices under their ids of today; the same object when none was renamed. */
export function currentMaker(maker: PatchMaker): PatchMaker {
  const parts = Object.entries(maker.parts ?? {}).map(([part, device]): [string, PatchDevice] => [part, currentPatchDevice(device)])
  return parts.every(([part, device]) => device === maker.parts?.[part]) ? maker : { ...maker, parts: Object.fromEntries(parts) }
}

/**
 * A star or a recent pick under the id of today. Its key names a device as
 * `device:<id>` or a device's preset as `preset:<id>:<preset>` (`pick-prefs.ts`);
 * every other key is left as it is.
 */
export function currentPickKey(key: string): string {
  const [kind, deviceId, ...rest] = key.split(':')
  if ((kind !== 'device' && kind !== 'preset') || deviceId === undefined) return key
  return [kind, currentDeviceId(deviceId), ...rest].join(':')
}
