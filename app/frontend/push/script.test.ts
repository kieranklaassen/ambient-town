// The Push script against a stand-in Push and a page whose audio runs. Each
// test plays the device as a person would (hit a pad, turn an encoder) and
// reads what the app did and what the device shows.

import { afterEach, describe, expect, it } from 'vitest'

import { runTool } from '@/agent/run'
import { standIn } from '@/agent/testing-engine'
import { brushTrackName } from '@/audio/live-engine'
import { createSampleRegion } from '@/pages/live/timeline-model'
import { findStripHost } from '@kieranklaassen/live-mix'

import { PUSH_LED_COLORS } from './colors'
import { PUSH_STEPS_PER_CHOICE, PUSH_STEPS_PER_RANGE } from './script'
import { createPushRig, type PushRig } from './testing'

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }

const rigs: PushRig[] = []

async function rig(options: Parameters<typeof createPushRig>[0] = {}): Promise<PushRig> {
  const made = await createPushRig({ library: [RAIN, SEA], ...options })
  rigs.push(made)
  return made
}

afterEach(async () => {
  for (const made of rigs.splice(0)) {
    // Nothing the script sent falls outside the documented protocol.
    expect(made.push.errors).toEqual([])
    made.script.dispose()
    await made.device.close()
    await made.engine.close()
  }
})

function stroke(sample: typeof RAIN, startSec = 0) {
  return createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec, row: 0, rows: 2 })
}

describe('the pads as notes', () => {
  it('play the key from the bottom left, and light root, scale and sounding pads apart', async () => {
    const { push, host, script } = await rig()
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.root)
    expect(push.pad(0, 1).rgb).toEqual(PUSH_LED_COLORS.key)
    expect(push.pad(0, 7).rgb).toEqual(PUSH_LED_COLORS.root)
    push.hitPad(0, 0, 100)
    push.hitPad(0, 2, 100)
    expect(host.log).toEqual(['note on 36', 'note on 40'])
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.sounding)
    // The same note a row up lights with it: C3 is at the left of row 2 and at the right of row 0.
    push.hitPad(0, 7, 100)
    script.render()
    expect(push.pad(2, 1).rgb).toEqual(PUSH_LED_COLORS.sounding)
    push.releasePad(0, 0)
    push.releasePad(0, 2)
    push.releasePad(0, 7)
    expect(host.log.slice(-3)).toEqual(['note off 36', 'note off 40', 'note off 48'])
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.root)
  })

  it('follow the key of the arrangement', async () => {
    const { push, host, script } = await rig()
    host.setScale({ root: 2, scale: 'minor-pentatonic' })
    push.tapPad(0, 0)
    push.tapPad(0, 1)
    push.tapPad(1, 0)
    expect(host.log).toEqual([
      'note on 38',
      'note off 38',
      'note on 41',
      'note off 41',
      'note on 45',
      'note off 45',
    ])
    script.render()
    // Five notes to the octave: the root comes back on the sixth pad.
    expect(push.pad(0, 5).rgb).toEqual(PUSH_LED_COLORS.root)
  })

  it('move by octaves, and to the chromatic layout and back', async () => {
    const { push, host, script, stored } = await rig()
    push.tap('octaveUp')
    push.tapPad(0, 0)
    expect(host.log.at(-2)).toBe('note on 48')
    push.tap('octaveDown')
    push.tap('octaveDown')
    push.tapPad(0, 0)
    expect(host.log.at(-2)).toBe('note on 24')
    push.tap('layout')
    expect(script.settings.layout).toBe('chromatic')
    push.tapPad(0, 1)
    expect(host.log.at(-2)).toBe('note on 25')
    script.render()
    // C sharp is not in C major: its pad stays dark, and D beside it is lit.
    expect(push.pad(0, 1).color).toBe(0)
    expect(push.pad(0, 2).rgb).toEqual(PUSH_LED_COLORS.key)
    expect(push.button('layout').color).toBe(127)
    expect(stored.at(-1)).toMatchObject({ layout: 'chromatic', octave: 1 })
  })

  it('press, bend and slide the note of the finger on them, and no other', async () => {
    const { push, host } = await rig()
    push.hitPad(0, 0, 100)
    push.hitPad(0, 2, 100)
    push.pressPad(0, 2, 1)
    // A pad to the right in the key of the piece is a step of its scale.
    push.bendPad(0, 0, 1)
    push.slidePad(0, 0, 1)
    expect(host.log.slice(0, 2)).toEqual(['note on 36', 'note on 40'])
    expect(host.log).toContain('press 40 1')
    expect(host.log).toContain('bend 36 2')
    expect(host.log).toContain('slide 36 1')
    expect(host.log.some((line) => line.startsWith('press 36') || line.startsWith('bend 40'))).toBe(false)
    push.releasePad(0, 0)
    push.releasePad(0, 2)
    expect(host.log.filter((line) => line.startsWith('note off'))).toEqual(['note off 36', 'note off 40'])
  })

  it('say nothing of a finger where they are the field, chords or the performance', async () => {
    const { push, host, script } = await rig()
    script.set({ pads: 'field' })
    push.hitPad(7, 7, 100)
    push.pressPad(7, 7, 1)
    push.bendPad(7, 7, 1)
    push.releasePad(7, 7)
    expect(host.log.filter((line) => /^(note|press|bend|slide)/.test(line))).toEqual([])
  })

  it('end the note a pad began, though the pads changed under the finger', async () => {
    const { push, host } = await rig()
    push.hitPad(0, 0)
    push.tap('octaveUp')
    push.tap('layout')
    push.releasePad(0, 0)
    expect(host.log).toEqual(['note on 36', 'note off 36'])
  })

  it('hold notes with Repeat as the latch, and let them go with Stop', async () => {
    const { push, host, script } = await rig()
    push.tap('repeat')
    expect(host.page.latch).toBe(true)
    push.tapPad(0, 0)
    push.tapPad(0, 4)
    expect(host.page.latched).toEqual([36, 43])
    script.render()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.sounding)
    expect(push.button('repeat').color).toBe(127)
    expect(push.button('stopClip').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('stopClip')
    expect(host.page.latched).toEqual([])
    expect(host.log.slice(-2)).toEqual(['note off 36', 'note off 43'])
  })

  it('let go of what is held when the script ends', async () => {
    const { push, host, script } = await rig()
    push.hitPad(1, 1)
    script.dispose()
    expect(host.log).toEqual(['note on 43', 'note off 43'])
  })
})

