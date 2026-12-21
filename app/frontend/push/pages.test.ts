// The display's pages past Device, Mix, Chords and Scale: the selected
// stroke, the piece, the browser, the input and the device's own lights, the
// saved sessions and the export. Each is driven on the stand-in Push and read
// back from the page and from what the display would show.

import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { standIn } from '@/agent/testing-engine'
import { CHAINS, PRESETS } from '@/audio/factory'
import { CHAIN_PACKS, PACKS, loadPackChains, loadPacks, packChains, packPresets } from '@/audio/factory-packs'
import { keepsTime } from '@/audio/factory-sounds'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { groupByKind, sampleGroupOf } from '@/pages/live/sample-browser'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { PUSH_LED_COLORS } from './colors'
import { channelDevices, deviceTitle, effectChoices } from './devices'
import { lengthText, placeText, tempoText } from './pages'
import { PUSH_STEPS_PER_CHOICE, PUSH_STEPS_PER_ROW, PUSH_TAP_MS } from './script'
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

const labels = (buttons: ({ label: string } | null)[] | undefined) => buttons?.map((button) => button?.label ?? null)
const names = (made: PushRig) => made.script.render()?.cells.map((cell) => cell?.label ?? null)
const values = (made: PushRig) => made.script.render()?.cells.map((cell) => cell?.value ?? null)
const said = (made: PushRig) => made.script.render()?.message
/** Lets what a press started and did not wait for come back. */
const settle = async () => {
  for (let i = 0; i < 4; i += 1) await Promise.resolve()
}

describe('places and lengths as the display writes them', () => {
  it('counts bars and beats from one', () => {
    expect(placeText(0)).toBe('1.1')
    expect(placeText(0.5)).toBe('1.2')
    expect(placeText(8)).toBe('5.1')
    expect(lengthText(8)).toBe('4 bars')
    expect(lengthText(2)).toBe('1 bar')
    expect(lengthText(1.5)).toBe('3 beats')
    expect(lengthText(0.5)).toBe('1 beat')
    expect(tempoText(96)).toBe('96 bpm')
  })
})

describe('the stroke page', () => {
  it('comes with Clip and says what to do while no stroke is selected', async () => {
    const made = await rig()
    const { push, script } = made
    push.tap('clip')
    expect(script.settings.page).toBe('stroke')
    expect(script.render()).toMatchObject({ title: 'Stroke', note: 'Nothing is painted yet' })
    paint(made, stroke(RAIN, 0, 8))
    expect(script.render()?.note).toBe('No stroke is selected: Select takes the one under the playhead')
    script.render()
    expect(push.button('clip').color).toBe(127)
    // The two that walk the strokes work from here too.
    push.tap('upper8')
    expect(script.render()?.title).toBe('Stroke · Rain · 1.1 to 5.1')
  })

  it('writes a take\'s length as it is, not as the nearest beat', async () => {
    const made = await rig()
    const { push, host } = made
    // 6.15 seconds is 12.3 beats: a bar it is not.
    const take = stroke(RAIN, 0, 6.15)
    paint(made, take)
    host.select(take.id)
    push.tap('clip')
    expect(values(made)?.[1]).toBe('12.3 beats')
    // The encoder still steps in whole beats from there.
    push.touch('track2', true)
    push.turn('track2', 4)
    push.touch('track2', false)
    expect(values(made)?.[1]).toBe('13 beats')
  })

  it('clears a drawn level curve from the Stroke page and leaves the stroke whole', async () => {
    const made = await rig()
    const { push, host } = made
    const drawn = { ...stroke(RAIN, 0, 8), automation: [[0, 0.5] as const, [1, 1] as const] }
    paint(made, drawn)
    host.select(drawn.id)
    push.tap('clip')
    expect(made.script.render()?.top[3]).toMatchObject({ label: 'Clear auto' })
    push.tap('upper4')
    // An empty curve, as everything that reads a stroke counts on; not a stroke without one.
    expect(host.arrangement.strokes[0].automation).toEqual([])
    expect(made.script.render()?.top[3]?.label ?? '').toBe('')
    push.press('shift')
    push.tap('automate')
    push.release('shift')
    expect(said(made)).toBe('No level curve on a selected stroke')
  })

  it('puts the stroke on the eight encoders: where, how long, how far back, how loud, how it comes and goes', async () => {
    const made = await rig()
    const { push, host } = made
    const first = stroke(RAIN, 0, 8)
    paint(made, first)
    host.select(first.id)
    push.tap('clip')
    expect(names(made)).toEqual(['Start', 'Length', 'Row', 'Height', 'Level', 'Fade in', 'Fade out', 'Sounds'])
    expect(values(made)).toEqual(['1.1', '4 bars', 'Front', '2 rows', '+0.0 dB', '0.0 s', '0.0 s', 'Every pass'])
    const now = () => host.arrangement.strokes[0]
    // A beat a click of four: the grid is the one on screen.
    push.turn('track1', 4)
    expect(now().startSec).toBe(0.5)
    push.turn('track2', -4)
    expect(now().durationSec).toBe(7.5)
    push.turn('track3', 8)
    expect(now().row).toBe(2)
    push.turn('track4', PUSH_STEPS_PER_CHOICE)
    expect(now().rows).toBe(3)
    push.turn('track5', -28)
    expect(now().gainDb).toBeCloseTo(-4.2, 5)
    push.turn('track6', 28)
    expect(now().fadeInSec).toBeCloseTo(0.75, 5)
    push.turn('track7', 56)
    expect(now().fadeOutSec).toBeCloseTo(1.5, 5)
    push.turn('track8', -PUSH_STEPS_PER_CHOICE)
    expect(now().chance).toBe(3 / 4)
    expect(values(made)).toEqual(['1.2', '15 beats', 'Row 3', '3 rows', '-4.2 dB', '0.8 s', '1.5 s', '3 in 4'])
  })

  it('makes one undo step of one touch, however far the encoder is turned', async () => {
    const made = await rig()
    const { push, host } = made
    const first = stroke(RAIN, 0, 8)
    paint(made, first)
    host.select(first.id)
    push.tap('clip')
    push.touch('track1', true)
    push.turn('track1', 4)
    push.turn('track1', 4)
    push.turn('track1', 4)
    push.touch('track1', false)
    expect(host.arrangement.strokes[0].startSec).toBe(1.5)
    push.tap('undo')
    expect(host.arrangement.strokes[0].startSec).toBe(0)
  })

  it('mutes, reverses and moves the stroke with the buttons above, and reaches its sound with the ones below', async () => {
    const made = await rig()
    const { push, host, script } = made
    const first = stroke(RAIN, 0, 8)
    const second = stroke(SEA, 16, 4, 6)
    paint(made, first, second)
    host.select(first.id)
    push.tap('clip')
    const screen = script.render()
    expect(labels(screen?.top)).toEqual(['Mute', 'Reverse', 'To playhead', null, null, null, '‹ Stroke', 'Stroke ›'])
    expect(labels(screen?.bottom)).toEqual(['Rain', 'Its effects', null, null, null, null, null, 'Deselect'])
    push.tap('upper1')
    expect(host.arrangement.strokes[0].muted).toBe(true)
    expect(script.render()?.top[0]).toMatchObject({ label: 'Muted', on: true })
    expect(push.button('upper1').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('upper2')
    expect(host.arrangement.strokes[0].reversed).toBe(true)
    host.seek(12.2)
    push.tap('upper3')
    expect(host.arrangement.strokes[0].startSec).toBe(12)
    push.tap('upper8')
    expect(host.page.selectedId).toBe(second.id)
    expect(script.render()?.title).toBe('Stroke · Sea · 9.1 to 11.1')
    push.tap('upper7')
    expect(host.page.selectedId).toBe(first.id)
    // Its sound as the brush, to paint more of it.
    push.tap('lower1')
    expect(host.page.brush?.id).toBe(RAIN.id)
    host.select(first.id)
    push.tap('lower8')
    expect(host.page.selectedId).toBeNull()
    host.select(first.id)
    push.tap('lower2')
    expect(host.page.deviceChannel).toBe('sound')
    expect(script.settings.page).toBe('device')
  })
})

describe('the piece page', () => {
  it('comes with Session display, and puts tempo, length and how the piece turns over on the encoders', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('sessionDisplay')
    expect(script.render()?.title).toBe('Piece · 120 bpm · 16 bars · 0 markers · 1/2')
    expect(names(made)).toEqual([
      'Tempo',
      'Length',
      'Depth',
      'Seed',
      'Comes round',
      'Strokes age',
      'Vibe',
      'Vibe amount',
    ])
    push.turn('track1', 8)
    expect(host.arrangement.bpm).toBe(122)
    push.turn('track2', -4)
    expect(host.arrangement.bars).toBe(15)
    push.turn('track3', -140)
    expect(host.arrangement.snapshot.depth).toBe(0.5)
    push.turn('track4', 4)
    expect(host.arrangement.snapshot.seed).toBe(3)
    push.turn('track6', PUSH_STEPS_PER_CHOICE)
    expect(host.arrangement.snapshot.age).not.toBe(0)
    expect(script.render()?.title).toBe('Piece · 122 bpm · 15 bars · 0 markers · 1/2')
    script.render()
    expect(push.button('sessionDisplay').color).toBe(127)
    expect(push.button('pageRight').color).toBe(16)
    push.tap('pageRight')
    expect(names(made)?.slice(0, 4)).toEqual(['Zoom', 'Brush height', 'Keep hears', null])
    push.turn('track1', PUSH_STEPS_PER_CHOICE)
    expect(host.page.zoom).toBe(2)
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(host.page.brushRows).toBe(3)
    push.turn('track3', PUSH_STEPS_PER_CHOICE)
    expect(host.page.keep.source).not.toBe('played')
    push.tap('pageLeft')
    expect(names(made)?.[0]).toBe('Tempo')
    // The button that showed it shows what was there before.
    push.tap('sessionDisplay')
    expect(script.settings.page).toBe('device')
  })

  it('has the loop, the start, the markers and the tools of the field on its buttons', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('sessionDisplay')
    const screen = script.render()
    expect(labels(screen?.top)).toEqual(['Loop', 'Follow', null, 'New seed', 'Another', 'Plain', 'Double', 'Marker'])
    expect(labels(screen?.bottom)).toEqual([
      '‹ Marker',
      'Marker ›',
      'To start',
      'Select',
      'Paint',
      'Erase',
      'Automate',
      'Sketch',
    ])
    push.tap('upper1')
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
    push.tap('upper2')
    expect(host.page.follow).toBe('off')
    // No Link in a browser tab: its button is dark and does nothing.
    expect(push.button('upper3').color).toBe(0)
    push.tap('upper3')
    push.tap('upper4')
    expect(said(made)).toMatch(/^Seed \d+: another take of the same piece$/)
    push.tap('upper5')
    expect(said(made)).toMatch(/^Another start: /)
    expect(host.arrangement.snapshot.start).not.toBeNull()
    push.tap('upper6')
    expect(host.arrangement.snapshot.start).toBeNull()
    push.tap('upper7')
    expect(host.arrangement.bars).toBe(32)
    expect(said(made)).toBe('32 bars: the piece twice over')
    host.seek(8)
    push.tap('upper8')
    host.seek(20)
    push.tap('upper8')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 20])
    expect(script.render()?.title).toBe('Piece · 120 bpm · 32 bars · 2 markers · 1/2')
    push.tap('lower1')
    expect(host.page.playheadSec).toBe(8)
    push.tap('lower2')
    expect(host.page.playheadSec).toBe(20)
    push.tap('lower3')
    expect(host.page.playheadSec).toBe(0)
    push.tap('lower8')
    expect(host.page.tool).toBe('sketch')
    push.tap('lower6')
    expect(host.page.tool).toBe('erase')
    push.tap('lower7')
    expect(host.page.tool).toBe('automate')
    script.render()
    expect(push.button('automate').rgb).toEqual(PUSH_LED_COLORS.record)
    push.tap('lower4')
    expect(host.page.tool).toBe('select')
  })

  it('joins and leaves Link from its third button where there is Link', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    host.page.link = { ...host.page.link, status: 'off' }
    push.tap('sessionDisplay')
    expect(script.render()?.top[2]).toMatchObject({ label: 'Link', on: false })
    push.tap('upper3')
    await settle()
    expect(host.page.link.status).toBe('on')
    expect(script.render()?.top[2]?.label).toMatch(/^Link · /)
    // Metronome with Shift is the same switch.
    push.press('shift')
    push.tap('metronome')
    push.release('shift')
    await settle()
    expect(host.page.link.status).toBe('off')
    expect(said(made)).toBe('Left the Link session')
  })
})

