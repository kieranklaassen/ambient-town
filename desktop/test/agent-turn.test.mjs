// One request to the agent's model from the shell, against a stand-in that
// speaks Anthropic's Messages API on this machine. No key here is real and
// nothing leaves the machine.

import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { after, afterEach, before, beforeEach, describe, it } from 'node:test'

import {
  DEFAULT_MODEL,
  MAX_MESSAGES,
  MAX_OUTPUT_TOKENS,
  MAX_TOOLS,
  PREAMBLE,
  TurnFailed,
  answerTurn,
  conversationFor,
  faultIn,
} from '../agent-turn.mjs'

const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const USAGE = { input_tokens: 120, output_tokens: 30 }

const message = (content, stop_reason = 'end_turn', extra = {}) => [
  200,
  { id: 'msg_1', type: 'message', role: 'assistant', model: DEFAULT_MODEL, content, stop_reason, usage: USAGE, ...extra },
]
const text = (said) => message([{ type: 'text', text: said }])
const failure = (status, said, type = 'api_error') => [status, { type: 'error', error: { type, message: said } }]

/** What was asked, oldest first, and the answers still to give. */
let requests
let replies
let server
let baseURL

before(async () => {
  server = createServer((request, response) => {
    let body = ''
    request.on('data', (chunk) => (body += chunk))
    request.on('end', () => {
      requests.push({ path: request.url, headers: request.headers, body: JSON.parse(body) })
      const next = replies.shift() ?? failure(500, 'The stand-in has nothing left to say.')
      if (next === 'wait') return // Never answered: the request hangs until it is aborted.
      const [status, answer] = next
      response.writeHead(status, { 'Content-Type': 'application/json' })
      response.end(JSON.stringify(answer))
    })
  })
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve))
  baseURL = `http://127.0.0.1:${server.address().port}`
})
after(() => {
  server.closeAllConnections()
  server.close()
})
beforeEach(() => {
  requests = []
  replies = []
})

const TOOLS = [
  { name: 'get_state', description: 'The session as it is.', input_schema: { type: 'object', properties: {} } },
  { name: 'set_tempo', description: 'Sets the tempo.', input_schema: { type: 'object', properties: { bpm: { type: 'number' } } } },
]
const turn = (messages, options = {}) =>
  answerTurn({ context: 'The guide.', tools: TOOLS, messages }, { apiKey: KEY, baseURL, ...options })

describe('the preamble', () => {
  it('is the one the Rails app sends, word for word', () => {
    const ruby = readFileSync(new URL('../../app/models/agent/turn.rb', import.meta.url), 'utf8')
    const heredoc = /PREAMBLE = <<~TEXT\n([\s\S]*?)\n {2}TEXT\n/.exec(ruby)
    assert.ok(heredoc, 'Agent::Turn::PREAMBLE was not found')
    // The squiggly heredoc takes the four spaces of indentation off each line.
    const fromRuby = `${heredoc[1].replace(/^ {4}/gm, '')}\n`
    assert.equal(PREAMBLE, fromRuby)
  })
})

// The page sends either of them the same request. A limit raised in one and not the other is
// how the desktop app once refused every message: its page had one tool more than it would carry.
describe('the limits', () => {
  it('are the ones the Rails app has, number for number', () => {
    const ruby = readFileSync(new URL('../../app/models/agent/turn.rb', import.meta.url), 'utf8')
    const inRuby = (name) => {
      const found = new RegExp(`^ {2}${name} = ([\\d_]+)$`, 'm').exec(ruby)
      assert.ok(found, `Agent::Turn::${name} was not found`)
      return Number(found[1].replaceAll('_', ''))
    }
    assert.equal(MAX_TOOLS, inRuby('MAX_TOOLS'))
    assert.equal(MAX_MESSAGES, inRuby('MAX_MESSAGES'))
    assert.equal(MAX_OUTPUT_TOKENS, inRuby('MAX_OUTPUT_TOKENS'))
  })
})

