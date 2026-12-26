// The Sine's plate: the app's own instrument, so its skin and its display are
// the app's. The library draws an instrument as its knobs set it, lit where it
// is played, over the level that comes out; this is the same for the plainest
// instrument there is: sines, one for each note, and their sum.
//
// The figures are the core's (engine/src/sine_voice.h and engine.cpp), written
// out again here so the picture follows the sound: a note comes up in a
// straight line over 8 ms, falls to a thousandth in 0.4 s once it is let go,
// and there are eight voices, the quietest of which a ninth note takes.

import {
  displayKit,
  instrumentDisplayKit,
  plateDisplay,
  type DeviceSkin,
  type DisplayNote,
} from '@kieranklaassen/live-mix/react'

const { INK, crisp, ground, text, trace } = displayKit
const { levelFoot, outShare, pitchName } = instrumentDisplayKit

/** `SineVoice::kAttackSeconds` and `kReleaseSeconds`. */
export const SINE_ATTACK_SEC = 0.008
export const SINE_RELEASE_SEC = 0.4
/** `Engine::kVoiceCount`. */
export const SINE_VOICES = 8
/** The release reaches -60 dB over its time: `exp(-6.9077553 / (seconds * rate))` a sample. */
const RELEASE_RATE = 6.9077553
/** `livemix::kDenormalThreshold`: under it a releasing voice is idle and its place free. */
const IDLE_UNDER = 1e-15
/** Under this a voice is not drawn: 60 dB under a note played full. */
const DRAWN_FROM = 0.001

/** How much time the display is wide: at 10 ms the A at 440 Hz is a little over four waves. */
export const SINE_WINDOW_SEC = 0.01
/** The top and bottom edges with Gain at its top: a note played full. */
export const SINE_EDGE = 2
/** With Gain down the picture comes nearer, or what a few keys make at the level of a new piece would be a line. */
const NEARER = 0.75
/** How much of full scale stands between the middle and an edge at a Gain. */
export function sineEdge(gain: number): number {
  return SINE_EDGE * Math.min(1, Math.max(0.05, gain)) ** NEARER
}
/** What is drawn while nothing sounds: middle C at the level the keys play at. */
const REST_HZ = 261.6255653
const REST_GAIN = 0.5

/** A voice's envelope `age` seconds after its note began, let go `released` seconds ago (null while held). */
export function sineEnvelope(age: number, released: number | null): number {
  if (age < 0) return 0
  if (released === null) return Math.min(1, age / SINE_ATTACK_SEC)
  const since = Math.max(0, released)
  const reached = Math.min(1, Math.max(0, age - since) / SINE_ATTACK_SEC)
  return reached * Math.exp((-RELEASE_RATE * since) / SINE_RELEASE_SEC)
}

/** One voice as it sounds now. */
export interface SineVoice {
  frequency: number
  /** The note's gain times its envelope, before the Gain knob. */
  level: number
}

/**
 * The voices that sound, from the notes the instrument was sent: the core has
 * eight, gives a note a free one, and when none is free takes the quietest.
 * A note sent again under an id that still sounds takes that voice over.
 */
export function sineVoices(notes: readonly DisplayNote[]): SineVoice[] {
  // `ago` is a moment that many seconds back: a note let go since then was still held at it.
  const envelopeAt = (note: DisplayNote, ago: number): number =>
    sineEnvelope(
      note.age - ago,
      note.released === null || note.released < ago ? null : note.released - ago,
    )
  const levelAt = (note: DisplayNote, ago: number): number => note.gain * envelopeAt(note, ago)
  // A voice let go is busy until its envelope has run out, which is long after it is heard.
  const isBusy = (note: DisplayNote, ago: number): boolean =>
    note.released === null || note.released < ago || envelopeAt(note, ago) >= IDLE_UNDER
  // Oldest first, as the core met them.
  const pool: DisplayNote[] = []
  for (const note of [...notes].sort((a, b) => b.age - a.age)) {
    const ago = note.age
    const same = pool.findIndex((held) => held.id === note.id && isBusy(held, ago))
    if (same >= 0) {
      pool[same] = note
      continue
    }
    const free = pool.findIndex((held) => !isBusy(held, ago))
    if (free >= 0) {
      pool[free] = note
    } else if (pool.length < SINE_VOICES) {
      pool.push(note)
    } else {
      let quietest = 0
      for (let index = 1; index < pool.length; index++) {
        if (levelAt(pool[index], ago) < levelAt(pool[quietest], ago)) quietest = index
      }
      pool[quietest] = note
    }
  }
  return pool
    .map((note) => ({ frequency: note.frequency, level: levelAt(note, 0) }))
    .filter((voice) => voice.level >= DRAWN_FROM)
}

