// Plays a reel (reel.ts) into the graph: the head's processor, its way out,
// and the path of the pass in hand as the processor hands it over. One pass
// at a time: `play` or `follow` begins one, `stop` ends it and answers with
// its path, which `renderReelPath` reads again offline.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { ensureProcessor, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { REEL_BLOCK, REEL_PROCESSOR_NAME, type ReelHostMessage, type ReelMessage, type ReelPass } from './reel'
import processorUrl from './reel-processor?worker&url'

/** How long the head gets to answer a stop before the player gives up on it. */
export const REEL_STOP_TIMEOUT_MS = 2000

export interface ReelPlayerOptions {
  /** Test seams: build worklet nodes elsewhere, load the processor from elsewhere. */
  createNode?: WorkletNodeFactory
  processorUrl?: string
}

const defaultCreateNode: WorkletNodeFactory = (context, name, options) => new AudioWorkletNode(context, name, options)

export class ReelPlayer {
  readonly node: AudioWorkletNode
  /** Where the head leaves for the master: its level. */
  readonly out: GainNode
  readonly sampleRate: number
  private reel: PlanarAudio | null = null
  private loop = true
  private run = 0
  private moving = false
  // The pass in hand: its block starts, in the chunks they came in, and the frame its first block began on.
  private chunks: Float64Array[] = []
  private blocks = 0
  private firstFrame: number | null = null
  // The block starts fall out of the front once there are more than this; 0 keeps them all.
  private mostBlocks = 0
  private dropped = 0
  // Where the head was last said to be, and the frame it was said on.
  private headValue = 0
  private nextStop = 0
  private readonly stops = new Map<number, { done: (end: number | null) => void; timer: ReturnType<typeof setTimeout> }>()

  private constructor(context: BaseAudioContext, node: AudioWorkletNode, destination: AudioNode) {
    this.node = node
    this.sampleRate = context.sampleRate
    this.out = context.createGain()
    node.connect(this.out)
    this.out.connect(destination)
    node.port.onmessage = (event: MessageEvent<ReelHostMessage>) => {
      const message = event.data
      if (message.run !== this.run) {
        // What an earlier pass still had to say.
        if (message.type === 'stopped') this.stops.get(message.id)?.done(null)
        return
      }
      if (message.type === 'path') {
        if (this.firstFrame === null) this.firstFrame = message.frame
        this.chunks.push(message.positions)
        this.blocks += message.positions.length
        this.headValue = message.positions[message.positions.length - 1]!
        this.trim()
        return
      }
      this.headValue = message.end
      this.stops.get(message.id)?.done(message.end)
    }
  }

  static async create(context: BaseAudioContext, destination: AudioNode, options: ReelPlayerOptions = {}): Promise<ReelPlayer> {
    await ensureProcessor(context, options.processorUrl ?? processorUrl)
    const node = (options.createNode ?? defaultCreateNode)(context, REEL_PROCESSOR_NAME, {
      numberOfInputs: 0,
      numberOfOutputs: 1,
      outputChannelCount: [2],
    })
    return new ReelPlayer(context, node, destination)
  }

  private post(message: ReelMessage): void {
    this.node.port.postMessage(message)
  }

  /** Lets the oldest of a long pass go, whole chunks at a time. */
  private trim(): void {
    if (this.mostBlocks <= 0) return
    while (this.chunks.length > 1 && this.blocks - this.chunks[0]!.length >= this.mostBlocks) {
      const gone = this.chunks.shift()!
      this.blocks -= gone.length
      this.dropped += gone.length
    }
  }

  /** The sound the head reads from here on; a pass in hand is over. */
  load(audio: PlanarAudio, loop: boolean): void {
    this.reel = audio
    this.loop = loop
    this.moving = false
    this.run += 1
    this.chunks = []
    this.blocks = 0
    this.firstFrame = null
    this.dropped = 0
    this.headValue = 0
    // A copy: the processor's own, so the page keeps the reel to read again offline.
    this.post({ type: 'load', channels: audio.channels.map((channel) => channel.slice()), loop })
  }

  get loaded(): PlanarAudio | null {
    return this.reel
  }

  /** Past either end of the reel the head comes round. */
  get loops(): boolean {
    return this.loop
  }

  /** Frames in the reel. */
  get frames(): number {
    return this.reel?.channels[0]?.length ?? 0
  }

  /** The head is moving: a pass is being played. */
  get playing(): boolean {
    return this.moving
  }

  /** Where the head was last said to be, in reel frames, as it counts them: past the end of a reel that comes round it counts on. */
  get head(): number {
    return this.headValue
  }

  /** How long the pass in hand is so far, in seconds. */
  get heldSec(): number {
    return (this.blocks * REEL_BLOCK) / this.sampleRate
  }

  private begin(maxSec: number): void {
    this.run += 1
    this.moving = true
    this.chunks = []
    this.blocks = 0
    this.firstFrame = null
    this.dropped = 0
    this.mostBlocks = maxSec > 0 ? Math.ceil((maxSec * this.sampleRate) / REEL_BLOCK) : 0
  }

  /**
   * The motor starts a new pass from `at` (reel frames), at `speed` reel
   * frames a frame (below 0 is backwards). Of a pass longer than `maxSec`
   * only the last `maxSec` is kept in hand.
   */
  play(at: number, speed: number, wobble: number, maxSec = 0): void {
    this.begin(maxSec)
    this.headValue = at
    this.post({ type: 'play', run: this.run, at, speed, wobble })
  }

  /** A hand takes the head at `at` (reel frames): a new pass, in which the head chases where `set` says the hand is. */
  follow(at: number, maxSec = 0): void {
    this.begin(maxSec)
    this.headValue = at
    this.post({ type: 'follow', run: this.run, at })
  }

  set(change: { speed?: number; wobble?: number; target?: number }): void {
    this.post({ type: 'set', ...change })
  }

  /**
   * Ends the pass: the head stands still and its sound falls away within a
   * block. Answers the pass, or null when none was being played or the audio
   * thread did not answer.
   */
  async stop(): Promise<ReelPass | null> {
    if (!this.moving) return null
    this.moving = false
    const run = this.run
    const id = this.nextStop
    this.nextStop += 1
    const end = await new Promise<number | null>((done) => {
      const timer = setTimeout(() => {
        this.stops.delete(id)
        done(null)
      }, REEL_STOP_TIMEOUT_MS)
      this.stops.set(id, {
        done: (value) => {
          clearTimeout(timer)
          this.stops.delete(id)
          done(value)
        },
        timer,
      })
      this.post({ type: 'stop', id })
    })
    if (end === null || run !== this.run || this.firstFrame === null) return null
    const positions = new Float64Array(this.blocks + 1)
    let at = 0
    for (const chunk of this.chunks) {
      positions.set(chunk, at)
      at += chunk.length
    }
    positions[at] = end
    return { positions, frame: this.firstFrame + this.dropped * REEL_BLOCK }
  }

  dispose(): void {
    for (const { done } of [...this.stops.values()]) done(null)
    this.moving = false
    this.node.port.onmessage = null
    this.node.disconnect()
    this.out.disconnect()
  }
}
