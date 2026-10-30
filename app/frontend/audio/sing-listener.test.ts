import { describe, expect, it } from 'vitest'

import { MADE_VOWELS, madeVowel } from '@/test/made-voice'

import { sungNote } from './sing-notes'
import { SingListener, type HeardHit, type SingExpression, type SungNote } from './sing-listener'
import { VOWELS } from './vowel'

const RATE = 44100
const CHUNK = 512

const hz = (midi: number) => 440 * 2 ** ((midi - 69) / 12)

/** A hummed line: each note a tone with harmonics, a short glide into the next, then silence. */
function hum(notes: readonly { midi: number; fromSec: number; toSec: number }[], lengthSec: number): Float32Array {
  const out = new Float32Array(Math.round(lengthSec * RATE))
  let phase = 0
  for (let index = 0; index < out.length; index += 1) {
    const t = index / RATE
    const at = notes.findIndex((note) => t >= note.fromSec && t < note.toSec)
    if (at < 0) continue
    const note = notes[at]!
    const before = notes[at - 1]
    // Joined to the note before: the pitch slides there over 60 ms.
    const glide = before && before.toSec === note.fromSec ? Math.min(1, (t - note.fromSec) / 0.06) : 1
    const midi = before && glide < 1 ? before.midi + (note.midi - before.midi) * glide : note.midi
    phase += (2 * Math.PI * hz(midi + 0.15 * Math.sin(2 * Math.PI * 5.5 * t))) / RATE
    const edge = Math.min(1, (t - notes[0]!.fromSec) / 0.03, (note.toSec - t) / 0.03 + (notes[at + 1]?.fromSec === note.toSec ? 1 : 0))
    out[index] = 0.25 * Math.max(0, edge) * (Math.sin(phase) + 0.6 * Math.sin(2 * phase) + 0.3 * Math.sin(3 * phase))
  }
  return out
}

function burst(target: Float32Array, atSec: number, bright: boolean): void {
  const from = Math.round(atSec * RATE)
  let state = 17
  let before = 0
  for (let index = 0; index < 0.08 * RATE; index += 1) {
    const t = index / RATE
    state = (state * 1664525 + 1013904223) >>> 0
    const noise = state / 0x80000000 - 1
    target[from + index]! += bright ? 0.3 * Math.exp(-t * 50) * (noise - before) : 0.6 * Math.exp(-t * 20) * Math.sin(2 * Math.PI * 90 * t)
    before = noise
  }
}

function listen(samples: Float32Array, options: { mode?: 'voice' | 'hits'; snap?: (midi: number) => number; startFrame?: number } = {}) {
  const on: SungNote[] = []
  const off: SungNote[] = []
  const hits: HeardHit[] = []
  let clock = 0
  const listener = new SingListener({
    sampleRate: RATE,
    snap: options.snap ?? ((midi) => sungNote(midi, { root: 0, scale: 'major' })),
    onNoteOn: (note) => on.push({ ...note }),
    onNoteOff: (note) => off.push({ ...note }),
    onHit: (hit) => hits.push(hit),
    nowFrame: () => clock,
  })
  if (options.mode) listener.setMode(options.mode)
  const start = options.startFrame ?? 100000
  for (let from = 0; from < samples.length; from += CHUNK) {
    // A chunk is heard a little after its last frame.
    clock = start + from + CHUNK + 300
    listener.heard({ startFrame: start + from, channels: [samples.subarray(from, from + CHUNK)] })
  }
  return { listener, on, off, hits, start }
}

describe('SingListener, at the rate the device runs at', () => {
  // A phone's context runs at 44.1 or 48 kHz as the device has it, a headset over the air far lower, an interface higher.
  it.each([16000, 22050, 32000, 44100, 48000, 96000])('at %i Hz a note begins and ends where it was sung, as long after', (rate) => {
    const samples = new Float32Array(Math.round(1.6 * rate))
    for (let index = Math.round(0.5 * rate); index < 1.1 * rate; index += 1) {
      const phase = (2 * Math.PI * hz(57) * index) / rate
      samples[index] = 0.25 * (Math.sin(phase) + 0.6 * Math.sin(2 * phase) + 0.3 * Math.sin(3 * phase))
    }
    const on: SungNote[] = []
    const off: SungNote[] = []
    let known = 0
    const listener = new SingListener({
      sampleRate: rate,
      snap: (midi) => sungNote(midi, null),
      onNoteOn: (note) => {
        on.push({ ...note })
        known = heardTo
      },
      onNoteOff: (note) => off.push({ ...note }),
    })
    let heardTo = 0
    // The chunk a capture hands over is the same count of frames whatever the rate.
    for (let from = 0; from < samples.length; from += 128) {
      heardTo = from + 128
      listener.heard({ startFrame: from, channels: [samples.subarray(from, from + 128)] })
    }
    expect(on.map((note) => note.pitch)).toEqual([57])
    expect(Math.abs(on[0]!.fromFrame / rate - 0.5)).toBeLessThan(0.04)
    expect(Math.abs(off[0]!.toFrame! / rate - 1.1)).toBeLessThan(0.05)
    // How long after it began the note was known: the settling, the same at every rate to within two steps of the pitch.
    const knownAfter = known / rate - 0.5
    expect(knownAfter).toBeGreaterThan(0.05)
    expect(knownAfter).toBeLessThan(0.13)
  })
})

