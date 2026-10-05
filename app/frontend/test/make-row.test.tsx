// @vitest-environment jsdom
//
// Make, one row at the head of a list of the browser: a few words, and the
// agent makes what that list keeps. The row here sits on the real agent model (use-agent)
// and the real tools, with the server stood in for by a scripted `send`, as
// in use-agent.test.tsx: no model has answered this row but that script.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { findInfo } from '@kieranklaassen/live-mix/react'

import { ChatError, type SendTurn, type TurnReply, type TurnRequest, type WireMessage, type WireToolCall } from '@/agent/chat'
import type { AgentHost } from '@/agent/host'
import { runTool, type ToolActivity } from '@/agent/run'
import { createTestHost } from '@/agent/testing'
import MakeRow from '@/pages/live/make-row'
import type { BrowserMode } from '@/pages/live/sample-browser'
import { useAgent, type AgentServer } from '@/pages/live/use-agent'
import {
  MAKE_KINDS,
  madeBy,
  makeBrief,
  makeMessage,
  makeUnavailable,
  makeUnavailableShort,
  useMake,
  type MadeThing,
} from '@/pages/live/use-make'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

vi.setConfig({ testTimeout: 30_000 })

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

type Reply = TurnReply | ((request: TurnRequest, signal: AbortSignal) => TurnReply | Promise<TurnReply>)

/** The server, scripted: each request gets the next reply, and the last one again once they run out. */
function fakeSend(...replies: Reply[]) {
  const requests: TurnRequest[] = []
  const send = vi.fn<SendTurn>(async (request, signal) => {
    requests.push({ ...request, messages: structuredClone(request.messages) as WireMessage[] })
    const next = replies.length > 1 ? replies.shift()! : replies[0]
    return typeof next === 'function' ? next(request, signal) : next
  })
  return { send, requests }
}

const says = (content: string): TurnReply => ({ message: { role: 'assistant', content } })

const call = (id: string, name: string, args: Record<string, unknown> = {}): WireToolCall => ({ id, name, arguments: args })

const calls = (content: string, ...toolCalls: WireToolCall[]): TurnReply => ({
  message: { role: 'assistant', content, tool_calls: toolCalls },
})

/** A request that waits until it is stopped, as `fetch` does. */
const hangs: Reply = (_request, signal) =>
  new Promise<TurnReply>((_resolve, reject) => {
    signal.addEventListener('abort', () => reject(new DOMException('The request was aborted.', 'AbortError')))
  })

/** A request the test answers when it chooses to. */
function held() {
  let answer!: (reply: TurnReply) => void
  const reply: Reply = () => new Promise<TurnReply>((resolve) => (answer = resolve))
  return { reply, answer: (with_: TurnReply) => answer(with_) }
}

const TAPE_PIANO = {
  name: 'Tape piano',
  description: 'A sine with a worn echo behind it.',
  category: 'keys',
  instrument: { deviceId: 'sine', params: { gain: 0.3 } },
  effects: [{ deviceId: 'tape-echo', preset: 'Worn tape', params: { mix: 0.2 } }],
}

const FOG_ECHO = {
  name: 'Fog echo',
  description: 'Dark repeats into a plate.',
  category: 'echo',
  effects: [{ deviceId: 'tape-echo', preset: 'Dub wash' }, { deviceId: 'plate-reverb', params: { mix: 0.3 } }],
}

interface HarnessProps {
  page: AgentHost | null
  server: AgentServer | null
  send: SendTurn
  mode: BrowserMode
  onMade: (thing: MadeThing) => void
  /** The agent's own pane, as far as a test needs it: a way to send it something else. */
  onAgent: (say: (text: string) => void) => void
}

/** The live page, as far as Make is concerned: the agent, the list the browser shows, and the row. */
function Harness({ page, server, send, mode, onMade, onAgent }: HarnessProps) {
  const agent = useAgent({ server, storage: null, send })
  agent.pageRef.current = page
  onAgent(agent.window.send)
  const make = useMake({ agent: agent.window, mode, onMade })
  return <MakeRow make={make} />
}

