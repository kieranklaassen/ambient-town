// @vitest-environment jsdom
//
// The agent pane over a model built by hand: what it shows for each state of
// the conversation, what its controls ask of the model, and its two places,
// docked in the shell and floating over the page.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { findInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { ToolActivity } from '@/agent/run'
import { memoryStorage } from '@/agent/testing'
import { AGENT_TOOLS, TOOL_AREAS } from '@/agent/tools'
import type { AgentKeyStatus } from '@/agent/desktop'
import AgentWindow, {
  AGENT_WINDOW_PLACE_KEY,
  failedWords,
  missingKeyWords,
  ownKeyWords,
  progressWords,
  summarizeArguments,
} from '@/pages/live/agent-window'
import type { AccountKey } from '@/pages/live/use-account-key'
import type { AgentWindowModel, TranscriptEntry } from '@/pages/live/use-agent'

import { undescribedControls } from './info-coverage'

beforeEach(() => {
  window.innerWidth = 1024
  window.innerHeight = 768
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

function buildModel(overrides: Partial<AgentWindowModel> = {}) {
  return {
    open: true,
    setOpen: vi.fn<AgentWindowModel['setOpen']>(),
    server: { available: true, model: 'claude-test' },
    entries: [],
    busy: false,
    progress: null,
    canResume: false,
    usage: { input: 0, output: 0 },
    send: vi.fn<AgentWindowModel['send']>(),
    ask: vi.fn<AgentWindowModel['ask']>(async () => ({ outcome: 'held' })),
    stop: vi.fn<AgentWindowModel['stop']>(),
    resume: vi.fn<AgentWindowModel['resume']>(),
    clear: vi.fn<AgentWindowModel['clear']>(),
    undoFor: vi.fn<AgentWindowModel['undoFor']>(() => null),
    undo: vi.fn<AgentWindowModel['undo']>(),
    ...overrides,
  } satisfies AgentWindowModel
}

function show(overrides: Partial<AgentWindowModel> = {}, storage: ReturnType<typeof memoryStorage> | null = null) {
  const model = buildModel(overrides)
  const view = render(<AgentWindow model={model} storage={storage} />)
  return { model, ...view }
}

/** The site, signed in, with a key neither in the account nor on the server. No key is ever in the page. */
function ownKey(overrides: Partial<AccountKey> = {}) {
  return {
    status: { source: null, hint: null },
    busy: false,
    note: null,
    keep: vi.fn<AccountKey['keep']>(() => Promise.resolve(true)),
    forget: vi.fn<AccountKey['forget']>(() => Promise.resolve()),
    ...overrides,
  } satisfies AccountKey
}

const input = () => screen.getByTestId('agent-input') as HTMLTextAreaElement

/** How an agent outside the page gets here, read with what it can do opened. */
function waysIn(): string | null {
  const what = screen.getAllByTestId('agent-group').find((group) => group.textContent?.startsWith('What it can do'))!
  if (what.getAttribute('aria-expanded') !== 'true') fireEvent.click(what)
  return screen.getByTestId('agent-outside-way').textContent
}

const type = (text: string) => fireEvent.change(input(), { target: { value: text } })

function activity(overrides: Partial<ToolActivity> = {}): ToolActivity {
  return {
    id: 1,
    caller: 'window',
    tool: 'set_theme',
    title: 'Change the colour scheme',
    arguments: { theme: 'paper' },
    outcome: { ok: true, result: { theme: 'paper' } },
    at: 0,
    ...overrides,
  }
}

describe('AgentWindow', () => {
  it('renders nothing while it is closed', () => {
    const { container } = show({ open: false, entries: [{ id: 1, kind: 'person', text: 'Hello' }] })
    expect(screen.queryByTestId('agent-window')).toBeNull()
    expect(container.innerHTML).toBe('')
  })

  it('is a dialog named Agent that names the model and waits for words', () => {
    show()
    const dialog = screen.getByTestId('agent-window')
    expect(dialog.getAttribute('role')).toBe('dialog')
    expect(dialog.getAttribute('aria-label')).toBe('Agent')
    expect(dialog.dataset.pane).toBe('floating')
    expect(screen.getByTestId('agent-status').textContent).toBe('ready')
    expect(screen.getByTestId('agent-status').title).toBe('The model is claude-test')
    expect(screen.getByTestId('agent-model').textContent).toBe('claude-test')
    expect(input().placeholder).toBe('Ask for a sound or a change')
    expect(input().disabled).toBe(false)
    expect(input().getAttribute('aria-label')).toBe('Message to the agent')
    expect(document.activeElement).toBe(input())
    expect(screen.queryByTestId('agent-unavailable')).toBeNull()
    expect(screen.queryByTestId('agent-busy')).toBeNull()
    expect(screen.queryByTestId('agent-resume')).toBeNull()
    expect(screen.queryByTestId('agent-usage')).toBeNull()
  })

  it('says the static build has no chat, and that an outside agent can still use the app', () => {
    const { model } = show({ server: null })
    const note = screen.getByTestId('agent-unavailable')
    expect(note.textContent).toContain('The chat needs the full app and a model key, and this build runs without them.')
    expect(note.textContent).toContain('An agent outside this page')
    expect(screen.getByTestId('agent-status').textContent).toBe('not available')
    expect(note.textContent).not.toContain('ANTHROPIC_API_KEY')
    // The two ways in stand with what can be done through them, for whoever opens that.
    expect(note.textContent).not.toContain('window.ambientLive')
    expect(waysIn()).toBe('A browser’s own assistant reaches them through WebMCP, and a script through window.ambientLive.')

    expect(screen.queryByTestId('agent-model')).toBeNull()
    expect(screen.queryByTestId('agent-suggestions')).toBeNull()
    expect(input().disabled).toBe(true)
    expect(input().placeholder).toBe('Not available here')
    expect((screen.getByTestId('agent-send') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.submit(input().closest('form')!)
    expect(model.send).not.toHaveBeenCalled()
  })

  it('names the key to set when the server has none', () => {
    const { model } = show({ server: { available: false, model: 'claude-test' } })
    const note = screen.getByTestId('agent-unavailable')
    expect(note.textContent).toContain('The agent has no API key yet.')
    expect(note.textContent).toContain('ANTHROPIC_API_KEY')
    expect(note.textContent).toContain('(the model is claude-test)')
    expect(waysIn()).toContain('window.ambientLive')
    expect(screen.getByTestId('agent-model').textContent).toBe('claude-test')
    expect(screen.queryByTestId('agent-suggestions')).toBeNull()
    expect(input().disabled).toBe(true)

    // Nothing is sent even if the composer somehow held words.
    fireEvent.change(input(), { target: { value: 'Hello' } })
    fireEvent.submit(input().closest('form')!)
    expect(model.send).not.toHaveBeenCalled()
  })

  it('takes a key of the person’s own where they are signed in and neither they nor the server has one', async () => {
    const key = ownKey()
    const { model, container } = show({ server: { available: false, model: 'claude-test', ownKey: key } })
    const ask = screen.getByTestId('agent-own-key-ask')
    expect(ask.textContent).toBe(ownKeyWords(key))
    expect(ask.textContent).toContain('Paste an Anthropic API key of your own below and press Keep.')
    expect(ask.textContent).toContain('kept encrypted with your account and is not shown again')
    // The server's own way is still said, after the field, and so is what works from outside.
    expect(container.textContent).toContain('Whoever runs the server can give it a key instead: ANTHROPIC_API_KEY')
    expect(container.textContent).toContain('(the model is claude-test)')
    expect(waysIn()).toContain('window.ambientLive')
    expect(screen.queryByTestId('agent-own-key-note')).toBeNull()

    const field = screen.getByTestId('agent-own-key') as HTMLInputElement
    const keep = screen.getByTestId('agent-own-key-keep') as HTMLButtonElement
    expect(field.type).toBe('text')
    expect(keep.disabled).toBe(true)
    fireEvent.change(field, { target: { value: 'sk-ant-api03-made-up-for-the-tests-0004' } })
    fireEvent.click(keep)
    expect(key.keep).toHaveBeenCalledExactlyOnceWith('sk-ant-api03-made-up-for-the-tests-0004')
    await vi.waitFor(() => expect(field.value).toBe(''))
    // The chat itself still waits for the server's word that it can talk.
    expect(input().disabled).toBe(true)
    expect(model.send).not.toHaveBeenCalled()
    expect(undescribedControls(container)).toEqual([])
  })

  it('says why the server did not keep what was pasted, and keeps it in the field', async () => {
    const key = ownKey({
      note: 'That is a Claude Code login, not an API key. It is not used here.',
      keep: vi.fn<AccountKey['keep']>(() => Promise.resolve(false)),
    })
    const { container } = show({ server: { available: false, model: 'claude-test', ownKey: key } })
    const said = screen.getByTestId('agent-own-key-note')
    expect(said.getAttribute('role')).toBe('alert')
    expect(said.textContent).toBe('That is a Claude Code login, not an API key. It is not used here.')
    const field = screen.getByTestId('agent-own-key') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'sk-ant-oat01-made-up' } })
    // Until the server's answer is in and the page has drawn again: only then could the field have been emptied.
    await act(async () => {
      fireEvent.submit(field.closest('form')!)
    })
    expect(key.keep).toHaveBeenCalledTimes(1)
    expect(field.value).toBe('sk-ant-oat01-made-up')
    expect(undescribedControls(container)).toEqual([])
  })

  it('asks for the key again where the server can no longer read the one it kept', () => {
    const key = ownKey({ status: { source: null, hint: '…0004', unreadable: true } })
    show({ server: { available: false, model: 'claude-test', ownKey: key } })
    expect(screen.getByTestId('agent-own-key-ask').textContent).toContain('can no longer be read. Paste it again below')
  })

  it('has no field for a key while nobody is signed in, or once the agent can talk', () => {
    const signedOut = show({ server: { available: false, model: 'claude-test', signedOut: true, ownKey: ownKey() } })
    expect(screen.queryByTestId('agent-own-key')).toBeNull()
    signedOut.unmount()
    show({ server: { available: true, model: 'claude-test', ownKey: ownKey({ status: { source: 'account', hint: '…0004' } }) } })
    expect(screen.queryByTestId('agent-own-key')).toBeNull()
    expect(screen.queryByTestId('agent-unavailable')).toBeNull()
    expect(input().disabled).toBe(false)
  })

  it('says in the desktop app that no key was found on the computer, and the one thing to do', () => {
    const none: AgentKeyStatus = {
      available: false,
      source: null,
      hint: null,
      automatic: true,
      passed: [],
      model: 'claude-test',
      modelFrom: 'default',
      models: [{ id: 'claude-test', name: 'Test' }],
    }
    const { model } = show({ server: { available: false, model: 'claude-test', key: none } })
    const note = screen.getByTestId('agent-unavailable')
    const words = screen.getAllByTestId('agent-no-key').map((line) => line.textContent)
    expect(words).toEqual(missingKeyWords(none))
    expect(words[0]).toContain('No API key was found on this computer.')
    expect(words[0]).toContain('Use key on clipboard under Agent key in Settings')
    expect(words.at(-1)).toContain('Being signed in to Claude Code does not count.')
    // There is no server here whose environment could be set.
    expect(note.textContent).not.toContain('restart')
    expect(waysIn()).toContain('window.ambientLive')
    expect(note.getAttribute('data-lm-info')).toContain('Agent key in Settings')
    expect(input().disabled).toBe(true)
    fireEvent.submit(input().closest('form')!)
    expect(model.send).not.toHaveBeenCalled()
    expect(undescribedControls(screen.getByTestId('agent-window'))).toEqual([])
  })

  it('says what the desktop app left alone, and why a Claude Code login is not a key', () => {
    const none = {
      available: false,
      source: null,
      hint: null,
      automatic: true,
      model: 'claude-test',
      modelFrom: 'default',
      models: [{ id: 'claude-test', name: 'Test' }],
    } as const
    expect(missingKeyWords('looking')).toEqual(['Looking for an API key on this computer…'])
    expect(missingKeyWords({ ...none, passed: ['login', 'gateway', 'admin'] })).toEqual([
      'No API key was found on this computer. Create an API key in the Claude Console (platform.claude.com), copy it, and press Use key on clipboard under Agent key in Settings.',
      'A key that is for a gateway, not for Anthropic, was found and left alone.',
      'An admin key was found and left alone: it cannot ask a model anything.',
      'A Claude Code login was found and left alone. Anthropic keeps that login for Claude Code itself, so another app may not run on it.',
    ])
    const off = missingKeyWords({ ...none, automatic: false, passed: [] })
    expect(off).toHaveLength(1)
    expect(off[0]).toContain('Agent key in Settings is off')
  })

  it('waits without a model’s name while the desktop app is still looking for its key', () => {
    show({ server: { available: false, model: '', key: 'looking' } })
    expect(screen.getByTestId('agent-no-key').textContent).toBe('Looking for an API key on this computer…')
    expect(screen.getByTestId('agent-status').title).toBe('')
    expect(input().disabled).toBe(true)
  })

  it('talks in the desktop app once a key was found', () => {
    const found: AgentKeyStatus = {
      available: true,
      source: 'shell',
      hint: '…0001',
      automatic: true,
      passed: [],
      model: 'claude-test',
      modelFrom: 'default',
      models: [{ id: 'claude-test', name: 'Test' }],
    }
    show({ server: { available: true, model: 'claude-test', key: found } })
    expect(screen.queryByTestId('agent-unavailable')).toBeNull()
    expect(screen.getByTestId('agent-status').textContent).toBe('ready')
    expect(input().disabled).toBe(false)
    // The window says nothing of the key: Settings does.
    expect(screen.getByTestId('agent-window').textContent).not.toContain('0001')
  })

  it('lists what still works from outside where it cannot talk: every tool, by area', () => {
    show({ server: null })
    const [works, ...others] = screen.getAllByTestId('agent-group')
    expect(others).toHaveLength(0)
    expect(works.textContent).toBe(`What it can do${AGENT_TOOLS.length}`)

    // A list to look something up in: shut until its head is pressed.
    expect(works.getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('agent-outside-area')).toBeNull()
    fireEvent.click(works)
    const areas = screen.getAllByTestId('agent-outside-area')
    expect(areas.map((row) => row.firstElementChild!.textContent)).toEqual(TOOL_AREAS.map((area) => area.label))
    expect(areas.reduce((count, row) => count + Number(row.lastElementChild!.textContent), 0)).toBe(AGENT_TOOLS.length)
    expect(areas[1].title).toContain('undo')

    // The head folds its list away again.
    fireEvent.click(works)
    expect(works.getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('agent-outside-area')).toBeNull()
  })

  it('still shows what outside agents did when the window itself cannot talk', () => {
    show({
      server: null,
      entries: [
        { id: 1, kind: 'tool', activity: activity({ caller: 'script' }) },
        { id: 2, kind: 'tool', activity: activity({ id: 2, caller: 'webmcp' }) },
      ],
    })
    expect(screen.getByTestId('agent-unavailable')).toBeTruthy()
    expect(screen.getAllByTestId('agent-group')[1].textContent).toBe('Done from outside2')
    const rows = screen.getAllByTestId('agent-tool-row')
    expect(rows).toHaveLength(2)
    // A step looks and opens as it does in a conversation.
    fireEvent.click(rows[0].querySelector('button')!)
    expect(rows[0].querySelector('pre')).toBeTruthy()
  })

  it('shows the last few of many steps that follow one another, and keeps the ones before them behind a line', () => {
    const step = (id: number, ok = true): TranscriptEntry => ({
      id,
      kind: 'tool',
      activity: activity({ id, outcome: ok ? { ok: true, result: {} } : { ok: false, error: 'No such sound.' } }),
    })
    const { container } = show({ entries: [step(1), step(2, false), step(3), step(4), step(5), step(6), step(7)] })
    const shown = () => screen.getAllByTestId('agent-tool-row')
    const earlier = screen.getByTestId('agent-earlier')
    expect(shown()).toHaveLength(4)
    // One that failed is told of while it is out of sight.
    expect(earlier.textContent).toBe('3 earlier steps, 1 failed')
    expect(earlier.getAttribute('aria-expanded')).toBe('false')
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(earlier)
    expect(shown()).toHaveLength(7)
    expect(shown().map((row) => row.dataset.ok)).toEqual(['true', 'false', 'true', 'true', 'true', 'true', 'true'])
    expect(earlier.getAttribute('aria-expanded')).toBe('true')
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(earlier)
    expect(shown()).toHaveLength(4)
  })

  it('folds no short stretch, and starts a new one where something was said', () => {
    const step = (id: number): TranscriptEntry => ({ id, kind: 'tool', activity: activity({ id }) })
    show({ entries: [step(1), step(2), step(3), step(4), step(5), { id: 6, kind: 'agent', text: 'And now the bells.' }, step(7), step(8), step(9)] })
    expect(screen.queryByTestId('agent-earlier')).toBeNull()
    expect(screen.getAllByTestId('agent-tool-row')).toHaveLength(8)
  })

  it('names who asked for steps once, over the first of them, and says where the window’s own go on', () => {
    const { container } = show({
      entries: [
        { id: 1, kind: 'tool', activity: activity({ id: 1, caller: 'window' }) },
        { id: 2, kind: 'tool', activity: activity({ id: 2, caller: 'script' }) },
        { id: 3, kind: 'tool', activity: activity({ id: 3, caller: 'script' }) },
        { id: 4, kind: 'tool', activity: activity({ id: 4, caller: 'webmcp' }) },
        { id: 5, kind: 'tool', activity: activity({ id: 5, caller: 'window' }) },
      ],
    })
    const lines = [...container.querySelectorAll('.al-agent__by, [data-testid="agent-tool-row"]')].map((line) =>
      line.classList.contains('al-agent__by') ? line.textContent : 'step',
    )
    // The window's own need no name while nobody else has asked for anything.
    expect(lines).toEqual(['step', 'By a script', 'step', 'step', 'By an assistant in the browser', 'step', 'By the agent here', 'step'])
    expect(undescribedControls(container)).toEqual([])
  })

  it('offers things to ask for on an empty transcript, and sends the one that is clicked', () => {
    const { model } = show()
    const suggestions = within(screen.getByTestId('agent-suggestions')).getAllByTestId('agent-suggestion')
    expect(suggestions).toHaveLength(4)
    expect(suggestions.every((row) => row.tagName === 'BUTTON')).toBe(true)
    expect(screen.getByTestId('agent-group').textContent).toBe('Try4')
    expect(suggestions[3].textContent).toBe('What is on the timeline right now?')
    fireEvent.click(suggestions[3])
    expect(model.send).toHaveBeenCalledTimes(1)
    expect(model.send).toHaveBeenCalledWith('What is on the timeline right now?')
  })

  it('puts the suggestions away once the conversation has begun', () => {
    show({ entries: [{ id: 1, kind: 'person', text: 'Hello' }] })
    expect(screen.queryByTestId('agent-suggestions')).toBeNull()
  })

  it('sends what was typed on Enter and empties the composer', () => {
    const { model } = show()
    type('Make a slow pad')
    fireEvent.keyDown(input(), { key: 'Enter' })
    expect(model.send).toHaveBeenCalledTimes(1)
    expect(model.send).toHaveBeenCalledWith('Make a slow pad')
    expect(input().value).toBe('')
  })

  it('leaves Shift+Enter to start a new line, and Enter alone while a word is being composed', () => {
    const { model } = show()
    type('First line')
    expect(fireEvent.keyDown(input(), { key: 'Enter', shiftKey: true })).toBe(true)
    expect(fireEvent.keyDown(input(), { key: 'Enter', isComposing: true })).toBe(true)
    expect(fireEvent.keyDown(input(), { key: 'a' })).toBe(true)
    expect(model.send).not.toHaveBeenCalled()
    expect(input().value).toBe('First line')

    // Enter alone is taken by the window, so no line break goes in.
    expect(fireEvent.keyDown(input(), { key: 'Enter' })).toBe(false)
    expect(model.send).toHaveBeenCalledTimes(1)
  })

  it('sends with the Send button, which points at the composer while there are no words', () => {
    const { model } = show()
    const send = screen.getByTestId('agent-send') as HTMLButtonElement
    expect(send.disabled).toBe(false)
    // Filled is what a press does now: with nothing written there is nothing to send.
    expect(send.className).not.toContain('al-agent__send--ready')
    input().blur()
    fireEvent.click(send)
    expect(model.send).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(input())
    type('   ')
    fireEvent.keyDown(input(), { key: 'Enter' })
    expect(model.send).not.toHaveBeenCalled()
    expect(send.className).not.toContain('al-agent__send--ready')

    type('Paint it across the first half')
    expect(send.className).toContain('al-agent__send--ready')
    fireEvent.click(send)
    expect(model.send).toHaveBeenCalledTimes(1)
    expect(model.send).toHaveBeenCalledWith('Paint it across the first half')
    expect(input().value).toBe('')
    expect(send.className).not.toContain('al-agent__send--ready')
  })

  it('shows Stop beside how far the agent is while it works, and keeps what is typed meanwhile', () => {
    const { model } = show({
      busy: true,
      progress: { done: 0, running: null },
      canResume: true,
      entries: [{ id: 1, kind: 'person', text: 'Make a pad' }],
    })
    const send = screen.getByTestId('agent-send') as HTMLButtonElement
    expect(send.disabled).toBe(true)
    expect(send.className).not.toContain('al-agent__send--ready')
    expect(screen.getByTestId('agent-status').textContent).toBe('working')
    expect(input().placeholder).toBe('Add to this, or ask for a change')
    expect(screen.getByTestId('agent-busy').textContent).toBe('Thinking')
    expect(screen.getByTestId('agent-busy').getAttribute('role')).toBe('status')
    expect(screen.queryByTestId('agent-tool-running')).toBeNull()
    // Try again waits until the work in hand is over.
    expect(screen.queryByTestId('agent-resume')).toBeNull()

    type('And then a bell')
    fireEvent.keyDown(input(), { key: 'Enter' })
    expect(model.send).not.toHaveBeenCalled()
    expect(input().value).toBe('And then a bell')
    // Written, and still not to be sent: Send stays unfilled until the agent has finished.
    expect(send.className).not.toContain('al-agent__send--ready')

    fireEvent.click(screen.getByTestId('agent-stop'))
    expect(model.stop).toHaveBeenCalledTimes(1)
    expect(model.send).not.toHaveBeenCalled()
  })

  it('lists what the person said, what the agent said and the notes, in order', () => {
    const entries: TranscriptEntry[] = [
      { id: 1, kind: 'person', text: 'Make a pad' },
      { id: 2, kind: 'agent', text: 'Here is a glassy one.\nIt loops.' },
      { id: 3, kind: 'note', text: 'Stopped.', tone: 'plain' },
      { id: 4, kind: 'person', text: 'Carry on' },
      { id: 5, kind: 'note', text: 'The server could not be reached.', tone: 'error' },
    ]
    show({ entries })
    const rows = Array.from(screen.getByTestId('agent-transcript').children) as HTMLElement[]
    // Each thing said comes after who said it.
    expect(rows.map((row) => [row.dataset.testid, row.textContent])).toEqual([
      ['agent-said-person', 'YouMake a pad'],
      ['agent-said-agent', 'AgentHere is a glassy one.\nIt loops.'],
      ['agent-note', 'Stopped.'],
      ['agent-said-person', 'YouCarry on'],
      ['agent-note', 'The server could not be reached.'],
    ])

    const [plain, error] = screen.getAllByTestId('agent-note')
    expect(plain.getAttribute('role')).toBe('status')
    expect(plain.className).not.toContain('al-agent__note--alarm')
    expect(error.getAttribute('role')).toBe('alert')
    expect(error.className).toContain('al-agent__note--alarm')
    expect(screen.getByRole('alert').textContent).toBe('The server could not be reached.')
  })

  it('shows every tool call as a row that opens onto what was asked and what came back', () => {
    show({
      entries: [
        { id: 1, kind: 'tool', activity: activity() },
        {
          id: 2,
          kind: 'tool',
          activity: activity({
            id: 2,
            tool: 'add_strokes',
            title: 'Paint strokes',
            arguments: { soundId: 2000000000, strokes: [{}, {}, {}] },
            outcome: { ok: false, error: 'There is no sound 2000000000. Call list_sounds for the ids there are.' },
          }),
        },
      ],
    })
    const [done, failed] = screen.getAllByTestId('agent-tool-row')

    expect(done.dataset.tool).toBe('set_theme')
    expect(done.dataset.ok).toBe('true')
    const summary = done.querySelector('button')!
    expect(summary.textContent).toBe('Change the colour schemepaper')
    // Shut until it is asked for.
    expect(summary.getAttribute('aria-expanded')).toBe('false')
    expect(done.querySelector('pre')).toBeNull()
    fireEvent.click(summary)
    expect(summary.getAttribute('aria-expanded')).toBe('true')
    expect(done.querySelector('pre')!.textContent).toBe(
      'set_theme {\n "theme": "paper"\n}\n\n{\n "theme": "paper"\n}',
    )
    expect(done.querySelector('p')).toBeNull()

    expect(failed.dataset.tool).toBe('add_strokes')
    expect(failed.dataset.ok).toBe('false')
    // One that failed says why, in the place of what it was given. What to do about it is said to the agent.
    expect(failed.querySelector('button')!.textContent).toBe('Paint strokesThere is no sound 2000000000.')
    fireEvent.click(failed.querySelector('button')!)
    expect(failed.querySelector('p')!.textContent).toBe(
      'There is no sound 2000000000. Call list_sounds for the ids there are.',
    )
    // A failed call has no result to show under its arguments.
    expect(failed.querySelector('pre')!.textContent).toBe(
      `add_strokes ${JSON.stringify({ soundId: 2000000000, strokes: [{}, {}, {}] }, null, 1)}`,
    )
  })

  it('goes by the name an outside agent gave, and says in words what each kind of caller is', () => {
    const { container } = show({
      entries: [
        { id: 1, kind: 'tool', activity: activity({ id: 1, caller: 'bridge', agent: 'Harbour' }) },
        { id: 2, kind: 'tool', activity: activity({ id: 2, caller: 'bridge' }) },
        { id: 3, kind: 'tool', activity: activity({ id: 3, caller: 'station' }) },
      ],
    })
    const callers = [...container.querySelectorAll('[title="Called by an agent outside this window"]')]
    expect(callers.map((line) => line.textContent)).toEqual(['By Harbour', 'By an agent outside the app', 'By another station'])
  })

  it('says why a step failed in words of the page, and a tool there is not by its name in words', () => {
    expect(failedWords('There is no stroke 7. Call list_strokes for the ids there are.')).toBe('There is no stroke 7.')
    expect(failedWords('Those arguments do not fit add_strokes: soundId is missing')).toBe('It was asked for in a way that does not fit: soundId is missing')
    expect(failedWords('set_theme needs a name.')).toBe('“Change the colour scheme” needs a name.')
    expect(failedWords('There is no tool make_waves.')).toBe('There is no tool make_waves.')
    show({ entries: [{ id: 1, kind: 'tool', activity: activity({ tool: 'make_waves', title: 'make_waves', arguments: {}, outcome: { ok: false, error: 'There is no tool make_waves.' } }) }] })
    expect(screen.getByTestId('agent-tool-row').querySelector('.al-agent__did')!.textContent).toBe('Make waves')
  })

  it('shows the call that runs now as a step of its own, and counts the steps in words', () => {
    show({
      busy: true,
      progress: { done: 4, running: { tool: 'create_sound', title: 'Make a sound', arguments: { name: 'Harbour bells' } } },
      entries: [{ id: 1, kind: 'person', text: 'Make three sounds' }],
    })
    const running = screen.getByTestId('agent-tool-running')
    expect(running.dataset.tool).toBe('create_sound')
    expect(running.textContent).toBe('Make a soundHarbour bells')
    expect(screen.getByTestId('agent-busy').textContent).toBe('Step 5')
  })

  it('stands the words of a step on one baseline, the step that runs now too', () => {
    show({
      busy: true,
      progress: { done: 1, running: { tool: 'create_sound', title: 'Make a sound', arguments: { name: 'Harbour bells' } } },
      entries: [{ id: 1, kind: 'tool', activity: activity({ caller: 'script' }) }],
    })
    // Centred, words of two sizes (who asked is a size down) sat at two heights. The mark is not a word: it keeps to the middle.
    const sheet = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/over.css'), 'utf8')
    const rule = (name: string) => new RegExp(`\\.sg-grid \\.${name} \\{([^}]*)\\}`).exec(sheet)?.[1]
    expect(rule('al-agent__step')).toMatch(/align-items: baseline;/)
    expect(rule('al-agent__mark')).toMatch(/align-self: center;/)
    const rows = [screen.getByTestId('agent-tool-row').querySelector('button')!, screen.getByTestId('agent-tool-running')]
    for (const row of rows) {
      expect(row.classList).toContain('al-agent__step')
      expect(row.querySelector('[aria-hidden="true"]')!.classList).toContain('al-agent__mark')
    }
    // Each says by its mark how it went.
    expect(rows.map((row) => row.querySelector<HTMLElement>('.al-agent__mark')!.dataset.state)).toEqual(['done', 'running'])
  })

  it('offers Undo on a step the history can still take back, and says how far it reaches', () => {
    const painted = activity({ id: 1, tool: 'add_strokes', title: 'Paint strokes', steps: [4] })
    const later = activity({ id: 2, tool: 'add_strokes', title: 'Paint strokes', steps: [5] })
    const gone = activity({ id: 3, tool: 'add_strokes', title: 'Paint strokes', steps: [6] })
    const read = activity({ id: 4, tool: 'list_strokes', title: 'Read the field' })
    const reach = new Map<number, ReturnType<AgentWindowModel['undoFor']>>([
      [1, { changes: 3 }],
      [2, { changes: 1 }],
      [3, 'undone'],
    ])
    const { model, ...view } = show({
      undoFor: vi.fn<AgentWindowModel['undoFor']>((asked) => reach.get(asked.id) ?? null),
      entries: [painted, later, gone, read].map((entry, index) => ({ id: index + 1, kind: 'tool', activity: entry })),
    })
    const rows = screen.getAllByTestId('agent-tool-row')
    const undo = (row: HTMLElement) => within(row).queryByTestId('agent-undo')

    expect(undo(rows[0])!.title).toBe('Take this step back, and the 2 changes made after it')
    reach.set(1, { changes: 2 })
    view.rerender(<AgentWindow model={{ ...model }} storage={null} />)
    expect(undo(rows[0])!.title).toBe('Take this step back, and the change made after it')
    expect(undo(rows[1])!.title).toBe('Take this step back')
    expect(undo(rows[2])).toBeNull()
    expect(within(rows[2]).getByTestId('agent-undone').textContent).toBe('Undone')
    expect(within(rows[2]).queryByTestId('agent-gone')).toBeNull()
    // A step of a piece that made way for another was not undone, and its row does not say it was.
    reach.set(3, 'gone')
    view.rerender(<AgentWindow model={{ ...model }} storage={null} />)
    expect(undo(rows[2])).toBeNull()
    expect(within(rows[2]).queryByTestId('agent-undone')).toBeNull()
    const earlier = within(rows[2]).getByTestId('agent-gone')
    expect(earlier.textContent).toBe('Earlier piece')
    expect(findInfo(earlier, document.body)?.entry.text).toMatch(/^This step was made in the piece that was here before/)
    reach.set(3, 'undone')
    view.rerender(<AgentWindow model={{ ...model }} storage={null} />)
    // A call that left nothing in the history has nothing to offer.
    expect(undo(rows[3])).toBeNull()
    expect(within(rows[3]).queryByTestId('agent-undone')).toBeNull()

    fireEvent.click(undo(rows[0])!)
    expect(model.undo).toHaveBeenCalledTimes(1)
    expect(model.undo).toHaveBeenCalledWith(painted)
    // Undo is not the row's own click: the call stays shut.
    expect(rows[0].querySelector('pre')).toBeNull()
  })

  it('offers Try again when the last message got no answer', () => {
    const { model } = show({
      canResume: true,
      entries: [
        { id: 1, kind: 'person', text: 'Make a pad' },
        { id: 2, kind: 'note', text: 'The server could not be reached.', tone: 'error' },
      ],
    })
    const again = screen.getByTestId('agent-resume')
    expect(again.textContent).toBe('Try again')
    fireEvent.click(again)
    expect(model.resume).toHaveBeenCalledTimes(1)
    expect(model.send).not.toHaveBeenCalled()
  })

  it('shows what the conversation has cost once it has cost something', () => {
    show({ usage: { input: 12345, output: 678 } })
    expect(screen.getByTestId('agent-usage').textContent).toBe(
      `${(12345).toLocaleString()} tokens read, ${(678).toLocaleString()} written`,
    )
  })

  it('starts a new conversation with New, which has nothing to do on an empty one', () => {
    const empty = show()
    expect((screen.getByTestId('agent-new') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(screen.getByTestId('agent-new'))
    expect(empty.model.clear).not.toHaveBeenCalled()
    empty.unmount()

    const { model } = show({ entries: [{ id: 1, kind: 'person', text: 'Hello' }] })
    const button = screen.getByTestId('agent-new') as HTMLButtonElement
    expect(button.disabled).toBe(false)
    fireEvent.click(button)
    expect(model.clear).toHaveBeenCalledTimes(1)
  })

  it('closes with its ×', () => {
    const { model } = show()
    const close = screen.getByTestId('agent-close')
    expect(close.getAttribute('aria-label')).toBe('Close the agent window')
    fireEvent.click(close)
    expect(model.setOpen).toHaveBeenCalledTimes(1)
    expect(model.setOpen).toHaveBeenCalledWith(false)
  })

  it('says in the info view what every control does', () => {
    // Nothing said yet: the things to ask for.
    const empty = show()
    expect(screen.getAllByTestId('agent-suggestion')).toHaveLength(4)
    expect(undescribedControls(empty.container)).toEqual([])
    empty.unmount()

    // A conversation while the agent works: steps done, undone, failed and from outside, each opened.
    const working = show({
      busy: true,
      progress: { done: 3, running: { tool: 'create_sound', title: 'Make a sound', arguments: { name: 'Bells' } } },
      usage: { input: 120, output: 30 },
      undoFor: vi.fn<AgentWindowModel['undoFor']>((asked) =>
        asked.id === 1 ? { changes: 2 } : asked.id === 2 ? 'undone' : null,
      ),
      entries: [
        { id: 1, kind: 'person', text: 'Paint it' },
        { id: 2, kind: 'tool', activity: activity({ id: 1, steps: [4] }) },
        { id: 3, kind: 'tool', activity: activity({ id: 2, steps: [5], caller: 'webmcp' }) },
        { id: 4, kind: 'tool', activity: activity({ id: 3, outcome: { ok: false, error: 'There is no such sound.' } }) },
        { id: 5, kind: 'agent', text: 'Painted.' },
      ],
    })
    for (const row of screen.getAllByTestId('agent-tool-row')) fireEvent.click(row.querySelector('button')!)
    expect(screen.getByTestId('agent-undo')).toBeTruthy()
    expect(screen.getByTestId('agent-stop')).toBeTruthy()
    expect(undescribedControls(working.container)).toEqual([])
    working.unmount()

    // Stopped short of an answer: Try again.
    const stopped = show({
      canResume: true,
      entries: [
        { id: 1, kind: 'person', text: 'Paint it' },
        { id: 2, kind: 'note', text: 'Stopped.', tone: 'plain' },
      ],
    })
    expect(screen.getByTestId('agent-resume')).toBeTruthy()
    expect(undescribedControls(stopped.container)).toEqual([])
    stopped.unmount()

    // No chat here: what works from outside, and what an outside agent did.
    const outside = show({
      server: null,
      entries: [{ id: 1, kind: 'tool', activity: activity({ caller: 'script' }) }],
    })
    expect(screen.getAllByTestId('agent-group')).toHaveLength(2)
    expect(undescribedControls(outside.container)).toEqual([])
  })
})

describe('progressWords', () => {
  it('says thinking until a call runs, then which step it is, and never a total', () => {
    expect(progressWords(null)).toBe('Working')
    expect(progressWords({ done: 0, running: null })).toBe('Thinking')
    const running = { tool: 'add_strokes', title: 'Paint strokes', arguments: {} }
    expect(progressWords({ done: 0, running })).toBe('Step 1')
    expect(progressWords({ done: 4, running })).toBe('Step 5')
    expect(progressWords({ done: 5, running: null })).toBe('Step 5 done, thinking')
  })
})

describe('AgentWindow docked', () => {
  function dock(overrides: Partial<AgentWindowModel> = {}, canDock = true, docked = true) {
    const model = buildModel(overrides)
    const onDockedChange = vi.fn<(docked: boolean) => void>()
    render(
      <AgentWindow
        model={model}
        storage={null}
        docked={docked}
        canDock={canDock}
        onDockedChange={onDockedChange}
        style={{ ['--sg-col' as string]: 54 }}
      >
        <button type="button" data-testid="divider" />
      </AgentWindow>,
    )
    return { model, onDockedChange }
  }

  it('is put away while focus mode has the shell: still there, with its conversation, and not shown', () => {
    const model = buildModel()
    const view = render(
      <AgentWindow model={model} storage={null} docked away canDock onDockedChange={() => {}} style={{}}>
        <button type="button" data-testid="divider" />
      </AgentWindow>,
    )
    const pane = screen.getByTestId('agent-window')
    expect(pane.dataset.pane).toBe('docked')
    expect(pane.hasAttribute('data-away')).toBe(true)
    expect(pane.className.split(' ')).toContain('hidden')
    expect(pane.className.split(' ')).not.toContain('flex')
    view.rerender(
      <AgentWindow model={model} storage={null} docked canDock onDockedChange={() => {}} style={{}}>
        <button type="button" data-testid="divider" />
      </AgentWindow>,
    )
    expect(screen.getByTestId('agent-window')).toBe(pane)
    expect(pane.hasAttribute('data-away')).toBe(false)
    expect(pane.className.split(' ')).toContain('flex')
  })

  describe('keeps the newest row in view', () => {
    const steps = (count: number): TranscriptEntry[] =>
      // With a word said after each: steps that follow one another are one stretch, which folds.
      Array.from({ length: count }, (_, index): TranscriptEntry[] => [
        { id: 2 * index + 1, kind: 'tool', activity: activity({ id: index + 1, caller: 'bridge' }) },
        { id: 2 * index + 2, kind: 'agent', text: 'Done.' },
      ]).flat()
    // One model for each length of the conversation: a draw with no new row hands the pane the rows it had.
    const models = new Map([0, 3, 40, 90].map((count) => [count, buildModel({ entries: steps(count) })]))
    const pane = (count: number, place: { docked?: boolean; away?: boolean } = {}) => (
      <AgentWindow
        model={models.get(count)!}
        storage={null}
        docked={place.docked ?? true}
        away={place.away ?? false}
        canDock
        onDockedChange={() => {}}
        style={{}}
      />
    )

    /**
     * Nothing is laid out here, so the list is given a browser's measures: as
     * tall as its rows, seen through a pane that is taller docked than
     * floating and has no height while it is put away, and scrolled no further
     * than its end. Answers how much of the rows is under the fold.
     */
    function laidOut(list: HTMLElement): () => number {
      const shell = () => list.closest<HTMLElement>('[data-testid="agent-window"]')
      const away = () => shell()?.dataset.away !== undefined
      const rowsPx = () => (away() ? 0 : list.querySelectorAll('[data-testid="agent-tool-row"]').length * 20)
      const viewPx = () => (away() ? 0 : shell()?.dataset.pane === 'docked' ? 500 : 400)
      let at = 0
      Object.defineProperties(list, {
        scrollHeight: { configurable: true, get: rowsPx },
        clientHeight: { configurable: true, get: viewPx },
        scrollTop: {
          configurable: true,
          get: () => at,
          set: (top: number) => {
            at = Math.max(0, Math.min(top, rowsPx() - viewPx()))
          },
        },
      })
      return () => Math.max(0, rowsPx() - viewPx() - at)
    }

    it('as rows come, and when it is back from focus mode with rows that came meanwhile', () => {
      const view = render(pane(3))
      const list = screen.getByTestId('agent-transcript')
      const underTheFold = laidOut(list)
      view.rerender(pane(40))
      expect(list.scrollTop).toBe(300)
      expect(underTheFold()).toBe(0)
      // Focus mode takes the shell, and an agent from outside goes on working.
      view.rerender(pane(40, { away: true }))
      view.rerender(pane(90, { away: true }))
      // The person leaves focus mode: no row comes with that.
      view.rerender(pane(90))
      expect(screen.getAllByTestId('agent-tool-row')).toHaveLength(90)
      expect(underTheFold()).toBe(0)
    })

    it('and leaves a list scrolled up by hand where it is read, when no row comes with the change', () => {
      const view = render(pane(3))
      const list = screen.getByTestId('agent-transcript')
      const underTheFold = laidOut(list)
      view.rerender(pane(90))
      expect(underTheFold()).toBe(0)
      // The person scrolls up to an old row.
      list.scrollTop = 200
      fireEvent.scroll(list)
      // Into focus mode and out of it, then popped out: nothing came, and the old row is still what is read.
      view.rerender(pane(90, { away: true }))
      view.rerender(pane(90))
      expect(list.scrollTop).toBe(200)
      view.rerender(pane(90, { docked: false }))
      expect(list.scrollTop).toBe(200)
      // Scrolled back to the end by hand, it is kept there again.
      list.scrollTop = 1800 - 400
      fireEvent.scroll(list)
      view.rerender(pane(90))
      expect(underTheFold()).toBe(0)
    })

    it('and starts at the top while there is no row yet: what it says first is read first', () => {
      const view = render(pane(3))
      const list = screen.getByTestId('agent-transcript')
      Object.defineProperties(list, {
        scrollHeight: { configurable: true, value: 900 },
        clientHeight: { configurable: true, value: 400 },
      })
      view.rerender(pane(40))
      expect(list.scrollTop).toBe(900)
      view.rerender(pane(0))
      expect(list.scrollTop).toBe(0)
      view.rerender(pane(0, { docked: false }))
      expect(list.scrollTop).toBe(0)
    })

    it('when it is popped out as a window, which is shorter than the pane', () => {
      const view = render(pane(3))
      const underTheFold = laidOut(screen.getByTestId('agent-transcript'))
      view.rerender(pane(90))
      expect(underTheFold()).toBe(0)
      view.rerender(pane(90, { docked: false }))
      expect(screen.getByTestId('agent-window').dataset.pane).toBe('floating')
      expect(underTheFold()).toBe(0)
    })
  })

  it('is a pane of the shell where the shell puts it, with its divider, and not a dialog', () => {
    dock()
    const pane = screen.getByTestId('agent-window')
    expect(pane.dataset.pane).toBe('docked')
    expect(pane.getAttribute('role')).toBeNull()
    expect(pane.getAttribute('aria-label')).toBe('Agent')
    expect(pane.className).toContain('workstation-region')
    expect(pane.className).not.toContain('fixed')
    expect(pane.style.getPropertyValue('--sg-col')).toBe('54')
    expect(pane.style.left).toBe('')
    expect(pane.style.width).toBe('')
    expect(within(pane).getByTestId('divider')).toBeTruthy()
    expect(screen.queryByTitle('Drag to move')).toBeNull()
  })

  it('leaves the keys to the instrument when it comes back open with the page', () => {
    dock()
    expect(document.activeElement).not.toBe(input())
  })

  it('pops out with Float', () => {
    const { onDockedChange } = dock()
    expect(screen.queryByTestId('agent-dock')).toBeNull()
    fireEvent.click(screen.getByTestId('agent-float'))
    expect(onDockedChange).toHaveBeenCalledTimes(1)
    expect(onDockedChange).toHaveBeenCalledWith(false)
  })

  it('docks again with Dock, which a page too narrow for the pane holds back', () => {
    const wide = dock({}, true, false)
    expect(screen.queryByTestId('agent-float')).toBeNull()
    expect(screen.queryByTestId('divider')).toBeNull()
    fireEvent.click(screen.getByTestId('agent-dock'))
    expect(wide.onDockedChange).toHaveBeenCalledWith(true)
    cleanup()

    const narrow = dock({}, false, false)
    const button = screen.getByTestId('agent-dock') as HTMLButtonElement
    expect(button.disabled).toBe(true)
    expect(button.title).toBe('The page is too narrow to dock the agent')
    fireEvent.click(button)
    expect(narrow.onDockedChange).not.toHaveBeenCalled()
  })

  it('says in the info view what every control does, docked and held back from docking', () => {
    // The divider is this file's stand-in for the page's own, which says what it resizes.
    const missing = () =>
      undescribedControls(screen.getByTestId('agent-window')).filter((name) => name !== '[data-testid="divider"]')
    dock()
    expect(screen.getByTestId('agent-float')).toBeTruthy()
    expect(missing()).toEqual([])
    cleanup()

    dock({}, false, false)
    expect((screen.getByTestId('agent-dock') as HTMLButtonElement).disabled).toBe(true)
    expect(missing()).toEqual([])
  })
})

describe('AgentWindow place', () => {
  const place = () => {
    const { left, top, width } = screen.getByTestId('agent-window').style
    return { left, top, width }
  }
  const bar = () => screen.getByTitle('Drag to move')

  // jsdom has no pointer capture, which the title bar takes when a drag begins.
  const capture = vi.fn<HTMLElement['setPointerCapture']>()
  beforeEach(() => {
    capture.mockClear()
    HTMLElement.prototype.setPointerCapture = capture
  })
  afterEach(() => {
    delete (HTMLElement.prototype as Partial<HTMLElement>).setPointerCapture
  })

  it('opens in the top right corner under the header, on the grid', () => {
    show()
    expect(place()).toEqual({ left: '620px', top: '60px', width: '380px' })
    // On a screen narrower than the window it is the screen's width, not cut off at its edge.
    expect(screen.getByTestId('agent-window').style.maxWidth).toBe('100vw')
  })

  it('opens where it was left, snapped to the grid and kept on screen', () => {
    const storage = memoryStorage()
    storage.setItem(AGENT_WINDOW_PLACE_KEY, JSON.stringify({ left: 203, top: 97 }))
    const left = show({}, storage)
    expect(place()).toMatchObject({ left: '200px', top: '100px' })
    left.unmount()

    // A place saved on a larger screen: as far right and down as this one goes.
    storage.setItem(AGENT_WINDOW_PLACE_KEY, JSON.stringify({ left: 5000, top: 5000 }))
    const far = show({}, storage)
    expect(place()).toMatchObject({ left: '640px', top: '720px' })
    far.unmount()

    storage.setItem(AGENT_WINDOW_PLACE_KEY, JSON.stringify({ left: -300, top: -300 }))
    const off = show({}, storage)
    expect(place()).toMatchObject({ left: '0px', top: '40px' })
    off.unmount()

    for (const unreadable of ['not json', '{"left":"12"}', 'null']) {
      storage.setItem(AGENT_WINDOW_PLACE_KEY, unreadable)
      const view = show({}, storage)
      expect(place(), unreadable).toMatchObject({ left: '620px', top: '60px' })
      view.unmount()
    }
  })

  it('moves by its title bar and remembers where it was put', () => {
    const storage = memoryStorage()
    show({}, storage)

    fireEvent.pointerDown(bar(), { pointerId: 1, clientX: 700, clientY: 50 })
    expect(capture).toHaveBeenCalledWith(1)
    // Another pointer does not move it.
    fireEvent.pointerMove(bar(), { pointerId: 2, clientX: 100, clientY: 100 })
    expect(place()).toMatchObject({ left: '620px', top: '60px' })

    fireEvent.pointerMove(bar(), { pointerId: 1, clientX: 497, clientY: 212 })
    expect(place()).toMatchObject({ left: '420px', top: '220px' })
    expect(storage.getItem(AGENT_WINDOW_PLACE_KEY)).toBeNull()

    fireEvent.pointerUp(bar(), { pointerId: 1, clientX: 497, clientY: 212 })
    expect(JSON.parse(storage.getItem(AGENT_WINDOW_PLACE_KEY)!)).toEqual({ left: 420, top: 220 })

    // Let go: a pointer passing over the bar moves nothing.
    fireEvent.pointerMove(bar(), { pointerId: 1, clientX: 0, clientY: 0 })
    expect(place()).toMatchObject({ left: '420px', top: '220px' })
  })

  it('does not start a move from a press on New or ×', () => {
    show()
    fireEvent.pointerDown(screen.getByTestId('agent-close'), { pointerId: 1, clientX: 990, clientY: 50 })
    fireEvent.pointerMove(bar(), { pointerId: 1, clientX: 400, clientY: 300 })
    expect(capture).not.toHaveBeenCalled()
    expect(place()).toMatchObject({ left: '620px', top: '60px' })
  })

  it('stays on screen when the browser window gets smaller', () => {
    show()
    window.innerWidth = 800
    fireEvent(window, new Event('resize'))
    expect(place()).toMatchObject({ left: '420px', top: '60px' })
  })
})

describe('summarizeArguments', () => {
  it('says one word alone, and of several each with its name in words, joined by dots', () => {
    expect(summarizeArguments({ theme: 'paper' })).toBe('paper')
    expect(summarizeArguments({ stripView: 'mix', theme: 'paper' })).toBe('strip view mix · theme paper')
    expect(summarizeArguments({ strokeId: null })).toBe('no stroke')
  })

  it('says a number with its name and its unit, and a switch as on or off', () => {
    expect(summarizeArguments({ soundId: 7, loop: true, gainDb: -6.5 })).toBe('sound 7 · loop on · gain -6.5 dB')
    expect(summarizeArguments({ startSec: 8, snap: false })).toBe('start 8 s · snap off')
    // A number by itself says nothing: it keeps its name.
    expect(summarizeArguments({ limit: 40 })).toBe('limit 40')
  })

  it('counts a list and names an object without opening it', () => {
    expect(summarizeArguments({ strokes: [{ startSec: 0 }, { startSec: 8 }], name: 'Rain' })).toBe(
      '2 strokes · name Rain',
    )
    expect(summarizeArguments({ strokes: [{ startSec: 0 }] })).toBe('1 stroke')
    expect(summarizeArguments({ patch: { instrument: { deviceId: 'ember' } }, notes: [] })).toBe('patch · 0 notes')
  })

  it('cuts a long value short', () => {
    const exactly = 'x'.repeat(24)
    expect(summarizeArguments({ name: exactly })).toBe(exactly)
    expect(summarizeArguments({ name: `${exactly}y` })).toBe(`${'x'.repeat(23)}…`)
    expect(summarizeArguments({ query: 'a slow glassy pad in D minor', limit: 5 })).toBe('query a slow glassy pad in D … · limit 5')
  })

  it('has nothing to say for no arguments, or for something that is not an object', () => {
    expect(summarizeArguments({})).toBe('')
    expect(summarizeArguments(null)).toBe('')
    expect(summarizeArguments(undefined)).toBe('')
    expect(summarizeArguments('paper')).toBe('')
    expect(summarizeArguments(7)).toBe('')
  })
})
