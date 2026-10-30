// The performance on a Push, against the stand-in device: the scenes down
// the pads with the sounds across, the cues along the near row, the scene
// buttons, the page of the display and its encoders, the touch strip and the
// wheel. And that each of those is what it was once the pads are something
// else again.

import { afterEach, describe, expect, it } from 'vitest'

import {
  PUSH_LED_ANIMATIONS,
  emptyPerformSet,
  pushButtons,
  type PerformCue,
  type PerformScene,
} from '@kieranklaassen/live-mix'
import { MockAudioBuffer } from '@kieranklaassen/live-mix/testing'

import { KEYS_TRACK, playOnceRead, soundTrack } from '@/pages/live/perform'
import { rigEngineOf } from '@/pages/live/perform-engine'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { PUSH_LED_COLORS } from './colors'
import { PERFORM_HIT_MS } from './perform'
import { PUSH_STEPS_PER_CHOICE, PUSH_STEPS_PER_RANGE } from './script'
import { createPushRig, type PushRig } from './testing'

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }
const RAIN_TRACK = soundTrack(RAIN.id)
const SEA_TRACK = soundTrack(SEA.id)

const PULSE = PUSH_LED_ANIMATIONS.pulseQuarter
const BLINK = PUSH_LED_ANIMATIONS.blinkQuarter

const rigs: PushRig[] = []

afterEach(async () => {
  for (const made of rigs.splice(0)) {
    // Nothing the script sent falls outside the documented protocol.
    expect(made.push.errors).toEqual([])
    made.script.dispose()
    await made.device.close()
    await made.engine.close()
  }
})

function stroke(sample: typeof RAIN, startSec: number, durationSec: number, row = 0) {
  return createSampleRegion({
    sampleId: sample.id,
    name: sample.name,
    url: sample.url,
    startSec,
    durationSec,
    row,
    rows: 2,
  })
}

function paint({ host }: PushRig, ...strokes: ReturnType<typeof stroke>[]) {
  for (const entry of strokes) host.ensureSound(entry.sampleId, entry.name, entry.url)
  host.arrangement.commit([...host.arrangement.strokes, ...strokes], 'Paint stroke')
}

function scene(name: string, rides: Record<string, number>, more: Partial<PerformScene> = {}): PerformScene {
  return { id: name.toLowerCase().replace(/ /g, '-'), name, rides, dials: {}, ...more }
}

/** Dawn brings the rain in, takes the sea out and leaves the keys as they are. */
const DAWN = scene('Dawn', { [RAIN_TRACK]: 1, [SEA_TRACK]: 0 })
/** Night has the rain half in, the sea in and the keys out. */
const NIGHT = scene('Night', { [RAIN_TRACK]: 0.5, [SEA_TRACK]: 1, [KEYS_TRACK]: 0 })
const SEA_CUE: PerformCue = { id: 'sea', name: 'Sea', sample: String(SEA.id) }

/**
 * A Push on Perform, as after two presses of Session, over a piece of two
 * painted sounds: the rain in the first colour and the sea in the second.
 * With the keys after them, those are the first three columns of the pads.
 */
async function rig(
  options: { scenes?: PerformScene[]; cues?: PerformCue[] } & Parameters<typeof createPushRig>[0] = {},
): Promise<PushRig> {
  const { scenes = [DAWN, NIGHT], cues = [], ...rest } = options
  const made = await createPushRig({ library: [RAIN, SEA], ...rest })
  rigs.push(made)
  paint(made, stroke(RAIN, 0, 8), stroke(SEA, 16, 4, 12))
  made.host.page.brushColours = new Map([
    [RAIN.id, 1],
    [SEA.id, 2],
  ])
  made.host.arrangement.setPerform({ ...emptyPerformSet(), scenes, cues }, 'Add scenes')
  made.push.tap('session')
  made.push.tap('session')
  return made
}

/**
 * The sound on and the piece playing, as on the page once its audio runs: a
 * move then waits for its line. `advance` moves the audio clock and has the
 * engine look at it, which is what tells the performance of the time.
 */
async function playing({ host, engine, context }: PushRig) {
  await engine.whenRendered()
  host.perform.attach(rigEngineOf(engine))
  engine.engine.transport.start()
  host.setTransport('playing')
  const advance = (sec: number) => {
    context.advanceClock(sec)
    engine.engine.scheduler.tick('timer')
  }
  // Half a second into the first bar: three beats to the next.
  advance(0.5)
  return { advance }
}

const labels = (buttons: readonly ({ label: string } | null)[] | undefined) =>
  buttons?.map((button) => button?.label ?? null)
const names = (made: PushRig) => made.script.render()?.cells.map((cell) => cell?.label ?? null)
const values = (made: PushRig) => made.script.render()?.cells.map((cell) => cell?.value ?? null)
/** What the script wrote on the display last. */
const said = (made: PushRig) => made.script.render()?.message
/** Lets what a press started and did not wait for come back. */
const settle = async () => {
  for (let i = 0; i < 4; i += 1) await Promise.resolve()
}
const scenes = ({ host }: PushRig) => host.arrangement.snapshot.perform.scenes
const steps = ({ host }: PushRig) => host.arrangement.undoSteps.length

