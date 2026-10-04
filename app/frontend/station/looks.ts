// What a remote draws of a sound it never hears: its waveform, what kind of
// sound it is, how long it is. A remote decodes nothing, so a stroke there
// would be a bare block; the main station, which has decoded every sound it
// plays, says what each one looks like.
//
// A look is one small message for one sound: the waveform's buckets as a byte
// each, in base64 (under 1.5 kB for the 512 buckets the engine keeps), the
// kind and the length. Only the sounds of the piece are said, and of those
// only the ones the main station has decoded.
//
// The main station says a look to all when a sound of the piece gets one: it
// finished decoding, or a sound decoded long ago was taken into the piece. To
// a remote that has not been told the looks of the piece on the socket it is
// on, it says every one, to that remote alone. It finds such a remote by its
// `need` and its `beat`: a station that has just entered control mode, a
// remote whose line was down (what was said to all meanwhile never reached
// it), a remote that stayed while the main station's page loaded again. A
// remote that was told has heard every look said since, so what it asks and
// beats after that brings nothing. When a deploy drops every station's line,
// each remote is sent each look once more and no more.
//
// With no remote following nothing is said and nothing is owed: a remote that
// attaches is told every look as it then stands. While the line is down
// nothing is said either, and what became ready meanwhile is said when the
// line is back.
//
// Looks are not numbered and the piece is. A look can reach a remote before
// the entry that brings its sound, and to a remote that attaches every look
// comes before the piece, which takes a moment to open. So a remote keeps
// each look its main station says and shows the ones whose sound its piece
// has. A look says which epoch of the piece it was said for: when the piece a
// remote holds is of another epoch (the main station put another piece in its
// place, or its page loaded again), the remote forgets the looks of every
// other, and the main station says the new piece's.
//
// A remote keeps what it shows in a store outside React (`value-store.ts`),
// under the ids and in the shape the page keeps the looks of the sounds it
// decoded itself. Of what the main station worked out of a sound a look
// carries the kind alone: a remote has no hits and no tempo for it.

import type { SoundKind, WaveformPeaks } from '@kieranklaassen/live-mix'

import { sampleSourceId } from '@/audio/arrangement-score'
import type { SoundLook } from '@/audio/sound-look'
import { createValueStore, type ReadableValue } from '@/pages/live/value-store'
import type { Arrival, Look, Wire } from './wire'

// A waveform on the line ---------------------------------------------------------

/**
 * The steps a bucket's byte counts each way from silence: 255 from -1 to 1.
 * Silence is a step itself, and so is full scale each way.
 */
const BUCKET_STEPS = 127

/** `btoa` takes text with one character per byte. */
function toBase64(bytes: Uint8Array): string {
  let binary = ''
  // In pieces: a long waveform is more arguments than one call takes.
  for (let at = 0; at < bytes.length; at += 0x8000) binary += String.fromCharCode(...bytes.subarray(at, at + 0x8000))
  return btoa(binary)
}

function fromBase64(text: string): Uint8Array<ArrayBuffer> {
  const binary = atob(text)
  const bytes = new Uint8Array(binary.length)
  for (let at = 0; at < binary.length; at += 1) bytes[at] = binary.charCodeAt(at)
  return bytes
}

/** The step nearest a sample. One past full scale is drawn at full scale. */
function stepOf(value: number): number {
  return Math.round(Math.max(-1, Math.min(1, value)) * BUCKET_STEPS)
}

/** A waveform for the line: every bucket's lowest, then every bucket's highest, a signed byte each, in base64. Empty for none. */
function packBuckets(peaks: WaveformPeaks | null): string {
  if (!peaks) return ''
  const count = Math.min(peaks.min.length, peaks.max.length)
  const bytes = new Int8Array(count * 2)
  for (let bucket = 0; bucket < count; bucket += 1) {
    bytes[bucket] = stepOf(peaks.min[bucket])
    bytes[count + bucket] = stepOf(peaks.max[bucket])
  }
  return toBase64(new Uint8Array(bytes.buffer))
}

