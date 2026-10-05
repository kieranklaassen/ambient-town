// @vitest-environment jsdom
//
// The two doors for an agent outside the agent window: the browser's WebMCP,
// stood in for here by an object that keeps what it was given, and
// `window.ambientLive`.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { agentGuide } from './guide'
import type { AgentHost } from './host'
import { onToolActivity, toolDefinitions, type ToolActivity } from './run'
import { createTestHost } from './testing'
import { AGENT_TOOLS } from './tools'
import { describeState } from './tools/session'
import { exposeTools } from './webmcp'

interface RegisteredTool {
  name: string
  title?: string
  description: string
  inputSchema: unknown
  annotations?: { readOnlyHint?: boolean; destructiveHint?: boolean }
  execute: (input: unknown) => Promise<unknown>
}

interface Registration {
  tool: RegisteredTool
  signal: AbortSignal | undefined
  handle: { unregister: ReturnType<typeof vi.fn> }
}

const STILL_OPENING = 'Ambient Town is still opening. Try again in a moment.'

/** What a browser with WebMCP has on `navigator.modelContext`, keeping every registration. */
function fakeModelContext({ refuses }: { refuses?: string } = {}) {
  const registrations: Registration[] = []
  const context = {
    registrations,
    registerTool: vi.fn((tool: RegisteredTool, options?: { signal?: AbortSignal }) => {
      if (tool.name === refuses) throw new Error(`${tool.name} is not allowed here`)
      const handle = { unregister: vi.fn() }
      registrations.push({ tool, signal: options?.signal, handle })
      return handle
    }),
    unregisterTool: vi.fn((_name: string) => {}),
    tool(name: string): RegisteredTool {
      const found = registrations.find((registration) => registration.tool.name === name)
      if (!found) throw new Error(`${name} was not registered`)
      return found.tool
    },
  }
  return context
}

type Holder = { modelContext?: unknown }

function giveBrowser(context: unknown, holder: object = navigator) {
  Object.defineProperty(holder, 'modelContext', { value: context, configurable: true })
}

const cleanups: (() => void)[] = []

function expose(host: () => AgentHost | null): () => void {
  const cleanup = exposeTools(host)
  cleanups.push(cleanup)
  return cleanup
}

/** Every tool call made while the test runs, whoever asked. */
function toolCalls(): ToolActivity[] {
  const seen: ToolActivity[] = []
  cleanups.push(onToolActivity((activity) => seen.push(activity)))
  return seen
}

afterEach(() => {
  for (const cleanup of cleanups.splice(0)) cleanup()
  delete (navigator as Holder).modelContext
  delete (document as Holder).modelContext
  vi.restoreAllMocks()
})

