// Listening: what an agent has in place of ears. No sound reaches a model,
// so the piece is played and what comes out of it is measured instead: the
// master or one channel, for a few seconds, read for level, spectrum, tones,
// width and movement (`audio/hearing.ts`), with what every effect on the
// channel does to the sound and what its own display reads. One call is one
// listen, and the call after a change says what moved since the last, so an
// agent can work the way a person does at a desk: listen, change one thing,
// listen again, keep it or take it back.
//
// The ears are taps (`LiveEngine.openEars`): nothing here is in the path
// that is heard, and nothing of the sound is kept. The timeline is played
// the way the person would play it, and put back where it stood.

import { isMeteredDevice, type MeteredDevice } from '@kieranklaassen/live-mix'
import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { LIMITER_AUTO_GAIN, MASTER_LIMITER, soundStrip } from '@/audio/arrangement-score'
import { chordKeyName } from '@/audio/chords'
import { describeFactoryDevice } from '@/audio/factory'
import { pieceSecOf, playedLoop, sameBrace, type LoopBrace } from '@/audio/loop-brace'
import {
  HEARING_BANDS,
  HEARING_SILENCE_DB,
  Hearing,
  heardKey,
  keyName,
  type Heard,
  type HearingBand,
  type HearingOptions,
} from '@/audio/hearing'
import type { ChannelEars, EffectChannel, LiveEngine } from '@/audio/live-engine'
import { EQUAL_TUNING, inScale, type ScaleLock } from '@/audio/play-tools'
import { LIMITER_LIFT_METER } from '@/audio/strip-tools'
import type { TakeChunk, TakeRecorder } from '@/audio/take-recorder'
import { LOOP_LENGTH_SEC, MAX_LOOP_LENGTH_SEC, TEMPO_BPM } from '@/audio/tempo'

import type { AgentHost } from '../host'
import { boolean, choice, fail, number, object, round, type AgentTool } from '../tool'
import { PHRASE_NOTES_BRIEF, playPhrase, type PhraseNote } from './playing'
import { AUDIO_HELD, SOUND_ID, findSound, loopBraceOf, needEngine, waitUntil, withinLoop } from './shared'

const DEFAULT_SECONDS = 4
const MIN_SECONDS = 0.5
const MAX_SECONDS = 60
/** How long a phrase is listened to after its last note is let go, when no length is given: its tail. */
const RING_SEC = 2
/** How much longer than the listen itself the sound is waited for before the audio is taken not to be running. */
const LISTEN_GRACE_MS = 5000
/** How long the transport is given to start. */
const START_WAIT_SEC = 2
/** How long a Play may wait for its place in a Link session's bar: a long bar at a slow tempo. */
const LINK_WAIT_SEC = 12
/** How long the other ears are given for the same last chunk, once the ear at the output has its stretch. */
const LAST_CHUNK_MS = 100
/** How long the ears run before the stretch: what sounds right before it is read with it, so that nothing is cut where it begins. */
const EARS_FIRST_MS = 100
/**
 * How long the timeline is played before the place a listen is told to start from, where the loop has
 * that much before it: a sound has come in and the effects have what came before, as when the piece plays into
 * the place. Started from standing still on the place itself, a sound that plays for the first time is
 * late with its first instant (the engine builds what plays it then: a few tenths of a second once for
 * the page, less for each new sound), so the first listen to a stretch read a gap the second did not.
 */
const LEAD_IN_SEC = 1
const TAKE_HOLDS = 'A take is being recorded, so the playhead stays where it is: listen without fromSec.'
/**
 * A difference from the last listen smaller than this is the same reading. A piece that was not touched
 * reads a few tenths apart by itself on the master, where a reverb moves and the limiter rides the level
 * (up to 0.4 dB over the stretch from one listen to the next, measured over forty listens to four
 * pieces), and half a decibel is less than an ear tells.
 */
const SAME_DB = 0.5
/** A peak is one sample, and behind a limiter that sample stands most of a decibel higher or lower from one play to the next. */
const SAME_PEAK_DB = 1
/**
 * One band is a slice of the mix, and what a reverb that moves and an effect that sways put in it differs
 * more from one play to the next than the whole does: 0.6 dB between two listens to an untouched piece,
 * where the whole read 0.1 dB apart.
 */
const SAME_BAND_DB = 1
const SAME_HZ_RATIO = 0.03
/** What the master's limiter adds counts as moved from less than a level does: it is one cause of a level that moved, beside what was changed. */
const SAME_LIFT_DB = 0.2
/** Two listens that start this far apart on the timeline are to the same stretch. */
const SAME_STRETCH_SEC = 0.25
/** A band with less than this in it has nothing in it: what is read down there is the arithmetic, not the sound. */
const EMPTY_BAND_DB = -100

/** What the points along a chain and the channels under the master are read with: level and spectrum, nothing finer. */
const BRIEF: HearingOptions = { fftSize: 4096, loudness: false, tones: false }

type ListenChannel = EffectChannel

interface ListenArgs {
  channel?: ListenChannel
  soundId?: number
  seconds?: number
  play?: boolean
  fromSec?: number
  notes?: PhraseNote[]
}

/** A level to one place, or null for none: a silence has no number. */
const db = (value: number | null): number | null => (value !== null && Number.isFinite(value) ? round(value, 1) : null)
const hz = (value: number): number => Math.round(value)

/** The band most of a sound's energy is in. */
function mostIn(heard: Heard): HearingBand {
  return HEARING_BANDS.reduce((most, band) => (heard.bands[band.id] > heard.bands[most.id] ? band : most)).id
}

function levelOf(heard: Heard) {
  return {
    peakDb: db(heard.peakDb),
    ...(heard.truePeakDb !== null ? { truePeakDb: db(heard.truePeakDb) } : {}),
    averageDb: db(heard.averageDb),
    loudestDb: db(heard.loudestDb),
    quietestDb: db(heard.quietestDb),
    lufs: db(heard.lufs),
  }
}

/**
 * The spectrum of what was heard as a tool says it: each band, where the weight is, and the pitches that
 * stand out. Each tone is judged against the key whose pitch in the piece's tuning is nearest it, as what
 * was heard is tuned (`AgentHost.keyTuning`, `soundTuning`), so a pure third under Just reads in tune and
 * not 14 cents flat.
 */
