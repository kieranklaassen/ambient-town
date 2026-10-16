import { describe, expect, it } from 'vitest'

import { GUIDE_PROSE, agentContext, agentGuide, briefly } from './guide'
import { AGENT_NOTES } from './notes'
import { runTool } from './run'
import { createTestHost } from './testing'
import { AGENT_TOOLS, TOOL_AREAS } from './tools'
import { DEVICES } from './tools/shared'

/** The guide's words: a tool's name counts only when it stands whole, so `undo` is not found in `undoable`. */
function words(text: string): Set<string> {
  return new Set(text.match(/[a-z0-9_-]+/gi) ?? [])
}

describe('agentGuide', () => {
  const guide = agentGuide()

  it('names every tool', () => {
    const named = words(guide)
    const missing = AGENT_TOOLS.filter((tool) => !named.has(tool.name)).map((tool) => tool.name)
    expect(missing).toEqual([])
  })

  it('lists each tool under its area, with what it is for', () => {
    const lines = guide.split('\n')
    for (const area of TOOL_AREAS) {
      const line = lines.find((candidate) => candidate.startsWith(`${area.label}: `))
      expect(line, area.label).toBeDefined()
      const tools = AGENT_TOOLS.filter((tool) => tool.area === area.id)
      expect(tools.length, area.label).toBeGreaterThan(0)
      for (const tool of tools) {
        expect(line, tool.name).toContain(`${tool.name} (${tool.title.toLowerCase()})`)
      }
    }
  })

  it('has an area for every tool', () => {
    const areas = new Set(TOOL_AREAS.map((area) => area.id))
    for (const tool of AGENT_TOOLS) expect(areas.has(tool.area), tool.name).toBe(true)
  })

  it('names every device a sound can be made from', () => {
    const named = words(guide)
    const missing = DEVICES.filter((device) => !named.has(device.id)).map((device) => device.id)
    expect(missing).toEqual([])
  })

  it('says what each device is in the first clause of its description', () => {
    expect(briefly('Clean electric guitar: plucked steel strings heard through a pickup.')).toBe('Clean electric guitar')
    expect(briefly('A spring tank. One to three springs.')).toBe('A spring tank')
    expect(briefly('Up to 4x oversampling, at 44.1 kHz')).toBe('Up to 4x oversampling, at 44.1 kHz')
    expect(briefly('Removes the attack of whatever is played.')).toBe('Removes the attack of whatever is played')

    const lines = guide.split('\n')
    for (const device of DEVICES) {
      const start = `  - ${device.id}: `
      const line = lines.find((candidate) => candidate.startsWith(start))
      expect(line, device.id).toBe(start + briefly(device.description ?? device.name))
      expect(line?.length, device.id).toBeGreaterThan(start.length)
    }
  })

  // The guide goes out with every message. What is written by hand has a length to keep to; the
  // lists do not, so that a new tool or device costs its own line and nobody else's words.
  it('keeps what is written by hand under 10,000 characters', () => {
    const prose = GUIDE_PROSE.join('\n\n')
    expect(prose.length).toBeGreaterThan(0)
    expect(prose.length).toBeLessThan(10_000)
    for (const part of GUIDE_PROSE) expect(guide).toContain(part)
  })

  // What the agent knows about a kind of sound is a page it asks for: the guide carries a line for
  // each topic, made from the table of notes, and none of the page.
  it('lists the topics of the notes, a line each with when to read it, outside what is written by hand', () => {
    const lines = guide.split('\n')
    const head = lines.findIndex((line) => line.startsWith('Notes'))
    expect(head).toBeGreaterThanOrEqual(0)
    expect(lines[head]).toMatch(/\bget_notes\b/)
    expect(lines.slice(head + 1, head + 1 + AGENT_NOTES.length)).toEqual(AGENT_NOTES.map((note) => `- ${note.id}: ${note.when}`))
    expect(AGENT_NOTES.map((note) => note.id)).toEqual(['beats-and-breath', 'beats-in-a-piece'])
    // A line for each, and the list ends with the last of them.
    expect(lines[head + 1 + AGENT_NOTES.length]).toBe('')

    const prose = GUIDE_PROSE.join('\n\n')
    expect(prose).not.toContain(lines[head])
    for (const note of AGENT_NOTES) {
      expect(prose, note.id).not.toContain(note.id)
      expect(prose, note.id).not.toContain(note.when)
      // The page itself is not sent with every turn.
      expect(guide, note.id).not.toContain(note.body.split('\n\n')[1])
      expect(guide.split(`- ${note.id}: `), note.id).toHaveLength(2)
    }
  })

  it('gives each tool a few words, no more', () => {
    const long = AGENT_TOOLS.filter((tool) => tool.title.length > 50).map((tool) => tool.title)
    expect(long).toEqual([])
  })

  it('says how a tool the model was not handed is found and run', () => {
    expect(guide).toMatch(/read its arguments with find_tools, then run it with use_tool/)
  })

  it('is the same text every time', () => {
    expect(agentGuide()).toBe(guide)
  })

  it('is what get_guide hands over', async () => {
    const outcome = await runTool(createTestHost(), 'get_guide', {}, 'script')
    expect(outcome).toEqual({ ok: true, result: { guide } })
  })
})

describe('agentContext', () => {
  it('is the guide followed by the session as get_state gives it', async () => {
    const host = createTestHost()
    await runTool(host, 'set_theme', { theme: 'water' }, 'script')
    const context = agentContext(host)
    expect(context.startsWith(agentGuide())).toBe(true)

    const state = await runTool(host, 'get_state', {}, 'script')
    if (!state.ok) throw new Error(state.error)
    const session = JSON.parse(context.slice(context.indexOf('\n{')))
    expect(session).toEqual(state.result)
    expect(session.view.theme).toBe('water')
  })
})
