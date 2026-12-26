// The render of a merge: some strokes of the piece as one piece of audio.
//
// Merge (`pages/live/stroke-merge.ts`) makes one stroke of several, and the
// audio of that stroke is rendered here: the strokes that are merged, and
// nothing else of the piece, played once through a second engine on an
// offline context, as a bounce is (`bounce.ts`, whose parts this is made of).
//
// What the audio has in it is the caller's to say. The clips come as the
// merge wants them played (with their places on the field, or without), and
// `through` says how much of each sound's strip they are played through:
// nothing of it, its own track, or its track and the bus of the merged
// channel it feeds. Past that the render is bare: the bus all painted sound
// runs through, the Master's fader, the plate, the vibe's medium and the
// Master's effects are left out, since the merged stroke plays through all
// of them again. So is a channel's strip of the desk the mix is on. The room the strokes send into is the piece's.
//
// A mute or a solo is not in the audio: they say what is listened to now,
// and a merged stroke has what its parts play.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import {
  JOIN_EASE_SECONDS,
  ScoreDocument,
  renderOffline,
  type Breakpoint,
  type Clip,
  type Device,
  type Engine,
  type OfflineContextFactory,
  type PlanarAudio,
} from '@kieranklaassen/live-mix'

import {
  BOUNCE_TAIL_MAX_SEC,
  applyMix,
  browserContext,
  captureMix,
  capturePluginStates,
  onePassScore,
  playedVariants,
  trimToSound,
  type BrushState,
  type DeviceState,
  type MixState,
  type StripState,
} from './bounce'
import {
  LIVE_ENGINE_OPTIONS,
  LiveEngine,
  SCHEDULE_TICK_MS,
  type LiveEngineDeviceOptions,
} from './live-engine'
import { NO_VIBE, vibeRoom } from './vibes'

/** One sound's part of a merge. */
export interface MergeSound {
  sampleId: number
  /** The strokes of it that are merged, as the render plays them: the first stroke of the merge starts at second 0. */
  clips: Clip[]
  /** The level lines drawn on those strokes, as the sound's lane, on the same clock. */
  automation: Breakpoint[]
}

/**
 * How much of a sound's strip its strokes are rendered through: none of it
 * (the strip stays live, and the take plays through it), its own track (the
 * bus it feeds stays live), or its track and that bus (the whole channel is
 * in the audio).
 */
export type MergeThrough = 'nothing' | 'track' | 'channel'

export interface MergeRenderOptions {
  sounds: readonly MergeSound[]
  through: MergeThrough
  /** From the start of the first stroke to the end of the last, in seconds. */
  spanSec: number
  /** The audio runs on while it rings, past the last stroke; without, it is the span and `MERGE_EASE_SEC`. */
  tail: boolean
  /** One channel of audio: every source was, and nothing in the render spread them. */
  mono: boolean
  /** Device overrides and the offline context of a test. */
  devices?: LiveEngineDeviceOptions
  createContext?: OfflineContextFactory
}

export const MERGE_LOADING_SOUND = 'A sound of these strokes is still loading. Try again in a moment.'

/** A strip with nothing set on it. */
const NOTHING_SET: StripState = { inputGain: 1, level: 1, pan: 0, mute: false, solo: false }

/** A strip as it sounds when it is listened to: what it is set to, heard. */
function heard(strip: StripState): StripState {
  return { ...strip, mute: false, solo: false }
}

/** A channel's effects without the strip of the desk the mix is on: the take gets a channel, and its strip with it. */
function offTheDesk(effects: readonly DeviceState[]): DeviceState[] {
  return effects.filter((effect) => !effect.desk)
}

/**
 * The mix a merge renders, cut from the mix the engine plays (`captureMix`):
 * only the sounds of the merge, each with the clips and the lane the merge
 * names, through as much of its strip as `through` says, and nothing after
 * the sounds. `audio` is the engine's audio of a sound or a variant.
 */
