// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { Transport } from '@kieranklaassen/live-mix'

import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { setPlayedLoop, type LoopBrace } from '@/audio/loop-brace'
import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, setFieldBars, setFieldTempo, setFieldTime } from '@/audio/tempo'
import { elapsedAt, type AudioPart, type TransportPart } from '@/station/status'
import { useClipTransport } from './use-clip-transport'
import { createValueStore } from './value-store'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

// A hook left mounted and playing keeps drawing its playhead after the test has gone.
afterEach(cleanup)

describe('useClipTransport', () => {
  afterEach(() => {
    vi.useRealTimers()
    vi.unstubAllGlobals()
  })

  it('draws the playhead from where it was put, however near that is to where it was', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const frame = () => act(() => vi.advanceTimersToNextFrame())

    act(() => hook.result.current.changeTransport('playing'))
    for (let i = 0; i < 60; i += 1) frame()
    const before = hook.result.current.playhead.get()
    expect(before).toBeGreaterThan(0.9)

    // 30 ms on from the playhead: nearer than the audio clock's grain is told from a jump.
    act(() => hook.result.current.locate(before + 0.03))
    expect(hook.result.current.playhead.get()).toBeCloseTo(before + 0.03, 2)
    frame()
    // Not back beside where it was, creeping over: on from where it was put.
    expect(hook.result.current.playhead.get()).toBeGreaterThan(before + 0.03)
    expect(hook.result.current.playhead.get()).toBeLessThan(before + 0.03 + 0.04)
  })

  it('moves the playhead in its store while it plays, and renders nothing again for it', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useClipTransport({ engineRef, started: false, loopEnabled: true })
    })
    const { playhead } = hook.result.current
    const heard: number[] = []
    playhead.subscribe(() => heard.push(playhead.get()))

    act(() => hook.result.current.changeTransport('playing'))
    const playing = renders
    for (let i = 0; i < 120; i += 1) act(() => vi.advanceTimersToNextFrame())
    // Two seconds of frames: the store was told of each, to the millisecond, and the hook was not rendered once.
    expect(renders).toBe(playing)
    expect(heard.length).toBeGreaterThan(100)
    expect(playhead.get()).toBeGreaterThan(1.9)
    expect(playhead.get()).toBe(Math.round(playhead.get() * 1000) / 1000)
    // The same store for the life of the hook: what listens to it stays listening.
    expect(hook.result.current.playhead).toBe(playhead)

    // A pause leaves it where the last frame drew it; a click and Stop put it in the store too.
    act(() => hook.result.current.changeTransport('paused'))
    const paused = playhead.get()
    for (let i = 0; i < 10; i += 1) act(() => vi.advanceTimersToNextFrame())
    expect(playhead.get()).toBe(paused)
    act(() => hook.result.current.locate(12.345))
    expect(playhead.get()).toBe(12.35)
    expect(heard[heard.length - 1]).toBe(12.35)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(playhead.get()).toBe(12.345)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(playhead.get()).toBe(0)
    expect(playhead.elapsed()).toBe(0)
  })

  it('says where the playhead is off the clock itself, though this page paints no frame', () => {
    vi.useFakeTimers({ toFake: ['performance'] })
    // The page's frames, painted only when the test says so.
    const waiting = new Map<number, FrameRequestCallback>()
    let handle = 0
    vi.stubGlobal('requestAnimationFrame', (callback: FrameRequestCallback) => {
      waiting.set(++handle, callback)
      return handle
    })
    vi.stubGlobal('cancelAnimationFrame', (id: number) => void waiting.delete(id))
    const paint = () => {
      const due = [...waiting.values()]
      waiting.clear()
      for (const callback of due) callback(performance.now())
    }
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const { playhead } = hook.result.current
    const now = (aheadSec?: number) => hook.result.current.playheadNow(aheadSec)

    // Stopped, it is where the playhead was put, whatever is asked ahead.
    act(() => hook.result.current.locate(3))
    expect(now()).toBe(3)
    expect(now(0.5)).toBe(3)

    act(() => hook.result.current.changeTransport('playing'))
    act(() => vi.advanceTimersByTime(16))
    act(paint)
    const drawn = playhead.get()
    expect(drawn).toBeGreaterThan(3)
    // A covered page: two seconds go by and no frame is painted, so the store stands where it was drawn last.
    act(() => vi.advanceTimersByTime(2000))
    expect(playhead.get()).toBe(drawn)
    expect(now()).toBeCloseTo(drawn + 2, 1)
    // A little ahead for a picture that is seen a little later, and behind for an output that takes long.
    expect(now(0.04) - now()).toBeCloseTo(0.04, 3)
    expect(now(-0.2) - now()).toBeCloseTo(-0.2, 3)

    // Round the loop it is a place in the piece again.
    act(() => vi.advanceTimersByTime((LOOP_LENGTH_SEC - 4) * 1000))
    expect(now()).toBeCloseTo((drawn + LOOP_LENGTH_SEC - 2) % LOOP_LENGTH_SEC, 1)

    // Paused, it is where the store stands.
    act(() => hook.result.current.changeTransport('paused'))
    expect(now(0.04)).toBe(playhead.get())
  })

  it('counts how long the timeline has run since Stop: through the loop, a pause and a click', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const run = (ms: number) => {
      act(() => void vi.advanceTimersByTime(ms))
      act(() => vi.advanceTimersToNextFrame())
    }
    expect(hook.result.current.playhead.elapsed()).toBe(0)

    act(() => hook.result.current.changeTransport('playing'))
    run(40_000)
    // Once round the 32 s loop and 8 s on.
    expect(hook.result.current.playhead.get()).toBeCloseTo(8, 0)
    expect(hook.result.current.playhead.elapsed()).toBeCloseTo(40, 0)
    expect(hook.result.current.playhead.elapsed() - hook.result.current.playhead.get()).toBe(32)

    // A pause keeps the count, and so does putting the playhead elsewhere in the pass.
    act(() => hook.result.current.changeTransport('paused'))
    run(5_000)
    expect(hook.result.current.playhead.elapsed()).toBeCloseTo(40, 0)
    act(() => hook.result.current.locate(20))
    expect(hook.result.current.playhead.get()).toBe(20)
    expect(hook.result.current.playhead.elapsed()).toBe(52)

    // Stop starts the count again, from where the playhead was put.
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.playhead.elapsed()).toBe(20)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.playhead.elapsed()).toBe(0)
  })

  it('says when the transport is set playing, so an audition from the browser can stop', () => {
    const onPlay = vi.fn()
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true, onPlay }))

    act(() => hook.result.current.changeTransport('playing'))
    expect(hook.result.current.transport).toBe('playing')
    expect(onPlay).toHaveBeenCalledTimes(1)

    // Pausing and stopping leave an audition alone: only the loop starting does not.
    act(() => hook.result.current.changeTransport('paused'))
    act(() => hook.result.current.changeTransport('stopped'))
    expect(onPlay).toHaveBeenCalledTimes(1)

    act(() => hook.result.current.changeTransport('playing'))
    expect(onPlay).toHaveBeenCalledTimes(2)
  })

  it('counts the passes of the loop from Stop, through a pause and a click on the timeline', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    /** Lets `seconds` go by, a frame at a time. */
    const run = (seconds: number) => {
      const end = performance.now() + seconds * 1000
      while (performance.now() < end) act(() => vi.advanceTimersToNextFrame())
    }
    expect(hook.result.current.pass).toBe(0)

    act(() => hook.result.current.changeTransport('playing'))
    run(LOOP_LENGTH_SEC + 2)
    expect(hook.result.current.pass).toBe(1)
    expect(hook.result.current.playhead.get()).toBeGreaterThan(1.5)
    expect(hook.result.current.playhead.get()).toBeLessThan(3)

    // A pause and a click on the timeline stay in the pass.
    act(() => hook.result.current.changeTransport('paused'))
    expect(hook.result.current.pass).toBe(1)
    act(() => hook.result.current.locate(20))
    expect(hook.result.current.pass).toBe(1)
    act(() => hook.result.current.changeTransport('playing'))
    run(LOOP_LENGTH_SEC - 20 + 1)
    expect(hook.result.current.pass).toBe(2)

    // Stop goes back to the first, wherever the playhead was put.
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.pass).toBe(0)
    expect(hook.result.current.playhead.get()).toBe(20)
  })

  it('goes to a pass by hand, playing or not, and counts on from it', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const run = (seconds: number) => {
      const end = performance.now() + seconds * 1000
      while (performance.now() < end) act(() => vi.advanceTimersToNextFrame())
    }

    act(() => hook.result.current.setPass(13))
    expect(hook.result.current.pass).toBe(13)
    expect(hook.result.current.transport).toBe('stopped')
    act(() => hook.result.current.changeTransport('playing'))
    run(5)
    expect(hook.result.current.pass).toBe(13)

    // While it plays: the playhead stays where it is in the loop.
    const before = hook.result.current.playhead.get()
    act(() => hook.result.current.setPass(4))
    expect(hook.result.current.pass).toBe(4)
    expect(hook.result.current.transport).toBe('playing')
    run(1)
    expect(hook.result.current.playhead.get()).toBeGreaterThan(before + 0.5)
    expect(hook.result.current.playhead.get()).toBeLessThan(before + 1.5)
    run(LOOP_LENGTH_SEC)
    expect(hook.result.current.pass).toBe(5)

    // There is no pass before the first.
    act(() => hook.result.current.setPass(-2))
    expect(hook.result.current.pass).toBe(0)
  })

  it('takes the run of the timeline with the pass it is put on, playing or not', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const run = (seconds: number) => {
      const end = performance.now() + seconds * 1000
      while (performance.now() < end) act(() => vi.advanceTimersToNextFrame())
    }
    /** How far the timeline had run when the pass it is in began. */
    const passStart = () => hook.result.current.playhead.elapsed() - hook.result.current.playhead.get()

    // Stopped: the run is at the start of that pass at once, with no frame drawn.
    act(() => hook.result.current.setPass(13))
    expect(hook.result.current.playhead.elapsed()).toBe(13 * LOOP_LENGTH_SEC)

    // Playing: the same moment the pass changes, before the next frame.
    act(() => hook.result.current.changeTransport('playing'))
    run(5)
    expect(passStart()).toBeCloseTo(13 * LOOP_LENGTH_SEC, 6)
    act(() => hook.result.current.setPass(4))
    expect(passStart()).toBeCloseTo(4 * LOOP_LENGTH_SEC, 6)

    // Paused: a lane placed by the run is where it is on that pass.
    act(() => hook.result.current.changeTransport('paused'))
    act(() => hook.result.current.setPass(9))
    expect(passStart()).toBeCloseTo(9 * LOOP_LENGTH_SEC, 6)
    expect(hook.result.current.playhead.elapsed()).toBeCloseTo(9 * LOOP_LENGTH_SEC + 5, 0)
  })

  it('counts straight through the loop coming round: nothing that listens hears the run a pass ahead of the playhead', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    // Every change that is told, not only the last of a frame: a run torn for one telling is still read by what draws from it.
    const rendered: number[] = []
    const { playhead } = hook.result.current
    playhead.subscribe(() => rendered.push(playhead.elapsed()))
    act(() => hook.result.current.locate(LOOP_LENGTH_SEC - 0.5))
    act(() => hook.result.current.changeTransport('playing'))
    rendered.length = 0
    // The transport says nothing when the loop comes round: the frame reads the pass and the place in it off one clock.
    for (let frame = 0; frame < 90; frame += 1) act(() => vi.advanceTimersToNextFrame())
    expect(hook.result.current.pass).toBe(1)
    expect(hook.result.current.playhead.get()).toBeLessThan(1.5)
    expect(rendered.length).toBeGreaterThan(60)
    let before = LOOP_LENGTH_SEC - 0.5
    for (const elapsedSec of rendered) {
      expect(elapsedSec).toBeGreaterThanOrEqual(before - 0.001)
      expect(elapsedSec - before).toBeLessThan(0.1)
      before = elapsedSec
    }
    expect(before).toBeGreaterThan(LOOP_LENGTH_SEC + 0.5)
  })

  it('stretches the run of the timeline with the tempo, stopped, paused or playing', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    try {
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      const run = (seconds: number) => {
        const end = performance.now() + seconds * 1000
        while (performance.now() < end) act(() => vi.advanceTimersToNextFrame())
      }
      const passStart = () => hook.result.current.playhead.elapsed() - hook.result.current.playhead.get()
      /** The tempo changes as the page changes it: the field is told first, then the transport. */
      const tempo = (bpm: number, ratio: number) =>
        act(() => {
          setFieldTempo(bpm)
          hook.result.current.retime(ratio)
        })

      // Stopped on the fourteenth pass, 8 s in: 120 to 60 bpm makes every second of the run two.
      act(() => hook.result.current.locate(8))
      act(() => hook.result.current.setPass(13))
      expect(hook.result.current.playhead.elapsed()).toBe(13 * 32 + 8)
      tempo(60, 2)
      expect(LOOP_LENGTH_SEC).toBe(64)
      expect(hook.result.current.playhead.get()).toBe(16)
      expect(passStart()).toBe(13 * 64)
      expect(hook.result.current.playhead.elapsed()).toBe(2 * (13 * 32 + 8))

      // Paused part of the way through a pass: back to 120 halves it, with no frame drawn.
      act(() => hook.result.current.changeTransport('playing'))
      run(5)
      act(() => hook.result.current.changeTransport('paused'))
      const paused = hook.result.current.playhead.elapsed()
      expect(paused).toBeCloseTo(13 * 64 + 21, 0)
      tempo(120, 0.5)
      expect(hook.result.current.playhead.elapsed()).toBeCloseTo(paused / 2, 2)
      expect(passStart()).toBeCloseTo(13 * 32, 2)

      // Playing: the same moment the tempo changes, before the next frame.
      act(() => hook.result.current.changeTransport('playing'))
      run(2)
      const playing = hook.result.current.playhead.elapsed()
      tempo(96, 1.25)
      expect(passStart()).toBeCloseTo(13 * 40, 2)
      expect(hook.result.current.playhead.elapsed()).toBeCloseTo(playing * 1.25, 1)
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })

  it('pushes the drawn playhead before audio has started, and hands the push to the engine when it has', () => {
    vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    try {
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => void vi.advanceTimersByTime(1000))
      expect(hook.result.current.setTapeSpeed(1.06)).toBe(true)
      act(() => void vi.advanceTimersByTime(1000))
      // A second at its own speed and a second pushed.
      expect(hook.result.current.playhead.get()).toBeCloseTo(2.06, 1)

      // Audio starts under the hand: the engine's timeline takes the place and the speed.
      const calls: string[] = []
      const speed = vi.fn((source: string, factor: number) => {
        calls.push(`speed ${source} ${factor}`)
        return true
      })
      const transport = {
        setLoop: () => calls.push('loop'),
        // The whole run is handed over, not only the place in the pass: lanes of their own length keep their drift.
        seekElapsed: (elapsedSec: number) => calls.push(`seek ${elapsedSec.toFixed(2)}`),
        setPass: (pass: number) => calls.push(`pass ${pass}`),
        start: () => calls.push('start'),
        pause: () => calls.push('pause'),
      }
      const engine = { setSpeed: speed, engine: { transport } } as unknown as LiveEngine
      act(() => hook.result.current.adoptEngine(engine))
      expect(calls).toEqual(['loop', 'speed tape 1.06', 'seek 2.06', 'pass 0', 'start'])

      // From here the engine is what a hand pushes, and it may refuse.
      engineRef.current = engine
      expect(hook.result.current.setTapeSpeed(0.97)).toBe(true)
      expect(speed).toHaveBeenLastCalledWith('tape', 0.97)
      speed.mockReturnValueOnce(false)
      expect(hook.result.current.setTapeSpeed(0.96)).toBe(false)
      hook.unmount()
    } finally {
      vi.useRealTimers()
    }
  })

  describe('what was done before audio started, once it has', () => {
    /** An engine whose transport is a real one, on the fake clock. */
    function engineOnTheClock() {
      const transport = new Transport({
        now: () => performance.now() / 1000,
        loop: { enabled: true, lengthSec: LOOP_LENGTH_SEC },
      })
      return { engine: { setSpeed: () => true, engine: { transport } } as unknown as LiveEngine, transport }
    }

    it('keeps the playhead where it was put while the engine was still being built', () => {
      vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      act(() => hook.result.current.locate(8))
      expect(hook.result.current.playhead.get()).toBe(8)

      const { engine, transport } = engineOnTheClock()
      act(() => hook.result.current.adoptEngine(engine))
      // The engine's timeline is there, and so is the playhead the page draws and steps from.
      expect(transport.position().positionSec).toBeCloseTo(8, 5)
      expect(hook.result.current.playhead.get()).toBe(8)
      expect(hook.result.current.transport).toBe('stopped')
      hook.unmount()
    })

    it('is still playing, and shown playing, when Play was pressed before the engine was there', () => {
      vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => void vi.advanceTimersByTime(2000))

      const { engine, transport } = engineOnTheClock()
      act(() => hook.result.current.adoptEngine(engine))
      expect(transport.state).toBe('playing')
      expect(hook.result.current.transport).toBe('playing')
      expect(hook.result.current.playhead.get()).toBeCloseTo(2, 1)
      hook.unmount()
    })

    it('is still paused where it was paused', () => {
      vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => void vi.advanceTimersByTime(3000))
      act(() => hook.result.current.changeTransport('paused'))
      const at = hook.result.current.playhead.get()
      expect(at).toBeCloseTo(3, 1)

      const { engine, transport } = engineOnTheClock()
      act(() => hook.result.current.adoptEngine(engine))
      expect(transport.position().positionSec).toBeCloseTo(3, 1)
      expect(hook.result.current.transport).toBe('paused')
      expect(hook.result.current.playhead.get()).toBe(at)
      // And Play goes on from there.
      engineRef.current = engine
      act(() => hook.result.current.changeTransport('playing'))
      expect(transport.anchor?.positionSec).toBeCloseTo(3, 1)
      hook.unmount()
    })
  })

  it('keeps the playhead and where it was put on their beats when the tempo changes', async () => {
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    try {
      act(() => hook.result.current.locate(8))
      expect(hook.result.current.startSec).toBe(8)

      // 120 to 60 bpm: the field is told first, as the arrangement tells it, then the transport.
      act(() => {
        setFieldTempo(60)
        hook.result.current.retime(2)
      })
      expect(hook.result.current.startSec).toBe(16)
      expect(hook.result.current.playhead.get()).toBe(16)
      // The wall-clock transport, before audio has started, has the longer loop: 40 s is inside it now.
      act(() => hook.result.current.locate(40))
      expect(hook.result.current.playhead.get()).toBe(40)
      // Stop goes back to where the playhead was put, in the new seconds.
      act(() => hook.result.current.changeTransport('playing'))
      act(() => hook.result.current.changeTransport('stopped'))
      expect(hook.result.current.playhead.get()).toBe(40)
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })

  it('takes the run of the timeline onto the new beats when the tempo changes', () => {
    const loopBefore = LOOP_LENGTH_SEC
    const transport = new Transport({ now: () => 0, loop: { enabled: true, lengthSec: loopBefore } })
    const engine = { engine: { transport }, setSpeed: () => true } as unknown as LiveEngine
    const engineRef = { current: engine }
    const hook = renderHook(() => useClipTransport({ engineRef, started: true, loopEnabled: true }))
    try {
      act(() => hook.result.current.setPass(2))
      act(() => hook.result.current.locate(8))
      expect(hook.result.current.playhead.elapsed()).toBe(2 * loopBefore + 8)

      // 120 to 60 bpm while it does not play: the engine rescales its transport
      // a render later, so the run is doubled here to stay in the playhead's
      // seconds, and that rescale says the same when it comes.
      act(() => {
        setFieldTempo(60)
        hook.result.current.retime(2)
      })
      expect(hook.result.current.playhead.elapsed()).toBeCloseTo(2 * (2 * loopBefore + 8), 3)
      act(() => transport.rescale(2, LOOP_LENGTH_SEC))
      expect(hook.result.current.playhead.elapsed()).toBeCloseTo(2 * (2 * loopBefore + 8), 3)
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })

  it('runs to the end of a piece made longer, before audio has started', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(
      ({ bars }: { bars: number }) => useClipTransport({ engineRef, started: false, loopEnabled: true, bars }),
      { initialProps: { bars: DEFAULT_BARS } },
    )
    const run = (ms: number) => {
      act(() => void vi.advanceTimersByTime(ms))
      act(() => vi.advanceTimersToNextFrame())
    }
    try {
      // The field is told first, as the arrangement tells it, then the page hands the hook the bars.
      act(() => setFieldBars(32))
      hook.rerender({ bars: 32 })
      expect(LOOP_LENGTH_SEC).toBe(64)
      act(() => hook.result.current.locate(50))
      expect(hook.result.current.playhead.get()).toBe(50)
      act(() => hook.result.current.changeTransport('playing'))
      run(10_000)
      // Past where sixteen bars ended, and not round yet.
      expect(hook.result.current.playhead.get()).toBeCloseTo(60, 0)
      expect(hook.result.current.pass).toBe(0)
      run(8_000)
      expect(hook.result.current.playhead.get()).toBeCloseTo(4, 0)
      expect(hook.result.current.pass).toBe(1)
    } finally {
      setFieldBars(DEFAULT_BARS)
    }
  })

  it('folds the playhead into a piece cut shorter than where it stood, and puts the start marker at the start', () => {
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(
      ({ bars }: { bars: number }) => useClipTransport({ engineRef, started: false, loopEnabled: true, bars }),
      { initialProps: { bars: DEFAULT_BARS } },
    )
    try {
      act(() => hook.result.current.locate(20))
      expect(hook.result.current.startSec).toBe(20)
      act(() => setFieldBars(4))
      hook.rerender({ bars: 4 })
      // Four bars are 8 s: 20 s is 4 s into the third time round.
      expect(hook.result.current.playhead.get()).toBe(4)
      expect(hook.result.current.startSec).toBe(0)
      // Stop goes to the start, not to a place the piece no longer has.
      act(() => hook.result.current.changeTransport('playing'))
      act(() => hook.result.current.changeTransport('stopped'))
      expect(hook.result.current.playhead.get()).toBe(0)

      // A start marker that is still inside the piece stays.
      act(() => hook.result.current.locate(6))
      act(() => setFieldBars(8))
      hook.rerender({ bars: 8 })
      expect(hook.result.current.startSec).toBe(6)
      expect(hook.result.current.playhead.get()).toBe(6)
    } finally {
      setFieldBars(DEFAULT_BARS)
    }
  })

  it('folds the playhead and the start marker into a piece made shorter by its signature, at the same count of bars', () => {
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(
      ({ barBeats }: { barBeats: number }) => useClipTransport({ engineRef, started: false, loopEnabled: true, bars: DEFAULT_BARS, barBeats }),
      { initialProps: { barBeats: 4 } },
    )
    try {
      act(() => hook.result.current.locate(28))
      expect(hook.result.current.startSec).toBe(28)
      // Sixteen bars of three four are 24 s: the count of bars is the one it was.
      act(() => setFieldTime('bpm', { beats: 3, unit: 4 }))
      hook.rerender({ barBeats: 3 })
      expect(LOOP_LENGTH_SEC).toBe(24)
      expect(hook.result.current.startSec).toBe(0)
      expect(hook.result.current.playhead.get()).toBe(4)
    } finally {
      setFieldTime('time', DEFAULT_SIGNATURE)
    }
  })

  it('draws the playhead where the engine folded it when the piece is cut short with audio on', () => {
    const transport = new Transport({ now: () => 0, loop: { enabled: true, lengthSec: LOOP_LENGTH_SEC } })
    const engine = { engine: { transport }, setSpeed: () => true } as unknown as LiveEngine
    const engineRef = { current: engine }
    const hook = renderHook(
      ({ bars }: { bars: number }) => useClipTransport({ engineRef, started: true, loopEnabled: true, bars }),
      { initialProps: { bars: DEFAULT_BARS } },
    )
    try {
      act(() => hook.result.current.locate(20))
      act(() => setFieldBars(4))
      hook.rerender({ bars: 4 })
      // The engine takes the new loop from the document at its next render.
      act(() => transport.setLoop({ enabled: true, lengthSec: LOOP_LENGTH_SEC }))
      expect(transport.position().positionSec).toBe(4)
      expect(hook.result.current.playhead.get()).toBe(4)
      expect(hook.result.current.startSec).toBe(0)
    } finally {
      setFieldBars(DEFAULT_BARS)
    }
  })

  it('shows a Play at the end of a piece that does not loop as what it came to, not as playing', () => {
    const transport = new Transport({ now: () => 0, loop: { enabled: false, lengthSec: LOOP_LENGTH_SEC } })
    // The engine's scheduler listens ahead of the page, and ends a transport started at its end.
    transport.onChange((change) => {
      if (change.reason === 'start' && change.position.positionSec >= LOOP_LENGTH_SEC) transport.pause()
    })
    const engine = { engine: { transport }, setSpeed: () => true } as unknown as LiveEngine
    const engineRef = { current: engine }
    const hook = renderHook(() => useClipTransport({ engineRef, started: true, loopEnabled: false }))

    act(() => hook.result.current.locate(LOOP_LENGTH_SEC))
    act(() => hook.result.current.changeTransport('playing'))
    expect(transport.state).toBe('paused')
    // Space again would otherwise pause what is not playing, and the Play button stay lit.
    expect(hook.result.current.transport).toBe('paused')
    expect(hook.result.current.transportRef.current).toBe('paused')

    // From anywhere before the end it plays.
    act(() => hook.result.current.locate(1))
    act(() => hook.result.current.changeTransport('playing'))
    expect(hook.result.current.transport).toBe('playing')
  })

  it('lets a Link session start the transport, and tells it of every stop', () => {
    const engineRef = { current: null as LiveEngine | null }
    const link = { play: vi.fn(() => true), halted: vi.fn() }
    const linkRef = { current: link }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true, linkRef }))

    act(() => hook.result.current.changeTransport('playing'))
    expect(link.play).toHaveBeenCalledTimes(1)
    // The session starts it when its bar comes round: the bar shows Play meanwhile.
    expect(hook.result.current.transport).toBe('playing')

    // A Stop while it waits is the first Stop, not the second that goes to 0.
    act(() => hook.result.current.locate(6))
    act(() => hook.result.current.changeTransport('playing'))
    act(() => hook.result.current.changeTransport('stopped'))
    expect(link.halted).toHaveBeenCalledTimes(1)
    expect(hook.result.current.startSec).toBe(6)

    // Out of a session the transport starts itself.
    link.play.mockReturnValue(false)
    act(() => hook.result.current.changeTransport('playing'))
    act(() => hook.result.current.changeTransport('paused'))
    expect(link.halted).toHaveBeenCalledTimes(2)
    expect(hook.result.current.transport).toBe('paused')
  })
})

