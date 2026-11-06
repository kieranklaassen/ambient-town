// Previews: a short stretch of the piece as sound, for an agent whose client
// passes audio to its model. `listen` measures and sends no sound; this sends
// the sound itself, as a WAV the bridge hands on as an MCP audio content
// block (bridge/mcp.mjs), with what it holds said beside it as text.
//
// The master and one sound's channel are cut from the exported loop: the
// piece rendered as an export of the loop with the panel's passes renders it,
// offline, so that a loop seam is the file's own end running into its own
// start. A sound's recording is read as it is. Nothing the person hears,
// sees or saves is touched: the render is a second engine of its own, and
// the export panel and its last files stay as they were.

import { encodeWav, type PlanarAudio } from '@kieranklaassen/live-mix'

import { planarFromSample } from '@/audio/factory'
import { measureLevel } from '@/audio/made-render'
import { resampleInTurns } from '@/audio/resample'
import { toBase64 } from '@/station/wire'
import type { LiveEngine } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import { AUDIO_CONTENT, boolean, choice, fail, number, object, round, string, type AgentTool, type AudioContent } from '../tool'
import { SOUND_ID, findSound, needEngine, pieceRevision } from './shared'

/** The one format a preview comes in: what the spec of the tool promises its clients. */
export const PREVIEW_RATE = 48000
export const PREVIEW_BIT_DEPTH = 16
const PREVIEW_MIME = 'audio/wav'
/** The longest preview: 30 s of it, as base64, is still under what the bridge reads in one answer (8 MB). */
export const PREVIEW_MAX_SEC = 30
/** The longest stretch on either side of a loop's seam. */
export const SEAM_MAX_SEC = 15
/** How much of the sound either side of a seam its level is read over. */
const SEAM_LEVEL_SEC = 0.5
/** Slack for seconds given as decimals: a range that ends on the end is not past it. */
const SLACK_SEC = 1e-6

type Target = 'master' | 'sound' | 'source'
type Span =
  | { kind: 'range'; startSec: number; durationSec: number; wrapLoop?: boolean }
  | { kind: 'loop_seam'; beforeSec: number; afterSec: number }

interface PreviewArgs {
  target: Target
  soundId?: number
  span: Span
  expectedRevision?: string
}

/** A run of the render or the recording, and where it lands in the preview. */
interface Segment {
  fromFrame: number
  toFrame: number
}

/** One preview at a time per engine: a second render beside the first would only slow both. */
const previewing = new WeakSet<LiveEngine>()

/** What a render that came to nothing says, in the words of a preview. */
function renderFailure(error: unknown, target: Target): string {
  const message = error instanceof Error ? error.message : String(error)
  if (message.startsWith('Nothing to export: every sound is silent')) {
    return target === 'sound'
      ? "This sound's channel is silent over the whole loop: it is muted, at level 0, or its strokes sit out every pass (get_mix, list_strokes)."
      : 'The loop renders silent: every sound in it is muted or silent (get_mix).'
  }
  return message.replace(/^Nothing to export:/, 'Nothing to preview:')
}

