import { describe, expect, it } from 'vitest'

import type { ToolActivity } from '@/agent/run'
import { agentTool } from '@/agent/tools'

import { FIND_BRIEF, askChanges, askSaid, askUnavailable, askWords } from './find-ask'
import { agentOut, type AgentServer } from './use-agent'
import { makeUnavailable } from './use-make'

let nextId = 1
function did(tool: string, ok = true, steps: number[] = []): ToolActivity {
  return {
    id: nextId++,
    caller: 'window',
    tool,
    title: agentTool(tool)?.title ?? tool,
    arguments: {},
    outcome: ok ? { ok: true, result: null } : { ok: false, error: 'No.' },
    at: 0,
    ...(steps.length > 0 ? { steps } : {}),
  }
}

describe('askWords', () => {
  it('is what was typed on one line, and nothing for nothing', () => {
    expect(askWords('  make it   darker\n and slower ')).toBe('make it darker and slower')
    expect(askWords('')).toBeNull()
    expect(askWords('   ')).toBeNull()
  })
})

describe('the brief Find sends with the words', () => {
  it('says where the words came from, that nothing can be asked back, and how to end', () => {
    expect(FIND_BRIEF).toContain('This came from Find')
    expect(FIND_BRIEF).toContain('Do not ask back')
    expect(FIND_BRIEF).toContain('do it rather than propose it')
    expect(FIND_BRIEF).toContain('one plain sentence of at most 100 characters')
    // What no undo brings back waits for the person's word, as the guide has it.
    expect(FIND_BRIEF).toContain('Leave alone what no undo brings back')
  })
})

describe('askUnavailable', () => {
  const cases: [string, AgentServer | null, ReturnType<typeof agentOut>, RegExp | null][] = [
    ['a model in reach', { available: true, model: 'm' }, null, null],
    ['the static build', null, 'no-model', /This build runs without the agent’s model/],
    ['signed out', { available: false, model: 'm', signedOut: true }, 'signed-out', /^Sign in to ask the agent/],
    ['the desktop app, still looking', { available: false, model: 'm', key: 'looking' }, 'looking', /^Looking for an API key/],
    [
      'the desktop app with no key',
      { available: false, model: 'm', key: { source: null } as never },
      'no-key-here',
      /Agent key, in Settings, takes one\.$/,
    ],
    [
      'the site with no key, where the account can keep one',
      { available: false, model: 'm', ownKey: { status: null } as never },
      'no-own-key',
      /takes one of your own\.$/,
    ],
    ['a server with no key', { available: false, model: 'm' }, 'no-key', /Agent, in the top bar, says what to set\.$/],
  ]

  it.each(cases)('%s', (_name, server, out, says) => {
    expect(agentOut(server)).toBe(out)
    const text = askUnavailable(server)
    if (says === null) expect(text).toBeNull()
    else expect(text).toMatch(says)
    // Make's row is out of reach for the same reasons, in its own words.
    expect(makeUnavailable(server) === null).toBe(says === null)
  })
})

describe('askSaid', () => {
  const changed = [did('get_state'), did('set_age', true, [4]), did('set_vibe', true, [5]), did('set_vibe', false)]

  it('counts as a change only what ran and reads nothing', () => {
    expect(askChanges(changed).map((activity) => activity.tool)).toEqual(['set_age', 'set_vibe'])
    expect(askChanges([did('get_state'), did('find_tools'), did('set_age', false)])).toEqual([])
  })

  it('is the agent’s own last sentence, on one line: done when it changed something, said when it did not', () => {
    expect(askSaid({ outcome: 'answered', said: 'Set the vibe to tape\nand aged the strokes.' }, changed)).toEqual({
      tone: 'done',
      text: 'Set the vibe to tape and aged the strokes.',
    })
    expect(askSaid({ outcome: 'answered', said: 'The piece is in D minor.' }, [did('get_state')])).toEqual({
      tone: 'said',
      text: 'The piece is in D minor.',
    })
    expect(askSaid({ outcome: 'cut-short', said: 'Half a sen' }, [])).toEqual({ tone: 'said', text: 'Half a sen' })
  })

  it('says what its calls came to where it said nothing', () => {
    expect(askSaid({ outcome: 'answered', said: null }, changed)).toEqual({
      tone: 'done',
      text: 'Done: Set how fast strokes age, Set the vibe of the piece.',
    })
    expect(askSaid({ outcome: 'answered', said: '  ' }, [])).toEqual({
      tone: 'said',
      text: 'The agent answered without changing anything.',
    })
  })

  it('names three of many', () => {
    const many = [did('set_age'), did('set_vibe'), did('set_tempo'), did('set_seed'), did('set_depth')]
    expect(askSaid({ outcome: 'answered', said: null }, many).text).toMatch(/^Done: [^,]+, [^,]+, [^,]+ and 2 more\.$/)
  })

  it('says a stop, with what had been changed by then', () => {
    expect(askSaid({ outcome: 'stopped', said: null }, [])).toEqual({
      tone: 'stopped',
      text: 'Stopped before anything was changed.',
    })
    expect(askSaid({ outcome: 'stopped', said: 'Working on it' }, [did('set_age')])).toEqual({
      tone: 'stopped',
      text: 'Stopped after 1 step: Set how fast strokes age.',
    })
    expect(askSaid({ outcome: 'out-of-steps', said: null }, changed).text).toMatch(/after 2 steps and was paused/)
  })

  it('says what went wrong, and what stays of it', () => {
    expect(askSaid({ outcome: 'failed', error: 'The server could not be reached.', said: null }, [])).toEqual({
      tone: 'failed',
      text: 'The server could not be reached.',
    })
    expect(askSaid({ outcome: 'failed', error: 'It broke.', said: null }, changed).text).toBe(
      'It broke. What it had done by then stays: Set how fast strokes age, Set the vibe of the piece.',
    )
  })
})
