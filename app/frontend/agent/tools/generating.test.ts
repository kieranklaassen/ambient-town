// generate_sound, and a generated sound following the key of the piece. The
// sounds are rendered offline from the real device modules, as they are in a
// browser; with an engine their audio is kept as samples too.

import { afterEach, describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { madeRecipeAt, madeWayTakeSound, wayTakeSampleId, wayTakeUrl, wayTakeUrlOf } from '@/audio/way-takes'
import { MADE_LIBRARY_KEY, MadeLibrary } from '@/pages/live/made-library'
import { strokeAudioIds } from '@/pages/live/stroke-chords'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost, memoryStorage } from '../testing'
import { createAudioTestHost } from '../testing-engine'
import { followKey } from './generating'
import { renderRecipe } from './making'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const FIRST = MADE_SAMPLE_ID_BASE
const E_MINOR = { root: 4, scale: 'minor' as const }

const engines: LiveEngine[] = []

async function audioHost() {
  const made = await createAudioTestHost()
  engines.push(made.engine)
  return made
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

describe('generate_sound', () => {
  it('makes a sound of the kind asked for in the key of the piece, and says what it made', async () => {
    const host = createTestHost()
    const made = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    expect(made).toMatchObject({
      soundId: FIRST,
      source: 'made',
      seed: 3,
      asked: 'oneshot',
      key: 'C major',
      chord: 'C',
      chordNumber: 1,
      followsKey: true,
      url: madeSoundUrl(FIRST),
      where: 'Browser, Samples, From: Made',
      strokes: 0,
    })
    expect(made.name.endsWith(' C')).toBe(true)
    expect(made.level.peakDb).toBeCloseTo(-6, 0)
    expect(made.durationSec).toBeGreaterThan(0)
    // Kept with the made sounds, with the seed, kind, chord and key it came from.
    expect(host.made.sound(FIRST)?.generated).toEqual({
      seed: 3,
      kind: 'oneshot',
      degree: 0,
      key: { root: 0, mode: 'major' },
      chord: 'C',
      pitched: true,
    })
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds.map((sound: Result) => sound.name)).toEqual([
      made.name,
    ])
    // The page is shown where it landed.
    expect(host.state().browser).toMatchObject({ mode: 'samples', tab: 'made' })
  })

  it('gives the same sound for the same seed, under its own name each time', async () => {
    const host = createTestHost()
    const one = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 9, chord: 5 })
    const two = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 9, chord: 5 })
    expect(two.soundId).toBe(FIRST + 1)
    expect(two.name).toBe(`${one.name} 2`)
    expect(two.chord).toBe('G')
    const [first, second] = [host.made.sound(FIRST)!, host.made.sound(FIRST + 1)!]
    expect({ ...second, sampleId: FIRST, name: first.name }).toEqual(first)
    expect(two.level).toEqual(one.level)
  })

  it('draws the seed, the kind and the chord that are left out, and says which they were', async () => {
    const host = createTestHost()
    const made = await ok(host, 'generate_sound', { seed: 21 })
    const from = host.made.sound(FIRST)!.generated!
    expect(made.seed).toBe(21)
    expect(made.asked).toBe(from.kind)
    // The same call again is the same draw.
    const again = await ok(host, 'generate_sound', { seed: 21 })
    expect(host.made.sound(again.soundId)!.generated).toEqual(from)

    const unseeded = await ok(host, 'generate_sound', { kind: 'oneshot' })
    expect(Number.isInteger(unseeded.seed)).toBe(true)
    expect(host.made.sound(unseeded.soundId)!.generated!.seed).toBe(unseeded.seed)
  })

  it('is made in the key the piece is in', async () => {
    const host = createTestHost()
    await ok(host, 'set_play_tools', E_MINOR)
    const made = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    // A single hit is named for its note, the root of the key's own chord.
    expect(made).toMatchObject({ key: 'E minor', chord: 'E', chordNumber: 1 })
    expect(made.name.endsWith(' E')).toBe(true)
    const phrase = await ok(host, 'generate_sound', { kind: 'melodic', seed: 8, chord: 1 })
    expect(phrase.chord).toBe('Em')
    expect(host.made.sound(FIRST)!.generated!.key).toEqual({ root: 4, mode: 'minor' })
  })

  it('puts another in the place of a generated sound: the same kind and chord, its strokes kept', async () => {
    const host = createTestHost()
    const first = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 4 })
    await ok(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }] })

    const another = await ok(host, 'generate_sound', { soundId: FIRST, seed: 4 })
    expect(another).toMatchObject({ soundId: FIRST, seed: 4, asked: 'oneshot', chord: 'F', chordNumber: 4, strokes: 1 })
    expect(host.made.snapshot.sounds).toHaveLength(1)
    expect(host.made.sound(FIRST)!.generated).toMatchObject({ seed: 4, kind: 'oneshot', degree: 3 })
    // The stroke that was painted with the first goes by the name of the one in its place.
    expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual([another.name])
    expect(host.made.nextSampleId()).toBe(FIRST + 1)

    // A kind or a chord that is named is taken instead of the one it had.
    const moved = await ok(host, 'generate_sound', { soundId: FIRST, seed: 4, chord: 5 })
    expect(moved).toMatchObject({ soundId: FIRST, chord: 'G', chordNumber: 5 })
    expect(first.name).not.toBe(moved.name)
  })

  it('leaves a sound deleted while another was rendered for its place deleted', async () => {
    const host = createTestHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    // The render of the one for its place is held until the sound has been deleted.
    let rendering!: () => void
    const reached = new Promise<void>((resolve) => (rendering = resolve))
    let release!: () => void
    const held = new Promise<void>((resolve) => (release = resolve))
    host.renderMade = () => {
      rendering()
      return held.then(() => ({ sampleRate: 48_000, channels: [new Float32Array(4_800).fill(0.5)] }))
    }
    const another = runTool(host, 'generate_sound', { soundId: FIRST, seed: 4, brush: true }, 'script')
    await reached
    host.removeMadeSound(FIRST)
    release()

    const outcome = await another
    expect((await ok(host, 'list_sounds', { source: 'made' })).sounds).toEqual([])
    expect(host.made.sound(FIRST)).toBeUndefined()
    expect(host.state().brush).toBeNull()
    expect(outcome.ok ? 'made' : outcome.error).toContain('was deleted while it rendered')
  })

  it('gives two sounds made at the same time a number each, so both are kept', async () => {
    const { host, engine } = await audioHost()
    // The Generate row is pressed while another sound is still rendering (the hand's New, a sketch, an agent).
    const [hit, pad] = await Promise.all([
      ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 }),
      ok(host, 'generate_sound', { kind: 'pad', seed: 4, chord: 1 }),
    ])
    expect([hit.soundId, pad.soundId]).toEqual([FIRST, FIRST + 1])
    expect(host.made.snapshot.sounds.map((sound) => sound.generated!.kind)).toEqual(['oneshot', 'pad'])
    // Each has the audio of its own recipe.
    expect(engine.sample(FIRST)?.durationSec).toBe(hit.durationSec)
    expect(engine.sample(FIRST + 1)?.durationSec).toBe(pad.durationSec)
    expect(hit.name).not.toBe(pad.name)
    expect(host.made.nextSampleId()).toBe(FIRST + 2)
  })

  it('gives two sounds of one name made at the same time a name each', async () => {
    const host = createTestHost()
    // The same seed, kind and chord twice: one name, as two seeds on the same instrument and chord have too.
    const [one, two] = await Promise.all([
      ok(host, 'generate_sound', { kind: 'oneshot', seed: 9, chord: 5 }),
      ok(host, 'generate_sound', { kind: 'oneshot', seed: 9, chord: 5 }),
    ])
    // As when they are made one after the other: the second is numbered, so the Made tab can tell them apart.
    expect(two.name).toBe(`${one.name} 2`)
    expect(host.made.snapshot.sounds.map((sound) => sound.name).sort()).toEqual([one.name, two.name])
  })

  it('refuses to put one in the place of a sound that was not generated', async () => {
    const host = createTestHost()
    await ok(host, 'create_sound', {
      name: 'By hand',
      durationSec: 1,
      instrument: { deviceId: 'sine' },
      notes: [{ note: 60, atSec: 0, durSec: 0.5 }],
    })
    expect(await refused(host, 'generate_sound', { soundId: FIRST })).toContain('"By hand" was not generated')
    expect(await refused(host, 'generate_sound', { soundId: 1_000_000_101 })).toContain('is not a made sound')
    expect(await refused(host, 'generate_sound', { chord: 8 })).toContain('chord')
    expect(await refused(host, 'generate_sound', { kind: 'beat' })).toContain('kind')
    expect(host.made.snapshot.sounds.map((sound) => sound.name)).toEqual(['By hand'])
  })

  it('makes it the brush when asked, and keeps it over a reload', async () => {
    const storage = memoryStorage()
    const host = createTestHost({ storage })
    const made = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, brush: true })
    expect(host.state().brush).toMatchObject({ id: FIRST, name: made.name })
    expect(storage.data.get(MADE_LIBRARY_KEY)).toContain('"generated"')
    const reopened = new MadeLibrary(storage)
    expect(reopened.sound(FIRST)).toEqual(host.made.sound(FIRST))
    expect(reopened.sound(FIRST)!.name).toBe(made.name)
  })

  it('keeps the audio as a sample once audio runs', async () => {
    const { host, engine } = await audioHost()
    const made = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, audition: true })
    expect(engine.sample(FIRST)?.durationSec).toBe(made.durationSec)
  })
})