describe('the length of the piece', () => {
  it('turns the loop on and off with a tap of Fixed Length', async () => {
    const made = await rig()
    const { push, host, script } = made
    script.render()
    expect(push.button('fixedLength').color).toBe(127)
    push.tap('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
    expect(said(made)).toBe('Loop off: the piece plays once')
    script.render()
    expect(push.button('fixedLength').color).toBe(16)
    push.tap('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
    expect(said(made)).toBe('Loop on')
  })

  it('offers the lengths on the upper buttons while Fixed Length is held, and leaves the loop as it was', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.press('fixedLength')
    const screen = script.render()
    expect(screen?.title).toBe('Length · 16 bars')
    expect(labels(screen?.top)).toEqual([
      '1 bar',
      '2 bars',
      '4 bars',
      '8 bars',
      '16 bars',
      '32 bars',
      '64 bars',
      '128 bars',
    ])
    expect(screen?.top[4]?.on).toBe(true)
    push.tap('upper4')
    expect(host.arrangement.bars).toBe(8)
    expect(said(made)).toBe('The piece is 8 bars')
    push.release('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
    // Let go, the upper buttons are the page's again.
    expect(script.render()?.top[0]?.label).toBe('Sine')
  })

  it('says what a shorter piece cost, and brings it back within one touch of the Length encoder', async () => {
    const made = await rig()
    const { push, host } = made
    paint(made, stroke(RAIN, 0, 4), stroke(SEA, 20, 4, 6), stroke(SEA, 26, 4, 9))
    push.press('fixedLength')
    push.tap('upper4')
    push.release('fixedLength')
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(said(made)).toBe('The piece is 8 bars: 2 strokes past its end went. Undo brings them back')
    push.tap('undo')
    expect(host.arrangement.strokes).toHaveLength(3)
    // On the Piece page the encoder is held while it is turned: shorter and back is no loss.
    push.tap('sessionDisplay')
    expect(names(made)?.[1]).toBe('Length')
    push.touch('track2', true)
    push.turn('track2', -8 * PUSH_STEPS_PER_ROW)
    expect(host.arrangement.bars).toBe(8)
    expect(host.arrangement.strokes).toHaveLength(1)
    push.turn('track2', 8 * PUSH_STEPS_PER_ROW)
    push.touch('track2', false)
    expect(host.arrangement.bars).toBe(16)
    expect(host.arrangement.strokes).toHaveLength(3)
  })

  it('leaves the loop as it was when Fixed Length was held for a look at the lengths and let go', async () => {
    const made = await rig()
    const { push, host, script, clock } = made
    push.press('fixedLength')
    expect(script.render()?.title).toBe('Length · 16 bars')
    clock.ms += PUSH_TAP_MS
    push.release('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
    expect(said(made)).toBeUndefined()
    // A tap is still a tap.
    push.press('fixedLength')
    clock.ms += PUSH_TAP_MS - 1
    push.release('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
  })

  it('leaves the loop as it was when another button was pressed while Fixed Length was down', async () => {
    const made = await rig()
    const { push, host } = made
    push.press('fixedLength')
    push.tap('metronome')
    push.release('fixedLength')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
  })

  it('doubles the piece with Double Loop, until it is as long as it can be', async () => {
    const made = await rig()
    const { push, host, script } = made
    paint(made, stroke(RAIN, 0, 8))
    push.tap('doubleLoop')
    expect(host.arrangement.bars).toBe(32)
    expect(host.arrangement.strokes).toHaveLength(2)
    expect(said(made)).toBe('32 bars: the piece twice over')
    host.arrangement.setBars(256)
    script.render()
    expect(push.button('doubleLoop').color).toBe(0)
    push.tap('doubleLoop')
    expect(host.arrangement.bars).toBe(256)
    expect(said(made)).toBe('The piece is as long as it can be')
  })
})

describe('the tempo and the tape', () => {
  it('takes the tempo that Tap Tempo is tapped at', async () => {
    const made = await rig()
    const { push, host, clock } = made
    const steps = host.arrangement.undoSteps.length
    push.tap('tapTempo')
    expect(said(made)).toBe('Tap again, in time')
    expect(host.arrangement.bpm).toBe(120)
    clock.ms = 600
    push.tap('tapTempo')
    expect(host.arrangement.bpm).toBe(100)
    expect(said(made)).toBe('Tempo 100 bpm')
    clock.ms = 1100
    push.tap('tapTempo')
    // Three taps over 1.1 s: the average of the two gaps.
    expect(host.arrangement.bpm).toBe(109)
    // A tap long after starts counting again.
    clock.ms = 9000
    push.tap('tapTempo')
    expect(said(made)).toBe('Tap again, in time')
    expect(host.arrangement.bpm).toBe(109)
    // The taps of one tempo are one undo step, not one for each figure on the way.
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    host.arrangement.undo()
    expect(host.arrangement.bpm).toBe(120)
  })

  it('pushes and pulls the tape with the swing encoder of a Push 2, and lets it go with the hand', async () => {
    const made = await rig({ model: 2 })
    const { push, host, script } = made
    push.touch('swing', true)
    push.turn('swing', 5)
    expect(host.page.tapeSpeed).toBe(1.05)
    expect(script.render()?.status).toBe('C Major · 120 bpm · Tape × 1.05 · Stopped')
    // Six in a hundred is as far as a hand on the tape goes.
    push.turn('swing', -15)
    expect(host.page.tapeSpeed).toBe(0.94)
    push.touch('swing', false)
    expect(host.page.tapeSpeed).toBe(1)
    host.page.recording = { state: 'recording', error: null }
    push.turn('swing', 5)
    expect(host.page.tapeSpeed).toBe(1)
    expect(said(made)).toBe('The tape keeps its speed while a take is recorded')
  })

  it('gives the one small encoder of a Push 3 both, switched by its press', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.turn('tempo', 3)
    expect(host.arrangement.bpm).toBe(123)
    push.tap('smallEncoderPress')
    expect(said(made)).toBe('The small encoder pushes and pulls the tape')
    script.render()
    expect(push.button('smallEncoderPress').color).toBe(127)
    push.turn('tempo', -4)
    expect(host.arrangement.bpm).toBe(123)
    expect(host.page.tapeSpeed).toBe(0.96)
    // Going back to the tempo lets the tape go.
    push.tap('smallEncoderPress')
    expect(host.page.tapeSpeed).toBe(1)
    push.tap('smallEncoderPress')
    push.turn('tempo', 3)
    expect(host.page.tapeSpeed).toBe(1.03)
    // Play starts at the tape's own speed.
    push.tap('play')
    expect(host.page.tapeSpeed).toBe(1)
    expect(host.page.transport).toBe('playing')
  })

  it('turns the level of the live input with the volume encoder after its press', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    const master = host.page.controls['master.gain']
    push.tap('volumeMode')
    expect(said(made)).toBe('The volume encoder turns the live input')
    script.render()
    expect(push.button('volumeMode').color).toBe(127)
    push.turn('master', -28)
    expect(host.page.controls['master.gain']).toBe(master)
    expect(host.page.controls['input.level']).toBeLessThan(1)
    push.tap('volumeMode')
    push.turn('master', -28)
    expect(host.page.controls['master.gain']).toBeLessThan(master)
  })

  it('says what the volume encoder and the touch strip came to: neither is on a page of the display', async () => {
    const made = await rig({ model: 3 })
    const { push, host } = made
    push.turn('master', -28)
    expect(said(made)).toMatch(/^Master -\d+\.\d dB$/)
    // The line is read when the display is drawn, so it never lags the page by a turn.
    host.setControl('master.gain', 1)
    expect(said(made)).toBe('Master +0.0 dB')
    push.tap('volumeMode')
    push.turn('master', -28)
    expect(said(made)).toMatch(/^Live input -\d+\.\d dB$/)
    push.touch('strip', true)
    push.slide(1)
    expect(said(made)).toBe('Reverb 100 %')
  })

  it('blinks Tap Tempo on the beat with Metronome on, the first of the bar the brightest, and nothing while stopped', async () => {
    const made = await rig()
    const { push, host, script, stored } = made
    script.render()
    expect(push.button('metronome').color).toBe(16)
    expect(push.button('tapTempo').color).toBe(16)
    push.tap('metronome')
    expect(script.settings.beat).toBe(true)
    expect(stored.at(-1)).toMatchObject({ beat: true })
    expect(said(made)).toBe('Beat light on: Tap Tempo blinks on the beat')
    script.render()
    expect(push.button('metronome').color).toBe(127)
    // Stopped, it is only a button that does something.
    expect(push.button('tapTempo').color).toBe(16)
    host.setTransport('playing')
    host.page.playheadSec = 0.02
    script.render()
    expect(push.button('tapTempo').color).toBe(127)
    host.page.playheadSec = 0.3
    script.render()
    expect(push.button('tapTempo').color).toBe(0)
    host.page.playheadSec = 0.52
    script.render()
    const second = push.button('tapTempo').color
    expect(second).toBeGreaterThan(0)
    expect(second).toBeLessThan(127)
    push.tap('metronome')
    expect(said(made)).toBe('Beat light off')
    // In a browser tab there is no Link to join.
    push.press('shift')
    push.tap('metronome')
    push.release('shift')
    expect(said(made)).toBe('Link runs in the desktop app')
    expect(script.settings.beat).toBe(false)
  })
})

describe('what changes how the pads play', () => {
  it('says which octave the pads are on, since in key every octave looks the same', async () => {
    const made = await rig()
    const { push, script } = made
    const from = script.settings.octave
    script.render()
    const before = JSON.stringify(push.padColors())
    push.tap('octaveUp')
    expect(script.settings.octave).toBe(from + 1)
    script.render()
    // Nothing on the pads tells one octave from the next.
    expect(JSON.stringify(push.padColors())).toBe(before)
    expect(said(made)).toBe(`Pads from C${from + 1}`)
    push.tap('octaveDown')
    expect(said(made)).toBe(`Pads from C${from}`)
    for (let i = 0; i < 12; i += 1) push.tap('octaveUp')
    expect(said(made)).toBe('The pads are as high as they go')
    for (let i = 0; i < 12; i += 1) push.tap('octaveDown')
    expect(said(made)).toBe('The pads are as low as they go')
  })

  it('says what Accent and Repeat turned on and off', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.tap('accent')
    expect(script.settings.accent).toBe(true)
    expect(said(made)).toBe('Accent on: every pad plays at full level')
    push.tap('accent')
    expect(said(made)).toBe('Accent off: a pad plays as hard as it is hit')
    push.tap('repeat')
    expect(host.state().latch).toBe(true)
    expect(said(made)).toBe('Latch on: a note goes on sounding until it is played again')
    push.tap('repeat')
    expect(said(made)).toBe('Latch off')
  })
})

describe('a press that can do nothing says why', () => {
  it('Stop Clip with nothing to stop, and Octave on a stroke already at the front or the back', async () => {
    const made = await rig()
    const { push, host } = made
    push.tap('stopClip')
    expect(said(made)).toBe('No chords, held notes or listening to stop. Play stops the piece')
    const front = stroke(RAIN, 0, 4, 0)
    paint(made, front)
    host.select(front.id)
    push.tap('session')
    push.tap('octaveUp')
    expect(host.arrangement.strokes[0].row).toBe(0)
    expect(said(made)).toBe('Rain is at the front of the room')
    for (let i = 0; i < 30; i += 1) push.tap('octaveDown')
    expect(host.arrangement.strokes[0].row).toBe(22)
    expect(said(made)).toBe('Rain is at the back of the room')
  })

  it('Undo names a step the page named, and not one the mixer named by its track', async () => {
    const made = await rig()
    const { push, host } = made
    paint(made, stroke(RAIN, 0, 4))
    push.tap('mix')
    push.tap('lower1')
    host.page.activeSound = { sampleId: RAIN.id, name: RAIN.name, colour: 1 }
    push.tap('mute')
    const label = host.arrangement.undoLabel
    // The mixer's own name for the step: a track id, nothing to read.
    expect(label).toMatch(/brush-\d+/)
    push.tap('undo')
    expect(said(made)).toBe('Undone')
    push.tap('undo')
    expect(said(made)).toBe('Undo: Paint stroke')
  })
})

describe('recording and keeping', () => {
  it('keeps what was just played with Capture, which lights while there is something to keep', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    script.render()
    expect(push.button('capture').color).toBe(16)
    push.tap('capture')
    await settle()
    expect(said(made)).toBe('Nothing was played in the last 32 seconds.')
    host.page.keep = { ...host.page.keep, heldSec: 5 }
    script.render()
    expect(push.button('capture').color).toBe(127)
    push.tap('capture')
    await settle()
    expect(host.log).toEqual(['keep', 'keep'])
    expect(said(made)).toMatch(/^Kept Keys /)
    expect(host.state().sounds.some((sound) => sound.source === 'take')).toBe(true)
  })

  it('keeps with Shift and Record where there is no Capture button', async () => {
    const made = await rig({ model: 2 })
    const { push, host } = made
    host.page.keep = { ...host.page.keep, heldSec: 5 }
    push.press('shift')
    push.tap('record')
    push.release('shift')
    await settle()
    expect(host.log).toEqual(['keep'])
    expect(host.page.recording.state).toBe('idle')
  })

  it('says why Record did nothing, on the display', async () => {
    const made = await rig()
    const { push, host } = made
    push.tap('record')
    await settle()
    expect(host.page.recording.state).toBe('idle')
    expect(said(made)).toBe('The live input could not be opened. The Mic tab says why.')
  })

  it('says why even where the page only shows a refusal once it has drawn again', async () => {
    const made = await rig()
    const { push, host } = made
    // The page in a browser: the refusal is in its state, and reads back after the next render.
    let refusal: string | null = null
    host.startRecording = async () => {
      refusal = 'The microphone is not allowed on this page.'
    }
    host.settle = async () => {
      if (refusal) host.page.recording = { state: 'idle', error: refusal }
      refusal = null
    }
    push.tap('device')
    push.tap('record')
    await settle()
    expect(said(made)).toBe('The microphone is not allowed on this page.')
  })

  it('says why on the page itself, which makes its host anew at every render', async () => {
    const made = await rig()
    const { push, host, script } = made
    // As `pages/live/index.tsx` hands it out: a host's `state()` is the render it was made in, and
    // `settle` is over when the next render has made another.
    let shown = host
    const render = () => {
      const state = host.state()
      shown = { ...host, state: () => state, settle: async () => render() }
    }
    render()
    Object.assign(script, { host: { page: () => shown, chords: () => null } })
    push.tap('record')
    await settle()
    expect(host.page.recording.state).toBe('idle')
    expect(said(made)).toBe('The live input could not be opened. The Mic tab says why.')
  })

  it('records under a foot with the second pedal', async () => {
    const made = await rig()
    const { device, host } = made
    host.page.input = { ...host.page.input, enabled: true }
    device.receive([0xb0, 69, 127])
    await settle()
    expect(host.page.recording.state).toBe('recording')
    // Letting the pedal up is not a second press.
    device.receive([0xb0, 69, 0])
    await settle()
    expect(host.page.recording.state).toBe('recording')
    device.receive([0xb0, 69, 127])
    await settle()
    expect(host.page.recording.state).toBe('idle')
    expect(host.log).toEqual(['record', 'stop recording'])
  })
})

