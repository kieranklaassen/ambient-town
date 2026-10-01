// Which channels of the capture device the live input plays, and where.
//
// An audio interface hands the browser its first two inputs as left and
// right. A stereo source (a piano's pair of microphones, a keyboard's two
// outputs) wants them as they are. One microphone on input 1 arrives on the
// left only and wants to sit in the middle, so `left` and `right` take one
// input and play it from both sides, and `mono` sums the pair.
//
//   source → entry (2 channels) ─────────────────────────────→ output   stereo
//                 └→ splitter → 4 gains (the matrix) → merger ─┘         any other mode
//
// The matrix is built the first time a mode other than stereo is asked for;
// from then on every mode runs through it, and a change of mode is a ramp of
// its four gains, so it does not click.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

export type InputMode = 'stereo' | 'mono' | 'left' | 'right'

export const INPUT_MODES: readonly InputMode[] = ['stereo', 'mono', 'left', 'right']

export function isInputMode(value: unknown): value is InputMode {
  return typeof value === 'string' && (INPUT_MODES as readonly string[]).includes(value)
}

/** How much of each input reaches each side. */
export interface InputMatrix {
  leftToLeft: number
  leftToRight: number
  rightToLeft: number
  rightToRight: number
}

export function inputMatrix(mode: InputMode): InputMatrix {
  switch (mode) {
    case 'stereo':
      return { leftToLeft: 1, leftToRight: 0, rightToLeft: 0, rightToRight: 1 }
    case 'mono':
      // Half of each, so a source on both inputs keeps its level.
      return { leftToLeft: 0.5, leftToRight: 0.5, rightToLeft: 0.5, rightToRight: 0.5 }
    case 'left':
      return { leftToLeft: 1, leftToRight: 1, rightToLeft: 0, rightToRight: 0 }
    case 'right':
      return { leftToLeft: 0, leftToRight: 0, rightToLeft: 1, rightToRight: 1 }
  }
}

/** How fast the matrix moves to a new mode. */
export const INPUT_MODE_RAMP_SEC = 0.005

interface Matrix {
  splitter: ChannelSplitterNode
  merger: ChannelMergerNode
  gains: Record<keyof InputMatrix, GainNode>
}

const CELLS: readonly { cell: keyof InputMatrix; from: number; to: number }[] = [
  { cell: 'leftToLeft', from: 0, to: 0 },
  { cell: 'leftToRight', from: 0, to: 1 },
  { cell: 'rightToLeft', from: 1, to: 0 },
  { cell: 'rightToRight', from: 1, to: 1 },
]

export class InputFormat {
  /** The input as the mode shapes it: two channels, whatever the device gave. */
  readonly output: GainNode
  private readonly context: BaseAudioContext
  private readonly source: AudioNode
  private readonly entry: GainNode
  private matrix: Matrix | null = null
  private modeValue: InputMode = 'stereo'

  constructor(context: BaseAudioContext, source: AudioNode, mode: InputMode = 'stereo') {
    this.context = context
    this.source = source
    // A device with one channel plays from both sides, one with more than two
    // is folded down: the rest of the graph always sees a pair.
    this.entry = context.createGain()
    this.entry.channelCount = 2
    this.entry.channelCountMode = 'explicit'
    this.entry.channelInterpretation = 'speakers'
    this.output = context.createGain()
    source.connect(this.entry)
    this.entry.connect(this.output)
    this.setMode(mode)
  }

  get mode(): InputMode {
    return this.modeValue
  }

  setMode(mode: InputMode): void {
    this.modeValue = mode
    if (mode === 'stereo' && !this.matrix) return
    const matrix = this.matrix ?? this.build()
    const target = inputMatrix(mode)
    const now = this.context.currentTime
    for (const { cell } of CELLS) {
      matrix.gains[cell].gain.setTargetAtTime(target[cell], now, INPUT_MODE_RAMP_SEC)
    }
  }

  dispose(): void {
    try {
      this.source.disconnect(this.entry)
    } catch {
      // Already unwired by whoever owns the source.
    }
    this.entry.disconnect()
    this.output.disconnect()
    if (!this.matrix) return
    this.matrix.splitter.disconnect()
    this.matrix.merger.disconnect()
    for (const { cell } of CELLS) this.matrix.gains[cell].disconnect()
    this.matrix = null
  }

  /** Puts the matrix in place of the straight path, set to pass the pair through. */
  private build(): Matrix {
    const context = this.context
    const splitter = context.createChannelSplitter(2)
    const merger = context.createChannelMerger(2)
    const through = inputMatrix('stereo')
    const gains = {} as Record<keyof InputMatrix, GainNode>
    for (const { cell, from, to } of CELLS) {
      const gain = context.createGain()
      gain.gain.value = through[cell]
      splitter.connect(gain, from)
      gain.connect(merger, 0, to)
      gains[cell] = gain
    }
    this.entry.disconnect(this.output)
    this.entry.connect(splitter)
    merger.connect(this.output)
    this.matrix = { splitter, merger, gains }
    return this.matrix
  }
}
