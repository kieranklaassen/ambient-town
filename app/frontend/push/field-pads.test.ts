// The field on the pads and the markers on the scene buttons, against the
// stand-in Push: what a hand on the pads does to the piece, and what the pads
// show of it.

import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_SIGNATURE, defaultGrid, setFieldGrid, setFieldTime } from '@/audio/tempo'
import { isClipLooping } from '@/pages/live/timeline-clips'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { PUSH_LED_COLORS } from './colors'
import { PUSH_TAP_MS } from './script'
import { createPushRig, type PushRig } from './testing'

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }

const rigs: PushRig[] = []

/** A Push whose pads are the field already, as after a press of Session. */
async function rig(options: Parameters<typeof createPushRig>[0] = {}): Promise<PushRig> {
  const made = await createPushRig({ library: [RAIN, SEA], ...options })
  rigs.push(made)
  made.push.tap('session')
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
  // The grid is the page's and how the field is read is the piece's: neither is left for the next test.
  setFieldGrid(defaultGrid())
  setFieldTime('time', DEFAULT_SIGNATURE)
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

/** What the script wrote on the display last. */
const said = ({ script }: PushRig) => script.render()?.message

describe('the field on the pads', () => {
  it('comes with Session, and shows each stroke where it lies: the piece across, the front of the room at the top', async () => {
    const made = await rig()
    const { push, script } = made
    expect(script.settings.pads).toBe('field')
    // The first two bars at the front, and four seconds half way back in the fifth column.
    paint(made, stroke(RAIN, 0, 8), stroke(SEA, 16, 4, 12))
    script.render()
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(7, 1).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(7, 2).color).toBe(0)
    expect(push.pad(6, 0).color).toBe(0)
    expect(push.pad(3, 4).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.pad(3, 5).color).toBe(0)
    expect(push.button('session').color).toBe(127)
    // Note is one press away, and says so with a dim light.
    expect(push.button('note').color).toBe(16)
    push.tap('note')
    expect(script.settings.pads).toBe('notes')
  })

  it('shows a muted stroke dim, and what sounds under the playhead white', async () => {
    const made = await rig()
    const { push, host, script } = made
    const loud = stroke(RAIN, 0, 8)
    paint(made, loud, { ...stroke(SEA, 16, 4, 12), muted: true })
    script.render()
    expect(push.pad(3, 4).rgb).toEqual(PUSH_LED_COLORS.brush1Dim)
    host.setTransport('playing')
    host.page.playheadSec = 5
    script.render()
    expect(push.pad(7, 1).rgb).toEqual(PUSH_LED_COLORS.sounding)
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
  })

  it('selects the stroke under a pad, which then breathes, and goes on to the next one under it', async () => {
    const made = await rig()
    const { push, host, script } = made
    const wide = stroke(RAIN, 0, 8)
    const short = stroke(SEA, 1, 2, 1)
    paint(made, wide, short)
    push.tapPad(7, 0)
    expect(host.page.selectedId).toBe(wide.id)
    script.render()
    const led = push.pad(7, 0)
    expect(led.rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(led.animation).not.toBe(0)
    // The other pad of the same stroke breathes with it.
    expect(push.pad(7, 1).animation).not.toBe(0)
    push.tapPad(7, 0)
    expect(host.page.selectedId).toBe(short.id)
    push.tapPad(7, 0)
    expect(host.page.selectedId).toBe(wide.id)
  })

  it('names the stroke a press picked, since one pad can have several under it', async () => {
    const made = await rig()
    const { push, host } = made
    paint(made, stroke(RAIN, 0, 8), stroke(SEA, 1, 2, 1))
    push.tapPad(7, 0)
    expect(said(made)).toBe('Rain · 1.1 to 5.1')
    push.tapPad(7, 0)
    expect(said(made)).toBe('Sea · 1.3 to 2.3')
    // The arrows and Select name what they come to as well.
    push.tap('up')
    expect(said(made)).toBe('Rain · 1.1 to 5.1')
    push.tap('down')
    expect(said(made)).toBe('Sea · 1.3 to 2.3')
    host.seek(0.1)
    push.tap('select')
    expect(said(made)).toBe('Rain · 1.1 to 5.1')
  })

  it('sends the playhead to a pad with Shift', async () => {
    const made = await rig()
    const { push, host } = made
    paint(made, stroke(RAIN, 0, 8))
    push.press('shift')
    push.tapPad(2, 3)
    push.release('shift')
    expect(host.page.playheadSec).toBe(12)
    expect(host.page.selectedId).toBeNull()
  })

  it('deletes the stroke under a pad while Delete is held, and nothing more when Delete is let go', async () => {
    const made = await rig()
    const { push, host } = made
    const keep = stroke(RAIN, 0, 8)
    const go = stroke(SEA, 16, 4, 12)
    paint(made, keep, go)
    host.select(keep.id)
    push.press('delete')
    push.tapPad(3, 4)
    // An empty pad with Delete held paints nothing.
    push.tapPad(0, 7)
    push.release('delete')
    expect(host.arrangement.strokes.map((entry) => entry.id)).toEqual([keep.id])
    expect(host.page.selectedId).toBe(keep.id)
    // Tapped by itself, Delete takes the selected one.
    push.tap('delete')
    expect(host.arrangement.strokes).toEqual([])
    push.tap('delete')
    expect(said(made)).toBe('Nothing is selected to delete')
  })

  it('deletes nothing when Delete was held a while and let go without a pad: the hand changed its mind', async () => {
    const made = await rig()
    const { push, host, clock } = made
    const keep = stroke(RAIN, 0, 8)
    paint(made, keep)
    host.select(keep.id)
    push.press('delete')
    clock.ms += PUSH_TAP_MS
    push.release('delete')
    expect(host.arrangement.strokes.map((entry) => entry.id)).toEqual([keep.id])
    push.press('duplicate')
    clock.ms += PUSH_TAP_MS
    push.release('duplicate')
    expect(host.arrangement.strokes).toHaveLength(1)
  })

  it('deletes nothing when something else was pressed while Delete was down, however short the hold', async () => {
    const made = await rig()
    const { push, host } = made
    const keep = stroke(RAIN, 0, 8)
    paint(made, keep)
    host.select(keep.id)
    // Another button: the hold was not a tap of Delete.
    push.press('delete')
    push.tap('play')
    push.release('delete')
    expect(host.arrangement.strokes.map((entry) => entry.id)).toEqual([keep.id])
    push.tap('play')
    // A turn of an encoder.
    push.press('delete')
    push.turn('tempo', 1)
    push.release('delete')
    expect(host.arrangement.strokes.map((entry) => entry.id)).toEqual([keep.id])
    // A pad played as a note.
    push.tap('note')
    push.press('duplicate')
    push.tapPad(0, 0)
    push.release('duplicate')
    expect(host.arrangement.strokes).toHaveLength(1)
    // And by itself it is still a tap.
    push.tap('delete')
    expect(host.arrangement.strokes).toEqual([])
  })

  it('duplicates the stroke under a pad while Duplicate is held', async () => {
    const made = await rig()
    const { push, host } = made
    const first = stroke(RAIN, 0, 4)
    paint(made, first)
    push.press('duplicate')
    push.tapPad(7, 0)
    push.release('duplicate')
    expect(host.arrangement.strokes).toHaveLength(2)
    const copy = host.arrangement.strokes[1]
    expect(copy).toMatchObject({ sampleId: RAIN.id, startSec: 4, durationSec: 4 })
    expect(host.page.selectedId).toBe(copy.id)
  })

  it('paints the brush on an empty pad: a column long, in the rows the pad stands for', async () => {
    const made = await rig()
    const { push, host, script } = made
    push.tapPad(4, 2)
    expect(host.arrangement.strokes).toEqual([])
    expect(said(made)).toBe('No brush yet: Add lists the sounds to paint with')
    const rain = host.state().sounds.find((sound) => sound.id === RAIN.id)!
    host.pickBrush(rain)
    push.tapPad(4, 2)
    expect(host.arrangement.strokes).toHaveLength(1)
    const painted = host.arrangement.strokes[0]
    expect(painted).toMatchObject({ sampleId: RAIN.id, startSec: 8, durationSec: 4, row: 9, rows: 2, fixedLength: true })
    expect(host.page.selectedId).toBe(painted.id)
    script.render()
    expect(push.pad(4, 2).rgb).toEqual(PUSH_LED_COLORS.brush1)
    // One press, one undo, and the display says what was taken back.
    push.tap('undo')
    expect(host.arrangement.strokes).toEqual([])
    expect(said(made)).toBe('Undo: Paint stroke')
    push.tap('undo')
    expect(said(made)).toBe('Nothing to undo')
    push.press('shift')
    push.tap('undo')
    expect(said(made)).toBe('Redo: Paint stroke')
    expect(host.arrangement.strokes).toHaveLength(1)
    push.tap('undo')
    push.release('shift')
    expect(said(made)).toBe('Nothing to redo')
  })

  it('paints under the pad that was pressed in a piece of one bar, where a pad is half a beat', async () => {
    const made = await rig()
    const { push, host, script } = made
    host.arrangement.setBars(1)
    host.pickBrush(host.state().sounds.find((sound) => sound.id === RAIN.id)!)
    // The second pad of the row: the second half of the first beat.
    push.tapPad(4, 1)
    expect(host.arrangement.strokes).toHaveLength(1)
    const painted = host.arrangement.strokes[0]
    // The beat the pad is in, since a stroke is on the beat.
    expect(painted).toMatchObject({ startSec: 0, durationSec: 0.5 })
    script.render()
    expect(push.pad(4, 1).rgb).toEqual(PUSH_LED_COLORS.brush1)
    // The pad has its stroke now: another press picks it, and paints no second one.
    push.tapPad(4, 1)
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(host.page.selectedId).toBe(painted.id)
  })

  it('sends the playhead to the pad that was pressed in a piece of one bar too', async () => {
    const made = await rig()
    const { push, host, script } = made
    host.arrangement.setBars(1)
    push.press('shift')
    push.tapPad(2, 1)
    push.release('shift')
    // The pad has no beat of its own: its start, not the beat after it.
    expect(host.page.playheadSec).toBe(0.25)
    script.render()
    expect(push.pad(2, 1).rgb).toEqual(PUSH_LED_COLORS.cursor)
    expect(push.pad(2, 2).color).toBe(0)
  })

  it('lights what waits to be kept where Keep would lay it, and keeps it with a press', async () => {
    const made = await rig()
    const { push, host, script } = made
    host.page.keep = {
      state: 'idle',
      source: 'played',
      heldSec: 3,
      sections: [{ from: 'keys', startSec: 9, durationSec: 3, notes: 4, newest: true }],
    }
    script.render()
    expect(push.pad(7, 2).rgb).toEqual(PUSH_LED_COLORS.ghost)
    expect(push.pad(7, 1).color).toBe(0)
    expect(push.pad(6, 2).color).toBe(0)
    push.tapPad(7, 2)
    expect(host.log).toEqual(['keep at 9'])
    await Promise.resolve()
    await Promise.resolve()
    expect(said(made)).toMatch(/^Kept Keys /)
    script.render()
    expect(push.pad(7, 2).color).toBe(0)
  })

  it('glows down the column the playhead is in, red while a take is recorded', async () => {
    const made = await rig()
    const { push, host, script } = made
    paint(made, stroke(RAIN, 12, 2))
    script.render()
    // At the start and stopped there is no playhead to show.
    expect(push.pad(0, 0).color).toBe(0)
    host.seek(13)
    script.render()
    expect(push.pad(0, 3).rgb).toEqual(PUSH_LED_COLORS.cursor)
    expect(push.pad(0, 2).color).toBe(0)
    // A stroke keeps its own colour under the playhead.
    expect(push.pad(7, 3).rgb).toEqual(PUSH_LED_COLORS.brush1)
    host.page.recording = { state: 'recording', error: null }
    script.render()
    expect(push.pad(0, 3).rgb).toEqual(PUSH_LED_COLORS.cursorRecord)
  })

  it('moves the selected stroke nearer and further with the Octave buttons, which light only while they can', async () => {
    const made = await rig()
    const { push, host, script } = made
    const front = stroke(RAIN, 0, 4)
    const { octave } = script.settings
    paint(made, front)
    script.render()
    expect(push.button('octaveUp').color).toBe(0)
    push.tap('octaveDown')
    expect(said(made)).toBe('Select a stroke to move it nearer or further')
    host.select(front.id)
    script.render()
    // It is at the front already: only further is offered.
    expect(push.button('octaveUp').color).toBe(0)
    expect(push.button('octaveDown').color).toBe(16)
    push.tap('octaveDown')
    push.tap('octaveDown')
    expect(host.arrangement.strokes[0].row).toBe(2)
    push.tap('octaveUp')
    expect(host.arrangement.strokes[0].row).toBe(1)
    // The pads are not notes: their octave stays where it was.
    expect(script.settings.octave).toBe(octave)
  })

  it('walks the strokes with Up and Down, picks the one under the playhead with Select, and goes to it with the centre', async () => {
    const made = await rig()
    const { push, host } = made
    const a = stroke(RAIN, 0, 4)
    const b = stroke(SEA, 8, 4, 6)
    const c = stroke(RAIN, 8, 6)
    paint(made, a, b, c)
    push.tap('down')
    expect(host.page.selectedId).toBe(a.id)
    push.tap('down')
    expect(host.page.selectedId).toBe(c.id)
    push.tap('down')
    expect(host.page.selectedId).toBe(b.id)
    push.tap('up')
    expect(host.page.selectedId).toBe(c.id)
    push.tap('dpadCentre')
    expect(host.page.playheadSec).toBe(8)
    push.press('shift')
    push.tap('select')
    push.release('shift')
    expect(host.page.selectedId).toBeNull()
    host.seek(9)
    push.tap('select')
    expect(host.page.selectedId).toBe(c.id)
    push.tap('select')
    expect(host.page.selectedId).toBe(b.id)
    host.seek(20)
    push.tap('select')
    expect(said(made)).toBe('No stroke under the playhead')
  })

  it('puts the selected stroke on the beat with Quantize, and on the bar with Shift', async () => {
    const made = await rig()
    const { push, host } = made
    const loose = stroke(RAIN, 2.7, 1.9)
    paint(made, loose)
    push.tap('quantize')
    expect(said(made)).toBe('Select a stroke to put on the beat')
    host.select(loose.id)
    push.tap('quantize')
    expect(host.arrangement.strokes[0]).toMatchObject({ startSec: 2.5, durationSec: 2 })
    expect(said(made)).toBe('On the beat')
    push.tap('quantize')
    expect(said(made)).toBe('Already on the beat')
    push.press('shift')
    push.tap('quantize')
    push.release('shift')
    expect(host.arrangement.strokes[0]).toMatchObject({ startSec: 2, durationSec: 2 })
  })

  it('puts the selected stroke on the grid with Quantize in a piece read by BPM, and on the bar with Shift', async () => {
    const made = await rig()
    const { push, host } = made
    host.arrangement.setTimeBase('bpm')
    setFieldGrid({ step: '1/8', triplet: false, snap: true })
    const loose = stroke(RAIN, 2.7, 1.9)
    paint(made, loose)
    push.tap('quantize')
    expect(said(made)).toBe('Select a stroke to put on the grid')
    host.select(loose.id)
    push.tap('quantize')
    // An eighth note is a quarter of a second at 120: the nearest lines to 2.7 s and 4.6 s.
    expect(host.arrangement.strokes[0]).toMatchObject({ startSec: 2.75, durationSec: 1.75 })
    expect(said(made)).toBe('On the grid')
    push.tap('quantize')
    expect(said(made)).toBe('Already on the grid')
    // The lines stay the step of Quantize with the grid's snap off.
    setFieldGrid({ step: '1/4', triplet: false, snap: false })
    push.tap('quantize')
    expect(host.arrangement.strokes[0]).toMatchObject({ startSec: 3, durationSec: 1.5 })
    push.press('shift')
    push.tap('quantize')
    push.release('shift')
    // Halfway between two bar lines goes on to the next, and the stroke is a bar from there.
    expect(host.arrangement.strokes[0]).toMatchObject({ startSec: 4, durationSec: 2 })
    expect(said(made)).toBe('On the bar')
  })

  it('does not stretch a take to the beat with Quantize: it would start over for the sliver past its end', async () => {
    const made = await rig()
    const { push, host } = made
    // A take 9.363 seconds long, played once, a little after the bar.
    const take = createSampleRegion({ sampleId: RAIN.id, name: 'Take 1', url: RAIN.url, startSec: 0.2, row: 0, rows: 2, sourceDurationSec: 9.363 })
    paint(made, take)
    host.select(take.id)
    push.tap('quantize')
    const moved = host.arrangement.strokes[0]
    expect(moved).toMatchObject({ startSec: 0, durationSec: 9.363 })
    expect(isClipLooping(moved)).toBe(false)
    expect(said(made)).toBe('On the beat')
    // One that already repeats its sound is a loop: its end goes to the beat as before.
    const loop = createSampleRegion({ sampleId: SEA.id, name: 'Sea', url: SEA.url, startSec: 16, durationSec: 5.3, row: 6, rows: 2, sourceDurationSec: 2 })
    paint(made, loop)
    host.select(loop.id)
    push.tap('quantize')
    expect(host.arrangement.strokes.find((entry) => entry.id === loop.id)).toMatchObject({ startSec: 16, durationSec: 5.5 })
  })

  it('gives way to Perform with a second press of Session, and comes back with a third', async () => {
    const { push, script } = await rig()
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'perform', page: 'perform' })
    push.tap('session')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'device' })
  })

  it('shows the piece on the display with Session display on a Push 3, and from Setup on either', async () => {
    const { push, script } = await rig({ model: 3 })
    push.tap('sessionDisplay')
    expect(script.settings).toMatchObject({ pads: 'field', page: 'piece' })
    expect(script.render()?.title).toBe('Piece · 120 bpm · 16 bars · 0 markers · 1/2')
    push.tap('sessionDisplay')
    expect(script.settings.page).toBe('device')
    const two = await rig({ model: 2 })
    two.push.tap('setup')
    two.push.tap('lower3')
    expect(two.script.settings).toMatchObject({ pads: 'field', page: 'piece' })
  })
})

