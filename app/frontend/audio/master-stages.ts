// Where the engine's own stages stand among the master's inserts.
//
// The master's inserts are its effects, which the arrangement holds, and two
// stages the engine puts there itself and nobody sees: the one a vibe's
// medium sits in (`vibe-stage.ts`) and the filter the Tone dial of a
// performance moves (`tone-stage.ts`). The stages come first, ahead of every
// effect, with one exception that is as old as the vibe: the master's plate
// (`MASTER_REVERB` in `arrangement-score.ts`) is in front of them, so the
// whole mix with its reverb is what goes onto the tape, the record or the
// radio. The plate used to be built into the engine in that place; now it is
// an effect of the chain, and the stages stand right behind it wherever it
// is, and at the head of a master that has no plate (behind the sum of the
// desk the mix is on, `desks.ts`, where it is on one). They do not follow it
// past the master's limiter: a plate moved behind that leaves them in front
// of it, so the medium is never what leaves the page unlimited.
//
//   fader ─► effects up to the plate ─► plate ─► vibe's medium ─► Tone ─► the other effects
//   fader ─► vibe's medium ─► Tone ─► effects                  (no plate on the master)
//   fader ─► effects ─► vibe's medium ─► Tone ─► limiter ─► plate   (the plate behind the limiter)
//
// A bus only adds an insert at its end, and the renderer rebuilds a chain
// from the first place that changed, so after a render the stages can be
// left ahead of a plate that was added behind them. `placeInserts` puts the
// chain in order again, from the first insert that is out of place.
//
// Everything that reads the master's effects reads them through
// `withoutStages`: the master itself in every other respect, with the stages
// left out of its inserts, so a place in the chain is a place among the
// effects and no reader counts past something it cannot see.
//
// Pure apart from the calls on the host it is handed: no React, no window.

import type { Device } from '@kieranklaassen/live-mix'

/** What of a bus or a strip the order of its inserts is kept through. */
export interface StagedHost {
  readonly inserts: readonly Device[]
  addInsert(device: Device): void
  removeInsert(device: Device): void
}

/**
 * The order `inserts` belong in: the effects as they stand among themselves,
 * and `stages` right behind `plate`, or first when the chain has no plate;
 * in front of the first effect `limits` names where that one comes before
 * the plate. The same devices as `inserts`: a stage that is not among them
 * is not put in.
 */
export function stagedOrder(
  inserts: readonly Device[],
  stages: readonly Device[],
  plate: Device | null,
  limits: (device: Device) => boolean = () => false,
): Device[] {
  const effects = inserts.filter((device) => !stages.includes(device))
  const standing = stages.filter((stage) => inserts.includes(stage))
  const behind = plate ? effects.indexOf(plate) + 1 : 0
  const limiter = effects.findIndex(limits)
  const at = limiter >= 0 && limiter < behind ? limiter : behind
  return [...effects.slice(0, at), ...standing, ...effects.slice(at)]
}

/**
 * Puts the host's inserts in `order`, which names the same devices: everything
 * from the first one out of place steps out and back in. False when they
 * stood so already, and then nothing was touched.
 */
export function placeInserts(host: StagedHost, order: readonly Device[]): boolean {
  const current = [...host.inserts]
  let first = 0
  while (first < current.length && current[first] === order[first]) first += 1
  if (first >= current.length) return false
  for (let index = current.length - 1; index >= first; index -= 1) host.removeInsert(current[index])
  for (const device of order.slice(first)) host.addInsert(device)
  return true
}

/** What a stand-in hands out for a property of the one it stands for: a method stays the same function from one read to the next. */
export function handing<Target extends object>(target: Target): (property: string | symbol) => unknown {
  const bound = new Map<string | symbol, { from: unknown; as: unknown }>()
  return (property) => {
    const value: unknown = Reflect.get(target, property, target)
    if (typeof value !== 'function') return value
    const kept = bound.get(property)
    if (kept?.from === value) return kept.as
    const as: unknown = value.bind(target)
    bound.set(property, { from: value, as })
    return as
  }
}

/**
 * `host` as its effects alone: the same bus in every other respect (what it
 * is asked to do, it does), with the devices `isStage` names left out of
 * `inserts`. The list is the same array from one read to the next while the
 * effects are: a stage that is put elsewhere changes nothing a reader sees.
 */
export function withoutStages<Host extends StagedHost>(host: Host, isStage: (device: Device) => boolean): Host {
  const hand = handing(host)
  let effects: readonly Device[] = []
  return new Proxy(host, {
    get(target, property) {
      if (property !== 'inserts') return hand(property)
      const now = target.inserts.filter((device) => !isStage(device))
      if (now.length !== effects.length || now.some((device, index) => device !== effects[index])) effects = now
      return effects
    },
    set(target, property, value) {
      return Reflect.set(target, property, value, target)
    },
  })
}

/** `engine` with `master` in the place of its master, and itself in every other respect. */
export function withMaster<Engine extends { readonly master: object }>(engine: Engine, master: Engine['master']): Engine {
  const hand = handing(engine)
  return new Proxy(engine, {
    get(_target, property) {
      return property === 'master' ? master : hand(property)
    },
    set(target, property, value) {
      return Reflect.set(target, property, value, target)
    },
  })
}