describe('getting to Perform', () => {
  it('comes with a second press of Session, on the pads and the display, and brings the deck into the bottom bar', async () => {
    const made = await createPushRig({ library: [RAIN, SEA] })
    rigs.push(made)
    const { push, host, script, stored } = made
    host.setBarOpen(false)
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'device' })
    expect(host.page.stripView).toBe('chain')
    expect(host.page.barOpen).toBe(false)
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    expect(stored.at(-1)).toMatchObject({ pads: 'perform', page: 'perform' })
    expect(host.page.stripView).toBe('perform')
    expect(host.page.barOpen).toBe(true)
    expect(script.render()?.title).toBe('Perform · As composed')
    expect(push.button('session').color).toBe(127)
    // Note is one press away, and says so with a dim light.
    expect(push.button('note').color).toBe(16)
    // Again is the field, with the page the display had before. The bar is left be.
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'device' })
    expect(host.page.stripView).toBe('perform')
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
  })

  it('is left with Note as well, and Session brings its page back when the display has gone elsewhere', async () => {
    const { push, script } = await rig()
    push.tap('mix')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'mix' })
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    push.tap('note')
    expect(script.settings).toMatchObject({ pads: 'notes', page: 'mix' })
  })

  it('goes back to the page the display was on when the panel or an agent brought Perform, as when Session did', async () => {
    const made = await createPushRig({ library: [RAIN, SEA] })
    rigs.push(made)
    const { push, script } = made
    push.tap('mix')
    // What the Perform button of the Push panel and set_push send: the pads and their page in one.
    script.set({ pads: 'perform', page: 'perform' })
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'mix' })
    // Not the page of an earlier visit either.
    push.tap('device')
    script.set({ pads: 'perform', page: 'perform' })
    push.tap('note')
    expect(script.settings).toMatchObject({ pads: 'notes', page: 'device' })
  })

  it('still leaves to the page from before it after a look at another page and back: Scale, pressed twice', async () => {
    const made = await createPushRig({ library: [RAIN, SEA] })
    rigs.push(made)
    const { push, script } = made
    push.tap('mix')
    push.tap('session')
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    // A look at the key, and back: Perform did not take the display over from Scale.
    push.tap('scale')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'scale' })
    push.tap('scale')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'mix' })
    // Scale then shows the key again, and not Perform over the pads of the field.
    push.tap('scale')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'scale' })
  })

  it('leaves the Piece page where it still is: Session display on a Push 3, and the Piece button of Setup', async () => {
    const three = await rig({ model: 3 })
    three.push.tap('sessionDisplay')
    expect(three.script.settings).toMatchObject({ pads: 'perform', page: 'piece' })
    const two = await rig({ model: 2 })
    expect(pushButtons(2).has('sessionDisplay')).toBe(false)
    two.push.tap('setup')
    expect(labels(two.script.render()?.bottom)?.[2]).toBe('Piece')
    two.push.tap('lower3')
    expect(two.script.settings).toMatchObject({ pads: 'perform', page: 'piece' })
  })
})

describe('the scenes on the pads', () => {
  it('lights each pad as its scene has its sound: bright for in, dim for out, dark for left alone', async () => {
    const { push, script } = await rig()
    script.render()
    // The first scene on the far row: the rain in, the sea out, the keys left as they are.
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(7, 1).rgb).toEqual(PUSH_LED_COLORS.brush2Dim)
    expect(push.pad(7, 2).color).toBe(0)
    // The second under it. Half in is in; the keys have no colour, and are white: dim, for out.
    expect(push.pad(6, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(6, 1).rgb).toEqual(PUSH_LED_COLORS.brush2)
    expect(push.pad(6, 2).rgb).toEqual(PUSH_LED_COLORS.ready)
    // No sound past the keys, and no scene past the second.
    expect(push.pad(7, 3).color).toBe(0)
    for (let row = 1; row <= 5; row += 1) {
      for (let column = 0; column < 8; column += 1) expect(push.pad(row, column).color, `${row} ${column}`).toBe(0)
    }
    // Nothing is in play, and nothing moves.
    expect(push.pad(7, 0).animation).toBe(0)
    expect(push.pad(6, 0).animation).toBe(0)
  })

  it('pulses the row of the scene in play, and blinks the row of the one that waits', async () => {
    const made = await rig()
    const { push, host, script, device } = made
    const { advance } = await playing(made)
    host.perform.go('dawn', { quantize: 'none', morphBars: 0 })
    script.render()
    // A bright pad goes to its dim colour and back, a dim one to dark; a dark one stays dark.
    expect(push.pad(7, 0)).toMatchObject({ animation: PULSE, to: device.color('brush1Dim') })
    expect(push.pad(7, 1)).toMatchObject({ animation: PULSE, to: 0 })
    expect(push.pad(7, 2)).toMatchObject({ color: 0, animation: 0 })
    expect(push.pad(6, 0).animation).toBe(0)
    // Night is gone to and waits for the bar.
    push.tap('scene2')
    expect(host.perform.snapshot).toMatchObject({ scene: 'dawn', queued: 'night' })
    script.render()
    expect(push.pad(6, 0).animation).toBe(BLINK)
    expect(push.pad(6, 1).animation).toBe(BLINK)
    expect(push.pad(6, 2).animation).toBe(BLINK)
    expect(push.pad(7, 0).animation).toBe(PULSE)
    // Past the bar it is the one in play.
    advance(1.5)
    expect(host.perform.snapshot).toMatchObject({ scene: 'night', queued: null })
    script.render()
    expect(push.pad(6, 0).animation).toBe(PULSE)
    expect(push.pad(7, 0).animation).toBe(0)
  })

  it('brings one sound to where the pad\'s scene has it with a press, and no scene comes into play', async () => {
    const made = await rig()
    const { push, host } = made
    const before = steps(made)
    push.tapPad(7, 1)
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 0 })
    expect(said(made)).toBe('Sea goes out at once, as Dawn has it')
    push.tapPad(6, 1)
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 1 })
    expect(said(made)).toBe('Sea comes in at once, as Night has it')
    // Night has the rain half in: that is where the press takes it.
    push.tapPad(6, 0)
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 1, [RAIN_TRACK]: 0.5 })
    expect(host.perform.snapshot.scene).toBeNull()
    // A dark pad does nothing: its scene leaves that sound alone, or there is no scene on its row.
    push.tapPad(7, 2)
    expect(said(made)).toBe('Dawn leaves Keys as it is. Shift and the pad changes that')
    push.tapPad(5, 0)
    expect(said(made)).toBe('No scene on this row: the dim button beside the pads keeps what sounds now as one')
    push.tapPad(7, 5)
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 1, [RAIN_TRACK]: 0.5 })
    // What is performed is never written to the piece.
    expect(steps(made)).toBe(before)
    expect(scenes(made)).toEqual([DAWN, NIGHT])
  })

  it('waits for the set\'s line with that press while the piece plays', async () => {
    const made = await rig()
    const { push, host } = made
    const { advance } = await playing(made)
    push.tapPad(7, 1)
    expect(said(made)).toBe('Sea goes out on the next bar, as Dawn has it')
    expect(host.perform.snapshot).toMatchObject({ rides: {}, queuedRides: { [SEA_TRACK]: 0 } })
    advance(1.5)
    expect(host.perform.snapshot).toMatchObject({ rides: { [SEA_TRACK]: 0 }, queuedRides: {} })
  })

  it('changes what the scene does with the sound with Shift: in, out, left alone, each one undo step', async () => {
    const made = await rig()
    const { push, host, script } = made
    const before = steps(made)
    const keys = () => scenes(made)[0].rides[KEYS_TRACK]
    push.press('shift')
    push.tapPad(7, 2)
    expect(keys()).toBe(1)
    expect(said(made)).toBe('Dawn brings Keys in')
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Scene sounds')
    script.render()
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.on)
    push.tapPad(7, 2)
    expect(keys()).toBe(0)
    expect(said(made)).toBe('Dawn takes Keys out')
    expect(steps(made)).toBe(before + 2)
    script.render()
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.ready)
    push.tapPad(7, 2)
    expect(keys()).toBeUndefined()
    expect(said(made)).toBe('Dawn leaves Keys as it is')
    expect(steps(made)).toBe(before + 3)
    script.render()
    expect(push.pad(7, 2).color).toBe(0)
    push.release('shift')
    // The scene was edited, not played: nothing sounds any different, and the rest of it is as it was.
    expect(host.perform.snapshot.performing).toBe(false)
    expect(scenes(made)).toEqual([DAWN, NIGHT])
    push.tap('undo')
    expect(keys()).toBe(0)
    expect(said(made)).toBe('Undo: Scene sounds')
    expect(steps(made)).toBe(before + 2)
  })
})