describe('update_sound on a generated sound', () => {
  it('makes it a sound made by hand, which stays where it is when the key changes', async () => {
    const host = createTestHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3 })
    await ok(host, 'update_sound', { soundId: FIRST, name: 'My bell' })
    expect(host.made.sound(FIRST)!.generated).toBeUndefined()

    await ok(host, 'set_play_tools', E_MINOR)
    expect(await followKey(host)).toBe(0)
    expect(host.made.sound(FIRST)!.name).toBe('My bell')
    expect(await refused(host, 'generate_sound', { soundId: FIRST })).toContain('was not generated')
  })

  // Each render ends after the wait it is given, in the order the test names.
  function rendersTaking(host: AgentHost, waits: number[]): void {
    host.renderMade = () => {
      const wait = waits.shift() ?? 0
      return new Promise((resolve) =>
        setTimeout(() => resolve({ sampleRate: 48_000, channels: [new Float32Array(4_800).fill(0.5)] }), wait),
      )
    }
  }

  it('is kept when another is asked for in its place while the change renders', async () => {
    const host = createTestHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3 })
    // The change is asked for first and its render ends first: the other like it would land on top of it.
    rendersTaking(host, [5, 30])
    const [changed, another] = await Promise.all([
      runTool(host, 'update_sound', { soundId: FIRST, name: 'My bell', description: 'By hand.' }, 'script'),
      runTool(host, 'generate_sound', { soundId: FIRST, seed: 4 }, 'script'),
    ])
    expect(changed.ok && changed.result).toMatchObject({ name: 'My bell', description: 'By hand.' })
    // What the change was answered it kept is what is there, and the sound is one made by hand.
    expect(host.made.sound(FIRST)).toMatchObject({ name: 'My bell', description: 'By hand.' })
    expect(host.made.sound(FIRST)!.generated).toBeUndefined()
    expect(another.ok ? 'made' : another.error).toContain('was not generated')
  })

  it('changes the one that took its place when the change is asked for while that one renders', async () => {
    const host = createTestHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3 })
    const first = host.made.sound(FIRST)!
    // The other like it is asked for first and renders for longer than the change would.
    rendersTaking(host, [30, 5])
    const [another, changed] = await Promise.all([
      ok(host, 'generate_sound', { soundId: FIRST, seed: 4 }),
      ok(host, 'update_sound', { soundId: FIRST, description: 'By hand.' }),
    ])
    expect(another.seed).toBe(4)
    // The change starts from the sound of seed 4, which the first call was answered is in its place.
    const kept = host.made.sound(FIRST)!
    expect(kept.description).toBe('By hand.')
    expect(changed.name).toBe(another.name)
    expect({ patch: kept.patch, notes: kept.notes }).not.toEqual({ patch: first.patch, notes: first.notes })
  })
})

