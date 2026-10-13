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

import { soundStrip } from '@/audio/arrangement-score'
import { chordKeyName } from '@/audio/chords'
import { describeFactoryDevice } from '@/audio/factory'
import { HEARING_BANDS, HEARING_SILENCE_DB, Hearing, type Heard, type HearingBand, type HearingOptions } from '@/audio/hearing'
import type { ChannelEars, EffectChannel, LiveEngine } from '@/audio/live-engine'
import { inScale, type ScaleLock } from '@/audio/play-tools'
import type { TakeRecorder } from '@/audio/take-recorder'
import { LOOP_LENGTH_SEC, MAX_LOOP_LENGTH_SEC } from '@/audio/tempo'

import type { AgentHost } from '../host'
import { boolean, choice, fail, number, object, round, type AgentTool } from '../tool'
import { PHRASE_NOTES, playPhrase, type PhraseNote } from './playing'
import { AUDIO_HELD, SOUND_ID, findSound, needEngine, waitUntil, withinLoop } from './shared'

const DEFAULT_SECONDS = 4
const MIN_SECONDS = 0.5
const MAX_SECONDS = 60
/** How long a phrase is listened to after its last note is let go, when no length is given: its tail. */
const RING_SEC = 2
/** How much longer than the listen itself the sound is waited for before the audio is taken not to be running. */
const LISTEN_GRACE_MS = 5000
/** How long the transport is given to start. */
const START_WAIT_SEC = 2
/** A difference from the last listen smaller than this is the same reading. */
const SAME_DB = 0.3
const SAME_HZ_RATIO = 0.03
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