export const SINE_DISPLAY = plateDisplay({
  place: 'window',
  columns: 1,
  params: ['gain'],
  live: { signal: true, notes: true },
  info: 'A hundredth of a second of what the Sine makes: each note as its own wave, as long as its pitch and as tall as it is loud, and in the accent their sum as Gain sends it out. The dashed lines are full scale: they come in from the edges as Gain goes up. The waves are drawn from the left edge, not where each one stands in the sound.',
  draw(frame) {
    const { ctx, colours } = frame
    const box = ground(frame)
    const foot = { x: box.x, y: box.y + box.h - 4, w: box.w, h: 4 }
    const picture = { x: box.x, y: box.y, w: box.w, h: box.h - foot.h - 3 }
    const middle = picture.y + picture.h / 2
    const half = picture.h / 2 - 1
    const gain = frame.value('gain')
    const top = sineEdge(gain)
    const yOf = (value: number): number => middle - (Math.max(-top, Math.min(top, value)) / top) * half

    // The scale: nothing in the middle, full scale as a dashed line each way.
    ctx.strokeStyle = colours.ink
    ctx.lineWidth = 1
    ctx.globalAlpha = INK.rule
    ctx.beginPath()
    ctx.moveTo(picture.x, crisp(middle))
    ctx.lineTo(picture.x + picture.w, crisp(middle))
    ctx.stroke()
    ctx.globalAlpha = INK.grid
    ctx.setLineDash([2, 3])
    for (const edge of top >= 1 ? [1, -1] : []) {
      ctx.beginPath()
      ctx.moveTo(picture.x, crisp(yOf(edge)))
      ctx.lineTo(picture.x + picture.w, crisp(yOf(edge)))
      ctx.stroke()
    }
    ctx.setLineDash([])
    ctx.globalAlpha = 1

    const voices = frame.powered ? sineVoices(frame.notes) : []
    const wave = (voice: SineVoice, x: number): number =>
      voice.level * Math.sin(2 * Math.PI * voice.frequency * SINE_WINDOW_SEC * (x / picture.w))
    const line = (valueAt: (x: number) => number): [number, number][] => {
      const points: [number, number][] = []
      for (let x = 0; x <= picture.w; x += 0.5) points.push([picture.x + x, yOf(valueAt(x))])
      return points
    }

    if (voices.length === 0) {
      // Nothing sounds: one note as the keys would play it, so the knob is seen to turn.
      const rest = { frequency: REST_HZ, level: REST_GAIN }
      trace(ctx, line((x) => gain * wave(rest, x)), { colour: colours.ink, width: 1.5, alpha: INK.back })
    } else {
      for (const voice of voices) {
        trace(ctx, line((x) => gain * wave(voice, x)), { colour: colours.ink, width: 1, alpha: INK.back })
      }
      trace(
        ctx,
        line((x) => gain * voices.reduce((sum, voice) => sum + wave(voice, x), 0)),
        { colour: colours.accent, width: 1.5 },
      )
      // The notes by name, lowest first. They stand at the right: every wave starts at nothing on the left,
      // so the sum of a chord is at its tallest near there and would run through them.
      const names = [...voices]
        .sort((a, b) => a.frequency - b.frequency)
        .map((voice) => pitchName(voice.frequency))
      text(frame, names.join(' '), picture.x + picture.w - 2, picture.y + 8, { alpha: INK.text, align: 'right' })
    }

    levelFoot(frame, foot, outShare(frame))
  },
})

/** The Sine's plate: paper, ink and one red, like the page it stands on. */
export const SINE_SKIN: DeviceSkin = {
  plate: '#e9e4d4',
  ink: '#1c1b17',
  accent: '#c8321f',
  finish: 'matte',
  cap: 'disc',
  display: SINE_DISPLAY,
}
