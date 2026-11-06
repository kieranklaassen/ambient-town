// Every tool, called with what its schema allows.
//
// A tool's schema is its promise: arguments that fit it reach the handler, and
// the handler answers or refuses in a sentence the caller can act on. An
// exception a handler did not catch comes back as "<name> failed: ...", which
// is the app breaking, not an answer; and a result that is not plain JSON is
// not what the caller reads: the runner writes it as JSON, where a number that
// is not one turns into null and anything but a plain object into {}. The
// other tests call each tool as it is meant to be called. This one walks all
// of them with the edges of every argument (each enum value, both ends of each
// range, empty and full lists, text that is empty, odd, or as long as allowed)
// on a new piece, before sound is on and with it on, and then on a station in
// control mode, with its main station there and with it gone.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { validateSchema, type JsonSchema } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { ROSTER_WAIT_MS } from '@/station/roster'

import { runTool } from '../run'
import { TEST_ACCOUNT, createTestStations, type TestStations } from '../station-testing'
import { createTestHost, type TestHost } from '../testing'
import { createAudioTestHost, standIn } from '../testing-engine'
import type { AgentTool, ToolOutcome } from '../tool'
import { AGENT_TOOLS } from './index'

/** Devices the walk names, swapped for stand-ins: node cannot load a device module. */
const DEVICE_IDS = ['tape-echo', 'sine']

/**
 * Real ids for the arguments that take one, so a call gets past "there is no
 * such sound" to the rest of its handler. A new piece has no strokes, sketches
 * or scenes to name: those arguments are walked as text that names nothing.
 */
const KNOWN: Record<string, unknown[]> = {
  soundId: [FACTORY_SAMPLES[0].id, FACTORY_SAMPLES[1].id],
  sourceSoundId: [FACTORY_SAMPLES[0].id],
  deviceId: DEVICE_IDS,
  control: ['macro:perform.energy', 'strip:synth:level', 'action:ui:transport-loop'],
  key: ['q'],
  names: [['get_state']],
}

/** A tool is cut off after this long: none waits for anything on a new piece. */
const TIME_LIMIT_MS = 20_000

/** The time that passes, and a wait in it, kept from before a test puts a clock of its own in their place. */
const timeNow = Date.now
const inTime = setTimeout

/**
 * How many of a tool's inputs are run. Most answer in a millisecond; one that
 * renders audio to make or measure a sound takes up to a second each, and a
 * few inputs are what it gets.
 */
const MOST = 48
const FEW: Record<string, number> = { generate_sound: 3, measure_patch: 6, save_preset: 6, save_chain: 6 }

const fits = (schema: JsonSchema, value: unknown) => validateSchema(schema, value).length === 0

/** Values at the edges of what a property's schema allows. */
function edges(schema: JsonSchema, name: string, depth: number): unknown[] {
  const out: unknown[] = [...(KNOWN[name] ?? [])]
  if (schema.enum) return [...out.filter((value) => fits(schema, value)), ...schema.enum]
  if (schema.const !== undefined) return [schema.const]
  // One of several shapes: the edges of each.
  if (schema.anyOf) return schema.anyOf.flatMap((option) => edges(option, name, depth)).filter((value) => fits(schema, value))
  for (const type of Array.isArray(schema.type) ? schema.type : [schema.type]) {
    if (type === 'null') out.push(null)
    if (type === 'boolean') out.push(true, false)
    if (type === 'string') {
      const longest = schema.maxLength ?? 400
      out.push('nope', '', ' ', '0', 'ünï 🎹 "q" <b>', '__proto__', 'constructor', 'x'.repeat(longest))
      if (schema.minLength) out.push('y'.repeat(schema.minLength))
    }
    if (type === 'number' || type === 'integer') {
      const step = type === 'integer' ? 1 : 1e-6
      const low = schema.minimum ?? (schema.exclusiveMinimum !== undefined ? schema.exclusiveMinimum + step : undefined)
      const high = schema.maximum ?? (schema.exclusiveMaximum !== undefined ? schema.exclusiveMaximum - step : undefined)
      out.push(1, 0, -1, 2)
      if (low !== undefined) out.push(low)
      if (high !== undefined) out.push(high)
      if (low === undefined) out.push(-1e9)
      if (high === undefined) out.push(1e9, type === 'integer' ? Number.MAX_SAFE_INTEGER : Number.MAX_VALUE)
      if (type === 'number') out.push(0.5, 1e-9, 0.1 + 0.2)
    }
    if (type === 'array') {
      const items = schema.items ? edges(schema.items, name, depth + 1) : [1]
      const fewest = Math.max(1, schema.minItems ?? 0)
      const most = Math.min(schema.maxItems ?? 3, 40)
      for (const item of items.slice(0, depth > 0 ? 3 : 8)) out.push(Array(fewest).fill(item))
      out.push([], Array(most).fill(items[0]), items.slice(0, most))
    }
    if (type === 'object') out.push(...inputsFor(schema, depth + 1))
  }
  const seen = new Set<string>()
  return out.filter((value) => {
    const key = JSON.stringify(value)
    if (seen.has(key) || !fits(schema, value)) return false
    seen.add(key)
    return true
  })
}