// The loop is around a part of the piece (`audio/loop-brace.ts`): the transport runs over that part alone and
// counts from its start, and everything the hook is given or gives out stays a time on the piece's timeline.
describe('useClipTransport under a loop brace', () => {
  const BRACE: LoopBrace = { startSec: 8, endSec: 12 }

  afterEach(() => {
    vi.useRealTimers()
    // The loop that plays is the module's own: the next test starts on the whole piece.
    setPlayedLoop(null)
  })

  /**
   * The hook before audio has started, on the wall clock. `brace` puts a brace on, moves it or takes it off as
   * the page does: the arrangement says the loop that plays as its document changes, and the page then hands the
   * hook the brace's two ends.
   */
  function onTheWallClock(first: LoopBrace | null = null) {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    setPlayedLoop(first)
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(
      ({ played }: { played: LoopBrace | null }) =>
        useClipTransport({ engineRef, started: false, loopEnabled: true, playedFromSec: played?.startSec ?? null, playedToSec: played?.endSec ?? null }),
      { initialProps: { played: first } },
    )
    const brace = (next: LoopBrace | null) => {
      act(() => setPlayedLoop(next))
      hook.rerender({ played: next })
    }
    /** Lets `seconds` go by, a frame at a time. */
    const run = (seconds: number) => {
      const end = performance.now() + seconds * 1000
      while (performance.now() < end) act(() => vi.advanceTimersToNextFrame())
    }
    const at = () => hook.result.current.playhead.get()
    return { hook, brace, run, at }
  }

  it('runs the playhead from the brace\'s start to its end and round again, a pass each time', () => {
    const { hook, brace, run, at } = onTheWallClock()
    brace(BRACE)
    expect(at()).toBe(8)
    const heard: number[] = []
    hook.result.current.playhead.subscribe(() => heard.push(at()))

    act(() => hook.result.current.changeTransport('playing'))
    run(3)
    expect(at()).toBeGreaterThan(10.9)
    expect(at()).toBeLessThan(11.1)
    expect(hook.result.current.pass).toBe(0)
    // A second on is the brace's end, and the second after it is the first of the brace again.
    run(2)
    expect(at()).toBeGreaterThan(8.9)
    expect(at()).toBeLessThan(9.1)
    expect(hook.result.current.pass).toBe(1)
    run(4)
    expect(hook.result.current.pass).toBe(2)
    // Nothing that listens ever heard it outside the brace.
    expect(heard.length).toBeGreaterThan(400)
    expect(Math.min(...heard)).toBeGreaterThanOrEqual(8)
    expect(Math.max(...heard)).toBeLessThanOrEqual(12)
    expect(Math.max(...heard)).toBeGreaterThan(11.9)
  })

  it('starts at the brace\'s start in a piece that opens with a brace, and plays from there', () => {
    const { hook, run, at } = onTheWallClock(BRACE)
    expect(at()).toBe(8)
    expect(hook.result.current.playhead.elapsed()).toBe(0)
    act(() => hook.result.current.changeTransport('playing'))
    run(1)
    expect(at()).toBeGreaterThan(8.9)
    expect(at()).toBeLessThan(9.1)
  })

  it('counts how long the timeline has run from the brace\'s start, every pass of the brace counted in', () => {
    const { hook, brace, run } = onTheWallClock()
    brace(BRACE)
    const { playhead } = hook.result.current
    expect(playhead.elapsed()).toBe(0)
    act(() => hook.result.current.changeTransport('playing'))
    run(5)
    // Once round the 4 s brace and a second on: the playhead is a second into the brace, on the piece's timeline.
    expect(playhead.get()).toBeCloseTo(9, 0)
    expect(playhead.elapsed()).toBeCloseTo(5, 0)
    expect(playhead.passStart()).toBe(4)
    // A click in the brace stays in the pass.
    act(() => hook.result.current.changeTransport('paused'))
    act(() => hook.result.current.locate(11))
    expect(playhead.elapsed()).toBe(7)
    // Stop starts the count again, from where the playhead was put.
    act(() => hook.result.current.changeTransport('stopped'))
    expect(playhead.get()).toBe(11)
    expect(playhead.elapsed()).toBe(3)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(playhead.get()).toBe(8)
    expect(playhead.elapsed()).toBe(0)
  })

  it('puts a click outside the brace on the brace\'s start, and one inside it where it was made', () => {
    const { hook, brace, run, at } = onTheWallClock()
    brace(BRACE)
    act(() => hook.result.current.locate(10.5))
    expect(at()).toBe(10.5)
    expect(hook.result.current.startSec).toBe(10.5)
    // After the brace, before it, and on its end, which is its start come round.
    for (const outside of [20, 2, 12]) {
      act(() => hook.result.current.locate(10.5))
      act(() => hook.result.current.locate(outside))
      expect(at(), `${outside}`).toBe(8)
      expect(hook.result.current.startSec, `${outside}`).toBe(8)
    }
    // Playing, the timeline carries on from the brace's start at once.
    act(() => hook.result.current.changeTransport('playing'))
    run(2)
    act(() => hook.result.current.locate(25))
    expect(at()).toBe(8)
    run(1)
    expect(at()).toBeGreaterThan(8.9)
    expect(at()).toBeLessThan(9.1)
  })

  it('comes back on Stop to where the playhead was put in the brace, and to the brace\'s start where that was outside it', () => {
    const { hook, brace, run, at } = onTheWallClock()
    // The playhead is put at 20 s, and the brace then goes around 8 to 12 s: the place it was put stays where it is on the piece.
    act(() => hook.result.current.locate(20))
    brace(BRACE)
    expect(hook.result.current.startSec).toBe(20)
    act(() => hook.result.current.changeTransport('playing'))
    run(1.5)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(at()).toBe(8)
    expect(hook.result.current.playhead.elapsed()).toBe(0)
    // Space plays from there too: the brace's start.
    act(() => hook.result.current.playFromStart())
    expect(hook.result.current.transport).toBe('playing')
    run(1)
    expect(at()).toBeGreaterThan(8.9)
    expect(at()).toBeLessThan(9.1)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(at()).toBe(8)

    // Put inside the brace, that is where Stop comes back to.
    act(() => hook.result.current.locate(10))
    act(() => hook.result.current.changeTransport('playing'))
    run(1.5)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(at()).toBe(10)
    // And a second Stop goes to the start of the piece, which under the brace is the brace's start.
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.startSec).toBe(0)
    expect(at()).toBe(8)
  })

  it('leaves the playhead where it is when a brace comes around it, stopped or playing', () => {
    const { hook, brace, run, at } = onTheWallClock()
    act(() => hook.result.current.locate(9.5))
    brace(BRACE)
    expect(at()).toBe(9.5)
    // The transport is there too: it plays on from that place, to the brace's end and round.
    act(() => hook.result.current.changeTransport('playing'))
    run(1)
    expect(at()).toBeGreaterThan(10.4)
    expect(at()).toBeLessThan(10.6)
    brace(null)

    // Playing through the whole piece, a brace that comes around the playhead does not move it.
    const before = at()
    brace({ startSec: 10, endSec: 14 })
    run(0.5)
    expect(at()).toBeGreaterThan(before + 0.4)
    expect(at()).toBeLessThan(before + 0.6)
    run(3)
    // Round the new brace: 3.5 s on from about 10.5 s is the brace's end and about a tenth on from its start.
    expect(at()).toBeGreaterThanOrEqual(10)
    expect(at()).toBeLessThan(10.3)
  })

  it('puts the playhead at the brace\'s start when a brace comes and it is outside it, stopped or playing', () => {
    const { hook, brace, run, at } = onTheWallClock()
    act(() => hook.result.current.locate(20))
    brace(BRACE)
    expect(at()).toBe(8)
    brace(null)
    act(() => hook.result.current.locate(2))
    brace(BRACE)
    expect(at()).toBe(8)
    brace(null)

    act(() => hook.result.current.locate(20))
    act(() => hook.result.current.changeTransport('playing'))
    run(1)
    brace(BRACE)
    run(0.5)
    expect(at()).toBeGreaterThan(8.4)
    expect(at()).toBeLessThan(8.6)
  })

  it('keeps the playhead in a brace that moves while it is still inside, and puts it at the start of one that left it behind', () => {
    const { hook, brace, at } = onTheWallClock()
    brace(BRACE)
    act(() => hook.result.current.locate(11))
    // 10 to 14 s: 11 s is in that too.
    brace({ startSec: 10, endSec: 14 })
    expect(at()).toBe(11)
    // 20 to 24 s: it is not.
    brace({ startSec: 20, endSec: 24 })
    expect(at()).toBe(20)
  })

  it('leaves the playhead where it is on the piece when the brace is taken away, stopped or playing', () => {
    const { hook, brace, run, at } = onTheWallClock()
    brace(BRACE)
    act(() => hook.result.current.locate(10.5))
    brace(null)
    expect(at()).toBe(10.5)
    // The loop is the whole piece again: it plays on past where the brace ended.
    act(() => hook.result.current.changeTransport('playing'))
    run(3)
    expect(at()).toBeGreaterThan(13.4)
    expect(at()).toBeLessThan(13.6)
    act(() => hook.result.current.changeTransport('stopped'))
    act(() => hook.result.current.changeTransport('stopped'))
    expect(at()).toBe(0)

    brace(BRACE)
    act(() => hook.result.current.changeTransport('playing'))
    run(1)
    brace(null)
    run(4)
    // A second into the brace when it went, and four on: 13 s, where the brace would have come round twice.
    expect(at()).toBeGreaterThan(12.9)
    expect(at()).toBeLessThan(13.1)
    expect(hook.result.current.pass).toBe(0)
  })

  /**
   * Another piece takes the field, as the page does it (`changeField` in `index.tsx`): Stop, the playhead to the
   * start, the piece (the arrangement says the loop that plays as its document is loaded), and the playhead to the
   * start again, all in the one turn, before the hook is handed the new piece's brace.
   */
  function anotherPiece(hook: { result: { current: ReturnType<typeof useClipTransport> } }, its: LoopBrace | null) {
    act(() => {
      hook.result.current.changeTransport('stopped')
      hook.result.current.locate(0)
      setPlayedLoop(its)
      hook.result.current.locate(0)
    })
  }

  it('starts another piece at its own start: the start of the brace of the piece that left is not carried into it', () => {
    const { hook, brace, run, at } = onTheWallClock()
    brace(BRACE)
    act(() => hook.result.current.locate(10))
    // A new piece, which has no brace: 0 is the start of the piece again, and not 8 s of it.
    anotherPiece(hook, null)
    hook.rerender({ played: null })
    expect(at()).toBe(0)
    expect(hook.result.current.startSec).toBe(0)
    expect(hook.result.current.playhead.elapsed()).toBe(0)
    // The transport is there too: it plays from the start, past where the brace was, and Stop comes back to the start.
    act(() => hook.result.current.changeTransport('playing'))
    run(1)
    expect(at()).toBeGreaterThan(0.9)
    expect(at()).toBeLessThan(1.1)
    run(12)
    expect(at()).toBeGreaterThan(12.9)
    expect(at()).toBeLessThan(13.1)
    expect(hook.result.current.pass).toBe(0)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(at()).toBe(0)

    // Left while it plays in the brace, too.
    brace(BRACE)
    act(() => hook.result.current.changeTransport('playing'))
    run(1.5)
    anotherPiece(hook, null)
    hook.rerender({ played: null })
    expect(hook.result.current.transport).toBe('stopped')
    expect(at()).toBe(0)
    expect(hook.result.current.startSec).toBe(0)
  })

  it('starts a piece opened with a brace of its own at that brace\'s start', () => {
    const { hook, brace, run, at } = onTheWallClock()
    brace(BRACE)
    act(() => hook.result.current.locate(10))
    // From 6 to 12 s: where the brace of the piece that left started (8 s) is inside it, and is no place in this one.
    const its = { startSec: 6, endSec: 12 }
    anotherPiece(hook, its)
    hook.rerender({ played: its })
    expect(at()).toBe(6)
    expect(hook.result.current.startSec).toBe(6)
    expect(hook.result.current.playhead.elapsed()).toBe(0)
    // And runs round it: six seconds long, where the brace before was four.
    act(() => hook.result.current.changeTransport('playing'))
    run(5)
    expect(at()).toBeGreaterThan(10.9)
    expect(at()).toBeLessThan(11.1)
    expect(hook.result.current.pass).toBe(0)
    run(2)
    expect(at()).toBeGreaterThan(6.9)
    expect(at()).toBeLessThan(7.1)
    expect(hook.result.current.pass).toBe(1)
  })

  describe('with audio on', () => {
    /** An engine whose transport is a real one, told the loop the engine's renderer tells it: the brace's length, from 0. */
    function withEngine(first: LoopBrace | null) {
      setPlayedLoop(first)
      const transport = new Transport({ now: () => 0, loop: { enabled: true, lengthSec: first ? first.endSec - first.startSec : LOOP_LENGTH_SEC } })
      // `between.loops`: the piece plays on another loop than the transport yet counts in (`LiveEngine.betweenLoops`).
      const between = { loops: false }
      const engine = {
        engine: { transport },
        setSpeed: () => true,
        get betweenLoops() {
          return between.loops
        },
      } as unknown as LiveEngine
      const hook = renderHook(() =>
        useClipTransport({ engineRef: { current: engine }, started: true, loopEnabled: true, playedFromSec: first?.startSec ?? null, playedToSec: first?.endSec ?? null }),
      )
      return { hook, transport, between, at: () => hook.result.current.playhead.get() }
    }

    it('tells the engine\'s transport a place in the brace, counted from the brace\'s start, and reads it back as a place on the piece', () => {
      const { hook, transport, at } = withEngine(BRACE)
      act(() => hook.result.current.locate(10.5))
      expect(transport.position().positionSec).toBe(2.5)
      expect(at()).toBe(10.5)
      expect(hook.result.current.startSec).toBe(10.5)
      // A click outside the brace is its start: the transport's 0.
      act(() => hook.result.current.locate(20))
      expect(transport.position().positionSec).toBe(0)
      expect(at()).toBe(8)

      // Stop comes back to the place in the brace, and a second Stop to the brace's start.
      act(() => hook.result.current.locate(11))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => hook.result.current.changeTransport('stopped'))
      expect(transport.position().positionSec).toBe(3)
      expect(at()).toBe(11)
      act(() => hook.result.current.changeTransport('stopped'))
      expect(transport.position().positionSec).toBe(0)
      expect(at()).toBe(8)
      expect(hook.result.current.playhead.elapsed()).toBe(0)
    })

    it('leaves the loop\'s length to the engine: only whether it loops is said here', () => {
      const { transport } = withEngine(BRACE)
      // The engine takes the length from the piece its brace leaves, with the strokes.
      expect(transport.loop).toEqual({ enabled: true, lengthSec: 4 })
    })

    it('shows the playhead where the engine put its transport when a brace came, and when it went', () => {
      const { hook, transport, at } = withEngine(null)
      act(() => hook.result.current.locate(10))
      // A brace from 8 to 11 s comes around the playhead. The arrangement says the loop that plays; a render
      // later the engine's transport is told the brace's length, which folds it, and the engine puts it back
      // where the playhead was on the piece (`LiveEngine`, the loop that plays).
      act(() => {
        setPlayedLoop({ startSec: 8, endSec: 11 })
        transport.setLoop({ lengthSec: 3 })
        transport.seek(2)
      })
      expect(at()).toBe(10)

      // The brace goes: the transport counts from the start of the piece again, and is put where it was on it.
      act(() => {
        setPlayedLoop(null)
        transport.setLoop({ lengthSec: LOOP_LENGTH_SEC })
        transport.seek(10)
      })
      expect(at()).toBe(10)

      // A brace that comes with the playhead outside it: the engine puts its transport at 0, the brace's start.
      act(() => hook.result.current.locate(20))
      act(() => {
        setPlayedLoop(BRACE)
        transport.setLoop({ lengthSec: 4 })
        transport.seek(0)
      })
      expect(at()).toBe(8)
    })

    it('leaves the playhead where it is while the engine is between two loops: its transport\'s seconds are no place on the piece yet', () => {
      const { hook, transport, between, at } = withEngine(null)
      act(() => hook.result.current.locate(10))
      const heard: number[] = []
      hook.result.current.playhead.subscribe(() => heard.push(at()))
      // A brace from 8 to 11 s comes around the playhead, stopped. The transport is told the brace's length a
      // render before the engine puts it in the brace: folded into 3 s it stands at 1, which read as a place in
      // the brace is 9 s of the piece, a second from where the playhead is.
      act(() => {
        setPlayedLoop({ startSec: 8, endSec: 11 })
        between.loops = true
        transport.setLoop({ lengthSec: 3 })
      })
      expect(transport.position().positionSec).toBe(1)
      expect(at()).toBe(10)
      act(() => {
        between.loops = false
        transport.seek(2)
      })
      expect(at()).toBe(10)
      // Nothing that listens was ever told it was anywhere else.
      expect(heard.every((sec) => sec === 10)).toBe(true)
    })

    it('starts another piece at its own start: the engine\'s transport at 0, which is the start of the piece again', () => {
      const { hook, transport, between, at } = withEngine(BRACE)
      act(() => hook.result.current.locate(10))
      expect(transport.position().positionSec).toBe(2)
      // A new piece with no brace takes the field. The engine is between loops from the moment its document is
      // loaded until its graph has the piece.
      act(() => {
        hook.result.current.changeTransport('stopped')
        hook.result.current.locate(0)
        setPlayedLoop(null)
        between.loops = true
        hook.result.current.locate(0)
      })
      expect(transport.position().positionSec).toBe(0)
      expect(at()).toBe(0)
      expect(hook.result.current.startSec).toBe(0)
      // A render later the engine's transport is told the whole piece's length, and the engine puts it at the
      // start of the piece (`LiveEngine`, the loop that plays): nothing moves.
      act(() => {
        transport.setLoop({ lengthSec: LOOP_LENGTH_SEC })
        between.loops = false
        transport.seek(0)
      })
      expect(transport.position().positionSec).toBe(0)
      expect(at()).toBe(0)
      expect(hook.result.current.startSec).toBe(0)
      expect(hook.result.current.playhead.elapsed()).toBe(0)
      expect(hook.result.current.transport).toBe('stopped')
    })

    it('hands the engine the brace\'s loop and the run of the timeline when audio starts under a brace', () => {
      vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
      setPlayedLoop(BRACE)
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true, playedFromSec: BRACE.startSec, playedToSec: BRACE.endSec }))
      act(() => hook.result.current.locate(9))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => void vi.advanceTimersByTime(5000))
      act(() => vi.advanceTimersToNextFrame())

      // The engine's transport before its first render: still as long as the whole piece.
      const transport = new Transport({ now: () => performance.now() / 1000, loop: { enabled: true, lengthSec: LOOP_LENGTH_SEC } })
      const engine = { setSpeed: () => true, engine: { transport } } as unknown as LiveEngine
      act(() => hook.result.current.adoptEngine(engine))
      expect(transport.loop).toEqual({ enabled: true, lengthSec: 4 })
      // A second into the brace and five on: once round, two seconds in, on the second pass.
      expect(transport.position().positionSec).toBeCloseTo(2, 1)
      expect(transport.pass()).toBe(1)
      expect(transport.state).toBe('playing')
      expect(hook.result.current.playhead.get()).toBeCloseTo(10, 1)
      hook.unmount()
    })
  })
})