interface SetupOptions {
  page?: AgentHost | null
  server?: AgentServer | null
  send?: SendTurn
  mode?: BrowserMode
}

function setup({
  page = createTestHost(),
  server = { available: true, model: 'claude-test' },
  send = fakeSend(says('Done.')).send,
  mode = 'samples',
}: SetupOptions = {}) {
  const onMade = vi.fn<(thing: MadeThing) => void>()
  let say: (text: string) => void = () => {}
  const harness = (shown: BrowserMode) => (
    <Harness page={page} server={server} send={send} mode={shown} onMade={onMade} onAgent={(next) => (say = next)} />
  )
  const view = render(harness(mode))
  return {
    ...view,
    page,
    onMade,
    /** The browser turns to another of its lists. */
    showList: (next: BrowserMode) => view.rerender(harness(next)),
    /** Something sent from the agent's own pane. */
    sayInPane: (text: string) => act(() => say(text)),
  }
}

const root = () => screen.getByTestId('make')
const label = () => screen.getByTestId('make-label') as HTMLLabelElement
const words = () => screen.getByTestId('make-words') as HTMLInputElement
const start = () => screen.getByTestId('make-start') as HTMLButtonElement
const line = () => screen.queryByTestId('make-line')

const write = (text: string) => fireEvent.change(words(), { target: { value: text } })
/** Enter in the field: the form is submitted. */
const enter = () => fireEvent.submit(words().closest('form')!)
/**
 * A save renders a trial of the patch, which is real work: a third of a
 * second alone, and more beside the rest of the suite. So what waits on one
 * waits longer than the second `waitFor` gives.
 */
const eventually = (check: () => void) => waitFor(check, { timeout: 20_000 })
const settled = () => eventually(() => expect(root().dataset.state).not.toBe('making'))

const content = (request: TurnRequest, index = 0) => (request.messages[index] as { content: string }).content

describe('Make: what it asks for', () => {
  it('makes what the list in view keeps, and says so in its label', () => {
    const view = setup({ mode: 'samples' })
    expect(root().dataset.kind).toBe('sample')
    expect(label().textContent).toBe('New sound')
    expect(words().placeholder).toBe('Rain on a tin roof, far off')
    expect(words().getAttribute('aria-label')).toBe('What the sample should be')
    // The label is the field's own: a press on it puts the cursor in the field.
    expect(label().htmlFor).toBe(words().id)

    view.showList('presets')
    expect(root().dataset.kind).toBe('instrument')
    expect(label().textContent).toBe('New preset')
    expect(words().placeholder).toBe('Warm tape piano in a hall')
    view.showList('chains')
    expect(root().dataset.kind).toBe('effect')
    expect(label().textContent).toBe('New chain')
    expect(words().getAttribute('aria-label')).toBe('What the effect preset should be')
  })

  it('has nothing to choose: no cells that look like tabs, only the field and Make', () => {
    const view = setup({ mode: 'chains' })
    expect(MAKE_KINDS.map(({ label: name }) => name)).toEqual(['New sound', 'New preset', 'New chain'])
    expect(view.container.querySelectorAll('[role="radio"], [role="radiogroup"], [role="tab"]')).toHaveLength(0)
    expect([...view.container.querySelectorAll('button')].map((button) => button.textContent)).toEqual(['Make'])
    expect(view.container.querySelectorAll('input')).toHaveLength(1)
    // One row at rest: nothing under the field until there is something to say.
    expect(line()).toBeNull()
    expect(root().children).toHaveLength(1)
  })

  it('keeps the words across the lists', () => {
    const view = setup({ mode: 'samples' })
    write('a dark echo')
    view.showList('presets')
    expect(words().value).toBe('a dark echo')
    view.showList('chains')
    expect(words().value).toBe('a dark echo')
    expect(root().dataset.kind).toBe('effect')
  })

  it('waits for words, and sends nothing without them', () => {
    const { send } = fakeSend(says('Done.'))
    setup({ send })
    expect(start().disabled).toBe(true)
    expect(line()).toBeNull()
    write('   ')
    expect(start().disabled).toBe(true)
    enter()
    expect(send).not.toHaveBeenCalled()
    expect(root().dataset.state).toBe('idle')

    write('a warm tape piano')
    expect(start().disabled).toBe(false)
  })

  it('says each kind to the agent in its own words, with a brief the person did not write', () => {
    expect(makeMessage('sample', '  rain on tin ')).toBe('Make a sample: rain on tin')
    expect(makeMessage('instrument', 'a warm tape piano')).toBe('Make an instrument preset: a warm tape piano')
    expect(makeMessage('effect', 'a dark echo')).toBe('Make an effect preset: a dark echo')
    // Each brief names the tool that makes its kind, and none of the others'.
    expect(makeBrief('sample')).toContain('create_sound')
    expect(makeBrief('sample')).not.toMatch(/save_preset|save_chain/)
    expect(makeBrief('instrument')).toContain('save_preset')
    expect(makeBrief('instrument')).not.toMatch(/create_sound|save_chain/)
    expect(makeBrief('effect')).toContain('save_chain')
    expect(makeBrief('effect')).not.toMatch(/create_sound|save_preset/)
    for (const { id } of MAKE_KINDS) expect(makeBrief(id)).toContain('Do not ask back')
  })
})

