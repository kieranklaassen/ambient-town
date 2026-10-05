import { createServer } from 'node:http'
import { createInterface } from 'node:readline'
import { PassThrough } from 'node:stream'

import { afterEach, describe, expect, it } from 'vitest'

import { NOT_OPEN } from './mcp.mjs'
import { ensureToken, writeState } from './state.mjs'
import { serveStdio } from './stdio-server.mjs'
import { TOOLS, harness } from './test-helpers.mjs'

const test = harness()
afterEach(() => test.cleanup())

/** The agent's end of a stdio server over streams held in memory. */
function agent(options) {
  const input = new PassThrough()
  const output = new PassThrough()
  const logs = []
  const requests = []
  const done = serveStdio({
    input,
    output,
    log: (line) => logs.push(line),
    fetch: (url, init) => (requests.push({ url, ...init }), fetch(url, init)),
    ...options,
  })
  const lines = createInterface({ input: output })[Symbol.asyncIterator]()
  return {
    logs,
    requests,
    send: (message) => input.write(`${typeof message === 'string' ? message : JSON.stringify(message)}\n`),
    /** The next line the server wrote, parsed. */
    async read() {
      const { value } = await lines.next()
      return JSON.parse(value)
    },
    /** Everything it wrote and has not been read, as text. */
    unread: () => output.read()?.toString() ?? '',
    async end() {
      input.end()
      await done
    },
  }
}

const initialize = {
  jsonrpc: '2.0',
  id: 1,
  method: 'initialize',
  params: { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'Claude Code', version: '2.1' } },
}
const list = { jsonrpc: '2.0', id: 2, method: 'tools/list' }
const call = { jsonrpc: '2.0', id: 3, method: 'tools/call', params: { name: 'set_tempo', arguments: { bpm: 90 } } }