describe('the cues on the near row', () => {
  it('shows each in its sound\'s colour, and the pad after the last dim', async () => {
    const { push, script } = await rig({ cues: [SEA_CUE] })
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.brush2)
    expect(push.pad(0, 1).rgb).toEqual(PUSH_LED_COLORS.ready)
    for (let column = 2; column < 8; column += 1) expect(push.pad(0, column).color).toBe(0)
  })

  it('plays a cue with a press, and its pad flashes', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    const { push, host, engine, context, script, clock } = made
    await playing(made)
    await engine.engine.samples.load(SEA_CUE.sample, new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    const voices = context.sources.length
    push.tapPad(0, 0)
    await settle()
    expect(context.sources).toHaveLength(voices + 1)
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.sounding)
    clock.ms += PERFORM_HIT_MS
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.brush2)
    // A cue is something that happens: the piece is still as composed.
    expect(host.perform.snapshot.performing).toBe(false)
    expect(said(made)).toBeUndefined()
  })

  it('says in Help the line the piece has its cues land on', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    const { push, host } = made
    push.tap('learn')
    push.tapPad(0, 0)
    expect(said(made)).toMatch(/^A cue pad: plays its sound once on the next beat, over the piece\. /)
    // The agent can have the cues land on another line, and the deck's block of cues says which.
    host.arrangement.setPerform({ ...host.arrangement.snapshot.perform, cueQuantize: 'bar' }, 'Cues on the bar')
    push.tapPad(0, 0)
    expect(said(made)).toMatch(/^A cue pad: plays its sound once on the next bar, over the piece\. /)
  })

  it('says so when a cue could not play', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    made.push.tapPad(0, 0)
    await settle()
    expect(said(made)).toBe('Sea did not play: the sound is off, or its sample could not be read')
  })

  it('says another piece took the field when a cue did not play for that, with its sound on and in hand', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    const { push, host, engine } = made
    await playing(made)
    await engine.engine.samples.load(SEA_CUE.sample, new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    // As the page plays a cue: its sound is read first, and a session is opened in that wait.
    let opened!: () => void
    const reading = new Promise<void>((resolve) => (opened = resolve))
    host.playCue = (cueId) => playOnceRead(host.arrangement, () => reading, () => host.perform.cue(cueId))
    push.tapPad(0, 0)
    host.arrangement.replace()
    opened()
    await settle()
    await settle()
    expect(host.perform.snapshot.live).toBe(true)
    expect(said(made)).toBe('Sea did not play: another piece took the field')
  })

  it('makes the brush in hand a cue with the dim pad after the last, as one undo step', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    const { push, host, script } = made
    const before = steps(made)
    push.tapPad(0, 1)
    expect(said(made)).toBe('No brush in hand to make a cue of: Add lists the sounds')
    // A dark pad further along is nothing.
    push.tapPad(0, 4)
    expect(steps(made)).toBe(before)
    host.pickBrush(host.state().sounds.find((sound) => sound.id === RAIN.id)!)
    push.tapPad(0, 1)
    expect(host.arrangement.snapshot.perform.cues).toEqual([SEA_CUE, { id: 'rain', name: 'Rain', sample: '7' }])
    expect(said(made)).toBe('Rain is cue 2')
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Add cue')
    script.render()
    expect(push.pad(0, 1).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(0, 2).rgb).toEqual(PUSH_LED_COLORS.ready)
    push.tap('undo')
    expect(host.arrangement.snapshot.perform.cues).toEqual([SEA_CUE])
  })

  it('takes a cue away with Delete held, and nothing else', async () => {
    const made = await rig({ cues: [SEA_CUE] })
    const { push, host } = made
    const before = steps(made)
    host.select(host.arrangement.strokes[0].id)
    // Duplicate is the scenes': held, a cue pad neither plays nor changes.
    push.press('duplicate')
    push.tapPad(0, 0)
    push.release('duplicate')
    expect(said(made)).toBe('Duplicate copies a scene, with the button beside its row')
    push.press('delete')
    push.tapPad(0, 1)
    expect(said(made)).toBe('No cue on this pad to take away')
    expect(steps(made)).toBe(before)
    push.tapPad(0, 0)
    push.release('delete')
    expect(host.arrangement.snapshot.perform.cues).toEqual([])
    expect(said(made)).toBe('The cue Sea taken away. Undo brings it back')
    expect(steps(made)).toBe(before + 1)
    // The hold was used: the selected stroke is still there.
    expect(host.arrangement.strokes).toHaveLength(2)
    push.tap('undo')
    expect(host.arrangement.snapshot.perform.cues).toEqual([SEA_CUE])
  })
})

