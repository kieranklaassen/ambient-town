// What makes the radio's playable pieces ready, against a stand-in for the script that plays
// a piece and for the mix: which piece is opened when, into what, and who closes it.

import { describe, expect, it } from 'vitest'

import type { Stage, StageOptions } from '@/player/stage'

import { createLivePieces } from './live'
import type { Stand } from './mix'
import type { RadioPiece } from './piece'

function playable(slug: string): RadioPiece {
  return { slug, title: slug, by: 'Ada', durationSec: 32, path: `/square/${slug}`, audio: null, file: `/square/${slug}/piece`, cover: null, coverSmall: null }
}

const [town, harbour] = [playable('town'), playable('harbour')]
const ENGINE = '/vite/assets/playable.js'

/** A node of the mix's audio context, which keeps whether it was let go of. */
class Node {
  disconnected = 0
  disconnect() {
    this.disconnected += 1
  }
}

/** The mix once a press has made its audio context: every node asked of it is kept. */
function mix() {
  const nodes: Node[] = []
  const context = { createGain: () => nodes[nodes.push(new Node()) - 1] }
  const stand: Stand = { context: () => context as unknown as AudioContext, input: () => null }
  return { stand, context, nodes }
}

/**
 * The script that plays a piece: each piece asked of it is kept with what it was asked
 * with, and opens, or fails to, when a test says so.
 */
function script() {
  const begun: { options: StageOptions; opens: (stage?: Partial<Stage>) => Stage; fails: () => void; closed: number }[] = []
  const asked: string[] = []
  const load = (url: string) => {
    asked.push(url)
    return Promise.resolve({
      beginStage(options: StageOptions) {
        let open: (stage: Stage) => void = () => {}
        let fail: (why: Error) => void = () => {}
        const opened = new Promise<Stage>((resolve, reject) => {
          open = resolve
          fail = reject
        })
        const one = {
          options,
          closed: 0,
          opens(stage: Partial<Stage> = {}) {
            const made = { close: async () => void (one.closed += 1), ...stage } as Stage
            open(made)
            return made
          },
          fails: () => fail(new Error('This file is not a piece this player can read.')),
        }
        begun.push(one)
        return { opened, wake() {} }
      },
    })
  }
  return { load, begun, asked }
}

/** Lets what was promised be heard. */
const settle = () => new Promise<void>((done) => setTimeout(done))

describe('before the radio has a mix to play into', () => {
  it('opens nothing, and says of every piece that it is not to be had', async () => {
    const { load, asked } = script()
    const pieces = createLivePieces(ENGINE, load)

    pieces.want(town)
    expect(pieces.state(town)).toBe('gone')
    expect(pieces.claim(town)).toBeNull()

    // A browser with no audio context has a mix, and none to play a piece on.
    pieces.on({ context: () => null, input: () => null })
    pieces.want(town)
    expect(pieces.state(town)).toBe('gone')
    expect(pieces.claim(town)).toBeNull()

    await settle()
    expect(asked).toEqual([])
  })
})

describe('a piece that comes up next', () => {
  it('is opened by the script the page was told of, on the mix\'s audio context, into a node of its own', async () => {
    const { load, begun, asked } = script()
    const { stand, context, nodes } = mix()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(stand)
    expect(pieces.state(town)).toBe('opening')

    pieces.want(town)
    await settle()
    expect(asked).toEqual([ENGINE])
    expect(begun).toHaveLength(1)
    expect(begun[0].options.url).toBe(town.file)
    expect(begun[0].options.context?.()).toBe(context)
    expect(begun[0].options.output).toBe(nodes[0])
    expect(pieces.state(town)).toBe('opening')

    begun[0].opens()
    await settle()
    expect(pieces.state(town)).toBe('ready')
    // Only the piece that was asked for is spoken for.
    expect(pieces.state(harbour)).toBe('opening')
  })

  it('is opened once, however often it is asked for', async () => {
    const { load, begun } = script()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(mix().stand)

    pieces.want(town)
    pieces.want(town)
    pieces.want({ ...town })
    await settle()
    expect(begun).toHaveLength(1)
  })

  it('is let go of when another piece comes up next instead, or none: its node is taken out, and it is closed once it is open', async () => {
    const { load, begun } = script()
    const { stand, nodes } = mix()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(stand)

    pieces.want(town)
    await settle()
    pieces.want(harbour)
    await settle()
    expect(begun.map((one) => one.options.url)).toEqual([town.file, harbour.file])
    expect(nodes.map((node) => node.disconnected)).toEqual([1, 0])
    expect(begun[0].closed).toBe(0)

    // There is no way to call back a piece that is still opening: it is closed when it has opened.
    begun[0].opens()
    await settle()
    expect(begun[0].closed).toBe(1)

    begun[1].opens()
    await settle()
    pieces.want(null)
    await settle()
    expect(nodes.map((node) => node.disconnected)).toEqual([1, 1])
    expect(begun[1].closed).toBe(1)
    expect(pieces.state(harbour)).toBe('opening')
  })

  it('is not to be had when it cannot be opened, or when the script that plays it does not arrive', async () => {
    const { load, begun } = script()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(mix().stand)

    pieces.want(town)
    await settle()
    begun[0].fails()
    await settle()
    expect(pieces.state(town)).toBe('gone')

    const lost = createLivePieces(ENGINE, () => Promise.reject(new Error('Failed to fetch')))
    lost.on(mix().stand)
    lost.want(town)
    await settle()
    expect(lost.state(town)).toBe('gone')
  })

  it('is not to be had where the list names no file for it', () => {
    const pieces = createLivePieces(ENGINE, script().load)
    pieces.on(mix().stand)

    expect(pieces.state({ ...town, file: null })).toBe('gone')
    expect(pieces.claim({ ...town, file: null })).toBeNull()
  })
})

describe('a deck that takes a piece', () => {
  it('is handed the one that was being made ready, which is then the deck\'s own to close', async () => {
    const { load, begun } = script()
    const { stand, nodes } = mix()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(stand)
    pieces.want(town)
    await settle()
    const stage = begun[0].opens()
    await settle()

    const live = pieces.claim(town)
    expect(live?.piece).toBe(town)
    expect(live?.output).toBe(nodes[0])
    expect(live?.state).toBe('ready')
    await expect(live?.stage).resolves.toBe(stage)
    expect(begun).toHaveLength(1)

    // What comes up next after it does not take it from the deck.
    pieces.want(harbour)
    pieces.want(null)
    await settle()
    expect(begun[0].closed).toBe(0)
    expect(nodes[0].disconnected).toBe(0)

    live?.close()
    await settle()
    expect(begun[0].closed).toBe(1)
    expect(nodes[0].disconnected).toBe(1)
  })

  it('is handed one begun then and there when nobody had asked for the piece', async () => {
    const { load, begun } = script()
    const pieces = createLivePieces(ENGINE, load)
    pieces.on(mix().stand)
    pieces.want(harbour)

    const live = pieces.claim(town)
    await settle()
    expect(live?.state).toBe('opening')
    expect(begun.map((one) => one.options.url)).toEqual([harbour.file, town.file])

    // The piece that was being made ready is still.
    expect(pieces.state(harbour)).toBe('opening')
    begun[0].opens()
    await settle()
    expect(pieces.state(harbour)).toBe('ready')
  })
})