/** The waveform `packBuckets` was given, each bucket to within a step. Null for none, and for what is not one. */
function unpackBuckets(text: string): WaveformPeaks | null {
  let bytes: Int8Array
  try {
    bytes = new Int8Array(fromBase64(text).buffer)
  } catch {
    return null
  }
  if (bytes.length === 0 || bytes.length % 2 !== 0) return null
  const count = bytes.length / 2
  const min = new Float32Array(count)
  const max = new Float32Array(count)
  for (let bucket = 0; bucket < count; bucket += 1) {
    min[bucket] = Math.max(-1, bytes[bucket] / BUCKET_STEPS)
    max[bucket] = Math.max(-1, bytes[count + bucket] / BUCKET_STEPS)
  }
  return { min, max }
}

/** The kinds of sound this build draws. A kind a later build says is none of them, and is drawn as no kind. */
const KINDS = { texture: true, pad: true, drone: true, oneshot: true, melodic: true, beat: true } satisfies Record<SoundKind, true>

function kindOf(soundKind: string): SoundKind | null {
  return Object.prototype.hasOwnProperty.call(KINDS, soundKind) ? (soundKind as SoundKind) : null
}

// The main station's side -----------------------------------------------------------

/** A sound of the piece that the main station has decoded, and what it looks like. */
export interface PieceSound {
  /** The sound's id as the page has it. Its source in the piece goes by it (`sampleSourceId`). */
  sampleId: number
  look: SoundLook
}

export interface MainLooksOptions {
  wire: Wire
  /** This station's id. */
  station: string
  /** The epoch the piece is in (the publisher's `epoch`). */
  epoch: () => string
  /**
   * Every sound the piece has that this station has decoded: its sounds and
   * the variants its strokes play, each with its look. A sound that is decoded
   * and not in the piece is not among them, and neither is one still decoding.
   */
  sounds: () => Iterable<PieceSound>
  /**
   * Calls `listener` when what `sounds` answers may have changed: a sound
   * finished decoding, or the piece changed (the arrangement's `onChange`).
   * As often as it likes: a look that says what it said is not said again.
   */
  watch: (listener: () => void) => () => void
  /** Whether any remote follows this station. Nothing is said to all while none does. Always, when left out. */
  followed?: () => boolean
}

/** A sound's look as it stands in this epoch. */
interface Said {
  /** The waveform the message was made from: the same one makes the same bytes. */
  peaks: WaveformPeaks | null
  message: Look
}

/** A remote that was told every look: the socket it was on then, and the epoch the looks were of. */
interface Told {
  sock: string
  epoch: string
}