describe('the browser', () => {
  it('lists the sounds to paint with: a row picked is the brush, picked again it is laid across the piece', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('mix')
    push.tap('add')
    expect(script.settings.page).toBe('browse')
    const screen = script.render()
    expect(screen?.title).toMatch(/^Sounds · Factory · –\/\d+$/)
    expect(labels(screen?.top)).toEqual([
      'Sounds',
      'Presets',
      'Chains',
      'Instrum.',
      'Effects',
      'Its presets',
      'Hear',
      'Lay across',
    ])
    expect(screen?.cells[0]).toMatchObject({ row: true, bar: null })
    const first = host.state().sounds.find((sound) => sound.source === 'factory')!
    expect(screen?.cells[0]?.value).toBe(first.name)
    script.render()
    expect(push.button('add').color).toBe(127)
    push.tap('lower1')
    expect(host.page.brush?.id).toBe(first.id)
    const picked = script.render()
    expect(picked?.title).toMatch(/^Sounds · Factory · 1\/\d+$/)
    expect(picked?.cells[0]?.picked).toBe(true)
    expect(picked?.bottom[0]).toMatchObject({ label: 'Lay across', on: true })
    push.tap('lower1')
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(host.arrangement.strokes[0]).toMatchObject({ sampleId: first.id, startSec: 0 })
    expect(said(made)).toBe(`${first.name} laid across the piece`)
    // Add again goes back to where one was.
    push.tap('add')
    expect(script.settings.page).toBe('mix')
  })

  it('lays a sound that keeps time by the length it is listed with, and every other by the length of its audio', async () => {
    const made = await rig({ model: 3 })
    const { push, host } = made
    const factory = host.state().sounds.filter((sound) => sound.source === 'factory')
    // Found by what it is: the bank's sounds that keep time are still being written.
    const timed = factory.find((sound) => keepsTime(sound.id))!
    const plain = factory.find((sound) => !keepsTime(sound.id))!
    // The tempo has just moved: the list has the pulse at its new length, and the audio in the engine is the tempo before's.
    const listed = timed.durationSec! * 1.5
    const state = host.state
    host.state = () => {
      const now = state()
      return {
        ...now,
        sounds: now.sounds.map((sound) => (sound.id === timed.id ? { ...sound, durationSec: listed } : sound)),
        sampleInfo: new Map([
          [timed.id, { peaks: null, durationSec: timed.durationSec!, analysis: null }],
          [plain.id, { peaks: null, durationSec: 9.5, analysis: null }],
        ]),
      }
    }
    push.tap('mix')
    push.tap('add')
    host.pickBrush(timed)
    push.tap('jogPress')
    expect(said(made)).toBe(`${timed.name} laid across the piece`)
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(host.arrangement.strokes[0]).toMatchObject({ sampleId: timed.id, sourceDurationSec: listed })
    // A sound with no beat to it is as long as its audio, whatever the list says.
    expect(plain.durationSec).not.toBe(9.5)
    host.pickBrush(plain)
    push.tap('jogPress')
    expect(host.arrangement.strokes).toHaveLength(2)
    expect(host.arrangement.strokes[1]).toMatchObject({ sampleId: plain.id, sourceDurationSec: 9.5 })
  })

  it('lists the factory sounds by kind, as the browser on screen does, and steps a kind on with Shift and Page right', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('mix')
    push.tap('add')
    const factory = host.state().sounds.filter((sound) => sound.source === 'factory')
    // The basses, the drums and the glitches are each a group ahead of their kind, there and here.
    const groupOf = (sound: (typeof factory)[number]) => sampleGroupOf(sound, sound.kind ?? undefined)
    const onScreen = groupByKind(factory, groupOf).flatMap((group) => group.rows)
    expect(new Set(factory.map(groupOf))).toEqual(new Set([...new Set(factory.map((sound) => sound.kind)), 'bass', 'drums', 'glitch']))
    // The library names some kinds twice over, apart: the screen gathers them, and so does the list here.
    expect(onScreen.map((sound) => sound.id)).not.toEqual(factory.map((sound) => sound.id))
    const listed: (string | null)[] = []
    for (let bank = 0; bank * 8 < factory.length; bank += 1) {
      listed.push(...(script.render()?.cells.map((cell) => cell?.value ?? null) ?? []))
      push.tap('pageRight')
    }
    expect(listed.filter((name) => name !== null)).toEqual(onScreen.map((sound) => sound.name))
    // From the first sound, Shift and Page right picks the first of the next kind.
    for (let bank = 0; bank * 8 < factory.length; bank += 1) push.tap('pageLeft')
    push.tap('lower1')
    expect(host.page.brush?.id).toBe(onScreen[0].id)
    push.press('shift')
    push.tap('pageRight')
    push.release('shift')
    const next = onScreen.find((sound) => groupOf(sound) !== groupOf(onScreen[0]))!
    expect(host.page.brush?.id).toBe(next.id)
  })

  it('hears a sound before it is used, and each one the list is walked to while it plays', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    // By group, as the list comes: the kinds, and the basses, the drums and the glitches apart.
    const factory = groupByKind(
      host.state().sounds.filter((sound) => sound.source === 'factory'),
      (sound) => sampleGroupOf(sound, sound.kind ?? undefined),
    ).flatMap((group) => group.rows)
    push.tap('mix')
    push.tap('add')
    push.tap('upper7')
    expect(said(made)).toBe('Pick a sound first: the buttons under the display')
    push.tap('right')
    expect(host.page.brush?.id).toBe(factory[0].id)
    push.tap('upper7')
    expect(host.page.playingSampleId).toBe(factory[0].id)
    expect(script.render()?.top[6]).toMatchObject({ label: 'Stop', on: true })
    push.tap('right')
    expect(host.page.playingSampleId).toBe(factory[1].id)
    push.tap('down')
    expect(host.page.brush?.id).toBe(factory[9].id)
    // The page of eight shown is the one the cursor is on.
    expect(script.render()?.cells[1]).toMatchObject({ value: factory[9].name, picked: true })
    push.tap('pageRight')
    expect(host.page.brush?.id).toBe(factory[17].id)
    push.tap('up')
    push.tap('left')
    expect(host.page.brush?.id).toBe(factory[8].id)
    script.render()
    expect(push.button('stopClip').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('stopClip')
    expect(host.page.playingSampleId).toBeNull()
    // The wheel walks a row a click, an encoder a row every four, and the wheel's press is Return.
    push.turn('jog', -2)
    expect(host.page.brush?.id).toBe(factory[6].id)
    push.turn('track3', PUSH_STEPS_PER_ROW)
    expect(host.page.brush?.id).toBe(factory[7].id)
    push.tap('jogPress')
    expect(host.arrangement.strokes[0]?.sampleId).toBe(factory[7].id)
  })

  it('goes round the tabs of the sounds, and says what an empty one waits for', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('mix')
    push.tap('add')
    push.tap('upper1')
    expect(host.page.browser.tab).toBe('made')
    expect(script.render()).toMatchObject({ title: 'Sounds · Made', note: 'No made sounds here yet' })
    push.tap('upper1')
    expect(host.page.browser.tab).toBe('library')
    expect(script.render()?.cells.slice(0, 3).map((cell) => cell?.value ?? null)).toEqual(['Rain', 'Sea', null])
    push.tap('jogRight')
    push.tap('jogRight')
    expect(host.page.browser.tab).toBe('takes')
    expect(script.render()?.note).toBe(
      'Nothing recorded yet: Record takes the live input, Capture keeps what was played',
    )
    push.tap('jogLeft')
    expect(host.page.browser.tab).toBe('local')
    // A page with no rows has nothing under the display to press.
    script.render()
    expect(push.button('lower1').color).toBe(0)
    push.tap('dpadCentre')
    expect(host.arrangement.strokes).toEqual([])
  })

  it('loads a preset on the keys as the person, after hearing it', async () => {
    const made = await rig({ model: 3 })
    const { push, host, engine, context, script } = made
    // The preset's effects, as devices that need no module to be fetched.
    for (const effect of PRESETS[1].effects) standIn(engine, context, effect.deviceId)
    push.tap('mix')
    push.press('shift')
    push.tap('add')
    push.release('shift')
    const screen = script.render()
    expect(screen?.title).toMatch(/^Presets for the keys · 1\/\d+$/)
    expect(screen?.cells[0]).toMatchObject({ label: 'Sine', value: PRESETS[0].name, picked: true })
    push.tap('upper7')
    expect(host.page.previewingId).toBe(PRESETS[0].id)
    push.tap('right')
    expect(host.page.previewingId).toBe(PRESETS[1].id)
    push.tap('upper7')
    expect(host.page.previewingId).toBeNull()
    push.tap('upper8')
    expect(said(made)).toBe(`${PRESETS[1].name} loaded on the keys`)
    // The instrument, the preset's effects, and the channel's own page.
    await vi.waitFor(() => expect(channelDevices(host, 'instrument')).toHaveLength(PRESETS[1].effects.length + 2))
    // With Shift the Page buttons go a group at a time: to the first preset of the next category.
    push.press('shift')
    push.tap('pageRight')
    push.release('shift')
    const next = PRESETS.findIndex((preset) => preset.category !== PRESETS[1].category)
    expect(script.render()?.title).toMatch(new RegExp(`^Presets for the keys · ${next + 1}/`))
    expect(script.render()?.cells.find((cell) => cell?.picked)?.value).toBe(PRESETS[next].name)
    push.press('shift')
    push.tap('pageLeft')
    push.release('shift')
    expect(script.render()?.title).toMatch(/^Presets for the keys · 1\//)
  })

  it('puts a chain on the channel in view, and an instrument on the keys', async () => {
    const made = await rig({ model: 3 })
    const { push, host, engine, context, script } = made
    for (const effect of CHAINS[0].effects) standIn(engine, context, effect.deviceId)
    const instrument = instrumentChoices(engine.engine.devices.list())[1]
    standIn(engine, context, instrument.id)
    push.tap('add')
    // From the device page Add lists the effects; the kinds are along the top.
    push.tap('upper3')
    const chains = script.render()
    expect(chains?.title).toMatch(/^Chains for Keys · 1\/\d+$/)
    expect(chains?.cells[0]?.value).toBe(CHAINS[0].name)
    push.tap('lower1')
    expect(said(made)).toBe(`${CHAINS[0].name} put on Keys, in place of its effects`)
    await vi.waitFor(() => expect(channelDevices(host, 'instrument')).toHaveLength(CHAINS[0].effects.length + 2))
    push.tap('upper4')
    const instruments = script.render()
    expect(instruments?.title).toMatch(/^Instruments for the keys · 1\/\d+$/)
    expect(instruments?.cells[0]).toMatchObject({ label: 'On the keys', value: 'Sine', picked: true })
    // Nothing to hear before it is loaded: that button is dark.
    script.render()
    expect(push.button('upper7').color).toBe(0)
    push.tap('right')
    expect(script.render()?.cells[1]).toMatchObject({ value: instrument.name, picked: true })
    push.tap('upper8')
    expect(said(made)).toBe(`${instrument.name} on the keys`)
    await vi.waitFor(() => expect(engine.instrumentId).toBe(instrument.id))
  })

  describe('with the packs\u2019 chains', () => {
    // The packs' chains are a script of their own, fetched once the page is up: here before the list is walked.
    beforeAll(async () => {
      await loadPackChains()
    })

    it('lists a pack\u2019s chains after the factory ones, a pack a group, and loads one like any other', async () => {
      const made = await rig({ model: 3 })
      const { push, host, engine, context, script } = made
      // The first pack that has chains: which packs have them, and how many, is the library's to change.
      const pack = CHAIN_PACKS[0]
      const first = CHAINS.length
      const chain = packChains()[0]
      expect(chain.pack).toBe(pack.id)
      for (const effect of chain.effects) standIn(engine, context, effect.deviceId)
      push.tap('add')
      push.tap('upper3')
      expect(script.render()?.title).toBe(`Chains for Keys \u00b7 1/${CHAINS.length + packChains().length}`)
      // With Shift the Page buttons go a group at a time: through the kinds of the factory chains, then to the pack.
      const kinds = CHAINS.filter((entry, at) => at === 0 || entry.category !== CHAINS[at - 1].category).length
      push.press('shift')
      for (let step = 0; step < kinds; step += 1) push.tap('pageRight')
      expect(script.render()?.title).toMatch(new RegExp(`^Chains for Keys \u00b7 ${first + 1}/`))
      expect(script.render()?.cells.find((cell) => cell?.picked)).toMatchObject({ label: chain.category, value: chain.name })
      // The pack is one group, whatever kinds its chains are of: the next step is past all of it.
      push.tap('pageRight')
      const after = Math.min(first + pack.chains, CHAINS.length + packChains().length - 1)
      expect(script.render()?.title).toMatch(new RegExp(`^Chains for Keys \u00b7 ${after + 1}/`))
      push.tap('pageLeft')
      push.release('shift')
      expect(script.render()?.title).toMatch(new RegExp(`^Chains for Keys \u00b7 ${first + 1}/`))
      // The button under a picked row does what the list is for.
      const column = script.render()!.cells.findIndex((cell) => cell?.picked)
      push.tap(`lower${column + 1}` as Parameters<typeof push.tap>[0])
      expect(said(made)).toBe(`${chain.name} put on Keys, in place of its effects`)
      await vi.waitFor(() => expect(channelDevices(host, 'instrument')).toHaveLength(chain.effects.length + 2))
    })

    it('keeps the cursor on the pack\u2019s chain it was on when a chain is made or deleted: the made ones are listed before the packs\u2019', async () => {
      const made = await rig({ model: 3 })
      const { push, host, script } = made
      const picked = () => script.render()?.cells.find((cell) => cell?.picked)?.value
      const [chain, next] = packChains()
      push.tap('add')
      push.tap('upper3')
      const kinds = CHAINS.filter((entry, at) => at === 0 || entry.category !== CHAINS[at - 1].category).length
      push.press('shift')
      for (let step = 0; step < kinds; step += 1) push.tap('pageRight')
      push.release('shift')
      push.tap('right')
      expect(picked()).toBe(next.name)
      // A chain kept meanwhile, by the person or by an agent: it is listed among the made ones, above every pack.
      const own = { id: 'made-own-wash', name: 'Own wash', category: 'space', description: '', effects: CHAINS[0].effects }
      host.made.savePatch(own)
      expect(picked()).toBe(next.name)
      expect(script.render()?.title).toBe(`Chains for Keys \u00b7 ${CHAINS.length + 3}/${CHAINS.length + 1 + packChains().length}`)
      // A step back from there is the pack's first chain, and one more the chain that was made.
      push.tap('left')
      expect(picked()).toBe(chain.name)
      push.tap('left')
      expect(picked()).toBe(own.name)
      // Deleted under the cursor: the cursor is on the row that took its place.
      host.made.removePatch(own.id)
      expect(picked()).toBe(chain.name)
    })

    it('and on the pack\u2019s preset it was on when a preset is made', async () => {
      await loadPacks()
      const made = await rig({ model: 3 })
      const { push, host, script } = made
      const picked = () => script.render()?.cells.find((cell) => cell?.picked)?.value
      const [, next] = packPresets()
      push.tap('mix')
      push.press('shift')
      push.tap('add')
      const kinds = PRESETS.filter((entry, at) => at === 0 || entry.category !== PRESETS[at - 1].category).length
      for (let step = 0; step < kinds; step += 1) push.tap('pageRight')
      push.release('shift')
      push.tap('right')
      expect(picked()).toBe(next.name)
      host.made.savePatch({ id: 'made-own-pad', name: 'Own pad', category: 'pad', description: '', instrument: PRESETS[0].instrument, effects: [] })
      expect(picked()).toBe(next.name)
    })

    it('goes through an instrument\u2019s own pack a direction at a time, each said over its presets', async () => {
      await loadPacks()
      const made = await rig({ model: 3 })
      const { push, script } = made
      const cell = () => script.render()?.cells.find((each) => each?.picked)
      const pack = PACKS.find((each) => each.directions)!
      const own = packPresets().filter((preset) => preset.pack === pack.id)
      push.tap('mix')
      push.press('shift')
      push.tap('add')
      // The kinds of the factory presets, then the packs that are one group each.
      const kinds = PRESETS.filter((entry, at) => at === 0 || entry.category !== PRESETS[at - 1].category).length
      for (let step = 0; step < kinds + PACKS.indexOf(pack); step += 1) push.tap('pageRight')
      expect(cell()).toMatchObject({ label: pack.directions![0].name, value: own[0].name })
      push.tap('pageRight')
      expect(cell()).toMatchObject({ label: pack.directions![1].name, value: own[pack.directions![0].count].name })
      push.release('shift')
    })
  })

  it('names an effect as its plate does: no maker or unit on the display', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    const live = host.engine()
    if (!live) throw new Error('no engine')
    const effects = effectChoices(host, 'instrument')
    const names = effects.map((effect) => effect.name)
    expect(names).toEqual(expect.arrayContaining(['Plate Reverb', 'Hall Reverb', 'FET Limiter']))
    expect(names.filter((name) => /dattorro|zita|1176/i.test(name))).toEqual([])
    // The ids are the audio library's own and stay; the name is the registry's, where the plate takes it,
    // in the list and over the display once the effect is in a chain.
    for (const [id, name] of [
      ['plate-reverb', 'Plate Reverb'],
      ['hall-reverb', 'Hall Reverb'],
      ['fet-limiter', 'FET Limiter'],
    ]) {
      expect(effects.find((effect) => effect.id === id)?.name).toBe(name)
      expect(live.engine.devices.get(id)?.name).toBe(name)
      expect(deviceTitle(live, id)).toBe(name)
    }
    const plate = effects.findIndex((effect) => effect.id === 'plate-reverb')
    push.tap('add')
    push.turn('track1', plate * PUSH_STEPS_PER_ROW)
    expect(script.render()?.title).toBe(`Effects for Keys · ${plate + 1}/${effects.length}`)
    expect(script.render()?.cells.map((cell) => cell?.value)).toContain('Plate Reverb')
    push.tap('upper8')
    expect(said(made)).toBe('Plate Reverb added to Keys')
  })

  it('adds an effect to the channel in view, which Delete and its button take out again', async () => {
    const made = await rig({ model: 3 })
    const { push, host, engine, script } = made
    const effects = effectChoices(host, 'instrument')
    push.tap('add')
    expect(script.render()?.title).toBe(`Effects for Keys · 1/${effects.length}`)
    script.render()
    expect(push.button('add').color).toBe(127)
    push.tap('upper8')
    expect(said(made)).toBe(`${effects[0].name} added to Keys`)
    await engine.whenRendered()
    push.tap('device')
    expect(labels(script.render()?.top)?.slice(0, 3)).toEqual(['Sine', effects[0].name, 'Out'])
    push.press('delete')
    push.tap('upper2')
    push.release('delete')
    expect(said(made)).toBe(`${effects[0].name} taken off Keys. Undo puts it back.`)
    await engine.whenRendered()
    expect(labels(script.render()?.top)?.slice(0, 2)).toEqual(['Sine', 'Out'])
    push.tap('undo')
    await engine.whenRendered()
    expect(labels(script.render()?.top)?.slice(0, 3)).toEqual(['Sine', effects[0].name, 'Out'])
    // The instrument is not an effect: Delete and its button only shows it.
    push.press('delete')
    push.tap('upper1')
    push.release('delete')
    expect(labels(script.render()?.top)?.slice(0, 3)).toEqual(['Sine', effects[0].name, 'Out'])
  })

  it('swaps the sound of the device in view with Swap, and steps its presets from the device page', async () => {
    const made = await rig({ model: 3 })
    const { push, engine, script } = made
    push.tap('add')
    push.tap('upper8')
    await engine.whenRendered()
    push.tap('device')
    push.tap('upper2')
    const title = script.render()?.title ?? ''
    expect(title).toMatch(/^Keys · .+ · .+$/)
    const first = title.split(' · ')[2]
    expect(labels(script.render()?.bottom)?.slice(5)).toEqual(['‹ Preset', 'Preset ›', 'On'])
    push.tap('lower7')
    await engine.whenRendered()
    const second = (script.render()?.title ?? '').split(' · ')[2]
    expect(second).not.toBe(first)
    expect(said(made)).toMatch(new RegExp(`: ${second}$`))
    push.tap('lower6')
    await engine.whenRendered()
    expect((script.render()?.title ?? '').split(' · ')[2]).toBe(first)
    push.tap('hotSwap')
    const list = script.render()
    expect(list?.title).toMatch(/^Presets of .+ · 1\/\d+$/)
    expect(list?.cells[0]).toMatchObject({ value: first, picked: true })
    script.render()
    expect(push.button('hotSwap').color).toBe(127)
    // Its presets are only its knobs: the row the cursor comes to is loaded.
    push.tap('right')
    await engine.whenRendered()
    expect(script.render()?.cells[1]).toMatchObject({ value: second, picked: true })
    push.tap('hotSwap')
    expect(script.settings.page).toBe('device')
    expect((script.render()?.title ?? '').split(' · ')[2]).toBe(second)
    // The last button turns it off without taking it out.
    push.tap('lower8')
    await engine.whenRendered()
    expect(script.render()?.bottom[7]).toMatchObject({ label: 'Off', on: false })
  })

  it('opens from the three buttons a Push 2 has for it', async () => {
    const made = await rig({ model: 2 })
    const { push, script } = made
    push.tap('addTrack')
    expect(script.render()?.title).toMatch(/^Sounds · Factory/)
    script.render()
    expect(push.button('addTrack').color).toBe(127)
    push.tap('addDevice')
    expect(script.render()?.title).toMatch(/^Effects for Keys/)
    script.render()
    expect(push.button('addDevice').color).toBe(127)
    expect(push.button('addTrack').color).toBe(16)
    push.tap('browse')
    expect(script.settings.page).toBe('device')
    push.tap('browse')
    // It comes back on the list it showed last.
    expect(script.render()?.title).toMatch(/^Effects for Keys/)
  })
})

