// What an agent tool is. A tool does one thing the person can do in the app,
// through the same function the control for it calls, so the effect shows on
// screen, is saved and (on the timeline) undone like the person's own. The
// same tools serve the agent window, WebMCP, `window.ambientLive` and the
// local bridge an outside agent comes in over.

import type { JsonSchema } from '@kieranklaassen/live-mix'

import type { AgentHost } from './host'

/** The parts of the app, in the order a person would learn it; `TOOL_AREAS` has the label of each. */
export const TOOL_AREA_IDS = [
  'session',
  'transport',
  'sounds',
  'making',
  'patches',
  'strokes',
  'mix',
  'devices',
  'playing',
  'performing',
  'input',
] as const

/** The part of the app a tool works on; the coverage matrix groups by it. */
export type ToolArea = (typeof TOOL_AREA_IDS)[number]

export interface AgentTool {
  /** snake_case, unique: what the model and WebMCP call. */
  name: string
  /** A few words, for lists a person reads. */
  title: string
  /** What it does, when to use it and what comes back, for the model. */
  description: string
  area: ToolArea
  /** JSON Schema of the arguments: always an object. */
  input: JsonSchema
  /** Changes nothing: safe to call at any time. */
  readOnly?: boolean
  /** Cannot be taken back with undo (deleting from the library, clearing the field is undoable and is not this). */
  consequential?: boolean
  /** Needs the audio engine: until audio has started the call fails and says so. */
  needsAudio?: boolean
  // Arguments are checked against `input` before `run` sees them, so each tool types its own.
  run: (args: any, host: AgentHost, context: ToolContext) => unknown
}

/**
 * Who asked for a tool call. `station` is another station of the account, in
 * control mode: what was pressed there, or what an agent there asked for, run
 * here because this station is the one that plays.
 */
export type ToolCaller = 'window' | 'webmcp' | 'script' | 'bridge' | 'station'

/** What a tool is told about the call it is running. */
export interface ToolContext {
  caller: ToolCaller
  /**
   * The agent as the person knows it ("Claude Code"), when it said who it is:
   * over the bridge. For a call from a station, that station's name.
   */
  agent: string | null
}

/** The agent behind a call, in words for the person. */
export function agentName(context: ToolContext): string {
  return context.agent ?? (context.caller === 'window' ? 'The agent' : 'An outside agent')
}

/** A failure the caller can act on: the message says what was wrong and what to do instead. */
export class ToolError extends Error {
  constructor(message: string) {
    super(message)
    this.name = 'ToolError'
  }
}

export function fail(message: string): never {
  throw new ToolError(message)
}

/** What a tool call came to. Results are plain JSON. */
export type ToolOutcome = { ok: true; result: unknown } | { ok: false; error: string }

/**
 * Sound a result carries for the model, under the key `audioContent` of a
 * result that is an object: an MCP audio content block, base64 bytes and
 * their type. The bridge sends it as that block beside the rest of the
 * result as text (bridge/mcp.mjs). Nothing else reads it.
 */
export interface AudioContent {
  type: 'audio'
  data: string
  mimeType: string
}

export const AUDIO_CONTENT = 'audioContent'

function audioContentOf(result: unknown): AudioContent | null {
  if (typeof result !== 'object' || result === null || Array.isArray(result)) return null
  const content = (result as Record<string, unknown>)[AUDIO_CONTENT] as Partial<AudioContent> | undefined
  return content?.type === 'audio' && typeof content.data === 'string' && typeof content.mimeType === 'string'
    ? (content as AudioContent)
    : null
}

/**
 * The outcome with the bytes of any sound it carries taken out and their
 * count put in their place: what the agent pane keeps of a call, which it
 * shows as text and need not hold megabytes for.
 */
export function withoutAudioBytes(outcome: ToolOutcome): ToolOutcome {
  if (!outcome.ok) return outcome
  const content = audioContentOf(outcome.result)
  if (!content) return outcome
  const { data, ...rest } = content
  // Base64 holds three bytes in every four characters, less the padding at its end.
  const bytes = Math.floor((data.length * 3) / 4) - (data.endsWith('==') ? 2 : data.endsWith('=') ? 1 : 0)
  return { ok: true, result: { ...(outcome.result as Record<string, unknown>), [AUDIO_CONTENT]: { ...rest, bytes } } }
}

// Schema shorthand ----------------------------------------------------------------

export function object(
  properties: Record<string, JsonSchema>,
  required: readonly string[] = [],
): JsonSchema {
  return { type: 'object', properties, required, additionalProperties: false }
}

export const NO_ARGUMENTS: JsonSchema = object({})

export function string(description: string, extra: Partial<JsonSchema> = {}): JsonSchema {
  return { type: 'string', description, ...extra }
}

export function number(description: string, extra: Partial<JsonSchema> = {}): JsonSchema {
  return { type: 'number', description, ...extra }
}

export function integer(description: string, extra: Partial<JsonSchema> = {}): JsonSchema {
  return { type: 'integer', description, ...extra }
}

export function boolean(description: string): JsonSchema {
  return { type: 'boolean', description }
}

export function choice(description: string, values: readonly (string | number)[]): JsonSchema {
  return { type: typeof values[0] === 'number' ? 'number' : 'string', description, enum: values }
}

export function list(description: string, items: JsonSchema, extra: Partial<JsonSchema> = {}): JsonSchema {
  return { type: 'array', description, items, ...extra }
}

/** Two decimals: what a result carries for seconds and levels, so a model is not handed float noise. */
export function round(value: number, places = 3): number {
  const scale = 10 ** places
  return Math.round(value * scale) / scale
}