/** The main station's side: says what the sounds of its piece look like to the remotes that follow it. */
export class MainLooks {
  private readonly options: MainLooksOptions
  /** The epoch the looks in `said` are of. */
  private epoch = ''
  /** Each sound's look as it stands: what a remote that was told has been told, all but the ones owed. */
  private readonly said = new Map<number, Said>()
  /** The sounds whose look is still to be said to all. */
  private readonly owed = new Set<number>()
  /**
   * True from a new epoch on, for as long as every look of it has been said
   * to all or is owed: a remote told the looks of the piece before then needs
   * no more than what is said to all.
   */
  private whole = false
  private readonly told = new Map<string, Told>()
  /** Whether what changed is still to be looked at, at the end of this turn. */
  private due = false
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: MainLooksOptions) {
    this.options = options
    this.stops = [
      options.wire.onMessage((arrival) => this.read(arrival)),
      options.watch(() => this.soon()),
      // The line is back: what became ready while it was down has not been said.
      options.wire.line.onChange(() => this.soon()),
    ]
  }

  /** Lets go of the wire. Nothing is said after this. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
  }

  private read({ from, sock, body }: Arrival): void {
    if (this.closed || from === this.options.station) return
    // A remote asks for the piece, or beats holding one. One that beats with no piece yet asks for it next.
    const follows = body.kind === 'need' || (body.kind === 'beat' && typeof body.epoch === 'string')
    if (!follows || this.options.wire.line.status !== 'on') return
    this.turn()
    const was = this.told.get(from)
    // A `need` that names no piece is a station that has just entered control mode: it holds no look either.
    const anew = body.kind === 'need' && body.epoch === null
    // Told the looks of this piece on the socket it is on, it has heard every one said since.
    if (!anew && was?.sock === sock && was.epoch === this.epoch) return
    const others = this.told.size > (was ? 1 : 0)
    this.told.set(from, { sock, epoch: this.epoch })
    for (const { sampleId, look } of this.options.sounds()) {
      const { message, news } = this.word(sampleId, look)
      this.options.wire.send(message, from)
      // The remotes told before this one have not heard it.
      if (news && others) this.owed.add(sampleId)
    }
    if (this.owed.size > 0) this.soon()
  }

  /**
   * Looks at what changed once this turn is over. By then the publisher has
   * given a piece put in place its epoch, whichever of the two heard of it
   * first, and a turn that changes the piece many times is looked at once.
   */
  private soon(): void {
    if (this.due || this.closed) return
    this.due = true
    queueMicrotask(() => {
      this.due = false
      this.changed()
    })
  }

  /** Says to all each look that says something it did not say before in this epoch. */
  private changed(): void {
    if (this.closed) return
    this.turn()
    for (const { sampleId, look } of this.options.sounds()) {
      if (this.word(sampleId, look).news) this.owed.add(sampleId)
    }
    if (!(this.options.followed?.() ?? true)) {
      // Nobody to say it to, and nothing owed: a remote that attaches is told every look as it then stands.
      this.owed.clear()
      this.whole = false
      return
    }
    if (this.options.wire.line.status !== 'on') return
    for (const sampleId of this.owed) {
      const said = this.said.get(sampleId)
      if (said) this.options.wire.send(said.message)
    }
    this.owed.clear()
    if (!this.whole) return
    // Every look of the new piece has now been said to all: a remote on the line has heard them.
    this.whole = false
    for (const remote of this.told.values()) remote.epoch = this.epoch
  }

  /** Reads the piece's epoch. Of a piece in another than the looks held were said for, nothing has been said yet. */
  private turn(): void {
    const epoch = this.options.epoch()
    if (epoch === this.epoch) return
    this.epoch = epoch
    this.said.clear()
    this.owed.clear()
    this.whole = true
  }

  /** A sound's look as it is said in this epoch, and whether it says anything that was not said before. */
  private word(sampleId: number, look: SoundLook): { message: Look; news: boolean } {
    const was = this.said.get(sampleId)
    const soundKind = look.analysis?.kind ?? ''
    const seconds = look.durationSec
    const buckets = was && was.peaks === look.peaks ? was.message.buckets : packBuckets(look.peaks)
    if (was && was.message.buckets === buckets && was.message.soundKind === soundKind && was.message.seconds === seconds) {
      // Decoded again, and the same to look at.
      was.peaks = look.peaks
      return { message: was.message, news: false }
    }
    const message: Look = { kind: 'look', epoch: this.epoch, id: sampleSourceId(sampleId), soundKind, seconds, buckets }
    this.said.set(sampleId, { peaks: look.peaks, message })
    return { message, news: true }
  }
}

// A remote's side -------------------------------------------------------------------

export interface RemoteLooksOptions {
  wire: Wire
  /** The id of the main station this remote is with; null while there is none. Only what that station says is heard. */
  main: () => string | null
  /** Whether the piece on this page has the sound: as one of its sounds, or as a variant a stroke plays. */
  has: (sampleId: number) => boolean
  /** The epoch of the piece held here (the follower's `holds`); null while none is held. */
  epoch: () => string | null
  /** Calls `listener` when the piece on this page may have changed (the arrangement's `onChange`). */
  watch: (listener: () => void) => () => void
}