describe('a page button pressed while its page shows', () => {
  it('goes round the channels with Device, the mixer\'s modes with Mix, and the strokes with Clip', async () => {
    const made = await rig()
    const { push, host, script } = made
    const first = stroke(RAIN, 0, 8)
    const second = stroke(SEA, 16, 4, 6)
    paint(made, first, second)
    push.tap('device')
    expect(host.page.deviceChannel).toBe('sound')
    push.tap('device')
    push.tap('device')
    expect(host.page.deviceChannel).toBe('master')
    push.tap('device')
    expect(host.page.deviceChannel).toBe('instrument')
    push.tap('mix')
    expect(script.render()?.title).toBe('Mix · Levels')
    push.tap('mix')
    expect(script.render()?.title).toBe('Mix · Pans')
    push.tap('mix')
    expect(script.render()?.title).toBe('Mix · Channels')
    expect(names(made)).toEqual(['Keys', 'Keys pan', 'Mic', 'Mic pan', 'Strokes', 'Strokes pan', 'Reverb', 'Master'])
    push.tap('mix')
    expect(script.render()?.title).toBe('Mix · Levels')
    // From the mixer, Device is the page first, and only then the next channel.
    push.tap('device')
    expect(host.page.deviceChannel).toBe('instrument')
    push.tap('clip')
    push.tap('clip')
    expect(host.page.selectedId).toBe(first.id)
    push.tap('clip')
    expect(host.page.selectedId).toBe(second.id)
  })

  it('says so when Select or Clip has only the one stroke to go to', async () => {
    const made = await rig()
    const { push, host } = made
    const only = stroke(RAIN, 0, 8)
    paint(made, only)
    host.select(only.id)
    push.tap('select')
    expect(said(made)).toBe('Rain is the only stroke under the playhead')
    push.tap('clip')
    push.tap('clip')
    expect(said(made)).toBe('Rain is the only stroke')
    expect(host.page.selectedId).toBe(only.id)
  })

  it('says where a list ends when the Page buttons run out of rows', async () => {
    const made = await rig({ model: 2 })
    const { push, script } = made
    push.tap('addTrack')
    push.tap('upper1')
    expect(script.render()?.note).toBe('No made sounds here yet')
    push.tap('pageRight')
    expect(said(made)).toBe('Nothing is listed here')
    push.tap('upper1')
    push.tap('lower1')
    push.tap('pageLeft')
    expect(said(made)).toBe('The top of the list')
    push.tap('pageRight')
    push.tap('pageRight')
    expect(said(made)).toBe('The end of the list')
  })
})