describe('the scene buttons beside the pads', () => {
  it('go to the scene beside them: green for the one in play, dim for the others', async () => {
    const made = await rig()
    const { push, host, script } = made
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.scene)
    expect(push.button('scene2').rgb).toEqual(PUSH_LED_COLORS.scene)
    // The first after the last scene offers to keep one; past it there is nothing.
    expect(push.button('scene3').rgb).toEqual(PUSH_LED_COLORS.ready)
    for (const button of ['scene4', 'scene5', 'scene6', 'scene7'] as const) expect(push.button(button).color).toBe(0)
    push.tap('scene1')
    expect(host.perform.snapshot).toMatchObject({ scene: 'dawn', rides: { [RAIN_TRACK]: 1, [SEA_TRACK]: 0 } })
    // A piece that stood still starts in the scene.
    expect(host.page.transport).toBe('playing')
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.play)
    expect(push.button('scene2').rgb).toEqual(PUSH_LED_COLORS.scene)
    expect(script.render()?.title).toBe('Perform · Dawn')
    push.tap('scene2')
    expect(host.perform.snapshot.scene).toBe('night')
    push.tap('scene5')
    expect(said(made)).toBe('No scene 5 yet: the dim scene button keeps what sounds now as the next')
    expect(host.perform.snapshot.scene).toBe('night')
  })

  it('blink green for the scene that waits, and a second press calls it off', async () => {
    const made = await rig()
    const { push, host, script } = made
    await playing(made)
    push.tap('scene2')
    expect(host.perform.snapshot.queued).toBe('night')
    script.render()
    expect(push.button('scene2')).toMatchObject({ animation: BLINK })
    expect(push.button('scene1').animation).toBe(0)
    push.tap('scene2')
    expect(host.perform.snapshot).toMatchObject({ scene: null, queued: null })
    expect(said(made)).toBe('Night called off')
    script.render()
    expect(push.button('scene2')).toMatchObject({ rgb: PUSH_LED_COLORS.scene, animation: 0 })
  })

  it('keep what sounds now as a new scene with the dim button after the last, as one undo step', async () => {
    const made = await rig()
    const { push, host, script } = made
    const before = steps(made)
    host.perform.ride(SEA_TRACK, 0)
    push.tap('scene3')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Night', 'Scene 3'])
    const kept = scenes(made)[2]
    expect(kept.rides).toEqual({ [RAIN_TRACK]: 1, [SEA_TRACK]: 0 })
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Capture scene')
    expect(said(made)).toBe('Scene 3 keeps what sounds now')
    // The music is in it from then, and the next one is offered.
    expect(host.perform.snapshot.scene).toBe(kept.id)
    script.render()
    expect(push.button('scene3').rgb).toEqual(PUSH_LED_COLORS.play)
    expect(push.button('scene4').rgb).toEqual(PUSH_LED_COLORS.ready)
    expect(push.pad(5, 1).rgb).toEqual(PUSH_LED_COLORS.brush2Dim)
    push.tap('undo')
    expect(scenes(made)).toEqual([DAWN, NIGHT])
  })

  it('delete their scene with Delete held, and copy it with Duplicate held', async () => {
    const made = await rig()
    const { push, host } = made
    const before = steps(made)
    push.press('duplicate')
    push.tap('scene1')
    push.release('duplicate')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Dawn 2', 'Night'])
    expect(scenes(made)[1]).toMatchObject({ rides: DAWN.rides })
    expect(scenes(made)[1].id).not.toBe(DAWN.id)
    expect(said(made)).toBe('Dawn 2: a copy of Dawn')
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Duplicate scene')
    push.press('delete')
    push.tap('scene3')
    push.release('delete')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Dawn 2'])
    expect(said(made)).toBe('Night deleted. Undo brings it back')
    expect(steps(made)).toBe(before + 2)
    expect(host.arrangement.undoLabel).toBe('Delete scene')
    // Neither went to a scene, and neither hold was a tap: the strokes are as they were.
    expect(host.perform.snapshot.scene).toBeNull()
    expect(host.arrangement.strokes).toHaveLength(2)
    // On the button that keeps a scene, and on a pad of a scene, the two do nothing.
    push.press('delete')
    push.tap('scene3')
    push.tapPad(7, 0)
    push.release('delete')
    expect(scenes(made)).toHaveLength(2)
    expect(host.perform.snapshot.performing).toBe(false)
    expect(said(made)).toBe('Delete and Duplicate act on a scene with the button beside its row')
  })

  it('have Reset beside the cues, amber only while something is not as composed', async () => {
    const made = await rig()
    const { push, host, script } = made
    script.render()
    expect(push.button('scene8').color).toBe(0)
    push.tap('scene8')
    expect(said(made)).toBe('Nothing is being performed: the piece sounds as it was composed')
    push.tapPad(7, 1)
    script.render()
    expect(push.button('scene8').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('scene8')
    expect(host.perform.snapshot).toMatchObject({ performing: false, rides: {}, scene: null })
    expect(said(made)).toBe('As composed again')
    script.render()
    expect(push.button('scene8').color).toBe(0)
  })

  it('light Reset for a sound that still waits for its line, and a press calls it off', async () => {
    const made = await rig()
    const { push, host, script } = made
    const { advance } = await playing(made)
    push.tapPad(7, 1)
    expect(host.perform.snapshot).toMatchObject({ performing: false, queuedRides: { [SEA_TRACK]: 0 } })
    script.render()
    expect(push.button('scene8').rgb).toEqual(PUSH_LED_COLORS.warm)
    expect(script.render()?.top[5]?.on).toBe(true)
    push.tap('scene8')
    expect(said(made)).toBe('Called off: the piece stays as composed')
    expect(host.perform.snapshot).toMatchObject({ performing: false, rides: {}, queuedRides: {} })
    advance(1.5)
    expect(host.perform.snapshot).toMatchObject({ performing: false, rides: {} })
    script.render()
    expect(push.button('scene8').color).toBe(0)
  })

  it('light Reset for a scene that waits for its line, and a press calls it off', async () => {
    const made = await rig()
    const { push, host, script } = made
    await playing(made)
    push.tap('scene2')
    expect(host.perform.snapshot.queued).not.toBeNull()
    script.render()
    expect(push.button('scene8').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('scene8')
    expect(host.perform.snapshot).toMatchObject({ performing: false, queued: null, scene: null })
  })
})

