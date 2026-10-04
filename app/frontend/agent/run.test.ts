import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'

import { onToolActivity, runTool, toolDefinitions, type ToolActivity } from './run'
import { createTestHost } from './testing'
import { fail } from './tool'
import { AGENT_TOOLS, agentTool } from './tools'
import { AUDIO_OFF } from './tools/shared'

// Enough of an engine for the audio guard: these tests never reach past it.
const engine = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

function tool(name: string) {
  const found = agentTool(name)
  if (!found) throw new Error(`no tool ${name}`)
  return found
}

afterEach(() => {
  vi.restoreAllMocks()
})

describe('runTool', () => {
  it('runs a tool against the host and hands back its result', async () => {
    const host = createTestHost()
    const outcome = await runTool(host, 'set_theme', { theme: 'paper' }, 'script')
    expect(outcome).toEqual({ ok: true, result: { theme: 'paper' } })
    expect(host.page.scheme).toBe('paper')
  })

  it('takes no arguments at all as an empty object', async () => {
    const host = createTestHost()
    for (const args of [undefined, null]) {
      const outcome = await runTool(host, 'save_now', args, 'script')
      expect(outcome).toEqual({ ok: true, result: { save: 'saved' } })
    }
  })

  it('refuses a tool that does not exist, and says which are close and how to find one', async () => {
    const outcome = await runTool(createTestHost(), 'paint_everything', {}, 'script')
    expect(outcome.ok).toBe(false)
    if (outcome.ok) return
    expect(outcome.error).toContain('There is no tool "paint_everything"')
    expect(outcome.error).toContain('Close to that: ')
    expect(outcome.error).toContain('add_strokes')
    expect(outcome.error).toContain('find_tools finds one by what it does')
  })

  it('refuses a name that is not text, and does not throw on it', async () => {
    const seen: ToolActivity[] = []
    const stop = onToolActivity((activity) => seen.push(activity))
    // What a script may hand `window.ambientLive.call` by mistake: the call as one object, or nothing.
    for (const name of [undefined, null, 42, { name: 'get_state' }]) {
      const outcome = await runTool(createTestHost(), name as unknown as string, {}, 'script')
      expect(outcome).toEqual({ ok: false, error: expect.stringContaining('takes the name of a tool, as text') })
    }
    stop()
    // The window lists the call like any other, under a name it can write.
    expect(seen).toHaveLength(4)
    for (const activity of seen) expect(typeof activity.tool).toBe('string')
  })

  it('says the app is still opening while there is no host', async () => {
    const run = vi.spyOn(tool('set_theme'), 'run')
    const outcome = await runTool(null, 'set_theme', { theme: 'paper' }, 'script')
    expect(outcome).toEqual({ ok: false, error: 'Ambient Town is still opening. Try again in a moment.' })
    expect(run).not.toHaveBeenCalled()
  })

  it('refuses an argument of the wrong type without running the tool', async () => {
    const host = createTestHost()
    const outcome = await runTool(host, 'set_layout', { shortcutsOpen: 'yes' }, 'script')
    expect(outcome.ok).toBe(false)
    if (outcome.ok) return
    expect(outcome.error).toMatch(/^Those arguments do not fit set_layout: shortcutsOpen /)
    expect(host.page.shortcutsOpen).toBe(false)
  })

  it('refuses a call that leaves a required argument out', async () => {
    const host = createTestHost()
    const outcome = await runTool(host, 'set_theme', {}, 'script')
    expect(outcome).toEqual({ ok: false, error: 'Those arguments do not fit set_theme: theme is required.' })
    expect(host.page.scheme).toBe('graphite')
  })

  it('refuses a value that is not one of the choices, and names the choices', async () => {
    const host = createTestHost()
    const outcome = await runTool(host, 'set_theme', { theme: 'pink' }, 'script')
    expect(outcome.ok).toBe(false)
    if (outcome.ok) return
    expect(outcome.error).toContain('do not fit set_theme')
    for (const scheme of ['graphite', 'paper', 'water', 'dusk', 'mist', 'pink']) expect(outcome.error).toContain(scheme)
    expect(host.page.scheme).toBe('graphite')
  })

  it('refuses an argument the tool does not have', async () => {
    const host = createTestHost()
    const outcome = await runTool(host, 'set_theme', { theme: 'paper', loud: true }, 'script')
    expect(outcome.ok).toBe(false)
    if (outcome.ok) return
    expect(outcome.error).toContain('loud')
    expect(host.page.scheme).toBe('graphite')
  })

  it('refuses arguments that are not an object', async () => {
    const outcome = await runTool(createTestHost(), 'set_theme', 'paper', 'script')
    expect(outcome.ok).toBe(false)
    if (outcome.ok) return
    expect(outcome.error).toContain('do not fit set_theme')
  })

  it('refuses a tool that needs audio while there is no engine, without running it', async () => {
    const host = createTestHost()
    expect(tool('seek').needsAudio).toBe(true)
    const run = vi.spyOn(tool('seek'), 'run')
    const outcome = await runTool(host, 'seek', { positionSec: 4 }, 'script')
    expect(outcome).toEqual({ ok: false, error: AUDIO_OFF })
    expect(run).not.toHaveBeenCalled()
    expect(host.page.playheadSec).toBe(0)
  })

  it('checks the arguments before it asks for audio', async () => {
    const outcome = await runTool(createTestHost(), 'seek', {}, 'script')
    expect(outcome).toEqual({ ok: false, error: 'Those arguments do not fit seek: positionSec is required.' })
  })

  it('runs a tool that needs audio once the host has an engine', async () => {
    const host = createTestHost()
    host.attach(engine)
    const outcome = await runTool(host, 'seek', { positionSec: 4 }, 'script')
    expect(outcome.ok).toBe(true)
    expect(host.page.playheadSec).toBe(4)
  })

  it("hands back a tool's refusal as it was worded", async () => {
    vi.spyOn(tool('save_now'), 'run').mockImplementation(() => fail('Not now: the page is busy.'))
    const outcome = await runTool(createTestHost(), 'save_now', {}, 'script')
    expect(outcome).toEqual({ ok: false, error: 'Not now: the page is busy.' })
  })

  it('reports a tool that breaks as a failure and never throws', async () => {
    const logged = vi.spyOn(console, 'error').mockImplementation(() => {})
    const host = createTestHost()
    host.setScheme = () => {
      throw new Error('the page fell over')
    }
    const outcome = await runTool(host, 'set_theme', { theme: 'water' }, 'script')
    expect(outcome).toEqual({ ok: false, error: 'set_theme failed: the page fell over' })
    expect(logged).toHaveBeenCalledTimes(1)
  })

  it('reports a rejected promise and a thrown value that is no Error the same way', async () => {
    vi.spyOn(console, 'error').mockImplementation(() => {})
    const run = vi.spyOn(tool('save_now'), 'run')
    run.mockImplementationOnce(() => Promise.reject(new Error('storage went away')))
    expect(await runTool(createTestHost(), 'save_now', {}, 'script')).toEqual({
      ok: false,
      error: 'save_now failed: storage went away',
    })
    run.mockImplementationOnce(() => {
      throw 'a bare string'
    })
    expect(await runTool(createTestHost(), 'save_now', {}, 'script')).toEqual({
      ok: false,
      error: 'save_now failed: a bare string',
    })
  })

  it('hands results back as plain JSON', async () => {
    vi.spyOn(tool('save_now'), 'run').mockImplementation(() => ({
      peakDb: -Infinity,
      ratio: NaN,
      left: undefined,
      at: [1, undefined, 3],
    }))
    const outcome = await runTool(createTestHost(), 'save_now', {}, 'script')
    expect(outcome).toEqual({
      ok: true,
      result: { peakDb: null, ratio: null, at: [1, null, 3] },
    })
    if (outcome.ok) expect(JSON.parse(JSON.stringify(outcome.result))).toEqual(outcome.result)
  })

  it('answers null for a tool that returns nothing', async () => {
    vi.spyOn(tool('save_now'), 'run').mockImplementation(() => undefined)
    expect(await runTool(createTestHost(), 'save_now', {}, 'script')).toEqual({ ok: true, result: null })
  })
})