/** The spectrum of what was heard as a tool says it: each band, where the weight is, and the pitches that stand out. */
export function spectrumOf(heard: Heard, key: ScaleLock) {
  return {
    ...Object.fromEntries(HEARING_BANDS.map((band) => [band.id, db(Math.max(heard.bands[band.id], EMPTY_BAND_DB))])),
    mostIn: mostIn(heard),
    brightnessHz: hz(heard.brightnessHz),
    tones: heard.tones.map((tone) => ({
      hz: round(tone.hz, 1),
      note: tone.note,
      cents: tone.cents,
      db: db(tone.db),
      inKey: inScale(Math.round(69 + 12 * Math.log2(tone.hz / 440)), key),
    })),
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

/** A reading that is one of several packed into a picture (a spectrum's points): drawn, and no number to read. */
const PICTURE = /\b\d+ to \d+$/

interface Watched {
  device: MeteredDevice
  names: string[]
  stop: () => void
  seen: Map<string, { low: number; high: number; sum: number; count: number }>
}

/** Keeps the readings of a device fresh; it reports none while nobody watches. */
function watch(device: MeteredDevice): Watched {
  const names = Object.keys(device.meters).filter((name) => !PICTURE.test(device.meters[name].name))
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

/** What a device's display read over the listen, by the name each reading has on it. */
function readingsOf(watched: Watched): Record<string, unknown> | null {
  const out: Record<string, unknown> = {}
  for (const name of watched.names) {
    const seen = watched.seen.get(name)
    if (!seen) continue
    const { name: label, unit } = watched.device.meters[name]
    const places = unit === 'dB' ? 1 : 3
    const units = unit ? { unit } : {}
    const low = round(seen.low, places)
    const high = round(seen.high, places)
    // One that stood still, to the place it is read to, is one number.
    out[label] = low === high ? { value: low, ...units } : { low, high, average: round(seen.sum / seen.count, places), ...units }
  }
  return Object.keys(out).length > 0 ? out : null
}

// The last listen -----------------------------------------------------------------------

interface Remembered {
  atMs: number
  fromSec: number
  seconds: number
  playing: boolean
  heard: Heard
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
  const moved = (before: number | null, after: number | null) =>
    before !== null && after !== null && Number.isFinite(before) && Number.isFinite(after) && Math.abs(after - before) >= SAME_DB
      ? round(after - before, 1)
      : undefined
  const bands = Object.fromEntries(
    HEARING_BANDS.flatMap((band) => {
      const by = moved(Math.max(last.heard.bands[band.id], EMPTY_BAND_DB), Math.max(now.heard.bands[band.id], EMPTY_BAND_DB))
      return by === undefined ? [] : [[band.id, by]]
    }),
  )
  const brighter = now.heard.brightnessHz - last.heard.brightnessHz
  const out = {
    averageDb: moved(last.heard.averageDb, now.heard.averageDb),
    peakDb: moved(last.heard.peakDb, now.heard.peakDb),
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
  return {
    sinceSec: Math.round((now.atMs - last.atMs) / 1000),
    ...(same ? { same: true } : out),
    ...(otherStretch
      ? {
          note: `The last listen was to another stretch (${last.playing ? `from ${round(last.fromSec, 1)} s` : 'the timeline standing still'}, ${round(last.seconds, 1)} s long), so some of this is the music and not what you changed. Give the same fromSec and seconds to compare like with like.`,
        }
      : {}),
  }
}

// Listening --------------------------------------------------------------------------

/** Hands what an ear captures to a reading, up to `frames` of it, and lets go of it at once. */
function feed(ear: TakeRecorder, hearing: Hearing, frames: number, heard?: () => void): void {
  ear.onChunk((chunk) => {
    const left = chunk.channels[0]
    const right = chunk.channels[1] ?? left
    const room = frames - hearing.heardFrames
    if (room > 0) {
      if (room < left.length) hearing.add(left.subarray(0, room), right.subarray(0, room))
      else hearing.add(left, right)
    }
    ear.release(chunk.startFrame + left.length)
    heard?.()
  })
}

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
    description: `Your ears, in numbers: no sound reaches you, so this plays the piece and measures what comes out. It starts the timeline when it stands still, listens for seconds, and puts the timeline back where it stood (play false listens to whatever sounds now). channel "master", the default, is the whole mix as it goes out, with a line for each channel that plays under channels, the loudest first; "sound" with a soundId is one painted sound as it reaches the master, after its effects, pan and fader (a sound merged into another's channel hears that channel); "instrument" is the keys, and notes plays a phrase on them to listen to; "input" is the live input. Back comes level (dBFS, 0 is full scale and clips: peakDb, truePeakDb between the samples, averageDb over the stretch, loudestDb and quietestDb for its loudest and quietest 400 ms, and lufs, loudness as streaming services measure it: they play at about -14); spectrum (the level of each band: ${BANDS_SAID}; mostIn, the band with the most; brightnessHz, where the energy centres; tones, the pitches that stand out, each with its note, how many cents it is off the note and whether the note is in the piece's key); stereo (widthDb: null is mono, about -12 narrow, 0 and up very wide; correlation: under 0 the sides cancel on one speaker; balanceDb: above 0 it leans right); overTime, the level step by step, which shows a swell, a pulse or a tail; and chain: the level and brightness going into the channel's effects and coming out of each, with changeDb for what each did, and readings, what the effect's own display reads over the stretch (a compressor's gain reduction, where an LFO stands), lowest, highest and average. A display that is a picture is left out. change says what moved since you last listened to the same channel. Work as someone with ears does: listen, change one thing, listen to the same stretch again, read change, then keep it, adjust it or undo. It measures and does not judge: tell the person what you measured in a few plain words, with the numbers that matter, and leave whether it is beautiful to their ears.`,
    area: 'mix',
    input: object({
      channel: choice('What to listen to. Default "master": the whole mix as it goes out.', ['master', 'sound', 'instrument', 'input']),
      soundId: { ...SOUND_ID, description: 'For the "sound" channel: the painted sound to listen to.' },
      seconds: number(`How long to listen. Default ${DEFAULT_SECONDS}; with notes, the phrase and ${RING_SEC} s of its tail. A whole pass of the loop is loopLengthSec.`, {
        minimum: MIN_SECONDS,
        maximum: MAX_SECONDS,
      }),
      play: boolean('Play the timeline for the listen when it stands still, and put it back after. Default true; with notes, false.'),
      fromSec: number('Where on the timeline the listen starts: the playhead is put there first. Default: where it is.', {
        minimum: 0,
        maximum: MAX_LOOP_LENGTH_SEC,
      }),
      notes: { ...PHRASE_NOTES, description: 'A phrase to play on the keys while listening, as play_notes takes it. With no channel given it listens to "instrument".' },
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
      if (taking && args.fromSec !== undefined) fail('A take is being recorded, so the playhead stays where it is: listen without fromSec.')
      const phraseSec = args.notes?.reduce((end, note) => Math.max(end, (note.atSec ?? 0) + note.durSec), 0) ?? 0
      const seconds = args.seconds ?? (args.notes ? Math.min(MAX_SECONDS, phraseSec + RING_SEC) : DEFAULT_SECONDS)
      const play = (args.play ?? !args.notes) && !taking

      await engine.whenRendered()
      const sound = channel === 'sound' ? findSound(host, args.soundId!) : null
      // The channel a sound plays through: its own, or the one it was merged into.
      const heardId = sound ? soundStrip(engine.arbiter.score, sound.id).channel : null
      const piece = host.arrangement.piece
      const ears =
        (await engine.openEars(channel, heardId, { chain: true })) ??
        fail(
          `"${sound?.name}" has no channel yet: nothing is painted with it, so nothing of it plays. Paint it first (add_strokes); get_sound with analyze measures the sound itself.`,
        )
      const under: { channel: ListenChannel; soundId?: number; name: string; ears: ChannelEars; hearing: Hearing }[] = []
      const watched: Watched[] = []
      let late: ReturnType<typeof setTimeout> | undefined
      const before = host.state()
      const stood = before.transport
      const stoodAt = { playheadSec: before.playheadSec, startSec: before.startSec }
      let started = false
      const putBack = async () => {
        if (!started || host.arrangement.piece !== piece) return
        // Still as this left it: someone who stopped or paused it meanwhile has it where they want it.
        if (host.state().transport !== 'playing') return
        host.setTransport(stood)
        await host.settle()
        // Stopped, the playhead is back where it was last put: that is `fromSec` when this put it there.
        const back = stood === 'paused' ? stoodAt.playheadSec : stoodAt.startSec
        if (stood === 'paused' || args.fromSec !== undefined) host.seek(back)
        await host.settle()
      }
      let closed = false
      const close = () => {
        if (closed) return
        closed = true
        clearTimeout(late)
        for (const { stop } of watched) stop()
        ears.close()
        for (const each of under) each.ears.close()
      }

      try {
        if (channel === 'master') {
          const opened = await Promise.all(
            channelsUnderMaster(host, engine).map(async (each) => ({ each, ears: await engine.openEars(each.channel, each.soundId ?? null) })),
          )
          for (const { each, ears: its } of opened) {
            if (its) under.push({ ...each, ears: its, hearing: new Hearing(engine.context.sampleRate, BRIEF) })
          }
        }
        const rate = engine.context.sampleRate
        const frames = Math.round(seconds * rate)
        const out = new Hearing(rate)
        const into = ears.into ? new Hearing(rate, BRIEF) : null
        const after = ears.after.map(() => new Hearing(rate, BRIEF))
        for (const { device } of ears.after) if (isMeteredDevice(device) && !device.bypass) watched.push(watch(device))

        if (play && stood !== 'playing') {
          if (args.fromSec !== undefined) host.seek(args.fromSec)
          host.setTransport('playing')
          started = true
          await host.settle()
          await waitUntil(() => host.state().transport === 'playing', START_WAIT_SEC)
        } else if (play && args.fromSec !== undefined) {
          host.seek(args.fromSec)
          await host.settle()
        }
        const playing = host.state().transport === 'playing'
        const fromSec = engine.placeAt(engine.currentTime).positionSec

        const enough = new Promise<boolean>((resolve) => {
          feed(ears.out, out, frames, () => {
            // An effect's readings are taken as the sound comes in, a dozen times a second.
            watched.forEach(take)
            if (out.heardFrames >= frames) resolve(true)
          })
          late = setTimeout(() => resolve(false), seconds * 1000 + LISTEN_GRACE_MS)
        })
        if (into && ears.into) feed(ears.into, into, frames)
        ears.after.forEach(({ ear }, index) => feed(ear, after[index], frames))
        for (const each of under) feed(each.ears.out, each.hearing, frames)
        for (const ear of [ears.out, ...(ears.into ? [ears.into] : []), ...ears.after.map((point) => point.ear), ...under.map((each) => each.ears.out)]) {
          ear.start()
        }
        if (args.notes) playPhrase(host.noteRouter, args.notes)

        const came = await enough
        const toSec = engine.placeAt(engine.currentTime).positionSec
        close()
        await putBack()
        if (!came) {
          fail(
            engine.context.state === 'running'
              ? `Only ${round(out.heardFrames / rate, 1)} of ${seconds} seconds came through: the audio is not keeping up, or the page was put to sleep. Try again, with fewer seconds.`
              : AUDIO_HELD,
          )
        }
        if (host.arrangement.piece !== piece) fail('Another piece took the field while this listened, so what was heard is of neither.')

        const heard = out.read()
        const key = host.state().scale
        const now: Remembered = { atMs: Date.now(), fromSec, seconds: heard.seconds, playing, heard }
        const memory = memoryOf(host)
        const memoryKey = `${piece}:${channel}:${heardId ?? ''}`
        const last = memory.get(memoryKey)
        memory.set(memoryKey, now)
        const change = last ? changeSince(last, now) : null

        const notes: string[] = []
        if (heard.silent) notes.push(`Silent: nothing above ${HEARING_SILENCE_DB} dBFS came out. ${whySilent(host, engine, channel, heardId, playing, Boolean(args.notes))}`)
        if (heard.overs > 0) notes.push(`${heard.overs} samples stood at full scale: it clips.`)
        if (!heard.silent && heard.correlation !== null && heard.correlation < 0) notes.push('The two sides work against each other (correlation under 0): on one speaker part of this cancels.')
        if (Math.abs(heard.dc) >= 0.01) notes.push(`A DC offset of ${round(heard.dc, 3)}: an effect is pushing the wave off centre.`)
        if (started) notes.push(`The timeline was played for this and is ${stood} again where it stood.`)
        if (!heard.silent && last?.heard.silent) notes.push('The last listen to this channel was silent, so there is nothing to compare with.')
        if (sound && heardId !== sound.id) notes.push(`"${sound.name}" plays through the channel of sound ${heardId}, with the other sounds merged into it: this is that channel.`)

        const strip = channel === 'instrument' ? engine.synth.strip : channel === 'input' ? engine.input.strip : heardId !== null ? engine.channelStrip(heardId)?.strip : null
        const effects = ears.after.map(({ device }, index) => {
          const read = after[index].read()
          const previous = index === 0 ? into?.read() : after[index - 1].read()
          const display = watched.find((each) => each.device === device)
          const reads = display ? readingsOf(display) : null
          return {
            index,
            deviceId: device.id,
            name: describeFactoryDevice(device.id)?.name ?? engine.engine.devices.get(device.id)?.name ?? device.id,
            ...(device.bypass ? { bypassed: true } : {}),
            ...brieflyOf(read),
            ...(previous && !previous.silent && !read.silent ? { changeDb: round(read.averageDb - previous.averageDb, 1) } : {}),
            ...(reads ? { readings: reads } : {}),
          }
        })

        return {
          heard: channel,
          ...(sound ? { sound: { soundId: sound.id, name: sound.name } } : {}),
          seconds: round(heard.seconds, 2),
          timeline: {
            played: playing,
            ...(playing ? { fromSec: round(fromSec, 2), toSec: round(toSec, 2), loopLengthSec: round(LOOP_LENGTH_SEC, 2) } : {}),
          },
          ...(args.notes ? { phrase: { notes: args.notes.length, lengthSec: round(phraseSec, 2) } } : {}),
          key: chordKeyName(key),
          ...(heard.silent
            ? { silent: true }
            : {
                level: levelOf(heard),
                spectrum: spectrumOf(heard, key),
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
      }
    },
  },
]
