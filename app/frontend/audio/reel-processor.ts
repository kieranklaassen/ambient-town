// AudioWorklet head of a reel (reel.ts): reads the sound it was loaded with
// at a place that a motor moves (a speed that glides and wobbles, either
// way) or a hand moves (it chases a target), and posts where it stood at the
// start of each block, so the pass can be read again offline exactly as it
// was heard.
//
// Runs in the AudioWorkletGlobalScope: keep it free of runtime imports so it
// works both as a dev-served module and a bundled worker chunk. The reading
// rule is `readReelBlock` of reel.ts, written out again here; a test holds
// the two to the same numbers.

import type { ReelHostMessage, ReelMessage } from './reel'

// Duplicated from reel.ts on purpose: a value import would pull that module
// into the worklet bundle.
const REEL_PROCESSOR_NAME = 'ambient-reel'
const REEL_STILL = 0.02
const REEL_GLIDE_SEC = 0.08
const REEL_FOLLOW_SEC = 0.03
const REEL_WOW_HZ = 0.6
const REEL_WOW_DEPTH = 0.03
const REEL_FLUTTER_HZ = 6.3
const REEL_FLUTTER_DEPTH = 0.006
const REEL_PATH_BLOCKS = 8

class ReelProcessor extends AudioWorkletProcessor {
  private reel: Float32Array[] = []
  private loop = true
  // 'motor' runs at a speed, 'hand' chases a target, 'ending' stands still for one last block, null is at rest.
  private mode: 'motor' | 'hand' | 'ending' | null = null
  private run = 0
  private position = 0
  private speed = 1
  private speedTarget = 1
  private wobble = 0
  private target = 0
  // Where the hand is taken to be: the target, smoothed once, so that the steps a pointer comes in are not heard as a buzz in the speed.
  private aim = 0
  private gain = 0
  private wow = 0
  private flutter = 0
  // The pass in hand: block starts not yet handed over, and the frame the first of them began on.
  private path = new Float64Array(REEL_PATH_BLOCKS)
  private filled = 0
  private pathFrame = 0
  private stopId: number | null = null

  constructor(options?: AudioWorkletNodeOptions) {
    super(options)
    this.port.onmessage = (event: MessageEvent<ReelMessage>) => {
      const message = event.data
      switch (message.type) {
        case 'load':
          this.reel = message.channels
          this.loop = message.loop
          break
        case 'play':
          this.begin(message.run, message.at)
          this.mode = 'motor'
          this.speed = message.speed
          this.speedTarget = message.speed
          this.wobble = message.wobble
          break
        case 'follow':
          this.begin(message.run, message.at)
          this.mode = 'hand'
          this.target = message.at
          this.aim = message.at
          break
        case 'set':
          if (message.speed !== undefined) this.speedTarget = message.speed
          if (message.wobble !== undefined) this.wobble = message.wobble
          if (message.target !== undefined) this.target = message.target
          break
        case 'stop':
          if (this.mode === null) this.reply({ type: 'stopped', id: message.id, run: this.run, end: this.position, frame: currentFrame })
          else {
            this.mode = 'ending'
            this.stopId = message.id
          }
          break
        default: {
          const unhandled: never = message
          throw new Error(`Unhandled reel message: ${JSON.stringify(unhandled)}`)
        }
      }
    }
  }

  /** A new pass: what was left of the last one is handed over first. */
  private begin(run: number, at: number): void {
    this.post()
    this.run = run
    this.position = at
    this.gain = 0
    this.stopId = null
  }

  private reply(message: ReelHostMessage, transfer: Transferable[] = []): void {
    this.port.postMessage(message, transfer)
  }

  private post(): void {
    if (this.filled === 0) return
    const positions = this.path.slice(0, this.filled)
    this.reply({ type: 'path', run: this.run, frame: this.pathFrame, positions }, [positions.buffer])
    this.filled = 0
  }

  /** How far the head goes in a block of `frames`. */
  private step(frames: number): number {
    if (this.mode === 'motor') {
      this.speed += (this.speedTarget - this.speed) * (1 - Math.exp(-frames / (sampleRate * REEL_GLIDE_SEC)))
      this.wow += (2 * Math.PI * REEL_WOW_HZ * frames) / sampleRate
      this.flutter += (2 * Math.PI * REEL_FLUTTER_HZ * frames) / sampleRate
      const sway = 1 + this.wobble * (REEL_WOW_DEPTH * Math.sin(this.wow) + REEL_FLUTTER_DEPTH * Math.sin(this.flutter))
      return this.speed * sway * frames
    }
    if (this.mode === 'hand') {
      // Two stages: the aim chases the hand, the head chases the aim.
      const share = 1 - Math.exp(-frames / (sampleRate * REEL_FOLLOW_SEC))
      this.aim += (this.target - this.aim) * share
      return (this.aim - this.position) * share
    }
    return 0
  }

  process(_inputs: Float32Array[][], outputs: Float32Array[][]): boolean {
    const outs = outputs[0]
    const frames = outs?.[0]?.length ?? 128
    if (this.mode === null || !outs) return true
    if (this.filled === 0) this.pathFrame = currentFrame
    const from = this.position
    const to = from + this.step(frames)
    const fast = Math.abs(to - from) / frames / REEL_STILL
    const gainTo = fast >= 1 ? 1 : fast
    const gainFrom = this.gain
    const length = this.reel[0]?.length ?? 0
    for (let channel = 0; channel < outs.length; channel += 1) {
      const out = outs[channel]!
      const source = this.reel[Math.min(channel, this.reel.length - 1)]
      if (!source || length === 0 || (gainFrom === 0 && gainTo === 0)) continue
      for (let index = 0; index < frames; index += 1) {
        const share = index / frames
        let place = from + (to - from) * share
        let value = 0
        if (this.loop) {
          place %= length
          if (place < 0) place += length
        }
        if (this.loop || (place >= 0 && place <= length - 1)) {
          const whole = Math.floor(place)
          const next = whole + 1 < length ? whole + 1 : this.loop ? 0 : whole
          const part = place - whole
          value = source[whole]! * (1 - part) + source[next]! * part
        }
        out[index] = value * (gainFrom + (gainTo - gainFrom) * share)
      }
    }
    this.path[this.filled] = from
    this.filled += 1
    this.position = to
    this.gain = gainTo
    if (this.mode === 'ending') {
      // The head stood still for this block and its level fell away across it: the pass is whole.
      this.mode = null
      this.post()
      this.reply({ type: 'stopped', id: this.stopId ?? -1, run: this.run, end: this.position, frame: currentFrame + frames })
      this.stopId = null
    } else if (this.filled === REEL_PATH_BLOCKS) this.post()
    return true
  }
}

registerProcessor(REEL_PROCESSOR_NAME, ReelProcessor)
