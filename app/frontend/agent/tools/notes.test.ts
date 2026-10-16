import { describe, expect, it } from 'vitest'

import { COVERAGE } from '../coverage'
import { AGENT_NOTES, NOTE_MAX_CHARS, listNotes } from '../notes'
import { runTool } from '../run'
import { toolRoute } from '../station-routes'
import { createTestHost } from '../testing'
import { DIRECT_TOOLS, MAX_WINDOW_TOOLS, windowTools } from '../window-tools'
import { FOUND_IN_FULL, searchTools } from './finding'
import { AGENT_TOOLS, agentTool } from './index'

type Row = Record<string, any>

async function notes(args: unknown = {}): Promise<Row> {
  const outcome = await runTool(createTestHost(), 'get_notes', args, 'script')
  if (!outcome.ok) throw new Error(`get_notes was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(args: unknown): Promise<string> {
  const outcome = await runTool(createTestHost(), 'get_notes', args, 'script')
  if (outcome.ok) throw new Error('get_notes was not refused')
  return outcome.error
}

const found = (query: string) => searchTools(query, AGENT_TOOLS).map((tool) => tool.name)

describe('get_notes', () => {
  it('lists the topics with when to read each, and no page, when given none', async () => {
    const listed = await notes()
    expect(listed).toEqual({ topics: listNotes() })
    expect(listed.topics.map((topic: Row) => topic.id)).toEqual(['beats-and-breath', 'beats-in-a-piece'])
    for (const note of AGENT_NOTES) {
      expect(listed.topics, note.id).toContainEqual({ id: note.id, title: note.title, when: note.when })
      // No page comes with the list: not its first part, and not its second.
      for (const part of note.body.split('\n\n').slice(0, 2)) expect(JSON.stringify(listed), note.id).not.toContain(JSON.stringify(part).slice(1, -1))
    }
    // A topic left blank is none given.
    expect(await notes({ topic: '' })).toEqual(listed)
    expect(await notes({ topic: '  ' })).toEqual(listed)
  })

  it('hands over the page of a topic', async () => {
    for (const note of AGENT_NOTES) {
      expect(await notes({ topic: note.id })).toEqual({ id: note.id, title: note.title, when: note.when, body: note.body })
    }
    const page = await notes({ topic: ' beats-and-breath ' })
    expect(page.id).toBe('beats-and-breath')
    expect(page.body).toContain('What these are')
    expect(page.body.length).toBeLessThanOrEqual(NOTE_MAX_CHARS)
    const second = await notes({ topic: 'beats-in-a-piece' })
    expect(second.id).toBe('beats-in-a-piece')
    expect(second.body).toContain('One instrument at a time')
    expect(second.body).not.toContain('What these are')
    expect(second.body.length).toBeLessThanOrEqual(NOTE_MAX_CHARS)
  })

  // The first page ends by sending the agent to the second: what it is sent to is a topic this hands over.
  it('hands over the page a page sends the agent to', async () => {
    for (const note of AGENT_NOTES) {
      const sent = [...note.body.matchAll(/\bthe page ([a-z0-9-]+)/g)].map((match) => match[1])
      expect(sent.length, note.id).toBeGreaterThan(0)
      for (const topic of sent) expect((await notes({ topic })).id, `${note.id} sends to ${topic}`).toBe(topic)
    }
  })

  it('refuses a topic there are no notes on, and names the topics there are', async () => {
    for (const topic of ['brainwaves', 'constructor', '__proto__', 'Beats-And-Breath', 'beats', 'beats-in-a-piece-2']) {
      const said = await refusal({ topic })
      expect(said, topic).toContain(`There are no notes on "${topic}"`)
      for (const note of AGENT_NOTES) expect(said, topic).toContain(`${note.id} (${note.title})`)
    }
    expect(await refusal({ topic: 7 })).toMatch(/Those arguments do not fit get_notes/)
    expect(await refusal({ subject: 'beats-and-breath' })).toMatch(/Those arguments do not fit get_notes/)
  })

  it('reads only, and has a few words for a title', () => {
    const tool = agentTool('get_notes')!
    expect(tool.readOnly).toBe(true)
    expect(tool.needsAudio).toBeUndefined()
    expect(tool.consequential).toBeUndefined()
    expect(tool.area).toBe('session')
    expect(tool.title.length).toBeLessThanOrEqual(50)
    expect(tool.input.required).toEqual([])
  })

  it('names in its description the topics there are, and tells the agent to read before it acts', () => {
    const { description } = agentTool('get_notes')!
    for (const note of AGENT_NOTES) expect(description).toContain(`${note.id} (${note.title})`)
    // The tool is found, not handed over: what it says of itself is all that tells the agent to read first.
    expect(description).toContain('Read the page before you act on such a wish, and the page it names before you add to the piece.')
    expect(description).toContain('With no topic, the topics there are')
    expect(description).not.toMatch(/[\u2012-\u2015\u2212\n]/)
  })

  it('is found by its row of the matrix, and by the words a person has for what its notes are on', () => {
    const rows = COVERAGE.flatMap((group) => group.rows).filter((row) => row.tools.includes('get_notes'))
    expect(rows).toHaveLength(1)
    expect(found(rows[0].action)[0]).toBe('get_notes')
    for (const query of ['relaxing', 'sleep', 'binaural', 'breathing']) {
      expect(found(query).slice(0, FOUND_IN_FULL), query).toContain('get_notes')
    }
    for (const query of ['make it sound relaxing', 'something calm', 'meditation', 'binaural beats', 'something to fall asleep to', 'pink noise', 'brown noise']) {
      expect(found(query).slice(0, FOUND_IN_FULL), query).toContain('get_notes')
    }
    expect(found('notes on a kind of sound')[0]).toBe('get_notes')
  })

  // Words a person has for these that no other tool shares: each finds the notes first.
  it('is found first by the names of what its notes are on, and by what a person wants them for', () => {
    for (const query of ['isochronic tones', '40 hertz', 'alpha', 'alpha waves', 'delta waves', 'theta', 'gamma', 'study', 'music to study to', 'concentrate', 'help me concentrate', 'wind down', 'something to wind down']) {
      expect(found(query)[0], query).toBe('get_notes')
    }
    // And what was found by those words before is found still.
    expect(found('focus mode')[0]).toBe('set_layout')
    expect(found('export a wav')[0]).toBe('export_audio')
    expect(found('set the tempo')[0]).toBe('set_tempo')
  })

  // The guide's line and find_tools lead to it: it is not one more tool sent with every message.
  it('is not handed to the window\'s model outright, whose tools stay a fixed few under their size', () => {
    expect(DIRECT_TOOLS).not.toContain('get_notes')
    const tools = windowTools()
    expect(tools.length).toBeLessThanOrEqual(MAX_WINDOW_TOOLS)
    expect(JSON.stringify(tools).length).toBeLessThan(70_000)
    expect(JSON.stringify(tools)).not.toContain('get_notes')
  })

  it('runs on a station in control mode itself', () => {
    expect(toolRoute('get_notes', {})).toEqual({ route: 'here' })
  })
})