describe('the transport and the field', () => {
  it('starts and stops with Play, and pauses with Shift', async () => {
    const { push, host, script } = await rig()
    push.tap('play')
    expect(host.page.transport).toBe('playing')
    script.render()
    expect(push.button('play').rgb).toEqual(PUSH_LED_COLORS.play)
    push.press('shift')
    push.tap('play')
    expect(host.page.transport).toBe('paused')
    push.tap('play')
    expect(host.page.transport).toBe('playing')
    push.release('shift')
    push.tap('play')
    expect(host.page.transport).toBe('stopped')
  })

  it('moves the playhead with the arrows and the jog wheel, inside the loop', async () => {
    const { push, host } = await rig({ model: 3 })
    push.tap('right')
    push.tap('right')
    expect(host.page.playheadSec).toBe(4)
    push.turn('jog', 3)
    expect(host.page.playheadSec).toBe(5.5)
    push.tap('left')
    expect(host.page.playheadSec).toBe(3.5)
    push.turn('jog', -40)
    expect(host.page.playheadSec).toBe(0)
    push.turn('jog', 100)
    expect(host.page.playheadSec).toBe(32)
  })

  it('sets the tempo with the tempo encoder, a beat a minute a click, and leaves the playhead alone', async () => {
    const { push, host, script } = await rig({ model: 2 })
    const steps = host.arrangement.undoSteps.length
    push.turn('tempo', 4)
    expect(host.arrangement.bpm).toBe(124)
    expect(host.page.playheadSec).toBe(0)
    expect(script.render()?.message).toBe('Tempo 124 bpm')
    push.turn('tempo', -500)
    expect(host.arrangement.bpm).toBe(40)
    // The whole turn is one undo step, as a knob's is.
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    host.arrangement.undo()
    expect(host.arrangement.bpm).toBe(120)
    host.arrangement.undo()
  })

  it('records with Record', async () => {
    const { push, host, script } = await rig()
    host.page.input = { ...host.page.input, enabled: true }
    push.tap('record')
    expect(host.page.recording.state).toBe('recording')
    script.render()
    expect(push.button('record').rgb).toEqual(PUSH_LED_COLORS.record)
    push.tap('record')
    expect(host.page.recording.state).toBe('idle')
    expect(host.log).toEqual(['record', 'stop recording'])
  })

  it('undoes and redoes, duplicates and deletes the selected stroke', async () => {
    const { push, host, script } = await rig()
    const first = stroke(RAIN)
    host.ensureSound(RAIN.id, RAIN.name, RAIN.url)
    await host.loadSample(RAIN.id, RAIN.url)
    host.arrangement.commit([first], 'Paint stroke')
    // The engine builds the sound's track before the next press, as it has between two presses of a hand.
    await new Promise((resolve) => setTimeout(resolve, 20))
    script.render()
    // Nothing is selected: the two buttons are dark and do nothing.
    expect(push.button('duplicate').color).toBe(0)
    push.tap('duplicate')
    push.tap('delete')
    expect(host.arrangement.strokes).toHaveLength(1)
    host.select(first.id)
    script.render()
    expect(push.button('duplicate').color).toBe(16)
    push.tap('duplicate')
    expect(host.arrangement.strokes).toHaveLength(2)
    expect(host.page.selectedId).not.toBe(first.id)
    push.tap('delete')
    expect(host.arrangement.strokes.map((entry) => entry.id)).toEqual([first.id])
    expect(host.page.selectedId).toBeNull()
    push.tap('undo')
    expect(host.arrangement.strokes).toHaveLength(2)
    push.press('shift')
    push.tap('undo')
    push.release('shift')
    expect(host.arrangement.strokes).toHaveLength(1)
  })
})