export function spectrumOf(heard: Heard, key: ScaleLock, tuning: KeyTuning = EQUAL_TUNING) {
  const inKey = (note: number) => inScale(note, key)
  return {
    ...Object.fromEntries(HEARING_BANDS.map((band) => [band.id, db(Math.max(heard.bands[band.id], EMPTY_BAND_DB))])),
    mostIn: mostIn(heard),
    brightnessHz: hz(heard.brightnessHz),
    tones: heard.tones.map((tone) => {
      const heardAs = heardKey(tone.hz, tuning, inKey)
      return {
        hz: round(tone.hz, 1),
        note: keyName(heardAs.key),
        cents: heardAs.cents,
        db: db(tone.db),
        inKey: inKey(heardAs.key),
      }
    }),
  }
}

/** How wide what was heard is, as a tool says it. */
export function stereoOf(heard: Heard) {
  return {
    widthDb: db(heard.widthDb),
    correlation: heard.correlation === null ? null : round(heard.correlation, 2),
    balanceDb: db(heard.balanceDb),
  }
}

/** A point along a chain, or a channel under the master: how loud and how bright, in brief. */
function brieflyOf(heard: Heard) {
  return heard.silent
    ? { silent: true as const }
    : { levelDb: db(heard.averageDb), peakDb: db(heard.peakDb), brightnessHz: hz(heard.brightnessHz) }
}

// An effect's own readings ------------------------------------------------------------

/** A reading that is several points of a picture packed into one number (a curve's points 1 to 4): drawn, and no number to read. */
const PACKED = /\b\d+ to \d+$/
/** From this many on, readings named alike but for a number (a level for each band) are one row and not each its own. */
const ROW_FROM = 3

interface Watched {
  device: MeteredDevice
  names: string[]
  stop: () => void
  seen: Map<string, { low: number; high: number; sum: number; count: number }>
}

/** Keeps the readings of a device fresh; it reports none while nobody watches. */
function watch(device: MeteredDevice): Watched {
  const names = Object.keys(device.meters).filter((name) => !PACKED.test(device.meters[name].name))
  return { device, names, stop: device.watchMeters(), seen: new Map() }
}

function take(watched: Watched): void {
  for (const name of watched.names) {
    const value = watched.device.meter(name)
    if (!Number.isFinite(value)) continue
    const seen = watched.seen.get(name)
    if (!seen) watched.seen.set(name, { low: value, high: value, sum: value, count: 1 })
    else {
      seen.low = Math.min(seen.low, value)
      seen.high = Math.max(seen.high, value)
      seen.sum += value
      seen.count += 1
    }
  }
}

/**
 * What a device's display read over the listen, by the name each reading has
 * on it. A row of readings numbered 1 to 24 is one entry with the average of
 * each, so a display of many bands is a line and not a page.
 */
function readingsOf(watched: Watched): Record<string, unknown> | null {
  const { meters } = watched.device
  const rows = new Map<string, string[]>()
  for (const name of watched.names) {
    if (!watched.seen.has(name)) continue
    const label = meters[name].name
    const numbered = label.match(/\d+/g)?.length === 1
    const row = numbered ? label.replace(/\d+/, '\u0000') : label
    rows.set(row, [...(rows.get(row) ?? []), name])
  }
  const out: Record<string, unknown> = {}
  const placesOf = (unit: string | undefined) => (unit === 'dB' ? 1 : 3)
  for (const [row, names] of rows) {
    if (row.includes('\u0000') && names.length >= ROW_FROM) {
      const { unit } = meters[names[0]]
      const number = (name: string) => meters[name].name.match(/\d+/)![0]
      out[row.replace('\u0000', `${number(names[0])} to ${number(names[names.length - 1])}`)] = {
        each: names.map((name) => {
          const seen = watched.seen.get(name)!
          return round(seen.sum / seen.count, placesOf(unit))
        }),
        ...(unit ? { unit } : {}),
      }
      continue
    }
    for (const name of names) {
      const seen = watched.seen.get(name)!
      const { name: label, unit } = meters[name]
      const units = unit ? { unit } : {}
      const low = round(seen.low, placesOf(unit))
      const high = round(seen.high, placesOf(unit))
      // One that stood still, to the place it is read to, is one number.
      out[label] = low === high ? { value: low, ...units } : { low, high, average: round(seen.sum / seen.count, placesOf(unit)), ...units }
    }
  }
  return Object.keys(out).length > 0 ? out : null
}

// The last listen -----------------------------------------------------------------------

interface Remembered {
  atMs: number
  fromSec: number
  seconds: number
  playing: boolean
  /** Whether it started the timeline on the place itself, from standing still: nothing rang on from before it. */
  still: boolean
  /** The part of the piece the loop was around while it played: null for the whole of it. */
  brace: LoopBrace | null
  heard: Heard
  /** What the master's limiter added over the stretch on average, dB, where its Auto gain is on, and what that is set to. */
  lift?: { addedDb: number; setDb: number }
}

/** What each channel of a piece read the last time it was listened to. The page's own: nothing of it is saved. */
const remembered = new WeakMap<object, Map<string, Remembered>>()

function memoryOf(host: AgentHost): Map<string, Remembered> {
  let own = remembered.get(host.arrangement)
  if (!own) remembered.set(host.arrangement, (own = new Map()))
  return own
}

