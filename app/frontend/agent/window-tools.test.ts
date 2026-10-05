import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { afterEach, describe, expect, it } from 'vitest'

import { onToolActivity, runTool, toolDefinitions, type ToolActivity } from './run'
import { createTestHost } from './testing'
import { AGENT_TOOLS, agentTool } from './tools'
import { DIRECT_TOOLS, MAX_WINDOW_TOOLS, USE_TOOL, runWindowCall, toolOf, windowTools } from './window-tools'

const HERE = dirname(fileURLToPath(import.meta.url))
const SERVERS = {
  'app/models/agent/turn.rb': /^\s*MAX_TOOLS = (\d+)$/m,
  'desktop/agent-turn.mjs': /^export const MAX_TOOLS = (\d+)$/m,
}

let stopListening: (() => void) | null = null

/** Every tool call made while the test runs. */
function toolCalls(): ToolActivity[] {
  const seen: ToolActivity[] = []
  stopListening = onToolActivity((activity) => seen.push(activity))
  return seen
}

afterEach(() => {
  stopListening?.()
  stopListening = null
})

describe('windowTools', () => {
  const tools = windowTools()

  it('hands the model the direct tools as they are, then use_tool', () => {
    expect(tools.map((tool) => tool.name)).toEqual([...DIRECT_TOOLS, USE_TOOL])
    const whole = new Map(toolDefinitions().map((definition) => [definition.name, definition]))
    for (const tool of tools.slice(0, -1)) expect(tool).toEqual(whole.get(tool.name))
  })

  it('names only tools there are, each once, with find_tools among them', () => {
    expect(DIRECT_TOOLS.filter((name) => !agentTool(name))).toEqual([])
    expect(new Set(DIRECT_TOOLS).size).toBe(DIRECT_TOOLS.length)
    expect(DIRECT_TOOLS).toContain('find_tools')
    expect(agentTool(USE_TOOL)).toBeUndefined()
  })

  // What the model is sent does not grow with the app: a tool added to the app is found, not sent.
  // One too many for a server to carry is what once stopped the agent answering in the desktop app.
  it('is a fixed few, which the Rails app and the desktop app both carry', () => {
    expect(tools.length).toBeLessThanOrEqual(MAX_WINDOW_TOOLS)
    for (const [file, pattern] of Object.entries(SERVERS)) {
      const limit = Number(pattern.exec(readFileSync(join(HERE, '../../..', file), 'utf8'))?.[1])
      expect(limit, `MAX_TOOLS is in ${file}`).toBeGreaterThan(0)
      expect(MAX_WINDOW_TOOLS, file).toBeLessThanOrEqual(limit)
    }
  })

  it('is far less to send than every tool', () => {
    const sent = JSON.stringify(tools).length
    expect(sent).toBeLessThan(JSON.stringify(toolDefinitions()).length / 2)
    expect(sent).toBeLessThan(70_000)
  })

  it('is the same list every time, so the provider can keep it', () => {
    expect(windowTools()).toEqual(tools)
  })

  it('takes any tool by name through use_tool', () => {
    const useTool = tools.at(-1)!
    expect(useTool.input_schema.required).toEqual(['name'])
    expect(useTool.input_schema.properties!.arguments.type).toBe('object')
    expect(useTool.description).toMatch(/find_tools/)
  })
})

describe('toolOf', () => {
  it('is the call itself for a direct tool', () => {
    const call = { name: 'get_state', arguments: {} }
    expect(toolOf(call)).toBe(call)
  })

  it('is the tool use_tool names, with its arguments', () => {
    expect(toolOf({ name: USE_TOOL, arguments: { name: 'set_theme', arguments: { theme: 'paper' } } })).toEqual({
      name: 'set_theme',
      arguments: { theme: 'paper' },
    })
    expect(toolOf({ name: USE_TOOL, arguments: { name: ' undo ' } })).toEqual({ name: 'undo', arguments: {} })
  })

  it('reads arguments a model wrote out as JSON text', () => {
    expect(toolOf({ name: USE_TOOL, arguments: { name: 'set_theme', arguments: '{"theme":"water"}' } })).toEqual({
      name: 'set_theme',
      arguments: { theme: 'water' },
    })
  })
})

