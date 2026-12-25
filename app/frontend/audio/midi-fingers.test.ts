import { describe, expect, it, vi } from 'vitest'

import type { FingerEvent, MidiMessage } from '@kieranklaassen/live-mix'

import { MidiFingers } from './midi-fingers'

function port(taken: (message: MidiMessage) => boolean = () => false) {
  const played: FingerEvent[] = []
  const hands = { play: (events: Iterable<FingerEvent>) => void played.push(...events), cut: vi.fn() }
  const heard: string[] = []
  const fingers = new MidiFingers({ hands, onHand: (key, axis, value) => void heard.push(`${axis} ${key} ${Math.round(value * 100) / 100}`), taken })
  return { fingers, played, heard, hands, send: (...messages: number[][]) => messages.forEach((bytes) => fingers.read(bytes)) }
}
const wheel = (channel: number, value: number) => [0xe0 + channel - 1, value & 127, value >> 7]
/** What a controller of fingers says before a finger's note. */
const landing = (channel: number) => [wheel(channel, 8192), [0xb0 + channel - 1, 74, 64], [0xd0 + channel - 1, 0]]
const zone = (members: number) => [[0xb0, 101, 0], [0xb0, 100, 6], [0xb0, 6, members]]

describe('a plain keyboard', () => {
  it('bends every key that is down with its wheel, two semitones each way, and plays none of them from here', () => {
    const { fingers, send, heard, played } = port()
    send([0x90, 60, 90], [0x90, 64, 90], wheel(1, 16383))
    expect(heard).toEqual(['bend 60 2', 'bend 64 2'])
    send([0x80, 60, 0], wheel(1, 8192))
    expect(heard.slice(2)).toEqual(['bend 64 0'])
    expect(fingers.own).toBe(false)
    expect(played).toEqual([])
  })

  it('starts a key bent where the wheel is held already', () => {
    const { fingers, send, heard } = port()
    send(wheel(1, 16383), [0x90, 60, 90])
    heard.length = 0
    fingers.struck(60)
    expect(heard).toEqual(['bend 60 2'])
  })

  it('presses with its pressure, and leaves controller 74 the knob it is', () => {
    const { send, heard } = port()
    send([0x90, 60, 90], [0xd0, 127], [0xb0, 74, 127])
    expect(heard).toEqual(['press 60 1'])
  })

  it('goes on bending what its pedal holds', () => {
    const { send, heard } = port()
    send([0xb0, 64, 127], [0x90, 60, 90], [0x80, 60, 0], wheel(1, 0))
    expect(heard).toEqual(['bend 60 -2'])
  })

  it('leaves a wheel that is mapped to a control to that control', () => {
    const { send, heard } = port((message) => message.type === 'pitchbend')
    send([0x90, 60, 90], wheel(1, 16383))
    expect(heard).toEqual([])
  })

  it('is one on any channel, and split over two', () => {
    const { fingers, send } = port()
    send([0x91, 48, 90], [0x92, 60, 90], wheel(3, 16383), [0xb2, 74, 100], [0xd2, 60], [0x91, 52, 90])
    expect(fingers.own).toBe(false)
  })
})

describe('a controller that gives each finger a channel', () => {
  it('is known by how it lands a finger, from its first note on', () => {
    const { fingers, send, played } = port()
    send(...landing(2), [0x91, 60, 90])
    expect(fingers.own).toBe(true)
    send(...landing(3), [0x92, 60, 90], wheel(3, 16383))
    const downs = played.filter((event) => event.type === 'down')
    expect(downs.map((event) => event.note)).toEqual([60, 60])
    // Forty-eight semitones, and the second finger's alone.
    expect(played.filter((event) => event.type === 'move' && event.axis === 'bend')).toEqual([{ type: 'move', finger: downs[1].finger, axis: 'bend', value: 48 }])
  })

  it('is known by the message that says how many channels it has, and by none is a keyboard again', () => {
    const { fingers, send } = port()
    send(...zone(5))
    expect(fingers.own).toBe(true)
    send(...zone(0))
    expect(fingers.own).toBe(false)
  })

  it('is known by three channels that sound a note each', () => {
    const { fingers, send } = port()
    send([0x91, 60, 90], [0x92, 64, 90])
    expect(fingers.own).toBe(false)
    send([0x93, 67, 90])
    expect(fingers.own).toBe(true)
  })

  it('leaves the pedal to the app and a mapped note to its control', () => {
    const { send, played } = port((message) => message.type === 'note-on' && message.note === 36)
    send(...zone(15), [0x91, 60, 90], [0xb0, 64, 127], [0x81, 60, 0], [0x92, 36, 90])
    expect(played.map((event) => event.type)).toEqual(['down', 'up'])
  })

  it('lets go when nobody listens to it, and is still known when it is back', () => {
    const { fingers, send, hands } = port()
    send(...zone(15), [0x91, 60, 90])
    fingers.release()
    expect(hands.cut).toHaveBeenCalledOnce()
    expect(fingers.own).toBe(true)
  })
})