describe('exposeTools with WebMCP', () => {
  it('registers every tool once, with its name, description, schema and hints', () => {
    const context = fakeModelContext()
    giveBrowser(context)
    expose(() => createTestHost())

    expect(context.registerTool).toHaveBeenCalledTimes(AGENT_TOOLS.length)
    expect(context.registrations.map(({ tool }) => tool.name)).toEqual(AGENT_TOOLS.map((tool) => tool.name))
    expect(new Set(context.registrations.map(({ tool }) => tool.name)).size).toBe(AGENT_TOOLS.length)
    for (const source of AGENT_TOOLS) {
      const tool = context.tool(source.name)
      expect(tool.title, source.name).toBe(source.title)
      expect(tool.description, source.name).toBe(source.description)
      expect(tool.inputSchema, source.name).toBe(source.input)
      expect(tool.annotations, source.name).toEqual({
        readOnlyHint: source.readOnly === true,
        destructiveHint: source.consequential === true,
      })
      expect(typeof tool.execute, source.name).toBe('function')
    }
  })

  it('says which tools only read and which cannot be undone', () => {
    const context = fakeModelContext()
    giveBrowser(context)
    expose(() => createTestHost())
    expect(context.tool('get_state').annotations).toEqual({ readOnlyHint: true, destructiveHint: false })
    expect(context.tool('list_sounds').annotations).toEqual({ readOnlyHint: true, destructiveHint: false })
    expect(context.tool('set_theme').annotations).toEqual({ readOnlyHint: false, destructiveHint: false })
    expect(context.tool('delete_library_sound').annotations).toEqual({
      readOnlyHint: false,
      destructiveHint: true,
    })
  })

  it('registers them all under one signal that is still live', () => {
    const context = fakeModelContext()
    giveBrowser(context)
    expose(() => createTestHost())
    const [first] = context.registrations
    expect(first.signal).toBeInstanceOf(AbortSignal)
    expect(first.signal!.aborted).toBe(false)
    for (const { signal } of context.registrations) expect(signal).toBe(first.signal)
  })

  it('runs a tool against the page for the browser’s agent and gives it the result', async () => {
    const context = fakeModelContext()
    giveBrowser(context)
    const host = createTestHost()
    const seen = toolCalls()
    expose(() => host)

    await expect(context.tool('set_theme').execute({ theme: 'paper' })).resolves.toEqual({ theme: 'paper' })
    expect(host.page.scheme).toBe('paper')
    await expect(context.tool('get_state').execute({})).resolves.toEqual(
      JSON.parse(JSON.stringify(describeState(host))),
    )

    expect(seen.map(({ caller, tool, arguments: args }) => ({ caller, tool, args }))).toEqual([
      { caller: 'webmcp', tool: 'set_theme', args: { theme: 'paper' } },
      { caller: 'webmcp', tool: 'get_state', args: {} },
    ])
    expect(seen.every((activity) => activity.outcome.ok)).toBe(true)
  })

  it('takes a call with no input as one with no arguments', async () => {
    const context = fakeModelContext()
    giveBrowser(context)
    const host = createTestHost()
    expose(() => host)
    await expect(context.tool('get_guide').execute(undefined)).resolves.toEqual({ guide: agentGuide() })
  })

  it('rejects with the tool’s own words when a call fails', async () => {
    const context = fakeModelContext()
    giveBrowser(context)
    const host = createTestHost()
    const seen = toolCalls()
    expose(() => host)

    const failure = await context
      .tool('set_theme')
      .execute({ theme: 'neon' })
      .catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(Error)
    expect(seen).toHaveLength(1)
    expect(seen[0].outcome.ok).toBe(false)
    expect((failure as Error).message).toBe(seen[0].outcome.ok ? '' : seen[0].outcome.error)
    expect((failure as Error).message).toContain('Those arguments do not fit set_theme')
    expect(host.page.scheme).toBe('graphite')
  })

  it('rejects while the page is still opening, and acts on the page that is there by the next call', async () => {
    const context = fakeModelContext()
    giveBrowser(context)
    let page: AgentHost | null = null
    expose(() => page)

    await expect(context.tool('get_state').execute({})).rejects.toThrow(STILL_OPENING)
    const host = createTestHost()
    page = host
    await expect(context.tool('set_theme').execute({ theme: 'water' })).resolves.toEqual({ theme: 'water' })
    expect(host.page.scheme).toBe('water')
  })

  it('takes the tools back and leaves the window when the page goes', () => {
    const context = fakeModelContext()
    giveBrowser(context)
    const cleanup = exposeTools(() => createTestHost())
    expect(window.ambientLive).toBeDefined()
    const { signal } = context.registrations[0]

    cleanup()
    expect(signal!.aborted).toBe(true)
    for (const { handle } of context.registrations) expect(handle.unregister).toHaveBeenCalledTimes(1)
    expect(context.unregisterTool.mock.calls.map(([name]) => name)).toEqual(AGENT_TOOLS.map((tool) => tool.name))
    expect(window.ambientLive).toBeUndefined()
    expect('ambientLive' in window).toBe(false)
  })

  it('keeps the other tools when the browser will not take one', () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const context = fakeModelContext({ refuses: 'get_guide' })
    giveBrowser(context)
    const cleanup = exposeTools(() => createTestHost())

    const others = AGENT_TOOLS.map((tool) => tool.name).filter((name) => name !== 'get_guide')
    expect(context.registrations.map(({ tool }) => tool.name)).toEqual(others)
    expect(warn).toHaveBeenCalledTimes(1)
    expect(warn.mock.calls[0][0]).toBe('Ambient Town: WebMCP did not take get_guide')

    // Only what was taken is taken back.
    cleanup()
    expect(context.unregisterTool.mock.calls.map(([name]) => name)).toEqual(others)
  })

  it('cleans up in a browser that gives no handle and has already dropped the tools', () => {
    const signals: (AbortSignal | undefined)[] = []
    const context = {
      registerTool: (_tool: RegisteredTool, options?: { signal?: AbortSignal }) => {
        signals.push(options?.signal)
      },
      unregisterTool: vi.fn(() => {
        throw new Error('No such tool')
      }),
    }
    giveBrowser(context)
    const cleanup = exposeTools(() => createTestHost())
    expect(cleanup).not.toThrow()
    expect(signals[0]!.aborted).toBe(true)
    expect(context.unregisterTool).toHaveBeenCalledTimes(AGENT_TOOLS.length)
    expect(window.ambientLive).toBeUndefined()
  })

  it('cleans up in a browser whose handle throws once the signal has taken the tool back', () => {
    const context = fakeModelContext()
    giveBrowser(context)
    const cleanup = exposeTools(() => createTestHost())
    for (const { handle, signal } of context.registrations) {
      handle.unregister.mockImplementation(() => {
        if (signal?.aborted) throw new Error('This tool is no longer registered')
      })
    }
    expect(cleanup).not.toThrow()
    // Every handle was asked, and the window is left: the door does not point at a page that has gone.
    for (const { handle } of context.registrations) expect(handle.unregister).toHaveBeenCalledTimes(1)
    expect(context.unregisterTool).toHaveBeenCalledTimes(AGENT_TOOLS.length)
    expect(window.ambientLive).toBeUndefined()
  })

  it('speaks to document.modelContext where the browser has it there', () => {
    const onDocument = fakeModelContext()
    const onNavigator = fakeModelContext()
    giveBrowser(onDocument, document)
    giveBrowser(onNavigator)
    expose(() => createTestHost())
    expect(onDocument.registrations).toHaveLength(AGENT_TOOLS.length)
    expect(onNavigator.registerTool).not.toHaveBeenCalled()
  })

  it('still opens the script door in a browser whose WebMCP cannot register tools', async () => {
    giveBrowser({})
    const host = createTestHost()
    const cleanup = exposeTools(() => host)
    await expect(window.ambientLive!.call('get_state')).resolves.toMatchObject({ ok: true })
    expect(cleanup).not.toThrow()
    expect(window.ambientLive).toBeUndefined()
  })
})

