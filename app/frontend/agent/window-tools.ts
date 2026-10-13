// The tools the agent window's model is handed.
//
// The app has a tool for everything a person can do, and the list grows with
// every control. Sent whole with each message it was a hundred and fifty
// thousand characters, and one tool more than the desktop app would carry
// stopped the agent answering there at all. So the model is handed a fixed
// few outright: what looking, making a sound, painting it and shaping it
// take. Everything else it reaches through two of them. `find_tools` looks a
// tool up by what it does (`tools/finding.ts`) and answers with its
// arguments; `use_tool` runs any tool by name. What the model is sent no
// longer grows with the app, and there is still nothing a person can do that
// the agent cannot.
//
// Adding a tool to the app adds nothing here: it is found. A name goes on
// `DIRECT_TOOLS` only when nearly every piece of work needs it, and another
// comes off for it: `window-tools.test.ts` holds the count.
//
// An agent from outside (WebMCP, `window.ambientLive`, the local bridge) is
// handed every tool as before; `use_tool` is the window's alone.

import { validateSchema } from '@kieranklaassen/live-mix'

import type { AgentHost } from './host'
import { runTool, type ToolDefinition } from './run'
import { object, string, type ToolOutcome } from './tool'
import { agentTool } from './tools'

/** The tools the model calls by their own names, in the order it is sent them. */
export const DIRECT_TOOLS: readonly string[] = [
  // Looking.
  'get_state',
  'find_tools',
  'list_sounds',
  'get_sound',
  'list_strokes',
  'get_mix',
  // Its ears: what it checks every change of sound with.
  'listen',
  'get_channel',
  'list_devices',
  'get_device',
  'list_patches',
  'get_patch',
  // Making.
  'create_sound',
  'update_sound',
  'generate_sound',
  'save_preset',
  'save_chain',
  'measure_patch',
  // Painting.
  'add_strokes',
  'update_strokes',
  'remove_strokes',
  'propose_strokes',
  'list_proposals',
  // Shaping.
  'set_sound_mix',
  'add_effect',
  'update_effect',
  'remove_effect',
  'load_preset',
  'load_chain',
  'set_instrument',
  'set_instrument_params',
  // The piece.
  'set_transport',
  'set_tempo',
  'set_length',
  'undo',
]

/** The most the model is ever handed, `use_tool` included: what both servers are sure to carry. */
export const MAX_WINDOW_TOOLS = 40

export const USE_TOOL = 'use_tool'

const USE_TOOL_DEFINITION: ToolDefinition = {
  name: USE_TOOL,
  description:
    'Runs a tool of the app that is not in your own list: one the guide names, or one find_tools found. It does exactly what that tool does and answers with that tool\'s answer; the person sees it happen like any other. Read the tool\'s arguments with find_tools first, unless you have them from earlier in this conversation. Arguments that do not fit are refused, with what the tool takes.',
  input_schema: object(
    {
      name: string('The tool to run, by its name as the guide and find_tools give it: set_vibe.'),
      arguments: {
        type: 'object',
        description: 'The arguments for that tool, as its own JSON Schema asks. Leave out for a tool that takes none.',
      },
    },
    ['name'],
  ),
}

/** What goes to the model with every message: the direct tools, then `use_tool`. The same list every time. */
export function windowTools(): ToolDefinition[] {
  const direct = DIRECT_TOOLS.flatMap((name) => {
    const tool = agentTool(name)
    return tool ? [{ name: tool.name, description: tool.description, input_schema: tool.input }] : []
  })
  return [...direct, USE_TOOL_DEFINITION]
}

/** A call as the model made it. */
interface WindowCall {
  name: string
  arguments: Record<string, unknown>
}

/** What a model sometimes sends for an object: the object as JSON text. */
function asArguments(value: unknown): unknown {
  if (typeof value !== 'string') return value ?? {}
  try {
    return JSON.parse(value)
  } catch {
    return value
  }
}

/**
 * The tool a call of the model's runs, and with what: itself, or for
 * `use_tool` the tool it names. The window shows and counts that one.
 */
export function toolOf(call: WindowCall): WindowCall {
  if (call.name !== USE_TOOL) return call
  const { name, arguments: inner } = call.arguments
  return {
    name: typeof name === 'string' ? name.trim() : '',
    arguments: asArguments(inner) as Record<string, unknown>,
  }
}

/** Runs a call of the window's model against the page. Never throws. */
export async function runWindowCall(host: AgentHost | null, call: WindowCall): Promise<ToolOutcome> {
  const { name, arguments: args } = toolOf(call)
  if (call.name === USE_TOOL && !name) {
    // Shown in the window like any call that came to nothing; the model is told what was missing.
    await runTool(host, USE_TOOL, call.arguments, 'window')
    return {
      ok: false,
      error: 'use_tool takes the name of the tool to run, and its arguments: {"name": "set_vibe", "arguments": {}}.',
    }
  }
  // What the tool is to be given goes under "arguments". A model that wrote it beside the name instead
  // would have the tool run with nothing, and a tool that takes nothing it must be given answers ok
  // to that: a seed "set" that only read the seed. So it is refused, with where the words go.
  const beside = call.name === USE_TOOL ? Object.keys(call.arguments).filter((key) => key !== 'name' && key !== 'arguments') : []
  if (beside.length > 0) {
    await runTool(host, USE_TOOL, call.arguments, 'window')
    // What was rightly under "arguments" stays in the call it is told to make: without it the model's next call would drop it.
    const under: unknown = args
    const given = {
      ...(typeof under === 'object' && under !== null && !Array.isArray(under) ? under : {}),
      ...Object.fromEntries(beside.map((key) => [key, call.arguments[key]])),
    }
    return {
      ok: false,
      error: `use_tool takes the tool's own arguments under "arguments", and was given ${beside.map((key) => `"${key}"`).join(', ')} beside it. Nothing was run. Call it as {"name": "${name}", "arguments": ${JSON.stringify(given)}}.`,
    }
  }
  const outcome = await runTool(host, name, args, 'window')
  if (outcome.ok || call.name !== USE_TOOL) return outcome
  // The model called it without its schema in front of it: a refusal over the arguments comes with the schema.
  const tool = agentTool(name)
  if (!tool || validateSchema(tool.input, args ?? {}).length === 0) return outcome
  return { ok: false, error: `${outcome.error} ${name} takes: ${JSON.stringify(tool.input)}` }
}