describe('the Perform page of the display', () => {
  it('reads where the performance stands in its title, as the deck\'s line does', async () => {
    const made = await rig()
    const { push, host, script } = made
    expect(script.render()?.title).toBe('Perform · As composed')
    host.perform.ride(SEA_TRACK, 0)
    expect(script.render()?.title).toBe('Perform · By hand')
    const { advance } = await playing(made)
    host.perform.go('dawn', { quantize: 'none', morphBars: 0 })
    expect(script.render()?.title).toBe('Perform · Dawn')
    push.tap('scene2')
    expect(script.render()?.title).toBe('Perform · Dawn → Night in 3 beats')
    advance(1.5)
    expect(script.render()?.title).toBe('Perform · Night')
  })

  it('names the sounds over the lower buttons, filled and lit while they are in, and a press takes one out', async () => {
    const made = await rig()
    const { push, host, script } = made
    const screen = script.render()
    expect(labels(screen?.bottom)).toEqual(['Rain', 'Sea', 'Keys', null, null, null, null, null])
    expect(screen?.bottom.slice(0, 3).map((button) => button?.on)).toEqual([true, true, true])
    expect(push.button('lower1').rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('lower2').rgb).toEqual(PUSH_LED_COLORS.brush2)
    expect(push.button('lower4').color).toBe(0)
    push.tap('lower2')
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 0 })
    expect(script.render()?.bottom[1]).toMatchObject({ label: 'Sea', on: false })
    expect(push.button('lower2').rgb).toEqual(PUSH_LED_COLORS.brush2Dim)
    push.tap('lower2')
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 1 })
    // The keys have no colour of their own.
    push.tap('lower3')
    expect(host.perform.snapshot.rides).toMatchObject({ [KEYS_TRACK]: 0 })
    expect(script.render()?.bottom[2]).toMatchObject({ label: 'Keys', on: false })
    push.tap('lower5')
    expect(host.perform.snapshot.rides).toEqual({ [SEA_TRACK]: 1, [KEYS_TRACK]: 0 })
  })

  it('has what the encoders are, Follow, Capture, Update and Reset on the upper buttons', async () => {
    const made = await rig()
    const { push, host, script } = made
    const screen = script.render()
    expect(labels(screen?.top)).toEqual(['Dials', 'Sounds', 'Follow', 'Capture', 'Update', 'Reset', null, null])
    expect(screen?.top[0]?.on).toBe(true)
    expect(screen?.top[1]?.on).toBe(false)
    // Reset does something here, and says so with a dim light until there is something to give back.
    expect(push.button('upper6').rgb).toEqual(PUSH_LED_COLORS.ready)

    // Follow rules is the set's own switch: one undo step.
    const before = steps(made)
    push.tap('upper3')
    expect(host.arrangement.snapshot.perform.follow).toBe(true)
    expect(script.render()?.top[2]?.on).toBe(true)
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Follow rules')
    push.tap('upper3')
    expect(host.arrangement.snapshot.perform.follow).toBe(false)

    // Update needs a scene in play, and gives it what sounds now. Its name stays.
    push.tap('upper5')
    expect(said(made)).toBe('No scene is in play to update: Capture keeps what sounds now as a new one')
    push.tap('scene1')
    push.tap('lower2')
    push.tap('lower3')
    push.tap('upper5')
    expect(scenes(made)[0]).toMatchObject({
      id: 'dawn',
      name: 'Dawn',
      rides: { [RAIN_TRACK]: 1, [SEA_TRACK]: 1, [KEYS_TRACK]: 0 },
    })
    expect(host.arrangement.undoLabel).toBe('Update scene')
    expect(said(made)).toBe('Dawn is what sounds now')

    // Capture keeps a new one at the end.
    push.tap('upper4')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Night', 'Scene 3'])
    expect(host.perform.snapshot.scene).toBe(scenes(made)[2].id)

    // Reset is lit while something is not as composed, and gives the piece back.
    script.render()
    expect(push.button('upper6').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('upper6')
    expect(host.perform.snapshot).toMatchObject({ performing: false, scene: null })
    script.render()
    expect(push.button('upper6').rgb).toEqual(PUSH_LED_COLORS.ready)
  })

  it('puts the three dials on the encoders, and how a move lands: Go on, Morph over, Follow rules', async () => {
    const made = await rig()
    const { push, host } = made
    expect(names(made)).toEqual(['Energy', 'Space', 'Tone', 'Go on', 'Morph over', 'Follow rules', null, null])
    expect(values(made)).toEqual(['100 %', '50 %', '50 %', 'Bar', '2 bars', 'Off', null, null])
    const before = steps(made)

    // The dials are this visit's: they move, and nothing is written to the piece.
    push.turn('track1', -PUSH_STEPS_PER_RANGE / 2)
    push.turn('track2', PUSH_STEPS_PER_RANGE / 4)
    push.turn('track3', -PUSH_STEPS_PER_RANGE / 4)
    const { dials } = host.perform.snapshot
    expect(dials.energy).toBeCloseTo(0.5)
    expect(dials.space).toBeCloseTo(0.75)
    expect(dials.tone).toBeCloseTo(0.25)
    expect(values(made)?.slice(0, 3)).toEqual(['50 %', '75 %', '25 %'])
    expect(steps(made)).toBe(before)

    // The other three are the set's, kept with the piece: a touch of an encoder is one undo step.
    push.touch('track4', true)
    push.turn('track4', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.quantize).toBe(4)
    push.turn('track4', -3 * PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.quantize).toBe('none')
    push.touch('track4', false)
    expect(values(made)?.[3]).toBe('Now')
    expect(steps(made)).toBe(before + 1)
    expect(host.arrangement.undoLabel).toBe('Go on')

    push.turn('track5', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.morphBars).toBe(4)
    expect(values(made)?.[4]).toBe('4 bars')
    push.turn('track5', -3 * PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.morphBars).toBe(0)
    expect(values(made)?.[4]).toBe('Cut')

    push.turn('track6', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.follow).toBe(true)
    expect(values(made)?.[5]).toBe('On')
    // Turned further it stays on.
    push.turn('track6', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.perform.follow).toBe(true)
    push.turn('track7', PUSH_STEPS_PER_RANGE)
  })

  it('puts the sounds on the encoders with Sounds: how far each is let through, moved at once', async () => {
    const made = await rig()
    const { push, host, script } = made
    const { advance } = await playing(made)
    const before = steps(made)
    push.tap('upper2')
    const screen = script.render()
    expect(screen?.top[0]?.on).toBe(false)
    expect(screen?.top[1]?.on).toBe(true)
    expect(names(made)).toEqual(['Rain', 'Sea', 'Keys', null, null, null, null, null])
    expect(values(made)).toEqual(['100 %', '100 %', '100 %', null, null, null, null, null])
    // The piece plays, and the turn waits for no line.
    push.turn('track2', -PUSH_STEPS_PER_RANGE / 2)
    expect(host.perform.snapshot.rides[SEA_TRACK]).toBeCloseTo(0.5)
    expect(host.perform.snapshot.queuedRides).toEqual({})
    expect(values(made)?.[1]).toBe('50 %')
    push.turn('track2', -PUSH_STEPS_PER_RANGE)
    expect(host.perform.snapshot.rides[SEA_TRACK]).toBe(0)
    expect(values(made)?.[1]).toBe('Out')
    // As composed is as far as an encoder lets a sound through.
    push.turn('track3', PUSH_STEPS_PER_RANGE)
    expect(host.perform.rideOf(KEYS_TRACK)).toBe(1)
    advance(2)
    expect(host.perform.snapshot.rides[SEA_TRACK]).toBe(0)
    expect(steps(made)).toBe(before)
    // Dials puts the dials back.
    push.tap('upper1')
    expect(names(made)?.[0]).toBe('Energy')
  })
})

