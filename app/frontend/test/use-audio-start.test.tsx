// @vitest-environment jsdom
//
// The switch on the audio engine: a page that goes into control mode lets its
// engine and context go with the page left up, and gets new ones when it
// plays again. The engine here is a stand-in that notes what is asked of it,
// in order, beside what a hook that follows `started` does.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render, screen, waitFor } from '@testing-library/react'
import { useEffect, useRef } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createScore, ScoreDocument } from '@kieranklaassen/live-mix'

import { LiveEngine } from '@/audio/live-engine'
import { useAudioStart } from '@/pages/live/use-audio-start'

/** A context as far as the hook reads one: its state, and that it can be closed. */
class FakeContext extends EventTarget {
  state: AudioContextState = 'running'
  async close(): Promise<void> {
    this.state = 'closed'
    this.dispatchEvent(new Event('statechange'))
  }
  async resume(): Promise<void> {}
}

interface FakeEngine {
  name: string
  context: FakeContext
}

/** What happened, in the order it did. */
let log: string[]
let contexts: FakeContext[]
let engines: FakeEngine[]

beforeEach(() => {
  log = []
  contexts = []
  engines = []
  vi.spyOn(LiveEngine, 'openContext').mockImplementation(() => {
    const context = new FakeContext()
    contexts.push(context)
    return context as unknown as AudioContext
  })
  vi.spyOn(LiveEngine, 'start').mockImplementation(async (_document, _devices, context) => {
    const engine = {
      name: `engine ${engines.length + 1}`,
      context: context as unknown as FakeContext,
      close: async () => {
        log.push(`${engine.name} closed`)
        await engine.context.close()
      },
    }
    engines.push(engine)
    return engine as unknown as LiveEngine
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

const score = new ScoreDocument(createScore())

/** A page as far as its audio goes: the hook, and one effect that follows `started` as the page's hooks do. */
function Page({ on }: { on: boolean }) {
  const engineRef = useRef<LiveEngine | null>(null)
  const audio = useAudioStart({
    engineRef,
    document: score,
    on,
    onEngine: (engine) => log.push(`${(engine as unknown as FakeEngine).name} built`),
    onEngineGone: (engine) => log.push(`${(engine as unknown as FakeEngine).name} given up`),
  })
  const { started } = audio
  useEffect(() => {
    if (!started) return
    const name = (engineRef.current as unknown as FakeEngine).name
    log.push(`${name} followed`)
    return () => {
      // What follows the engine lets go of one that still stands.
      log.push(`${name} let go, ${(engineRef.current as unknown as FakeEngine | null)?.context.state ?? 'no engine'}`)
    }
  }, [started])
  return (
    <output data-testid="audio" data-started={started}>
      {audio.status}
    </output>
  )
}

const status = () => screen.getByTestId('audio').textContent
/** Live on the screen, and every effect of that render run: the status is there a moment before they are. */
const live = async () => {
  await waitFor(() => expect(status()).toBe('live'))
  await act(async () => {})
}

describe('the audio switch', () => {
  it('starts the engine as the page opens while it is on', async () => {
    render(<Page on />)
    await live()
    expect(contexts).toHaveLength(1)
    expect(log).toEqual(['engine 1 built', 'engine 1 followed'])
  })

  it('turned off after live, closes the engine and its context and reports remote', async () => {
    const page = render(<Page on />)
    await live()
    page.rerender(<Page on={false} />)
    expect(status()).toBe('remote')
    expect(screen.getByTestId('audio').dataset.started).toBe('false')
    await waitFor(() => expect(contexts[0].state).toBe('closed'))
    expect(status()).toBe('remote')
    expect(contexts).toHaveLength(1)
  })

  it('lets everything that follows the engine go, and hands it over, before it is closed', async () => {
    const page = render(<Page on />)
    await live()
    log.length = 0
    page.rerender(<Page on={false} />)
    await waitFor(() => expect(contexts[0].state).toBe('closed'))
    expect(log).toEqual(['engine 1 let go, running', 'engine 1 given up', 'engine 1 closed'])
  })

  it('turned on again, reports live with a new engine on a new context', async () => {
    const page = render(<Page on />)
    await live()
    page.rerender(<Page on={false} />)
    await waitFor(() => expect(contexts[0].state).toBe('closed'))
    log.length = 0
    page.rerender(<Page on />)
    await live()
    expect(contexts).toHaveLength(2)
    expect(contexts[1].state).toBe('running')
    expect(log).toEqual(['engine 2 built', 'engine 2 followed'])
  })

  it('opens no context at all while it is off from the first render', async () => {
    const page = render(<Page on={false} />)
    expect(status()).toBe('remote')
    // Long enough for a start to have got somewhere, had one been made.
    await act(async () => {
      await new Promise((resolve) => setTimeout(resolve, 30))
    })
    expect(contexts).toHaveLength(0)
    expect(engines).toHaveLength(0)
    expect(status()).toBe('remote')
    // The first decision is to play: the engine starts then.
    page.rerender(<Page on />)
    await live()
    expect(contexts).toHaveLength(1)
    expect(log).toEqual(['engine 1 built', 'engine 1 followed'])
  })

  it('closes what a start built when it is turned off while the engine is still being made', async () => {
    let built: (engine: LiveEngine) => void = () => {}
    vi.mocked(LiveEngine.start).mockImplementationOnce(
      (_document, _devices, context) =>
        new Promise((resolve) => {
          built = resolve
          void context
        }),
    )
    const page = render(<Page on />)
    await waitFor(() => expect(contexts).toHaveLength(1))
    page.rerender(<Page on={false} />)
    expect(status()).toBe('remote')
    const context = contexts[0]
    await act(async () => {
      built({ context, close: async () => void (await context.close()) } as unknown as LiveEngine)
    })
    await waitFor(() => expect(context.state).toBe('closed'))
    expect(status()).toBe('remote')
    expect(log).toEqual([])
  })
})
