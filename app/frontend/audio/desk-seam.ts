// Changing desks while the mix plays.
//
// A mix is put on a desk, on another, or on none by an edit of the piece, and
// the renderer makes the graph follow it: it takes the old strip out of each
// chain, makes the new one and puts that in. Left at that, two things are
// heard. For a moment the chain has neither, and on the master, whose sum is
// its first insert, everything behind that is off the chain too while it is
// changed, the limiter among it. And a new device is silent until the audio
// thread has started its module.
//
// So a change of desks goes through here (`DeskChanges`):
//
//   made first    the new strips are made and started while the old desk
//                 plays on. Nothing is heard of it.
//   two gates     then close over a few milliseconds: the way into the master
//                 and the way out behind it. The first is for what rings: a
//                 plate that is cut off in the middle of a sound rings with
//                 the cut, and is heard to when the way out opens.
//   the graph     is told of the piece, and takes the strips that wait. Both
//                 gates open once it stands.
//
// A strip that comes by itself, with the first stroke of a sound, needs no
// gate: it lets the sound through as it is until it runs, and crosses over
// (`seamed`).
//
// Nothing of it is in the piece, and a render (a bounce, a merge) has none of
// it: what it renders does not change under it.
//
// Boundary rule: this module imports nothing from pages, React or Inertia.