describe('followKey', () => {
  it('makes every generated sound again in the key of the piece, and renames its strokes', async () => {
    const host = createTestHost()
    const bell = await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    const phrase = await ok(host, 'generate_sound', { kind: 'melodic', seed: 8, chord: 4 })
    await ok(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }, { soundId: FIRST + 1, startSec: 4 }] })

    await ok(host, 'set_play_tools', E_MINOR)
    expect(await followKey(host)).toBe(2)

    const [first, second] = [host.made.sound(FIRST)!, host.made.sound(FIRST + 1)!]
    expect(first.generated).toMatchObject({ seed: 3, kind: 'oneshot', degree: 0, key: { root: 4, mode: 'minor' }, chord: 'E' })
    expect(second.generated).toMatchObject({ seed: 8, kind: 'melodic', degree: 3, chord: 'Am' })
    expect(first.name).toBe(bell.name.replace(/ C$/, ' E'))
    expect(second.name).not.toBe(phrase.name)
    // What the analysis called each when it was first rendered stays: the notes moved, the sound did not.
    expect([first.kind, second.kind]).toEqual([bell.kind, phrase.kind])
    expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual([first.name, second.name])

    // Nothing more to do in the same key, and back in C it is the sound it was.
    expect(await followKey(host)).toBe(0)
    await ok(host, 'set_play_tools', { root: 0, scale: 'major' })
    expect(await followKey(host)).toBe(2)
    expect(host.made.sound(FIRST)!.name).toBe(bell.name)
    expect(host.made.sound(FIRST + 1)!.name).toBe(phrase.name)
    expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual([bell.name, phrase.name])

    // Following is no undo step of its own: one undo takes back the key change before it.
    await ok(host, 'undo')
    expect(host.state().scale).toMatchObject(E_MINOR)
  })

  it('renders the sounds whose audio is in use, and leaves the rest to be rendered when needed', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    const before = Float32Array.from(engine.sample(FIRST)!.buffer.getChannelData(0))

    await ok(host, 'set_play_tools', E_MINOR)
    expect(await followKey(host)).toBe(1)
    const after = engine.sample(FIRST)!
    expect(after.buffer.getChannelData(0)).not.toEqual(before)
    expect((await ok(host, 'get_sound', { soundId: FIRST })).name).toBe(host.made.sound(FIRST)!.name)
  })

  it('leaves alone a sound that was replaced or deleted while it rendered, and goes on to the rest', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 4, chord: 1 })
    await ok(host, 'generate_sound', { kind: 'oneshot', seed: 5, chord: 1 })
    expect(engine.sample(FIRST + 2)).toBeDefined()
    await ok(host, 'set_play_tools', E_MINOR)

    // While the first renders, another is put in its place (in the key the piece has by then).
    const following = followKey(host)
    const replacement = { ...host.made.sound(FIRST)!, name: 'Put in its place' }
    host.made.saveSound(replacement)
    expect(await following).toBe(2)
    expect(host.made.sound(FIRST)).toBe(replacement)
    expect(host.made.sound(FIRST + 1)!.generated!.key).toEqual({ root: 4, mode: 'minor' })
    expect(host.made.sound(FIRST + 2)!.generated!.key).toEqual({ root: 4, mode: 'minor' })

    // And one deleted while it renders does not stop the ones after it.
    await ok(host, 'set_play_tools', { root: 0, scale: 'major' })
    const again = followKey(host)
    host.made.removeSound(FIRST)
    expect(await again).toBe(2)
    expect(host.made.sound(FIRST)).toBeUndefined()
    expect(host.made.sound(FIRST + 2)!.generated!.key).toEqual({ root: 0, mode: 'major' })
  })

  it('brings along a sound that was still being made when the key changed', async () => {
    const host = createTestHost()
    const making = runTool(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 }, 'script')
    host.arrangement.setKey({ root: 4, scale: 'minor' })
    const outcome = await making
    if (!outcome.ok) throw new Error(outcome.error)
    const made = outcome.result as Result
    expect(made).toMatchObject({ soundId: FIRST, key: 'E minor', chord: 'E', chordNumber: 1 })
    expect(made.name.endsWith(' E')).toBe(true)
    expect(host.made.sound(FIRST)!.generated!.key).toEqual({ root: 4, mode: 'minor' })
    expect(host.made.sound(FIRST)!.name).toBe(made.name)
  })

  it('leaves a sound with no pitch as it is', async () => {
    const host = createTestHost()
    // The first texture among these seeds that is weather, with no pitch to move.
    let weather: Result | null = null
    for (let seed = 1; seed <= 30 && !weather; seed += 1) {
      const sound = await ok(host, 'generate_sound', { kind: 'texture', seed })
      if (sound.followsKey) await ok(host, 'delete_sound', { soundId: sound.soundId })
      else weather = sound
    }
    expect(weather).toMatchObject({ followsKey: false, chord: null, chordNumber: null })
    const kept = host.made.sound(weather!.soundId)

    await ok(host, 'set_play_tools', E_MINOR)
    expect(await followKey(host)).toBe(0)
    expect(host.made.sound(weather!.soundId)).toEqual(kept)
  })
})