describe('onToolActivity', () => {
  function listen() {
    const heard: ToolActivity[] = []
    const stop = onToolActivity((activity) => heard.push(activity))
    return { heard, stop }
  }

  it('tells a listener of every call: who asked, the tool, its arguments and what came of it', async () => {
    const { heard, stop } = listen()
    const host = createTestHost()
    const before = Date.now()
    const outcome = await runTool(host, 'set_theme', { theme: 'water' }, 'webmcp')
    stop()
    expect(heard).toHaveLength(1)
    expect(heard[0]).toMatchObject({
      caller: 'webmcp',
      tool: 'set_theme',
      title: tool('set_theme').title,
      arguments: { theme: 'water' },
      outcome: { ok: true, result: { theme: 'water' } },
    })
    expect(heard[0].outcome).toBe(outcome)
    expect(heard[0].at).toBeGreaterThanOrEqual(before)
    expect(heard[0].at).toBeLessThanOrEqual(Date.now())
  })

  it('says which undo steps a call left in the history, and nothing for a call that left none', async () => {
    const { heard, stop } = listen()
    const host = createTestHost()
    const strokes = [{ soundId: FACTORY_SAMPLES[0].id, startSec: 0 }]
    await runTool(host, 'add_strokes', { strokes }, 'window')
    await runTool(host, 'add_strokes', { strokes: [{ ...strokes[0], startSec: 16 }] }, 'window')
    await runTool(host, 'set_theme', { theme: 'water' }, 'window')
    await runTool(host, 'undo', {}, 'window')
    await runTool(null, 'get_state', {}, 'window')
    stop()

    const [first, second, theme, undo, early] = heard
    expect(first.steps).toHaveLength(1)
    expect(second.steps).toHaveLength(1)
    expect(second.steps![0]).toBeGreaterThan(first.steps![0])
    // What the header's undo would take back, oldest first: only the first is left after the undo.
    expect(host.arrangement.undoSteps).toEqual(first.steps)
    for (const none of [theme, undo, early]) expect('steps' in none).toBe(false)
  })

  it('names the caller of each call, whichever of the three it was', async () => {
    const { heard, stop } = listen()
    const host = createTestHost()
    await runTool(host, 'get_state', {}, 'window')
    await runTool(host, 'get_state', {}, 'webmcp')
    await runTool(host, 'get_state', {}, 'script')
    stop()
    expect(heard.map((activity) => activity.caller)).toEqual(['window', 'webmcp', 'script'])
  })

  it('numbers the calls in the order they finished', async () => {
    const { heard, stop } = listen()
    const host = createTestHost()
    await runTool(host, 'get_state', {}, 'script')
    await runTool(host, 'get_guide', {}, 'script')
    await runTool(host, 'get_state', {}, 'script')
    stop()
    const ids = heard.map((activity) => activity.id)
    expect(ids[1]).toBeGreaterThan(ids[0])
    expect(ids[2]).toBeGreaterThan(ids[1])
    expect(new Set(ids).size).toBe(3)
  })

  it('reports the calls that were refused too', async () => {
    const { heard, stop } = listen()
    const host = createTestHost()
    await runTool(host, 'set_theme', { theme: 'pink' }, 'script')
    await runTool(host, 'seek', { positionSec: 1 }, 'window')
    await runTool(host, 'not_a_tool', { any: 'thing' }, 'webmcp')
    await runTool(null, 'get_state', {}, 'script')
    stop()
    expect(heard.map((activity) => activity.outcome.ok)).toEqual([false, false, false, false])
    expect(heard[0]).toMatchObject({ tool: 'set_theme', arguments: { theme: 'pink' } })
    expect(heard[1]).toMatchObject({ tool: 'seek', outcome: { ok: false, error: AUDIO_OFF } })
    // A tool that does not exist has no title of its own: its name stands in.
    expect(heard[2]).toMatchObject({ tool: 'not_a_tool', title: 'not_a_tool', arguments: { any: 'thing' } })
    expect(heard[3]).toMatchObject({ tool: 'get_state', title: tool('get_state').title })
  })

  it('reports a call made without arguments as one with none', async () => {
    const { heard, stop } = listen()
    await runTool(createTestHost(), 'get_state', undefined, 'script')
    stop()
    expect(heard[0].arguments).toEqual({})
  })

  it('tells every listener, and stops telling one that unsubscribed', async () => {
    const first = vi.fn()
    const second = vi.fn()
    const stopFirst = onToolActivity(first)
    const stopSecond = onToolActivity(second)
    const host = createTestHost()

    await runTool(host, 'get_state', {}, 'script')
    expect(first).toHaveBeenCalledTimes(1)
    expect(second).toHaveBeenCalledTimes(1)

    stopFirst()
    await runTool(host, 'get_state', {}, 'script')
    expect(first).toHaveBeenCalledTimes(1)
    expect(second).toHaveBeenCalledTimes(2)

    stopSecond()
    await runTool(host, 'get_state', {}, 'script')
    expect(first).toHaveBeenCalledTimes(1)
    expect(second).toHaveBeenCalledTimes(2)
  })

  it('lets a listener unsubscribe from inside its own call', async () => {
    const heard: string[] = []
    const stop = onToolActivity((activity) => {
      heard.push(activity.tool)
      stop()
    })
    const other = vi.fn()
    const stopOther = onToolActivity(other)
    const host = createTestHost()
    await runTool(host, 'get_state', {}, 'script')
    await runTool(host, 'get_guide', {}, 'script')
    stopOther()
    expect(heard).toEqual(['get_state'])
    expect(other).toHaveBeenCalledTimes(2)
  })
})

