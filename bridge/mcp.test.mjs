import { describe, expect, it } from 'vitest'

import { NOT_OPEN, createMcp } from './mcp.mjs'

const TOOL = {
  name: 'set_tempo',
  title: 'Set tempo',
  description: 'Sets the tempo.',
  inputSchema: { type: 'object', properties: { bpm: { type: 'number' } } },
  annotations: { readOnlyHint: false },
}

function mcpOver(backend = {}) {
  return createMcp({
    version: '7',
    backend: {
      tools: () => [TOOL],
      instructions: () => 'Ask before you delete.',
      call: async (name, args) => ({ ok: true, result: { name, args } }),
      ...backend,
    },
  })
}

const request = (method, params, id = 1) => ({ jsonrpc: '2.0', id, method, ...(params ? { params } : {}) })

describe('initialize', () => {
  const initialize = (protocolVersion) =>
    request('initialize', { protocolVersion, capabilities: {}, clientInfo: { name: 'Claude Code', version: '2' } })

  it('answers with the version the client asked for when it speaks it', async () => {
    for (const version of ['2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05']) {
      const { result } = await mcpOver().handle(initialize(version))
      expect(result.protocolVersion).toBe(version)
    }
  })

  it('answers with its own for a version it does not know', async () => {
    expect((await mcpOver().handle(initialize('1999-01-01'))).result.protocolVersion).toBe('2025-06-18')
    expect((await mcpOver().handle(request('initialize'))).result.protocolVersion).toBe('2025-06-18')
  })

  it('says who it is, that it has tools, and how to use them', async () => {
    expect(await mcpOver().handle(initialize('2025-06-18'))).toEqual({
      jsonrpc: '2.0',
      id: 1,
      result: {
        protocolVersion: '2025-06-18',
        capabilities: { tools: { listChanged: false } },
        serverInfo: { name: 'ambient-live', title: 'Ambient Town', version: '7' },
        instructions: 'Ask before you delete.',
      },
    })
  })

  it('leaves instructions out when there are none', async () => {
    const { result } = await mcpOver({ instructions: () => undefined }).handle(initialize('2025-06-18'))
    expect('instructions' in result).toBe(false)
  })

  it('hands the backend the client and puts the session it makes in the context', async () => {
    const seen = []
    const mcp = mcpOver({
      onInitialize: (clientInfo, context) => {
        seen.push(clientInfo, context.clientName)
        return 'session-1'
      },
    })
    const context = { clientName: 'from a header' }
    const response = await mcp.handle(initialize('2025-06-18'), context)
    expect(seen).toEqual([{ name: 'Claude Code', version: '2' }, 'from a header'])
    expect(context.sessionId).toBe('session-1')
    expect(JSON.stringify(response)).not.toContain('session-1')
  })
})

