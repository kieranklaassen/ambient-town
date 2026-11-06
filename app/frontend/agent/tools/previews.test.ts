import { describe, expect, it } from 'vitest'

import { decodeWav } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'

import { onToolActivity, runTool, type ToolActivity } from '../run'
import { createTestHost, type TestHost } from '../testing'
import type { ToolCaller } from '../tool'
import { PREVIEW_MAX_SEC } from './previews'

type Row = Record<string, any>

const SOUND = FACTORY_SAMPLES[0].id
const OTHER = FACTORY_SAMPLES[1].id
/** The test host's stand-in for the loop: each sample says where on the timeline it lies, 0 at the start and 0.8 at the end. */
const LOUDEST = 0.8

/** A decoded recording as the engine keeps one: a second of a ramp from 0 to 0.5, in mono, at 44.1 kHz. */
function recording(sampleId: number): LoadedSample {
  const data = Float32Array.from({ length: 44_100 }, (_, frame) => (frame / 44_100) * 0.5)
  const buffer = { length: data.length, sampleRate: 44_100, numberOfChannels: 1, duration: 1, getChannelData: () => data }
  return { kind: 'buffer', id: String(sampleId), buffer: buffer as unknown as AudioBuffer, durationSec: 1, bytes: data.byteLength, peaks: null, analysis: null }
}

/** A host with sound on: an engine that has decoded the one recording, and whose channels it is asked about. */
function hostWithSound(options: { merged?: boolean; muted?: boolean } = {}): TestHost {
  const host = createTestHost()
  const recorded = recording(SOUND)
  const strip = { mute: options.muted ?? false, implicitlyMuted: false }
  const engine = {
    sample: (id: number) => (id === SOUND ? recorded : null),
    channelStrip: (id: number) => (options.merged ? { shared: true, channel: SOUND, strip } : { shared: false, channel: id, strip }),
    brushTracks: () => [{ sampleId: SOUND }, { sampleId: OTHER }],
  }
  host.attach(engine as unknown as LiveEngine)
  return host
}