describe('SingListener, Voice', () => {
  const line = [
    { midi: 60, fromSec: 0.5, toSec: 1.1 },
    { midi: 64, fromSec: 1.1, toSec: 1.7 },
    // A little flat of F sharp: in C major it is taken down to F... no: 65.8 is nearest F sharp, which goes down to F.
    { midi: 65.8, fromSec: 1.7, toSec: 2.3 },
    { midi: 67, fromSec: 2.8, toSec: 3.6 },
  ]
  const samples = hum(line, 4.2)

  it('hears each hummed note, snapped to the key, where it was sung', () => {
    const { on, off, start } = listen(samples)
    expect(on.map((note) => note.pitch)).toEqual([60, 64, 65, 67])
    expect(off.length).toBe(4)
    on.forEach((note, index) => {
      const fromSec = (note.fromFrame - start) / RATE
      // A glide belongs to neither note: the one it leads to begins once the pitch has arrived.
      expect(fromSec, `note ${index} began at ${fromSec}`).toBeGreaterThan(line[index]!.fromSec - 0.04)
      expect(fromSec).toBeLessThan(line[index]!.fromSec + 0.1)
    })
    // The last note ends where the voice did.
    expect(Math.abs((off[3]!.toFrame! - start) / RATE - 3.6)).toBeLessThan(0.06)
    // Joined notes hand over without a gap.
    expect(off[0]!.toFrame).toBe(on[1]!.fromFrame)
  })

  it('with the snap off takes the nearest key', () => {
    const { on } = listen(samples, { snap: (midi) => sungNote(midi, null) })
    expect(on.map((note) => note.pitch)).toEqual([60, 64, 66, 67])
  })

  it('keeps the pitch as a line to draw, with no pitch where nothing was sung', () => {
    const { listener, start } = listen(samples)
    const at = (sec: number) => listener.track.find((point) => point.frame >= start + sec * RATE)!
    expect(at(0.2).midi).toBeNaN()
    expect(Math.abs(at(0.8).midi - 60)).toBeLessThan(0.4)
    expect(Math.abs(at(3.2).midi - 67)).toBeLessThan(0.4)
    expect(at(2.55).midi).toBeNaN()
    expect(listener.notes.map((note) => note.pitch)).toEqual([60, 64, 65, 67])
  })

  it('measures how late a note is known: the time its pitch took to settle', () => {
    const { listener } = listen(samples)
    expect(listener.lagSec).toBeGreaterThan(0.04)
    expect(listener.lagSec).toBeLessThan(0.16)
  })

  it('expects that lag before a note has been measured: near what it then measures, and later with a steadier feel', () => {
    const fresh = new SingListener({ sampleRate: RATE, snap: (midi) => sungNote(midi, null), onNoteOn: () => {}, onNoteOff: () => {} })
    expect(fresh.lagSec).toBe(0)
    // Nothing has come in: the settling and half a window.
    const before = fresh.expectedLagSec
    expect(before).toBeGreaterThan(0.06)
    // Whole chunks, as a capture sends them.
    const { listener } = listen(samples.subarray(0, samples.length - (samples.length % CHUNK)))
    // A chunk of the capture is waited for too, once one has been heard.
    expect(listener.expectedLagSec).toBeCloseTo(before + CHUNK / RATE, 9)
    expect(Math.abs(listener.expectedLagSec - listener.lagSec)).toBeLessThan(0.03)
    const even = listener.expectedLagSec
    listener.setFeel('steady')
    expect(listener.expectedLagSec).toBeGreaterThan(even)
    listener.setFeel('quick')
    expect(listener.expectedLagSec).toBeLessThan(even)
  })

  it('hears nothing in hiss, and ends the note that sounds when the listening does', () => {
    let state = 3
    const hiss = Float32Array.from({ length: RATE }, () => {
      state = (state * 1664525 + 1013904223) >>> 0
      return 0.05 * (state / 0x80000000 - 1)
    })
    expect(listen(hiss).on).toEqual([])
    const { listener, on, off } = listen(samples.subarray(0, Math.round(0.9 * RATE)))
    expect(on.length).toBe(1)
    expect(off.length).toBe(0)
    listener.silence()
    expect(off.length).toBe(1)
  })

  it('does not carry a half-heard note over frames that never arrived', () => {
    const { listener, on, off } = listen(samples.subarray(0, Math.round(0.9 * RATE)))
    listener.heard({ startFrame: 900000, channels: [new Float32Array(CHUNK)] })
    expect(on.length).toBe(1)
    expect(off.length).toBe(1)
  })
})

