// @vitest-environment jsdom
//
// The MIDI block as a keyboard player meets it: connect once and whatever is
// plugged in plays, the sustain pedal holds, the choice is back on the next
// visit, and a connected Push is left to its own block.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'

import { parsePushPortName, type ControlSurface, type StorageLike } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { createLiveControlSurface } from '@/audio/live-controls'
import MidiControls, { ALL_INPUTS, MIDI_STORAGE_KEY, type MidiLink } from '@/pages/live/midi-controls'

import { undescribedControls } from './info-coverage'

interface FakePort {
  id: string
  name: string
  manufacturer: string
  state: string
  type: 'input'
  onmidimessage: ((event: { data: Uint8Array }) => void) | null
}

const port = (id: string, name: string): FakePort => ({
  id,
  name,
  manufacturer: 'Fakes',
  state: 'connected',
  type: 'input',
  onmidimessage: null,
})

/** The browser's MIDI with these keyboards plugged in; `asked` counts requests for access. */
function midi(ports: FakePort[], permission: 'granted' | 'prompt' = 'prompt') {
  const access = {
    inputs: new Map(ports.map((entry) => [entry.id, entry])),
    outputs: new Map(),
    onstatechange: null as (() => void) | null,
  }
  const browser = { asked: 0 }
  Object.defineProperty(navigator, 'requestMIDIAccess', {
    value: async () => {
      browser.asked += 1
      return access
    },
    configurable: true,
  })
  Object.defineProperty(navigator, 'permissions', {
    value: { query: async () => ({ state: permission }) },
    configurable: true,
  })
  return {
    access,
    browser,
    plug: (entry: FakePort) =>
      act(() => {
        access.inputs.set(entry.id, entry)
        access.onstatechange?.()
      }),
    unplug: (entry: FakePort) =>
      act(() => {
        entry.state = 'disconnected'
        access.inputs.delete(entry.id)
        access.onstatechange?.()
      }),
  }
}

let played: string[]

beforeEach(() => {
  played = []
})

afterEach(() => {
  cleanup()
  delete (navigator as { requestMIDIAccess?: unknown }).requestMIDIAccess
  delete (navigator as { permissions?: unknown }).permissions
})

function block(
  options: {
    storage?: StorageLike | null
    hidePort?: (name: string) => boolean
    enabled?: boolean
    surface?: ControlSurface
    onInputsChange?: (count: number) => void
    onLinkChange?: (link: MidiLink) => void
  } = {},
) {
  const surface = options.surface ?? createLiveControlSurface(() => null, { storage: null })
  return (
    <MidiControls
      enabled={options.enabled ?? true}
      surface={surface}
      onNoteOn={(note, _frequency, gain) => played.push(`on ${note} ${gain.toFixed(2)}`)}
      onNoteOff={(note, gone) => played.push(gone ? `cut ${note}` : `off ${note}`)}
      onHand={(note, axis, value) => played.push(`${axis} ${note} ${value.toFixed(2)}`)}
      fingersFor={(source) => ({
        play: (events) => {
          for (const event of events) if (event.type !== 'move') played.push(event.type === 'down' ? `${source} finger on ${event.note}` : `${source} finger up`)
        },
        cut: () => played.push(`${source} let go`),
      })}
      onSustain={(down) => played.push(down ? 'pedal down' : 'pedal up')}
      onKeep={() => played.push('keep')}
      storage={options.storage}
      hidePort={options.hidePort}
      onInputsChange={options.onInputsChange}
      onLinkChange={options.onLinkChange}
    />
  )
}

const connect = () =>
  act(async () => {
    fireEvent.click(screen.getByRole('button', { name: 'Connect MIDI' }))
  })
const picker = () => screen.getByTestId('midi-input-select') as HTMLSelectElement
const options = () => Array.from(picker().options).map((option) => option.textContent)
const pick = (value: string) =>
  act(async () => {
    fireEvent.change(picker(), { target: { value } })
  })
const send = (from: FakePort, ...bytes: number[]) => act(() => from.onmidimessage?.({ data: new Uint8Array(bytes) }))
/** Lets what a mount started (the permission check, the connection) run to its end. */
const settle = () => act(() => new Promise<void>((resolve) => setTimeout(resolve, 20)))