/**
 * Objects that fit a schema: what is required and no more, everything at
 * once, and each property at each of its edges beside what is required.
 */
function inputsFor(schema: JsonSchema, depth = 0): Record<string, unknown>[] {
  const properties = Object.entries(schema.properties ?? {})
  const values = new Map(properties.map(([name, property]) => [name, edges(property, name, depth)]))
  const required: Record<string, unknown> = {}
  for (const name of schema.required ?? []) required[name] = values.get(name)?.[0]
  const all = (pick: (edge: unknown[]) => unknown) =>
    Object.fromEntries([...values].filter(([, edge]) => edge.length > 0).map(([name, edge]) => [name, pick(edge)]))
  const out: Record<string, unknown>[] = [required, all((edge) => edge[0]), all((edge) => edge[edge.length - 1])]
  // Each edge in turn, a round at a time, so a cut list still has some of every property.
  const longest = Math.max(0, ...[...values.values()].map((edge) => edge.length))
  for (let round = 0; round < (depth > 0 ? Math.min(longest, 4) : longest); round += 1) {
    for (const [name, edge] of values) {
      if (round < edge.length) out.push({ ...required, [name]: edge[round] })
    }
  }
  const seen = new Set<string>()
  return out.filter((value) => {
    const key = JSON.stringify(value)
    if (seen.has(key) || !fits(schema, value)) return false
    seen.add(key)
    return true
  })
}

/** Where a result stops being plain JSON, or null when it is that all the way down. */
function notPlainJson(value: unknown, path = 'result'): string | null {
  if (value === null || typeof value === 'string' || typeof value === 'boolean') return null
  if (typeof value === 'number') return Number.isFinite(value) ? null : `${path} is ${value}`
  if (Array.isArray(value)) {
    for (let index = 0; index < value.length; index += 1) {
      const found = notPlainJson(value[index], `${path}[${index}]`)
      if (found) return found
    }
    return null
  }
  if (typeof value === 'object') {
    const kind: unknown = Object.getPrototypeOf(value)
    if (kind !== Object.prototype && kind !== null) return `${path} is not a plain object`
    for (const [key, child] of Object.entries(value)) {
      // A property left undefined is left out when the result is written: that is plain enough.
      const found = child === undefined ? null : notPlainJson(child, `${path}.${key}`)
      if (found) return found
    }
    return null
  }
  return `${path} is ${typeof value}`
}

async function within<T>(work: Promise<T>, ms: number): Promise<T | 'late'> {
  let timer: ReturnType<typeof setTimeout> | undefined
  const late = new Promise<'late'>((resolve) => {
    timer = setTimeout(() => resolve('late'), ms)
  })
  try {
    return await Promise.race([work, late])
  } finally {
    clearTimeout(timer)
  }
}