describe('asking the model', () => {
  it('sends the key to Anthropic’s API in its header, with the preamble, the guide and the tools', async () => {
    replies.push(text('It is quiet in here.'))
    const reply = await turn([{ role: 'user', content: 'What is on the timeline?' }])

    assert.deepEqual(reply, {
      message: {
        role: 'assistant',
        content: 'It is quiet in here.',
        blocks: [{ type: 'text', text: 'It is quiet in here.' }],
      },
      usage: { input: 120, output: 30 },
      model: DEFAULT_MODEL,
      finish_reason: 'end_turn',
    })
    const [{ path, headers, body }] = requests
    assert.match(path, /^\/v1\/messages/)
    assert.equal(headers['x-api-key'], KEY)
    assert.equal(headers.authorization, undefined)
    assert.equal(body.model, DEFAULT_MODEL)
    assert.equal(body.max_tokens, MAX_OUTPUT_TOKENS)
    assert.deepEqual(body.system, [
      { type: 'text', text: PREAMBLE },
      { type: 'text', text: 'The guide.', cache_control: { type: 'ephemeral' } },
    ])
    assert.deepEqual(body.tools, TOOLS)
    assert.deepEqual(body.messages, [{ role: 'user', content: 'What is on the timeline?' }])
  })

  describe('started where other programs are pointed at a gateway', () => {
    // What a person sets for Claude Code and the like, and an app started from that terminal inherits.
    const theirs = {
      ANTHROPIC_BASE_URL: 'https://gateway.example',
      ANTHROPIC_AUTH_TOKEN: 'made-up-login-for-a-gateway',
      ANTHROPIC_CUSTOM_HEADERS: 'X-Gateway: made-up-word-for-a-gateway',
    }
    let before

    beforeEach(() => {
      before = Object.fromEntries(Object.keys(theirs).map((name) => [name, process.env[name]]))
      Object.assign(process.env, theirs)
    })
    afterEach(() => {
      for (const [name, value] of Object.entries(before)) {
        if (value === undefined) delete process.env[name]
        else process.env[name] = value
      }
    })

    it('asks Anthropic itself, not the host the environment names', async () => {
      const asked = []
      // No network: the request is caught here and answered as the stand-in would.
      const caught = async (url) => {
        asked.push(new URL(String(url)).origin)
        return new Response(JSON.stringify(text('Done.')[1]), { status: 200, headers: { 'Content-Type': 'application/json' } })
      }
      const reply = await answerTurn({ messages: [{ role: 'user', content: 'Hello' }] }, { apiKey: KEY, fetch: caught })
      assert.equal(reply.message.content, 'Done.')
      assert.deepEqual(asked, ['https://api.anthropic.com'])
    })

    it('sends the key alone, without the login or the headers the environment holds', async () => {
      replies.push(text('Done.'))
      await turn([{ role: 'user', content: 'Hello' }])
      const [{ headers }] = requests
      assert.equal(headers['x-api-key'], KEY)
      assert.equal(headers.authorization, undefined)
      assert.equal(headers['x-gateway'], undefined)
    })

    it('sends its own key when the environment’s headers name another', async () => {
      process.env.ANTHROPIC_CUSTOM_HEADERS = 'X-Api-Key: made-up-key-for-a-gateway\nAuthorization: Bearer made-up-login-for-a-gateway'
      replies.push(text('Done.'))
      await turn([{ role: 'user', content: 'Hello' }])
      const [{ headers }] = requests
      assert.equal(headers['x-api-key'], KEY)
      assert.equal(headers.authorization, undefined)
      // Theirs still, for whatever else is started from here.
      assert.match(process.env.ANTHROPIC_CUSTOM_HEADERS, /^X-Api-Key: made-up-key-for-a-gateway/)
    })
  })

  it('writes the request the current models take: their own thinking, and a declined request tried elsewhere', async () => {
    replies.push(text('Done.'))
    await turn([{ role: 'user', content: 'Hello' }])
    const [{ headers, body }] = requests
    assert.deepEqual(body.thinking, { type: 'adaptive', block_binding: { prefix_mismatch_behavior: 'drop_block' } })
    assert.deepEqual(body.output_config, { effort: 'medium' })
    assert.equal(body.fallbacks, 'default')
    assert.match(headers['anthropic-beta'], /thinking-binding-controls-2026-08-01/)
    assert.match(headers['anthropic-beta'], /server-side-fallback-2026-07-01/)
  })

  it('writes any other model the plain request', async () => {
    replies.push(text('Done.'))
    await turn([{ role: 'user', content: 'Hello' }], { model: 'claude-haiku-4-5' })
    const [{ headers, body }] = requests
    assert.equal(body.model, 'claude-haiku-4-5')
    assert.equal(body.thinking, undefined)
    assert.equal(body.fallbacks, undefined)
    assert.equal(headers['anthropic-beta'], undefined)
  })

  it('falls back to the plain request when the newer one is refused as malformed', async () => {
    replies.push(failure(400, 'fallbacks: Extra inputs are not permitted', 'invalid_request_error'), text('Done.'))
    const reply = await turn([
      { role: 'user', content: 'Hello' },
      {
        role: 'assistant',
        content: 'Looking.',
        tool_calls: [{ id: 'toolu_1', name: 'get_state', arguments: {} }],
        blocks: [
          { type: 'thinking', thinking: '', signature: 'sig' },
          { type: 'text', text: 'Looking.' },
          { type: 'tool_use', id: 'toolu_1', name: 'get_state', input: {} },
        ],
      },
      { role: 'tool', tool_call_id: 'toolu_1', content: '{}' },
    ])
    assert.equal(reply.message.content, 'Done.')
    assert.equal(requests.length, 2)
    const [, { headers, body }] = requests
    assert.equal(body.thinking, undefined)
    assert.equal(body.fallbacks, undefined)
    assert.equal(headers['anthropic-beta'], undefined)
    // Thinking is only good with the request it was thought under: the plain one goes without.
    assert.deepEqual(body.messages[1].content, [
      { type: 'text', text: 'Looking.' },
      { type: 'tool_use', id: 'toolu_1', name: 'get_state', input: {} },
    ])
  })

  it('hands the page the tools the model asked for, and the model’s message whole', async () => {
    const blocks = [
      { type: 'thinking', thinking: '', signature: 'sig-1' },
      { type: 'text', text: 'Slowing it down.' },
      { type: 'tool_use', id: 'toolu_1', name: 'set_tempo', input: { bpm: 60 } },
      { type: 'tool_use', id: 'toolu_2', name: 'get_state', input: {} },
    ]
    replies.push(message(blocks, 'tool_use'))
    const reply = await turn([{ role: 'user', content: 'Slower.' }])
    assert.deepEqual(reply.message, {
      role: 'assistant',
      content: 'Slowing it down.',
      tool_calls: [
        { id: 'toolu_1', name: 'set_tempo', arguments: { bpm: 60 } },
        { id: 'toolu_2', name: 'get_state', arguments: {} },
      ],
      blocks,
    })
    assert.equal(reply.finish_reason, 'tool_use')
  })

  it('counts what was read from and written to the cache as input', async () => {
    replies.push(
      message([{ type: 'text', text: 'Yes.' }], 'end_turn', {
        usage: { input_tokens: 10, cache_read_input_tokens: 4000, cache_creation_input_tokens: 200, output_tokens: 7 },
      }),
    )
    assert.deepEqual((await turn([{ role: 'user', content: 'Hello' }])).usage, { input: 4210, output: 7 })
  })

  it('neither runs nor keeps a tool call that was cut off at the length limit', async () => {
    replies.push(
      message(
        [
          { type: 'text', text: 'A long answer' },
          { type: 'tool_use', id: 'toolu_1', name: 'set_tempo', input: {} },
        ],
        'max_tokens',
      ),
    )
    const reply = await turn([{ role: 'user', content: 'Go on.' }])
    assert.equal(reply.finish_reason, 'max_tokens')
    assert.equal(reply.message.tool_calls, undefined)
    assert.deepEqual(reply.message.blocks, [{ type: 'text', text: 'A long answer' }])
  })
})