/** A look as it was heard, and what it was read as. */
interface Heard {
  message: Pick<Look, 'soundKind' | 'seconds' | 'buckets'>
  look: SoundLook
}

/**
 * A remote's side: the looks its main station has said of the sounds of the
 * piece held here. Made no later than the follower, in the same turn: the
 * looks are sent in answer to the follower's first word.
 */
export class RemoteLooks {
  /**
   * What each sound of the piece looks like, by the sound's id as the page
   * has it: the looks said for the piece held here, of the sounds it has. The
   * same map for as long as it shows the same, and each look the same value
   * for as long as it says the same.
   */
  readonly looks: ReadableValue<ReadonlyMap<number, SoundLook>>

  private readonly options: RemoteLooksOptions
  private readonly shown = createValueStore<ReadonlyMap<number, SoundLook>>(new Map())
  /** Every look heard, by the epoch it was said for and then by its sound. */
  private readonly heard = new Map<string, Map<number, Heard>>()
  /** The epoch of the piece held when the looks were last gone through. */
  private epoch: string | null = null
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: RemoteLooksOptions) {
    this.options = options
    this.looks = this.shown
    this.stops = [options.wire.onMessage((arrival) => this.read(arrival)), options.watch(() => this.show())]
  }

  /** Lets go of the wire and the piece. The store keeps what it shows. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
  }

  private read({ from, body }: Arrival): void {
    if (this.closed || body.kind !== 'look' || from !== this.options.main()) return
    const { epoch, id, seconds } = body
    const sampleId = Number(id)
    if (typeof epoch !== 'string' || typeof id !== 'string' || !Number.isSafeInteger(sampleId) || sampleSourceId(sampleId) !== id) return
    if (typeof seconds !== 'number' || !Number.isFinite(seconds) || seconds < 0) return
    const soundKind = typeof body.soundKind === 'string' ? body.soundKind : ''
    const buckets = typeof body.buckets === 'string' ? body.buckets : ''
    let said = this.heard.get(epoch)
    if (!said) this.heard.set(epoch, (said = new Map()))
    const was = said.get(sampleId)?.message
    // Said again as it was, as after a line that was down: the look held stays the value it is.
    if (was && was.buckets === buckets && was.soundKind === soundKind && was.seconds === seconds) return
    const kind = kindOf(soundKind)
    said.set(sampleId, {
      message: { soundKind, seconds, buckets },
      look: {
        peaks: unpackBuckets(buckets),
        analysis: kind && { kind, onsetsSec: [], tempo: null, loop: false },
        durationSec: seconds,
      },
    })
    this.show()
  }

  /**
   * Goes through the looks heard: those said for the piece held here whose
   * sound that piece has are shown. A look for a sound it has not is kept out
   * of sight, since the entry that brings the sound may still be on its way.
   * Once the piece held is of another epoch, the looks of every other are
   * forgotten.
   */
  private show(): void {
    if (this.closed) return
    const epoch = this.options.epoch()
    if (epoch !== this.epoch) {
      this.epoch = epoch
      // While no piece is held, the looks of the one on its way are kept for it.
      if (epoch !== null) for (const other of [...this.heard.keys()]) if (other !== epoch) this.heard.delete(other)
    }
    const next = new Map<number, SoundLook>()
    for (const [sampleId, { look }] of (epoch === null ? null : this.heard.get(epoch)) ?? []) {
      if (this.options.has(sampleId)) next.set(sampleId, look)
    }
    const shown = this.shown.get()
    if (next.size === shown.size && [...next].every(([sampleId, look]) => shown.get(sampleId) === look)) return
    this.shown.set(next)
  }
}