async function call(host: TestHost, args: unknown, caller: ToolCaller = 'bridge') {
  const outcome = await runTool(host, 'render_audio_preview', args, caller)
  if (!outcome.ok) throw new Error(`render_audio_preview was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, args: unknown): Promise<string> {
  const outcome = await runTool(host, 'render_audio_preview', args, 'bridge')
  if (outcome.ok) throw new Error('render_audio_preview was not refused')
  return outcome.error
}

/** The WAV a result carries, read back. */
function wavOf(result: Row) {
  expect(result.audioContent.type).toBe('audio')
  expect(result.audioContent.mimeType).toBe('audio/wav')
  const bytes = Uint8Array.from(atob(result.audioContent.data), (char) => char.charCodeAt(0))
  return { bytes, audio: decodeWav(bytes.buffer) }
}

/** Where the stand-in's sample at `sec` of the timeline stands, for a loop of `passes`. */
const standIn = (sec: number, passes = 1) => (LOUDEST * sec) / (passes * LOOP_LENGTH_SEC)

const range = (startSec: number, durationSec: number, wrapLoop?: boolean) => ({
  kind: 'range',
  startSec,
  durationSec,
  ...(wrapLoop === undefined ? {} : { wrapLoop }),
})

describe('render_audio_preview', () => {
  it('cuts a stretch of the exported loop and returns it as a 48 kHz stereo 16-bit WAV', async () => {
    const host = hostWithSound()
    const result = await call(host, { target: 'master', span: range(4, 2) })
    const { bytes, audio } = wavOf(result)
    expect(audio.sampleRate).toBe(48_000)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0].length).toBe(96_000)
    // The bytes are the stretch asked for: the stand-in's samples from 4 s, the right side turned over.
    expect(audio.channels[0][0]).toBeCloseTo(standIn(4), 3)
    expect(audio.channels[0][95_999]).toBeCloseTo(standIn(6), 3)
    expect(audio.channels[1][1000]).toBeCloseTo(-audio.channels[0][1000], 3)
    expect(result.audio).toEqual({ format: 'wav', mimeType: 'audio/wav', sampleRate: 48_000, channels: 2, bitDepth: 16, bytes: bytes.length, durationSec: 2 })
    expect(result.segments).toEqual([{ clipFromSec: 0, fromSec: 4, toSec: 6 }])
    expect(result.secondsOf).toBe('timeline')
    expect(result.timelineSec).toBeCloseTo(LOOP_LENGTH_SEC, 3)
    expect(result.audioSent).toBe(true)
    expect(result.level.peakDb).toBeLessThan(0)
    expect(host.log).toEqual(['render loop'])
  })

  it('renders the loop with the export panel\'s passes: the timeline is all of them', async () => {
    const host = hostWithSound()
    host.setExportSettings({ passes: 2 })
    const result = await call(host, { target: 'master', span: range(LOOP_LENGTH_SEC + 1, 1) })
    expect(result.passes).toBe(2)
    expect(result.timelineSec).toBeCloseTo(2 * LOOP_LENGTH_SEC, 3)
    expect(wavOf(result).audio.channels[0][0]).toBeCloseTo(standIn(LOOP_LENGTH_SEC + 1, 2), 3)
  })

  it('refuses a range past the end, and goes round from the start with wrapLoop', async () => {
    const host = hostWithSound()
    const startSec = LOOP_LENGTH_SEC - 1
    expect(await refusal(host, { target: 'master', span: range(startSec, 3) })).toContain('Give wrapLoop true')
    const result = await call(host, { target: 'master', span: range(startSec, 3, true) })
    const { audio } = wavOf(result)
    expect(audio.channels[0].length).toBe(144_000)
    expect(result.segments).toHaveLength(2)
    expect(result.segments[1]).toEqual({ clipFromSec: 1, fromSec: 0, toSec: 2 })
    // The end of the loop, then its start.
    expect(audio.channels[0][47_000]).toBeGreaterThan(0.75)
    expect(audio.channels[0][48_100]).toBeLessThan(0.01)
    expect(await refusal(host, { target: 'master', span: range(LOOP_LENGTH_SEC + 2, 1, true) })).toContain('past the end of the timeline')
  })

  it('previews the seam: the loop\'s last seconds and then its first, and says where they meet', async () => {
    const host = hostWithSound()
    const result = await call(host, { target: 'master', span: { kind: 'loop_seam', beforeSec: 3, afterSec: 2 } })
    const { audio } = wavOf(result)
    expect(audio.channels[0].length).toBe(240_000)
    expect(result.seamAtSec).toBe(3)
    expect(result.segments.map((segment: Row) => segment.clipFromSec)).toEqual([0, 3])
    expect(result.segments[1]).toEqual({ clipFromSec: 3, fromSec: 0, toSec: 2 })
    expect(audio.channels[0][143_999]).toBeCloseTo(LOUDEST, 2)
    expect(audio.channels[0][144_000]).toBeCloseTo(0, 3)
    expect(result.seamLevel.before.peakDb).toBeGreaterThan(result.seamLevel.after.peakDb)
  })

  it('renders one sound\'s channel, and names the sounds merged into it', async () => {
    const alone = await call(hostWithSound(), { target: 'sound', soundId: SOUND, span: range(4, 1) })
    expect(alone.sharedWith).toEqual([])
    expect(wavOf(alone).audio.channels[0][0]).toBeCloseTo(standIn(4) / 2, 3)

    const host = hostWithSound({ merged: true })
    const merged = await call(host, { target: 'sound', soundId: SOUND, span: range(4, 1) })
    expect(merged.sharedWith).toEqual([OTHER])
    expect(host.log).toEqual([`render loop of ${SOUND}`])

    expect(await refusal(hostWithSound({ muted: true }), { target: 'sound', soundId: SOUND, span: range(4, 1) })).toContain("This sound's channel is silent")
  })

  it('reads a sound\'s own recording in its own seconds, and keeps inside it', async () => {
    const host = hostWithSound()
    const result = await call(host, { target: 'source', soundId: SOUND, span: range(0.2, 0.5) })
    const { audio } = wavOf(result)
    // Made 48 kHz from 44.1 kHz, the one channel on both sides.
    expect(audio.channels[0].length).toBe(24_000)
    expect(audio.channels[0][12_000]).toBeCloseTo(0.225, 2)
    expect(audio.channels[1][12_000]).toBeCloseTo(audio.channels[0][12_000], 4)
    expect(result.secondsOf).toBe('recording')
    expect(result.sourceSec).toBe(1)
    expect(result.sourceSampleRate).toBe(44_100)
    expect(result.segments).toEqual([{ clipFromSec: 0, fromSec: 0.2, toSec: 0.7 }])
    expect(host.log).toEqual([])

    expect(await refusal(host, { target: 'source', soundId: SOUND, span: range(0.8, 0.5) })).toContain('past the end of the recording')
    expect(await refusal(host, { target: 'source', soundId: SOUND, span: range(0.2, 0.5, true) })).toContain('does not come round')
    expect(await refusal(host, { target: 'source', soundId: SOUND, span: { kind: 'loop_seam', beforeSec: 1, afterSec: 1 } })).toContain('does not come round')
  })

  it('asks for a soundId where one is needed, and for none on the master', async () => {
    const host = hostWithSound()
    expect(await refusal(host, { target: 'master', soundId: SOUND, span: range(0, 1) })).toContain('"master" is the whole mix')
    expect(await refusal(host, { target: 'sound', span: range(0, 1) })).toContain('needs a soundId')
    expect(await refusal(host, { target: 'source', span: range(0, 1) })).toContain('needs a soundId')
    expect(await refusal(host, { target: 'master', span: range(0, PREVIEW_MAX_SEC + 1) })).toContain(`≤ ${PREVIEW_MAX_SEC}`)
    expect(await refusal(host, { target: 'master', span: { kind: 'loop_seam', beforeSec: 16, afterSec: 1 } })).toContain('≤ 15')
  })

  it('refuses a revision the piece is no longer at, and names the one it is at', async () => {
    const host = hostWithSound()
    const first = await call(host, { target: 'master', span: range(0, 1) })
    expect(first.revision).toMatch(/^[0-9a-f]{8}$/)
    expect((await call(host, { target: 'master', span: range(0, 1), expectedRevision: first.revision })).revision).toBe(first.revision)

    host.setExportSettings({ passes: 3 })
    const said = await refusal(host, { target: 'master', span: range(0, 1), expectedRevision: first.revision })
    const now = (await call(host, { target: 'master', span: range(0, 1) })).revision
    expect(now).not.toBe(first.revision)
    expect(said).toContain(`it is at ${now} now`)
  })

  it('refuses a preview whose piece changed while it rendered', async () => {
    const host = hostWithSound()
    const render = host.renderLoop!.bind(host)
    host.renderLoop = async (options) => {
      const rendered = await render(options)
      host.setExportSettings({ passes: 2 })
      return rendered
    }
    expect(await refusal(host, { target: 'master', span: range(0, 1) })).toContain('changed while the preview rendered')
  })

  it('sends the agent window no sound, and says so', async () => {
    const result = await call(hostWithSound(), { target: 'master', span: range(0, 1) }, 'window')
    expect(result.audioSent).toBe(false)
    expect(result.audioContent).toBeUndefined()
    expect(result.audioNote).toContain('listen')
    expect(result.audio.bytes).toBeGreaterThan(0)
  })

  it('sends WebMCP no sound either, which would reach its model only as text, and a page script the WAV', async () => {
    const webmcp = await call(hostWithSound(), { target: 'master', span: range(0, 1) }, 'webmcp')
    expect(webmcp.audioSent).toBe(false)
    expect(webmcp.audioContent).toBeUndefined()
    expect(webmcp.audioNote).toContain('WebMCP')
    const script = await call(hostWithSound(), { target: 'master', span: range(0, 1) }, 'script')
    expect(script.audioSent).toBe(true)
    expect(wavOf(script).audio.sampleRate).toBe(48_000)
  })

  it('keeps the pane free of the bytes while the caller gets them whole', async () => {
    const seen: ToolActivity[] = []
    const stop = onToolActivity((activity) => seen.push(activity))
    try {
      const result = await call(hostWithSound(), { target: 'master', span: range(0, 1) })
      const listed = seen.find((activity) => activity.tool === 'render_audio_preview')!
      expect(listed.outcome.ok && (listed.outcome.result as Row).audioContent).toEqual({ type: 'audio', mimeType: 'audio/wav', bytes: result.audio.bytes })
      expect(result.audioContent.data.length).toBeGreaterThan(100_000)
    } finally {
      stop()
    }
  })

  it('fits the longest preview in one answer the bridge reads', async () => {
    const host = hostWithSound()
    host.setExportSettings({ passes: 2 })
    const result = await call(host, { target: 'master', span: range(0, PREVIEW_MAX_SEC) })
    // The bridge reads at most 8 MB of the page's answer (bridge/server.mjs), the result's other words with it.
    expect(JSON.stringify(result).length).toBeLessThan(8 * 1024 * 1024)
  })

  it('changes nothing of the page: the transport, the export panel and the piece are as they were', async () => {
    const host = hostWithSound()
    const before = { state: JSON.stringify(host.state()), score: JSON.stringify(host.arrangement.score) }
    await call(host, { target: 'master', span: { kind: 'loop_seam', beforeSec: 2, afterSec: 2 } })
    await call(host, { target: 'sound', soundId: SOUND, span: range(1, 1) })
    expect(JSON.stringify(host.state())).toBe(before.state)
    expect(JSON.stringify(host.arrangement.score)).toBe(before.score)
    expect(host.log).toEqual(['render loop', `render loop of ${SOUND}`])
  })

  it('says why when the render comes to nothing, and when there is no sound yet', async () => {
    const host = hostWithSound()
    host.renderLoop = async () => {
      throw new Error('Nothing to export: every sound is silent or muted.')
    }
    expect(await refusal(host, { target: 'sound', soundId: SOUND, span: range(0, 1) })).toContain("This sound's channel is silent")
    expect(await refusal(createTestHost(), { target: 'master', span: range(0, 1) })).toContain('start_audio')
  })
})