describe('SingListener, Hits', () => {
  const samples = new Float32Array(4 * RATE)
  const AT = [0.6, 1.1, 1.35, 1.6, 2.6, 3.1]
  const BRIGHT = [false, true, true, false, false, true]
  AT.forEach((atSec, index) => burst(samples, atSec, BRIGHT[index]!))

  it('says each hit once, where it was, as it comes in', () => {
    const { hits, on, start } = listen(samples, { mode: 'hits' })
    expect(on).toEqual([])
    expect(hits.map((hit) => hit.band)).toEqual(BRIGHT.map((bright) => (bright ? 'high' : 'low')))
    hits.forEach((hit, index) => expect(Math.abs((hit.frame - start) / RATE - AT[index]!)).toBeLessThan(0.015))
  })

  it('ends a sung note when the switch goes to Hits', () => {
    const { listener, off } = listen(hum([{ midi: 62, fromSec: 0.1, toSec: 2 }], 1))
    expect(off.length).toBe(0)
    listener.setMode('hits')
    expect(off.length).toBe(1)
    expect(listener.mode).toBe('hits')
  })

  it('forgets what it heard when cleared', () => {
    const { listener } = listen(samples, { mode: 'hits' })
    expect(listener.hits.length).toBe(6)
    listener.clear()
    expect(listener.hits.length).toBe(0)
    expect(listener.track.length).toBe(0)
  })
})