describe('Make: the agent makes it', () => {
  it('makes an instrument preset from the words, says so, and hands the page what was made', async () => {
    const answer = held()
    const { send, requests } = fakeSend(calls('A sine with a worn echo.', call('c1', 'save_preset', TAPE_PIANO)), answer.reply)
    const view = setup({ mode: 'presets', send })
    write('  a warm tape piano ')
    enter()

    // While the agent works the row is held, says how far it is, and offers Stop.
    await eventually(() => expect(requests).toHaveLength(2))
    expect(root().dataset.state).toBe('making')
    expect(words().disabled).toBe(true)
    expect(screen.queryByTestId('make-start')).toBeNull()
    expect(screen.getByTestId('make-stop').textContent).toBe('Stop')
    expect(line()!.textContent).toBe('Step 1 done, thinking')
    expect(undescribedControls(view.container)).toEqual([])

    await act(async () => answer.answer(says('Tape piano is under Presets, Made: dark, with a long worn echo.')))
    await settled()
    expect(root().dataset.state).toBe('made')
    expect(line()!.textContent).toBe('Made “Tape piano”. It is under Presets, Made.')
    expect(line()!.getAttribute('role')).toBe('status')
    expect(view.onMade).toHaveBeenCalledExactlyOnceWith({ kind: 'instrument', name: 'Tape piano', id: 'made-tape-piano' })
    // It is kept, the field is clear for the next, and the row is free again.
    expect(view.page!.made.preset('made-tape-piano')).toMatchObject({ category: 'keys', instrument: TAPE_PIANO.instrument })
    expect(words().value).toBe('')
    expect(words().disabled).toBe(false)
    expect(start().disabled).toBe(true)

    // The words went as the person's, the brief beside them, the session under both.
    expect(content(requests[0])).toMatch(
      /^Make an instrument preset: a warm tape piano\n\n<from-the-page>\nThis came from the Make row of the browser's Presets list: [^]*\n<\/from-the-page>\n\n<session>\n/,
    )
    expect(content(requests[0])).toContain(makeBrief('instrument'))
    // What the save told the agent: the patch, measured.
    const result = JSON.parse((requests[1].messages[2] as { content: string }).content)
    expect(result).toMatchObject({ patchId: 'made-tape-piano', measured: { problems: [] } })
  })

  it('makes a chain of effects from the row of the Chains list', async () => {
    const { send, requests } = fakeSend(calls('', call('c1', 'save_chain', FOG_ECHO)), says('Fog echo is under Chains, Made.'))
    const view = setup({ mode: 'chains', send })
    write('a dark echo that falls into fog')
    fireEvent.click(start())
    await settled()
    expect(line()!.textContent).toBe('Made “Fog echo”. It is under Chains, Made.')
    expect(view.onMade).toHaveBeenCalledExactlyOnceWith({ kind: 'effect', name: 'Fog echo', id: 'made-fog-echo' })
    expect(content(requests[0]).startsWith('Make an effect preset: a dark echo that falls into fog\n\n<from-the-page>\n')).toBe(true)
    expect(content(requests[0])).toContain(makeBrief('effect'))
    expect(view.page!.made.chain('made-fog-echo')).toBeDefined()
  })

  it('names the last save when the agent tuned what it made, and only what it made for this row', async () => {
    const page = createTestHost()
    const tuned = { ...TAPE_PIANO, id: 'made-tape-piano', name: 'Warm tape piano', instrument: { deviceId: 'sine', params: { gain: 0.2 } } }
    const { send } = fakeSend(
      calls('', call('c1', 'save_preset', TAPE_PIANO)),
      // A script outside saves a chain while the agent thinks: not this row's.
      async () => {
        await runTool(page, 'save_chain', FOG_ECHO, 'script')
        return calls('Quieter.', call('c2', 'save_preset', tuned))
      },
      says('Done.'),
    )
    const view = setup({ page, mode: 'presets', send })
    write('a warm tape piano')
    enter()
    await settled()
    expect(line()!.textContent).toBe('Made “Warm tape piano”. It is under Presets, Made.')
    expect(view.onMade).toHaveBeenCalledExactlyOnceWith({ kind: 'instrument', name: 'Warm tape piano', id: 'made-tape-piano' })
    expect(page.made.snapshot.presets).toHaveLength(1)
  })

  it('says what was made of another kind than the one asked for, where that is all there is', async () => {
    const { send } = fakeSend(calls('', call('c1', 'save_chain', FOG_ECHO)), says('That is an effect, so I made a chain.'))
    const view = setup({ mode: 'presets', send })
    write('an echo')
    enter()
    await settled()
    expect(line()!.textContent).toBe('Made “Fog echo”. It is under Chains, Made.')
    expect(view.onMade).toHaveBeenCalledExactlyOnceWith({ kind: 'effect', name: 'Fog echo', id: 'made-fog-echo' })
  })
})

