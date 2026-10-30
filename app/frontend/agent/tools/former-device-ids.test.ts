// Three effects were renamed (`dattorro` to `plate-reverb`, `zita-rev1` to
// `hall-reverb`, `limiter-1176` to `fet-limiter`). What was saved, made and
// starred before then still opens as it was, and a call that names one of
// them by its old id still finds it. The fixture is what the build before the
// rename kept: a saved piece with the sound made for it, the made library and
// the stars as they stand in the browser, and the sha256 of that made sound
// as that build rendered it.

import { createHash } from 'node:crypto'

import { afterEach, describe, expect, it } from 'vitest'

import { allDevices, parseScore, type StorageLike } from '@kieranklaassen/live-mix'

import { currentDeviceId } from '@/audio/device-ids'
import { renderMadeSound } from '@/audio/made-render'
import type { LiveEngine } from '@/audio/live-engine'
import { Arrangement } from '@/pages/live/arrangement'
import { MadeLibrary } from '@/pages/live/made-library'
import { createPickPrefs } from '@/pages/live/pick-prefs'
import { unpackSession, type SavedSession } from '@/pages/live/saved-sessions'
import fixture from '@/test/fixtures/piece-before-id-rename.json'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { compileFromDisk, createTestHost } from '../testing'
import { createAudioTestHost, standIn, type StandIn } from '../testing-engine'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

const FORMER = ['dattorro', 'zita-rev1', 'limiter-1176'] as const
const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const MADE_SOUND = 2_000_000_000

/** The saved piece as it comes back from the account or out of an `.ambient` file: a copy, so no test changes it for the next. */
const savedSession = () => JSON.parse(JSON.stringify(fixture.session)) as Pick<SavedSession, 'score' | 'made'>

