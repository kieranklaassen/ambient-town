// The Space dial of a performance, and the plate it turns.
//
// The dial gives the mix more or less of the master's plate than the piece
// has: drier below the middle, wetter above it. It is the performance's and
// not the piece's, so the piece keeps its own mix through all of it: what is
// saved, what the plate's knob shows and what a turn of that knob starts
// from is the mix as it was composed, wherever the dial has the sound.
//
// The plate is an effect of the master's chain like any other, made by the
// registry and written by the renderer, and it has one Mix. So a plate is
// made to hold both numbers (`withSpace`): the mix it is set to, which is
// all anybody reads off it, and where the dial stands, which only the engine
// turns (`performSpace`). What it sounds at is worked out from the two, each
// time either moves, so an edit of the piece's mix in the middle of a
// performance lands as the performed mix and is never heard as composed.
//
// Pure apart from the calls on the device it is handed: no React, no window.

import { clampParam, type Device } from '@kieranklaassen/live-mix'

import { handing } from './master-stages'

/** How wet the Space dial of a performance makes the master reverb when it is turned all the way up. */
export const PERFORM_SPACE_WET = 0.9
/** Where the Space dial rests: the reverb as the arrangement has it. */
export const PERFORM_SPACE_REST = 0.5

/** The parameter of a reverb the dial turns. */
const MIX = 'mix'

/**
 * The master reverb's mix with the Space dial of a performance at `space`
 * (0 … 1): at rest it is `mix`, the arrangement's; down from there it dries
 * out to nothing, up from there it goes to `PERFORM_SPACE_WET` (or stays, for
 * a mix that is wetter than that already). A reverb that is switched off, or
 * turned all the way down, stays out: the dial has nothing to turn up.
 */
export function performedMix(mix: number, space: number): number {
  if (mix <= 0) return 0
  const value = Math.min(1, Math.max(0, Number.isFinite(space) ? space : PERFORM_SPACE_REST))
  if (value <= PERFORM_SPACE_REST) return mix * (value / PERFORM_SPACE_REST)
  const wet = Math.max(mix, PERFORM_SPACE_WET)
  return mix + (wet - mix) * ((value - PERFORM_SPACE_REST) / (1 - PERFORM_SPACE_REST))
}

/** A device whose mix the Space dial turns under the mix it is set to. */
export interface SpacedDevice extends Device {
  /** Puts the dial at `space`: the device sounds at `performedMix` of the mix it is set to, and goes on reading as that mix. */
  performSpace(space: number): void
}

/** Whether `object` has `property` itself: `toString` and its like are on every object. */
function owns(object: object, property: string | symbol): boolean {
  return Object.prototype.hasOwnProperty.call(object, property)
}

export function isSpaced(device: Device): device is SpacedDevice {
  return typeof (device as Partial<SpacedDevice>).performSpace === 'function'
}

/**
 * `device` with the Space dial under its Mix: itself in every other respect.
 * Its Mix reads as what it was last set to and is set as before, and it
 * sounds at `performedMix` of that for where `performSpace` last put the
 * dial, which is at rest until it is turned: there the two are one number
 * and the device is as it was made. A device with no Mix is handed back as
 * it is.
 */
export function withSpace<D extends Device>(device: D): D {
  const spec = owns(device.params, MIX) ? device.params[MIX] : undefined
  if (!spec) return device
  let composed = device.getParam(MIX)
  let space = PERFORM_SPACE_REST
  const sound = () => device.setParam(MIX, performedMix(composed, space))
  const own: Pick<SpacedDevice, 'setParam' | 'getParam' | 'performSpace'> = {
    setParam(name, value) {
      if (name !== MIX) {
        device.setParam(name, value)
        return
      }
      composed = clampParam(spec, value)
      sound()
    },
    getParam: (name) => (name === MIX ? composed : device.getParam(name)),
    performSpace(next) {
      const sounding = performedMix(composed, space)
      space = next
      // A mix the dial does not move (none at all, or one wetter than it goes) is not written again.
      if (performedMix(composed, space) !== sounding) sound()
    },
  }
  const hand = handing(device)
  return new Proxy(device, {
    get(_target, property) {
      return owns(own, property) ? own[property as keyof typeof own] : hand(property)
    },
    set(target, property, value) {
      return Reflect.set(target, property, value, target)
    },
  })
}