/** Where the stretch asked for lies in audio `frames` long, as runs of frames in the order they play. */
function segmentsOf(span: Span, frames: number, rate: number, target: Target): Segment[] {
  const lengthSec = frames / rate
  const of = target === 'source' ? 'the recording' : 'the timeline'
  const at = (sec: number) => Math.min(frames, Math.max(0, Math.round(sec * rate)))
  if (span.kind === 'loop_seam') {
    if (target === 'source') fail('A loop seam is the timeline\'s: a sound\'s recording does not come round. Give a range for "source", or preview "master" or "sound".')
    if (span.beforeSec > lengthSec + SLACK_SEC || span.afterSec > lengthSec + SLACK_SEC) {
      fail(`beforeSec and afterSec are at most the loop's length here, ${round(lengthSec, 3)} s.`)
    }
    return [
      { fromFrame: frames - at(span.beforeSec), toFrame: frames },
      { fromFrame: 0, toFrame: at(span.afterSec) },
    ]
  }
  const { startSec, durationSec } = span
  if (target === 'source' && span.wrapLoop) fail('wrapLoop goes round the timeline: a sound\'s recording does not come round, so a "source" range stays inside it.')
  if (startSec >= lengthSec - SLACK_SEC) {
    fail(`startSec ${startSec} is past the end of ${of}, which is ${round(lengthSec, 3)} s long.`)
  }
  const endSec = startSec + durationSec
  if (endSec <= lengthSec + SLACK_SEC) return [{ fromFrame: at(startSec), toFrame: at(endSec) }]
  if (!span.wrapLoop) {
    fail(
      target === 'source'
        ? `The range ends at ${round(endSec, 3)} s, past the end of the recording at ${round(lengthSec, 3)} s: start earlier or ask for less.`
        : `The range ends at ${round(endSec, 3)} s, past the end of the timeline at ${round(lengthSec, 3)} s. Give wrapLoop true to go on from its start, as the loop comes round, or start earlier.`,
    )
  }
  if (durationSec > lengthSec + SLACK_SEC) fail(`durationSec is at most the timeline's length, ${round(lengthSec, 3)} s, when it wraps.`)
  return [
    { fromFrame: at(startSec), toFrame: frames },
    { fromFrame: 0, toFrame: at(endSec - lengthSec) },
  ]
}

/** The runs laid end to end, as two channels: one doubled, past two the first two. */
function stereoOf(audio: PlanarAudio, segments: readonly Segment[]): PlanarAudio {
  const total = segments.reduce((sum, segment) => sum + segment.toFrame - segment.fromFrame, 0)
  const sides = [audio.channels[0], audio.channels[1] ?? audio.channels[0]]
  const channels = sides.map((side) => {
    const out = new Float32Array(total)
    let written = 0
    for (const { fromFrame, toFrame } of segments) {
      out.set(side.subarray(fromFrame, toFrame), written)
      written += toFrame - fromFrame
    }
    return out
  })
  return { sampleRate: audio.sampleRate, channels }
}

function levelOf(audio: PlanarAudio, from: number, to: number) {
  const level = measureLevel({ sampleRate: audio.sampleRate, channels: audio.channels.map((channel) => channel.subarray(from, to)) })
  // Silence, or no samples at all, has no level in decibels: null says so.
  const db = (value: number) => (Number.isFinite(value) ? round(value, 1) : null)
  return { peakDb: db(level.peakDb), averageDb: db(level.rmsDb) }
}

/** Where the loop's end meets its start in the clip, and the level either side of it. */
function seamOf(clip: PlanarAudio, seamAtSec: number) {
  const frames = clip.channels[0].length
  const at = Math.round(seamAtSec * PREVIEW_RATE)
  const reach = Math.round(SEAM_LEVEL_SEC * PREVIEW_RATE)
  return {
    seamAtSec,
    seamLevel: { before: levelOf(clip, Math.max(0, at - reach), at), after: levelOf(clip, at, Math.min(frames, at + reach)) },
  }
}

/** The sounds that share this sound's channel: the others merged into it. */
function sharingChannel(engine: LiveEngine, soundId: number): number[] {
  const own = engine.channelStrip(soundId)
  if (!own?.shared) return []
  return engine
    .brushTracks()
    .map((brush) => brush.sampleId)
    .filter((sampleId) => sampleId !== soundId && engine.channelStrip(sampleId)?.shared && engine.channelStrip(sampleId)?.channel === own.channel)
}

/** What is to be known of a sound's channel that the preview cannot say by its sound. */
function channelNote(engine: LiveEngine, soundId: number): string | null {
  const strip = engine.channelStrip(soundId)?.strip
  if (strip?.implicitlyMuted) return 'Another channel is soloed, so in the mix this one is silent; the preview plays its channel all the same.'
  return null
}

const RANGE = object(
  {
    kind: { type: 'string', const: 'range' },
    startSec: number('Where the stretch starts: seconds of the timeline for master and sound, of the recording for source.', { minimum: 0 }),
    durationSec: number(`How long it is, up to ${PREVIEW_MAX_SEC} s.`, { exclusiveMinimum: 0, maximum: PREVIEW_MAX_SEC }),
    wrapLoop: boolean('Go on from the timeline\'s start past its end, as the loop comes round. Default false; master and sound only.'),
  },
  ['kind', 'startSec', 'durationSec'],
)