/** What moved since the last listen to the same channel; null when nothing was heard then, or now. */
function changeSince(last: Remembered, now: Remembered) {
  if (last.heard.silent || now.heard.silent) return null
  const moved = (before: number | null, after: number | null, least = SAME_DB) =>
    before !== null && after !== null && Number.isFinite(before) && Number.isFinite(after) && Math.abs(after - before) >= least
      ? round(after - before, 1)
      : undefined
  const bands = Object.fromEntries(
    HEARING_BANDS.flatMap((band) => {
      const by = moved(Math.max(last.heard.bands[band.id], EMPTY_BAND_DB), Math.max(now.heard.bands[band.id], EMPTY_BAND_DB), SAME_BAND_DB)
      return by === undefined ? [] : [[band.id, by]]
    }),
  )
  const brighter = now.heard.brightnessHz - last.heard.brightnessHz
  const out = {
    averageDb: moved(last.heard.averageDb, now.heard.averageDb),
    peakDb: moved(last.heard.peakDb, now.heard.peakDb, SAME_PEAK_DB),
    lufs: moved(last.heard.lufs, now.heard.lufs),
    ...(Object.keys(bands).length > 0 ? { bands } : {}),
    brightnessHz: Math.abs(brighter) >= last.heard.brightnessHz * SAME_HZ_RATIO ? hz(brighter) : undefined,
    widthDb: moved(last.heard.widthDb, now.heard.widthDb),
  }
  const same = Object.values(out).every((value) => value === undefined)
  // Another stretch of the piece is other music: what differs is then not all the change that was made.
  const otherStretch =
    last.playing !== now.playing ||
    Math.abs(last.seconds - now.seconds) > SAME_STRETCH_SEC ||
    (now.playing && Math.abs(last.fromSec - now.fromSec) > SAME_STRETCH_SEC)
  // The same seconds round another loop are other music too: a brace plays its own part over, and nothing outside it.
  const otherLoop = last.playing && now.playing && !sameBrace(last.brace, now.brace)
  // Played into, or come to by a piece that already played, a place has what rang on from before it, and
  // a sound that is new there has come in: started on from standing still, it has neither.
  const otherStart = last.playing && now.playing && last.still !== now.still
  // The master's limiter finds the piece's level as the piece plays (`audio/found-level.ts`), and adds
  // less as it does: the first time a piece plays after something was painted is louder behind it. It
  // gives way as the mix gets louder too. Either way that much of a level that moved is its gain, and
  // not the mix going into it. Where its Auto gain was set otherwise, that is the change itself.
  const lift = last.lift && now.lift && last.lift.setDb === now.lift.setDb ? round(now.lift.addedDb - last.lift.addedDb, 1) : 0
  const level = out.averageDb !== undefined || out.peakDb !== undefined || out.lufs !== undefined || 'bands' in out
  return {
    sinceSec: Math.round((now.atMs - last.atMs) / 1000),
    ...(same ? { same: true } : out),
    ...(level && Math.abs(lift) >= SAME_LIFT_DB
      ? {
          limiter: `The limiter's Auto gain added ${Math.abs(lift)} dB ${lift < 0 ? 'less' : 'more'} than at the last listen: about that much of the level that moved is the limiter's own gain and not the mix going into it, which chain.in reads. It finds the piece's level as the piece plays, most of all the first time after something is painted, and gives way as the mix gets louder.`,
        }
      : {}),
    ...(otherStretch
      ? {
          note: `The last listen was to another stretch (${last.playing ? `from ${round(last.fromSec, 1)} s` : 'the timeline standing still'}, ${round(last.seconds, 1)} s long), so some of this is the music and not what you changed. Give the same fromSec and seconds to compare like with like.`,
        }
      : otherLoop
        ? {
            note: `The loop was ${last.brace ? `around ${round(last.brace.startSec, 2)} to ${round(last.brace.endSec, 2)} s` : 'the whole piece'} at the last listen and is ${now.brace ? `around ${round(now.brace.startSec, 2)} to ${round(now.brace.endSec, 2)} s` : 'the whole piece'} now, so some of this is the music and not what you changed. Listen twice under the same loop to compare like with like.`,
          }
        : otherStart
          ? {
              note: `${last.still ? 'The last listen started the timeline on this place from standing still and this one did not' : 'This listen started the timeline on this place from standing still and the last one did not'}: there the timeline was played into the place, or was already playing. So what rings on from before the place is in one and not in the other, and some of this is not what you changed. To compare like with like, give the same fromSec both times with the piece stopped.`,
            }
          : {}),
  }
}

// Listening --------------------------------------------------------------------------

/**
 * The stretch a listen reads: `frames` of what its ears capture, from one
 * frame of the audio clock on. The ears capture from before that, so nothing
 * of its first instant is lost, and what they caught right before it is
 * handed to the reading as what sounded there: a sound that was going is
 * then not cut where the stretch begins, and one that begins there counts in
 * full. Where the stretch begins is known only once the timeline runs, and
 * what came in before is held until then. Nothing of the sound is kept after
 * it is read.
 */
function stretchOf(frames: number) {
  let from: number | null = null
  let jump: number | null = null
  const held: (() => void)[] = []
  return {
    /**
     * Hands what an ear captures of the stretch to a reading; `heard` is called after each chunk that has
     * some of it, and not for what came before: a lead-in is not of the stretch.
     * `onTimeline`: what the ear hears is played by the timeline, so a jump of the playhead cuts it.
     */
    feed(ear: TakeRecorder, hearing: Hearing, onTimeline: boolean, heard?: () => void): void {
      // What the ear caught before the stretch: no more of it is kept than the reading takes.
      let before: [Float32Array, Float32Array][] = []
      let kept = 0
      const read = (chunk: TakeChunk) => {
        const left = chunk.channels[0]
        const right = chunk.channels[1] ?? left
        const skip = Math.max(0, Math.min(left.length, (from ?? 0) - chunk.startFrame))
        const count = Math.min(left.length - skip, frames - hearing.heardFrames)
        // What the timeline sounded before a jump of the playhead is another place of the piece.
        const cut = onTimeline && jump !== null ? Math.max(0, Math.min(skip, jump - chunk.startFrame)) : 0
        if (skip > cut && hearing.heardFrames === 0) {
          before.push([left.subarray(cut, skip), right.subarray(cut, skip)])
          kept += skip - cut
          while (before.length > 1 && kept - before[0][0].length >= hearing.leadFrames) kept -= before.shift()![0].length
        }
        if (count > 0) {
          if (hearing.heardFrames === 0 && kept > 0) hearing.precede(joined(before, 0, kept), joined(before, 1, kept))
          before = []
          kept = 0
          hearing.add(left.subarray(skip, skip + count), right.subarray(skip, skip + count))
          heard?.()
        }
      }
      ear.onChunk((chunk) => {
        ear.release(chunk.startFrame + chunk.channels[0].length)
        if (from === null) held.push(() => read(chunk))
        else read(chunk)
      })
    },
    /**
     * The stretch begins at this frame of the audio clock. `jumpFrame`: the playhead was moved at that
     * frame while the piece played, so what the timeline sounded before it is another place of the piece
     * and is not read with the stretch. The keys and the live input play on through a jump and keep it.
     */
    begin(frame: number, jumpFrame: number | null = null): void {
      from = frame
      jump = jumpFrame
      for (const read of held.splice(0)) read()
    },
  }
}