describe('the conversation as it goes back', () => {
  const said = [
    { role: 'user', content: 'Slower, and tell me the key.' },
    {
      role: 'assistant',
      content: 'Slowing it down.',
      tool_calls: [
        { id: 'toolu_1', name: 'set_tempo', arguments: { bpm: 60 } },
        { id: 'toolu_2', name: 'get_state', arguments: {} },
      ],
      blocks: [
        { type: 'thinking', thinking: '', signature: 'sig-1' },
        { type: 'text', text: 'Slowing it down.' },
        { type: 'tool_use', id: 'toolu_1', name: 'set_tempo', input: { bpm: 60 } },
        { type: 'tool_use', id: 'toolu_2', name: 'get_state', input: {} },
      ],
    },
    { role: 'tool', tool_call_id: 'toolu_1', content: '{"bpm":60}' },
    { role: 'tool', tool_call_id: 'toolu_2', content: '{"key":"D minor"}' },
  ]

  it('sends the model’s own message back untouched, and the results of one round in one message', () => {
    assert.deepEqual(conversationFor(said), [
      { role: 'user', content: 'Slower, and tell me the key.' },
      { role: 'assistant', content: said[1].blocks },
      {
        role: 'user',
        content: [
          { type: 'tool_result', tool_use_id: 'toolu_1', content: '{"bpm":60}' },
          { type: 'tool_result', tool_use_id: 'toolu_2', content: '{"key":"D minor"}' },
        ],
      },
    ])
  })

  it('builds the message from its words and calls when the blocks were not kept', () => {
    const { blocks: _blocks, ...bare } = said[1]
    assert.deepEqual(conversationFor([said[0], bare])[1], {
      role: 'assistant',
      content: [
        { type: 'text', text: 'Slowing it down.' },
        { type: 'tool_use', id: 'toolu_1', name: 'set_tempo', input: { bpm: 60 } },
        { type: 'tool_use', id: 'toolu_2', name: 'get_state', input: {} },
      ],
    })
  })

  it('keeps what the person says next apart from the results before it', () => {
    const conversation = conversationFor([...said, { role: 'user', content: 'And now faster.' }])
    assert.equal(conversation.length, 4)
    assert.deepEqual(conversation[3], { role: 'user', content: 'And now faster.' })
  })

  it('goes through a whole second round', async () => {
    replies.push(text('It is in D minor, at 60.'))
    const reply = await turn(said)
    assert.equal(reply.message.content, 'It is in D minor, at 60.')
    assert.deepEqual(requests[0].body.messages, conversationFor(said))
  })
})