export function mergeMix(
  playing: MixState,
  options: Pick<MergeRenderOptions, 'sounds' | 'through'>,
  audio: (sampleId: number) => AudioBuffer | null,
): MixState {
  const { through } = options
  const brushes = options.sounds.map((sound): BrushState => {
    const brush = playing.brushes.find((candidate) => candidate.sampleId === sound.sampleId)
    if (!brush?.buffer) throw new Error(MERGE_LOADING_SOUND)
    const { clips, variants } = playedVariants(sound.sampleId, sound.clips, audio)
    return {
      sampleId: sound.sampleId,
      buffer: brush.buffer,
      clips,
      ...(variants.length > 0 ? { variants } : {}),
      automation: sound.automation.map((point) => ({ ...point })),
      // What a sound is turned up by as it comes in is its track's own, whatever strip it plays through.
      strip: through === 'nothing' ? { ...NOTHING_SET, inputGain: brush.strip.inputGain } : heard(brush.strip),
      effects: through === 'nothing' ? [] : offTheDesk(brush.effects),
      ...(through === 'channel' && brush.channel !== undefined ? { channel: brush.channel } : {}),
    }
  })
  const fed = new Set(brushes.map((brush) => brush.channel))
  return {
    ...playing,
    masterLevel: 1,
    // Nothing of the Master's is in it: not its plate, not its other effects.
    masterEffects: [],
    masterStagesAt: 0,
    // The medium is on the Master and is left out; the room is set on the render's engine as it is made.
    vibe: NO_VIBE,
    clips: { strip: NOTHING_SET, effects: [] },
    brushes,
    channels: (playing.channels ?? [])
      .filter((channel) => fed.has(channel.sampleId))
      .map((channel) => ({ ...channel, strip: heard(channel.strip), effects: offTheDesk(channel.effects) })),
  }
}

/**
 * What a take holds past the span. A stroke cut where its sound is not at
 * rest is let go by the engine over a few milliseconds past its end, on what
 * the sound goes on to, and the last stroke of a merge is let go there too.
 * That is in the take, after the span: the merged stroke is as long as the
 * span, and is let go on it in turn. Without it the merged stroke would end
 * on a step where its parts did not.
 */
export const MERGE_EASE_SEC = JOIN_EASE_SECONDS

/**
 * The rendered audio as the take keeps it. Without a tail it is the span and
 * the moment past it in which the last stroke is let go (`MERGE_EASE_SEC`),
 * so the merged stroke is as long as its parts were; with one it ends where
 * its sound does, and never before that. As one channel it is the two of the
 * render in one: they are the same there, give or take the last bit of a sum.
 */
export function shapeMerged(
  rendered: PlanarAudio,
  options: Pick<MergeRenderOptions, 'spanSec' | 'tail' | 'mono'>,
): PlanarAudio {
  const { sampleRate } = rendered
  const frames = rendered.channels[0]?.length ?? 0
  // A frame over rather than a frame under: a stroke longer than its audio would start it again.
  const least = Math.min(frames, Math.ceil((options.spanSec + MERGE_EASE_SEC) * sampleRate - 1e-6))
  // Cut where the sound ends, a tail that is still sounding where the render stops faded out.
  const rung = options.tail ? trimToSound(rendered).channels : []
  const channels =
    (rung[0]?.length ?? 0) > least ? rung : rendered.channels.map((channel) => channel.slice(0, least))
  if (!options.mono || channels.length < 2) return { channels, sampleRate }
  const [left, right] = channels
  const one = new Float32Array(left.length)
  for (let i = 0; i < one.length; i += 1) one[i] = (left[i] + right[i]) / 2
  return { channels: [one], sampleRate }
}

/**
 * Renders the strokes of a merge to one piece of audio, faster than real
 * time, off the engine that is playing. Throws what to tell the person when
 * a sound has no audio yet or an effect cannot be made a second time.
 */
export async function renderMerge(live: LiveEngine, options: MergeRenderOptions): Promise<PlanarAudio> {
  const playing = captureMix(live, await capturePluginStates(live))
  const mix = mergeMix(playing, options, (sampleId) => live.sample(sampleId)?.buffer ?? null)
  const built: { offline?: LiveEngine } = {}
  // The effects the render makes by hand, which no strip disposes.
  const made: Device[] = []
  try {
    const rendered = await renderOffline({
      durationSec: options.spanSec + (options.tail ? BOUNCE_TAIL_MAX_SEC : MERGE_EASE_SEC),
      sampleRate: mix.sampleRate,
      // The live scheduler's step, so the two engines hand over the same windows.
      tickSec: SCHEDULE_TICK_MS / 1000,
      createContext: options.createContext ?? browserContext,
      engine: {
        ...LIVE_ENGINE_OPTIONS,
        master: { ...LIVE_ENGINE_OPTIONS.master, gain: mix.masterLevel },
        // The buffers arrive decoded; nothing draws or classifies them here.
        samples: { peaks: false, analysis: false },
        loop: { enabled: false, lengthSec: Infinity },
        devices: live.engine.devices,
      },
      build: async (engine: Engine): Promise<void> => {
        const offline = await LiveEngine.build(engine, options.devices ?? {}, new ScoreDocument(onePassScore(mix)))
        built.offline = offline
        // The room of the piece, there before a track of the render is: each takes it as it is made.
        engine.setSpace(vibeRoom(playing.vibe))
        await applyMix(offline, mix, false, made)
      },
    })
    return shapeMerged(rendered.audio, options)
  } finally {
    // As a bounce does: a render's context never runs again, and a device left on it keeps its memory.
    built.offline?.dispose()
    for (const device of made) device.dispose()
  }
}