describe('with the bridge running', () => {
  it('passes initialize, tools/list and tools/call through to the page and back', async () => {
    const stateDir = test.tempDir()
    const bridge = await test.bridge({ stateDir })
    const page = await test.page(bridge)
    await page.sayHello(TOOLS, 'Ask before you delete.')
    const stdio = agent({ stateDir })

    stdio.send(initialize)
    expect((await stdio.read()).result).toMatchObject({
      protocolVersion: '2025-06-18',
      serverInfo: { name: 'ambient-live' },
      instructions: 'Ask before you delete.',
    })
    expect(await page.next('agents')).toEqual({ agents: [{ name: 'Claude Code', version: '2.1' }] })

    // A notification is passed on and nothing comes back for it.
    stdio.send({ jsonrpc: '2.0', method: 'notifications/initialized' })
    stdio.send(list)
    expect(await stdio.read()).toEqual({ jsonrpc: '2.0', id: 2, result: { tools: TOOLS } })

    stdio.send(call)
    const request = await page.answerNext(() => ({ ok: true, result: 'Tempo is 90.' }))
    expect(request.params).toEqual({ name: 'set_tempo', arguments: { bpm: 90 }, agent: 'Claude Code' })
    expect(await stdio.read()).toEqual({
      jsonrpc: '2.0',
      id: 3,
      result: { content: [{ type: 'text', text: 'Tempo is 90.' }], isError: false },
    })

    // It shows the token every time, and the session and its name once it has them.
    expect(stdio.requests.map((request) => request.url)).toEqual(Array(4).fill(bridge.mcpUrl))
    expect(stdio.requests[0].headers).toMatchObject({
      Authorization: `Bearer ${bridge.token}`,
      'X-Ambient-Live-Agent': 'Claude Code',
    })
    expect(stdio.requests[0].headers['Mcp-Session-Id']).toBeUndefined()
    expect(stdio.requests[3].headers['Mcp-Session-Id']).toMatch(/^[0-9a-f-]{36}$/)

    // When the agent goes, the bridge and the page hear of it.
    await stdio.end()
    expect(stdio.requests.at(-1).method).toBe('DELETE')
    expect(await page.next('agents')).toEqual({ agents: [] })
    expect(stdio.unread()).toBe('')
  })

  it('answers in the order asked, and reads on while a call waits', async () => {
    const stateDir = test.tempDir()
    const bridge = await test.bridge({ stateDir })
    const page = await test.page(bridge)
    await page.sayHello(TOOLS)
    const stdio = agent({ stateDir })

    stdio.send(call)
    stdio.send(list)
    stdio.send('this is not json')
    const request = await page.next('request')
    // Both later lines were read while the call waits; neither is answered ahead of it.
    await new Promise((resolve) => setTimeout(resolve, 30))
    expect(stdio.unread()).toBe('')
    await page.reply(request.id, { ok: false, error: 'The tempo goes from 20 to 300.' })
    expect((await stdio.read()).result).toEqual({
      content: [{ type: 'text', text: 'The tempo goes from 20 to 300.' }],
      isError: true,
    })
    expect((await stdio.read()).id).toBe(2)
    expect((await stdio.read()).error.code).toBe(-32700)
    await stdio.end()
  })

  it('finds a bridge that came back on another port', async () => {
    const stateDir = test.tempDir()
    const first = await test.bridge({ stateDir })
    const stdio = agent({ stateDir })
    stdio.send(initialize)
    await stdio.read()
    await first.close()
    const second = await test.bridge({ stateDir })
    const page = await test.page(second)
    await page.sayHello(TOOLS)
    stdio.send(call)
    const request = await page.answerNext(() => ({ ok: true, result: 'Still here.' }))
    // The new bridge never saw this agent's initialize; the header says who it is.
    expect(request.params.agent).toBe('Claude Code')
    expect((await stdio.read()).result.content[0].text).toBe('Still here.')
    expect(stdio.requests.at(-1).url).toBe(second.mcpUrl)
    await stdio.end()
  })

  it('is named among the connected agents when it started before the app did', async () => {
    const stateDir = test.tempDir()
    const stdio = agent({ stateDir })
    // The agent starts with the app closed, and is answered here: no bridge hears its initialize.
    stdio.send(initialize)
    await stdio.read()
    const bridge = await test.bridge({ stateDir, pingMs: 10 })
    const page = await test.page(bridge)
    await page.sayHello(TOOLS)
    expect(page.hello.agents).toEqual([])

    stdio.send(call)
    // A call slow enough that the answer's headers leave before the page has answered.
    const request = await page.answerNext(async () => {
      await new Promise((resolve) => setTimeout(resolve, 60))
      return { ok: true, result: 'Tempo is 90.' }
    })
    expect(request.params.agent).toBe('Claude Code')
    expect((await stdio.read()).result.content[0].text).toBe('Tempo is 90.')
    // Settings names it from its first call on, once, and lets it go when it leaves.
    expect(await page.next('agents')).toEqual({ agents: [{ name: 'Claude Code', version: null }] })
    stdio.send(call)
    await page.answerNext(() => ({ ok: true, result: 'Tempo is 90.' }))
    await stdio.read()
    await stdio.end()
    expect(await page.next('agents')).toEqual({ agents: [] })
  })

  it('is still named after the bridge came back', async () => {
    const stateDir = test.tempDir()
    const first = await test.bridge({ stateDir })
    const stdio = agent({ stateDir })
    stdio.send(initialize)
    await stdio.read()
    await first.close()
    const second = await test.bridge({ stateDir })
    const page = await test.page(second)
    await page.sayHello(TOOLS)
    stdio.send(call)
    await page.answerNext(() => ({ ok: true, result: 'Still here.' }))
    await stdio.read()
    expect(await page.next('agents')).toEqual({ agents: [{ name: 'Claude Code', version: null }] })
    await stdio.end()
    expect(await page.next('agents')).toEqual({ agents: [] })
  })

  it('says so when the bridge will not have its token', async () => {
    const stateDir = test.tempDir()
    await test.bridge({ stateDir })
    writeState(stateDir, { token: 'replaced' })
    const stdio = agent({ stateDir })
    stdio.send(list)
    expect(await stdio.read()).toEqual({
      jsonrpc: '2.0',
      id: 2,
      error: { code: -32603, message: 'The Ambient Town bridge answered 401.' },
    })
    await stdio.end()
  })

  it('answers what the bridge began to answer and never finished', async () => {
    // A bridge that dies while a call waits: the keep-alive had sent the status and a space.
    const dying = createServer((request, response) => {
      request.resume()
      response.writeHead(200, { 'Content-Type': 'application/json' })
      response.write(' ', () => response.destroy())
    })
    await new Promise((resolve) => dying.listen(0, '127.0.0.1', resolve))
    try {
      const stateDir = test.tempDir()
      writeState(stateDir, { port: dying.address().port, token: 'made-up' })
      const stdio = agent({ stateDir })
      stdio.send(call)
      stdio.send([{ jsonrpc: '2.0', method: 'notifications/initialized' }, list])
      const silence = new Promise((resolve) => setTimeout(() => resolve('nothing came back'), 1500))
      expect(await Promise.race([stdio.read(), silence])).toEqual({
        jsonrpc: '2.0',
        id: 3,
        error: { code: -32603, message: 'The Ambient Town bridge went away before it answered.' },
      })
      expect(await Promise.race([stdio.read(), silence])).toEqual([
        { jsonrpc: '2.0', id: 2, error: { code: -32603, message: 'The Ambient Town bridge went away before it answered.' } },
      ])
      expect(stdio.logs).toEqual(['the bridge went away before it answered', 'the bridge went away before it answered'])
      await stdio.end()
    } finally {
      await new Promise((resolve) => dying.close(resolve))
    }
  })
})