/** One side of what was caught in parts, as one. */
function joined(parts: [Float32Array, Float32Array][], side: 0 | 1, frames: number): Float32Array {
  const out = new Float32Array(frames)
  let at = 0
  for (const part of parts) {
    out.set(part[side], at)
    at += part[side].length
  }
  return out
}

/** The engines a listen is running on: one at a time, since each plays the timeline and puts it back. */
const listening = new WeakSet<LiveEngine>()

/** The channels that play under the master: every painted sound's (a merged channel once), the keys and the mic. */
function channelsUnderMaster(host: AgentHost, engine: LiveEngine): { channel: ListenChannel; soundId?: number; name: string }[] {
  const { score } = engine.arbiter
  const { sounds } = host.arrangement.snapshot
  const named = (id: number) => sounds.find((sound) => sound.sampleId === id)?.name ?? `Sample ${id}`
  const seen = new Set<number>()
  const out: { channel: ListenChannel; soundId?: number; name: string }[] = []
  for (const sound of sounds) {
    const { channel } = soundStrip(score, sound.sampleId)
    if (seen.has(channel) || !engine.channelStrip(channel)) continue
    seen.add(channel)
    out.push({ channel: 'sound', soundId: channel, name: named(channel) })
  }
  out.push({ channel: 'instrument', name: 'Keys' })
  if (engine.liveInputEnabled) out.push({ channel: 'input', name: 'Mic' })
  return out
}

/**
 * How far before a place the timeline is played into it: up to `LEAD_IN_SEC`, within the loop that plays
 * and not across its start, where the pass before is other music (or none). A place at the loop's end is
 * its start again, and with the loop off there is nothing to play from there.
 */
function leadInTo(sec: number, engine: LiveEngine): number {
  const brace = playedLoop()
  const start = brace?.startSec ?? 0
  const end = brace?.endSec ?? LOOP_LENGTH_SEC
  // A timeline that still holds another loop takes a playhead where that loop has it: nothing is led into there.
  const held = engine.engine.transport.loop
  if (held.enabled && Math.abs(held.lengthSec - (end - start)) > 1e-6) return 0
  if (!(sec > start) || sec >= end - 0.05) return 0
  return Math.min(LEAD_IN_SEC, sec - start)
}

/** Why a channel may have been silent, in what can be seen from here. */
function whySilent(host: AgentHost, engine: LiveEngine, channel: ListenChannel, soundId: number | null, played: boolean, notes: boolean): string {
  const state = host.state()
  if (channel === 'instrument') {
    if (notes) return 'The phrase made no sound at the keys\' output: the instrument may be muted, its level at 0, or the notes outside the range it sounds in (get_channel "instrument", get_mix).'
    return 'Nothing played the keys while this listened: give notes to play a phrase on them, or listen while the chords or the person play.'
  }
  if (channel === 'input') {
    return state.input.enabled
      ? 'The live input is on and nothing came in, or its strip is muted (get_mix).'
      : 'The live input is off: nothing comes in until the person switches it on (get_live_input).'
  }
  if (!played) return 'The timeline stood still while this listened, so only what was already ringing could be heard: leave play on, or start it with set_transport.'
  if (channel === 'sound' && soundId !== null) {
    const strip = engine.channelStrip(soundId)?.strip
    if (strip?.mute) return 'This sound is muted (set_sound_mix).'
    if (strip?.implicitlyMuted) return 'Another channel is soloed, so this one is silent (get_mix).'
    if (playedLoop()) {
      return 'No stroke of this sound played in the stretch that was listened to, or its level is at 0. The loop is around a part of the piece (timeline.loopBrace), and a stroke outside it is not heard: list_strokes says where its strokes lie, and set_loop_brace with whole true loops the whole piece again.'
    }
    return 'No stroke of this sound played in the stretch that was listened to, or its level is at 0: list_strokes says where its strokes lie, and fromSec starts the listen there.'
  }
  return 'Nothing sounded in the stretch that was listened to: the field may be empty there (list_strokes), everything muted, or the master turned down (get_mix).'
}

const BANDS_SAID = HEARING_BANDS.map((band, index) =>
  index === 0 ? `${band.id} ${band.fromHz} to ${band.toHz} Hz` : index === HEARING_BANDS.length - 1 ? `${band.id} above` : `${band.id} to ${band.toHz}`,
).join(', ')