describe('more scenes and sounds than the pads have', () => {
  /** Nine scenes: the odd ones bring the rain in, the even ones take it out. */
  const nine = Array.from({ length: 9 }, (_, i) => scene(`Part ${i + 1}`, { [RAIN_TRACK]: i % 2 === 0 ? 1 : 0 }))

  it('shows the scenes further down with Down and back with Up, a row at a time, and seven with Shift', async () => {
    const made = await rig({ scenes: nine })
    const { push, host, script } = made
    script.render()
    // Parts 1 to 7 on the pads: the far row is the first, the row over the cues the seventh.
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(6, 0).rgb).toEqual(PUSH_LED_COLORS.brush1Dim)
    expect(push.pad(1, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('up').color).toBe(0)
    expect(push.button('down').color).toBe(16)
    push.tap('up')
    expect(said(made)).toBe('The first scene is on the far row')

    push.tap('down')
    expect(said(made)).toBe('Scenes 2 to 8 of 9 on the pads')
    script.render()
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1Dim)
    expect(push.button('up').color).toBe(16)
    // The buttons beside the rows go with them.
    push.tap('scene1')
    expect(host.perform.snapshot.scene).toBe('part-2')
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.play)
    expect(push.pad(7, 0).animation).toBe(PULSE)
    push.tapPad(1, 0)
    expect(said(made)).toBe('Rain goes out at once, as Part 8 has it')

    // To the end: the last scene, and the row after it to keep a new one.
    push.press('shift')
    push.tap('down')
    push.release('shift')
    expect(said(made)).toBe('Scenes 4 to 9 of 9 on the pads')
    script.render()
    expect(push.pad(2, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(1, 0).color).toBe(0)
    expect(push.button('scene6').rgb).toEqual(PUSH_LED_COLORS.scene)
    expect(push.button('scene7').rgb).toEqual(PUSH_LED_COLORS.ready)
    expect(push.button('down').color).toBe(0)
    push.tap('down')
    expect(said(made)).toBe('The last scene is on the pads')
    push.tap('scene7')
    expect(scenes(made)).toHaveLength(10)

    push.press('shift')
    push.tap('up')
    push.release('shift')
    script.render()
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.scene)
  })

  it('shows the next eight sounds with Page right: on the pads, the lower buttons and the encoders', async () => {
    const made = await rig({
      scenes: [scene('All', Object.fromEntries(Array.from({ length: 10 }, (_, i) => [soundTrack(21 + i), i === 8 ? 0 : 1])))],
    })
    const { push, host, script } = made
    // Ten more sounds on the field: with the rain, the sea and the keys, thirteen.
    for (let i = 0; i < 10; i += 1) {
      paint(made, stroke({ id: 21 + i, name: `Bell ${i + 1}`, url: `/bell-${i + 1}.wav` }, i, 1, 2))
    }
    const screen = script.render()
    expect(screen?.title).toBe('Perform · As composed · 1/2')
    expect(labels(screen?.bottom)).toEqual(['Rain', 'Sea', 'Bell 1', 'Bell 2', 'Bell 3', 'Bell 4', 'Bell 5', 'Bell 6'])
    expect(push.pad(7, 0).color).toBe(0)
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('pageLeft').color).toBe(0)
    expect(push.button('pageRight').color).toBe(16)

    push.tap('pageRight')
    const next = script.render()
    expect(next?.title).toBe('Perform · As composed · 2/2')
    expect(labels(next?.bottom)).toEqual(['Bell 7', 'Bell 8', 'Bell 9', 'Bell 10', 'Keys', null, null, null])
    // The scene takes the ninth bell out and leaves the keys alone.
    expect(push.pad(7, 1).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.brush1Dim)
    expect(push.pad(7, 4).color).toBe(0)
    expect(push.button('pageLeft').color).toBe(16)
    expect(push.button('pageRight').color).toBe(0)
    push.tapPad(7, 2)
    expect(host.perform.snapshot.rides).toEqual({ [soundTrack(29)]: 0 })
    push.tap('lower1')
    expect(host.perform.snapshot.rides).toEqual({ [soundTrack(29)]: 0, [soundTrack(27)]: 0 })
    push.tap('upper2')
    expect(names(made)).toEqual(['Bell 7', 'Bell 8', 'Bell 9', 'Bell 10', 'Keys', null, null, null])
    push.turn('track2', -PUSH_STEPS_PER_RANGE)
    expect(host.perform.snapshot.rides[soundTrack(28)]).toBe(0)
    push.tap('pageRight')
    expect(said(made)).toBe('Nothing after these')

    push.tap('pageLeft')
    expect(labels(script.render()?.bottom)?.[0]).toBe('Rain')
  })
})

