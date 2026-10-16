import { describe, expect, it } from 'vitest'

import { CHAINS, PRESETS } from '@/audio/factory'
import { MADE_SOUND_MAX_SEC } from '@/audio/made-sounds'

import { AGENT_NOTES, NOTE_MAX_CHARS, listNotes, readNote } from './notes'
import { AGENT_TOOLS } from './tools'
import { DEVICES } from './tools/shared'

/** The nine devices the page is about: six instruments, then three effects. */
const NINE = [
  'binaural',
  'isochronic',
  'coloured-noise',
  'breath-pacer',
  'still-point',
  'twin-bars',
  'ear-shift',
  'band-pulse',
  'winding-down',
]

/** What a page puts between backticks: a device id, or a preset as `device id / Preset name`. */
const DEVICE_ID = /^[a-z0-9]+(-[a-z0-9]+)*$/
const PRESET = /^([a-z0-9]+(?:-[a-z0-9]+)*) \/ (\S.*)$/

function marked(body: string): string[] {
  return [...body.matchAll(/`([^`\n]*)`/g)].map((match) => match[1])
}

/** Every device id a page names, a preset's device included, each once. */
function devicesNamed(body: string): string[] {
  return [...new Set(marked(body).map((mark) => PRESET.exec(mark)?.[1] ?? mark))]
}

/** Every preset a page names, with the device it is given under. */
function presetsNamed(body: string): { deviceId: string; name: string }[] {
  return marked(body).flatMap((mark) => {
    const preset = PRESET.exec(mark)
    return preset ? [{ deviceId: preset[1], name: preset[2] }] : []
  })
}

/**
 * Where the engine has a preset of that name for that device: among the
 * device's own, in the bank under that instrument, or as a chain of the bank
 * that holds the effect. Empty when it has none.
 */
function whereItIs({ deviceId, name }: { deviceId: string; name: string }): string[] {
  const device = DEVICES.find((candidate) => candidate.id === deviceId)
  return [
    ...(device && Object.keys(device.presets ?? {}).includes(name) ? ['its own'] : []),
    ...(PRESETS.some((preset) => preset.instrument.deviceId === deviceId && preset.name === name) ? ['bank preset'] : []),
    ...(CHAINS.some((chain) => chain.name === name && chain.effects.some((effect) => effect.deviceId === deviceId)) ? ['bank chain'] : []),
  ]
}

describe('AGENT_NOTES', () => {
  it('gives each topic an id, a title, one line on when to read it, and a page', () => {
    expect(AGENT_NOTES.length).toBeGreaterThan(0)
    expect(new Set(AGENT_NOTES.map((note) => note.id)).size).toBe(AGENT_NOTES.length)
    for (const note of AGENT_NOTES) {
      expect(note.id, note.id).toMatch(DEVICE_ID)
      expect(note.title.trim(), note.id).toBe(note.title)
      expect(note.title.length, note.id).toBeGreaterThan(0)
      expect(note.title.length, note.id).toBeLessThanOrEqual(60)
      expect(note.title, note.id).not.toMatch(/\n/)
      expect(note.when, note.id).not.toMatch(/\n/)
      expect(note.when, note.id).toMatch(/\.$/)
      expect(note.when.length, note.id).toBeGreaterThan(20)
      expect(note.when.length, note.id).toBeLessThanOrEqual(300)
      expect(note.body.trim(), note.id).toBe(note.body)
      expect(note.body.length, note.id).toBeGreaterThan(0)
    }
  })

  // A page is read whole, in one call: it is kept short enough for that to be cheap.
  it('keeps each page to 7,000 characters', () => {
    expect(NOTE_MAX_CHARS).toBe(7000)
    for (const note of AGENT_NOTES) expect(note.body.length, note.id).toBeLessThanOrEqual(NOTE_MAX_CHARS)
  })

  it('is written in plain marks: no long dash, no tab, nothing left to fill in', () => {
    for (const note of AGENT_NOTES) {
      const text = `${note.title}\n${note.when}\n${note.body}`
      expect(text, note.id).not.toMatch(/[\u2012-\u2015\u2212]/)
      expect(text, note.id).not.toMatch(/\t/)
      expect(text, note.id).not.toMatch(/TODO|TBD|ORCHESTRATOR|FILL/)
    }
  })

  it('lists the topics without their pages', () => {
    expect(listNotes()).toEqual(AGENT_NOTES.map(({ id, title, when }) => ({ id, title, when })))
    expect(listNotes().map((note) => note.id)).toContain('beats-and-breath')
  })

  it('reads one topic by its id, and none by another word', () => {
    for (const note of AGENT_NOTES) expect(readNote(note.id)).toBe(note)
    expect(readNote('nope')).toBeUndefined()
    expect(readNote('')).toBeUndefined()
    expect(readNote('constructor')).toBeUndefined()
    expect(readNote('__proto__')).toBeUndefined()
  })
})

describe('the page on beats and breath', () => {
  const body = readNote('beats-and-breath')?.body ?? ''

  it('names each of the nine devices', () => {
    const named = devicesNamed(body)
    expect(NINE.filter((id) => !named.includes(id))).toEqual([])
  })

  // So that a test can read the ids and the presets out of the page without guessing.
  it('puts nothing between backticks but a device id, or a preset as `device id / Preset name`', () => {
    expect(marked(body).length).toBeGreaterThan(NINE.length)
    expect(marked(body).filter((mark) => !DEVICE_ID.test(mark) && !PRESET.test(mark))).toEqual([])
  })

  // Holds the page to the engine the app is pinned to: a device renamed or left out there fails here.
  it('names only devices the engine has', () => {
    const has = new Set(DEVICES.map((device) => device.id))
    expect(devicesNamed(body).filter((id) => !has.has(id))).toEqual([])
  })

  // None listed would be no fault of a page, and each one listed is checked.
  it('names only presets the engine has, each under the device it is given with', () => {
    expect(presetsNamed(body).filter((preset) => whereItIs(preset).length === 0)).toEqual([])
  })

  // The page says each is a device's own, which is what set_instrument_params and add_effect take by name.
  it('names a preset to start from for each of the nine, every one the device\'s own', () => {
    const named = presetsNamed(body)
    const withOne = new Set(named.map((preset) => preset.deviceId))
    expect(NINE.filter((id) => !withOne.has(id))).toEqual([])
    expect(named.filter((preset) => !whereItIs(preset).includes('its own'))).toEqual([])
    expect(new Set(named.map((preset) => `${preset.deviceId} / ${preset.name}`)).size).toBe(named.length)
  })

  it('says what was measured after the master\'s reverb, and under which conditions', () => {
    const line = body.split('\n').find((text) => text.startsWith('- Measured in renders'))
    expect(line).toBeDefined()
    expect(line).toMatch(/plain start/)
    expect(line).toMatch(/mix at 0/)
    expect(line).toMatch(/\d+ to \d+ dB under/)
  })

  it('reads presets and devices out of a page as they are written', () => {
    const page = 'Use `plate-reverb` or `sine / Soft pad`, then `sine`.'
    expect(devicesNamed(page)).toEqual(['plate-reverb', 'sine'])
    expect(presetsNamed(page)).toEqual([{ deviceId: 'sine', name: 'Soft pad' }])
    expect(whereItIs({ deviceId: 'sine', name: 'No such preset' })).toEqual([])
    const own = DEVICES.find((device) => Object.keys(device.presets ?? {}).length > 0)!
    expect(whereItIs({ deviceId: own.id, name: Object.keys(own.presets!)[0] })).toContain('its own')
    const bank = PRESETS[PRESETS.length - 1]
    expect(whereItIs({ deviceId: bank.instrument.deviceId, name: bank.name })).toContain('bank preset')
    const chain = CHAINS[0]
    expect(whereItIs({ deviceId: chain.effects[0].deviceId, name: chain.name })).toContain('bank chain')
  })

  it('names only tools there are', () => {
    const tools = new Set(AGENT_TOOLS.map((tool) => tool.name))
    const named = [...new Set(body.match(/\b[a-z]+(?:_[a-z]+)+\b/g) ?? [])]
    expect(named.length).toBeGreaterThan(8)
    expect(named.filter((name) => !tools.has(name))).toEqual([])
    for (const name of ['create_sound', 'add_effect', 'set_instrument', 'note_on', 'set_chords', 'set_depth', 'set_control', 'get_device']) {
      expect(named, name).toContain(name)
    }
    // Its ears have a name with no underscore in it.
    expect(tools.has('listen')).toBe(true)
    expect(body).toMatch(/Check with listen\b/)
  })

  it('has a part for each thing the agent must know, in order', () => {
    const parts = [
      'What these are',
      'What the person asks for, and what to reach for',
      'Rates in time with the piece',
      'Putting it in a piece so it works',
      'Presets to start from',
      'What research supports',
      'How to speak of it',
      'Cautions',
    ]
    const lines = body.split('\n')
    const at = parts.map((part) => lines.findIndex((line) => line.startsWith(part)))
    expect(at.every((index) => index >= 0), JSON.stringify(at)).toBe(true)
    expect([...at].sort((a, b) => a - b)).toEqual(at)
  })

  it('stands the wishes and the band names beside the devices', () => {
    for (const wish of [/restful/i, /relaxing/i, /sleep/i, /steady attention/i, /a lift/i, /breath/i, /meditat/i]) expect(body).toMatch(wish)
    for (const asked of [/binaural beats/i, /isochronic tones/i, /monaural beats/i, /pink or brown noise/i, /40 hertz/i]) expect(body).toMatch(asked)
    for (const band of [/delta 0\.5 to 4/, /theta 4 to 8/, /alpha 8 to 13/, /12 to 15/, /beta 13 to 30/, /gamma 40/]) expect(body).toMatch(band)
    for (const unproven of [/432 Hz/, /solfeggio/, /7\.83 Hz/, /no good evidence/]) expect(body).toMatch(unproven)
  })

  it('gives the rule for a rate in time with the piece, with figures the rule gives', () => {
    expect(body).toMatch(/rate = tempo \/ 60 times 1, 2, 3, 4, 6 or 8/)
    // Each "At N bpm: a, b, c" is tempo / 60 times one of the six.
    const worked = [...body.matchAll(/At (\d+) bpm: ([\d., ]+\d)/g)]
    expect(worked.length).toBeGreaterThanOrEqual(2)
    for (const [, bpm, rates] of worked) {
      for (const rate of rates.split(', ').map(Number)) {
        const times = rate / (Number(bpm) / 60)
        expect([1, 2, 3, 4, 6, 8], `${rate} Hz at ${bpm} bpm`).toContain(Math.round(times * 1000) / 1000)
      }
    }
  })

  it('says how long a made sound may be as the app has it', () => {
    expect(body).toContain(`at most ${MADE_SOUND_MAX_SEC} s`)
    expect(body).toMatch(/whole number/)
  })

  it('carries every caution', () => {
    expect(body).toMatch(/Keep it quiet/)
    expect(body).toMatch(/Stop if dizzy or unwell/i)
    expect(body).toMatch(/Not while driving/i)
    expect(body).toMatch(/history of seizures: ask a doctor first/i)
    expect(body).toMatch(/slower than about 4\.5 breaths a minute can cause light-headedness/i)
  })

  it('tells the agent to promise nothing', () => {
    expect(body).toMatch(/Never promise an effect on mind, sleep, mood or health/)
    expect(body).toMatch(/never call it a treatment/)
    expect(body).toMatch(/headphones/)
  })
})
