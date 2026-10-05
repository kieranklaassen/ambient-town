// An MCP server over stdio, for agents that are given a command to run rather
// than an address: one JSON-RPC message per line in, one per line out. It does
// none of the work itself. Each message goes to the running bridge's /mcp with
// the token from the state file, and the bridge's answer goes back out. With
// no bridge to reach it answers by itself, from the tools the page last said
// it has, so the agent starts cleanly and is told the app is not open only
// when it tries to use it.

import { createInterface } from 'node:readline'

import { NOT_OPEN, createMcp, rpcError } from './mcp.mjs'
import { readState } from './state.mjs'

const isObject = (value) => typeof value === 'object' && value !== null && !Array.isArray(value)

/**
 * Serves MCP on `input` and `output` until `input` ends; the promise resolves
 * then, after the last answer is written and the bridge has been told the
 * agent is gone. `fetch` and `log` (stderr, in the command) can be replaced.
 */
export function serveStdio({ input, output, stateDir, fetch: request = globalThis.fetch, log = () => {}, version = '1' }) {
  // The session the bridge gave this agent, and the agent's name, from the initialize that passed through.
  let sessionId
  let agent
  // Whether the last message was answered here because no bridge could be reached.
  let alone = false

  const offline = createMcp({
    version,
    backend: {
      tools: () => {
        const tools = readState(stateDir)?.tools
        return Array.isArray(tools) ? tools : []
      },
      instructions: () => readState(stateDir)?.instructions,
      call: () => ({ ok: false, error: NOT_OPEN }),
    },
  })

  const write = (value) => output.write(`${JSON.stringify(value)}\n`)

  async function answerOffline(messages, batch) {
    // An empty batch is answered as the bridge answers it.
    if (batch && messages.length === 0) {
      write(rpcError(null, -32600, 'Invalid Request'))
      return
    }
    const answers = []
    for (const message of messages) {
      const answer = await offline.handle(message, {})
      if (answer) answers.push(answer)
    }
    if (answers.length > 0) write(batch ? answers : answers[0])
  }

  /** The bridge as the state file has it now, so one restarted on another port is found. */
  function bridge() {
    const state = readState(stateDir)
    if (!Number.isInteger(state?.port) || typeof state.token !== 'string') return null
    return {
      url: `http://127.0.0.1:${state.port}/mcp`,
      headers: {
        Authorization: `Bearer ${state.token}`,
        ...(sessionId ? { 'Mcp-Session-Id': sessionId } : {}),
        // A header holds plain ASCII only; the bridge has the exact name from initialize anyway.
        ...(agent ? { 'X-Ambient-Live-Agent': agent.replace(/[^\x20-\x7e]/g, '?') } : {}),
      },
    }
  }

  async function onLine(line) {
    if (line.trim() === '') return
    let parsed
    try {
      parsed = JSON.parse(line)
    } catch {
      write(rpcError(null, -32700, 'Parse error'))
      return
    }
    const batch = Array.isArray(parsed)
    const messages = batch ? parsed : [parsed]
    for (const message of messages) {
      const name = isObject(message) && message.method === 'initialize' && message.params?.clientInfo?.name
      if (typeof name === 'string') agent = name
    }

    const target = bridge()
    let response
    try {
      if (!target) throw new Error('no bridge has run here yet')
      response = await request(target.url, {
        method: 'POST',
        headers: {
          ...target.headers,
          'Content-Type': 'application/json',
          Accept: 'application/json, text/event-stream',
        },
        body: line,
      })
    } catch (error) {
      // Said once, not for every message of a session spent without the app.
      if (!alone) log(`answering without the bridge: ${error instanceof Error ? error.message : String(error)}`)
      alone = true
      await answerOffline(messages, batch)
      return
    }

    alone = false
    sessionId = response.headers.get('mcp-session-id') ?? sessionId
    if (response.status === 202) return
    /** Every request of the line is answered that it failed, and why: an agent waits for each. */
    const fail = (why) => {
      const failed = messages
        .filter((message) => isObject(message) && message.id !== undefined && typeof message.method === 'string')
        .map((message) => rpcError(message.id, -32603, why))
      if (failed.length > 0) write(batch ? failed : failed[0])
    }
    let text
    try {
      text = await response.text()
    } catch {
      // The bridge stopped with its answer begun: a call that waits is answered with a status
      // and a space now and then, and the rest never came.
      log('the bridge went away before it answered')
      fail('The Ambient Town bridge went away before it answered.')
      return
    }
    try {
      // Parsed and written again: whatever its spacing, it leaves as one line.
      write(JSON.parse(text))
    } catch {
      // Not the bridge's voice (its token was replaced, or something else has the port).
      log(`the bridge answered ${response.status}`)
      fail(`The Ambient Town bridge answered ${response.status}.`)
    }
  }

  async function goodbye() {
    const target = sessionId && bridge()
    if (!target) return
    try {
      await request(target.url, { method: 'DELETE', headers: target.headers, signal: AbortSignal.timeout(1000) })
    } catch {
      // The bridge is gone too; nothing to tell.
    }
  }

  return new Promise((resolve) => {
    // Lines are read as they come and answered one at a time, in order: a
    // slow call holds up the answers behind it, never the reading.
    let queue = Promise.resolve()
    const lines = createInterface({ input, crlfDelay: Infinity })
    lines.on('line', (line) => {
      queue = queue.then(() => onLine(line)).catch((error) => log(String(error)))
    })
    lines.on('close', () => {
      void queue.then(goodbye).then(resolve)
    })
  })
}