describe('the setup page', () => {
  it('has the live input on its encoders and buttons', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.tap('setup')
    const screen = script.render()
    expect(screen?.title).toBe('Setup · The input is off: Record opens it')
    expect(names(made)).toEqual([
      'Input',
      'Channels',
      'Input level',
      'Hear myself',
      'Earlier layers',
      'Keep hears',
      'Pad lights',
      'Display',
    ])
    expect(labels(screen?.top)).toEqual(['Input', 'Rec with FX', 'Measure', null, 'Beat light', 'Keys play', 'Info view', null])
    expect(labels(screen?.bottom)?.slice(0, 3)).toEqual(['Sessions', 'Export', 'Piece'])
    push.tap('upper1')
    expect(host.log).toEqual(['input on'])
    host.page.input = { ...host.page.input, enabled: true, deviceLabel: 'Interface 1' }
    expect(script.render()?.title).toBe('Setup · Interface 1 is open · takes 50 ms earlier')
    script.render()
    expect(push.button('upper1').rgb).toEqual(PUSH_LED_COLORS.record)
    push.tap('upper1')
    expect(host.log).toEqual(['input on', 'input off'])
    push.tap('upper2')
    expect(host.page.input.recordWet).toBe(false)
    expect(script.render()?.top[1]?.label).toBe('Rec dry')
    push.tap('upper3')
    expect(host.log.at(-1)).toBe('measure')
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(host.page.input.mode).toBe('mono')
    push.turn('track3', -28)
    expect(host.page.controls['input.level']).toBeLessThan(1)
    push.turn('track5', PUSH_STEPS_PER_CHOICE)
    expect(host.page.input.layerFadeDb).toBe(1.5)
    push.tap('upper6')
    expect(host.page.computerKeys).toBe(false)
    push.tap('upper7')
    expect(host.page.infoView).toBe(false)
    push.tap('upper5')
    expect(script.settings.beat).toBe(true)
  })

  it('dims the pads and the display of the device, and remembers it', async () => {
    const made = await rig()
    const { push, script, stored } = made
    push.tap('setup')
    expect(values(made)?.slice(6)).toEqual(['As it is', 'As it is'])
    script.render()
    const full = { led: push.ledBrightness, display: push.displayBrightness }
    push.turn('track7', -140)
    push.turn('track8', -70)
    expect(script.settings).toMatchObject({ ledBrightness: 0.5, displayBrightness: 0.75 })
    expect(stored.at(-1)).toMatchObject({ ledBrightness: 0.5, displayBrightness: 0.75 })
    script.render()
    // In the device's own units, 0 to 127 and 0 to 255: a share of 0 to 1 handed over as it is put the lights out.
    expect(full).toEqual({ led: 127, display: 255 })
    expect(push.ledBrightness).toBe(64)
    expect(push.displayBrightness).toBe(191)
    expect(values(made)?.slice(6)).toEqual(['50 %', '75 %'])
    // Never to nothing: a dark device cannot be turned up again by looking at it.
    push.turn('track7', -1000)
    expect(script.settings.ledBrightness).toBe(0.05)
    script.render()
    expect(push.ledBrightness).toBe(6)
    push.turn('track7', 1000)
    script.render()
    expect(push.ledBrightness).toBe(127)
  })

  it('goes on dimming under a finger, turn after turn', async () => {
    const { push, script } = await rig()
    push.tap('setup')
    push.touch('track7', true)
    push.turn('track7', -28)
    expect(script.settings.ledBrightness).toBe(0.9)
    // The second turn of the same touch starts from where the first came to, not from where the finger came down.
    push.turn('track7', -28)
    push.touch('track7', false)
    expect(script.settings.ledBrightness).toBe(0.8)
  })

  it('leads on to the sessions, the export and the piece, and back with the button that showed it', async () => {
    const made = await rig()
    const { push, script } = made
    push.tap('mix')
    push.tap('setup')
    push.tap('lower2')
    expect(script.settings.page).toBe('export')
    push.tap('setup')
    push.tap('lower3')
    expect(script.settings.page).toBe('piece')
    push.tap('setup')
    push.tap('lower1')
    expect(script.settings.page).toBe('sets')
    push.tap('setup')
    expect(script.settings.page).toBe('setup')
    push.tap('setup')
    expect(script.settings.page).toBe('mix')
  })
})

