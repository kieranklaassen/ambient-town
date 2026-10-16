import { describe, expect, it } from 'vitest'

import { MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { CHAINS, PRESETS } from '@/audio/factory'
import { LIVE_CONTROLS } from '@/audio/live-controls'
import { MADE_SOUND_MAX_SEC } from '@/audio/made-sounds'
import { START_SPACES } from '@/audio/piece-start'
import { VIBES } from '@/audio/vibes'

import { AGENT_NOTES, NOTE_MAX_CHARS, listNotes, readNote } from './notes'
import { AGENT_TOOLS } from './tools'
import { CHANNEL, DEVICES } from './tools/shared'

/** The nine devices the pages are about: six instruments, then three effects. */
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

const deviceOf = (id: string) => DEVICES.find((candidate) => candidate.id === id)

/**
 * Where the engine has a preset of that name for that device: among the
 * device's own, in the bank under that instrument, or as a chain of the bank
 * that holds the effect. Empty when it has none.
 */
function whereItIs({ deviceId, name }: { deviceId: string; name: string }): string[] {
  const device = deviceOf(deviceId)
  return [
    ...(device && Object.keys(device.presets ?? {}).includes(name) ? ['its own'] : []),
    ...(PRESETS.some((preset) => preset.instrument.deviceId === deviceId && preset.name === name) ? ['bank preset'] : []),
    ...(CHAINS.some((chain) => chain.name === name && chain.effects.some((effect) => effect.deviceId === deviceId)) ? ['bank chain'] : []),
  ]
}

/** The tools a page names: every word with an underscore in it. */
function toolsNamed(body: string): string[] {
  return [...new Set(body.match(/\b[a-z]+(?:_[a-z]+)+\b/g) ?? [])]
}

/** The fixed controls a page names: every word of two with a full stop between them, as reverb.mix is. */
function controlsNamed(body: string): string[] {
  return [...new Set(body.match(/\b[a-z]+\.[a-z][A-Za-z]*\b/g) ?? [])]
}

/** The names the panels of the nine give their controls, the longest first, so that "Slow to" is read before "Slow". */
const PANEL_NAMES = [...new Set(NINE.flatMap((id) => Object.values(deviceOf(id)?.params ?? {}).map((spec) => spec.name)))].sort(
  (a, b) => b.length - a.length,
)

/**
 * Where a page sets a control to something none of the nine named on that
 * line can take: a control beside a number ("Beat 6", "Rate 12 to 20") that
 * none of them has or that lies outside its range, or beside a choice
 * ("Direction Quicker") that it does not offer. A line that names none of
 * the nine (it may name a reverb) is held to the nine together.
 */
function misnamedControls(body: string): string[] {
  const wrong: string[] = []
  for (const line of body.split('\n')) {
    const here = devicesNamed(line).filter((id) => NINE.includes(id)).flatMap((id) => deviceOf(id) ?? [])
    const devices = here.length > 0 ? here : NINE.flatMap((id) => deviceOf(id) ?? [])
    const specs = (name: string) => devices.flatMap((device) => Object.values(device.params).filter((spec) => spec.name === name))
    for (const name of PANEL_NAMES) {
      for (const [said, first, second] of line.matchAll(new RegExp(`\\b${name} (\\d+(?:\\.\\d+)?)(?: to (\\d+(?:\\.\\d+)?))?`, 'g'))) {
        const values = [first, second].filter((value) => value !== undefined).map(Number)
        const takes = specs(name).some((spec) => values.every((value) => value >= spec.min && value <= spec.max))
        if (!takes) wrong.push(`"${said}" in: ${line}`)
      }
      for (const [said, choice] of line.matchAll(new RegExp(`\\b${name} ([A-Z][a-z]+)`, 'g'))) {
        const choices = specs(name).flatMap((spec) => spec.choices ?? [])
        if (choices.length > 0 && !choices.includes(choice)) wrong.push(`"${said}" in: ${line}`)
      }
    }
  }
  return wrong
}

/** The parts of a page: a heading line each, and the lines under it. */
function partsOf(body: string): string[] {
  return body.split('\n\n')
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
      expect(text, note.id).not.toMatch(/[‒-―−]/)
      expect(text, note.id).not.toMatch(/\t/)
      expect(text, note.id).not.toMatch(/TODO|TBD|ORCHESTRATOR|FILL|undefined|\$\{/)
    }
  })

  it('lists the topics without their pages', () => {
    expect(listNotes()).toEqual(AGENT_NOTES.map(({ id, title, when }) => ({ id, title, when })))
    expect(listNotes().map((note) => note.id)).toEqual(['beats-and-breath', 'beats-in-a-piece'])
  })

  it('reads one topic by its id, and none by another word', () => {
    for (const note of AGENT_NOTES) expect(readNote(note.id)).toBe(note)
    expect(readNote('nope')).toBeUndefined()
    expect(readNote('')).toBeUndefined()
    expect(readNote('constructor')).toBeUndefined()
    expect(readNote('__proto__')).toBeUndefined()
  })

  // So that a test can read the ids and the presets out of a page without guessing.
  it('puts nothing between backticks but a device id, or a preset as `device id / Preset name`', () => {
    for (const { id, body } of AGENT_NOTES) {
      expect(marked(body).length, id).toBeGreaterThan(NINE.length)
      expect(marked(body).filter((mark) => !DEVICE_ID.test(mark) && !PRESET.test(mark)), id).toEqual([])
    }
  })

  // Holds every page to the engine the app is pinned to: a device renamed or left out there fails here.
  it('names only devices the engine has', () => {
    const has = new Set(DEVICES.map((device) => device.id))
    for (const { id, body } of AGENT_NOTES) expect(devicesNamed(body).filter((device) => !has.has(device)), id).toEqual([])
  })

  it('names only presets the engine has, each under the device it is given with', () => {
    for (const { id, body } of AGENT_NOTES) {
      expect(presetsNamed(body).filter((preset) => whereItIs(preset).length === 0), id).toEqual([])
    }
  })

  it('names only tools there are', () => {
    const tools = new Set(AGENT_TOOLS.map((tool) => tool.name))
    for (const { id, body } of AGENT_NOTES) {
      expect(toolsNamed(body).length, id).toBeGreaterThan(4)
      expect(toolsNamed(body).filter((name) => !tools.has(name)), id).toEqual([])
    }
  })

  // reverb.mix and synth.pan are what set_control takes: one that is not a control would be refused there.
  it('names only fixed controls there are', () => {
    const controls = new Set<string>(LIVE_CONTROLS.map((spec) => spec.id))
    for (const { id, body } of AGENT_NOTES) expect(controlsNamed(body).filter((name) => !controls.has(name)), id).toEqual([])
    expect(AGENT_NOTES.flatMap(({ body }) => controlsNamed(body))).toEqual(expect.arrayContaining(['reverb.mix', 'synth.pan']))
  })

  // A channel is named as the tools take it.
  it('names only channels there are', () => {
    const channels = new Set(CHANNEL.enum as readonly string[])
    expect(channels.size).toBe(4)
    for (const { id, body } of AGENT_NOTES) {
      const named = [...body.matchAll(/(?:channel|get_channel|on|to|or) "([a-z]+)"/g)].map((match) => match[1])
      expect(named.filter((channel) => !channels.has(channel)), id).toEqual([])
    }
    const second = readNote('beats-in-a-piece')?.body ?? ''
    for (const channel of ['instrument', 'sound', 'master']) expect(second, channel).toContain(`"${channel}"`)
  })

  // A control with a value no device on its line can take is a setting the agent would be refused for.
  it('sets a control only as a device named beside it has it: its name, within its range, one of its choices', () => {
    for (const { id, body } of AGENT_NOTES) expect(misnamedControls(body), id).toEqual([])
    const said = AGENT_NOTES.map(({ body }) => body).join('\n')
    for (const control of ['Beat 6', 'Ears 0', 'Rate 12 to 20', 'In 5', 'Out 6', 'Colour 0.5', 'Depth 0.5', 'Direction Quicker']) {
      expect(said, control).toContain(control)
    }
  })

  it('finds a control that is misnamed, out of range or not one of the choices, and passes one that is right', () => {
    expect(misnamedControls('`binaural` at Beat 6, Ears 0.5; `winding-down` with Direction Quicker')).toEqual([])
    expect(misnamedControls('`binaural` at Beat 60')).toHaveLength(1)
    expect(misnamedControls('`twin-bars` at Beat 30')).toHaveLength(1)
    expect(misnamedControls('`still-point` at Beat 6')).toHaveLength(1)
    expect(misnamedControls('`isochronic` from Rate 1 to 0.4')).toHaveLength(1)
    expect(misnamedControls('`winding-down` with Direction Faster')).toHaveLength(1)
    expect(misnamedControls('`breath-pacer` with Slow to 3')).toHaveLength(1)
    // A line that names none of the nine is held to the nine together.
    expect(misnamedControls('Depth 0.5 or less')).toEqual([])
    expect(misnamedControls('Depth 2')).toHaveLength(1)
    expect(misnamedControls('`bloom-reverb` folds: use Ears 0')).toEqual([])
    expect(misnamedControls('`bloom-reverb` folds: use Ears 2')).toHaveLength(1)
  })

  it('reads presets, devices, tools and fixed controls out of a page as they are written', () => {
    const page = 'Use `plate-reverb` or `sine / Soft pad`, then `sine`. set_control reverb.mix at 0.5, then get_channel.'
    expect(devicesNamed(page)).toEqual(['plate-reverb', 'sine'])
    expect(presetsNamed(page)).toEqual([{ deviceId: 'sine', name: 'Soft pad' }])
    expect(toolsNamed(page)).toEqual(['set_control', 'get_channel'])
    expect(controlsNamed(page)).toEqual(['reverb.mix'])
    expect(whereItIs({ deviceId: 'sine', name: 'No such preset' })).toEqual([])
    const own = DEVICES.find((device) => Object.keys(device.presets ?? {}).length > 0)!
    expect(whereItIs({ deviceId: own.id, name: Object.keys(own.presets!)[0] })).toContain('its own')
    const bank = PRESETS[PRESETS.length - 1]
    expect(whereItIs({ deviceId: bank.instrument.deviceId, name: bank.name })).toContain('bank preset')
    const chain = CHAINS[0]
    expect(whereItIs({ deviceId: chain.effects[0].deviceId, name: chain.name })).toContain('bank chain')
  })

  // Each page of the two sends the agent to the other, by an id get_notes takes.
  it('names another page only by the id of a topic there is', () => {
    const ids = AGENT_NOTES.map((note) => note.id)
    for (const { id, body } of AGENT_NOTES) {
      const sent = [...body.matchAll(/\bthe page ([a-z0-9-]+)/g)].map((match) => match[1])
      expect(sent.length, id).toBeGreaterThan(0)
      expect(sent.filter((other) => other === id || !ids.includes(other)), id).toEqual([])
    }
  })
})