describe('the touch strip in Perform', () => {
  it('is Energy under a finger, and its lights are a bar from the foot to where the dial stands', async () => {
    const made = await rig()
    const { push, host, script } = made
    const mix = host.page.controls['reverb.mix']
    script.render()
    // At rest Energy is all the way up.
    expect(push.stripLeds().every((led) => led > 0)).toBe(true)
    push.touch('strip', true)
    push.slide(0.5)
    expect(host.perform.snapshot.dials.energy).toBeCloseTo(0.5, 2)
    expect(said(made)).toBe('Energy 50 %')
    script.render()
    const leds = push.stripLeds()
    expect(leds[0]).toBeGreaterThan(0)
    expect(leds[10]).toBeGreaterThan(0)
    expect(leds[20]).toBe(0)
    expect(leds[30]).toBe(0)
    push.slide(0)
    expect(host.perform.snapshot.dials.energy).toBe(0)
    script.render()
    expect(push.stripLeds().filter((led) => led > 0)).toHaveLength(1)
    push.liftStrip()
    // The dial stays where the finger left it, the reverb was never touched, and nothing was written.
    expect(host.perform.snapshot.dials.energy).toBe(0)
    expect(host.page.controls['reverb.mix']).toBe(mix)
    // A dial moved elsewhere shows on the strip as well.
    host.perform.dial('energy', 1)
    script.render()
    expect(push.stripLeds().every((led) => led > 0)).toBe(true)
  })
})

describe('the wheel and Capture of a Push 3', () => {
  it('walks the scenes with a turn, goes to the one shown with its press, and to the one beside with a nudge', async () => {
    const made = await rig({ model: 3, scenes: [DAWN, NIGHT, scene('Noon', { [RAIN_TRACK]: 0 })] })
    const { push, host } = made
    push.tap('jogPress')
    expect(said(made)).toBe('Turn the wheel to a scene first: its press goes there')
    push.turn('jog', 1)
    expect(said(made)).toBe('Scene 1 of 3: Dawn. The press of the wheel goes there')
    push.turn('jog', 1)
    expect(said(made)).toBe('Scene 2 of 3: Night. The press of the wheel goes there')
    // Walking is looking: nothing is gone to, and the playhead stays.
    expect(host.perform.snapshot.scene).toBeNull()
    expect(host.page.playheadSec).toBe(0)
    push.tap('jogPress')
    expect(host.perform.snapshot.scene).toBe('night')
    expect(said(made)).toBe('Night at once')
    push.turn('jog', 5)
    expect(said(made)).toBe('Scene 3 of 3: Noon. The press of the wheel goes there')

    // A nudge is the scene before or after the one in play.
    push.tap('jogLeft')
    expect(host.perform.snapshot.scene).toBe('dawn')
    push.tap('jogLeft')
    expect(said(made)).toBe('Dawn is the first scene')
    push.tap('jogRight')
    push.tap('jogRight')
    expect(host.perform.snapshot.scene).toBe('noon')
    push.tap('jogRight')
    expect(said(made)).toBe('Noon is the last scene')
    expect(host.arrangement.snapshot.markers).toEqual([])
  })

  it('keeps a scene with Capture, and nothing that was played', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    host.page.keep = { ...host.page.keep, heldSec: 4 }
    script.render()
    expect(push.button('capture').color).toBe(16)
    push.tap('capture')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Night', 'Scene 3'])
    expect(host.perform.snapshot.scene).toBe(scenes(made)[2].id)
    expect(host.log).toEqual([])
  })

  it('are not on a Push 2, which has the rest', async () => {
    const made = await rig({ model: 2 })
    const { push, host, script } = made
    const buttons = pushButtons(2)
    for (const button of ['capture', 'jogPress', 'jogLeft', 'jogRight'] as const) expect(buttons.has(button), button).toBe(false)
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    script.render()
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    // A scene is kept with the dim scene button, or with Capture over the display.
    push.tap('scene3')
    push.tap('upper4')
    expect(scenes(made).map((entry) => entry.name)).toEqual(['Dawn', 'Night', 'Scene 3', 'Scene 4'])
    push.tap('scene1')
    expect(host.perform.snapshot.scene).toBe('dawn')
    push.touch('strip', true)
    push.slide(0)
    expect(host.perform.snapshot.dials.energy).toBe(0)
  })
})