describe('saving and the sessions page', () => {
  it('says where the piece is kept when Save has no file or account to write to', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    script.render()
    expect(push.button('save').color).toBe(16)
    paint(made, stroke(RAIN, 0, 8))
    script.render()
    expect(push.button('save').color).toBe(127)
    push.tap('save')
    expect(host.log).toEqual(['save'])
    expect(said(made)).toBe('Kept in this browser. File, Save on screen puts it in a file')
  })

  it('saves over the saved session where there is one', async () => {
    const made = await rig({ model: 3, account: 'kieran@example.com' })
    const { push, host } = made
    paint(made, stroke(RAIN, 0, 8))
    push.tap('save')
    expect(said(made)).toBe('Kept in this browser. Name it on screen (File, Save) to keep it in the account')
    await host.saveSession('Evening')
    paint(made, stroke(SEA, 8, 4))
    expect(host.state().session.unsaved).toBe(true)
    push.tap('save')
    await settle()
    expect(said(made)).toBe('Saved as Evening')
    expect(host.state().session.unsaved).toBe(false)
  })

  it('asks twice before a new piece replaces one that is not saved', async () => {
    const made = await rig()
    const { push, host, clock } = made
    paint(made, stroke(RAIN, 0, 8))
    push.tap('new')
    expect(said(made)).toBe('Not saved yet: press again for a new piece')
    expect(host.arrangement.strokes).toHaveLength(1)
    // A second press long after is a first press again.
    clock.ms += 5000
    push.tap('new')
    expect(host.arrangement.strokes).toHaveLength(1)
    clock.ms += 1000
    push.tap('new')
    expect(host.arrangement.strokes).toEqual([])
    expect(said(made)).toBe('A new piece')
    // Nothing to lose now: one press.
    push.tap('new')
    expect(said(made)).toBe('A new piece')
    push.press('shift')
    push.tap('new')
    push.release('shift')
    expect(said(made)).toMatch(/^Another start: /)
  })

  it('lists the saved sessions and opens one, asking twice when this one is not saved', async () => {
    const made = await rig({ model: 3, account: 'kieran@example.com' })
    const { push, host, script } = made
    paint(made, stroke(RAIN, 0, 8))
    await host.saveSession('Morning')
    host.newSession()
    paint(made, stroke(SEA, 0, 4), stroke(SEA, 8, 4))
    await host.saveSession('Evening')
    push.tap('sets')
    const screen = script.render()
    expect(screen?.title).toBe('Sessions · Evening')
    expect(labels(screen?.top)).toEqual(['Save', 'New', 'Refresh', null, null, null, null, 'Open'])
    expect(screen?.cells.slice(0, 3)).toEqual([
      expect.objectContaining({ label: 'On the field', value: 'Evening', picked: true }),
      expect.objectContaining({ label: 'Account', value: 'Morning' }),
      null,
    ])
    push.tap('lower2')
    expect(script.render()?.cells[1]?.picked).toBe(true)
    push.tap('lower2')
    await settle()
    expect(host.state().session.current?.name).toBe('Morning')
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(said(made)).toBe('Morning is open')
    // Edited, the next one is asked for twice.
    paint(made, stroke(SEA, 16, 4))
    expect(script.render()?.title).toBe('Sessions · Morning · edited')
    push.tap('left')
    push.tap('upper8')
    expect(said(made)).toBe('Not saved yet: press again to open Evening')
    expect(host.state().session.current?.name).toBe('Morning')
    push.tap('upper8')
    await settle()
    expect(host.state().session.current?.name).toBe('Evening')
    expect(host.arrangement.strokes).toHaveLength(2)
  })

  it('asks again when the list changed between the two presses, and opens no other session than was asked about', async () => {
    const made = await rig({ model: 3, account: 'kieran@example.com' })
    const { push, host, script } = made
    for (const name of ['Morning', 'Noon', 'Evening']) {
      host.newSession()
      paint(made, stroke(RAIN, 0, 8))
      await host.saveSession(name)
    }
    paint(made, stroke(SEA, 8, 4))
    push.tap('sets')
    expect(script.render()?.cells.slice(0, 3).map((cell) => cell?.value)).toEqual(['Evening', 'Noon', 'Morning'])
    push.tap('lower2')
    push.tap('upper8')
    expect(said(made)).toBe('Not saved yet: press again to open Noon')
    // Noon is deleted in another browser and the list read again: the cursor's row is Morning now.
    const noon = host.state().session.saved.find((saved) => saved.name === 'Noon')!
    await host.deleteSession(noon.id)
    expect(script.render()?.cells.slice(0, 2).map((cell) => cell?.value)).toEqual(['Evening', 'Morning'])
    push.tap('upper8')
    await settle()
    expect(said(made)).toBe('Not saved yet: press again to open Morning')
    expect(host.state().session.current?.name).toBe('Evening')
    expect(host.arrangement.strokes).toHaveLength(2)
    push.tap('upper8')
    await settle()
    expect(host.state().session.current?.name).toBe('Morning')
  })

  it('says how to get at the sessions when nobody is signed in', async () => {
    const made = await rig({ model: 3 })
    const { push, script } = made
    push.tap('sets')
    expect(script.render()).toMatchObject({
      title: 'Sessions · Not saved yet',
      note: 'Sign in on screen to list the saved sessions',
    })
    script.render()
    expect(push.button('sets').color).toBe(127)
    expect(push.button('upper8').color).toBe(0)
  })
})