/** How a walk differs from the plain one. */
interface WalkOptions {
  /** Waits for the answer to a call with `input` where waiting takes more than time passing: under a clock the test moves. */
  answered?: (work: Promise<ToolOutcome>, input: Record<string, unknown>) => Promise<ToolOutcome | 'late'>
  /** What else is wrong with an answer: a sentence, or null. */
  also?: (tool: AgentTool, said: string) => string | null
}

/** Runs every tool with every input on a host of its own; what comes back is what went wrong. */
async function walk(tools: readonly AgentTool[], newHost: () => Promise<TestHost>, options: WalkOptions = {}) {
  const answered = options.answered ?? ((work: Promise<ToolOutcome>) => within(work, TIME_LIMIT_MS))
  const faults: string[] = []
  let calls = 0
  for (const tool of tools) {
    // What the handler itself hands back, before the runner writes it as JSON.
    const handler = vi.spyOn(tool, 'run')
    for (const input of inputsFor(tool.input).slice(0, FEW[tool.name] ?? MOST)) {
      const host = await newHost()
      const said = `${tool.name} ${JSON.stringify(input).slice(0, 300)}`
      calls += 1
      handler.mockClear()
      // runTool never throws: one that does fails the test by itself.
      const outcome = await answered(runTool(host, tool.name, input, 'script'), input)
      const more = outcome === 'late' ? null : options.also?.(tool, outcome.ok ? JSON.stringify(outcome.result) : outcome.error)
      if (more) faults.push(`${said}: ${more}`)
      if (outcome === 'late') {
        faults.push(`${said}: did not come back in ${TIME_LIMIT_MS / 1000} s`)
      } else if (!outcome.ok) {
        if (outcome.error.startsWith(`${tool.name} failed:`)) faults.push(`${said}: ${outcome.error}`)
        else if (outcome.error.trim().length < 12) faults.push(`${said}: refused with no more than "${outcome.error}"`)
      } else {
        const handed: unknown = await handler.mock.results[0]?.value
        const found = handed === undefined ? null : notPlainJson(handed)
        if (found) faults.push(`${said}: ${found}`)
      }
    }
    handler.mockRestore()
  }
  return { faults, calls }
}

describe('every tool, with any arguments its schema allows', () => {
  afterEach(() => {
    vi.restoreAllMocks()
  })

  it('makes inputs that fit, a fair number of them, for every tool', () => {
    for (const tool of AGENT_TOOLS) {
      const inputs = inputsFor(tool.input)
      expect(inputs.length, tool.name).toBeGreaterThan(0)
      for (const input of inputs) expect(validateSchema(tool.input, input), tool.name).toEqual([])
      // A tool that takes arguments is called with more than nothing.
      if (Object.keys(tool.input.properties ?? {}).length > 0) expect(inputs.length, tool.name).toBeGreaterThan(1)
    }
  })

  it('answers or refuses in a sentence before sound is on, and never throws', async () => {
    // start_audio waits six seconds for an engine that is not coming here: session.test.ts has that wait.
    const tools = AGENT_TOOLS.filter((tool) => tool.name !== 'start_audio')
    const { faults, calls } = await walk(tools, async () => createTestHost())
    expect(faults).toEqual([])
    expect(calls).toBeGreaterThan(tools.length * 5)
  }, 240_000)

  it('does the same with sound on', async () => {
    // The engine says on the console that it could not fetch a device's module, once for each
    // call that puts one on a channel or picks a vibe: node has none to fetch, and the call is
    // answered all the same.
    vi.spyOn(console, 'error').mockImplementation(() => {})
    vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { faults, calls } = await walk(AGENT_TOOLS, async () => {
      // listen waits for the sound to come in, which a stand-in context never sends: its ears hear a silence at once.
      const { host, engine, context } = await createAudioTestHost({ silentEars: true })
      for (const id of DEVICE_IDS) standIn(engine, context, id)
      return host
    })
    expect(faults).toEqual([])
    expect(calls).toBeGreaterThan(AGENT_TOOLS.length * 5)
  }, 480_000)
})