describe('Stop Clip in Perform', () => {
  it('calls off the scene that waits, and is what it was with none waiting', async () => {
    const made = await rig()
    const { push, host, script } = made
    await playing(made)
    host.setChordsPlaying(true)
    push.tap('scene2')
    script.render()
    expect(push.button('stopClip').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('stopClip')
    expect(host.perform.snapshot).toMatchObject({ scene: null, queued: null })
    expect(said(made)).toBe('Night called off')
    // The chords went on: the press was the scene's.
    expect(host.page.chordsPlaying).toBe(true)
    push.tap('stopClip')
    expect(host.page.chordsPlaying).toBe(false)
    script.render()
    expect(push.button('stopClip').color).toBe(0)
    push.tap('stopClip')
    expect(said(made)).toBe('No scene waits for its line, and there are no chords, held notes or listening to stop')
  })
})

describe('outside Perform', () => {
  it('gives every one of those controls back what it did', async () => {
    const made = await rig({ model: 3, cues: [SEA_CUE] })
    const { push, host, script } = made
    // Back to the field with Session.
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'device' })
    const set = host.arrangement.snapshot.perform
    script.render()
    // The pads are the piece again: the rain's first two bars at the front.
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(6, 0).color).toBe(0)
    expect(push.pad(0, 0).color).toBe(0)
    push.tapPad(7, 0)
    expect(host.page.selectedId).toBe(host.arrangement.strokes[0].id)

    // The scene buttons are the markers.
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.ready)
    expect(push.button('scene8').color).toBe(0)
    host.seek(8)
    push.tap('scene1')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8])

    // The strip is the reverb's mix.
    push.touch('strip', true)
    push.slide(1)
    expect(host.page.controls['reverb.mix']).toBe(1)
    expect(host.perform.snapshot.dials.energy).toBe(1)

    // Up and Down walk the strokes, Page left and right the parameters.
    push.tap('down')
    expect(said(made)).toBe('Sea · 9.1 to 11.1')
    push.tap('up')
    expect(said(made)).toBe('Rain · 1.1 to 5.1')

    // The wheel moves the playhead and steps between markers; its press sets and removes one.
    push.turn('jog', 2)
    expect(host.page.playheadSec).toBe(9)
    push.tap('jogLeft')
    expect(host.page.playheadSec).toBe(8)
    push.tap('jogPress')
    expect(host.arrangement.snapshot.markers).toEqual([])

    // Capture keeps what was played, and Stop Clip stops the chords.
    push.tap('capture')
    expect(host.log).toEqual(['keep'])
    host.setChordsPlaying(true)
    push.tap('stopClip')
    expect(host.page.chordsPlaying).toBe(false)

    // Delete and Duplicate held act on the stroke under a pad.
    push.press('duplicate')
    push.tapPad(7, 0)
    push.release('duplicate')
    expect(host.arrangement.strokes).toHaveLength(3)

    // None of it was the performance's, or the set's.
    expect(host.perform.snapshot).toMatchObject({ performing: false, scene: null, queued: null })
    expect(host.arrangement.snapshot.perform).toBe(set)
  })

  it('leaves the display\'s buttons and encoders to the page that shows, and the pads to the notes', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.tap('note')
    expect(script.settings).toMatchObject({ pads: 'notes', page: 'device' })
    push.tapPad(0, 0)
    expect(host.log).toEqual(['note on 36', 'note off 36'])
    expect(script.render()?.title).not.toMatch(/^Perform/)
    push.tap('lower2')
    push.turn('track1', -PUSH_STEPS_PER_RANGE)
    expect(host.perform.snapshot).toMatchObject({ performing: false, rides: {} })
    expect(scenes(made)).toEqual([DAWN, NIGHT])
  })
})

describe('what a slip of the hand cannot do in Perform', () => {
  it('deletes and duplicates no stroke with Delete or Duplicate pressed by themselves', async () => {
    const made = await rig()
    const { push, host } = made
    const before = steps(made)
    host.select(host.arrangement.strokes[0].id)
    push.tap('delete')
    expect(host.arrangement.strokes).toHaveLength(2)
    expect(said(made)).toBe('Hold Delete and press a scene button to delete its scene, or a cue pad to take its cue away')
    push.tap('duplicate')
    expect(host.arrangement.strokes).toHaveLength(2)
    expect(said(made)).toBe('Hold Duplicate and press a scene button to make a copy of its scene')
    expect(steps(made)).toBe(before)
    expect(scenes(made)).toEqual([DAWN, NIGHT])
  })

  it('leaves the note pads where they are with the Octave buttons', async () => {
    const made = await rig()
    const { push, script } = made
    const { octave } = script.settings
    push.tap('octaveUp')
    expect(said(made)).toBe('No pad plays a note while the pads perform. Up and Down move the scenes')
    push.tap('octaveDown')
    expect(script.settings.octave).toBe(octave)
  })
})

describe('where a dial rests', () => {
  it('stops a turn that comes to it or goes over it, so nothing is left a hair off, and lets the next turn leave', async () => {
    const made = await rig()
    const { push, host } = made
    push.turn('track2', PUSH_STEPS_PER_RANGE / 4)
    expect(host.perform.snapshot.dials.space).toBeCloseTo(0.75)
    expect(host.perform.snapshot.performing).toBe(true)
    // A little further than the middle: it stops there, and the piece is as composed again.
    push.turn('track2', -PUSH_STEPS_PER_RANGE / 4 - 10)
    expect(host.perform.snapshot.dials.space).toBe(0.5)
    expect(host.perform.snapshot.performing).toBe(false)
    // One step away from rest is one step, not held back.
    push.turn('track2', -1)
    expect(host.perform.snapshot.dials.space).toBeCloseTo(0.5 - 1 / PUSH_STEPS_PER_RANGE)
    push.turn('track2', -1)
    expect(host.perform.snapshot.dials.space).toBeCloseTo(0.5 - 2 / PUSH_STEPS_PER_RANGE)
    // And coming back, the step that reaches its neighbourhood lands on it.
    push.turn('track2', 1)
    expect(host.perform.snapshot.dials.space).toBe(0.5)
  })
})