describe('runWindowCall', () => {
  it('runs a tool the model was not handed, as that tool', async () => {
    const host = createTestHost()
    const seen = toolCalls()
    expect(DIRECT_TOOLS).not.toContain('set_theme')

    const outcome = await runWindowCall(host, {
      name: USE_TOOL,
      arguments: { name: 'set_theme', arguments: { theme: 'paper' } },
    })
    expect(outcome).toEqual({ ok: true, result: { theme: 'paper' } })
    expect(host.page.scheme).toBe('paper')
    // The window shows the tool that ran, under its own name and title.
    expect(seen).toHaveLength(1)
    expect(seen[0]).toMatchObject({
      caller: 'window',
      tool: 'set_theme',
      title: agentTool('set_theme')!.title,
      arguments: { theme: 'paper' },
    })
  })

  it('runs a direct tool as before', async () => {
    const host = createTestHost()
    const outcome = await runWindowCall(host, { name: 'get_state', arguments: {} })
    expect(outcome).toEqual(await runTool(host, 'get_state', {}, 'window'))
  })

  it('answers arguments that do not fit with what the tool takes', async () => {
    const outcome = await runWindowCall(createTestHost(), {
      name: USE_TOOL,
      arguments: { name: 'set_theme', arguments: { theme: 'neon' } },
    })
    expect(outcome.ok).toBe(false)
    const error = outcome.ok ? '' : outcome.error
    expect(error).toContain('Those arguments do not fit set_theme')
    expect(error).toContain(`set_theme takes: ${JSON.stringify(agentTool('set_theme')!.input)}`)

    // A direct tool's schema is already in front of the model.
    const direct = await runWindowCall(createTestHost(), { name: 'set_tempo', arguments: { bpm: 'fast' } })
    expect(direct.ok ? '' : direct.error).not.toContain('takes:')
  })

  it('answers a name that is no tool\'s with the ones close to it', async () => {
    const outcome = await runWindowCall(createTestHost(), { name: USE_TOOL, arguments: { name: 'set_tape' } })
    const error = outcome.ok ? '' : outcome.error
    expect(error).toContain('There is no tool "set_tape"')
    expect(error).toContain('set_tape_speed')
    expect(error).toContain('find_tools')
  })

  it('says what use_tool takes when it is given no name, and still shows the call', async () => {
    const seen = toolCalls()
    const outcome = await runWindowCall(createTestHost(), { name: USE_TOOL, arguments: { arguments: {} } })
    expect(outcome.ok ? '' : outcome.error).toMatch(/use_tool takes the name of the tool to run/)
    expect(seen).toHaveLength(1)
  })

  it('refuses a tool\'s arguments given beside its name, and runs nothing with none', async () => {
    const host = createTestHost()
    const seen = toolCalls()
    const before = host.arrangement.snapshot.seed
    const seed = before === 5 ? 6 : 5
    // set_seed takes no argument it must be given: run with none it reads the seed and answers ok.
    const outcome = await runWindowCall(host, { name: USE_TOOL, arguments: { name: 'set_seed', seed } })
    expect(outcome.ok).toBe(false)
    const error = outcome.ok ? '' : outcome.error
    expect(error).toContain('"seed"')
    expect(error).toContain(`{"name": "set_seed", "arguments": {"seed":${seed}}}`)
    expect(host.arrangement.snapshot.seed).toBe(before)
    expect(seen).toHaveLength(1)

    // Under arguments it is set.
    const set = await runWindowCall(host, { name: USE_TOOL, arguments: { name: 'set_seed', arguments: { seed } } })
    expect(set.ok).toBe(true)
    expect(host.arrangement.snapshot.seed).toBe(seed)
  })

  it('keeps what was rightly under arguments in the call it says to make instead', async () => {
    const host = createTestHost()
    const before = host.arrangement.snapshot.seed
    const seed = before === 5 ? 6 : 5
    // One argument where it belongs and one beside it: the call to make has both.
    const outcome = await runWindowCall(host, {
      name: USE_TOOL,
      arguments: { name: 'set_seed', arguments: { seed }, reason: 'a new draw' },
    })
    expect(outcome.ok).toBe(false)
    const error = outcome.ok ? '' : outcome.error
    expect(error).toContain('"reason" beside it')
    expect(error).toContain(`{"name": "set_seed", "arguments": {"seed":${seed},"reason":"a new draw"}}`)
    expect(host.arrangement.snapshot.seed).toBe(before)

    // The same with the arguments sent as JSON text, as some models send them.
    const text = await runWindowCall(host, {
      name: USE_TOOL,
      arguments: { name: 'set_seed', arguments: JSON.stringify({ seed }), reason: 'a new draw' },
    })
    expect(text.ok ? '' : text.error).toContain(`"arguments": {"seed":${seed},"reason":"a new draw"}}`)
  })

  it('reaches every tool there is', async () => {
    const reached = AGENT_TOOLS.filter((tool) => toolOf({ name: USE_TOOL, arguments: { name: tool.name } }).name === tool.name)
    expect(reached).toHaveLength(AGENT_TOOLS.length)
  })
})
