import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it, vi } from 'vitest'

import {
  AUDITION_MAX_FRAMES,
  auditionSeconds,
  loadSampleIntoInstrument,
  playInstrumentSample,
  setInstrumentSampleLevel,
  stopInstrumentSample,
  type InstrumentDevice,
} from './instrument'
import type { InstrumentMessage } from './messages'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const here = dirname(fileURLToPath(import.meta.url))

/** A decoded buffer of so many frames; each channel's samples count up from the channel's number. */
function decoded(frames: number, channels: number): AudioBuffer {
  const data = Array.from({ length: channels }, (_, channel) => {
    const samples = new Float32Array(frames)
    samples[0] = channel + 1
    samples[frames - 1] = -(channel + 1)
    return samples
  })
  return {
    length: frames,
    numberOfChannels: channels,
    getChannelData: (channel: number) => data[channel],
  } as unknown as AudioBuffer
}

function sent(buffer: AudioBuffer) {
  const posted: { message: InstrumentMessage; transfer: Transferable[] }[] = []
  const device = {
    postMessage: (message: InstrumentMessage, transfer: Transferable[] = []) => posted.push({ message, transfer }),
  } as unknown as InstrumentDevice
  loadSampleIntoInstrument(device, buffer)
  const { message, transfer } = posted[0]
  if (message.type !== 'load-sample') throw new Error('No sample was sent.')
  return { message, transfer }
}

describe('the sample voice', () => {
  it('is told to play at a level only where the level is not the sound’s own', () => {
    const posted: InstrumentMessage[] = []
    const device = { postMessage: (message: InstrumentMessage) => posted.push(message) } as unknown as InstrumentDevice
    playInstrumentSample(device)
    playInstrumentSample(device, 1)
    playInstrumentSample(device, 0.25)
    // Nothing is a level too: a preview at the foot of the fader starts silent.
    playInstrumentSample(device, 0)
    setInstrumentSampleLevel(device, 0.5)
    stopInstrumentSample(device)
    expect(posted).toEqual([
      { type: 'play-sample' },
      { type: 'play-sample' },
      { type: 'play-sample', level: 0.25 },
      { type: 'play-sample', level: 0 },
      { type: 'sample-level', level: 0.5 },
      { type: 'stop-sample' },
    ])
  })
})

describe('loadSampleIntoInstrument', () => {
  it('sends a stereo sound interleaved and a mono sound as it is, in a buffer the voice keeps', () => {
    const stereo = sent(decoded(4, 2))
    expect(stereo.message).toMatchObject({ frames: 4, channels: 2 })
    expect([...stereo.message.pcm]).toEqual([1, 2, 0, 0, 0, 0, -1, -2])
    expect(stereo.transfer).toEqual([stereo.message.pcm.buffer])

    const buffer = decoded(3, 1)
    const mono = sent(buffer)
    expect(mono.message).toMatchObject({ frames: 3, channels: 1 })
    expect([...mono.message.pcm]).toEqual([1, 0, -1])
    // A copy: the decoded sound stays with the engine.
    expect(mono.message.pcm.buffer === buffer.getChannelData(0).buffer).toBe(false)
  })

  it('sends no more of a long sound than the voice holds', () => {
    const long = sent(decoded(AUDITION_MAX_FRAMES + 1000, 2))
    expect(long.message.frames).toBe(AUDITION_MAX_FRAMES)
    expect(long.message.pcm).toHaveLength(AUDITION_MAX_FRAMES * 2)
    expect(long.message.pcm[0]).toBe(1)
    const mono = sent(decoded(AUDITION_MAX_FRAMES + 1000, 1))
    expect(mono.message.pcm).toHaveLength(AUDITION_MAX_FRAMES)
  })

  it('is heard for the length of the sound, or for as much of it as the voice holds', () => {
    const timed = (frames: number) => ({ length: frames, sampleRate: 48000, duration: frames / 48000 }) as unknown as AudioBuffer
    expect(auditionSeconds(timed(96000))).toBe(2)
    // A sound longer than the voice holds falls silent where the voice runs out of it.
    expect(auditionSeconds(timed(AUDITION_MAX_FRAMES + 480000))).toBe(AUDITION_MAX_FRAMES / 48000)
  })

  it('holds as many frames as the core says its voice does', async () => {
    const header = await readFile(join(here, '../../../engine/src/sample_voice.h'), 'utf8')
    const shift = /kMaxFrames = 1 << (\d+);/.exec(header)
    expect(shift).not.toBeNull()
    expect(AUDITION_MAX_FRAMES).toBe(1 << Number(shift![1]))
  })
})