// A remote has no engine and its piece is the main station's: each tool is
// sent to the main station, run here, or refused (`station-routes.ts`). The
// stations are whole ones on the line the tests keep in memory, under a clock
// the test moves, so a call's way over the line and every wait on it take no
// time here.
describe('every tool on a station in control mode', () => {
  let stations: TestStations | null = null

  const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

  afterEach(() => {
    stations?.close()
    stations = null
    vi.restoreAllMocks()
    vi.useRealTimers()
    vi.unstubAllGlobals()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  /** A remote of a main station whose engine is the real one, on a pair of stations of its own; with `gone` its main station has left. */
  async function remote(gone: boolean): Promise<TestHost> {
    stations?.close()
    // The engine is made in real time: it reads its modules from the disk.
    vi.useRealTimers()
    const { host, engine, context } = await createAudioTestHost({ account: TEST_ACCOUNT })
    for (const id of DEVICE_IDS) standIn(engine, context, id)
    vi.useFakeTimers()
    stations = createTestStations()
    stations.open('mac', { name: 'Chrome on Mac', host })
    await settle(ROSTER_WAIT_MS + 600)
    const phone = stations.open('phone', { name: 'iPhone' })
    await settle(ROSTER_WAIT_MS + 600)
    phone.station.choose('control')
    await settle()
    if (gone) {
      stations.line.cut('mac')
      stations.line.gone('mac')
      await settle()
    }
    const { role, follows } = phone.station.snapshot
    if (!follows || role !== (gone ? 'waiting' : 'remote')) throw new Error(`the station did not come to be a remote: ${role}`)
    return phone.host
  }

  /**
   * Moves the clock until the call is answered, for as long as a tool may
   * take. A call that asks to wait for the person (`waitSec`: an account to
   * be connected, here, which a signed-in page waits for) may take that long
   * on top. A tool that renders on the main station takes time of its own,
   * which moving the clock does not give it: with the clock moved all the
   * way, the call is given the limit in time that passes, too.
   */
  async function carried(work: Promise<ToolOutcome>, input: Record<string, unknown>): Promise<ToolOutcome | 'late'> {
    let outcome: ToolOutcome | null = null
    void work.then((value) => {
      outcome = value
    })
    const began = timeNow()
    const limit = TIME_LIMIT_MS + (typeof input.waitSec === 'number' ? input.waitSec * 1000 : 0)
    // In small steps while the line carries it, in long ones for a tool that waits.
    for (let waited = 0; outcome === null && waited < limit; waited += waited < 1000 ? 20 : 500) await settle(waited < 1000 ? 20 : 500)
    while (outcome === null && timeNow() - began < TIME_LIMIT_MS) {
      await new Promise((resolve) => inTime(resolve, 5))
      // The answer still has the line to cross.
      await settle(20)
    }
    return outcome ?? 'late'
  }

  /** The two that hand over every tool's own words, and start_audio itself, which a sentence about it names. */
  const NAMES_IT_ANYWAY = ['get_guide', 'find_tools', 'start_audio']

  /** No answer on a remote tells the agent to start audio: there is none here to start. */
  const toldToStart = (tool: AgentTool, said: string) =>
    said.includes('start_audio') && !NAMES_IT_ANYWAY.includes(tool.name) ? `tells of start_audio: ${said.slice(0, 300)}` : null

  it('answers or refuses in a sentence with its main station there, and tells of no audio to start', async () => {
    vi.stubGlobal('CompressionStream', undefined)
    vi.spyOn(console, 'error').mockImplementation(() => {})
    vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { faults, calls } = await walk(AGENT_TOOLS, () => remote(false), { answered: carried, also: toldToStart })
    expect(faults).toEqual([])
    expect(calls).toBeGreaterThan(AGENT_TOOLS.length * 5)
  }, 480_000)

  it('does the same with its main station gone', async () => {
    vi.stubGlobal('CompressionStream', undefined)
    vi.spyOn(console, 'error').mockImplementation(() => {})
    vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { faults, calls } = await walk(AGENT_TOOLS, () => remote(true), { answered: carried, also: toldToStart })
    expect(faults).toEqual([])
    expect(calls).toBeGreaterThan(AGENT_TOOLS.length * 5)
  }, 480_000)
})