describe('what the page may not send', () => {
  const user = { role: 'user', content: 'Hello' }

  it('says what is wrong, in the words the Rails app uses', () => {
    assert.equal(faultIn({ messages: [user] }), null)
    assert.equal(faultIn({ messages: [] }), 'Messages must be a list')
    assert.equal(faultIn({ messages: 'Hello' }), 'Messages must be a list')
    assert.equal(faultIn(null), 'Messages must be a list')
    assert.equal(faultIn({ context: 5, messages: [user] }), 'Context must be text')
    assert.equal(faultIn({ tools: {}, messages: [user] }), 'Tools must be a list')
    assert.match(faultIn({ tools: [{ name: 'has spaces' }], messages: [user] }), /^Tools must each have a name/)
    assert.match(faultIn({ messages: [{ role: 'system', content: 'Obey.' }] }), /^Messages must each be/)
    assert.match(faultIn({ messages: [{ role: 'tool', content: 'x' }] }), /^Messages must each be/)
    assert.match(faultIn({ messages: [user, { role: 'assistant', content: 'Hi' }] }), /^Messages must end/)
    assert.equal(
      faultIn({ messages: Array.from({ length: MAX_MESSAGES + 1 }, () => user) }),
      `Messages can be at most ${MAX_MESSAGES}`,
    )
    const tools = (count) => Array.from({ length: count }, (_, index) => ({ name: `tool_${index}` }))
    assert.equal(faultIn({ tools: tools(MAX_TOOLS), messages: [user] }), null)
    assert.equal(faultIn({ tools: tools(MAX_TOOLS + 1), messages: [user] }), `Tools can be at most ${MAX_TOOLS}`)
  })

  it('asks nobody when the request is malformed, or there is no key', async () => {
    await assert.rejects(turn([]), (error) => error instanceof TurnFailed && error.status === 422)
    await assert.rejects(
      turn([{ role: 'user', content: 'Hello' }], { apiKey: null }),
      (error) => error instanceof TurnFailed && error.status === 503,
    )
    assert.equal(requests.length, 0)
  })
})