describe('with no bridge', () => {
  it('answers by itself where none has ever run', async () => {
    const stdio = agent({ stateDir: test.tempDir() })
    stdio.send(initialize)
    expect(await stdio.read()).toEqual({
      jsonrpc: '2.0',
      id: 1,
      result: {
        protocolVersion: '2025-06-18',
        capabilities: { tools: { listChanged: false } },
        serverInfo: { name: 'ambient-live', title: 'Ambient Town', version: '1' },
      },
    })
    stdio.send({ jsonrpc: '2.0', method: 'notifications/initialized' })
    stdio.send(list)
    expect(await stdio.read()).toEqual({ jsonrpc: '2.0', id: 2, result: { tools: [] } })
    stdio.send(call)
    expect((await stdio.read()).result).toEqual({ content: [{ type: 'text', text: NOT_OPEN }], isError: true })
    await stdio.end()
    expect(stdio.requests).toEqual([])
    expect(stdio.unread()).toBe('')
  })

  it('lists the tools the page last had when the bridge has stopped', async () => {
    const stateDir = test.tempDir()
    const bridge = await test.bridge({ stateDir })
    const page = await test.page(bridge)
    await page.sayHello(TOOLS, 'Ask before you delete.')
    await page.close()
    await bridge.close()

    const stdio = agent({ stateDir })
    stdio.send(initialize)
    expect((await stdio.read()).result.instructions).toBe('Ask before you delete.')
    stdio.send(list)
    expect((await stdio.read()).result.tools).toEqual(TOOLS)
    stdio.send(call)
    expect((await stdio.read()).result).toEqual({ content: [{ type: 'text', text: NOT_OPEN }], isError: true })
    // It tried the port in the state file each time and found nobody, which it says once.
    expect(stdio.requests).toHaveLength(3)
    expect(stdio.logs).toHaveLength(1)
    await stdio.end()
  })

  it('answers an empty batch as the bridge does', async () => {
    const stateDir = test.tempDir()
    const bridge = await test.bridge({ stateDir })
    const online = agent({ stateDir })
    online.send([])
    const fromBridge = await online.read()
    expect(fromBridge).toEqual({ jsonrpc: '2.0', id: null, error: { code: -32600, message: 'Invalid Request' } })
    await online.end()
    await bridge.close()

    const offline = agent({ stateDir })
    offline.send([])
    offline.send(list)
    // The first line back is for the batch, not for what came after it.
    expect(await offline.read()).toEqual(fromBridge)
    expect((await offline.read()).id).toBe(2)
    await offline.end()
  })

  it('answers a batch as one line', async () => {
    const stateDir = test.tempDir()
    ensureToken(stateDir)
    const stdio = agent({ stateDir })
    stdio.send([{ jsonrpc: '2.0', id: 'a', method: 'ping' }, { jsonrpc: '2.0', method: 'notifications/initialized' }, list])
    expect((await stdio.read()).map((answer) => answer.id)).toEqual(['a', 2])
    await stdio.end()
  })
})
