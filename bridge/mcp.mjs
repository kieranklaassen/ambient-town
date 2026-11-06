// The Model Context Protocol, as much of it as an agent needs to use the app's
// tools: initialize, ping, tools/list and tools/call, as JSON-RPC messages in
// and out. It knows nothing of HTTP or stdio; the bridge (server.mjs) and the
// stdio server (stdio-server.mjs) each put a transport around it, and a
// `backend` says what the tools are and runs them.

/** The protocol versions this speaks, newest first. */
export const PROTOCOL_VERSIONS = ['2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05']

/** The one answered to a client that asks for a version not in the list. */
export const DEFAULT_PROTOCOL_VERSION = '2025-06-18'

/** What a tool call is told when there is no page to run it. */
export const NOT_OPEN =
  'Ambient Town is not open. Start the desktop app, or run "npm run bridge" in the ambient-live folder and open the app with Settings, Outside agent switched on.'

/** A JSON-RPC error response. */
export function rpcError(id, code, message) {
  return { jsonrpc: '2.0', id: id ?? null, error: { code, message } }
}

const isObject = (value) => typeof value === 'object' && value !== null && !Array.isArray(value)
const isId = (value) => typeof value === 'string' || typeof value === 'number'
const messageOf = (error) => (error instanceof Error ? error.message : String(error))

/** A tool as an agent is shown it: the fields MCP names and nothing else the page may have sent. */
function listed({ name, title, description, inputSchema, annotations }) {
  return {
    name,
    ...(title === undefined ? {} : { title }),
    description,
    inputSchema,
    ...(annotations === undefined ? {} : { annotations }),
  }
}

/**
 * The key under which a tool's result carries a sound for the model to hear
 * (`AUDIO_CONTENT` in app/frontend/agent/tool.ts): an MCP audio block, its
 * bytes in base64.
 */
export const AUDIO_CONTENT = 'audioContent'

/** The result's sound, when it carries one MCP can send as audio. */
function audioOf(result) {
  const audio = isObject(result) ? result[AUDIO_CONTENT] : undefined
  return isObject(audio) &&
    audio.type === 'audio' &&
    typeof audio.data === 'string' &&
    audio.data.length > 0 &&
    typeof audio.mimeType === 'string' &&
    audio.mimeType.startsWith('audio/')
    ? { type: 'audio', data: audio.data, mimeType: audio.mimeType }
    : null
}

/**
 * A tool's outcome as the model reads it. A refusal is a result too, not a
 * protocol error. A result that carries a sound comes as two blocks: the rest
 * of it as text, then the sound as MCP's own audio block, so a client that
 * passes audio on gives the model the bytes and not a string of them.
 */
function toolResult(outcome) {
  if (!outcome?.ok) {
    const text = typeof outcome?.error === 'string' ? outcome.error : 'The tool failed without saying why.'
    return { content: [{ type: 'text', text }], isError: true }
  }
  const { result } = outcome
  const audio = audioOf(result)
  if (audio) {
    const { [AUDIO_CONTENT]: _sound, ...rest } = result
    return { content: [{ type: 'text', text: JSON.stringify(rest, null, 1) }, audio], isError: false }
  }
  // `JSON.stringify(undefined)` is not a string; a tool with nothing to say still answers.
  const text = typeof result === 'string' ? result : (JSON.stringify(result, null, 1) ?? 'null')
  return { content: [{ type: 'text', text }], isError: false }
}

/**
 * The MCP layer over `backend`:
 *
 *   tools()                              the tools, or a promise of them
 *   instructions()                       how to use them, or undefined
 *   call(name, args, context)            { ok: true, result } or { ok: false, error }
 *   onInitialize?(clientInfo, context)   may return a session id for the client
 *
 * `handle(message, context)` takes one parsed JSON-RPC message and resolves
 * its response, or null when the message was a notification and gets none.
 * `context` is the transport's own object, `{ sessionId?, clientName? }`, and
 * is passed to the backend as it is. The one thing `handle` writes to it: after
 * an `initialize` for which the backend made a session, `context.sessionId` is
 * that session, which is how an HTTP transport learns what to send as
 * Mcp-Session-Id without the response carrying anything that is not JSON-RPC.
 */
export function createMcp({ backend, version = '1' }) {
  async function initialize(params, context) {
    const sessionId = backend.onInitialize?.(isObject(params.clientInfo) ? params.clientInfo : {}, context)
    if (typeof sessionId === 'string') context.sessionId = sessionId
    const instructions = backend.instructions()
    return {
      protocolVersion: PROTOCOL_VERSIONS.includes(params.protocolVersion)
        ? params.protocolVersion
        : DEFAULT_PROTOCOL_VERSION,
      capabilities: { tools: { listChanged: false } },
      serverInfo: { name: 'ambient-live', title: 'Ambient Town', version },
      ...(typeof instructions === 'string' && instructions.length > 0 ? { instructions } : {}),
    }
  }

  async function call(params, context) {
    try {
      // No arguments are an empty object. Anything else that is not an object is refused: run
      // with {} in its place, a tool would do what it does by default and say it went well.
      const args = params.arguments ?? {}
      if (!isObject(args)) {
        return toolResult({
          ok: false,
          error:
            'The arguments of a tool call are a JSON object, and these were not one. Send the object itself, not its JSON as text: "arguments": {"bpm": 90}.',
        })
      }
      return toolResult(await backend.call(params.name, args, context))
    } catch (error) {
      // The model should read why, so this is a result and not a JSON-RPC error.
      return toolResult({ ok: false, error: messageOf(error) })
    }
  }

  async function handle(message, context = {}) {
    if (!isObject(message) || message.jsonrpc !== '2.0') return rpcError(null, -32600, 'Invalid Request')
    const { id, method } = message
    if (typeof method !== 'string') {
      // A response to something this server asked. It asks nothing, so there is nothing to do with one.
      if (isId(id) && ('result' in message || 'error' in message)) return null
      return rpcError(isId(id) ? id : null, -32600, 'Invalid Request')
    }
    // Notifications (`notifications/initialized`, `notifications/cancelled`) are never answered.
    if (id === undefined) return null
    if (!isId(id)) return rpcError(null, -32600, 'Invalid Request')
    const params = isObject(message.params) ? message.params : {}
    const answer = (result) => ({ jsonrpc: '2.0', id, result })
    try {
      switch (method) {
        case 'initialize':
          return answer(await initialize(params, context))
        case 'ping':
          return answer({})
        case 'tools/list':
          return answer({ tools: (await backend.tools()).map(listed) })
        case 'tools/call':
          if (typeof params.name !== 'string') return rpcError(id, -32602, 'Invalid params: tools/call needs the name of a tool')
          return answer(await call(params, context))
        default:
          return rpcError(id, -32601, 'Method not found')
      }
    } catch (error) {
      return rpcError(id, -32603, messageOf(error))
    }
  }

  return { handle }
}