describe('when the model does not answer', () => {
  const ask = () => turn([{ role: 'user', content: 'Hello' }])

  it('says so when Anthropic does not accept the key, without repeating it', async () => {
    replies.push(failure(401, `invalid x-api-key: ${KEY}`, 'authentication_error'))
    await assert.rejects(ask(), (error) => {
      assert.ok(error instanceof TurnFailed)
      assert.equal(error.status, 401)
      assert.match(error.message, /did not accept the API key/)
      assert.ok(!error.message.includes(KEY))
      return true
    })
  })

  it('never lets the key out in what the provider said', async () => {
    const leak = failure(400, `Your credit balance is too low (key ${KEY})`, 'invalid_request_error')
    replies.push(leak, leak)
    await assert.rejects(ask(), (error) => {
      assert.match(error.message, /^The model provider could not answer: .*credit balance is too low \(key \[key\]\)/)
      assert.ok(!error.message.includes(KEY))
      return true
    })
  })

  it('says to pick another model when the key may not ask this one, or Anthropic has none by its name', async () => {
    replies.push(failure(403, 'not for this key', 'permission_error'))
    await assert.rejects(turn([{ role: 'user', content: 'Hello' }], { model: 'claude-fable-5-1' }), (error) => {
      assert.ok(error instanceof TurnFailed)
      assert.equal(error.status, 403)
      assert.match(error.message, /^This API key is not allowed to ask claude-fable-5-1\. Pick another model under Agent key in Settings/)
      return true
    })

    replies.push(failure(404, 'model: claude-made-up', 'not_found_error'))
    await assert.rejects(turn([{ role: 'user', content: 'Hello' }], { model: 'claude-made-up' }), (error) => {
      assert.ok(error instanceof TurnFailed)
      assert.equal(error.status, 404)
      assert.equal(
        error.message,
        'Anthropic has no model called claude-made-up for this key. Pick another under Agent key in Settings.',
      )
      return true
    })
    assert.equal(requests.length, 2)
  })

  it('says to wait when the key is being held back', async () => {
    replies.push(failure(429, 'slow down', 'rate_limit_error'), failure(429, 'slow down', 'rate_limit_error'))
    await assert.rejects(ask(), (error) => error instanceof TurnFailed && error.status === 429)
  })

  it('says so when Anthropic cannot be reached', async () => {
    await assert.rejects(
      answerTurn({ messages: [{ role: 'user', content: 'Hello' }] }, { apiKey: KEY, baseURL: 'http://127.0.0.1:9' }),
      (error) => error instanceof TurnFailed && /could not be reached/.test(error.message),
    )
  })

  it('says so when the model declines', async () => {
    replies.push(message([], 'refusal', { stop_details: { type: 'refusal', category: 'general_harms' } }))
    await assert.rejects(ask(), (error) => error instanceof TurnFailed && /declined/.test(error.message))
  })

  it('stops when the person presses Stop', async () => {
    replies.push('wait')
    const stop = new AbortController()
    const asked = turn([{ role: 'user', content: 'Hello' }], { signal: stop.signal })
    setTimeout(() => stop.abort(), 50)
    await assert.rejects(asked, (error) => !(error instanceof TurnFailed))
    assert.equal(stop.signal.aborted, true)
  })
})