describe('the device page', () => {
  it('shows the channel in the strip: its devices on top, the channels below, eight knobs between', async () => {
    const { push, script } = await rig()
    const screen = script.render()
    expect(screen?.title).toBe('Keys · Sine')
    expect(screen?.top.map((button) => button?.label ?? null)).toEqual([
      'Sine',
      'Out',
      null,
      null,
      null,
      null,
      null,
      null,
    ])
    expect(screen?.bottom.slice(0, 4).map((button) => button?.label)).toEqual([
      'Keys',
      'Sound',
      'Mic',
      'Master',
    ])
    expect(screen?.top[0]?.on).toBe(true)
    expect(screen?.bottom[0]?.on).toBe(true)
    expect(screen?.status).toBe('C Major · 120 bpm · Stopped')
    expect(push.button('upper1').color).not.toBe(0)
    expect(push.button('upper3').color).toBe(0)
    expect(push.button('device').color).toBe(127)
  })

  it('turns the instrument\'s knobs as its panel does: the sine\'s gain smoothly', async () => {
    const { push, host, engine, script } = await rig()
    const device = engine.synth.device
    // A gain from 0 to 2 is a range and not three settings: it reads to two places and moves with the encoder.
    expect(script.render()?.cells[0]).toMatchObject({ label: 'Gain', value: '0.20', bar: 0.1 })
    push.turn('track1', PUSH_STEPS_PER_RANGE / 10)
    // The instrument is the arrangement's: the knob is written there, and rendered from it.
    await engine.whenRendered()
    expect(device.getParam('gain')).toBeCloseTo(0.4, 5)
    expect(script.render()?.cells[0]).toMatchObject({ value: '0.40' })
    expect(script.render()?.cells[0]?.bar).toBeCloseTo(0.2, 5)
    host.arrangement.undo()
    await engine.whenRendered()
    expect(device.getParam('gain')).toBeCloseTo(0.2, 5)
  })

  it('turns a knob that counts in whole steps, as its panel does: an effect\'s repeats', async () => {
    const { push, host, engine, context, script } = await rig()
    standIn(engine, context, 'cascade')
    const added = await runTool(host, 'add_effect', { channel: 'master', deviceId: 'cascade' }, 'script')
    expect(added.ok).toBe(true)
    push.tap('master')
    expect(script.render()?.top[2]?.label).toBe('Cascade')
    push.tap('upper3')
    const cascade = () => engine.effectHost('master')!.host.inserts.find((device) => device.id === 'cascade')!
    // The kit says which knobs count (`step: 1`): a range is not taken for a list by its numbers alone.
    expect(script.render()?.cells[2]).toMatchObject({ label: 'Repeats', value: '5' })
    push.turn('track3', PUSH_STEPS_PER_CHOICE - 1)
    await engine.whenRendered()
    expect(cascade().getParam('repeats')).toBe(5)
    push.turn('track3', 1)
    await engine.whenRendered()
    expect(cascade().getParam('repeats')).toBe(6)
    expect(script.render()?.cells[2]).toMatchObject({ value: '6' })
  })

  it('turns a level smoothly, finer with Shift, and marks the encoder under a finger', async () => {
    const { push, host, script } = await rig()
    push.tap('upper2')
    const cell = script.render()?.cells[0]
    expect(script.render()?.title).toBe('Keys · Out')
    expect(cell).toMatchObject({ label: 'Level', value: '+0.0 dB' })
    const start = cell?.bar ?? 0
    push.touch('track1', true)
    push.turn('track1', 28)
    const moved = script.render()?.cells[0]
    expect(moved?.touched).toBe(true)
    expect(moved?.bar).toBeCloseTo(start + 28 / PUSH_STEPS_PER_RANGE, 5)
    expect(host.page.controls['synth.level']).toBeCloseTo(1.15, 5)
    push.press('shift')
    push.turn('track1', 28)
    push.release('shift')
    expect(script.render()?.cells[0]?.bar).toBeCloseTo(start + 30.8 / PUSH_STEPS_PER_RANGE, 5)
    push.touch('track1', false)
    expect(script.render()?.cells[0]?.touched).toBeUndefined()
    // The pan beside it rests in the middle.
    expect(script.render()?.cells[1]).toMatchObject({ label: 'Pan', bar: 0.5, from: 0.5 })
  })

  it('follows the strip to another channel, and takes it there', async () => {
    const { push, host, engine, script } = await rig()
    push.tap('lower4')
    expect(host.page.deviceChannel).toBe('master')
    const screen = script.render()
    expect(screen?.title).toBe('Master · Master')
    // The master's own page, then its effects: the plate and the limiter every piece starts with.
    expect(screen?.top.slice(0, 4).map((button) => button?.label ?? null)).toEqual([
      'Master',
      'Plate Reverb',
      'Ambient Limiter',
      null,
    ])
    expect(screen?.cells[0]).toMatchObject({ label: 'Gain', value: '-1.9 dB' })
    push.tap('upper2')
    const reverb = script.render()
    // The plate is an effect of the chain: its page says the device's own name and the preset its knobs are on.
    expect(reverb?.title).toBe('Master · Plate Reverb · Medium plate')
    expect(reverb?.cells.slice(0, 4).map((cell) => cell?.label)).toEqual([
      'Mix',
      'Decay',
      'Damping',
      'Pre delay',
    ])
    // An effect's knob is turned from where its device stands, and the device follows the arrangement:
    // one message of the encoder, then the graph catches up, as between two messages of a real turn.
    push.turn('track1', PUSH_STEPS_PER_RANGE / 5)
    // Its Mix is the one the Reverb control reads.
    expect(host.page.controls['reverb.mix']).toBeCloseTo(0.55, 5)
    await engine.whenRendered()
    expect(engine.masterPlate()?.getParam('mix')).toBeCloseTo(0.55, 5)
    push.turn('track1', PUSH_STEPS_PER_RANGE / 5)
    expect(host.page.controls['reverb.mix']).toBeCloseTo(0.75, 5)
    // The Master button goes there from anywhere, and back.
    push.tap('lower1')
    push.tap('master')
    expect(host.page.deviceChannel).toBe('master')
    push.tap('master')
    expect(host.page.deviceChannel).toBe('instrument')
  })

  it('has the plate as one of the master\'s effects: switched off and taken out like any, and the touch strip brings it back', async () => {
    const { push, host, engine, script } = await rig()
    const pages = () => script.render()?.top.slice(0, 4).map((button) => button?.label ?? null)
    push.tap('master')
    push.tap('upper2')
    expect(script.render()?.bottom[7]).toMatchObject({ label: 'On', on: true })
    push.tap('lower8')
    await engine.whenRendered()
    expect(script.render()?.bottom[7]).toMatchObject({ label: 'Off', on: false })
    expect(engine.masterPlate()?.bypass).toBe(true)
    // Switched off it is still the piece's plate, and the Reverb control reads its knob.
    expect(host.page.controls['reverb.mix']).toBe(0.35)
    // Delete held, and its button over the display: the plate comes off the chain, and there is no reverb to read.
    push.press('delete')
    push.tap('upper2')
    push.release('delete')
    await engine.whenRendered()
    expect(pages()).toEqual(['Master', 'Ambient Limiter', null, null])
    expect(engine.masterPlate()).toBeNull()
    expect(host.page.controls['reverb.mix']).toBe(0)
    // The touch strip is the reverb's mix still: slid up, it puts the plate back, first on the master and switched on.
    push.touch('strip', true)
    push.slide(1)
    await engine.whenRendered()
    expect(pages()).toEqual(['Master', 'Plate Reverb', 'Ambient Limiter', null])
    expect(host.page.controls['reverb.mix']).toBe(1)
    expect(engine.masterPlate()?.bypass).toBe(false)
    expect(engine.masterPlate()?.getParam('mix')).toBe(1)
    // Each was an edit of the arrangement: undo takes the plate off again, then puts back the one that was switched off.
    host.arrangement.undo()
    await engine.whenRendered()
    expect(pages()).toEqual(['Master', 'Ambient Limiter', null, null])
    host.arrangement.undo()
    await engine.whenRendered()
    expect(pages()).toEqual(['Master', 'Plate Reverb', 'Ambient Limiter', null])
    expect(engine.masterPlate()?.bypass).toBe(true)
  })

  it('turns an effect on the master through the arrangement: one touch, one undo', async () => {
    const { push, host, engine, context, script } = await rig()
    standIn(engine, context, 'tape-echo')
    const added = await runTool(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' }, 'script')
    expect(added.ok).toBe(true)
    push.tap('master')
    const screen = script.render()
    expect(screen?.top[2]?.label).toBe('Tape Echo')
    push.tap('upper3')
    const shown = script.render()
    // The preset its knobs are on is said with it.
    expect(shown?.title).toMatch(/^Master · Tape Echo( · [^·]+)? · 1\/2$/)
    expect(shown?.bottom[7]).toMatchObject({ label: 'On', on: true })
    // The echo went in front of the limiter, which stays last.
    expect(screen?.top[3]?.label).toBe('Ambient Limiter')
    const theEcho = () => engine.effectHost('master')!.host.inserts.find((device) => device.id === 'tape-echo')!
    const echo = theEcho()
    const before = echo.getParam('time')
    push.touch('track1', true)
    push.turn('track1', 30)
    push.turn('track1', 30)
    push.touch('track1', false)
    await engine.whenRendered()
    expect(echo.getParam('time')).toBeGreaterThan(before)
    host.arrangement.undo()
    await engine.whenRendered()
    expect(theEcho().getParam('time')).toBe(before)
    // The second bank, and the effect's switch.
    push.tap('pageRight')
    expect(script.render()?.title).toMatch(/^Master · Tape Echo( · [^·]+)? · 2\/2$/)
    // Past its last eight is the device after it in the chain, and Page left comes back.
    push.tap('pageRight')
    expect(script.render()?.title).toMatch(/^Master · Ambient Limiter/)
    push.tap('pageRight')
    expect(script.render()?.message).toBe('Nothing after these')
    push.tap('pageLeft')
    expect(script.render()?.title).toMatch(/^Master · Tape Echo( · [^·]+)? · 2\/2$/)
    push.tap('lower8')
    await engine.whenRendered()
    expect(script.render()?.bottom[7]).toMatchObject({ label: 'Off', on: false })
  })

  it('writes nothing to an effect taken out while a finger is still on its encoder', async () => {
    const { push, host, engine, context, script } = await rig()
    standIn(engine, context, 'tape-echo')
    const added = await runTool(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' }, 'script')
    expect(added.ok).toBe(true)
    push.tap('master')
    push.tap('upper3')
    expect(script.render()?.title).toMatch(/^Master · Tape Echo/)
    push.touch('track1', true)
    push.turn('track1', 30)
    // The other hand takes the echo out: Delete held, and its button over the display.
    push.press('delete')
    push.tap('upper3')
    push.release('delete')
    await engine.whenRendered()
    expect(script.render()?.top.map((button) => button?.label ?? null)).not.toContain('Tape Echo')
    // The encoder is still the echo's while the finger stays. A turn now is no edit, and nothing is thrown at the device.
    expect(() => push.turn('track1', 30)).not.toThrow()
    push.touch('track1', false)
    // Undo is still the taking out, and puts the echo back as it was turned.
    host.arrangement.undo()
    await engine.whenRendered()
    expect(script.render()?.top[2]?.label).toBe('Tape Echo')
  })

  it('steps a parameter with named values one at a time', async () => {
    const { push, host, script } = await rig()
    push.tap('lower3')
    const screen = script.render()
    expect(screen?.title).toBe('Mic · Mic')
    expect(screen?.cells[2]).toMatchObject({ label: 'Hear myself', value: 'On' })
    push.turn('track3', -(PUSH_STEPS_PER_CHOICE - 1))
    expect(host.page.controls['input.monitor']).toBe(1)
    push.turn('track3', -1)
    expect(host.page.controls['input.monitor']).toBe(0)
    expect(script.render()?.cells[2]?.value).toBe('Off')
  })

  it('sets the master gain with the master encoder, whatever the page', async () => {
    const { push, host } = await rig()
    push.tap('mix')
    const before = host.page.controls['master.gain']
    push.turn('master', -28)
    expect(host.page.controls['master.gain']).toBeCloseTo(before - 0.15, 5)
  })

  it('says so before audio has started', async () => {
    const { host, script } = await rig()
    const page = { ...host, engine: () => null }
    Object.assign(script, { host: { page: () => page, chords: () => null } })
    expect(script.render()?.note).toBe('Audio is starting')
  })
})

describe('the mix page', () => {
  async function painted() {
    const made = await rig()
    const { host, engine } = made
    host.ensureSound(RAIN.id, RAIN.name, RAIN.url)
    host.ensureSound(SEA.id, SEA.name, SEA.url)
    host.arrangement.commit([stroke(RAIN), stroke(SEA, 4)], 'Paint stroke')
    await engine.whenRendered()
    made.push.tap('mix')
    return made
  }

  it('puts the painted sounds on the encoders and the buttons below', async () => {
    const { push, host, engine, script } = await painted()
    const screen = script.render()
    expect(screen?.title).toBe('Mix · Levels')
    expect(screen?.cells.slice(0, 3).map((cell) => cell?.label ?? null)).toEqual(['Rain', 'Sea', null])
    expect(screen?.cells[0]?.value).toBe('+0.0 dB')
    push.touch('track2', true)
    push.turn('track2', -70)
    push.turn('track2', -70)
    push.touch('track2', false)
    const level = () => findStripHost(engine.arbiter.score, brushTrackName(SEA.id))?.strip.level
    // The fader's whole travel is 280 steps: half of it down from unity is a quarter.
    expect(level()).toBeCloseTo(0.25, 5)
    expect(script.render()?.cells[1]?.value).toBe('-12.0 dB')
    host.arrangement.undo()
    expect(level()).toBe(1)
    // Pans on the second button above.
    push.tap('upper2')
    push.turn('track1', 70)
    expect(findStripHost(engine.arbiter.score, brushTrackName(RAIN.id))?.strip.pan).toBeCloseTo(0.5, 5)
    expect(script.render()).toMatchObject({ title: 'Mix · Pans' })
    expect(script.render()?.cells[0]?.from).toBe(0.5)
  })

  it('picks a sound with its button, and mutes and solos it', async () => {
    const { push, host, engine, script } = await painted()
    push.tap('lower2')
    expect(host.page.brush?.id).toBe(SEA.id)
    host.page.activeSound = { sampleId: SEA.id, name: SEA.name, colour: 1 }
    script.render()
    expect(push.button('lower2').rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('lower1').rgb).toEqual(PUSH_LED_COLORS.brush1Dim)
    push.tap('mute')
    const strip = () => findStripHost(engine.arbiter.score, brushTrackName(SEA.id))?.strip
    expect(strip()?.mute).toBe(true)
    script.render()
    expect(push.button('mute').rgb).toEqual(PUSH_LED_COLORS.warm)
    expect(script.render()?.bottom[1]?.label).toBe('Sea · M')
    push.tap('solo')
    expect(strip()?.solo).toBe(true)
    push.tap('mute')
    expect(strip()?.mute).toBe(false)
  })

  it('shows a sound no list holds any more by one of its strokes, as the mixer row does', async () => {
    const made = await rig()
    const { push, host, engine, script } = made
    // A file of a folder that is not open: the piece has its strokes, and no list has the sound.
    const gone = { id: 4242, name: 'Away', url: '' }
    host.ensureSound(RAIN.id, RAIN.name, RAIN.url)
    host.ensureSound(gone.id, gone.name, gone.url)
    const lost = stroke(gone, 4)
    host.arrangement.commit([stroke(RAIN), lost], 'Paint stroke')
    await engine.whenRendered()
    push.tap('mix')
    expect(script.render()?.bottom.slice(0, 2).map((button) => button?.label)).toEqual(['Rain', 'Away'])
    // What each button says it does is what its press does: only a sound a list holds becomes the brush.
    const says = (button: string) => script.describe().find((entry) => entry.button === button)?.does
    expect([says('lower1'), says('lower2')]).toEqual([
      'Picks Rain: it becomes the brush, and the sound Mute and Solo act on',
      'Picks Away: one of its strokes is selected, and it is the sound Mute and Solo act on. No list holds it, so the brush stays as it is',
    ])
    push.tap('lower1')
    expect(host.page.brush?.id).toBe(RAIN.id)
    push.tap('lower2')
    // Not the brush, which is still the sound picked before: its stroke is selected, so Mute and Solo act on it.
    expect(host.page.brush?.id).toBe(RAIN.id)
    expect(host.page.selectedId).toBe(lost.id)
  })

  it('says so when nothing is painted', async () => {
    const { push, script } = await rig()
    push.tap('mix')
    expect(script.render()?.note).toBe('Nothing is painted yet')
  })
})

describe('the chords', () => {
  it('put the chord grid on the top four rows with a second press of Note, and keep notes below', async () => {
    const { push, host, script } = await rig()
    push.tap('note')
    expect(script.settings).toMatchObject({ pads: 'chords', page: 'chords' })
    script.render()
    // I, iii, vi, IV: the first place plays the home chord, in the middle of the ring.
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.chordOn)
    expect(push.pad(7, 3).rgb).toEqual(PUSH_LED_COLORS.chordUsed)
    expect(push.pad(7, 6).rgb).toEqual(PUSH_LED_COLORS.chord)
    // The ring is IV vi I iii V vii ii: the fifth pad of the first row is V.
    push.tapPad(7, 4)
    expect(host.arrangement.snapshot.chords.degrees).toEqual([4, 2, 5, 3])
    script.render()
    expect(push.pad(7, 4).rgb).toEqual(PUSH_LED_COLORS.chordOn)
    push.tapPad(4, 0)
    expect(host.arrangement.snapshot.chords.degrees).toEqual([4, 2, 5, 3].map((d, i) => (i === 3 ? 3 : d)))
    // Notes on the bottom four rows only.
    push.tapPad(0, 0)
    expect(host.log.slice(-2)).toEqual(['note on 36', 'note off 36'])
    push.tapPad(3, 0)
    expect(host.log.at(-1)).toMatch(/^note off/)
    const count = host.log.length
    push.tapPad(5, 5)
    expect(host.log).toHaveLength(count)
    // Back to notes everywhere.
    push.tap('note')
    expect(script.settings).toMatchObject({ pads: 'notes', page: 'device' })
  })

  it('plays, holds and edits the loop from the display', async () => {
    const { push, host, script } = await rig()
    push.tap('note')
    const screen = script.render()
    expect(screen?.title).toBe('Chords · C major')
    expect(screen?.top.slice(0, 5).map((button) => button?.label)).toEqual([
      'Play',
      'Hold',
      'Drift',
      'New',
      'Another',
    ])
    expect(screen?.bottom.slice(0, 4).map((button) => button?.label)).toEqual(['C', 'Em', 'Am', 'F'])
    expect(screen?.cells.slice(0, 6).map((cell) => cell?.label)).toEqual([
      'Feel',
      'Rhythm',
      'Length',
      'Octave',
      'Colour',
      'Chord 1',
    ])
    push.tap('upper1')
    expect(host.page.chordsPlaying).toBe(true)
    script.render()
    expect(push.button('upper1').rgb).toEqual(PUSH_LED_COLORS.play)
    expect(push.button('lower1').rgb).toEqual(PUSH_LED_COLORS.chordOn)
    push.tap('upper3')
    expect(host.page.chordDrift).toBe(true)
    // The rhythm one named value on.
    expect(screen?.cells[1]?.value).toBe('Sustain')
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(script.render()?.cells[1]?.value).toBe('Halves')
    expect(host.arrangement.snapshot.chords.rhythm).toBe(1)
    // The third place, then its chord round the ring.
    push.tap('lower3')
    expect(host.page.chordTarget).toBe(2)
    push.tap('lower6')
    expect(host.arrangement.snapshot.chords.degrees[2]).toBe(0)
    push.tap('upper2')
    expect(host.page.chordHold).toBe(2)
    push.tap('stopClip')
    expect(host.page.chordsPlaying).toBe(false)
  })

  it('steps the rhythm on twice in one touch of its encoder', async () => {
    const { push, host, script } = await rig()
    push.tap('note')
    push.touch('track2', true)
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.chords.rhythm).toBe(1)
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    push.touch('track2', false)
    expect(host.arrangement.snapshot.chords.rhythm).toBe(2)
    expect(script.render()?.cells[1]?.value).toBe('Quarters')
  })
})