function storageOf(...keys: (keyof typeof fixture.storage)[]): StorageLike {
  const items = new Map<string, string>(keys.map((key) => [key, fixture.storage[key]]))
  return {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
}

const sha256 = (channels: readonly Float32Array[]) => {
  const hash = createHash('sha256')
  for (const channel of channels) hash.update(Buffer.from(channel.buffer, channel.byteOffset, channel.byteLength))
  return hash.digest('hex')
}

const engines: LiveEngine[] = []

/** A host whose audio runs, with stand-ins for what the saved piece has on its chains. */
async function audioHost() {
  const made = await createAudioTestHost({ library: [RAIN] })
  engines.push(made.engine)
  const instances: Record<string, StandIn[]> = {}
  for (const deviceId of ['plate-reverb', 'hall-reverb', 'fet-limiter', 'tape-echo', 'ambient-eq', 'ambient-comp']) {
    instances[deviceId] = standIn(made.engine, made.context, deviceId)
  }
  return { ...made, instances }
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

describe('the fixture', () => {
  it('is what the build before the rename kept: it names the three effects by their old ids only', () => {
    const text = JSON.stringify(fixture)
    for (const former of FORMER) {
      expect(text).toContain(`"deviceId":"${former}"`)
      expect(text).not.toContain(currentDeviceId(former))
    }
  })
})

describe('a piece saved before the rename', () => {
  it('opens with every device where it was, under the id of today, with the preset, values and switch it was saved with', () => {
    const saved = allDevices(parseScore(savedSession().score))
    const opened = allDevices(new Arrangement(unpackSession(savedSession(), new MadeLibrary())).document.score)

    expect(saved.filter(({ device }) => FORMER.some((former) => former === device.deviceId))).toHaveLength(5)
    expect(opened).toEqual(
      saved.map((location) => ({
        ...location,
        device: { ...location.device, deviceId: currentDeviceId(location.device.deviceId) },
      })),
    )
    expect(opened.map(({ device }) => device.deviceId)).toEqual(expect.arrayContaining(['plate-reverb', 'hall-reverb', 'fet-limiter']))
    // An instance keeps its own id, so automation, a MIDI mapping and an undo step that name it still find it.
    expect(opened.map(({ device }) => device.id)).toEqual(expect.arrayContaining(['zita-rev1-1', 'dattorro-1', 'limiter-1176-1']))
  })

  it('opens the same way in place of the piece on the field, and saves under the ids of today from then on', () => {
    const arrangement = new Arrangement()
    arrangement.replace(unpackSession(savedSession(), new MadeLibrary()))
    const text = arrangement.serialize()
    const kept = allDevices(parseScore(text)).map(({ device }) => device.deviceId)
    for (const former of FORMER) {
      expect(kept).not.toContain(former)
      expect(kept).toContain(currentDeviceId(former))
      expect(text).not.toContain(`"${former}"`)
    }
    // Saved and opened again it is the same piece.
    expect(new Arrangement(parseScore(text)).serialize()).toBe(text)
  })

  it('plays: the engine makes each of its effects, on the master, the instrument and the sound', async () => {
    const { host, engine, instances } = await audioHost()
    host.arrangement.replace(unpackSession(savedSession(), host.made))
    await engine.whenRendered()

    const chain = async (args: Record<string, unknown>) =>
      (await ok(host, 'get_channel', args)).effects.map((effect: Result) => [effect.deviceId, effect.bypass])
    expect(await chain({ channel: 'master' })).toEqual([
      ['hall-reverb', false],
      ['ambient-eq', false],
      ['ambient-comp', false],
      ['plate-reverb', false],
      ['ambient-limiter', false],
    ])
    expect(await chain({ channel: 'instrument' })).toEqual([
      ['fet-limiter', false],
      ['hall-reverb', true],
    ])
    expect(await chain({ channel: 'sound', soundId: RAIN.id })).toEqual([['plate-reverb', false]])

    // The values it was saved with are the ones its devices run at.
    const master = (await ok(host, 'get_channel', { channel: 'master' })).effects
    expect(master[3].params.mix).toBeCloseTo(0.3, 6)
    const sound = (await ok(host, 'get_channel', { channel: 'sound', soundId: RAIN.id })).effects
    expect(sound[0].params.decay).toBeCloseTo(0.62, 6)
    expect(instances['hall-reverb'].filter((made) => !made.disposed).length).toBeGreaterThanOrEqual(2)
  })

  it('brings its made sound into the library under the ids of today, and the sound is the same audio', async () => {
    const made = new MadeLibrary()
    unpackSession(savedSession(), made)
    const sound = made.sound(MADE_SOUND)!
    expect(sound.patch.effects.map((effect) => effect.deviceId)).toEqual(['hall-reverb', 'plate-reverb', 'fet-limiter'])
    expect(sound.patch.effects.map((effect) => effect.preset)).toEqual(['Hall', 'Small plate', 'Light touch'])

    const context = { sampleRate: 48_000, compile: compileFromDisk }
    expect(sha256((await renderMadeSound(sound, context)).channels)).toBe(fixture.madeSoundSha256)
    // And the recipe as it was written then renders to the same samples too.
    const asSaved = savedSession().made[0] as typeof sound
    expect(sha256((await renderMadeSound(asSaved, context)).channels)).toBe(fixture.madeSoundSha256)
  })

  it('finds the sound this browser already made: opened where it was saved, nothing is added twice', () => {
    const made = new MadeLibrary(storageOf('ambient-live.made'))
    const before = made.snapshot.sounds
    const score = unpackSession(savedSession(), made)
    expect(made.snapshot.sounds).toBe(before)
    expect(new Arrangement(score).strokes.map((stroke) => stroke.sampleId)).toEqual([RAIN.id, MADE_SOUND])
  })
})

describe('what a browser kept before the rename', () => {
  it('reads its made sounds, presets and chains under the ids of today', () => {
    const made = new MadeLibrary(storageOf('ambient-live.made'))
    const ids = (patch: { effects: readonly { deviceId: string }[] }) => patch.effects.map((effect) => effect.deviceId)
    expect(ids(made.sound(MADE_SOUND)!.patch)).toEqual(['hall-reverb', 'plate-reverb', 'fet-limiter'])
    expect(ids(made.preset('made-sine-in-old-rooms')!)).toEqual(['hall-reverb', 'fet-limiter'])
    expect(made.chain('made-old-rooms')!.effects).toEqual([
      { deviceId: 'tape-echo', preset: 'Three heads' },
      { deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 } },
      { deviceId: 'plate-reverb', params: { mix: 0.25 } },
      { deviceId: 'fet-limiter', preset: 'Squash' },
    ])
  })

  it('keeps its stars and its recent picks on the same effects and presets', () => {
    const storage = storageOf('ambient-live.starred', 'ambient-live.recent')
    const prefs = createPickPrefs(storage)
    expect([...prefs.getSnapshot().starred]).toEqual([
      'device:plate-reverb',
      'preset:hall-reverb:Hall',
      'device:tape-echo',
      'preset:fet-limiter:Squash',
    ])
    expect(prefs.getSnapshot().recent).toEqual(['preset:plate-reverb:Small plate', 'device:hall-reverb'])

    // The next change writes them back under the ids of today, each once.
    prefs.setStarred('device:plate-reverb', true)
    prefs.toggleStar('device:chorus')
    expect(JSON.parse(storage.getItem('ambient-live.starred')!)).toEqual([
      'device:plate-reverb',
      'preset:hall-reverb:Hall',
      'device:tape-echo',
      'preset:fet-limiter:Squash',
      'device:chorus',
    ])
  })

  it('keeps one star where a thing was starred under both ids', () => {
    const storage = storageOf()
    storage.setItem('ambient-live.starred', JSON.stringify(['device:dattorro', 'device:shimmer', 'device:plate-reverb']))
    expect([...createPickPrefs(storage).getSnapshot().starred]).toEqual(['device:plate-reverb', 'device:shimmer'])
  })

  it('loads a chain made then onto a channel', async () => {
    const { host } = await audioHost()
    for (const chain of new MadeLibrary(storageOf('ambient-live.made')).snapshot.chains) host.made.savePatch(chain)
    expect(await ok(host, 'load_chain', { patchId: 'made-old-rooms', channel: 'instrument' })).toMatchObject({
      effects: ['tape-echo', 'hall-reverb', 'plate-reverb', 'fet-limiter'],
    })
  })
})

describe('a call that names an effect by the id it had', () => {
  it('describes it, under the id of today', async () => {
    const host = createTestHost()
    for (const former of FORMER) {
      const [old, current] = [
        await ok(host, 'get_device', { deviceId: former }),
        await ok(host, 'get_device', { deviceId: currentDeviceId(former) }),
      ]
      expect(old).toEqual(current)
      expect(old.deviceId).toBe(currentDeviceId(former))
    }
  })

  it('adds it, with its preset and values, and writes the id of today into the piece', async () => {
    const { host, engine } = await audioHost()
    const added = await ok(host, 'add_effect', {
      channel: 'instrument',
      deviceId: 'dattorro',
      preset: 'Small plate',
      params: { mix: 0.3 },
    })
    const reference = await ok(host, 'add_effect', {
      channel: 'instrument',
      deviceId: 'plate-reverb',
      preset: 'Small plate',
      params: { mix: 0.3 },
    })
    expect(added.effects.map((effect: Result) => effect.deviceId)).toEqual(['plate-reverb'])
    expect(reference.effects[1].params).toEqual(added.effects[0].params)
    const written = allDevices(engine.arbiter.score).filter(({ device }) => device.deviceId === 'plate-reverb')
    // The plate the piece starts with on its master, and the two that were added.
    expect(written.map(({ device }) => device.id)).toEqual(['reverb', 'plate-reverb-1', 'plate-reverb-2'])
    expect(JSON.stringify(engine.arbiter.score)).not.toContain('dattorro')
  })

  it('previews one of its presets', async () => {
    const { host } = await audioHost()
    expect(await ok(host, 'audition_effect_preset', { deviceId: 'limiter-1176', preset: 'Squash' })).toEqual({
      previewing: (await ok(host, 'audition_effect_preset', { deviceId: 'fet-limiter', preset: 'Squash' })).previewing,
    })
  })

  it('saves a chain and makes a sound with it, kept under the id of today', async () => {
    const { host } = await audioHost()
    const chain = await ok(host, 'save_chain', {
      name: 'Rooms',
      category: 'space',
      effects: [{ deviceId: 'zita-rev1', preset: 'Hall', params: { mix: 0.4 } }, { deviceId: 'limiter-1176' }],
    })
    expect(host.made.chain(chain.patchId ?? chain.id ?? 'made-rooms')?.effects).toEqual([
      { deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 } },
      { deviceId: 'fet-limiter' },
    ])

    const recipe = savedSession().made[0] as { patch: { effects: unknown[] }; notes: unknown[] }
    await ok(host, 'create_sound', {
      name: 'Old bell',
      instrument: { deviceId: 'sine' },
      notes: recipe.notes,
      effects: recipe.patch.effects,
      durationSec: 2,
    })
    const sound = host.made.snapshot.sounds[0]
    expect(sound.patch.effects.map((effect) => effect.deviceId)).toEqual(['hall-reverb', 'plate-reverb', 'fet-limiter'])
    // The same recipe as the build before the rename wrote, and the same audio.
    const audio = await renderMadeSound(sound, { sampleRate: 48_000, compile: compileFromDisk })
    expect(sha256(audio.channels)).toBe(fixture.madeSoundSha256)
  })

  it('gives a made sound other effects, kept under the id of today', async () => {
    const { host } = await audioHost()
    const made = await ok(host, 'create_sound', {
      name: 'Old bell',
      instrument: { deviceId: 'sine' },
      notes: [{ note: 60, atSec: 0, durSec: 1 }],
      durationSec: 2,
    })
    // Effects alone keep the instrument that is there: the other way through update_sound.
    await ok(host, 'update_sound', {
      soundId: made.soundId,
      effects: [{ deviceId: 'zita-rev1', preset: 'Hall' }, { deviceId: 'limiter-1176' }],
    })
    const sound = host.made.sound(made.soundId)!
    expect(sound.patch.instrument?.deviceId).toBe('sine')
    expect(sound.patch.effects).toEqual([{ deviceId: 'hall-reverb', preset: 'Hall' }, { deviceId: 'fet-limiter' }])
  })

  it('stars it, and its preset, where its rows look', async () => {
    const host = createTestHost()
    await ok(host, 'set_starred', { key: 'device:dattorro', on: true })
    const picks = await ok(host, 'set_starred', { key: 'preset:zita-rev1:Hall', on: true })
    expect(picks.starred).toEqual(['device:plate-reverb', 'preset:hall-reverb:Hall'])
    expect((await ok(host, 'set_starred', { key: 'device:dattorro', on: false })).starred).toEqual(['preset:hall-reverb:Hall'])
  })
})