export const listeningTools: AgentTool[] = [
  {
    name: 'listen',
    title: 'Listen to the piece or a channel',
    description: `Your ears, in numbers: no sound reaches you, so this plays the piece and measures what comes out. It starts the timeline when it stands still, listens for seconds, and puts the timeline back where it stood (play false listens to whatever sounds now). fromSec says where it listens from (the timeline is played into it from up to a second before: timeline.leadInSec); give the same fromSec and seconds again to hear the same stretch. Under a loop brace (set_loop_brace) only the brace plays: a fromSec outside it starts at its start, and timeline.loopBrace says where it is. channel "master", the default, is the whole mix as it goes out, with a line for each channel that plays under channels, the loudest first; "sound" with a soundId is one painted sound as it reaches the master, after its effects, pan and fader (a sound merged into another's channel hears that channel); "instrument" is the keys, and notes plays a phrase on them to listen to; "input" is the live input. Back comes level (dBFS, 0 is full scale and clips: peakDb, truePeakDb between the samples, averageDb over the stretch, loudestDb and quietestDb for its loudest and quietest 400 ms, and lufs, loudness as streaming services measure it: they play at about -14); spectrum (the level of each band: ${BANDS_SAID}; mostIn, the band with the most; brightnessHz, where the energy centres; tones, the pitches that stand out, each with its note in the piece's tuning, its cents off it and whether it is in the key); stereo (widthDb: null is mono or one side alone, about -12 narrow, 0 and up very wide; correlation: under 0 the sides cancel on one speaker; balanceDb: above 0 it leans right); overTime, the level step by step, which shows a swell, a pulse or a tail; and chain: the level and brightness going into the channel's effects and coming out of each, with changeDb for what each did (on the master the effect behind the vibe also has afterVibe, what the vibe handed it, and counts changeDb from that), and readings, what the effect's own display reads over the stretch (a compressor's gain reduction, where an LFO stands), lowest, highest and average; a numbered row of them is one list, each, of their averages. change says what moved since you last listened to the same channel. Work as someone with ears does: listen, change one thing, listen to the same stretch again, read change, then keep it, adjust it or undo. It measures and does not judge: tell the person what you measured in a few plain words and numbers, and leave beauty to their ears.`,
    area: 'mix',
    input: object({
      channel: choice('What to listen to. Default "master".', ['master', 'sound', 'instrument', 'input']),
      soundId: { ...SOUND_ID, description: 'For the "sound" channel: the painted sound to listen to.' },
      seconds: number(`How long to listen. Default ${DEFAULT_SECONDS}; with notes, the phrase and ${RING_SEC} s of its tail. A whole pass of the loop is loopLengthSec.`, {
        minimum: MIN_SECONDS,
        maximum: MAX_SECONDS,
      }),
      play: boolean('Play the timeline for the listen when it stands still. Default true; with notes, false.'),
      fromSec: number('Where on the timeline the listen starts. Default: where it is. While the piece already plays, the playhead jumps to the lead-in before it and plays on.', {
        minimum: 0,
        maximum: MAX_LOOP_LENGTH_SEC,
      }),
      notes: { ...PHRASE_NOTES_BRIEF, description: 'A phrase to play on the keys while listening, as play_notes takes it. With no channel given it listens to "instrument".' },
    }),
    needsAudio: true,
    run: async (args: ListenArgs, host) => {
      const engine = needEngine(host)
      if (host.state().audio.status === 'held') fail(AUDIO_HELD)
      const channel: ListenChannel = args.channel ?? (args.notes ? 'instrument' : 'master')
      if (channel === 'sound' && args.soundId == null) fail('The "sound" channel needs a soundId: which sound\'s strokes?')
      if (channel !== 'sound' && args.soundId != null) fail(`soundId goes with channel "sound"; this listens to "${channel}".`)
      withinLoop('fromSec', args.fromSec)
      // A take runs with the loop: the playhead is not moved from under it, and its Record is not answered by this.
      const taking = host.state().recording.state !== 'idle'
      if (taking && args.fromSec !== undefined) fail(TAKE_HOLDS)
      const play = (args.play ?? !args.notes) && !taking
      if (!play && args.fromSec !== undefined) fail('fromSec is where the timeline is played from: give play true with it, or leave it out.')
      if (args.fromSec !== undefined && !host.arrangement.snapshot.loopEnabled && args.fromSec >= LOOP_LENGTH_SEC - 0.05) {
        fail(`fromSec ${args.fromSec} is the end of the piece and the loop is off, so there is nothing after it to play: the piece is ${round(LOOP_LENGTH_SEC, 2)} s long.`)
      }
      const phraseSec = args.notes?.reduce((end, note) => Math.max(end, (note.atSec ?? 0) + note.durSec), 0) ?? 0
      const seconds = args.seconds ?? (args.notes ? Math.min(MAX_SECONDS, phraseSec + RING_SEC) : DEFAULT_SECONDS)
      if (listening.has(engine)) fail('Another listen is still running: wait for its answer, then listen again.')
      listening.add(engine)

      const under: { channel: ListenChannel; soundId?: number; name: string; ears: ChannelEars; hearing: Hearing }[] = []
      const watched: Watched[] = []
      let ears: ChannelEars | null = null
      let late: ReturnType<typeof setTimeout> | undefined
      let rest: ReturnType<typeof setTimeout> | undefined
      let ahead: ReturnType<typeof setTimeout> | undefined
      let closed = false
      const close = () => {
        if (closed) return
        closed = true
        clearTimeout(late)
        clearTimeout(rest)
        clearTimeout(ahead)
        for (const { stop } of watched) stop()
        ears?.close()
        for (const each of under) each.ears.close()
      }
      const piece = host.arrangement.piece
      let before = host.state()
      let stood = before.transport
      // Whether this started the timeline, and what became of it after: put back, or left to whoever took it over.
      let started = false
      /** Where a Stop came back to once this had started the timeline, at the tempo it had then: someone who moves the playhead moves that. */
      let startedAt = before.startSec
      let tempoThen = TEMPO_BPM
      let lengthThen = LOOP_LENGTH_SEC
      let after: 'back' | 'ended' | 'moved' | 'stopped' | 'paused' | 'take' | null = null
      /** Where this put the playhead, and where it was last put before, when it is left there with someone who took the timeline. */
      let leftPut = null as { nowSec: number; thenSec: number } | null
      const putBack = async () => {
        if (!started || after !== null || host.arrangement.piece !== piece) return
        const now = host.state()
        // With the loop off the timeline pauses by itself at its end: nobody took it.
        const ended = now.transport === 'paused' && !host.arrangement.snapshot.loopEnabled && now.playheadSec >= LOOP_LENGTH_SEC - 0.05
        // A tempo that changed meanwhile moved every time on the timeline with it, and a piece made
        // shorter than the place Stop comes back to took that to its start: neither is a hand on the playhead.
        const scale = tempoThen / TEMPO_BPM
        const placed = (sec: number) => (sec * scale >= LOOP_LENGTH_SEC ? 0 : sec * scale)
        // Someone who put the playhead elsewhere while it played keeps it there.
        const elsewhere = Math.abs(now.startSec - placed(startedAt)) > 1e-6
        // Still as this left it: someone who stopped or paused it meanwhile has it where they want it,
        // and a take that began runs with the loop.
        if (now.transport !== 'playing' && !ended) after = now.transport
        else if (now.recording.state !== 'idle') after = 'take'
        if (after !== null) {
          // The place this last put the playhead, to play into the place it listens from, stays with them:
          // nothing of theirs is moved, a second Stop least of all, and the answer says where it was put.
          const back = placed(before.startSec)
          if (!elsewhere && round(now.startSec, 2) !== round(back, 2)) leftPut = { nowSec: now.startSec, thenSec: back }
          return
        }
        after = elsewhere ? 'moved' : ended ? 'ended' : 'back'
        host.setTransport(stood)
        await host.settle()
        // A Stop begins the piece again at its first pass: it stood in the one it is put back in.
        if (host.state().pass !== before.pass) host.setPass(before.pass)
        if (elsewhere) {
          // Run into its end after that, a piece that was paused stands at the end: it goes where they put it.
          if (ended && stood === 'paused') host.seek(now.startSec)
        } else if (stood === 'paused' || args.fromSec !== undefined) {
          // Stopped, the playhead is back where it was last put: that is before `fromSec` when this put it there.
          // Paused, it is put where it was paused, and the Stop after it comes back to there.
          host.seek(placed(stood === 'paused' ? before.playheadSec : before.startSec))
        }
        await host.settle()
      }

      try {
        await engine.whenRendered()
        const sound = channel === 'sound' ? findSound(host, args.soundId!) : null
        // The channel a sound plays through: its own, or the one it was merged into.
        const heardId = sound ? soundStrip(engine.arbiter.score, sound.id).channel : null
        ears =
          (await engine.openEars(channel, heardId, { chain: true })) ??
          fail(
            `"${sound?.name}" has no channel yet: nothing is painted with it, so nothing of it plays. Paint it first (add_strokes); get_sound with analyze measures the sound itself.`,
          )
        const rate = engine.context.sampleRate
        const frames = Math.round(seconds * rate)
        // Every reading begins on the stretch's first frame, with what the ear caught before it for what
        // sounded there: a hit on that frame counts in full, and a sound that was going is not cut.
        const brief: HearingOptions = { ...BRIEF, begins: true }
        if (channel === 'master') {
          const opened = await Promise.allSettled(
            channelsUnderMaster(host, engine).map(async (each) => ({ each, ears: await engine.openEars(each.channel, each.soundId ?? null) })),
          )
          for (const one of opened) {
            if (one.status === 'fulfilled' && one.value.ears) under.push({ ...one.value.each, ears: one.value.ears, hearing: new Hearing(rate, brief) })
          }
          // One that could not be opened fails the listen; those that were are closed with the rest.
          for (const one of opened) if (one.status === 'rejected') throw one.reason
        }
        const out = new Hearing(rate, { begins: true })
        const into = ears.into ? new Hearing(rate, brief) : null
        const afterEach = ears.after.map(() => new Hearing(rate, brief))
        // What an effect is handed, where that is not what the one in front of it put out (`ChannelEars.after`).
        const handedEach = ears.after.map((point) => (point.before ? new Hearing(rate, brief) : null))
        for (const { device } of ears.after) if (isMeteredDevice(device) && !device.bypass) watched.push(watch(device))

        const stretch = stretchOf(frames)
        let enough: (came: boolean) => void = () => {}
        const came = new Promise<boolean>((resolve) => {
          enough = resolve
        })
        // The stretch is in when every ear has it. They post the same chunk one after another, so the
        // others are given a moment for theirs once the ear at the output is full, and no longer.
        const handed = handedEach.filter((hearing): hearing is Hearing => hearing !== null)
        const every = [out, ...(into ? [into] : []), ...afterEach, ...handed, ...under.map((each) => each.hearing)]
        const whole = () => {
          if (out.heardFrames < frames) return
          if (every.every((hearing) => hearing.heardFrames >= frames)) enough(true)
          else rest ??= setTimeout(() => enough(true), LAST_CHUNK_MS)
        }
        const onTimeline = channel === 'master' || channel === 'sound'
        stretch.feed(ears.out, out, onTimeline, () => {
          // An effect's readings are taken as the sound comes in, a dozen times a second.
          watched.forEach(take)
          whole()
        })
        if (into && ears.into) stretch.feed(ears.into, into, onTimeline, whole)
        ears.after.forEach(({ ear, before }, index) => {
          stretch.feed(ear, afterEach[index], onTimeline, whole)
          const hearing = handedEach[index]
          if (before && hearing) stretch.feed(before, hearing, onTimeline, whole)
        })
        for (const each of under) stretch.feed(each.ears.out, each.hearing, each.channel === 'sound', whole)
        // The ears capture from before the stretch, so its first instant is in what they hold, and so is
        // what sounded right before it.
        for (const ear of [
          ears.out,
          ...(ears.into ? [ears.into] : []),
          ...ears.after.flatMap((point) => (point.before ? [point.ear, point.before] : [point.ear])),
          ...under.map((each) => each.ears.out),
        ]) {
          ear.start()
        }
        await new Promise((resolve) => setTimeout(resolve, EARS_FIRST_MS))

        if (host.arrangement.piece !== piece) fail('Another piece took the field as this began to listen, so nothing was played: listen again.')
        // How the timeline stands is read here, right before it is started or moved: what the person did
        // with it while the ears were opened is theirs, and a take that began then runs with the loop.
        before = host.state()
        stood = before.transport
        startedAt = before.startSec
        tempoThen = TEMPO_BPM
        lengthThen = LOOP_LENGTH_SEC
        const free = before.recording.state === 'idle'
        if (!free && args.fromSec !== undefined) fail(TAKE_HOLDS)
        const starts = play && free && stood !== 'playing'
        const jumps = play && free && stood === 'playing' && args.fromSec !== undefined
        // A place it is given is played into from a lead-in before it. Given none, it plays from where the
        // timeline stands and puts the playhead nowhere: whoever stops it meanwhile has it where they left it.
        const leadSec = args.fromSec !== undefined && (starts || jumps) ? leadInTo(args.fromSec, engine) : 0
        let moved = false
        if (starts) {
          if (args.fromSec !== undefined) host.seek(args.fromSec - leadSec)
          host.setTransport('playing')
          started = true
          await host.settle()
          if (!(await waitUntil(() => host.state().transport === 'playing', START_WAIT_SEC))) {
            const atEnd = !host.arrangement.snapshot.loopEnabled && host.state().playheadSec >= LOOP_LENGTH_SEC - 0.05
            // It never ran, so there is nothing to put back but the playhead this moved.
            started = false
            if (host.state().transport !== stood) {
              host.setTransport(stood)
              await host.settle()
              if (host.state().pass !== before.pass) host.setPass(before.pass)
            }
            if (args.fromSec !== undefined) host.seek(stood === 'paused' ? before.playheadSec : before.startSec)
            await host.settle()
            fail(
              atEnd
                ? 'The piece stands at its end and the loop is off, so there is nothing after it to play: give fromSec to say where to listen from.'
                : 'The timeline did not start playing, so there was nothing to listen to. Start it with set_transport and listen again.',
            )
          }
          startedAt = host.state().startSec
          tempoThen = TEMPO_BPM
          lengthThen = LOOP_LENGTH_SEC
          // In a Link session a Play waits for its place in the session's bar: the timeline runs once it is pinned to the clock.
          if (host.state().link.status === 'on' && !(await waitUntil(() => engine.engine.transport.anchor !== null, LINK_WAIT_SEC))) {
            fail('The timeline is waiting for its place in the Link session\'s bar and has not started: listen again, or with play false for what sounds now.')
          }
        } else if (jumps) {
          host.seek(args.fromSec! - leadSec)
          moved = true
          await host.settle()
        }
        const playing = host.state().transport === 'playing'
        // Where the timeline was pinned to the audio clock when this started or moved it: the stretch begins there, to the frame.
        const anchor = playing && (starts || moved) ? engine.engine.transport.anchor : null
        const place = engine.placeAt(engine.currentTime)
        // The engine counts from the start of the loop that plays, which under a loop brace is the brace's
        // start (`audio/loop-brace.ts`): what is said of the timeline is said in the piece's seconds.
        const braceThen = playedLoop()
        // The lead-in is played first: the stretch begins where the timeline reaches the place itself.
        // A playhead that did not land where it was put is read from where it landed.
        const landedSec = pieceSecOf(anchor?.positionSec ?? place.positionSec)
        const ledSec = anchor && args.fromSec !== undefined && Math.abs(landedSec - (args.fromSec - leadSec)) <= 0.05 ? leadSec : 0
        const fromSec = landedSec + ledSec
        const pinnedAt = anchor?.contextTime ?? engine.currentTime
        // Where nothing pinned it, the stretch begins now.
        const beginsAt = pinnedAt + ledSec / engine.engine.transport.rate
        stretch.begin(Math.round(beginsAt * rate), moved ? Math.round(pinnedAt * rate) : null)
        // A stretch that begins ahead of now, after a lead-in or a start on a Link session's bar, is
        // waited for as well, and a phrase is played when the stretch begins, not before it.
        const aheadMs = anchor ? Math.max(0, beginsAt - engine.currentTime) * 1000 : 0
        late = setTimeout(() => enough(false), aheadMs + seconds * 1000 + LISTEN_GRACE_MS)
        const { notes: phrase } = args
        if (phrase && aheadMs > 0) ahead = setTimeout(() => playPhrase(host.noteRouter, phrase), aheadMs)
        else if (phrase) playPhrase(host.noteRouter, phrase)

        const all = await came
        const stillPlaying = host.state().transport === 'playing'
        close()
        await putBack()
        if (!all) {
          fail(
            engine.context.state === 'running'
              ? `Only ${round(out.heardFrames / rate, 1)} of ${seconds} seconds came through: the audio is not keeping up, or the page was put to sleep. Try again, with fewer seconds.`
              : AUDIO_HELD,
          )
        }
        if (host.arrangement.piece !== piece) fail('Another piece took the field while this listened, so what was heard is of neither.')

        const heard = out.read()
        const key = host.state().scale
        // What was heard is judged in the tuning it plays in as the listen ends: the keys' own (Equal under a kit),
        // one sound's as its audio was rendered, or the piece's, with the chord the loop plays then under By ear.
        const tuning = channel === 'instrument' ? host.keyTuning() : host.soundTuning(sound?.id)
        // What the master's limiter added over the stretch, where its Auto gain is on: the last of them is the piece's.
        const lifting = (channel === 'master' ? watched : []).filter(
          ({ device }) => device.id === MASTER_LIMITER && LIMITER_AUTO_GAIN in device.params && device.getParam(LIMITER_AUTO_GAIN) > 0,
        )
        const limiter = lifting[lifting.length - 1]
        const lifted = limiter?.seen.get(LIMITER_LIFT_METER)
        const now: Remembered = {
          atMs: Date.now(),
          fromSec,
          seconds: heard.seconds,
          playing,
          still: starts && playing && round(ledSec, 2) === 0,
          brace: playing ? braceThen : null,
          heard,
          ...(limiter && lifted ? { lift: { addedDb: lifted.sum / lifted.count, setDb: limiter.device.getParam(LIMITER_AUTO_GAIN) } } : {}),
        }
        const memory = memoryOf(host)
        const memoryKey = `${piece}:${channel}:${heardId ?? ''}`
        const last = memory.get(memoryKey)
        memory.set(memoryKey, now)
        const change = last ? changeSince(last, now) : null

        const notes: string[] = []
        if (heard.silent) notes.push(`Silent: nothing above ${HEARING_SILENCE_DB} dBFS came out. ${whySilent(host, engine, channel, heardId, playing, Boolean(args.notes))}`)
        if (heard.overs > 0) {
          notes.push(
            channel === 'master'
              ? `${heard.overs} samples stood at full scale: it clips.`
              : `${heard.overs} samples stood at full scale or over it on this channel. Nothing clips there, but it is as loud as a channel should go: the master is where it would.`,
          )
        }
        if (heard.broken > 0) notes.push(`${heard.broken} samples were no numbers at all: an effect on this channel is broken. Bypass its effects one at a time (update_effect) to find which.`)
        if (!heard.silent && heard.correlation !== null && heard.correlation < 0) notes.push('The two sides work against each other (correlation under 0): on one speaker part of this cancels.')
        if (!heard.silent && Math.abs(heard.balanceDb) >= 60) notes.push(`Only the ${heard.balanceDb < 0 ? 'left' : 'right'} side sounds.`)
        if (Math.abs(heard.dc) >= 0.01) notes.push(`A DC offset of ${round(heard.dc, 3)}: an effect is pushing the wave off centre.`)
        // A loop the timeline holds takes a playhead put outside it to its own start. The end of a loop
        // that starts at 0 is its start; a loop brace's start is not as far from a time as the brace is long.
        const loopSec = place.loopSec
        const apart = args.fromSec === undefined || !anchor ? 0 : Math.abs(fromSec - args.fromSec)
        if (Math.min(apart, loopSec && !braceThen ? Math.abs(loopSec - apart) : apart) > 0.05) {
          notes.push(
            braceThen
              ? `fromSec ${args.fromSec} is outside the loop brace (${round(braceThen.startSec, 2)} to ${round(braceThen.endSec, 2)} s), so this was played from ${round(fromSec, 2)} s. set_loop_brace with whole true loops the whole piece again.`
              : `fromSec ${args.fromSec} is outside the loop the timeline holds, so this was played from ${round(fromSec, 2)} s.`,
          )
        }
        if (playing && (TEMPO_BPM !== tempoThen || LOOP_LENGTH_SEC !== lengthThen)) {
          notes.push('The tempo or the length of the piece was changed while this listened, so the stretch is not one stretch of it: listen again.')
        } else if (playing && !sameBrace(playedLoop(), braceThen)) {
          notes.push('The loop was put around another part of the piece while this listened, so the stretch is not one stretch of it: listen again.')
        }
        // Paused again, the piece stands where it was paused, and that is where its Stop now comes back to.
        const stopMoved = stood === 'paused' && Math.abs(before.startSec - before.playheadSec) > 1e-6
        const stopNow = stopMoved ? ` Stop now comes back to there, not to ${round(before.startSec, 2)} s where it began.` : ''
        // Left to someone else, the playhead was still last put where this put it.
        const putSaid = leftPut ? ` This listen put the playhead at ${round(leftPut.nowSec, 2)} s; before, it was last put at ${round(leftPut.thenSec, 2)} s.` : ''
        if (after === 'back') notes.push(`The timeline was played for this and is ${stood} again where it stood.${stopNow}`)
        if (after === 'ended') {
          notes.push(
            `The loop is off and the piece ended ${round(Math.max(0, lengthThen - fromSec), 2)} s into the listen: the rest of the stretch is of the timeline standing still. It is ${stood} again where it stood.${stopNow}`,
          )
        }
        if (after === 'moved') {
          notes.push(`Someone moved the playhead while this listened, so the stretch is not one stretch of the timeline: listen again. The timeline is ${stood} again, where they put it.`)
        }
        if (after === 'stopped' || after === 'paused') {
          notes.push(
            `The timeline was played for this and was ${after} by someone else meanwhile, so it is left as they have it.${stillPlaying ? '' : ' That was before the listen ended: the rest of the stretch is of the timeline standing still.'}${putSaid}`,
          )
        }
        if (after === 'take') notes.push(`The timeline was played for this, and a take began while it listened: it plays on for the take.${putSaid}`)
        if (moved) notes.push(`The piece was playing, so the playhead was moved to ${round(fromSec - ledSec, 2)} s for this and plays on from there.`)
        if (!heard.silent && last?.heard.silent) notes.push('The last listen to this channel was silent, so there is nothing to compare with.')
        if (sound && heardId !== sound.id) notes.push(`"${sound.name}" plays through the channel of sound ${heardId}, with the other sounds merged into it: this is that channel.`)

        const strip = channel === 'instrument' ? engine.synth.strip : channel === 'input' ? engine.input.strip : heardId !== null ? engine.channelStrip(heardId)?.strip : null
        const effects = ears.after.map(({ device }, index) => {
          const read = afterEach[index].read()
          const given = handedEach[index]?.read()
          const previous = given ?? (index === 0 ? into?.read() : afterEach[index - 1].read())
          const display = watched.find((each) => each.device === device)
          const reads = display ? readingsOf(display) : null
          return {
            index,
            deviceId: device.id,
            name: describeFactoryDevice(device.id)?.name ?? engine.engine.devices.get(device.id)?.name ?? device.id,
            ...(device.bypass ? { bypassed: true } : {}),
            ...brieflyOf(read),
            // The vibe's medium stands in front of it: what the medium handed it, which its change is counted from.
            ...(given ? { afterVibe: brieflyOf(given) } : {}),
            ...(previous && !previous.silent && !read.silent ? { changeDb: round(read.averageDb - previous.averageDb, 1) } : {}),
            ...(reads ? { readings: reads } : {}),
          }
        })
        // Round the loop it played on: the whole piece from 0, or the brace from its start.
        const loopFrom = braceThen?.startSec ?? 0
        const toSec =
          after === 'ended' ? LOOP_LENGTH_SEC : loopSec ? loopFrom + ((fromSec - loopFrom + heard.seconds) % loopSec) : fromSec + heard.seconds

        return {
          heard: channel,
          ...(sound ? { sound: { soundId: sound.id, name: sound.name } } : {}),
          seconds: round(heard.seconds, 2),
          timeline: {
            played: playing,
            ...(playing ? { fromSec: round(fromSec, 2), toSec: round(toSec, 2), loopLengthSec: round(LOOP_LENGTH_SEC, 2) } : {}),
            // How long the timeline was played before `fromSec`, to play into it.
            ...(playing && round(ledSec, 2) > 0 ? { leadInSec: round(ledSec, 2) } : {}),
            // The part of the piece it came round on, where the loop is around a part (set_loop_brace).
            ...(playing && braceThen ? { loopBrace: loopBraceOf(braceThen) } : {}),
          },
          ...(args.notes ? { phrase: { notes: args.notes.length, lengthSec: round(phraseSec, 2) } } : {}),
          key: chordKeyName(key),
          ...(heard.silent
            ? { silent: true }
            : {
                level: levelOf(heard),
                spectrum: spectrumOf(heard, key, tuning),
                stereo: stereoOf(heard),
                overTime: { stepSec: round(heard.overTime.stepSec, 2), db: heard.overTime.db.map((value) => db(Math.max(value, -120))) },
              }),
          ...(strip ? { strip: { level: round(strip.level, 4), pan: round(strip.pan, 4), mute: strip.mute, solo: strip.solo } } : {}),
          ...(effects.length > 0 && into ? { chain: { in: brieflyOf(into.read()), effects } } : {}),
          ...(channel === 'master'
            ? {
                channels: under
                  .map(({ channel: each, soundId, name, hearing }) => ({ each, soundId, name, read: hearing.read() }))
                  .sort((a, b) => b.read.averageDb - a.read.averageDb)
                  .map(({ each, soundId, name, read }) => ({
                    channel: each,
                    ...(soundId !== undefined ? { soundId } : {}),
                    name,
                    ...brieflyOf(read),
                    ...(read.silent ? {} : { mostIn: mostIn(read), widthDb: db(read.widthDb) }),
                  })),
              }
            : {}),
          ...(change ? { change } : {}),
          ...(notes.length > 0 ? { notes } : {}),
        }
      } catch (error) {
        close()
        await putBack()
        throw error
      } finally {
        // Held until the timeline is back: a second listen would take where this one left it for where it stood.
        listening.delete(engine)
      }
    },
  },
]