describe('the scale page', () => {
  it('chooses the root in fifths on the buttons and the scale on the first encoder', async () => {
    const { push, host, script } = await rig()
    push.tap('scale')
    const screen = script.render()
    expect(screen?.top.map((button) => button?.label ?? null)).toEqual([
      'In key',
      'C',
      'G',
      'D',
      'A',
      'E',
      'B',
      null,
    ])
    expect(screen?.bottom.map((button) => button?.label ?? null)).toEqual([
      'Lock keys',
      'F',
      'B♭',
      'E♭',
      'A♭',
      'C♯',
      'F♯',
      null,
    ])
    expect(screen?.top[1]?.on).toBe(true)
    push.tap('upper3')
    expect(host.arrangement.snapshot.key).toEqual({ root: 7, scale: 'major' })
    push.tap('lower3')
    expect(host.arrangement.snapshot.key.root).toBe(10)
    push.turn('track1', PUSH_STEPS_PER_CHOICE * 2)
    expect(host.arrangement.snapshot.key.scale).toBe('dorian')
    expect(script.render()?.title).toBe('Scale · B♭ Dorian')
    push.tap('lower1')
    expect(host.page.scaleOn).toBe(true)
    push.tap('upper1')
    expect(script.settings.layout).toBe('chromatic')
    expect(script.render()?.top[0]).toMatchObject({ label: 'Chromatic', on: false })
    // The key is one undo step each, like the scale bar's.
    host.arrangement.undo()
    expect(host.arrangement.snapshot.key.scale).not.toBe('dorian')
    // Scale again goes back to the page before it.
    push.tap('scale')
    expect(script.settings.page).toBe('device')
  })

  it('goes on from value to value under a finger: a Push says the touch before every turn', async () => {
    const { push, host, script } = await rig()
    push.tap('scale')
    push.touch('track1', true)
    push.turn('track1', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.key.scale).toBe('minor')
    // The second sixteen clicks of the same touch are one more, not the same one again.
    push.turn('track1', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.key.scale).toBe('dorian')
    push.touch('track1', false)
    // The pads' octave is the device's own setting, and goes on the same way.
    push.touch('track8', true)
    push.turn('track8', PUSH_STEPS_PER_CHOICE)
    push.turn('track8', PUSH_STEPS_PER_CHOICE)
    push.touch('track8', false)
    expect(script.settings.octave).toBe(4)
  })
})