describe('the other methods', () => {
  it('answers ping with nothing', async () => {
    expect(await mcpOver().handle(request('ping', undefined, 'a'))).toEqual({ jsonrpc: '2.0', id: 'a', result: {} })
  })

  it('lists the tools as the backend gave them, and only what MCP names', async () => {
    const bare = { name: 'stop', description: 'Stops.', inputSchema: { type: 'object' } }
    const mcp = mcpOver({ tools: async () => [{ ...TOOL, run: 'not for the agent' }, bare] })
    expect((await mcp.handle(request('tools/list'))).result).toEqual({ tools: [TOOL, bare] })
  })

  it('returns a tool’s result as text', async () => {
    const mcp = mcpOver()
    const { result } = await mcp.handle(request('tools/call', { name: 'set_tempo', arguments: { bpm: 90 } }))
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify({ name: 'set_tempo', args: { bpm: 90 } }, null, 1) }],
      isError: false,
    })
    const words = mcpOver({ call: async () => ({ ok: true, result: 'Tempo is 90.' }) })
    expect((await words.handle(request('tools/call', { name: 'set_tempo' }))).result.content[0].text).toBe('Tempo is 90.')
    const nothing = mcpOver({ call: async () => ({ ok: true }) })
    expect((await nothing.handle(request('tools/call', { name: 'set_tempo' }))).result.content[0].text).toBe('null')
  })

  it('returns a sound as an audio block after the rest of the result as text', async () => {
    const sound = { type: 'audio', data: 'UklGRg==', mimeType: 'audio/wav' }
    const mcp = mcpOver({ call: async () => ({ ok: true, result: { target: 'master', audio: { bytes: 4 }, audioContent: sound } }) })
    const { result } = await mcp.handle(request('tools/call', { name: 'set_tempo' }))
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify({ target: 'master', audio: { bytes: 4 } }, null, 1) }, sound],
      isError: false,
    })
  })

  it('leaves a sound it cannot send as audio in the text, as the tool gave it', async () => {
    const malformed = [
      { type: 'audio', data: 'UklGRg==', mimeType: 'text/plain' },
      { type: 'audio', data: '', mimeType: 'audio/wav' },
      { type: 'image', data: 'UklGRg==', mimeType: 'audio/wav' },
      { type: 'audio', data: 7, mimeType: 'audio/wav' },
      'UklGRg==',
    ]
    for (const audioContent of malformed) {
      const mcp = mcpOver({ call: async () => ({ ok: true, result: { audioContent } }) })
      const { result } = await mcp.handle(request('tools/call', { name: 'set_tempo' }))
      expect(result).toEqual({ content: [{ type: 'text', text: JSON.stringify({ audioContent }, null, 1) }], isError: false })
    }
  })

  it('passes the arguments and the context to the backend', async () => {
    const seen = []
    const mcp = mcpOver({ call: async (...given) => (seen.push(given), { ok: true, result: 'ok' }) })
    const context = { sessionId: 's', clientName: 'Codex' }
    await mcp.handle(request('tools/call', { name: 'get_arrangement' }), context)
    expect(seen).toEqual([['get_arrangement', {}, context]])
  })

  it('does not run a call whose arguments are not an object as one with none', async () => {
    const seen = []
    const mcp = mcpOver({ call: async (...given) => (seen.push(given), { ok: true, result: 'ok' }) })
    // The object as JSON text, a list, a number: with {} in their place, undo would take a step back and say it went well.
    for (const sent of ['{"steps":3}', [{ steps: 3 }], 3, true]) {
      const { result } = await mcp.handle(request('tools/call', { name: 'undo', arguments: sent }))
      expect(result.isError).toBe(true)
      expect(result.content[0].text).toMatch(/arguments of a tool call are a JSON object/)
    }
    expect(seen).toEqual([])
    // None at all is still an empty object.
    await mcp.handle(request('tools/call', { name: 'undo', arguments: null }))
    expect(seen).toEqual([['undo', {}, {}]])
  })

  it('returns a refusal as an error the model reads', async () => {
    const mcp = mcpOver({ call: async () => ({ ok: false, error: NOT_OPEN }) })
    expect((await mcp.handle(request('tools/call', { name: 'set_tempo' }))).result).toEqual({
      content: [{ type: 'text', text: NOT_OPEN }],
      isError: true,
    })
  })

  it('returns a backend that throws the same way, not as a JSON-RPC error', async () => {
    const mcp = mcpOver({
      call: async () => {
        throw new Error('the page fell over')
      },
    })
    const response = await mcp.handle(request('tools/call', { name: 'set_tempo' }))
    expect(response.error).toBeUndefined()
    expect(response.result).toEqual({ content: [{ type: 'text', text: 'the page fell over' }], isError: true })
  })

  it('refuses a call that names no tool', async () => {
    expect((await mcpOver().handle(request('tools/call', {}))).error.code).toBe(-32602)
  })

  it('does not know other methods', async () => {
    expect(await mcpOver().handle(request('resources/list', undefined, 4))).toEqual({
      jsonrpc: '2.0',
      id: 4,
      error: { code: -32601, message: 'Method not found' },
    })
  })

  it('answers no notification, known or not', async () => {
    const mcp = mcpOver()
    expect(await mcp.handle({ jsonrpc: '2.0', method: 'notifications/initialized' })).toBeNull()
    expect(await mcp.handle({ jsonrpc: '2.0', method: 'notifications/cancelled', params: { requestId: 1 } })).toBeNull()
    expect(await mcp.handle({ jsonrpc: '2.0', method: 'something/else' })).toBeNull()
  })

  it('refuses what is not JSON-RPC 2.0', async () => {
    const mcp = mcpOver()
    for (const message of [null, 'ping', 3, [], {}, { id: 1, method: 'ping' }, { jsonrpc: '2.0', id: 1 }]) {
      expect((await mcp.handle(message)).error.code).toBe(-32600)
    }
    expect((await mcp.handle({ jsonrpc: '2.0', id: 9 })).id).toBe(9)
  })
})