describe('the page on beats and breath', () => {
  const body = readNote('beats-and-breath')?.body ?? ''

  it('names each of the nine devices', () => {
    const named = devicesNamed(body)
    expect(NINE.filter((id) => !named.includes(id))).toEqual([])
  })

  // The page says each is the device's own, which is what set_instrument_params and add_effect take by name.
  it('names a preset to start from for each of the nine, every one the device\'s own', () => {
    const named = presetsNamed(body)
    const withOne = new Set(named.map((preset) => preset.deviceId))
    expect(NINE.filter((id) => !withOne.has(id))).toEqual([])
    expect(named.filter((preset) => !whereItIs(preset).includes('its own'))).toEqual([])
    expect(new Set(named.map((preset) => `${preset.deviceId} / ${preset.name}`)).size).toBe(named.length)
    for (const name of ['set_instrument', 'set_instrument_params', 'add_effect', 'list_patches', 'load_preset']) {
      expect(toolsNamed(body), name).toContain(name)
    }
  })

  // "Depth 0.5 or less" stands beside presets: the page says a preset has a Depth of its own, and how far those go.
  it('says how far the Depth of the presets it names goes, as the engine has them', () => {
    const depths = presetsNamed(body).flatMap(({ deviceId, name }) => {
      const device = deviceOf(deviceId)
      const spec = device?.params.depth
      return spec ? [device?.presets?.[name]?.depth ?? spec.default] : []
    })
    expect(depths.length).toBeGreaterThan(3)
    expect(Math.max(...depths)).toBe(1)
    expect(body).toMatch(/Depth 0\.5 or less unless asked/)
    expect(body).toMatch(/A preset sets its own Depth, some as far as 1: give a lower Depth in params on top/)
  })

  it('has a part for each thing the agent must know, in order, and ends by sending the agent to the second page', () => {
    const parts = [
      'What these are',
      'What the person asks for, and what to reach for',
      'Rates in time with the piece',
      'Presets to start from',
      'What research supports',
      'How to speak of it',
      'Cautions',
      'Before you add any of this to a piece, read the page beats-in-a-piece',
    ]
    const lines = body.split('\n')
    const at = parts.map((part) => lines.findIndex((line) => line.startsWith(part)))
    expect(at.every((index) => index >= 0), JSON.stringify(at)).toBe(true)
    expect([...at].sort((a, b) => a - b)).toEqual(at)
    expect(at[at.length - 1]).toBe(lines.length - 1)
    expect(lines[lines.length - 1]).toMatch(/\bget_notes\b/)
  })

  it('stands the wishes and the band names beside the devices', () => {
    for (const wish of [/restful/i, /relaxing/i, /sleep/i, /steady attention/i, /study/i, /a lift/i, /breath/i, /meditat/i]) expect(body).toMatch(wish)
    for (const asked of [/binaural beats/i, /isochronic tones/i, /monaural beats/i, /pink or brown noise/i, /40 hertz/i]) expect(body).toMatch(asked)
    for (const band of [/delta 0\.5 to 4/, /theta 4 to 8/, /alpha 8 to 13/, /sensorimotor rhythm 12 to 15/, /beta 13 to 30/, /gamma 40/]) expect(body).toMatch(band)
    for (const unproven of [/432 Hz/, /solfeggio/, /7\.83 Hz/, /no good evidence/]) expect(body).toMatch(unproven)
  })

  // One instrument plays at a time: a wish's line gives choices, and the page says so before the first of them.
  it('offers the devices of a wish as choices, one of which is taken', () => {
    const lines = (partsOf(body).find((each) => each.startsWith('What the person asks for')) ?? '').split('\n')
    expect(lines[1]).toMatch(/^Each line gives choices: take one\. Only one instrument plays at a time/)
    expect(lines.findIndex((line) => line.startsWith('- '))).toBeGreaterThan(1)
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

  it('carries every caution, and says when to say which', () => {
    expect(body).toMatch(/Keep it quiet/)
    expect(body).toMatch(/Stop if dizzy or unwell/i)
    expect(body).toMatch(/Not while driving/i)
    expect(body).toMatch(/history of seizures: ask a doctor first/i)
    expect(body).toMatch(/slower than about 4\.5 breaths a minute can cause light-headedness/i)
    const when = body.split('\n').find((line) => line.startsWith('When to say which'))
    expect(when).toBeDefined()
    expect(when).toMatch(/the first three once/)
    expect(when).toMatch(/seizure one whenever something pulses or flickers fast/)
    // The length of a breath at 4.5 a minute, which is what the pacer's four times are counted against.
    const [, breaths, seconds] = /slower than (\d+(?:\.\d+)?) breaths a minute \(In, Hold, Out and Rest come to more than about (\d+) s\)/.exec(when ?? '') ?? []
    expect(Number(seconds)).toBe(Math.round(60 / Number(breaths)))
  })

  it('tells the agent to promise nothing', () => {
    expect(body).toMatch(/Never promise an effect on mind, sleep, mood or health/)
    expect(body).toMatch(/never call it a treatment/)
    expect(body).toMatch(/headphones/)
  })
})

describe('the page on putting them in a piece', () => {
  const body = readNote('beats-in-a-piece')?.body ?? ''
  const tools = toolsNamed(body)

  it('has a part for each thing the agent must know, in order', () => {
    const parts = [
      'One instrument at a time',
      'Putting it in a piece so it works',
      'What stays with the piece',
      'What folds the two ears together',
      'Check with listen',
    ]
    const heads = partsOf(body).map((part) => part.split('\n')[0])
    const at = parts.map((part) => heads.findIndex((head) => head.startsWith(part)))
    expect(at.every((index) => index >= 0), JSON.stringify(at)).toBe(true)
    expect([...at].sort((a, b) => a - b)).toEqual(at)
  })

  it('names the tool for each step it tells the agent to take', () => {
    for (const name of [
      'set_instrument',
      'set_instrument_params',
      'load_preset',
      'add_effect',
      'update_effect',
      'remove_effect',
      'get_channel',
      'set_control',
      'set_start',
      'set_vibe',
      'set_depth',
      'set_sound_mix',
      'note_on',
      'note_off',
      'set_play_tools',
      'set_chords',
      'get_chords',
      'create_sound',
    ]) {
      expect(tools, name).toContain(name)
    }
    // Its ears have a name with no underscore in it.
    expect(AGENT_TOOLS.some((tool) => tool.name === 'listen')).toBe(true)
    expect(body).toMatch(/Check with listen\b/)
  })

  it('says there is one instrument, and what to do when it is in use', () => {
    const part = partsOf(body).find((each) => each.startsWith('One instrument at a time')) ?? ''
    expect(part).toMatch(/holds one instrument, and there is no second such channel/)
    expect(part).toMatch(/set_instrument replaces what the keys, MIDI and the chords play; load_preset does too/)
    expect(part).toMatch(/ask the person before you replace their instrument/)
    // The beds it offers as a second layer are controls those instruments have.
    for (const [id, control] of [['binaural', 'Bed'], ['binaural', 'Colour'], ['breath-pacer', 'Air'], ['isochronic', 'Air']] as const) {
      expect(Object.values(deviceOf(id)?.params ?? {}).map((spec) => spec.name), `${id} ${control}`).toContain(control)
      expect(part, `${id} ${control}`).toContain(control)
    }
  })

  it('says how long a made sound may be as the app has it, and that a looped tone has a seam', () => {
    expect(body).toContain(`at most ${MADE_SOUND_MAX_SEC} s`)
    expect(body).toMatch(/even when rate times durationSec is a whole number/)
    expect(body).toMatch(/for a noise bed/)
    expect(body).toMatch(/dips or swells at the seam on every pass/)
    const line = body.split('\n').find((text) => text.includes('Measured over 20 s'))
    expect(line).toMatch(/dips \d+(\.\d+)? dB/)
    expect(line).toMatch(/swells \d+(\.\d+)? dB/)
  })

  // The piece is what is saved: a key the agent holds is not in it, which a page that sends it to the keys has to say.
  it('says what of a live instrument is saved and exported', () => {
    const part = partsOf(body).find((each) => each.startsWith('What stays with the piece')) ?? ''
    expect(part).toMatch(/A key held with note_on is live only: it is not saved, and not in an export/)
    expect(part).toMatch(/With the latch on \(set_play_tools\)/)
    expect(part).toMatch(/whether they play is not/)
    expect(part).toMatch(/tell the person/)
  })

  // What the page says of the bank is counted in the bank the app is pinned to.
  it('says of the bank\'s presets what is true of them: most for the two-ear instruments have a reverb', () => {
    const line = body.split('\n').find((text) => text.includes('most of the bank\'s presets for')) ?? ''
    const [, ...ids] = /most of the bank's presets for `([a-z-]+)` and `([a-z-]+)` have a reverb\./.exec(line) ?? []
    expect(ids).toEqual(['binaural', 'twin-bars'])
    for (const id of ids) {
      const bank = PRESETS.filter((preset) => preset.instrument.deviceId === id)
      const wet = bank.filter((preset) => preset.effects.some((effect) => !effect.bypass && deviceOf(effect.deviceId)?.category === 'reverb'))
      expect(bank.length, id).toBeGreaterThan(0)
      expect(wet.length / bank.length, id).toBeGreaterThan(2 / 3)
    }
    expect(line).toMatch(/get_channel "instrument"/)
    // The delays it names apart are delays.
    for (const id of ['analog-delay', 'grain-delay', 'canon', 'orbits']) {
      expect(line, id).toContain(`\`${id}\``)
      expect(deviceOf(id)?.category, id).toBe('delay')
    }
  })

  // set_control reverb.mix turns the plate and nothing else: on a piece with another reverb it adds a plate.
  it('sends the agent to the master\'s own reverb, and to set_control only for the plate', () => {
    const line = body.split('\n').find((text) => text.startsWith('- The master\'s reverb')) ?? ''
    expect(line).toMatch(/get_channel "master" lists its effects with index and params/)
    expect(line).toMatch(/update_effect on "master" at that index/)
    expect(line).toContain(`Use set_control reverb.mix only when that effect is \`${MASTER_REVERB_DEVICE}\``)
    expect(line).toMatch(/puts a plate in as a second reverb/)
    // The reverbs it names apart are ones a piece can be drawn, each with a mix of that name to turn.
    const drawn = START_SPACES.flatMap((space) => (space.deviceId ? [space.deviceId] : []))
    const apart = devicesNamed(body).filter((id) => id.endsWith('-reverb') && id !== MASTER_REVERB_DEVICE)
    expect(apart.sort()).toEqual(['bloom-reverb', 'ether-reverb'])
    for (const id of apart) {
      expect(drawn, id).toContain(id)
      expect(Object.keys(deviceOf(id)?.params ?? {}), id).toContain('mix')
    }
    expect(Object.keys(deviceOf('bloom-reverb')?.params ?? {})).toContain('width')
  })

  it('ranks the route that leaves the reverb alone first, and has the agent say what it dried', () => {
    expect(body).toMatch(/this comes first: `ear-shift` added to "master" goes last, behind the reverb and the vibe and in front of the limiter/)
    expect(body).toMatch(/tell the person what you turned down and why/)
  })

  // The vibes it names are the two whose medium folds: a vibe renamed in the app fails here.
  it('names the vibes that fold by the ids set_vibe takes', () => {
    const line = body.split('\n').find((text) => text.startsWith('- The vibe')) ?? ''
    const named = [...line.matchAll(/"([a-z]+)"/g)].map((match) => match[1])
    expect(named).toEqual(['radio', 'dust', 'clean'])
    const medium = (id: string) => VIBES.find((vibe) => vibe.id === id)?.medium
    expect(medium('radio')?.medium).toBe('Radio')
    expect(medium('dust')?.medium).toBe('Vinyl')
    expect(medium('clean')).toBeNull()
    expect(medium('radio')?.wear).toBeGreaterThan(0)
    expect(medium('dust')?.wear).toBeGreaterThan(0)
  })

  it('says what was measured after the master\'s reverb, and under which conditions', () => {
    const line = body.split('\n').find((text) => text.startsWith('- Measured in renders'))
    expect(line).toBeDefined()
    expect(line).toMatch(/plain start/)
    expect(line).toMatch(/mix at 0/)
    expect(line).toMatch(/\d+ to \d+ dB under/)
    expect(line).toMatch(/through `ear-shift` added to the master: \d+ dB under or more/)
  })

  it('says what listen can show and what it cannot', () => {
    const part = partsOf(body).find((each) => each.startsWith('Check with listen')) ?? ''
    expect(part).toMatch(/listen on channel "instrument"/)
    expect(part).toMatch(/widthDb null there is mono/)
    expect(part).toMatch(/It cannot show a fold a reverb makes/)
    expect(part).toMatch(/levelDb/)
  })
})
