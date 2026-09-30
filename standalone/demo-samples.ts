// A small built-in library so the standalone build has something to drag
// onto the timeline. Each sample is rendered to a WAV blob at boot.
import type { SampleItem } from '@/pages/live/sample-library'

const SAMPLE_RATE = 44100

type Voice = (t: number, seconds: number) => number

const envelope = (t: number, seconds: number, attack: number, release: number) =>
  Math.min(1, t / attack) * Math.min(1, (seconds - t) / release)

const partials = (t: number, hz: number, ratios: number[]) =>
  ratios.reduce((sum, ratio, i) => sum + Math.sin(2 * Math.PI * hz * ratio * t) / (i + 1), 0) / ratios.length

const DEMOS: { name: string; seconds: number; voice: Voice }[] = [
  {
    name: 'Drone D',
    seconds: 8,
    voice: (t, s) => envelope(t, s, 2, 3) * partials(t, 73.42, [1, 1.003, 2, 2.996, 4.01]) * 0.9,
  },
  {
    name: 'Pad Fmaj7',
    seconds: 8,
    voice: (t, s) =>
      envelope(t, s, 2.5, 3) *
      [174.61, 220, 261.63, 329.63].reduce((sum, hz) => sum + partials(t, hz, [1, 1.002, 2.001]), 0) * 0.35,
  },
  {
    name: 'Bell A',
    seconds: 5,
    voice: (t) => Math.exp(-t * 1.1) * partials(t, 440, [1, 2.76, 5.4, 8.93]) * 0.9,
  },
  {
    name: 'Shimmer',
    seconds: 6,
    voice: (t, s) =>
      envelope(t, s, 1.5, 2.5) *
      (1 + Math.sin(2 * Math.PI * 0.4 * t)) * 0.5 *
      partials(t, 1046.5, [1, 1.498, 2.004, 3.01]) * 0.6,
  },
]

function renderWav(seconds: number, voice: Voice): Blob {
  const frames = Math.floor(seconds * SAMPLE_RATE)
  const buffer = new ArrayBuffer(44 + frames * 2)
  const view = new DataView(buffer)
  const ascii = (offset: number, text: string) => {
    for (let i = 0; i < text.length; i++) view.setUint8(offset + i, text.charCodeAt(i))
  }

  ascii(0, 'RIFF')
  view.setUint32(4, 36 + frames * 2, true)
  ascii(8, 'WAVEfmt ')
  view.setUint32(16, 16, true)
  view.setUint16(20, 1, true)
  view.setUint16(22, 1, true)
  view.setUint32(24, SAMPLE_RATE, true)
  view.setUint32(28, SAMPLE_RATE * 2, true)
  view.setUint16(32, 2, true)
  view.setUint16(34, 16, true)
  ascii(36, 'data')
  view.setUint32(40, frames * 2, true)

  for (let i = 0; i < frames; i++) {
    const value = Math.max(-1, Math.min(1, voice(i / SAMPLE_RATE, seconds)))
    view.setInt16(44 + i * 2, value * 0x7fff, true)
  }

  return new Blob([buffer], { type: 'audio/wav' })
}

export function demoSamples(): SampleItem[] {
  return DEMOS.map(({ name, seconds, voice }, index) => ({
    id: index + 1,
    name,
    url: URL.createObjectURL(renderWav(seconds, voice)),
  }))
}