describe('the hands on a MIDI port', () => {
  it('bend what a keyboard holds with its wheel, and a key struck under a held wheel starts bent', async () => {
    const keys = port('1', 'Keys')
    midi([keys])
    render(block())
    await connect()
    send(keys, 0x90, 60, 127)
    send(keys, 0xe0, 127, 127)
    send(keys, 0x90, 64, 127)
    expect(played.filter((line) => line.startsWith('on'))).toEqual(['on 60 0.80', 'on 64 0.80'])
    expect(played).toContain('bend 60 2.00')
    expect(played[played.length - 1]).toBe('bend 64 2.00')
  })

  it('leave a wheel that is mapped to a control to it', async () => {
    const keys = port('1', 'Keys')
    midi([keys])
    const surface = createLiveControlSurface(() => null, { storage: null })
    surface.map({ source: { kind: 'pitchbend', channel: 1 }, target: { kind: 'action', id: 'freeze.hold' } })
    render(block({ surface }))
    await connect()
    send(keys, 0x90, 60, 127)
    send(keys, 0xe0, 127, 127)
    expect(played.some((line) => line.startsWith('bend'))).toBe(false)
  })

  it('play finger by finger from a controller with a channel for each, and let go when it is pulled', async () => {
    const fingers = port('7', 'Fingers')
    const { unplug } = midi([fingers])
    render(block())
    await connect()
    // The message by which it says its fingers have fifteen channels.
    for (const [controller, value] of [[101, 0], [100, 6], [6, 15]]) send(fingers, 0xb0, controller, value)
    send(fingers, 0x91, 60, 127)
    send(fingers, 0x92, 60, 127)
    send(fingers, 0x81, 60, 0)
    expect(played).toEqual(['midi:7 finger on 60', 'midi:7 finger on 60', 'midi:7 finger up'])
    unplug(fingers)
    expect(played[played.length - 1]).toBe('midi:7 let go')
  })
})