describe('a generated sound played a way', () => {
  /** A level that says which notes a render is of, so a loaded sample can be told from one of other notes. */
  const levelOf = (recipe: MadeSound): number => {
    let mixed = 7
    for (const note of recipe.notes) mixed = (mixed * 31 + Math.round(note.note * 100) + Math.round(note.atSec * 1000) + Math.round(note.durSec * 1000)) % 9973
    return Math.fround((mixed + 1000) / 20_000)
  }
  /** Renders that take no time and are as loud as `levelOf` says. */
  function levelled(host: AgentHost): void {
    host.renderMade = async (recipe) => ({ sampleRate: 48_000, channels: [new Float32Array(480).fill(levelOf(recipe))] })
  }
  const loudness = (engine: LiveEngine, sampleId: number): number | undefined => engine.sample(sampleId)?.buffer.getChannelData(0)[0]

  /** A phrase on the field, played a way, with the audio of each of its passes in the engine as the page would have loaded it. */
  async function playedAWay() {
    const { host, engine } = await audioHost()
    levelled(host)
    await ok(host, 'generate_sound', { kind: 'melodic', seed: 1, chord: 1 })
    const laid = await ok(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }] })
    const strokeId: string = laid.painted[0].strokeId
    const set = await ok(host, 'set_stroke_way', { strokeIds: [strokeId], way: 'rising' })
    expect(set.unchanged).toEqual([])
    const stroke = () => host.arrangement.strokes.find((each) => each.id === strokeId)!
    const passes = [...new Set(strokeAudioIds(stroke()))]
    const load = async (passId: number) => {
      const audio = await renderRecipe(host, madeRecipeAt(wayTakeUrlOf(passId)!, host.made.sound(FIRST)!))
      await host.adoptSample(passId, audio, false)
    }
    for (const passId of passes) await load(passId)
    // And a pass of another way, loaded while that way was tried, that no stroke plays now.
    const tried = wayTakeSampleId(wayTakeUrl(madeSoundUrl(FIRST), { way: 'outside-in', seed: 1, far: 50, take: 1 }))!
    await load(tried)
    /** Whether each pass the stroke plays is loaded as the sound's recipe of now has it. */
    const asKept = () => passes.map((passId) => loudness(engine, passId) === levelOf(madeRecipeAt(wayTakeUrlOf(passId)!, host.made.sound(FIRST)!)))
    return { host, engine, strokeId, stroke, passes, tried, asKept }
  }

  it('lists the ways of a generated sound and sets one, and says of a sound made by hand why it has none', async () => {
    const host = createTestHost()
    await ok(host, 'generate_sound', { kind: 'melodic', seed: 1, chord: 1 })
    const made = await ok(host, 'create_sound', { name: 'By hand', instrument: { deviceId: 'sine' }, notes: [{ note: 60, atSec: 0, durSec: 1 }, { note: 64, atSec: 1, durSec: 1 }, { note: 67, atSec: 2, durSec: 1 }], durationSec: 4 })
    const laid = await ok(host, 'add_strokes', { strokes: [{ soundId: FIRST, startSec: 0 }, { soundId: made.soundId, startSec: 8 }] })
    const [line, hand] = laid.painted.map((stroke: Result) => stroke.strokeId as string)
    const listed = await ok(host, 'list_stroke_ways', { strokeId: line })
    const ways: string[] = listed.families.flatMap((family: Result) => family.ways.map((way: Result) => way.way))
    expect(ways).toContain('rising')
    expect(listed.why).toBeUndefined()
    const none = await ok(host, 'list_stroke_ways', { strokeId: hand })
    expect(none.families).toEqual([])
    expect(none.why).toContain('made by hand')

    const set = await ok(host, 'set_stroke_way', { strokeIds: [line, hand], way: 'rising' })
    expect(set.strokes.map((stroke: Result) => [stroke.strokeId, stroke.way.way])).toEqual([[line, 'rising']])
    expect(set.unchanged).toEqual([{ strokeId: hand, name: 'By hand', why: none.why }])
    const stroke = host.arrangement.strokes.find((each) => each.id === line)!
    // Each pass is audio of the made sound, named from its url.
    for (const passId of strokeAudioIds(stroke)) expect(madeWayTakeSound(wayTakeUrlOf(passId)!)).toBe(FIRST)
    expect((await ok(host, 'list_stroke_ways', { strokeId: line })).nowPasses).toBe(stroke.way!.takes)
    // The stroke is still a stroke of its sound, though its clip names a pass: the sound cannot be deleted from under it.
    expect((await ok(host, 'get_sound', { soundId: FIRST })).strokes).toBe(1)
    expect(await refused(host, 'delete_sound', { soundId: FIRST })).toContain('has 1 stroke on the timeline')
    // One undo takes the way off again.
    await ok(host, 'undo')
    expect(host.arrangement.strokes.find((each) => each.id === line)!.way).toBeUndefined()
  })

  it('makes the passes its strokes play again where the key moves, lets go of one nothing plays, and keeps the word and the turns', async () => {
    const { host, engine, stroke, passes, tried, asKept } = await playedAWay()
    expect(passes.length).toBeGreaterThanOrEqual(2)
    expect(asKept()).toEqual(passes.map(() => true))
    const before = { way: stroke().way, turns: strokeAudioIds(stroke()), levels: passes.map((passId) => loudness(engine, passId)) }

    await ok(host, 'set_play_tools', E_MINOR)
    expect(await followKey(host)).toBe(1)
    expect(host.made.sound(FIRST)!.generated!.key).toEqual({ root: 4, mode: 'minor' })
    // Every pass that is loaded is of the notes the sound has in the new key, and none is what it was.
    expect(asKept()).toEqual(passes.map(() => true))
    expect(passes.map((passId) => loudness(engine, passId))).not.toEqual(before.levels)
    expect(engine.sample(tried)).toBeUndefined()
    // The stroke keeps the word it had and plays the same list of passes.
    expect(stroke().way).toEqual(before.way)
    expect(strokeAudioIds(stroke())).toEqual(before.turns)

    // The passes are made again where the sound's own audio is not in the engine: a stroke with a way plays its passes alone.
    engine.forgetSample(FIRST)
    await ok(host, 'set_play_tools', { root: 0, scale: 'major' })
    expect(await followKey(host)).toBe(1)
    expect(engine.sample(FIRST)).toBeUndefined()
    expect(asKept()).toEqual(passes.map(() => true))
    expect(passes.map((passId) => loudness(engine, passId))).toEqual(before.levels)
  })

  it('leaves no loaded pass of the notes it had after another is generated in its place', async () => {
    const { host, engine, stroke, passes, asKept } = await playedAWay()
    const before = { way: stroke().way, levels: passes.map((passId) => loudness(engine, passId)) }
    await ok(host, 'generate_sound', { soundId: FIRST, seed: 4 })
    expect(host.made.sound(FIRST)!.generated!.seed).toBe(4)
    expect(asKept()).toEqual(passes.map(() => true))
    for (const [n, passId] of passes.entries()) expect(loudness(engine, passId)).not.toBe(before.levels[n])
    expect(stroke().way).toEqual(before.way)
  })

  it('plays the sound itself on every pass once it was changed by hand, with no loaded pass of the notes it had', async () => {
    const { host, engine, stroke, passes } = await playedAWay()
    const way = stroke().way
    await ok(host, 'update_sound', { soundId: FIRST, notes: [{ note: 50, atSec: 0, durSec: 2 }, { note: 57, atSec: 2, durSec: 2 }] })
    const kept = host.made.sound(FIRST)!
    expect(kept.generated).toBeUndefined()
    for (const passId of passes) {
      expect(madeRecipeAt(wayTakeUrlOf(passId)!, kept)).toBe(kept)
      expect(loudness(engine, passId)).toBe(levelOf(kept))
    }
    expect(loudness(engine, FIRST)).toBe(levelOf(kept))
    // The stroke keeps its word; asked now, the sound has no way, and the answer says the stroke plays as it does without one.
    expect(stroke().way).toEqual(way)
    const listed = await ok(host, 'list_stroke_ways', { strokeId: stroke().id })
    expect(listed.families).toEqual([])
    expect(listed.why).toContain('made by hand')
    expect(listed.way.passes).toBe(way!.takes)
    expect(listed.nowPasses).toBe(0)
    expect(listed.says).toContain('made by hand')
    expect(listed.says).toContain('It plays as it does without the way.')
  })
})