describe('SingListener, how loud and which vowel', () => {
  /** Hears a made voice and says what the listener made of it, window by window. */
  function express(samples: Float32Array, feel?: 'quick' | 'even' | 'steady') {
    const said: (SingExpression & { sec: number })[] = []
    const on: SungNote[] = []
    let sec = 0
    const listener = new SingListener({
      sampleRate: RATE,
      snap: (midi) => sungNote(midi, null),
      onNoteOn: (note) => on.push({ ...note }),
      onNoteOff: () => {},
      vowelEnds: () => [VOWELS.oh, VOWELS.ah],
      onExpression: (now) => said.push({ ...now, sec }),
    })
    if (feel) listener.setFeel(feel)
    for (let from = 0; from < samples.length; from += CHUNK) {
      sec = from / RATE
      listener.heard({ startFrame: 100000 + from, channels: [samples.subarray(from, from + CHUNK)] })
    }
    /** What was last said by a time: it is said when it changes. */
    const at = (bySec: number) => said.filter((one) => one.sec <= bySec).at(-1)!
    return { listener, said, on, at }
  }
  const between = (open: number) => MADE_VOWELS.oh.map((hz, index) => hz + (MADE_VOWELS.ah[index]! - hz) * open)

  it('places a mouth that opens from O to A from 0 to 1, and holds it there when the voice stops', () => {
    // A second of O, a second opening, a second of A, then nothing.
    const voice = madeVowel({
      pitchHz: 147,
      formants: (sec) => between(Math.max(0, Math.min(1, sec - 1))),
      durationSec: 3,
      sampleRate: RATE,
    })
    const samples = new Float32Array(4 * RATE)
    samples.set(voice)
    const { at, listener } = express(samples)
    expect(at(0.8).vowel!).toBeLessThan(0.15)
    expect(at(1.5).vowel!).toBeGreaterThan(0.3)
    expect(at(1.5).vowel!).toBeLessThan(0.7)
    expect(at(2.8).vowel!).toBeGreaterThan(0.85)
    // Silence: the vowel is where it was left, the loudness has fallen away.
    expect(listener.expression.vowel!).toBeGreaterThan(0.85)
    expect(listener.expression.loudness).toBe(0)
    expect(listener.vowelNow).toBeNull()
  })

  it('reads the sound of the mouth itself while a vowel is held: what Learn takes for an end', () => {
    const { listener } = express(madeVowel({ pitchHz: 131, formants: MADE_VOWELS.ee, durationSec: 1, sampleRate: RATE }))
    expect(Math.abs(listener.vowelNow!.f1 - 290)).toBeLessThan(60)
    expect(Math.abs(listener.vowelNow!.f2 - 2300)).toBeLessThan(200)
  })

  it('follows a voice that swells: the loudness rises with it and each note knows how loud it began', () => {
    // Three notes with a breath between, each 10 dB louder than the one before.
    const samples = new Float32Array(4 * RATE)
    ;[0.03, 0.1, 0.3].forEach((level, index) => {
      samples.set(madeVowel({ pitchHz: 131 + index * 33, formants: MADE_VOWELS.ah, level, durationSec: 0.8, sampleRate: RATE }), Math.round((0.2 + index * 1.2) * RATE))
    })
    const { on, said } = express(samples)
    expect(on.length).toBe(3)
    // The first is the loudest yet when it comes; after the third the range is known.
    expect(on[2]!.loud).toBeGreaterThan(0.6)
    const loudest = Math.max(...said.map((one) => one.loudness))
    expect(loudest).toBeGreaterThan(0.95)
    expect(said[said.length - 1]!.loudness).toBe(0)
  })

  it('leaves the vowel where it was for a note too high to show the mouth', () => {
    const samples = new Float32Array(2 * RATE)
    samples.set(madeVowel({ pitchHz: 147, formants: MADE_VOWELS.ah, durationSec: 0.8, sampleRate: RATE }))
    // A whistle: one high tone, no formants to read.
    for (let index = Math.round(1 * RATE); index < 1.8 * RATE; index += 1) samples[index] = 0.2 * Math.sin((2 * Math.PI * 1400 * index) / RATE)
    const { said, on, at } = express(samples)
    // Where the vowel stood when the sung note had died away, before the whistle.
    const held = at(0.95).vowel!
    expect(held).toBeGreaterThan(0.85)
    expect(on.length).toBe(2)
    expect(said[said.length - 1]!.vowel).toBe(held)
  })

  it('takes a steady voice with a wide vibrato for one note, and a quick one follows a short turn', () => {
    // A D with a vibrato that comes in over a moment and is a semitone wide each way: its ends are the keys beside it.
    const wide = new Float32Array(3 * RATE)
    let phase = 0
    for (let index = Math.round(0.2 * RATE); index < 2.8 * RATE; index += 1) {
      const t = index / RATE
      phase += (2 * Math.PI * hz(62 + Math.min(1, (t - 0.2) / 0.3) * Math.sin(2 * Math.PI * 5.5 * t))) / RATE
      wide[index] = 0.25 * (Math.sin(phase) + 0.5 * Math.sin(2 * phase))
    }
    expect(express(wide, 'steady').on.map((note) => note.pitch)).toEqual([62])
    expect(express(wide, 'even').on.length).toBeGreaterThan(1)
    // An ornament: a tone up for a moment in the middle of a held note.
    const turn = (ms: number) => {
      const samples = new Float32Array(2 * RATE)
      let phase = 0
      for (let index = Math.round(0.2 * RATE); index < 1.6 * RATE; index += 1) {
        const t = index / RATE
        phase += (2 * Math.PI * hz(t >= 0.8 && t < 0.8 + ms / 1000 ? 62 : 60)) / RATE
        samples[index] = 0.25 * (Math.sin(phase) + 0.5 * Math.sin(2 * phase))
      }
      return samples
    }
    const pitches = (ms: number, feel: 'quick' | 'even' | 'steady') => express(turn(ms), feel).on.map((note) => note.pitch)
    expect(pitches(50, 'quick')).toEqual([60, 62, 60])
    expect(pitches(50, 'even')).toEqual([60])
    expect(pitches(80, 'even')).toEqual([60, 62, 60])
    expect(pitches(80, 'steady')).toEqual([60])
  })

  it('ends the note that sounds when the feel is changed', () => {
    const { listener, off } = listen(hum([{ midi: 62, fromSec: 0.1, toSec: 2 }], 1))
    listener.setFeel('steady')
    expect(off.length).toBe(1)
    expect(listener.feel).toBe('steady')
  })
})
