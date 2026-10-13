// AudioWorklet capture for recording takes: while recording, copies its input
// into chunks and posts each one with the render frame it starts on, so the
// main thread can place every sample on the audio clock. A sink: its output
// is silence.
//
// Runs in the AudioWorkletGlobalScope: keep it free of runtime imports so it
// works both as a dev-served module and a bundled worker chunk. A full chunk
// is handed over whole and the next one allocated then, once per chunk, as
// the library's own recorder does.

import type { TakeRecorderHostMessage, TakeRecorderMessage } from './take-recorder'

// Duplicated from take-recorder.ts on purpose: a value import would pull that
// module into the worklet bundle.
const TAKE_RECORDER_PROCESSOR_NAME = 'ambient-take-recorder'
const DEFAULT_CHUNK_FRAMES = 2048

class TakeRecorderProcessor extends AudioWorkletProcessor {
  private readonly channelCount: number
  private readonly chunkFrames: number
  private chunk: Float32Array[]
  private chunkStart = 0
  private filled = 0
  private recording = false
  private ended = false

  constructor(options?: AudioWorkletNodeOptions) {
    super(options)
    const settings = (options?.processorOptions ?? {}) as {
      channelCount?: number
      chunkFrames?: number
    }
    this.channelCount = Math.max(1, settings.channelCount ?? 2)
    this.chunkFrames = Math.max(128, settings.chunkFrames ?? DEFAULT_CHUNK_FRAMES)
    this.chunk = this.allocate()
    this.port.onmessage = (event: MessageEvent<TakeRecorderMessage>) => {
      switch (event.data.type) {
        case 'start':
          this.recording = true
          break
        case 'flush':
          this.post()
          this.reply({ type: 'flushed', id: event.data.id, frame: currentFrame })
          break
        case 'stop':
          this.recording = false
          this.post()
          this.reply({ type: 'flushed', id: event.data.id, frame: currentFrame })
          break
        case 'end':
          this.recording = false
          this.ended = true
          break
        default: {
          const unhandled: never = event.data
          throw new Error(`Unhandled take recorder message: ${JSON.stringify(unhandled)}`)
        }
      }
    }
  }

  private allocate(): Float32Array[] {
    return Array.from({ length: this.channelCount }, () => new Float32Array(this.chunkFrames))
  }

  private reply(message: TakeRecorderHostMessage, transfer: Transferable[] = []): void {
    this.port.postMessage(message, transfer)
  }

  /** Hands what has been captured so far to the main thread. */
  private post(): void {
    if (this.filled === 0) return
    const full = this.filled === this.chunkFrames
    const channels = full ? this.chunk : this.chunk.map((channel) => channel.slice(0, this.filled))
    if (full) this.chunk = this.allocate()
    this.reply(
      { type: 'chunk', startFrame: this.chunkStart, channels },
      channels.map((channel) => channel.buffer),
    )
    this.filled = 0
  }

  process(inputs: Float32Array[][], outputs: Float32Array[][]): boolean {
    // Ended, it asks not to be run again: a recorder that was let go of costs the audio thread nothing.
    if (!this.recording) return !this.ended
    // A disconnected input arrives as an empty array; time still advances by
    // one render quantum (the output's length), captured as silence.
    const input = inputs[0]
    const block = outputs[0]?.[0]?.length ?? input?.[0]?.length ?? 128
    let read = 0
    while (read < block) {
      if (this.filled === 0) this.chunkStart = currentFrame + read
      const count = Math.min(block - read, this.chunkFrames - this.filled)
      for (let channel = 0; channel < this.channelCount; channel += 1) {
        // A one-channel input is taken for both sides.
        const source = input?.[Math.min(channel, input.length - 1)]
        const target = this.chunk[channel]!
        if (source) target.set(source.subarray(read, read + count), this.filled)
        else target.fill(0, this.filled, this.filled + count)
      }
      this.filled += count
      read += count
      if (this.filled === this.chunkFrames) this.post()
    }
    return true
  }
}

registerProcessor(TAKE_RECORDER_PROCESSOR_NAME, TakeRecorderProcessor)