describe('window.ambientLive without WebMCP', () => {
  it('is there for an agent that drives the page by script, and says how to use it', () => {
    expect((navigator as Holder).modelContext).toBeUndefined()
    expect(window.ambientLive).toBeUndefined()
    expose(() => createTestHost())
    const api = window.ambientLive!
    expect(Object.keys(api).sort()).toEqual(['about', 'call', 'guide', 'state', 'tools'])
    const named = ['guide()', 'tools()', 'call(name, args)', 'state()', '{ ok: true, result }', '{ ok: false, error }']
    for (const word of named) expect(api.about, word).toContain(word)
  })

  it('lists every tool with its description and the schema of its arguments', () => {
    expose(() => createTestHost())
    const tools = window.ambientLive!.tools()
    expect(tools).toEqual(toolDefinitions())
    expect(tools.map((tool) => tool.name)).toEqual(AGENT_TOOLS.map((tool) => tool.name))
    const theme = tools.find((tool) => tool.name === 'set_theme')!
    expect(theme.description).toBe(AGENT_TOOLS.find((tool) => tool.name === 'set_theme')!.description)
    expect(theme.input_schema).toMatchObject({ type: 'object', required: ['theme'] })
  })

  it('runs a tool for a script and resolves with how it went', async () => {
    const host = createTestHost()
    const seen = toolCalls()
    expose(() => host)
    const api = window.ambientLive!

    await expect(api.call('set_theme', { theme: 'water' })).resolves.toEqual({
      ok: true,
      result: { theme: 'water' },
    })
    expect(host.page.scheme).toBe('water')
    // The arguments can be left out for a tool that takes none.
    await expect(api.call('get_state')).resolves.toEqual({
      ok: true,
      result: JSON.parse(JSON.stringify(describeState(host))),
    })
    expect(seen.map(({ caller, tool, arguments: args }) => ({ caller, tool, args }))).toEqual([
      { caller: 'script', tool: 'set_theme', args: { theme: 'water' } },
      { caller: 'script', tool: 'get_state', args: {} },
    ])
  })

  it('resolves a refusal instead of rejecting', async () => {
    const host = createTestHost()
    expose(() => host)
    const api = window.ambientLive!

    const unfit = await api.call('set_theme', { theme: 'neon' })
    expect(unfit.ok).toBe(false)
    expect(unfit.ok ? '' : unfit.error).toContain('Those arguments do not fit set_theme')

    const unknown = await api.call('paint_it_black', {})
    expect(unknown.ok).toBe(false)
    expect(unknown.ok ? '' : unknown.error).toContain('There is no tool "paint_it_black"')
    expect(unknown.ok ? '' : unknown.error).toContain('find_tools')

    // A tool that needs the audio engine says how to get one.
    const silent = await api.call('get_mix')
    expect(silent.ok).toBe(false)
    expect(silent.ok ? '' : silent.error).toContain('start_audio')
  })

  it('reads the guide and the session', () => {
    const host = createTestHost()
    expose(() => host)
    const api = window.ambientLive!
    expect(api.guide()).toBe(agentGuide())
    expect(api.state()).toEqual(describeState(host))

    // The session as it stands, not as it stood.
    host.page.scheme = 'paper'
    expect(api.state()).toMatchObject({ view: { theme: 'paper' } })
  })

  it('answers before the page is ready: the lists read, a call says to try again', async () => {
    const seen = toolCalls()
    let page: AgentHost | null = null
    expose(() => page)
    const api = window.ambientLive!

    expect(api.state()).toBeNull()
    expect(api.tools()).toHaveLength(AGENT_TOOLS.length)
    expect(api.guide()).toBe(agentGuide())
    await expect(api.call('get_state')).resolves.toEqual({ ok: false, error: STILL_OPENING })
    // Even a call that came to nothing is told to whoever listens.
    expect(seen).toHaveLength(1)
    expect(seen[0]).toMatchObject({ caller: 'script', tool: 'get_state', outcome: { ok: false } })

    page = createTestHost()
    await expect(api.call('get_state')).resolves.toMatchObject({ ok: true })
    expect(api.state()).not.toBeNull()
  })

  it('leaves a later page’s door alone when an earlier one cleans up', () => {
    const early = exposeTools(() => createTestHost())
    const earlier = window.ambientLive
    const late = exposeTools(() => createTestHost())
    const later = window.ambientLive
    expect(later).not.toBe(earlier)

    early()
    expect(window.ambientLive).toBe(later)
    late()
    expect(window.ambientLive).toBeUndefined()
  })
})