describe('the export page', () => {
  it('sets how much of the piece and in what shape, and renders it', async () => {
    const made = await rig()
    const { push, host, script, clock } = made
    push.tap('convert')
    expect(script.render()?.title).toBe('Export · 32 s')
    expect(names(made)).toEqual(['Passes', 'Shape', 'Format', null, 'Fade in', null, null, null])
    push.tap('upper1')
    expect(said(made)).toBe('Nothing is painted yet: there is nothing to export')
    expect(host.log).toEqual([])
    paint(made, stroke(RAIN, 0, 8))
    push.turn('track1', 8)
    expect(host.page.exportPasses).toBe(2)
    expect(script.render()?.title).toBe('Export · 64 s')
    // A loop has no way in or out: its fades leave the display.
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(host.page.exportShape).toBe('loop')
    expect(names(made)).toEqual(['Passes', 'Shape', 'Format', null, null, null, null, null])
    push.turn('track2', PUSH_STEPS_PER_CHOICE)
    expect(host.page.exportShape).toBe('fade-out')
    expect(names(made)?.slice(3, 6)).toEqual(['Fade out', 'Fade in', null])
    push.turn('track5', PUSH_STEPS_PER_CHOICE)
    expect(host.page.exportFadeIn).toBe('whole')
    expect(names(made)?.[5]).toBe('Comes in over')
    push.turn('track3', PUSH_STEPS_PER_CHOICE)
    expect(host.page.exportFormat).toBe('mp3')
    push.turn('track4', 20)
    expect(host.page.exportFadeSec).toBe(25)
    script.render()
    expect(push.button('upper1').rgb).toEqual(PUSH_LED_COLORS.play)
    push.tap('upper1')
    await settle()
    expect(said(made)).toBe('Rendering the piece: the file comes to this computer')
    expect(host.log).toEqual(['export mp3 fade 25 s in 30 s 2 passes'])
    host.page.exporting = true
    clock.ms += 5000
    // Long after the line that announced it has gone, the title still says a render is under way.
    expect(script.render()).toMatchObject({ title: 'Export · 64 s · rendering' })
    expect(script.render()?.message).toBeUndefined()
    expect(push.button('upper1').rgb).toEqual(PUSH_LED_COLORS.record)
    push.tap('upper1')
    expect(said(made)).toBe('The export is still rendering')
    expect(host.log).toHaveLength(1)
  })
})

