// No button of the device is left dead. For a Push 3 and a Push 2, every
// button the model has is pressed in the middle of a session and has to do
// something that can be seen: on the page, in the piece, on the display or in
// its own light. Each also has to say what it does, and to light somewhere.

import { afterEach, describe, expect, it } from 'vitest'

import { addMarker } from '@/pages/live/markers'
import { createSampleRegion } from '@/pages/live/timeline-model'
import { pushButtons, type PushButton, type PushModel } from '@kieranklaassen/live-mix'

import { PUSH_BUTTON_NAMES } from './script'
import { createPushRig, type PushRig } from './testing'

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }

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
  return createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec, durationSec, row, rows: 2 })
}

const settle = async () => {
  for (let i = 0; i < 6; i += 1) await Promise.resolve()
}

/**
 * A session under way: two sounds painted and one stroke selected a little
 * off the beat, markers set, the input open with something played and not
 * yet kept, the chords running, and the playhead in the middle of it.
 */
async function underWay(model: PushModel): Promise<PushRig> {
  const made = await createPushRig({ model, library: [RAIN, SEA] })
  rigs.push(made)
  const { host, engine } = made
  host.ensureSound(RAIN.id, RAIN.name, RAIN.url)
  host.ensureSound(SEA.id, SEA.name, SEA.url)
  const first = stroke(RAIN, 8.3, 3.9, 4)
  host.arrangement.commit([first, stroke(SEA, 16, 8, 8)], 'Paint stroke')
  let markers = host.arrangement.snapshot.markers
  for (const sec of [4, 12, 20]) markers = addMarker(markers, sec).markers
  host.arrangement.setMarkers(markers, 'Set marker')
  await engine.whenRendered()
  host.page.activeSound = { sampleId: RAIN.id, name: RAIN.name, colour: 1 }
  host.page.input = { ...host.page.input, enabled: true }
  host.page.keep = { ...host.page.keep, heldSec: 4 }
  host.page.link = { ...host.page.link, status: 'off' }
  host.setChordsPlaying(true)
  host.seek(9)
  host.select(first.id)
  return made
}

/** Everything a press could have changed that a person or an agent could see. */
function seen(made: PushRig, buttons: readonly PushButton[]): string {
  const { host, script, push, engine } = made
  const screen = script.render()
  const state = host.state()
  return JSON.stringify({
    screen,
    settings: script.settings,
    log: host.log,
    piece: host.arrangement.serialize(),
    score: engine.arbiter.score,
    page: {
      transport: state.transport,
      playheadSec: state.playheadSec,
      selectedId: state.selectedId,
      selectedMarkerId: state.selectedMarkerId,
      brush: state.brush,
      tool: state.tool,
      latch: state.latch,
      scaleOn: state.scaleOn,
      chordsPlaying: state.chordsPlaying,
      chordTarget: state.chordTarget,
      recording: state.recording,
      keep: state.keep,
      map: state.map,
      deviceChannel: state.deviceChannel,
      stripView: state.stripView,
      browser: state.browser,
      tapeSpeed: state.tapeSpeed,
      playingSampleId: state.playingSampleId,
      link: state.link,
      session: state.session.current,
    },
    lights: buttons.map((button) => push.button(button).color),
  })
}

describe.each([3, 2] as const)('every button of a Push %i', (model) => {
  const buttons = [...pushButtons(model).keys()]

  it('has a name, and a sentence for what it does as the app stands', async () => {
    const made = await underWay(model)
    const read = made.script.describe()
    expect(read.map((entry) => entry.button)).toEqual(buttons)
    for (const entry of read) {
      expect(entry.name, entry.button).toBe(PUSH_BUTTON_NAMES[entry.button])
      expect(entry.name.length, entry.button).toBeGreaterThan(0)
      // A sentence, not a label: long enough to say something, and starting with a capital.
      expect(entry.does.length, `${entry.button}: "${entry.does}"`).toBeGreaterThan(12)
      expect(entry.does[0], entry.button).toBe(entry.does[0].toUpperCase())
    }
  })

  it('says it in Help, whatever the button', async () => {
    const made = await underWay(model)
    const { push, host, script } = made
    if (model === 3) push.tap('learn')
    else {
      push.press('shift')
      push.tap('setup')
      push.release('shift')
    }
    const piece = host.arrangement.serialize()
    for (const button of buttons) {
      // These two are how Help is left.
      if (button === 'learn' || button === 'shift') continue
      push.tap(button)
      expect(script.render()?.message, button).toMatch(new RegExp(`^${PUSH_BUTTON_NAMES[button]}: .{12,}`))
    }
    // Nothing was done to the piece or the transport by asking.
    expect(host.arrangement.serialize()).toBe(piece)
    expect(host.page.transport).toBe('stopped')
    expect(host.log).toEqual([])
  })

  it('lights each one somewhere in a session', async () => {
    const made = await underWay(model)
    const { push, host, script } = made
    const lit = new Set<PushButton>()
    const look = () => {
      script.render()
      for (const button of buttons) if (push.button(button).color !== 0) lit.add(button)
    }
    look()
    // Markers up the side: seven set, and the eighth offered.
    let markers = host.arrangement.snapshot.markers
    for (const sec of [1, 2, 24, 28]) markers = addMarker(markers, sec).markers
    host.arrangement.setMarkers(markers, 'Set marker')
    look()
    // The browser has all sixteen round the display at work, and rows before the cursor.
    push.tap(model === 3 ? 'add' : 'addDevice')
    push.tap('upper1')
    push.tap('lower3')
    push.tap('pageRight')
    push.tap('upper7')
    look()
    // The field on the pads: the Octave buttons move the selected stroke.
    push.tap('device')
    push.tap('session')
    host.select(host.arrangement.strokes[0].id)
    look()
    expect(buttons.filter((button) => !lit.has(button))).toEqual([])
  })

  it.each(buttons)('%s does something that can be seen', async (button) => {
    const made = await underWay(model)
    const { push } = made
    // The browser on the sounds is where all sixteen buttons round the display have a job at once.
    if (/^(upper|lower)\d$/.test(button)) {
      push.tap(model === 3 ? 'add' : 'addDevice')
      push.tap('upper1')
    }
    const before = seen(made, buttons)
    if (button === 'shift') {
      // Shift does nothing by itself: its light says it is held.
      push.press('shift')
      expect(seen(made, buttons)).not.toBe(before)
      push.release('shift')
      expect(seen(made, buttons)).toBe(before)
      return
    }
    push.tap(button)
    await settle()
    expect(seen(made, buttons), `${PUSH_BUTTON_NAMES[button]} changed nothing`).not.toBe(before)
  })
})