describe('the markers on the scene buttons', () => {
  it('sets the next marker with the dim button, and comes back to it with a press', async () => {
    const made = await rig()
    const { push, host, script } = made
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.ready)
    expect(push.button('scene2').color).toBe(0)
    push.tap('scene2')
    expect(said(made)).toBe('No marker 2 yet: the dim scene button sets the next one')
    host.seek(8)
    push.tap('scene1')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8])
    expect(said(made)).toBe('Marker 1 set at 5.1')
    script.render()
    // The playhead stands on it: its button is bright, and the next one is offered.
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.chordOn)
    expect(push.button('scene2').rgb).toEqual(PUSH_LED_COLORS.ready)
    // The dim button sets one; it never takes one away. Standing on a marker, it says so.
    push.tap('scene2')
    expect(host.arrangement.snapshot.markers).toHaveLength(1)
    expect(said(made)).toBe('A marker stands at 5.1')
    host.seek(20)
    push.tap('scene2')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 20])
    host.seek(0)
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.chordUsed)
    push.tap('scene1')
    expect(host.page.playheadSec).toBe(8)
    push.tap('scene2')
    expect(host.page.playheadSec).toBe(20)
    script.render()
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.chordUsed)
    expect(push.button('scene2').rgb).toEqual(PUSH_LED_COLORS.chordOn)
  })

  it('removes a marker with Delete held, and the selected one with Delete alone', async () => {
    const made = await rig()
    const { push, host } = made
    host.seek(8)
    push.tap('scene1')
    host.seek(20)
    push.tap('scene2')
    push.press('delete')
    push.tap('scene1')
    push.release('delete')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([20])
    expect(said(made)).toBe('Marker 1 removed')
    host.selectMarker(host.arrangement.snapshot.markers[0].id)
    push.tap('delete')
    expect(host.arrangement.snapshot.markers).toEqual([])
    expect(host.page.selectedMarkerId).toBeNull()
    // Each was a step of its own.
    push.tap('undo')
    push.tap('undo')
    expect(host.arrangement.snapshot.markers).toHaveLength(2)
  })

  it('sets and removes one under the playhead with the wheel\'s press, and steps between them with its sides', async () => {
    const made = await rig({ model: 3 })
    const { push, host } = made
    host.seek(8)
    push.tap('jogPress')
    host.seek(20)
    push.tap('jogPress')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 20])
    push.tap('jogLeft')
    expect(host.page.playheadSec).toBe(8)
    push.tap('jogLeft')
    expect(host.page.playheadSec).toBe(0)
    push.tap('jogRight')
    push.tap('jogRight')
    expect(host.page.playheadSec).toBe(20)
    push.tap('jogRight')
    expect(said(made)).toBe('No marker after the playhead')
    // Standing on one, the press takes it away.
    push.tap('jogPress')
    expect(host.arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8])
    expect(said(made)).toBe('Marker at 11.1 removed')
  })

  it('are the chord loop instead while the chord grid is on the pads', async () => {
    const { push, host, script } = await rig()
    push.tap('note')
    push.tap('note')
    expect(script.settings.pads).toBe('chords')
    push.tap('scene3')
    expect(host.state().chordTarget).toBe(2)
    push.tap('scene5')
    expect(host.page.chordsPlaying).toBe(true)
    script.render()
    expect(push.button('scene5').rgb).toEqual(PUSH_LED_COLORS.play)
    expect(host.arrangement.snapshot.markers).toEqual([])
  })
})