const SEAM = object(
  {
    kind: { type: 'string', const: 'loop_seam' },
    beforeSec: number(`Seconds of the loop's end, up to ${SEAM_MAX_SEC}.`, { exclusiveMinimum: 0, maximum: SEAM_MAX_SEC }),
    afterSec: number(`Seconds of its start after them, up to ${SEAM_MAX_SEC}.`, { exclusiveMinimum: 0, maximum: SEAM_MAX_SEC }),
  },
  ['kind', 'beforeSec', 'afterSec'],
)

export const previewTools: AgentTool[] = [
  {
    name: 'render_audio_preview',
    title: 'Render a preview to hear',
    description: `Render a short audio excerpt for audition. Returns actual WAV audio (stereo, ${PREVIEW_RATE / 1000} kHz, ${PREVIEW_BIT_DEPTH}-bit) plus timestamps and measurements: over the bridge (MCP) the WAV is an audio content block beside this answer, and reaches you if your client passes audio on; a page script (window.ambientLive) gets it as audioContent, base64; in the app's own agent window and over the browser's WebMCP no sound is sent (audioSent false), so measure with listen there. target "master" is the whole mix with the master's processing; "sound" with a soundId is that sound's mixer channel after its effects, pan and fader and before the master (sharedWith: the sounds merged into the same channel); "source" with a soundId is the sound's own recording, with no strokes, reversal or effects. master and sound are cut from the exported loop: the piece rendered as export_audio renders shape loop with the export panel's passes (get_state().export.passes), from its first pass, whatever the panel's shape and fades; its seconds run from 0 to timelineSec. Each call renders that whole loop offline, which takes seconds, and longer for many passes. span is {kind "range", startSec, durationSec up to ${PREVIEW_MAX_SEC}, wrapLoop}: a range past the timeline's end is refused unless wrapLoop, which goes on from 0 as the loop comes round, and a source range stays inside the recording, whose seconds it counts; or {kind "loop_seam", beforeSec, afterSec, each up to ${SEAM_MAX_SEC}}, the loop's last seconds then its first, joined at seamAtSec, master and sound only. segments say which seconds lie where in the clip. expectedRevision (get_state's timeline.revision, or the revision this tool last answered) refuses the preview when the piece has changed since. Rendering does not change playback, selection, effects, the export panel or the saved session. Audio returned by this tool is sent through the connected AI client, a sound's own recording too.`,
    area: 'mix',
    input: object(
      {
        target: choice('What to hear: the whole mix, one sound\'s channel, or a sound\'s own recording.', ['master', 'sound', 'source']),
        soundId: { ...SOUND_ID, description: 'For "sound" and "source": which sound. Not for "master".' },
        span: { description: 'The stretch: a range, or the seam where the loop comes round.', anyOf: [RANGE, SEAM] },
        expectedRevision: string('The revision the piece should be at (get_state\'s timeline.revision): refused when it is at another.', { minLength: 1, maxLength: 256 }),
      },
      ['target', 'span'],
    ),
    readOnly: true,
    needsAudio: true,
    run: async (args: PreviewArgs, host: AgentHost, context) => {
      const engine = needEngine(host)
      const { target, span } = args
      if (target === 'master' && args.soundId != null) fail('soundId goes with "sound" or "source"; "master" is the whole mix.')
      if (target !== 'master' && args.soundId == null) fail(`"${target}" needs a soundId: which sound?`)
      const sound = args.soundId == null ? null : findSound(host, args.soundId)
      const revision = pieceRevision(host)
      if (args.expectedRevision !== undefined && args.expectedRevision !== revision) {
        fail(`The piece has changed since revision ${args.expectedRevision}: it is at ${revision} now. Read it again and preview with expectedRevision "${revision}", or without one.`)
      }
      if (previewing.has(engine)) fail('Another preview is rendering: wait for its answer, then ask again.')
      previewing.add(engine)
      try {
        let audio: PlanarAudio
        const said: Record<string, unknown> = {}
        if (target === 'source') {
          const loaded =
            (await host.loadSample(sound!.id, sound!.url)) ??
            fail(`"${sound!.name}" could not be loaded${sound!.url ? '' : ': its file is not listed (a local file needs its folder added again under Local)'}.`)
          audio = planarFromSample(loaded.buffer)
          said.sourceSec = round(audio.channels[0].length / audio.sampleRate, 3)
          said.sourceSampleRate = audio.sampleRate
        } else {
          if (!host.renderLoop) fail('This copy of Ambient Town cannot render a preview.')
          if (host.state().exporting) fail('An export is rendering. Preview when it is done.')
          const piece = host.arrangement.piece
          let rendered: Awaited<ReturnType<NonNullable<AgentHost['renderLoop']>>>
          try {
            rendered = await host.renderLoop(target === 'sound' ? { soundId: sound!.id } : {})
          } catch (error) {
            fail(renderFailure(error, target))
          }
          // What was rendered is said to be of this revision: a piece edited while it rendered is not.
          const now = host.arrangement.piece === piece ? pieceRevision(host) : null
          if (now !== revision) {
            fail(`The piece changed while the preview rendered${now ? `: it is at ${now} now` : ''}. Preview again.`)
          }
          audio = rendered.audio
          said.timelineSec = round(audio.channels[0].length / audio.sampleRate, 3)
          said.passes = rendered.passes
          if (rendered.autoGainDb !== null) said.autoGainDb = round(rendered.autoGainDb, 1)
          if (target === 'sound') {
            said.sharedWith = sharingChannel(engine, sound!.id)
            const note = channelNote(engine, sound!.id)
            if (note) said.note = note
          }
          if (rendered.silent.length > 0) said.silentSoundIds = rendered.silent
        }

        const rate = audio.sampleRate
        const segments = segmentsOf(span, audio.channels[0].length, rate, target)
        if (segments.every(({ fromFrame, toFrame }) => toFrame <= fromFrame)) fail('That stretch is shorter than one sample: ask for more of it.')
        const clip = await resampleInTurns(stereoOf(audio, segments), PREVIEW_RATE)
        const bytes = encodeWav(clip, { bitDepth: PREVIEW_BIT_DEPTH })
        const frames = clip.channels[0].length
        let atSec = 0
        const placed = segments.map(({ fromFrame, toFrame }) => {
          const lengthSec = (toFrame - fromFrame) / rate
          const one = { clipFromSec: round(atSec, 3), fromSec: round(fromFrame / rate, 3), toSec: round(toFrame / rate, 3) }
          atSec += lengthSec
          return one
        })
        const seam = span.kind === 'loop_seam' ? seamOf(clip, placed[1].clipFromSec) : {}
        // Only the bridge turns the bytes into an MCP audio block, and a page script decodes
        // them itself. The window's model takes no sound, and WebMCP hands a result to its
        // model as it is, where megabytes of base64 would be read as text: neither is sent them.
        const audioSent = context.caller === 'bridge' || context.caller === 'script'
        return {
          target,
          ...(sound ? { soundId: sound.id, name: sound.name } : {}),
          revision,
          span,
          audio: {
            format: 'wav',
            mimeType: PREVIEW_MIME,
            sampleRate: PREVIEW_RATE,
            channels: 2,
            bitDepth: PREVIEW_BIT_DEPTH,
            bytes: bytes.byteLength,
            durationSec: round(frames / PREVIEW_RATE, 3),
          },
          secondsOf: target === 'source' ? 'recording' : 'timeline',
          segments: placed,
          ...seam,
          level: levelOf(clip, 0, frames),
          ...said,
          audioSent,
          ...(audioSent
            ? { [AUDIO_CONTENT]: { type: 'audio', data: toBase64(new Uint8Array(bytes)), mimeType: PREVIEW_MIME } satisfies AudioContent }
            : {
                audioNote:
                  context.caller === 'webmcp'
                    ? 'WebMCP passes no sound on as audio, so none is sent this way: listen measures the same stretch. An agent over the bridge (Settings, Outside agent) receives this preview as audio.'
                    : 'The agent window sends no sound to its model: listen measures the same stretch. An outside agent over the bridge receives this preview as audio.',
              }),
        }
      } finally {
        previewing.delete(engine)
      }
    },
  },
]