// A remote makes no sound: its timeline is the main station's, read off that station's status.
describe('useClipTransport on a remote', () => {
  afterEach(() => {
    vi.useRealTimers()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  const LIVE: AudioPart = { started: true, status: 'live', error: null }
  const part = (said: Partial<TransportPart>): TransportPart => ({ state: 'stopped', elapsedSec: 0, pass: 0, rate: 1, loop: true, at: 0, ...said })

  /** The main station's timeline as a remote has it: its transport part, its audio, and its clock, which a test moves. */
  function mainTimeline(first: TransportPart | null) {
    const transport = createValueStore<TransportPart | null>(first)
    const audio = createValueStore<AudioPart | null>(LIVE)
    const main = {
      transport,
      audio,
      nowMs: first?.at ?? 0,
      elapsedSec: () => {
        const said = transport.get()
        return said && elapsedAt(said, audio.get()?.status === 'live' ? main.nowMs : null)
      },
    }
    return main
  }

  function remoteHook(first: TransportPart | null) {
    const main = mainTimeline(first)
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(({ remote }: { remote: typeof main | null }) => useClipTransport({ engineRef, started: false, loopEnabled: true, remote }), {
      initialProps: { remote: main as typeof main | null },
    })
    /** Both clocks move on by a frame. */
    const frames = (count: number) => {
      for (let i = 0; i < count; i += 1) {
        main.nowMs += 16
        act(() => vi.advanceTimersToNextFrame())
      }
    }
    return { main, hook, frames }
  }

  it('shows the main station\'s timeline where it stands, and draws no frame while that stands still', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const asked = vi.spyOn(globalThis, 'requestAnimationFrame')
    const { hook, main } = remoteHook(part({ state: 'paused', elapsedSec: LOOP_LENGTH_SEC + 12.5, pass: 1 }))
    expect(hook.result.current.transport).toBe('paused')
    expect(hook.result.current.transportRef.current).toBe('paused')
    expect(hook.result.current.playhead.get()).toBe(12.5)
    expect(hook.result.current.playhead.elapsed()).toBe(LOOP_LENGTH_SEC + 12.5)
    expect(hook.result.current.pass).toBe(1)
    // Stop on the main station: the part says so, and the playhead is where it put it.
    act(() => main.transport.set(part({ state: 'stopped', elapsedSec: 4, at: 500 })))
    expect(hook.result.current.transport).toBe('stopped')
    expect(hook.result.current.playhead.get()).toBe(4)
    expect(asked).not.toHaveBeenCalled()
  })

  it('runs the playhead on from where the part put it, by the main station\'s clock, round the loop with the pass counted on', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const { hook, frames } = remoteHook(part({ state: 'playing', elapsedSec: LOOP_LENGTH_SEC - 1, at: 1000 }))
    expect(hook.result.current.transport).toBe('playing')
    frames(31)
    // Half a second on, by the main station's clock.
    expect(hook.result.current.playhead.get()).toBeCloseTo(LOOP_LENGTH_SEC - 1 + 0.496, 3)
    expect(hook.result.current.pass).toBe(0)
    frames(94)
    // Two seconds on: the loop came round a second ago, and that is the second pass.
    expect(hook.result.current.playhead.get()).toBeCloseTo(1, 3)
    expect(hook.result.current.playhead.passStart()).toBeCloseTo(LOOP_LENGTH_SEC, 3)
    expect(hook.result.current.pass).toBe(1)
  })

  it('says where the main station\'s playhead is by that station\'s clock, though this page paints no frame', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const { hook, main, frames } = remoteHook(part({ state: 'playing', elapsedSec: 4, at: 1000 }))
    frames(1)
    const drawn = hook.result.current.playhead.get()
    // The main station's clock runs two seconds on, and nothing is painted here.
    main.nowMs += 2000
    expect(hook.result.current.playhead.get()).toBe(drawn)
    expect(hook.result.current.playheadNow()).toBeCloseTo(drawn + 2, 3)
    expect(hook.result.current.playheadNow(0.04)).toBeCloseTo(drawn + 2.04, 3)
    // Round the loop it is a place in the piece.
    main.nowMs += LOOP_LENGTH_SEC * 1000
    expect(hook.result.current.playheadNow()).toBeCloseTo(drawn + 2, 3)
  })

  it('stands still while the main station\'s audio waits, whatever its transport says', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const { hook, main, frames } = remoteHook(part({ state: 'playing', elapsedSec: 3, at: 0 }))
    act(() => main.audio.set({ started: true, status: 'held', error: null }))
    frames(60)
    expect(hook.result.current.playhead.get()).toBe(3)
    // The click came: it runs on from where the main station then says it is.
    act(() => {
      main.audio.set(LIVE)
      main.transport.set(part({ state: 'playing', elapsedSec: 3, at: main.nowMs }))
    })
    frames(50)
    expect(hook.result.current.playhead.get()).toBeCloseTo(3.8, 3)
  })

  it('keeps its own clock stopped: Play, a click and the pass pressed here move nothing', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const { hook, frames } = remoteHook(part({ state: 'stopped', elapsedSec: 0 }))
    act(() => hook.result.current.changeTransport('playing'))
    act(() => hook.result.current.locate(9))
    act(() => hook.result.current.setPass(4))
    act(() => hook.result.current.playFromStart())
    frames(30)
    expect(hook.result.current.transport).toBe('stopped')
    expect(hook.result.current.playhead.get()).toBe(0)
    expect(hook.result.current.pass).toBe(0)
    expect(hook.result.current.startSec).toBe(0)
  })

  it('moves the playhead with the beats when the tempo changes, until the main station says where it is', () => {
    const { hook, main } = remoteHook(part({ state: 'paused', elapsedSec: 10 }))
    // Twice the tempo arrived as an edit of the piece: every second of the timeline is half as long.
    act(() => {
      setFieldTempo(DEFAULT_BPM * 2)
      hook.result.current.retimeSaid(0.5)
    })
    expect(hook.result.current.playhead.get()).toBe(5)
    // The main station's own word, in seconds at the new tempo, is taken as it is.
    act(() => main.transport.set(part({ state: 'paused', elapsedSec: 5, at: 20 })))
    expect(hook.result.current.playhead.get()).toBe(5)
  })

  it('reads what the main station said as it is when another piece takes the field at another tempo', () => {
    const { hook } = remoteHook(part({ state: 'paused', elapsedSec: 10 }))
    // The main station's piece came in place of this station's own, which was half as fast:
    // the part was said of the piece that is there now.
    act(() => {
      setFieldTempo(DEFAULT_BPM * 2)
      hook.result.current.retime(0.5)
    })
    expect(hook.result.current.playhead.get()).toBe(10)
  })

  it('shows its own timeline again, stopped, when the station plays again', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const { hook, frames } = remoteHook(part({ state: 'playing', elapsedSec: 7, pass: 2, at: 0 }))
    frames(10)
    hook.rerender({ remote: null })
    expect(hook.result.current.transport).toBe('stopped')
    expect(hook.result.current.playhead.get()).toBe(0)
    expect(hook.result.current.pass).toBe(0)
    // And it is this page's own to play.
    act(() => hook.result.current.changeTransport('playing'))
    expect(hook.result.current.transport).toBe('playing')
  })

  it('shows nothing of the main station before its first part has come', () => {
    const { hook, main } = remoteHook(null)
    expect(hook.result.current.transport).toBe('stopped')
    act(() => main.transport.set(part({ state: 'paused', elapsedSec: 2 })))
    expect(hook.result.current.transport).toBe('paused')
    expect(hook.result.current.playhead.get()).toBe(2)
  })
})
