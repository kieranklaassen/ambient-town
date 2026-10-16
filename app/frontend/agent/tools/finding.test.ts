import { describe, expect, it } from 'vitest'

import { COVERAGE } from '../coverage'
import { runTool } from '../run'
import { createTestHost } from '../testing'
import { TOOL_AREA_IDS } from '../tool'
import { FOUND_BY_NAME, FOUND_IN_FULL, MOST_FOUND_IN_FULL, searchTools, searchWords, stem } from './finding'
import { AGENT_TOOLS, TOOL_AREAS, agentTool } from './index'

type Row = Record<string, any>

async function find(args: unknown = {}): Promise<Row> {
  const outcome = await runTool(createTestHost(), 'find_tools', args, 'script')
  if (!outcome.ok) throw new Error(`find_tools was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(args: unknown): Promise<string> {
  const outcome = await runTool(createTestHost(), 'find_tools', args, 'script')
  if (outcome.ok) throw new Error('find_tools was not refused')
  return outcome.error
}

const found = (query: string) => searchTools(query, AGENT_TOOLS).map((tool) => tool.name)

describe('searchWords', () => {
  it('takes a word without its ending, so that one word finds its other forms', () => {
    expect(new Set(['record', 'records', 'recorded', 'recording'].map(stem))).toEqual(new Set(['record']))
    expect(new Set(['map', 'maps', 'mapped', 'mapping'].map(stem))).toEqual(new Set(['map']))
    expect(new Set(['save', 'saves', 'saved', 'saving'].map(stem))).toEqual(new Set(['sav']))
    expect(new Set(['brush', 'brushes'].map(stem))).toEqual(new Set(['brush']))
    expect(stem('pass')).toBe('pass')
  })

  it('leaves out the words that say nothing, and reads another word for the app\'s own', () => {
    expect(searchWords('How do I change the color of the page?')).toEqual(['chang', 'colour', 'pag'])
    expect(searchWords('set_vibe')).toEqual(['set', 'vib'])
  })

  it('reads a word that every object has a property of as the word it is', () => {
    expect(searchWords('the constructor of a sound')).toEqual(['constructor', 'sound'])
  })
})

describe('searchTools', () => {
  it('finds the tool for a thing by the words a person has for it', () => {
    expect(found('upload to soundcloud')[0]).toBe('upload_to_soundcloud')
    expect(found('export an mp3')[0]).toBe('export_audio')
    expect(found('color scheme')[0]).toBe('set_theme')
    expect(found('3D stomp boxes')[0]).toBe('set_plate_look')
    expect(found('flat effects')[0]).toBe('set_plate_look')
    expect(found('ableton link')[0]).toBe('set_link')
    expect(found('zoom the timeline')[0]).toBe('set_timeline_view')
    expect(found('the key, D minor')[0]).toBe('set_play_tools')
    expect(found('record the microphone')[0]).toBe('set_recording')
    expect(found('tape cassette vibe')[0]).toBe('set_vibe')
    expect(found('how much CPU')[0]).toBe('get_performance')
    expect(found('map a midi knob').slice(0, 4)).toContain('map_control')
    expect(found('plugins').slice(0, 3)).toEqual(['get_plugins', 'scan_plugins', 'stop_plugin_scan'])
  })

  it('finds the picture in a window of its own by the words a person has for it', () => {
    expect(found('second screen')[0]).toBe('show_visuals')
    expect(found('picture in its own window')[0]).toBe('show_visuals')
    expect(found('share the visuals in a call')[0]).toBe('show_visuals')
  })

  it('finds the switch that has the picture follow the performance', () => {
    expect(found('picture follow the performance').slice(0, 3)).toContain('show_visuals')
    expect(found('visuals react to perform').slice(0, 3)).toContain('show_visuals')
  })

  it('finds focus mode and the hand by the words a person has for them', () => {
    expect(found('focus mode')[0]).toBe('set_layout')
    expect(found('full screen')[0]).toBe('set_layout')
    expect(found('fullscreen')[0]).toBe('set_layout')
    expect(found('deal')[0]).toBe('deal_hand')
    expect(found('shuffle')[0]).toBe('deal_hand')
    expect(found('scatter')[0]).toBe('scatter_hand')
    expect(found('hold a sound')[0]).toBe('set_hand')
    expect(found('the hand')[0]).toBe('get_hand')
    // And what was found before is found still.
    expect(found('draw a sound')[0]).toBe('sketch_sound')
    expect(found('paint a stroke')[0]).toBe('add_strokes')
  })

  it('finds the stations by the words a person has for them', () => {
    expect(found('control mode')[0]).toBe('set_station')
    expect(found('leave control mode')[0]).toBe('set_station')
    expect(found('play here')[0]).toBe('set_station')
    expect(found('main station').slice(0, 2)).toEqual(['get_stations', 'set_station'])
    expect(found('stations').slice(0, 2)).toEqual(['get_stations', 'set_station'])
  })

  it('finds the app\'s update by the words a person has for it', () => {
    expect(found('update the app')[0]).toBe('set_app_update')
    expect(found('check for a newer version')[0]).toBe('set_app_update')
    expect(found('check for updates')[0]).toBe('set_app_update')
    expect(found('restart to update')[0]).toBe('set_app_update')
    expect(found('which version is this')[0]).toBe('set_app_update')
    // And what was found before is found still: a sound is updated by its own tool, the Mac app is found in the state.
    expect(found('update the sound')[0]).toBe('update_sound')
    expect(found('get the mac app')[0]).toBe('get_state')
  })

  it('puts a tool named whole first', () => {
    expect(found('set_vibe')[0]).toBe('set_vibe')
    expect(found('  Undo ')[0]).toBe('undo')
  })

  it('finds nothing by words that are no tool\'s', () => {
    expect(found('what can you do')).toEqual([])
    expect(found('')).toEqual([])
  })

  // The rule a new tool is added by: its row in the matrix is what it is found by. A row that
  // fails here says what the person does in words no tool of its own shares.
  it('finds a tool of every row of the matrix by the row\'s own words, within what one call answers with', () => {
    const rows = COVERAGE.flatMap((group) => group.rows).filter((row) => row.tools.length > 0)
    const lost = rows.filter((row) => {
      const answer = found(row.action).slice(0, FOUND_IN_FULL + FOUND_BY_NAME)
      return !row.tools.some((tool) => answer.includes(tool))
    })
    expect(lost.map((row) => row.action)).toEqual([])

    const first = rows.filter((row) => row.tools.includes(found(row.action)[0]))
    expect(first.length / rows.length).toBeGreaterThan(0.9)
  })

  it('finds every tool by its own title', () => {
    const lost = AGENT_TOOLS.filter((tool) => !found(tool.title).slice(0, FOUND_IN_FULL).includes(tool.name))
    expect(lost.map((tool) => tool.name)).toEqual([])
  })
})

describe('find_tools', () => {
  it('answers a query with the best tools in full, and names the next ones', async () => {
    const result = await find({ query: 'soundcloud' })
    // The three tools of SoundCloud, then the one that reads the other side of the page they share:
    // its description and its rows of the matrix name them.
    expect(result.tools.map((tool: Row) => tool.name)).toEqual([
      'get_soundcloud',
      'set_soundcloud',
      'upload_to_soundcloud',
      'get_published',
    ])
    expect(result.more).toBeUndefined()
    const upload = agentTool('upload_to_soundcloud')!
    expect(result.tools[2]).toEqual({
      name: 'upload_to_soundcloud',
      title: upload.title,
      area: 'input',
      description: upload.description,
      arguments: upload.input,
      cannotBeUndone: true,
    })

    const many = await find({ query: 'sound' })
    expect(many.tools).toHaveLength(FOUND_IN_FULL)
    expect(many.more.length).toBeGreaterThan(0)
    expect(many.more.length).toBeLessThanOrEqual(FOUND_BY_NAME)
    expect(many.more[0]).toMatch(/^[a-z_]+: \S/)

    const fewer = await find({ query: 'sound', limit: 2 })
    expect(fewer.tools).toHaveLength(2)
    expect((await find({ query: 'sound', limit: MOST_FOUND_IN_FULL })).tools).toHaveLength(MOST_FOUND_IN_FULL)
  })

  it('marks what reads only and what cannot be undone', async () => {
    const { tools } = await find({ names: ['get_mix', 'delete_saved_session'] })
    expect(tools[0].readOnly).toBe(true)
    expect(tools[0].cannotBeUndone).toBeUndefined()
    expect(tools[1].cannotBeUndone).toBe(true)
  })

  it('hands over the tools named, in the order asked', async () => {
    const { tools } = await find({ names: ['set_vibe', 'export_audio'] })
    expect(tools.map((tool: Row) => tool.name)).toEqual(['set_vibe', 'export_audio'])
    expect(tools[0].arguments).toEqual(agentTool('set_vibe')!.input)
  })

  it('says what is close when a name is no tool\'s', async () => {
    const said = await refusal({ names: ['set_tape', 'set_vibe'] })
    expect(said).toContain('There is no tool "set_tape"')
    expect(said).toContain('set_tape_speed')
    expect(said).not.toContain('"set_vibe"')
  })

  it('lists every tool by area when asked for nothing', async () => {
    const result = await find()
    expect(result.count).toBe(AGENT_TOOLS.length)
    expect(result.areas.map((entry: Row) => entry.area)).toEqual(TOOL_AREAS.map((area) => area.id))
    const listed = result.areas.flatMap((entry: Row) => entry.tools)
    expect(listed).toEqual(
      TOOL_AREAS.flatMap((area) =>
        AGENT_TOOLS.filter((tool) => tool.area === area.id).map((tool) => `${tool.name}: ${tool.title}`),
      ),
    )
  })

  it('keeps to one area when given one', async () => {
    const mix = await find({ area: 'mix' })
    expect(mix.areas).toHaveLength(1)
    expect(mix.count).toBe(AGENT_TOOLS.filter((tool) => tool.area === 'mix').length)

    const result = await find({ query: 'level', area: 'mix' })
    expect(result.tools.length).toBeGreaterThan(0)
    expect(result.tools.every((tool: Row) => tool.area === 'mix')).toBe(true)
  })

  it('finds the ways a stroke can be played by the words a person may have for them', async () => {
    for (const query of ['arpeggio', 'note generator', 'pattern for a stroke']) {
      const names = (await find({ query })).tools.map((tool: Row) => tool.name)
      expect(names, query).toContain('list_stroke_ways')
    }
  })

  it('says so when nothing is found, and how to look instead', async () => {
    const result = await find({ query: 'teleport' })
    expect(result.tools).toEqual([])
    expect(result.note).toMatch(/find_tools with no query/)
  })

  it('is a tool like any other, found by itself', async () => {
    expect((await find({ query: 'find a tool' })).tools[0].name).toBe('find_tools')
    expect(agentTool('find_tools')?.readOnly).toBe(true)
  })

  it('offers the areas there are', () => {
    expect(agentTool('find_tools')!.input.properties!.area.enum).toEqual(TOOL_AREA_IDS)
    expect(TOOL_AREAS.map((area) => area.id)).toEqual([...TOOL_AREA_IDS])
  })
})