describe('Make: when nothing is made', () => {
  it('says what the agent said when it made nothing, and keeps the words to try again', async () => {
    const { send } = fakeSend(says('I could not find an instrument for that.'))
    const view = setup({ mode: 'presets', send })
    write('a tuba')
    enter()
    await settled()
    expect(root().dataset.state).toBe('failed')
    expect(line()!.textContent).toBe('I could not find an instrument for that.')
    expect(line()!.getAttribute('role')).toBe('alert')
    expect(words().value).toBe('a tuba')
    expect(start().disabled).toBe(false)
    expect(view.onMade).not.toHaveBeenCalled()
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('does not count a save that was refused', async () => {
    const mute = { ...TAPE_PIANO, instrument: { deviceId: 'sine', params: { gain: 0 } } }
    const { send, requests } = fakeSend(calls('', call('c1', 'save_preset', mute)), says('It came out silent.'))
    const view = setup({ mode: 'presets', send })
    write('nothing at all')
    enter()
    await settled()
    expect(line()!.textContent).toBe('It came out silent.')
    expect(view.onMade).not.toHaveBeenCalled()
    expect(view.page!.made.snapshot.presets).toEqual([])
    // The agent was told why, to try again or to say so.
    expect(JSON.parse((requests[1].messages[2] as { content: string }).content).error).toMatch(
      /^The preset is silent on the keys phrase/,
    )
  })

  it('says what went wrong when the server fails', async () => {
    const { send } = fakeSend(() => {
      throw new ChatError('The agent has no key on this server.')
    })
    setup({ mode: 'chains', send })
    write('a dark echo')
    enter()
    await settled()
    expect(root().dataset.state).toBe('failed')
    expect(line()!.textContent).toBe('The agent has no key on this server.')
    expect(words().value).toBe('a dark echo')
  })

  it('says it until something new is written, or the browser turns to another list', async () => {
    const { send } = fakeSend(says('I could not find an instrument for that.'), calls('', call('c1', 'save_preset', TAPE_PIANO)), says('Done.'))
    const view = setup({ mode: 'presets', send })
    write('a tuba')
    enter()
    await settled()
    expect(root().dataset.state).toBe('failed')
    // Other words: the line about the last ones goes.
    write('a warm tape piano')
    expect(root().dataset.state).toBe('idle')
    expect(line()).toBeNull()

    enter()
    await settled()
    expect(line()!.textContent).toBe('Made “Tape piano”. It is under Presets, Made.')
    // It holds while the list stays, and is gone on another.
    view.showList('presets')
    expect(line()!.textContent).toBe('Made “Tape piano”. It is under Presets, Made.')
    view.showList('chains')
    expect(root().dataset.state).toBe('idle')
    expect(line()).toBeNull()
    view.showList('presets')
    expect(line()).toBeNull()
  })

  it('keeps what it says when the agent itself turned the browser to the list it saved in', async () => {
    const answer = held()
    const { send, requests } = fakeSend(calls('', call('c1', 'save_chain', FOG_ECHO)), answer.reply)
    const view = setup({ mode: 'presets', send })
    write('a dark echo')
    enter()
    await eventually(() => expect(requests).toHaveLength(2))
    // The agent saved a chain for it, and save_chain turned the browser to Chains while the row was still making.
    expect(view.page!.page.browser.mode).toBe('chains')
    view.showList('chains')
    expect(root().dataset.state).toBe('making')
    expect(label().textContent).toBe('New chain')
    await act(async () => answer.answer(says('Done.')))
    await settled()
    expect(line()!.textContent).toBe('Made “Fog echo”. It is under Chains, Made.')
  })

  it('stops the agent on Stop, and says nothing was made', async () => {
    const { send } = fakeSend(hangs)
    const view = setup({ mode: 'presets', send })
    write('a warm tape piano')
    enter()
    await eventually(() => expect(root().dataset.state).toBe('making'))
    expect(line()!.textContent).toBe('Thinking')
    fireEvent.click(screen.getByTestId('make-stop'))
    await settled()
    expect(line()!.textContent).toBe('Stopped before anything was made.')
    expect(view.onMade).not.toHaveBeenCalled()
    expect(start().disabled).toBe(false)
  })

  it('keeps what was saved before a Stop, and says so', async () => {
    const { send } = fakeSend(calls('', call('c1', 'save_preset', TAPE_PIANO)), hangs)
    const view = setup({ mode: 'presets', send })
    write('a warm tape piano')
    enter()
    await eventually(() => expect(send).toHaveBeenCalledTimes(2))
    fireEvent.click(screen.getByTestId('make-stop'))
    await settled()
    expect(line()!.textContent).toBe('Made “Tape piano”. It is under Presets, Made.')
    expect(view.onMade).toHaveBeenCalledOnce()
  })
})

describe('Make: when it cannot be used', () => {
  it('is held while the agent works on something from its own pane, and free once that is done', async () => {
    const other = held()
    const { send } = fakeSend(other.reply, says('Done.'))
    const view = setup({ mode: 'presets', send })
    write('a warm tape piano')
    view.sayInPane('Make it light')
    expect(start().disabled).toBe(true)
    expect(line()!.textContent).toBe('The agent is at work on something else. Make is free once it is done.')
    expect(root().dataset.state).toBe('idle')
    // The field still takes words meanwhile.
    expect(words().disabled).toBe(false)
    enter()
    expect(send).toHaveBeenCalledTimes(1)
    expect(undescribedControls(view.container)).toEqual([])

    await act(async () => other.answer(says('It is light now.')))
    await eventually(() => expect(start().disabled).toBe(false))
    expect(line()).toBeNull()
  })

  // The line of a failed Make is an alert. Once the agent is busy elsewhere the row says that
  // instead, in the colour and the info text of a plain line: it kept the alert's role.
  it('does not call the busy agent’s line an alert after a Make that failed', async () => {
    const other = held()
    const { send } = fakeSend(says('I could not find an instrument for that.'), other.reply, says('Done.'))
    const view = setup({ mode: 'presets', send })
    write('a tuba')
    enter()
    await settled()
    expect(root().dataset.state).toBe('failed')
    expect(line()!.getAttribute('role')).toBe('alert')
    view.sayInPane('Make it light')
    expect(line()!.textContent).toBe('The agent is at work on something else. Make is free once it is done.')
    expect(root().dataset.state).toBe('failed')
    expect(line()!.getAttribute('role')).toBe('status')
    expect(line()!.className).not.toContain('text-al-danger')
    await act(async () => other.answer(says('It is light now.')))
    await eventually(() => expect(start().disabled).toBe(false))
  })

  it('is one dim line where there is no agent to ask, which says what is missing', () => {
    expect(makeUnavailable({ available: true, model: 'claude-test' })).toBeNull()
    expect(makeUnavailableShort({ available: true, model: 'claude-test' })).toBeNull()

    const noServer = setup({ server: null, mode: 'chains' })
    expect(root().dataset.state).toBe('unavailable')
    // One row, as at rest: the label, and the field saying why in a few words. Nothing to press.
    expect(root().children).toHaveLength(1)
    expect(line()).toBeNull()
    expect(label().textContent).toBe('New chain')
    expect(words().disabled).toBe(true)
    expect(words().placeholder).toBe('The agent is not in this build')
    expect(screen.queryByTestId('make-start')).toBeNull()
    expect(noServer.container.querySelectorAll('button')).toHaveLength(0)
    // The whole reason is a hover away, and in the info view with what the row is for.
    const why = 'Making in words needs the agent’s model, and this build runs without it.'
    expect(root().title).toBe(why)
    expect(findInfo(label(), noServer.container)!.entry.title).toBe('New chain')
    expect(findInfo(label(), noServer.container)!.entry.text).toContain(`Held: ${why} Makes a new chain of effects from a few words`)
    expect(findInfo(words(), noServer.container)!.entry.text).toBe(`Held: ${why}`)
    expect(undescribedControls(noServer.container)).toEqual([])
    noServer.unmount()

    const noKey = setup({ server: { available: false, model: 'claude-test' } })
    expect(words().placeholder).toBe('Needs the agent: Agent, top bar')
    expect(root().title).toBe('Making in words needs the agent, and it has no model key yet. Agent, in the top bar, says what to set.')
    noKey.unmount()

    const signedOut = setup({ server: { available: false, model: 'claude-test', signedOut: true } })
    expect(words().placeholder).toBe('Sign in to make one in words')
    expect(root().title).toBe('Sign in to make things in words: the agent’s model is reached through your account.')
    signedOut.unmount()

    // The desktop app finds the key itself, and Settings is where one is given.
    const none = {
      available: false,
      source: null,
      hint: null,
      automatic: true,
      passed: [],
      model: 'claude-test',
      modelFrom: 'default',
      models: [{ id: 'claude-test', name: 'Test' }],
    } as const
    const noKeyHere = setup({ server: { available: false, model: 'claude-test', key: none } })
    expect(words().placeholder).toBe('Needs a key: Settings, Agent key')
    expect(root().title).toBe('Making in words needs the agent, and the app has no API key yet. Agent key, in Settings, takes one.')
    noKeyHere.unmount()
    expect(makeUnavailable({ available: false, model: '', key: 'looking' })).toBe('Looking for an API key on this computer…')
    expect(makeUnavailableShort({ available: false, model: '', key: 'looking' })).toBe('Looking for an API key…')
    // The site, signed in, with a key nowhere: the account can be given one.
    const ownKey = { status: { source: null, hint: null }, busy: false, note: null, keep: async () => true, forget: async () => {} }
    expect(makeUnavailable({ available: false, model: 'claude-test', ownKey })).toBe(
      'Making in words needs the agent, and it has no API key yet. Agent key, in Settings, takes one of your own.',
    )
    expect(makeUnavailableShort({ available: false, model: 'claude-test', ownKey })).toBe('Needs a key: Settings, Agent key')
    expect(
      makeUnavailable({ available: true, model: 'claude-test', key: { ...none, available: true, source: 'shell', hint: '…0001' } }),
    ).toBeNull()
  })

  it('says why in words short enough for the field of a narrow pane', () => {
    const servers: (AgentServer | null)[] = [
      null,
      { available: false, model: 'claude-test' },
      { available: false, model: 'claude-test', signedOut: true },
      { available: false, model: '', key: 'looking' },
    ]
    for (const server of servers) expect(makeUnavailableShort(server)!.length).toBeLessThanOrEqual(32)
  })
})

describe('Make: the info view', () => {
  it('says what every control does, idle and with words written', () => {
    const view = setup()
    expect(undescribedControls(view.container)).toEqual([])
    write('rain on tin')
    expect(undescribedControls(view.container)).toEqual([])
    expect(findInfo(words(), view.container)!.entry.text).toContain('Enter')
  })

  it('says it after something was made, too', async () => {
    const { send } = fakeSend(calls('', call('c1', 'save_chain', FOG_ECHO)), says('Done.'))
    const view = setup({ mode: 'chains', send })
    write('a dark echo')
    enter()
    await settled()
    expect(root().dataset.state).toBe('made')
    expect(undescribedControls(view.container)).toEqual([])
  })
})

describe('madeBy', () => {
  const activity = (tool: string, result: unknown, ok = true): ToolActivity =>
    ({
      id: 1,
      tool,
      caller: 'window',
      arguments: {},
      outcome: ok ? { ok: true, result } : { ok: false, error: String(result) },
    }) as unknown as ToolActivity

  it('reads a made sound, preset or chain off the call that made it', () => {
    expect(madeBy(activity('create_sound', { soundId: 2_000_000_001, name: 'Rain on tin' }))).toEqual({
      kind: 'sample',
      name: 'Rain on tin',
      id: 2_000_000_001,
    })
    expect(madeBy(activity('update_sound', { soundId: 2_000_000_001, name: 'Rain, nearer' }))?.name).toBe('Rain, nearer')
    expect(madeBy(activity('generate_sound', { soundId: 2_000_000_002, name: 'Pad 12' }))?.kind).toBe('sample')
    expect(madeBy(activity('save_preset', { patchId: 'made-tape-piano', name: 'Tape piano' }))).toEqual({
      kind: 'instrument',
      name: 'Tape piano',
      id: 'made-tape-piano',
    })
    expect(madeBy(activity('save_chain', { patchId: 'made-fog-echo', name: 'Fog echo' }))?.kind).toBe('effect')
  })

  it('reads nothing off a call that failed, or one that made nothing', () => {
    expect(madeBy(activity('save_preset', 'The preset is silent.', false))).toBeNull()
    expect(madeBy(activity('measure_patch', { patchId: 'sine-halo', name: 'Sine halo' }))).toBeNull()
    expect(madeBy(activity('load_preset', { loaded: 'Sine halo' }))).toBeNull()
    expect(madeBy(activity('save_preset', null))).toBeNull()
    expect(madeBy(activity('save_preset', { patchId: 'made-x' }))).toBeNull()
  })
})
