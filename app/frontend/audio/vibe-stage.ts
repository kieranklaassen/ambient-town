// The stage on the master a vibe's medium sits in (`vibes.ts`): after the
// plate, ahead of whatever effects the arrangement puts on the master, so the
// whole mix with its reverb is what goes onto the tape, the record or the
// radio, and a limiter added to the master still comes last.
//
//   plate ─► input ─┬─────────────────────────► × direct ──┬─► output ─► master effects
//                   └─► medium (Patina) ─► × through ──────┘
//
// The stage is one of the master's pinned inserts and is always there, so
// the inserts after it keep their place whatever the vibe. With no medium
// the mix goes straight across: nothing is made, nothing runs and nothing is
// delayed. The medium is made the first time a vibe asks for one. Turning it
// on or off is a short crossfade between the two paths; once it is off it is
// cut off from the mix, so it falls asleep and costs nothing.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { Device, ParamSpec } from '@kieranklaassen/live-mix'

import type { MediumParams } from './vibes'

/** How long the mix takes to cross between the straight path and the medium, in seconds. */
export const VIBE_CROSSFADE_SEC = 0.04
/** The id the stage answers to among the master's inserts. It is no registry device. */
export const VIBE_STAGE_ID = 'vibe-stage'

/** Makes the medium device with these parameters. */
export type MediumFactory = (params: MediumParams) => Promise<Device>

export class VibeStage implements Device {
  readonly id = VIBE_STAGE_ID
  readonly input: GainNode
  readonly output: GainNode
  readonly params: Readonly<Record<string, ParamSpec>> = {}
  /** The stage has no bypass of its own: a vibe with no medium is the straight path. */
  bypass = false
  private readonly direct: GainNode
  private readonly through: GainNode
  private device: Device | null = null
  private wanted: MediumParams | null = null
  private making: Promise<void> | null = null
  private fed = false
  private cutTimer: ReturnType<typeof setTimeout> | null = null
  private disposed = false

  constructor(
    private readonly context: BaseAudioContext,
    private readonly create: MediumFactory,
  ) {
    this.input = context.createGain()
    this.output = context.createGain()
    this.direct = context.createGain()
    this.through = context.createGain()
    this.through.gain.value = 0
    this.input.connect(this.direct)
    this.direct.connect(this.output)
    this.through.connect(this.output)
  }

  /** The medium while the mix runs through it; null on the straight path. */
  get medium(): Device | null {
    return this.fed ? this.device : null
  }

  /** What the medium was last asked to be; null for the straight path. */
  get settings(): MediumParams | null {
    return this.wanted
  }

  get latencySec(): number {
    return this.medium?.latencySec ?? 0
  }

  get latencySamples(): number {
    const medium = this.medium
    if (!medium) return 0
    return medium.latencySamples ?? Math.round(medium.latencySec * this.context.sampleRate)
  }

  setParam(): void {
    // The stage has no parameters of its own; `set` drives the medium.
  }

  getParam(): number {
    return 0
  }

  /**
   * Puts the mix through the medium with these settings, or straight across
   * for null. Resolves once the graph is as asked; a later call that lands
   * while the medium is still being made wins. A medium that cannot be made
   * leaves the mix on the straight path and rejects.
   */
  async set(params: MediumParams | null): Promise<void> {
    if (this.disposed) return
    this.wanted = params ? { ...params } : null
    if (!this.wanted) {
      this.leave()
      return
    }
    if (!this.device) {
      this.making ??= this.make(this.wanted).finally(() => {
        this.making = null
      })
      await this.making
    }
    // Made, or there already: it takes whatever is wanted by now.
    if (this.disposed || !this.device) return
    if (!this.wanted) {
      this.leave()
      return
    }
    for (const [name, value] of Object.entries(this.wanted)) {
      if (this.device.getParam(name) !== value) this.device.setParam(name, value)
    }
    this.enter(this.device)
  }

  dispose(): void {
    if (this.disposed) return
    this.disposed = true
    if (this.cutTimer !== null) clearTimeout(this.cutTimer)
    this.cutTimer = null
    for (const node of [this.input, this.direct, this.through, this.output]) {
      try {
        node.disconnect()
      } catch {
        // Context may already be closed; ignore.
      }
    }
    this.device?.dispose()
    this.device = null
  }

  private async make(params: MediumParams): Promise<void> {
    const device = await this.create(params)
    if (this.disposed) {
      device.dispose()
      return
    }
    device.output.connect(this.through)
    this.device = device
  }

  /** The mix crosses over to the medium. */
  private enter(device: Device): void {
    if (this.cutTimer !== null) clearTimeout(this.cutTimer)
    this.cutTimer = null
    if (this.fed) return
    this.fed = true
    this.input.connect(device.input)
    this.cross(0, 1)
  }

  /** The mix crosses back to the straight path, and the medium is cut off once it has. */
  private leave(): void {
    if (!this.fed) return
    this.fed = false
    this.cross(1, 0)
    const device = this.device
    if (!device) return
    const cut = (): void => {
      this.cutTimer = null
      // Entered again in the meantime: it stays fed.
      if (this.fed || this.disposed) return
      try {
        this.input.disconnect(device.input)
      } catch {
        // Already disconnected; nothing to undo.
      }
    }
    // A render that is not on the clock has no later: it is cut at once.
    if (isOffline(this.context)) cut()
    else this.cutTimer = setTimeout(cut, VIBE_CROSSFADE_SEC * 1000 * 2)
  }

  private cross(direct: number, through: number): void {
    const at = this.context.currentTime
    // Before anything has sounded there is nothing to fade: the paths are as asked from the first sample.
    if (at === 0) {
      this.direct.gain.value = direct
      this.through.gain.value = through
      return
    }
    for (const [param, value] of [
      [this.direct.gain, direct],
      [this.through.gain, through],
    ] as const) {
      param.cancelScheduledValues(at)
      param.setValueAtTime(param.value, at)
      param.linearRampToValueAtTime(value, at + VIBE_CROSSFADE_SEC)
    }
  }
}

function isOffline(context: BaseAudioContext): boolean {
  return typeof (context as Partial<OfflineAudioContext>).startRendering === 'function'
}
