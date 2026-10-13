// Captures a node's signal for recording takes, with every sample placed on
// the audio clock: the worklet (take-recorder-processor.ts) posts its input in
// chunks, each with the render frame it starts on, and this keeps them so any
// stretch of frames can be cut out while the recording runs on. A tap: the
// recorder connects from its source and never sits in the path that is heard.
//
// Frames here are the context's own (`currentFrame`, which is `currentTime`
// times the sample rate), so a moment on the timeline can be turned into a
// frame and back without drift.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { ensureProcessor, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import processorUrl from './take-recorder-processor?worker&url'

/** Registered name of the capture processor (take-recorder-processor.ts). */
export const TAKE_RECORDER_PROCESSOR_NAME = 'ambient-take-recorder'
/** Frames per chunk: about 43 ms at 48 kHz, so the stroke being recorded draws smoothly. */
export const TAKE_CHUNK_FRAMES = 2048
/** How long the worklet gets to answer a flush before the recorder gives up on it. */
export const TAKE_FLUSH_TIMEOUT_MS = 2000

export type TakeRecorderMessage =
  | { type: 'start' }
  | { type: 'flush'; id: number }
  | { type: 'stop'; id: number }
  /** The recorder is done with: the processor ends, so the audio thread stops running it. */
  | { type: 'end' }

export type TakeRecorderHostMessage =
  | { type: 'chunk'; startFrame: number; channels: Float32Array[] }
  /** Every frame before `frame` has been posted. */
  | { type: 'flushed'; id: number; frame: number }

/** A run of captured frames. */
export interface TakeChunk {
  startFrame: number
  channels: Float32Array[]
}

export interface TakeRecorderOptions {
  channelCount?: number
  chunkFrames?: number
  /** Test seams: build worklet nodes elsewhere, load the processor from elsewhere. */
  createNode?: WorkletNodeFactory
  processorUrl?: string
}

const defaultCreateNode: WorkletNodeFactory = (context, name, options) =>
  new AudioWorkletNode(context, name, options)

export class TakeRecorder {
  readonly node: AudioWorkletNode
  readonly channelCount: number
  readonly sampleRate: number
  private chunks: TakeChunk[] = []
  private source: AudioNode | null = null
  private recordingValue = false
  private nextFlush = 0
  private readonly flushes = new Map<
    number,
    { done: (frame: number) => void; timer: ReturnType<typeof setTimeout> }
  >()
  private readonly listeners = new Set<(chunk: TakeChunk) => void>()

  private constructor(context: BaseAudioContext, node: AudioWorkletNode, channelCount: number) {
    this.node = node
    this.channelCount = channelCount
    this.sampleRate = context.sampleRate
    node.port.onmessage = (event: MessageEvent<TakeRecorderHostMessage>) => {
      const message = event.data
      if (message.type === 'chunk') {
        // After a `start` nothing of the recording before it is wanted.
        if (!this.recordingValue && this.flushes.size === 0) return
        const chunk = { startFrame: message.startFrame, channels: message.channels }
        this.chunks.push(chunk)
        for (const listener of [...this.listeners]) listener(chunk)
        return
      }
      this.flushes.get(message.id)?.done(message.frame)
    }
  }

  static async create(
    context: BaseAudioContext,
    options: TakeRecorderOptions = {},
  ): Promise<TakeRecorder> {
    await ensureProcessor(context, options.processorUrl ?? processorUrl)
    const channelCount = options.channelCount ?? 2
    const node = (options.createNode ?? defaultCreateNode)(context, TAKE_RECORDER_PROCESSOR_NAME, {
      numberOfInputs: 1,
      numberOfOutputs: 0,
      channelCount,
      channelCountMode: 'explicit',
      channelInterpretation: 'speakers',
      processorOptions: { channelCount, chunkFrames: options.chunkFrames ?? TAKE_CHUNK_FRAMES },
    })
    return new TakeRecorder(context, node, channelCount)
  }

  /** Listen to `source` in place of whatever was being listened to. */
  connect(source: AudioNode): void {
    if (this.source === source) return
    this.disconnect()
    this.source = source
    source.connect(this.node)
  }

  disconnect(): void {
    if (!this.source) return
    try {
      this.source.disconnect(this.node)
    } catch {
      // Already unwired by whoever owns the source.
    }
    this.source = null
  }

  get recording(): boolean {
    return this.recordingValue
  }

  /** Begin capturing with the next render quantum; what an earlier recording left is dropped. */
  start(): void {
    this.chunks = []
    this.recordingValue = true
    this.post({ type: 'start' })
  }

  /**
   * Resolves once every frame captured so far is in hand, with the frame the
   * capture has reached. Rejects when the audio thread does not answer.
   */
  flush(): Promise<number> {
    return this.ask('flush')
  }

  /** Stop capturing; resolves like `flush`, with the frame the recording ended on. */
  async stop(): Promise<number> {
    if (!this.recordingValue) return this.endFrame
    const asked = this.ask('stop')
    this.recordingValue = false
    return asked
  }

  /** The first frame in hand, or null before any has arrived. */
  get firstFrame(): number | null {
    return this.chunks[0]?.startFrame ?? null
  }

  /** One past the last frame in hand; 0 before any has arrived. */
  get endFrame(): number {
    const last = this.chunks[this.chunks.length - 1]
    return last ? last.startFrame + last.channels[0]!.length : 0
  }

  /** A copy of frames `from` up to `to`; whatever was not captured reads as silence. */
  slice(from: number, to: number): Float32Array[] {
    const frames = Math.max(0, Math.round(to) - Math.round(from))
    const start = Math.round(from)
    const out = Array.from({ length: this.channelCount }, () => new Float32Array(frames))
    for (const chunk of this.chunks) {
      const length = chunk.channels[0]!.length
      const begin = Math.max(start, chunk.startFrame)
      const end = Math.min(start + frames, chunk.startFrame + length)
      if (end <= begin) continue
      for (let channel = 0; channel < this.channelCount; channel += 1) {
        const source = chunk.channels[Math.min(channel, chunk.channels.length - 1)]!
        out[channel]!.set(
          source.subarray(begin - chunk.startFrame, end - chunk.startFrame),
          begin - start,
        )
      }
    }
    return out
  }

  /** Let go of the chunks that end at or before `frame`: they have been cut into a take. */
  release(frame: number): void {
    this.chunks = this.chunks.filter(
      (chunk) => chunk.startFrame + chunk.channels[0]!.length > frame,
    )
  }

  /** Called with every chunk as it arrives. */
  onChunk(listener: (chunk: TakeChunk) => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  dispose(): void {
    this.disconnect()
    this.recordingValue = false
    this.chunks = []
    this.listeners.clear()
    for (const { timer } of this.flushes.values()) clearTimeout(timer)
    this.flushes.clear()
    this.node.port.onmessage = null
    try {
      // A processor is run for as long as it asks to be, heard or not: this one is told it may end.
      this.post({ type: 'end' })
      this.node.disconnect()
    } catch {
      // The context may already be closed.
    }
  }

  private ask(type: 'flush' | 'stop'): Promise<number> {
    const id = this.nextFlush++
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.flushes.delete(id)
        reject(new Error('The recorder stopped answering.'))
      }, TAKE_FLUSH_TIMEOUT_MS)
      const done = (frame: number): void => {
        clearTimeout(timer)
        this.flushes.delete(id)
        resolve(frame)
      }
      this.flushes.set(id, { done, timer })
      this.post({ type, id })
    })
  }

  private post(message: TakeRecorderMessage): void {
    this.node.port.postMessage(message)
  }
}