describe('Help', () => {
  it('says what a button does in place of doing it, until Learn is pressed again', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('learn')
    expect(said(made)).toBe('Help: press a button and this line says what it does. Learn leaves Help')
    script.render()
    expect(push.button('learn').color).toBe(127)
    push.tap('play')
    expect(host.page.transport).toBe('stopped')
    expect(said(made)).toBe('Play: Plays and stops. With Shift, pauses and goes on from where it is')
    push.tap('delete')
    expect(said(made)).toMatch(/^Delete: Deletes the selected stroke or marker/)
    push.tap('upper1')
    expect(said(made)).toBe('Upper 1: Puts the encoders on Sine')
    push.tapPad(0, 0)
    expect(host.log).toEqual([])
    expect(said(made)).toMatch(/^A pad plays its note/)
    push.press('shift')
    expect(said(made)).toBe('Shift: held with another button, it gives that button its second job')
    push.release('shift')
    push.tap('learn')
    expect(said(made)).toBe('Help off')
    push.tap('play')
    expect(host.page.transport).toBe('playing')
  })

  it('is Shift and Setup where there is no Learn button', async () => {
    const made = await rig({ model: 2 })
    const { push, host, script } = made
    push.press('shift')
    push.tap('setup')
    push.release('shift')
    expect(script.settings.page).toBe('device')
    // It names the way out this device has.
    expect(said(made)).toBe('Help: press a button and this line says what it does. Shift and Setup leaves Help')
    push.tap('record')
    expect(host.log).toEqual([])
    expect(said(made)).toMatch(/^Record: Records the live input/)
    push.press('shift')
    push.tap('setup')
    push.release('shift')
    expect(said(made)).toBe('Help off')
  })
})

describe('the buttons that reach the page on screen', () => {
  it('turn MIDI Map and Key Map on and off with User', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.tap('user')
    expect(host.page.map.mode).toBe('midi')
    expect(said(made)).toBe('MIDI Map: pick a control on screen')
    script.render()
    expect(push.button('user').color).toBe(127)
    push.tap('user')
    expect(host.page.map.mode).toBeNull()
    push.press('shift')
    push.tap('user')
    push.release('shift')
    expect(host.page.map.mode).toBe('key')
  })

  it('lock the scale with Lock, and take the Automate tool with Automate', async () => {
    const made = await rig({ model: 3 })
    const { push, host, script } = made
    push.tap('lock')
    expect(host.page.scaleOn).toBe(true)
    script.render()
    expect(push.button('lock').color).toBe(127)
    push.tap('automate')
    expect(host.page.tool).toBe('automate')
    push.tap('automate')
    expect(host.page.tool).toBe('select')
    const drawn = { ...stroke(RAIN, 0, 8), automation: [[0, 0.5] as const, [1, 1] as const] }
    paint(made, drawn)
    host.select(drawn.id)
    push.press('shift')
    push.tap('automate')
    push.release('shift')
    expect(host.arrangement.strokes[0].automation).toEqual([])
    expect(said(made)).toBe('Level curve cleared')
  })

  it('stop a preset being listened to with Stop Clip', async () => {
    const made = await rig()
    const { push, host, script } = made
    script.render()
    expect(push.button('stopClip').color).toBe(0)
    host.previewPreset(PRESETS[0])
    script.render()
    expect(push.button('stopClip').rgb).toEqual(PUSH_LED_COLORS.warm)
    push.tap('stopClip')
    expect(host.page.previewingId).toBeNull()
  })
})