import {
  DESKS,
  DESK_PLACE,
  ScoreDocument,
  allDevices,
  findStripHost,
  MASTER_OWNER,
  type Device,
  type DeviceDescriptor,
  type DeviceRegistry,
  type Score,
  type ScoreChange,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import { isLaidDesk } from './desk-strip'
import { handing } from './master-stages'

/** How long the two gates take to close before the graph is changed, and to open after. */
export const GATE_SEC = 0.02
/** How long the audio thread has to take in the graph as it was changed, before anything is heard of it: it does so between two blocks, and not always the next two. */
const TAKEN_IN_SEC = 0.014
/** The gates move at the pace of a filter that settles without swinging over: this fast, it is within 0.0002 of its end after `GATE_SEC`. */
const GATE_HZ = 90
/** When a crossover starts, from the page's clock: it runs behind the audio thread, further where the machine is short of time. */
const CROSS_LEAD_SEC = 0.06
/** How long a strip that came by itself takes to cross over from the sound as it is, once it runs. */
export const SEAM_CROSS_SEC = 0.03
/** A strip whose module never says that it runs is heard after this long all the same. */
const READY_WITHIN_MS = 1500
/** The clock is waited for as long as it moves: one that has stood still for this long never gets there. */
const STILL_FOR_MS = 120

type Timers = Pick<typeof globalThis, 'setTimeout' | 'clearTimeout'>

/** A device whose processor says when it runs, as every device of the library's own does. */
interface Started extends Device {
  readonly node?: Pick<AudioWorkletNode, 'port'>
}

/** Resolves when the device's module runs on the audio thread. */
function whenRunning(device: Started, timers: Timers): Promise<void> {
  const port = device.node?.port
  if (!port || typeof port.addEventListener !== 'function') return Promise.resolve()
  return new Promise((resolve) => {
    const done = () => {
      timers.clearTimeout(timer)
      port.removeEventListener('message', heard as EventListener)
      resolve()
    }
    const heard = (event: MessageEvent<{ type?: string }>) => {
      if (event.data?.type === 'ready') done()
    }
    const timer = timers.setTimeout(done, READY_WITHIN_MS)
    port.addEventListener('message', heard as EventListener)
    port.start?.()
  })
}

/** Which strip of a mix a device of a desk is: the sum, a group or a channel, by its number. */
function seatOf(params: Readonly<Record<string, number>> | undefined): string {
  return `${params?.place ?? DESK_PLACE.channel}/${params?.place === DESK_PLACE.sum ? 1 : (params?.strip ?? 1)}`
}

/** The strips that were made for a change that is under way, until the graph takes them. */
class Waiting {
  private readonly made = new Map<string, Device[]>()

  put(seat: string, device: Device): void {
    this.made.set(seat, [...(this.made.get(seat) ?? []), device])
  }

  has(seat: string): boolean {
    return this.made.has(seat)
  }

  /** The strip that waits for a seat, set as it is asked for now. */
  take(seat: string, params: Readonly<Record<string, number>> = {}): Device | null {
    const [device, ...rest] = this.made.get(seat) ?? []
    if (!device) return null
    if (rest.length > 0) this.made.set(seat, rest)
    else this.made.delete(seat)
    for (const [name, value] of Object.entries(params)) {
      if (name in device.params && device.getParam(name) !== value) device.setParam(name, value)
    }
    return device
  }

  /** What nothing took goes. */
  clear(): void {
    for (const device of [...this.made.values()].flat()) device.dispose()
    this.made.clear()
  }
}

/**
 * `device`, a strip that was just made, between two gains that stay while it
 * starts: itself in every other respect. Until it runs the sound goes past it.
 */
function seamed<D extends Device>(device: D, context: BaseAudioContext, timers: Timers): D {
  const into = context.createGain()
  const out = context.createGain()
  const wet = context.createGain()
  const past = context.createGain()
  wet.gain.value = 0
  into.connect(device.input)
  device.output.connect(wet)
  wet.connect(out)
  into.connect(past)
  past.connect(out)

  let disposed = false
  void whenRunning(device, timers).then(() => {
    if (disposed) return
    const now = context.currentTime + CROSS_LEAD_SEC
    wet.gain.setValueAtTime(0, now)
    wet.gain.linearRampToValueAtTime(1, now + SEAM_CROSS_SEC)
    past.gain.setValueAtTime(1, now)
    past.gain.linearRampToValueAtTime(0, now + SEAM_CROSS_SEC)
    timers.setTimeout(() => {
      if (disposed) return
      into.disconnect(past)
      past.disconnect()
    }, (CROSS_LEAD_SEC + SEAM_CROSS_SEC) * 1000 + 100)
  })

  const own = {
    input: into as AudioNode,
    output: out as AudioNode,
    dispose: () => {
      if (disposed) return
      disposed = true
      for (const node of [into, past, wet, out]) node.disconnect()
      device.dispose()
    },
  }
  const hand = handing(device)
  return new Proxy(device, {
    get(_target, property) {
      return Object.prototype.hasOwnProperty.call(own, property) ? own[property as keyof typeof own] : hand(property)
    },
    set(target, property, value) {
      return Reflect.set(target, property, value, target)
    },
  })
}

/** True for a context that renders to a file and not to the speakers. */
function isRender(context: BaseAudioContext): boolean {
  return typeof (context as Partial<OfflineAudioContext>).startRendering === 'function'
}

/** The strips and the sum of a mix by where they are, with what each is set to. */
function laidDevices(score: Score): { owner: string; device: ScoreDevice }[] {
  return allDevices(score).filter(({ device }) => isLaidDesk(device))
}

/** The strips and the sum of a mix by where they are. */
function laidOf(score: Score): Map<string, string> {
  return new Map(laidDevices(score).map(({ owner, device }) => [owner, device.deviceId]))
}

/** Whether something is played through a channel: a sound's track with nothing on it is silent, and so is one that is new. */
function mayBeHeard(score: Score, owner: string): boolean {
  if (owner === MASTER_OWNER) return true
  const host = findStripHost(score, owner)
  if (!host) return false
  return !('kind' in host) || host.kind !== 'audio' || host.clips.length > 0
}

/**
 * Whether the way out closes for the step from `before` to `after`: a strip
 * or the sum goes or gives way to another, or comes where something may be
 * heard. The strip of a sound's first stroke comes with its sound, which was
 * not heard yet, and the mix plays on.
 */
export function changesDesk(before: Score, after: Score): boolean {
  if (before === after) return false
  const was = laidOf(before)
  const now = laidOf(after)
  if (was.size === 0 && now.size === 0) return false
  for (const [owner, desk] of was) if (now.get(owner) !== desk) return true
  for (const owner of now.keys()) if (!was.has(owner) && mayBeHeard(before, owner)) return true
  return false
}

/** What a change of desks needs of an engine: its master, the fader its channels come together in and the way out. */
export interface ChangingMaster {
  /** The first node of the master, ahead of everything on it. */
  readonly gain: AudioParam
  /** Where that fader is set to. */
  readonly targetLevel: number
  readonly destinationNode: AudioNode
  connectTo(destination: AudioNode): void
}

/**
 * The two gates of a change, moved as one. What moves them is a signal, not a
 * ramp on the clock: the page reads the clock behind the audio thread, and on
 * a machine that is short of time so far behind that a ramp is over before
 * the audio thread hears of it, which is a step and a click. Here a switch is
 * thrown whenever it is, and a filter behind it makes the step into a slope.
 */
class Gates {
  private readonly source: AudioBufferSourceNode
  private readonly thrown: GainNode
  private readonly slope: BiquadFilterNode
  /** As much as the master's fader is up: taken from it, nothing goes in. */
  private readonly fader: GainNode
  private readonly out: GainNode

  constructor(
    private readonly context: BaseAudioContext,
    private readonly master: ChangingMaster,
  ) {
    const buffer = context.createBuffer(1, 128, context.sampleRate)
    buffer.getChannelData(0).fill(-1)
    this.source = context.createBufferSource()
    this.source.buffer = buffer
    this.source.loop = true
    this.thrown = context.createGain()
    this.thrown.gain.value = 0
    this.slope = context.createBiquadFilter()
    this.slope.type = 'lowpass'
    this.slope.frequency.value = GATE_HZ
    // In dB, and critically damped: it comes to its end and does not swing over.
    this.slope.Q.value = 20 * Math.log10(0.5)
    this.fader = context.createGain()
    this.out = context.createGain()
    this.source.connect(this.thrown)
    this.thrown.connect(this.slope)
    this.slope.connect(this.fader)
    this.fader.connect(master.gain)
    this.slope.connect(this.out.gain)
    this.source.start()
    this.out.connect(master.destinationNode)
    master.connectTo(this.out)
  }

  close(): void {
    this.fader.gain.value = this.master.targetLevel
    this.thrown.gain.setValueAtTime(1, this.context.currentTime)
  }

  open(): void {
    this.thrown.gain.setValueAtTime(0, this.context.currentTime)
  }

  dispose(): void {
    this.source.stop()
    for (const node of [this.source, this.thrown, this.slope, this.fader, this.out]) node.disconnect()
  }
}

/**
 * The changes of desk of one engine that plays. It makes the desks' devices
 * (`register`), and hands the renderer the piece (`follow`): as it changes,
 * but for a change of desks, which is held until the gates have closed.
 */
export class DeskChanges {
  private readonly waiting = new Waiting()
  /** How each desk's device is made, with no seam round it. */
  private readonly make = new Map<string, DeviceDescriptor['create']>()
  /** Made at the first change, so an engine whose mix stays where it is has none. */
  private gates: Gates | null = null
  private changing: Promise<void> | null = null
  private disposed = false

  constructor(
    private readonly context: AudioContext,
    private readonly master: ChangingMaster,
    private readonly timers: Timers = globalThis,
  ) {}

  /** None for a render: what it renders does not change under it. */
  static of(context: BaseAudioContext, master: ChangingMaster): DeskChanges | null {
    return isRender(context) ? null : new DeskChanges(context as AudioContext, master)
  }

  /** Has the desks' strips made with a seam on this engine's context. A render makes them from the same registry, as they are. */
  register(devices: DeviceRegistry): void {
    for (const desk of DESKS) {
      const descriptor = devices.get(desk)
      if (!descriptor || SEAMED.has(descriptor)) continue
      const { create } = descriptor
      this.make.set(desk, create)
      const made: DeviceDescriptor = {
        ...descriptor,
        create: async (context, options) => {
          if (context !== this.context) return create(context, options)
          return this.waiting.take(`${desk}/${seatOf(options?.params)}`, options?.params) ?? seamed(await create(context, options), context, this.timers)
        },
      }
      SEAMED.add(made)
      devices.register(made, { replace: true })
    }
  }

  /** The document the renderer is to follow in place of `piece`; `rendered` resolves once the graph stands as it was last told. */
  follow(piece: ScoreDocument, rendered: () => Promise<void>): ScoreDocument {
    return new HeldDocument(piece, (before, after, pass) => {
      if (this.disposed || this.context.state !== 'running' || !changesDesk(before, after)) return false
      // One at a time: a change that comes while the graph is told of the last one waits for it.
      const change = (this.changing ?? Promise.resolve())
        .catch(() => {})
        .then(() => this.change(before, () => piece.score, pass, rendered))
      const done = change.finally(() => {
        if (this.changing === done) this.changing = null
      })
      // Whoever waits for it hears of a fault from the renderer.
      done.catch(() => {})
      this.changing = done
      return true
    })
  }

  /** Resolves once no change of desks is under way. */
  async whenChanged(): Promise<void> {
    while (this.changing) await this.changing
  }

  private async change(before: Score, piece: () => Score, pass: () => void, rendered: () => Promise<void>): Promise<void> {
    try {
      await this.makeReady(before, piece)
      const gates = (this.gates ??= new Gates(this.context, this.master))
      gates.close()
      await this.until(this.context.currentTime + GATE_SEC)
      try {
        pass()
        await rendered()
      } finally {
        await this.until(this.context.currentTime + TAKEN_IN_SEC)
        if (!this.disposed) gates.open()
      }
    } finally {
      this.waiting.clear()
    }
  }

  /**
   * Makes the strips the piece asks for that the graph has not, one after the
   * other, and waits until each runs: started all at once they would take the
   * audio thread's time from what plays. What cannot be made is left to the
   * renderer, which says so.
   */
  private async makeReady(before: Score, piece: () => Score): Promise<void> {
    const was = laidOf(before)
    // Another desk may be picked meanwhile. It is made as well, and after a few the graph takes what there is.
    for (let round = 0; round < 3; round++) {
      const score = piece()
      for (const { owner, device } of laidDevices(score)) {
        const seat = `${device.deviceId}/${seatOf(device.params)}`
        const create = this.make.get(device.deviceId)
        if (!create || was.get(owner) === device.deviceId || this.waiting.has(seat)) continue
        try {
          const made = await create(this.context, { params: { ...device.params } })
          this.waiting.put(seat, made)
          await whenRunning(made, this.timers)
        } catch {
          return
        }
        if (this.disposed) return
      }
      if (sameDesks(score, piece())) return
    }
  }

  /** Waits for the context's clock, unless it stands still. A machine that is short of time has a slow one. */
  private async until(time: number): Promise<void> {
    let moved = Date.now()
    let last = this.context.currentTime
    while (last < time && Date.now() - moved < STILL_FOR_MS && !this.disposed) {
      await new Promise<void>((resolve) => void this.timers.setTimeout(resolve, 3))
      const now = this.context.currentTime
      if (now > last) moved = Date.now()
      last = now
    }
  }

  dispose(): void {
    this.disposed = true
    this.waiting.clear()
    this.gates?.dispose()
    this.gates = null
  }
}

function sameDesks(one: Score, other: Score): boolean {
  if (one === other) return true
  const [first, second] = [laidOf(one), laidOf(other)]
  return first.size === second.size && [...first].every(([owner, desk]) => second.get(owner) === desk)
}

/** The descriptors that were made here: a render is handed the registry of the engine that plays, and leaves them as they are. */
const SEAMED = new WeakSet<DeviceDescriptor>()

/** The piece as the renderer is shown it: as it is, but for a change `hold` takes, which it is told of when that lets it pass. */
class HeldDocument extends ScoreDocument {
  private shown: Score | null = null
  /** Another piece that was opened meanwhile. */
  private told: ScoreChange | null = null
  private last: Score

  constructor(
    private readonly piece: ScoreDocument,
    private readonly hold: (before: Score, after: Score, pass: () => void) => boolean,
  ) {
    super(piece.score)
    this.last = piece.score
  }

  override get score(): Score {
    return this.shown ?? this.piece?.score ?? super.score
  }

  override onChange(listener: (change: ScoreChange) => void): () => void {
    return this.piece.onChange((change) => {
      // One is held already: what comes meanwhile is in what it lets pass, and another piece is told of as one.
      if (this.shown) {
        if (change.kind === 'load') this.told = change
        return
      }
      const before = this.last
      const after = this.piece.score
      this.last = after
      if (change.kind !== 'load') {
        const held = this.hold(before, after, () => {
          this.shown = null
          this.last = this.piece.score
          listener(this.told ?? change)
        })
        if (held) {
          this.shown = before
          this.told = null
          return
        }
      }
      listener(change)
    })
  }
}
