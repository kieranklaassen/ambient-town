// What the hands on one MIDI port do to the notes they play, past striking them (docs/fingers.md). A port
// is a plain keyboard until it shows that it gives each finger a channel of its own: a keyboard's notes go
// the way they always went, and its wheel and its pressure are for all of them; a controller of fingers is
// read finger by finger, and those notes are played from here.

import { type FingerAxis, type FingerEvent, type MidiMessage, MidiSplitter, MpeReader, parseMidiMessage } from '@kieranklaassen/live-mix'

import type { FingerHands } from './finger-hands'

export interface MidiFingersOptions {
  /** The way in for a controller of fingers. */
  hands: Pick<FingerHands, 'play' | 'cut'>
  /** Moves a note that a plain keyboard plays, by its key. */
  onHand: (key: number, axis: FingerAxis, value: number) => void
  /** Whether a message is a mapped control's, or about to be: it is then nothing the notes hear. */
  taken: (message: MidiMessage) => boolean
}

/** What a member channel said since its last note, with none sounding on it: a finger about to land says all three. */
interface Said {
  bend: boolean
  press: boolean
  slide: boolean
}

const SLIDE_CONTROLLER = 74
/** The channels of fingers: the first and the last are the two masters'. */
const isMember = (channel: number) => channel > 1 && channel < 16
/** So many channels with one note each are fingers; two can be a keyboard split in two. */
const FINGERS_AT_ONCE = 3

export class MidiFingers {
  private readonly splitter = new MidiSplitter()
  /** Every channel a finger's, until the controller says how many are. */
  private readonly fingers = new MpeReader({ pedal: 'pass' })
  /** One hand on every key: the wheel's two semitones, or what the keyboard says it bends. */
  private readonly keyboard = new MpeReader({ lower: 0, upper: 0 })
  /** The key each of the plain keyboard's notes is, by the number its reader gave it. */
  private readonly keys = new Map<number, number>()
  private readonly said = new Map<number, Said>()
  private readonly down = new Map<number, Set<number>>()
  private each = false
  /** Where the wheel and the pressure hold each key now, for one whose note starts after its reader told of it. */
  private readonly moved = new Map<number, Partial<Record<FingerAxis, number>>>()
  private readonly parameter = { coarse: 127, fine: 127 }

  constructor(private readonly options: MidiFingersOptions) {}

  /** Each finger has a channel of its own, so its notes are played from here and not as a keyboard's are. */
  get own(): boolean {
    return this.each
  }

  /** The bytes of the port, before anything else reads them. */
  read(data: ArrayLike<number>): void {
    for (const bytes of this.splitter.split(data)) {
      const message = parseMidiMessage(bytes)
      const counted = message !== null && this.counts(message)
      if (message) this.weigh(message)
      if (message && message.type !== 'note-off' && this.options.taken(message)) continue
      const fingers = this.fingers.read(bytes)
      if (this.each) this.options.hands.play(fingers)
      if (counted) this.each = this.fingers.zones.lower + this.fingers.zones.upper > 0
      this.hear(this.keyboard.read(bytes))
    }
  }

  /** A key of a plain keyboard was struck: it starts bent and pressed as the wheel and the keyboard are. */
  struck(key: number): void {
    for (const [axis, value] of Object.entries(this.now(key))) this.options.onHand(key, axis as FingerAxis, value)
  }

  /** Nobody listens to the port any more: its fingers let go. What it is stays known, for when it is back. */
  release(): void {
    this.fingers.release()
    this.keyboard.release()
    this.keys.clear()
    this.moved.clear()
    this.down.clear()
    this.said.clear()
    if (this.each) this.options.hands.cut()
  }

  // A plain keyboard --------------------------------------------------------------------

  private now(key: number): Partial<Record<FingerAxis, number>> {
    return this.moved.get(key) ?? {}
  }

  private hear(events: readonly FingerEvent[]): void {
    for (const event of events) {
      if (event.type === 'down') {
        this.keys.set(event.finger, event.note)
        this.moved.delete(event.note)
        continue
      }
      const key = this.keys.get(event.finger)
      if (key === undefined) continue
      if (event.type === 'up') {
        this.keys.delete(event.finger)
        this.moved.delete(key)
        continue
      }
      // Controller 74 of a keyboard is a knob like any other, and not where a finger lies.
      if (event.axis === 'slide') continue
      this.moved.set(key, { ...this.now(key), [event.axis]: event.value })
      if (!this.each) this.options.onHand(key, event.axis, event.value)
    }
  }

  // Whether it is one of fingers ----------------------------------------------------------

  private weigh(message: MidiMessage): void {
    if (this.each) return
    const { channel } = message
    if (!isMember(channel)) return
    const said = this.said.get(channel) ?? { bend: false, press: false, slide: false }
    const down = this.down.get(channel) ?? new Set<number>()
    this.said.set(channel, said)
    this.down.set(channel, down)
    switch (message.type) {
      case 'note-on': {
        const landing = down.size === 0 && said.bend && said.press && said.slide
        down.add(message.note)
        Object.assign(said, { bend: false, press: false, slide: false })
        const alone = [...this.down.values()].filter((notes) => notes.size === 1).length
        const together = [...this.down.values()].some((notes) => notes.size > 1)
        if (landing || (alone >= FINGERS_AT_ONCE && !together)) this.each = true
        return
      }
      case 'note-off':
        down.delete(message.note)
        return
      case 'pitchbend':
        said.bend ||= down.size === 0
        return
      case 'aftertouch':
        said.press ||= down.size === 0
        return
      case 'cc':
        if (message.controller === SLIDE_CONTROLLER) said.slide ||= down.size === 0
        return
      default:
        return
    }
  }

  /** Whether the controller says here how many channels its fingers have (registered parameter 6, on a master): none is a keyboard. */
  private counts(message: MidiMessage): boolean {
    if (message.type !== 'cc' || isMember(message.channel)) return false
    if (message.controller === 101) this.parameter.coarse = message.value
    if (message.controller === 100) this.parameter.fine = message.value
    return message.controller === 6 && this.parameter.coarse === 0 && this.parameter.fine === 6
  }
}