describe('the touch strip and the pedal', () => {
  it('sets the reverb\'s mix, and shows it as a bar', async () => {
    const { push, host, script } = await rig()
    push.touch('strip', true)
    push.slide(1)
    expect(host.page.controls['reverb.mix']).toBe(1)
    script.render()
    expect(push.stripLeds().every((led) => led > 0)).toBe(true)
    push.slide(0)
    expect(host.page.controls['reverb.mix']).toBe(0)
    script.render()
    expect(push.stripLeds().filter((led) => led > 0)).toHaveLength(1)
  })

  it('holds notes while the pedal is down', async () => {
    const { device, push, host } = await rig()
    device.receive([0xb0, 64, 127])
    expect(host.noteRouter.sustain).toBe(true)
    push.tapPad(0, 0)
    push.tapPad(0, 2)
    // The pads came up, and their notes go on under the pedal.
    expect(host.log).toEqual(['note on 36', 'note on 40'])
    device.receive([0xb0, 64, 0])
    expect(host.noteRouter.sustain).toBe(false)
    expect(host.log).toEqual(['note on 36', 'note on 40', 'note off 36', 'note off 40'])
  })

  it('is the control a pedal was given in MIDI Map, in place of the sustain: Freeze under a foot', async () => {
    const { device, push, host } = await rig()
    host.surface.map({ source: { kind: 'cc', channel: 1, controller: 64 }, target: { kind: 'action', id: 'freeze.hold' } })
    device.receive([0xb0, 64, 127])
    expect(host.page.freeze.held).toBe(true)
    expect(host.noteRouter.sustain).toBe(false)
    push.tapPad(0, 0)
    expect(host.log).toEqual(['action freeze.hold', 'note on 36', 'note off 36'])
    device.receive([0xb0, 64, 0])
    expect(host.page.freeze.held).toBe(false)
    // Taken off, it is the sustain again.
    host.surface.clear()
    device.receive([0xb0, 64, 127])
    expect(host.noteRouter.sustain).toBe(true)
    expect(host.page.freeze.held).toBe(false)
  })

  it('is given to the control that waits for a controller, and lets go of what it sustained', async () => {
    const { device, push, host } = await rig()
    device.receive([0xb0, 64, 127])
    push.tapPad(0, 0)
    expect(host.noteRouter.sustain).toBe(true)
    // The pedal comes up with a control picked in MIDI Map: that move is the mapping.
    host.surface.beginLearn({ kind: 'action', id: 'freeze.hold' }, { inferMode: true })
    device.receive([0xb0, 64, 0])
    expect(host.surface.table).toMatchObject([{ source: { kind: 'cc', channel: 1, controller: 64 } }])
    expect(host.noteRouter.sustain).toBe(false)
    expect(host.log).toEqual(['note on 36', 'note off 36'])
  })

  it('gives the second pedal to a control the same way, which is then not Record', async () => {
    const { device, host } = await rig()
    host.page.input = { ...host.page.input, enabled: true }
    host.surface.map({ source: { kind: 'cc', channel: 1, controller: 69 }, target: { kind: 'action', id: 'freeze.hold' } })
    device.receive([0xb0, 69, 127])
    await Promise.resolve()
    expect(host.page.freeze.held).toBe(true)
    expect(host.page.recording.state).toBe('idle')
    device.receive([0xb0, 69, 0])
    expect(host.page.freeze.held).toBe(false)
  })

  it('lets go of the pedal when the Push goes', async () => {
    const { device, push, host, script } = await rig()
    device.receive([0xb0, 64, 127])
    push.tapPad(0, 0)
    script.dispose()
    expect(host.noteRouter.sustain).toBe(false)
    expect(host.log).toEqual(['note on 36', 'note off 36'])
  })
})

describe('on a Push 2', () => {
  it('does the same with the buttons that model has', async () => {
    const { push, host, script } = await rig({ model: 2 })
    script.render()
    push.tapPad(0, 0)
    push.tap('play')
    expect(host.log).toEqual(['note on 36', 'note off 36'])
    expect(host.page.transport).toBe('playing')
    // Browse is a Push 2 button, and it has a job there.
    script.render()
    expect(push.button('browse').color).not.toBe(0)
    push.tap('browse')
    expect(script.settings.page).toBe('browse')
  })
})
