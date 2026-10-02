// What the bridge's tests share: a real bridge on a free port with a state
// directory of its own, something that stands in for the app's page (it holds
// /page/events open and reads the events off it), and an agent's POST to /mcp.

import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

import { startBridge } from './server.mjs'

/** Resolves once `check()` is truthy; the server notices a closed stream a moment after it closes. */
export async function waitFor(check, ms = 2000) {
  const until = Date.now() + ms
  for (;;) {
    const value = check()
    if (value) return value
    if (Date.now() > until) throw new Error('waited too long')
    await new Promise((resolve) => setTimeout(resolve, 5))
  }
}

/** One message (or batch, or raw text) from an agent to /mcp. */
export async function rpc(bridge, message, { token = bridge.token, session, headers = {} } = {}) {
  const response = await fetch(bridge.mcpUrl, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(session ? { 'Mcp-Session-Id': session } : {}),
      ...headers,
    },
    body: typeof message === 'string' ? message : JSON.stringify(message),
  })
  const text = await response.text()
  let body = text
  try {
    body = JSON.parse(text)
  } catch {
    // Not JSON: a refusal in plain words, or nothing.
  }
  return { status: response.status, headers: response.headers, text, body }
}

/** The page: opens the event stream and waits for the bridge's hello. */
async function openPage(bridge, origin) {
  const headers = origin ? { Origin: origin } : {}
  const abort = new AbortController()
  const response = await fetch(`${bridge.url}/page/events`, { headers, signal: abort.signal })
  const seen = []
  const waiters = []
  const push = (entry) => {
    const at = waiters.findIndex((waiter) => waiter.event === entry.event)
    if (at === -1) seen.push(entry)
    else waiters.splice(at, 1)[0].resolve(entry.data)
  }

  const ended = (async () => {
    const decoder = new TextDecoder()
    let buffer = ''
    try {
      for await (const chunk of response.body) {
        buffer += decoder.decode(chunk, { stream: true })
        for (let end = buffer.indexOf('\n\n'); end !== -1; end = buffer.indexOf('\n\n')) {
          const lines = buffer.slice(0, end).split('\n')
          buffer = buffer.slice(end + 2)
          const data = lines.filter((line) => line.startsWith('data: ')).map((line) => line.slice(6))
          const event = lines.find((line) => line.startsWith('event: '))?.slice(7) ?? 'message'
          if (data.length > 0) push({ event, data: JSON.parse(data.join('\n')) })
          else push({ event: 'comment', data: lines.join('\n') })
        }
      }
    } catch {
      // Closed from this end.
    }
  })()

  /** The data of the next event of that name (`comment` for a keep-alive line). */
  const next = (event, ms = 2000) => {
    const at = seen.findIndex((entry) => entry.event === event)
    if (at !== -1) return Promise.resolve(seen.splice(at, 1)[0].data)
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error(`no "${event}" event came`)), ms)
      waiters.push({ event, resolve: (data) => (clearTimeout(timer), resolve(data)) })
    })
  }
  const post = (path, body) =>
    fetch(`${bridge.url}${path}`, {
      method: 'POST',
      headers: { ...headers, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    })

  const hello = await next('hello')
  return {
    id: hello.page,
    hello,
    status: response.status,
    headers: response.headers,
    next,
    post,
    /** Says which tools the page has. */
    sayHello: (tools, instructions) => post('/page/hello', { page: hello.page, tools, instructions }),
    reply: (id, answer) => post('/page/reply', { page: hello.page, id, ...answer }),
    /** Waits for the next call and answers it with what `answer(params)` returns. */
    async answerNext(answer) {
      const request = await next('request')
      await post('/page/reply', { page: hello.page, id: request.id, ...(await answer(request.params)) })
      return request
    },
    async close() {
      abort.abort()
      await ended
    },
  }
}

/** Bridges, pages and folders that `cleanup()` (in `afterEach`) closes and removes. */
export function harness() {
  const open = []
  const tempDir = () => {
    const dir = mkdtempSync(join(tmpdir(), 'ambient-live-bridge-'))
    open.push(() => rmSync(dir, { recursive: true, force: true }))
    return dir
  }
  return {
    tempDir,
    /** A bridge on a free port; `bridge.logs` is every line it logged. */
    async bridge(options = {}) {
      const logs = []
      const bridge = await startBridge({
        port: 0,
        stateDir: options.stateDir ?? tempDir(),
        log: (line) => logs.push(line),
        ...options,
      })
      open.push(() => bridge.close())
      return { ...bridge, logs }
    },
    async page(bridge, origin = 'http://localhost:5173') {
      const page = await openPage(bridge, origin)
      open.push(() => page.close())
      return page
    },
    async cleanup() {
      // Newest first: pages before their bridge, the bridge before its folder.
      for (const close of open.splice(0).reverse()) await close()
    },
  }
}

/** Two tools, as a page describes them. */
export const TOOLS = [
  {
    name: 'set_tempo',
    title: 'Set tempo',
    description: 'Sets the tempo in beats per minute.',
    inputSchema: { type: 'object', properties: { bpm: { type: 'number' } }, required: ['bpm'] },
    annotations: { readOnlyHint: false },
  },
  {
    name: 'get_arrangement',
    title: 'Get arrangement',
    description: 'The arrangement as it is now.',
    inputSchema: { type: 'object', properties: {} },
    annotations: { readOnlyHint: true },
  },
]
