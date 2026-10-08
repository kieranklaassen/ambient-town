// A piece playing by itself: what moves a playable piece on its page of the
// public place while no hand is on it (`stage.ts`).
//
// A piece as composed already differs from pass to pass: every pass draws its
// chances again. By itself it also goes somewhere. Where its maker wrote
// follow rules, those are the piece's own way from scene to scene and they
// are followed as written (`PerformRig.follow`). Where there are scenes and
// no rule, the wander goes through them in the order of their row, each for
// one pass of the loop. And each of the three dials that no scene sets drifts
// slowly inside a stretch about its rest, so a piece with no scenes at all
// still breathes: sounds leave and come back as Energy falls and rises, the
// room opens and closes, the mix darkens and clears. A scene captured in
// Perform sets all three dials, so a piece with such scenes moves by its
// scenes alone, and its dials are where each scene puts them.
//
// It is told of each bar and makes its moves through hands it is given, so it
// knows nothing of an engine. A dial is moved a step a bar, gliding for the
// length of that bar: where the dial reads is then where it is, and a hand
// that takes it finds it there.

/** How long the wander stays in a scene, in bars: one pass of the loop, but never under nor over these. */
export const STAY_BARS = { min: 8, max: 32 } as const

/** How long a dial takes to drift to the next place it is drawn, in bars. */
export const DRIFT_BARS = { min: 4, max: 8 } as const

/**
 * How far each dial drifts: a stretch about where it rests. Energy rests all
 * the way up and only ever comes down from there, and never so far that the
 * piece is down to its first sound for long. A dial that is not listed (one a
 * piece has of its own) is left alone.
 */
export const DRIFT: Readonly<Record<string, { min: number; max: number }>> = {
  energy: { min: 0.5, max: 1 },
  space: { min: 0.36, max: 0.7 },
  tone: { min: 0.4, max: 0.6 },
}

export interface WanderScene {
  id: string
  /** Its maker wrote what follows it. */
  rule: boolean
  /** The dials it sets when it comes in. */
  dials: readonly string[]
}

export interface WanderDial {
  id: string
  /** Where it stands, 0 to 1. */
  value: number
}

/** What the wander reads of the piece and moves it by. */
export interface WanderHands {
  scenes(): readonly WanderScene[]
  /** The scene the music is in, or waits for. */
  scene(): string | null
  dials(): readonly WanderDial[]
  /** The bars of one pass of the loop. */
  loopBars(): number
  /** How long a bar is now, in seconds. */
  barSeconds(): number
  /** Goes to a scene on the next bar, as the piece morphs. */
  go(scene: string): void
  /** Glides a dial to `value` over `seconds`. */
  dial(id: string, value: number, seconds: number): void
}

export interface Wander {
  /** A bar begins. */
  bar(): void
  /** Forgets how long it has stayed and where the dials were heading: the next bar starts afresh. */
  rest(): void
}

/** Whether the piece's own rules take it from scene to scene. */
export function followsRules(scenes: readonly WanderScene[]): boolean {
  return scenes.some((scene) => scene.rule)
}

/** How many bars the wander stays in a scene of a loop this long. */
export function stayBars(loopBars: number): number {
  const whole = Number.isFinite(loopBars) ? Math.round(loopBars) : STAY_BARS.min
  return Math.min(STAY_BARS.max, Math.max(STAY_BARS.min, whole))
}

/** The scene after `scene` in the row, the first after the last; the first for none. Null where there is nowhere else to go. */
export function sceneAfter(scenes: readonly WanderScene[], scene: string | null): string | null {
  if (scenes.length === 0) return null
  const at = scenes.findIndex((candidate) => candidate.id === scene)
  if (at < 0) return scenes[0]!.id
  if (scenes.length === 1) return null
  return scenes[(at + 1) % scenes.length]!.id
}

/** The dials the wander drifts: the ones it knows a stretch for that no scene sets. */
export function driftedDials(scenes: readonly WanderScene[], dials: readonly WanderDial[]): string[] {
  const set = new Set(scenes.flatMap((scene) => scene.dials))
  return dials.map((dial) => dial.id).filter((id) => DRIFT[id] !== undefined && !set.has(id))
}

interface Drift {
  target: number
  /** Bars until it is there, this one included. */
  left: number
}

/**
 * A wander over `hands`. `random` answers a number from 0 up to 1 each time
 * it is asked, as `Math.random` does.
 */
export function createWander(hands: WanderHands, random: () => number = Math.random): Wander {
  /** Bars the music has been in `stayed`. */
  let bars = 0
  let stayed: string | null = null
  const drifts = new Map<string, Drift>()

  const between = (range: { min: number; max: number }) => range.min + random() * (range.max - range.min)
  const wholeBetween = (range: { min: number; max: number }) =>
    Math.min(range.max, range.min + Math.floor(random() * (range.max - range.min + 1)))

  function scenes() {
    const all = hands.scenes()
    // The piece's own rules are followed where it has any, and not helped along.
    if (all.length === 0 || followsRules(all)) return
    const scene = hands.scene()
    if (scene !== stayed) {
      // It came into another scene, by this wander or by a hand before it: the stay starts here.
      stayed = scene
      bars = 0
    }
    bars += 1
    if (scene !== null && bars <= stayBars(hands.loopBars())) return
    const next = sceneAfter(all, scene)
    if (next === null) return
    hands.go(next)
    // It lands on the bar that asked for it, which is its first bar there: it is asked for
    // again only once it has stayed there as long.
    stayed = next
    bars = 1
  }

  function dials() {
    const all = hands.dials()
    const drifted = new Set(driftedDials(hands.scenes(), all))
    for (const id of [...drifts.keys()]) if (!drifted.has(id)) drifts.delete(id)
    for (const dial of all) {
      const range = DRIFT[dial.id]
      if (!range || !drifted.has(dial.id)) continue
      let drift = drifts.get(dial.id)
      if (!drift || drift.left <= 0) {
        drift = { target: between(range), left: wholeBetween(DRIFT_BARS) }
        drifts.set(dial.id, drift)
      }
      // A step a bar, straight for the place it is heading: the last one lands on it.
      const next = dial.value + (drift.target - dial.value) / drift.left
      drift.left -= 1
      if (Math.abs(next - dial.value) < 1e-4) continue
      hands.dial(dial.id, Math.min(1, Math.max(0, next)), hands.barSeconds())
    }
  }

  return {
    bar() {
      scenes()
      dials()
    },
    rest() {
      bars = 0
      stayed = null
      drifts.clear()
    },
  }
}