describe('a MIDI keyboard', () => {
  it('plays as soon as MIDI is connected, with every keyboard listened to', async () => {
    const keys = port('1', 'Keystation 61')
    const pads = port('2', 'Pads')
    midi([keys, pads])
    render(block())
    await connect()
    expect(options()).toEqual(['All inputs', 'Keystation 61', 'Pads', 'None'])
    expect(picker().value).toBe(ALL_INPUTS)
    send(keys, 0x90, 60, 127)
    send(pads, 0x90, 36, 64)
    send(keys, 0x80, 60, 0)
    send(pads, 0x80, 36, 0)
    // How hard a key is hit is how loud it is.
    expect(played).toEqual(['on 60 0.80', 'on 36 0.40', 'off 60', 'off 36'])
  })

  it('plays when it is plugged in later, and the others go on playing', async () => {
    const keys = port('1', 'Keystation 61')
    const { plug, unplug } = midi([keys])
    render(block())
    await connect()
    const late = port('2', 'Piano')
    await plug(late)
    expect(options()).toEqual(['All inputs', 'Keystation 61', 'Piano', 'None'])
    send(late, 0x90, 48, 100)
    send(keys, 0x90, 60, 100)
    expect(played.filter((entry) => entry.startsWith('on')).map((entry) => entry.slice(0, 5))).toEqual(['on 48', 'on 60'])
    await unplug(late)
    expect(options()).toEqual(['All inputs', 'Keystation 61', 'None'])
    send(keys, 0x90, 62, 100)
    expect(played.at(-1)).toMatch(/^on 62/)
  })

  it('waits with nothing plugged in, and takes the first keyboard that is', async () => {
    const { plug } = midi([])
    render(block())
    await connect()
    expect(picker().value).toBe(ALL_INPUTS)
    expect(screen.getByText(/plays as soon as it is plugged in/)).toBeTruthy()
    const keys = port('1', 'Keystation 61')
    await plug(keys)
    send(keys, 0x90, 60, 100)
    expect(played.at(-1)).toMatch(/^on 60/)
  })

  it('holds with the sustain pedal, and lets go when its keyboard is no longer listened to', async () => {
    const keys = port('1', 'Keystation 61')
    midi([keys])
    render(block())
    await connect()
    played.length = 0
    send(keys, 0xb0, 64, 127)
    send(keys, 0xb0, 64, 0)
    // Another controller is no pedal.
    send(keys, 0xb0, 1, 127)
    expect(played).toEqual(['pedal down', 'pedal up'])
    send(keys, 0xb0, 64, 100)
    await pick('')
    expect(played).toEqual(['pedal down', 'pedal up', 'pedal down', 'pedal up'])
  })

  it('keeps two keyboards apart: each holds its own keys and its own pedal', async () => {
    const keys = port('1', 'Keystation 61')
    const piano = port('2', 'Piano')
    midi([keys, piano])
    render(block())
    await connect()
    played.length = 0
    send(keys, 0x90, 60, 127)
    // The same key again from the same keyboard is no second press; from the other one it is.
    send(keys, 0x90, 60, 127)
    send(piano, 0x90, 60, 127)
    expect(played).toEqual(['on 60 0.80', 'on 60 0.80'])
    // Each release ends its own press, so the first keyboard's hold outlasts the second's.
    send(piano, 0x80, 60, 0)
    send(piano, 0x80, 60, 0)
    expect(played).toEqual(['on 60 0.80', 'on 60 0.80', 'off 60'])
    send(keys, 0x80, 60, 0)
    expect(played).toEqual(['on 60 0.80', 'on 60 0.80', 'off 60', 'off 60'])

    // The sustain is down while either pedal is.
    played.length = 0
    send(keys, 0xb0, 64, 127)
    send(piano, 0xb0, 64, 127)
    send(keys, 0xb0, 64, 0)
    expect(played).toEqual(['pedal down'])
    send(piano, 0xb0, 64, 0)
    expect(played).toEqual(['pedal down', 'pedal up'])
  })

  it('lets the sustain go when its pedal is given to a control while it is down', async () => {
    const keys = port('1', 'Keystation 61')
    midi([keys])
    const surface = createLiveControlSurface(() => null, { storage: null })
    render(block({ surface }))
    await connect()
    played.length = 0
    send(keys, 0xb0, 64, 127)
    expect(played).toEqual(['pedal down'])
    // MIDI Map with a control picked, and the foot comes up: the pedal is that control's from here on.
    act(() => surface.beginLearn({ kind: 'action', id: 'marker.set' }))
    send(keys, 0xb0, 64, 0)
    expect(surface.table).toHaveLength(1)
    // It no longer says when it comes up, so what it held is let go of now, not held for good.
    expect(played).toEqual(['pedal down', 'pedal up'])
    send(keys, 0xb0, 64, 127)
    send(keys, 0xb0, 64, 0)
    expect(played).toEqual(['pedal down', 'pedal up'])
  })

  it('keeps again at the next press of a keep pedal that was a control\'s for a while, taken while it was down', async () => {
    const keys = port('1', 'Keystation 61')
    midi([keys])
    const surface = createLiveControlSurface(() => null, { storage: null })
    render(block({ surface }))
    await connect()
    played.length = 0
    // The middle pedal goes down: Keep.
    send(keys, 0xb0, 66, 127)
    expect(played).toEqual(['keep'])
    // MIDI Map with a control picked, and the foot comes up: the pedal is that control's.
    const target = { kind: 'action', id: 'marker.set' } as const
    act(() => surface.beginLearn(target))
    send(keys, 0xb0, 66, 0)
    expect(surface.table).toHaveLength(1)
    send(keys, 0xb0, 66, 127)
    send(keys, 0xb0, 66, 0)
    expect(played).toEqual(['keep'])
    // The mapping is taken away again: the pedal keeps once more, from its first press.
    act(() => surface.unmap(target))
    expect(surface.table).toHaveLength(0)
    send(keys, 0xb0, 66, 127)
    expect(played).toEqual(['keep', 'keep'])
  })

  it('cuts nothing a keyboard holds when another is plugged in or pulled', async () => {
    const keys = port('1', 'Keystation 61')
    const { plug, unplug } = midi([keys])
    render(block())
    await connect()
    played.length = 0
    send(keys, 0x90, 60, 127)
    send(keys, 0xb0, 64, 127)
    const late = port('2', 'Piano')
    await plug(late)
    send(late, 0x90, 48, 127)
    expect(played).toEqual(['on 60 0.80', 'pedal down', 'on 48 0.80'])
    // The one that is pulled lets go of its own key, as one the pedal is not to
    // hold; the other's key and pedal stay.
    await unplug(late)
    expect(played).toEqual(['on 60 0.80', 'pedal down', 'on 48 0.80', 'cut 48'])
    send(keys, 0x80, 60, 0)
    send(keys, 0xb0, 64, 0)
    expect(played.slice(4)).toEqual(['off 60', 'pedal up'])
  })

  it('takes a picked keyboard up again when its cable goes back in', async () => {
    const pads = port('2', 'Pads')
    const { plug, unplug } = midi([port('1', 'Keystation 61'), pads])
    const storage = memoryStorage()
    render(block({ storage }))
    await connect()
    await pick('2')
    send(pads, 0x90, 36, 127)
    await unplug(pads)
    expect(played.at(-1)).toBe('cut 36')
    expect(picker().value).toBe('')
    // Back under another id, as some browsers hand it out.
    const again = port('7', 'Pads')
    await plug(again)
    expect(picker().value).toBe('7')
    send(again, 0x90, 38, 127)
    expect(played.at(-1)).toBe('on 38 0.80')
    expect(JSON.parse(storage.data.get(MIDI_STORAGE_KEY)!)).toEqual({ connected: true, input: 'Pads' })

    // None that the person picked stays None, whatever is plugged in.
    await pick('')
    await unplug(again)
    await plug(port('8', 'Pads'))
    expect(picker().value).toBe('')
  })

  it('listens to one keyboard alone when that is picked', async () => {
    const keys = port('1', 'Keystation 61')
    const pads = port('2', 'Pads')
    midi([keys, pads])
    render(block())
    await connect()
    await pick('2')
    played.length = 0
    send(keys, 0x90, 60, 100)
    send(pads, 0x90, 36, 100)
    expect(played.map((entry) => entry.slice(0, 5))).toEqual(['on 36'])
  })

  it('counts the keyboards that are listened to: all of them, the picked one, none with None', async () => {
    midi([port('1', 'Keystation 61'), port('2', 'Pads')])
    const counts: number[] = []
    render(block({ onInputsChange: (count) => counts.push(count) }))
    expect(counts.at(-1)).toBe(0)
    await connect()
    expect(counts.at(-1)).toBe(2)
    await pick('2')
    expect(counts.at(-1)).toBe(1)
    await pick('')
    expect(counts.at(-1)).toBe(0)
  })

  it('tells the page how MIDI stands and hands it the press that mends it, so MIDI Map can connect a controller', async () => {
    const pads = port('2', 'Pads')
    const { access, plug, unplug } = midi([])
    const told: MidiLink[] = []
    const say = (link: MidiLink) => told.push(link)
    const { rerender } = render(block({ enabled: false, onLinkChange: say }))
    await settle()
    expect(told.at(-1)!.state).toBe('held')
    rerender(block({ onLinkChange: say }))
    await settle()
    expect(told.at(-1)!.state).toBe('off')
    // The browser may put its question to the person first: the page is told that it waits.
    let answer!: () => void
    Object.defineProperty(navigator, 'requestMIDIAccess', { value: () => new Promise((resolve) => { answer = () => resolve(access) }), configurable: true })
    await act(async () => told.at(-1)!.connect())
    expect(told.at(-1)!.state).toBe('asking')
    await act(async () => answer())
    expect(told.at(-1)!.state).toBe('empty')
    await plug(pads)
    expect(told.at(-1)!.state).toBe('on')
    // With None picked nothing on the controller reaches the page: the press listens to all of them again.
    await pick('')
    expect(told.at(-1)!.state).toBe('unheard')
    await act(async () => told.at(-1)!.connect())
    expect(picker().value).toBe(ALL_INPUTS)
    expect(told.at(-1)!.state).toBe('on')
    await unplug(access.inputs.get('2')!)
    expect(told.at(-1)!.state).toBe('empty')
  })

  it('tells the page of a browser that refuses, and of one with no MIDI', async () => {
    const told: string[] = []
    const say = (link: MidiLink) => told.push(link.state)
    midi([])
    Object.defineProperty(navigator, 'requestMIDIAccess', { value: () => Promise.reject(new DOMException('no', 'NotAllowedError')), configurable: true })
    render(block({ onLinkChange: say }))
    await connect()
    expect(told.at(-1)).toBe('refused')
    cleanup()
    delete (navigator as { requestMIDIAccess?: unknown }).requestMIDIAccess
    render(block({ onLinkChange: say }))
    await settle()
    expect(told.at(-1)).toBe('none')
  })

  it('says in the info view what every control does, before and after MIDI is connected', async () => {
    const { unplug } = midi([port('1', 'Keystation 61')])
    const { container } = render(block())
    expect(screen.getByRole('button', { name: 'Connect MIDI' })).toBeTruthy()
    expect(undescribedControls(container)).toEqual([])
    await connect()
    expect(options()).toEqual(['All inputs', 'Keystation 61', 'None'])
    expect(undescribedControls(container)).toEqual([])
    // With nothing plugged in the picker says so, and is still described.
    await unplug(port('1', 'Keystation 61'))
    expect(screen.getByText(/plays as soon as it is plugged in/)).toBeTruthy()
    // The list is named for whoever hears the page: what is seen beside it is the part it stands in.
    expect(screen.getByRole('combobox', { name: 'MIDI input' })).toBe(picker())
    expect(undescribedControls(container)).toEqual([])
  })

  it('says in the info view what the button does while audio has not started, and after the browser refused', async () => {
    midi([port('1', 'Keystation 61')])
    const { container, rerender } = render(block({ enabled: false }))
    expect((screen.getByRole('button', { name: 'Connect MIDI' }) as HTMLButtonElement).disabled).toBe(true)
    expect(undescribedControls(container)).toEqual([])

    Object.defineProperty(navigator, 'requestMIDIAccess', {
      value: async () => {
        throw new Error('SecurityError')
      },
      configurable: true,
    })
    rerender(block())
    await connect()
    const refused = screen.getByTestId('midi-status')
    expect(refused.textContent).toMatch(/MIDI permission denied/)
    // The note is no control, and has its entry all the same.
    expect(refused.getAttribute('data-lm-info')).toBeTruthy()
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('coming back', () => {
  it('connects by itself and picks the same keyboard, once the browser no longer asks', async () => {
    const storage = memoryStorage()
    const pads = port('2', 'Pads')
    const first = midi([port('1', 'Keystation 61'), pads], 'granted')
    const { unmount } = render(block({ storage }))
    await settle()
    // Never connected: nothing happens by itself.
    expect(first.browser.asked).toBe(0)
    await connect()
    await pick('2')
    expect(JSON.parse(storage.data.get(MIDI_STORAGE_KEY)!)).toEqual({ connected: true, input: 'Pads' })
    unmount()

    // The next visit: the same keyboard under another id.
    const again = port('9', 'Pads')
    const second = midi([port('8', 'Keystation 61'), again], 'granted')
    render(block({ storage }))
    await settle()
    expect(second.browser.asked).toBe(1)
    expect(picker().value).toBe('9')
    send(again, 0x90, 36, 100)
    expect(played.at(-1)).toMatch(/^on 36/)
  })

  it('plays every keyboard while the one picked earlier is away, and remembers it', async () => {
    const storage = memoryStorage()
    storage.setItem(MIDI_STORAGE_KEY, JSON.stringify({ connected: true, input: 'Pads' }))
    const keys = port('1', 'Keystation 61')
    midi([keys], 'granted')
    render(block({ storage }))
    await settle()
    expect(picker().value).toBe(ALL_INPUTS)
    send(keys, 0x90, 60, 100)
    expect(played.at(-1)).toMatch(/^on 60/)
    expect(JSON.parse(storage.data.get(MIDI_STORAGE_KEY)!)).toEqual({ connected: true, input: 'Pads' })
  })

  it('does not ask for MIDI by itself, and waits for audio', async () => {
    const storage = memoryStorage()
    storage.setItem(MIDI_STORAGE_KEY, JSON.stringify({ connected: true, input: ALL_INPUTS }))
    const asking = midi([port('1', 'Keystation 61')], 'prompt')
    const { unmount } = render(block({ storage }))
    await settle()
    expect(asking.browser.asked).toBe(0)
    expect(screen.getByRole('button', { name: 'Connect MIDI' })).toBeTruthy()
    unmount()

    const allowed = midi([port('1', 'Keystation 61')], 'granted')
    const { rerender } = render(block({ storage, enabled: false }))
    await settle()
    expect(allowed.browser.asked).toBe(0)
    rerender(block({ storage }))
    await settle()
    expect(allowed.browser.asked).toBe(1)
    expect(picker().value).toBe(ALL_INPUTS)
  })

  it('says in the info view what the picker does when MIDI came back by itself', async () => {
    const storage = memoryStorage()
    storage.setItem(MIDI_STORAGE_KEY, JSON.stringify({ connected: true, input: 'Pads' }))
    midi([port('1', 'Keystation 61'), port('2', 'Pads')], 'granted')
    const { container } = render(block({ storage }))
    await settle()
    expect(picker().value).toBe('2')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('next to a Push', () => {
  it('leaves a connected Push out, and offers it again once it is let go of', async () => {
    const live = port('1', 'Ableton Push 3 Live Port')
    const pads = port('3', 'Pads')
    midi([live, port('2', 'Ableton Push 3 User Port'), pads])
    const isPush = (name: string) => parsePushPortName(name) !== null
    const { rerender } = render(block())
    await connect()
    expect(options()).toEqual(['All inputs', 'Ableton Push 3 Live Port', 'Ableton Push 3 User Port', 'Pads', 'None'])
    // As a plain keyboard the Push's pads are notes like any other.
    send(live, 0x90, 36, 100)
    expect(played.at(-1)).toMatch(/^on 36/)

    // Connected as a Push, its own block plays it: here it is neither listed nor heard.
    rerender(block({ hidePort: isPush }))
    await settle()
    expect(options()).toEqual(['All inputs', 'Pads', 'None'])
    expect(picker().value).toBe(ALL_INPUTS)
    expect(live.onmidimessage).toBeNull()
    send(pads, 0x90, 40, 100)
    expect(played.at(-1)).toMatch(/^on 40/)

    rerender(block())
    await settle()
    expect(options()).toEqual(['All inputs', 'Ableton Push 3 Live Port', 'Ableton Push 3 User Port', 'Pads', 'None'])
    expect(live.onmidimessage).not.toBeNull()
  })

  it('lets go of a Push that was picked by name when it is connected as a Push', async () => {
    const live = port('1', 'Ableton Push 3 Live Port')
    midi([live, port('3', 'Pads')])
    const { rerender } = render(block())
    await connect()
    await pick('1')
    rerender(block({ hidePort: (name) => parsePushPortName(name) !== null }))
    await settle()
    expect(picker().value).toBe('')
    expect(live.onmidimessage).toBeNull()

    // Let go of as a Push, it is the picked keyboard again.
    rerender(block())
    await settle()
    expect(picker().value).toBe('1')
    expect(live.onmidimessage).not.toBeNull()
  })

  it('leaves out a Push that was connected while the browser was still being asked for MIDI', async () => {
    const live = port('1', 'Ableton Push 3 Live Port')
    const pads = port('3', 'Pads')
    const { access } = midi([live, port('2', 'Ableton Push 3 User Port'), pads])
    // The browser takes its time to hand MIDI over: a question to the person, a backend to start.
    let hand!: () => void
    Object.defineProperty(navigator, 'requestMIDIAccess', {
      value: () => new Promise((resolve) => (hand = () => resolve(access))),
      configurable: true,
    })
    const { rerender } = render(block())
    await connect()
    // The Push's own block connected it meanwhile.
    rerender(block({ hidePort: (name) => parsePushPortName(name) !== null }))
    await act(async () => hand())
    // Its pads are its own block's to play: here they are no keys, and it is not in the list.
    send(live, 0x90, 36, 100)
    send(pads, 0x90, 40, 100)
    expect(played).toEqual(['on 40 0.63'])
    expect(live.onmidimessage).toBeNull()
    expect(options()).toEqual(['All inputs', 'Pads', 'None'])
    expect(picker().value).toBe(ALL_INPUTS)
  })

  it('says in the info view what the picker does, and that a connected Push is left out of it', async () => {
    midi([port('1', 'Ableton Push 3 Live Port'), port('3', 'Pads')])
    const { container } = render(block({ hidePort: (name) => parsePushPortName(name) !== null }))
    await connect()
    expect(options()).toEqual(['All inputs', 'Pads', 'None'])
    expect(undescribedControls(container)).toEqual([])
    expect(picker().getAttribute('data-lm-info')).toMatch(/Push/)
  })
})