describe('toolDefinitions', () => {
  const definitions = toolDefinitions()

  it('has one definition per tool, in the same order', () => {
    expect(definitions).toHaveLength(AGENT_TOOLS.length)
    expect(definitions.map((definition) => definition.name)).toEqual(AGENT_TOOLS.map((entry) => entry.name))
  })

  it('gives every tool a unique snake_case name', () => {
    const names = definitions.map((definition) => definition.name)
    expect(new Set(names).size).toBe(names.length)
    for (const name of names) expect(name).toMatch(/^[a-z]+(_[a-z]+)*$/)
  })

  it('describes every tool', () => {
    for (const definition of definitions) {
      expect(definition.description.trim(), definition.name).not.toBe('')
    }
  })

  it('takes an object of named arguments for every tool', () => {
    for (const definition of definitions) {
      const schema = definition.input_schema
      expect(schema.type, definition.name).toBe('object')
      expect(schema.properties, definition.name).toBeTypeOf('object')
      const properties = Object.keys(schema.properties ?? {})
      for (const required of schema.required ?? []) {
        expect(properties, `${definition.name} requires ${required}`).toContain(required)
      }
    }
  })

  it('carries only what a tool-use API takes', () => {
    for (const definition of definitions) {
      expect(Object.keys(definition).sort()).toEqual(['description', 'input_schema', 'name'])
    }
  })
})
