import { describe, expect, it } from 'vitest'

import { agentContext, agentGuide, briefly } from './guide'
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

  // Every tool lengthens the guide by its name and title. At 21,000 there were four
  // characters left, so the next tool of any kind went over: lay_preset was that tool.
  it('is under 22,000 characters', () => {
    expect(guide.length).toBeGreaterThan(0)
    expect(guide.length).toBeLessThan(22_000)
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
