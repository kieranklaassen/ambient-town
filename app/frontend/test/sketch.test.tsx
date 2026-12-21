// @vitest-environment jsdom
//
// Sketch: a sound drawn on the field before it exists. A drag with the Sketch
// tool, or with the sketch key held under Paint or Select, draws where the
// sound should be and how loud it is along the way; the sketch then asks what
// it should sound like, and the answer is made and put there.
//
// The field here sits on the real agent model (use-agent), the real tools and
// the hook that fills sketches (use-sketch-fill), on a test page. The server
// is stood in for by a scripted `send`, as in make-row.test.tsx: no model has
// answered a sketch but that script.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { findInfo } from '@kieranklaassen/live-mix/react'

import type { SendTurn, TurnReply, TurnRequest, WireMessage, WireToolCall } from '@/agent/chat'
import { createTestHost, type TestHost } from '@/agent/testing'
import { agentTool } from '@/agent/tools'
import type { PaintTool } from '@/pages/live/paint-tools'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { NO_MODEL_LINE } from '@/pages/live/sketch-stroke'
import { MAX_SKETCHES } from '@/pages/live/sketches'
import Timeline, { fieldInfo, strokeInfo } from '@/pages/live/timeline'
import { ROW_PX, SNAP_SEC, createSampleRegion } from '@/pages/live/timeline-model'
import { useAgent, type AgentServer } from '@/pages/live/use-agent'
import { sketchBrief, sketchMessage, useSketchFill } from '@/pages/live/use-sketch-fill'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

vi.setConfig({ testTimeout: 30_000 })

// The field is 800 px wide for a loop of 32 s (sixteen bars at 120): 25 px a
// second, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const MAC = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15'

beforeEach(() => {
  // jsdom holds no pointers: nothing is ever captured.
  Object.assign(HTMLElement.prototype, {
    setPointerCapture: () => {},
    releasePointerCapture: () => {},
    hasPointerCapture: () => false,
  })
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const box =
      this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
        ? { left: 0, top: 0, ...FIELD }
        : { left: 0, top: 0, width: 0, height: 0 }
    return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
  })
})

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

/** What the last tool call answered with, as the model reads it. */
const lastResult = (request: TurnRequest) =>
  JSON.parse((request.messages[request.messages.length - 1] as { content: string }).content)

const MODEL: AgentServer = { available: true, model: 'claude-test' }

interface FieldProps {
  page: TestHost
  server: AgentServer | null
  send: SendTurn
  tool: PaintTool
  brush: boolean
  onSeek: (sec: number) => void
  /** The agent's own pane, as far as a test needs it: a way to send it something else. */
  onAgent: (say: (text: string) => void) => void
}

/** The live page, as far as a sketch is concerned: the agent, the hook that fills sketches, and the field. */
function Field({ page, server, send, tool, brush, onSeek, onAgent }: FieldProps) {
  const agent = useAgent({ server, storage: null, send })
  agent.pageRef.current = page
  onAgent(agent.window.send)
  const { arrangement } = page
  const [regions, setRegions] = useState(arrangement.strokes)
  // As the page does: it is drawn again when the piece changes its length.
  const [bars, setBars] = useState(arrangement.bars)
  const fill = useSketchFill({ sketches: page.sketches, agent: agent.window, host: agent.host, loopSec: bars * 2 })
  const [playhead] = useState(() => createPlayheadStore(0))
  useEffect(
    () =>
      arrangement.onChange(() => {
        setRegions(arrangement.strokes)
        setBars(arrangement.bars)
      }),
    [arrangement],
  )
  return (
    <Timeline
      regions={regions}
      clipFades={new Map()}
      sampleInfo={new Map()}
      brushColours={new Map()}
      tool={tool}
      brush={brush ? { sampleId: 1, name: 'pad', url: '/u', rows: 2 } : null}
      selectedId={null}
      depth={1}
      playhead={playhead}
      startSec={0}
      zoom={1}
      onZoomChange={() => {}}
      follow={false}
      playing={false}
      onFollowHold={() => {}}
      onDropSample={() => {}}
      onSeek={onSeek}
      onSelect={() => {}}
      onClipAdd={(clip) => arrangement.commit([...arrangement.strokes, clip], 'Paint stroke')}
      onClipChange={(clip) =>
        arrangement.commit(
          arrangement.strokes.map((item) => (item.id === clip.id ? clip : item)),
          'Edit stroke',
        )
      }
      onClipRemove={(id) =>
        arrangement.commit(
          arrangement.strokes.filter((item) => item.id !== id),
          'Delete stroke',
        )
      }
      onErase={() => {}}
      onGestureStart={() => arrangement.beginGesture()}
      onGestureEnd={() => arrangement.endGesture()}
      onPaintStart={() => {}}
      onPaintEnd={() => {}}
      sketches={fill.open}
      onSketchDraw={(drawn) => void page.sketches.add(drawn)}
      onSketchAsk={fill.ask}
      onSketchDrop={(id) => fill.drop([id])}
      onSketchStop={fill.stop}
      sketchHeld={fill.held}
    />
  )
}

interface SetupOptions {
  /** Null is the static build: no model to hand the words to. */
  server?: AgentServer | null
  send?: SendTurn
  tool?: PaintTool
  brush?: boolean
}

function field({ server = null, send = fakeSend(says('Done.')).send, tool = 'sketch', brush = true }: SetupOptions = {}) {
  const page = createTestHost()
  const onSeek = vi.fn<(sec: number) => void>()
  let say: (text: string) => void = () => {}
  const view = render(
    <Field page={page} server={server} send={send} tool={tool} brush={brush} onSeek={onSeek} onAgent={(next) => (say = next)} />,
  )
  return {
    ...view,
    page,
    onSeek,
    /** Something sent from the agent's own pane. */
    sayInPane: (text: string) => act(() => say(text)),
  }
}

const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
const surface = () => screen.getByTestId('timeline-surface')

/** A drag across the open field, through these places in px, with these keys held. */
function drag(points: readonly (readonly [number, number])[], keys: object = {}) {
  const [[startX, startY], ...rest] = points
  fireEvent.pointerDown(surface(), { ...MOUSE, clientX: startX, clientY: startY, ...keys })
  for (const [clientX, clientY] of rest) fireEvent.pointerMove(surface(), { ...MOUSE, clientX, clientY, ...keys })
  const [endX, endY] = points[points.length - 1]
  fireEvent.pointerUp(surface(), { ...MOUSE, buttons: 0, clientX: endX, clientY: endY, ...keys })
}

/** From bar 3 (4 s, 100 px) for two bars, rising from the foot of row 7 to the top of row 5. */
const SWELL = [
  [100, 150],
  [150, 130],
  [200, 110],
] as const

const sketches = (page: TestHost) => page.sketches.snapshot.open
const boxes = () => screen.queryAllByTestId('sketch')
const question = () => screen.getByTestId('sketch-question')
const questions = () => screen.queryAllByTestId('sketch-question')
const words = () => screen.getByTestId('sketch-words') as HTMLInputElement
const note = () => screen.queryByTestId('sketch-note')
const write = (text: string) => fireEvent.change(words(), { target: { value: text } })
/** Enter in the field: the form is submitted. */
const enter = () => fireEvent.submit(question())
/** A sound is rendered for a sketch, which is real work: what waits on one waits longer than `waitFor` gives. */
const eventually = (check: () => void) => waitFor(check, { timeout: 20_000 })
const content = (request: TurnRequest, index = 0) => (request.messages[index] as { content: string }).content

describe('Sketch: drawing one', () => {
  it('draws where a sound should be and how loud along the way, and asks what it is', () => {
    const view = field()
    expect(SNAP_SEC).toBe(0.5)
    expect(surface().style.cursor).toBe('crosshair')

    // While it is drawn the sketch follows the pointer, and nothing is on the field yet.
    fireEvent.pointerDown(surface(), { ...MOUSE, clientX: 100, clientY: 150 })
    fireEvent.pointerMove(surface(), { ...MOUSE, clientX: 150, clientY: 130 })
    expect(boxes().map((box) => box.dataset.state)).toEqual(['drawing'])
    expect(sketches(view.page)).toEqual([])
    expect(questions()).toEqual([])
    fireEvent.pointerMove(surface(), { ...MOUSE, clientX: 200, clientY: 110 })
    fireEvent.pointerUp(surface(), { ...MOUSE, buttons: 0, clientX: 200, clientY: 110 })

    const [sketch] = sketches(view.page)
    expect(sketch).toMatchObject({
      startSec: 4,
      durationSec: 4,
      row: 5,
      rows: 3,
      levels: [
        [0, 0.2],
        [1, 1],
      ],
      words: '',
      state: 'asking',
      by: 'You',
    })
    // The box stands where it was drawn, with its line in it.
    const [box] = boxes()
    expect(box.dataset).toMatchObject({ sketch: sketch.id, state: 'asking' })
    expect(box.style).toMatchObject({ left: '100px', top: '100px', width: '100px', height: '60px' })
    expect(box.querySelector('polyline')).not.toBeNull()
    // Its question hangs from its lower left corner, with the words to write in hand.
    expect(question().style).toMatchObject({ left: '100px', top: '160px', width: '320px' })
    expect(question().dataset.placed).toBe('under')
    expect(document.activeElement).toBe(words())
    expect(words().placeholder).toBe('Describe the sound')
    // The row reads back how long it is; the whole of what was drawn is its title.
    expect(screen.getByTestId('sketch-drawn').textContent).toBe('4 s')
    expect(screen.getByTestId('sketch-drawn').title).toBe('4 s, swells')
    expect(screen.getByTestId('sketch-make').textContent).toBe('Make')

    // Not painted, and no undo step.
    expect(view.page.arrangement.snapshot.strokes).toEqual([])
    expect(view.page.arrangement.snapshot.canUndo).toBe(false)
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('sketches two seconds (one bar, underneath) at one level from a click', () => {
    const view = field()
    // 5.3 s in, on row 9.
    drag([[132, 190]])
    expect(sketches(view.page)).toMatchObject([{ startSec: 5, durationSec: 2, row: 9, rows: 2, levels: [] }])
    expect(screen.getByTestId('sketch-drawn').textContent).toBe('2 s')
    // At the end of the loop it is as long as there is room.
    drag([[790, 30]])
    expect(sketches(view.page)[1]).toMatchObject({ startSec: 31.5, durationSec: 0.5 })
  })

  it('keeps a level drag level, and draws from right to left as from left to right', () => {
    const view = field()
    drag([
      [300, 95],
      [250, 97],
      [200, 94],
    ])
    expect(sketches(view.page)).toMatchObject([{ startSec: 8, durationSec: 4.5, row: 4, rows: 2, levels: [] }])
    expect(screen.getByTestId('sketch-drawn').textContent).toBe('4.5 s')
  })

  it('leaves the beat grid with Alt', () => {
    const view = field()
    drag(
      [
        [110, 150],
        [190, 110],
      ],
      { altKey: true },
    )
    const [sketch] = sketches(view.page)
    expect(sketch.startSec).toBeCloseTo(4.4)
    expect(sketch.durationSec).toBeCloseTo(3.2)
  })

  it('stands the question on the sketch where the field has no room under it', () => {
    field()
    // On the last rows of the room.
    drag([
      [100, 478],
      [200, 450],
    ])
    expect(question().dataset.placed).toBe('over')
    // Its words, 28 px, and the line that says there is no model, 22 px, over a box that starts on row 22.
    expect(question().style.top).toBe(`${22 * ROW_PX - 28 - 22}px`)
  })

  it('keeps the question inside the loop at its right end', () => {
    field()
    drag([
      [700, 150],
      [790, 110],
    ])
    expect(question().style.left).toBe('480px')
  })

  it('takes every sketch the person draws, past what an agent may put there', () => {
    const view = field()
    act(() => {
      for (let index = 0; index < MAX_SKETCHES; index += 1) {
        view.page.sketches.add({ startSec: index, durationSec: 1, row: 20, rows: 2, levels: [] }, 'Claude Code')
      }
    })
    expect(view.page.sketches.room).toBe(0)
    drag(SWELL)
    // It stays where it was drawn, asking: nothing the person draws goes without a word.
    expect(sketches(view.page)).toHaveLength(MAX_SKETCHES + 1)
    expect(sketches(view.page)[MAX_SKETCHES]).toMatchObject({ startSec: 4, durationSec: 4, by: 'You', state: 'asking' })
    expect(boxes()).toHaveLength(MAX_SKETCHES + 1)
  })

  it('cuts a sketch at the end of a shorter piece, and has one past it again when the piece is long again', async () => {
    const view = field({ server: null })
    drag(SWELL)
    // A click at 20 s: one bar, past where the piece is about to end.
    drag([[500, 300]])
    const [across, past] = sketches(view.page)
    expect(boxes().map((box) => box.dataset.sketch)).toEqual([across.id, past.id])
    // Three bars at 120 bpm: 6 s. The swell runs from 4 s to 8 s.
    act(() => void view.page.arrangement.setBars(3))
    expect(boxes().map((box) => box.dataset.sketch)).toEqual([across.id])
    expect(questions().map((row) => row.dataset.sketch)).toEqual([across.id])
    expect(screen.getByTestId('sketch-drawn').textContent).toBe('2 s')
    // Nothing of either is lost.
    expect(sketches(view.page)).toEqual([across, past])

    write('a pad')
    enter()
    await eventually(() => expect(view.page.arrangement.snapshot.strokes).toHaveLength(1))
    // The stroke ends where the piece does, with the line as far as it was drawn up to there.
    expect(view.page.arrangement.snapshot.strokes[0]).toMatchObject({
      id: across.id,
      startSec: 4,
      durationSec: 2,
      automation: [
        [0, 0.2],
        [1, 0.6],
      ],
    })

    act(() => void view.page.arrangement.setBars(16))
    expect(boxes().map((box) => box.dataset.sketch)).toEqual([past.id])
  })

  it('leaves the keyboard where it is when a sketch the piece had cut off is on the field again', () => {
    const view = field()
    // A click at 20 s: one bar, past where the piece is about to end.
    drag([[500, 300]])
    expect(document.activeElement).toBe(words())
    // The person goes on to something else, and makes the piece shorter and long again.
    act(() => words().blur())
    act(() => void view.page.arrangement.setBars(3))
    expect(questions()).toEqual([])
    act(() => void view.page.arrangement.setBars(16))
    expect(questions()).toHaveLength(1)
    expect(document.activeElement).toBe(document.body)
    // One drawn now is asked as ever.
    drag(SWELL)
    expect(document.activeElement).toBe(screen.getAllByTestId('sketch-words')[1])
  })

  it('takes back a sketch whose pointer the system took', () => {
    const view = field()
    fireEvent.pointerDown(surface(), { ...MOUSE, clientX: 100, clientY: 150 })
    fireEvent.pointerMove(surface(), { ...MOUSE, clientX: 200, clientY: 110 })
    expect(boxes()).toHaveLength(1)
    fireEvent.pointerCancel(surface(), { ...MOUSE, buttons: 0, clientX: 200, clientY: 110 })
    expect(boxes()).toEqual([])
    expect(sketches(view.page)).toEqual([])
  })
})

describe('Sketch: the key held under another tool', () => {
  it('sketches with the brush in hand, and paints without the key', () => {
    const view = field({ tool: 'paint' })
    drag(SWELL, { ctrlKey: true })
    expect(sketches(view.page)).toMatchObject([{ startSec: 4, durationSec: 4, rows: 3 }])
    expect(view.page.arrangement.snapshot.strokes).toEqual([])

    // The same drag without the key is paint.
    drag([
      [400, 150],
      [500, 110],
    ])
    expect(sketches(view.page)).toHaveLength(1)
    expect(view.page.arrangement.snapshot.strokes).toMatchObject([{ sampleId: 1, startSec: 16, durationSec: 4 }])
  })

  it('sketches without a brush picked too', () => {
    const view = field({ tool: 'paint', brush: false })
    drag(SWELL, { ctrlKey: true })
    expect(sketches(view.page)).toHaveLength(1)
  })

  it('sketches on the open field under Select, where a plain click still puts the playhead', () => {
    const view = field({ tool: 'select' })
    drag(SWELL, { ctrlKey: true })
    expect(sketches(view.page)).toHaveLength(1)
    expect(view.onSeek).not.toHaveBeenCalled()
    drag([[400, 150]])
    expect(sketches(view.page)).toHaveLength(1)
    expect(view.onSeek).toHaveBeenCalledWith(16)
  })

  it('leaves a stroke under Select to the stroke: its keys are its own', () => {
    const view = field({ tool: 'select' })
    act(() =>
      view.page.arrangement.commit(
        [{ ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }), id: 'a', durationSec: 8 }],
        'Paint',
      ),
    )
    const stroke = screen.getByTestId('timeline-clip')
    fireEvent.pointerDown(stroke, { ...MOUSE, clientX: 180, clientY: 85, ctrlKey: true })
    fireEvent.pointerUp(stroke, { ...MOUSE, buttons: 0, clientX: 180, clientY: 85, ctrlKey: true })
    expect(sketches(view.page)).toEqual([])
    expect(boxes()).toEqual([])
  })

  it('is Cmd on a Mac, where Ctrl is not the key', () => {
    vi.spyOn(window.navigator, 'userAgent', 'get').mockReturnValue(MAC)
    const view = field({ tool: 'paint' })
    drag(SWELL, { metaKey: true })
    expect(sketches(view.page)).toHaveLength(1)
    expect(view.page.arrangement.snapshot.strokes).toEqual([])
    // Ctrl paints there, as no key does.
    drag(
      [
        [400, 150],
        [500, 110],
      ],
      { ctrlKey: true },
    )
    expect(sketches(view.page)).toHaveLength(1)
    expect(view.page.arrangement.snapshot.strokes).toHaveLength(1)
  })

  it('does nothing with the eraser or the automate tool in hand', () => {
    for (const tool of ['erase', 'automate'] as const) {
      const view = field({ tool })
      drag(SWELL, { ctrlKey: true })
      expect(sketches(view.page), tool).toEqual([])
      cleanup()
    }
  })
})

describe('Sketch: the question', () => {
  it('lets the sketch go with Esc, and with its close cell', () => {
    const view = field()
    drag(SWELL)
    fireEvent.keyDown(words(), { key: 'Escape' })
    expect(sketches(view.page)).toEqual([])
    expect(boxes()).toEqual([])
    expect(questions()).toEqual([])

    drag(SWELL)
    fireEvent.click(screen.getByTestId('sketch-drop'))
    expect(sketches(view.page)).toEqual([])
    // Nothing was laid down: there is nothing to undo.
    expect(view.page.arrangement.snapshot.canUndo).toBe(false)
  })

  it('is not the field: a press in it draws nothing and moves no playhead', () => {
    const view = field({ tool: 'select' })
    drag(SWELL, { ctrlKey: true })
    fireEvent.pointerDown(words(), { ...MOUSE, clientX: 120, clientY: 170 })
    fireEvent.pointerUp(words(), { ...MOUSE, buttons: 0, clientX: 120, clientY: 170 })
    expect(view.onSeek).not.toHaveBeenCalled()
    expect(sketches(view.page)).toHaveLength(1)
  })

  it('keeps what is being typed in each question while another sketch is drawn', () => {
    field()
    drag(SWELL)
    write('a distant bell')
    drag([
      [400, 300],
      [500, 260],
    ])
    const fields = screen.getAllByTestId('sketch-words') as HTMLInputElement[]
    expect(fields.map((input) => input.value)).toEqual(['a distant bell', ''])
    // The one just drawn is the one asked.
    expect(document.activeElement).toBe(fields[1])
  })

  it('says in the info view what the tool, the key and the question do', () => {
    const tool = fieldInfo('sketch', { hasBrush: true, depth: 1 })
    expect(tool.title).toBe('Sketch')
    expect(tool.text).toMatch(/^Drag from where a sound should start to where it ends, up for loud and down for soft/)
    expect(tool.text).toMatch(/A click on the open field sketches 2 seconds from that point/)
    // The two tools that put sounds on the field say the key, as this platform has it.
    for (const other of ['select', 'paint'] as const) {
      expect(fieldInfo(other, { hasBrush: true, depth: 1 }).text, other).toMatch(/Ctrl\+drag sketches a sound to be made/)
    }
    expect(fieldInfo('paint', { hasBrush: false, depth: 1 }).text).toMatch(/Ctrl\+drag sketches a sound to be made/)
    expect(fieldInfo('erase', { hasBrush: true, depth: 1 }).text).not.toMatch(/sketch/)
    expect(strokeInfo('sketch', null, { hasBrush: true, trimmable: true }).info).toMatch(/^A sketch is drawn over what is there/)

    const view = field()
    drag(SWELL)
    expect(findInfo(words(), view.container)?.entry).toMatchObject({ title: 'Describe the sound' })
    expect(findInfo(words(), view.container)?.entry.text).toMatch(/Esc lets the sketch go/)
    expect(findInfo(screen.getByTestId('sketch-drawn'), view.container)?.entry.title).toBe('What was drawn')
    expect(findInfo(screen.getByTestId('sketch-drop'), view.container)?.entry.title).toBe('Let go')
  })
})

describe('Sketch: filled where there is no model', () => {
  it('says so, picks a generated sound by the words and puts it in the sketch', async () => {
    const view = field({ server: null })
    drag(SWELL)
    expect(note()?.textContent).toBe(NO_MODEL_LINE)
    expect(findInfo(note()!, view.container)?.entry.text).toMatch(/this build runs without it/)
    const { id } = sketches(view.page)[0]
    write('  a warm soft pad ')
    enter()

    await eventually(() => expect(view.page.arrangement.snapshot.strokes).toHaveLength(1))
    const [stroke] = view.page.arrangement.snapshot.strokes
    // The sketch is the stroke: its id, its place, its rows, and the line that was drawn as its level.
    expect(stroke).toMatchObject({
      id,
      startSec: 4,
      durationSec: 4,
      row: 5,
      rows: 3,
      automation: [
        [0, 0.2],
        [1, 1],
      ],
    })
    await eventually(() => expect(sketches(view.page)).toEqual([]))
    expect(boxes()).toEqual([])
    expect(questions()).toEqual([])
    // The words named a pad, and that is what was generated, in the key of the piece.
    const made = view.page.made.sound(stroke.sampleId)
    expect(made?.generated?.kind).toBe('pad')
    expect(view.page.page.selectedId).toBe(id)
    // It went to the sketch: the browser is left on what was open.
    expect(view.page.page.browser).toEqual({ mode: 'samples', tab: 'factory' })
    // One step: undo takes the stroke, and the sketch does not come back.
    act(() => view.page.arrangement.undo())
    expect(view.page.arrangement.snapshot.strokes).toEqual([])
    expect(view.page.arrangement.snapshot.canUndo).toBe(false)
    expect(sketches(view.page)).toEqual([])
  })

  it('goes by the shape of the sketch when nothing is written', async () => {
    const view = field({ server: null })
    // Half a bar at one level: a hit.
    drag([
      [100, 150],
      [120, 150],
    ])
    enter()
    await eventually(() => expect(view.page.arrangement.snapshot.strokes).toHaveLength(1))
    const [stroke] = view.page.arrangement.snapshot.strokes
    expect(view.page.made.sound(stroke.sampleId)?.generated?.kind).toBe('oneshot')
  })
})

describe('Sketch: filled by the agent', () => {
  it('hands the words and the drawing to the agent, which makes the sound and fills the sketch', async () => {
    const answer = held()
    const { send, requests } = fakeSend(
      calls('A soft pad.', call('c1', 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })),
      answer.reply,
      says('A soft pad that swells is in the sketch.'),
    )
    const view = field({ server: MODEL, send })
    const { page } = view
    drag(SWELL)
    // With a model there is nothing to say about one.
    expect(note()).toBeNull()
    const { id } = sketches(page)[0]
    write('a warm pad')
    enter()

    // While the agent works the row says how far it is and offers Stop, and the sketch says its words.
    await eventually(() => expect(requests).toHaveLength(2))
    expect(question().dataset.state).toBe('making')
    expect(screen.queryByTestId('sketch-words')).toBeNull()
    // The second request leaves as the first step ends; the row's line follows at the next render.
    await eventually(() => expect(screen.getByTestId('sketch-step').textContent).toBe('Step 1 done, thinking'))
    expect(screen.getByTestId('sketch-stop').textContent).toBe('Stop')
    expect(boxes()[0].textContent).toBe('a warm pad')
    expect(boxes()[0].dataset.state).toBe('making')
    expect(undescribedControls(view.container)).toEqual([])

    const { soundId } = lastResult(requests[1])
    await act(async () =>
      answer.answer(calls('', call('c2', 'use_tool', { name: 'fill_sketch', arguments: { sketchId: id, soundId } }))),
    )
    await eventually(() => expect(requests).toHaveLength(3))
    await eventually(() => expect(sketches(page)).toEqual([]))
    expect(page.arrangement.snapshot.strokes).toMatchObject([
      {
        id,
        sampleId: soundId,
        startSec: 4,
        durationSec: 4,
        row: 5,
        rows: 3,
        automation: [
          [0, 0.2],
          [1, 1],
        ],
      },
    ])
    expect(boxes()).toEqual([])
    expect(questions()).toEqual([])
    // What fill_sketch told the agent: the stroke it is now.
    expect(lastResult(requests[2])).toMatchObject({ filled: { strokeId: id, soundId }, sketches: 0, total: 1 })

    // The words went as the person's, the brief beside them, the session under both.
    expect(content(requests[0])).toMatch(
      /^Fill the sketch at bar 3 \(2 bars, swells\): a warm pad\n\n<from-the-page>\nThis came from a sketch on the paint field: [^]*\n<\/from-the-page>\n\n<session>\n/,
    )
    expect(content(requests[0])).toContain(`The sketch has the id "${id}"`)
    expect(content(requests[0])).toContain('The key of the piece is C major.')
    expect(content(requests[0])).toContain('use_tool with name "fill_sketch"')
  })

  it('says to the agent where the sketch is, what was drawn and how to fill it', () => {
    const page = createTestHost()
    const sketch = page.sketches.add({
      startSec: 4,
      durationSec: 4,
      row: 5,
      rows: 3,
      levels: [
        [0, 0.2],
        [1, 1],
      ],
    })!
    page.sketches.ask(sketch.id, ' a distant bell ')
    const asked = page.sketches.find(sketch.id)!
    expect(sketchMessage(asked, 120)).toBe('Fill the sketch at bar 3 (2 bars, swells): a distant bell')
    expect(sketchMessage({ ...asked, words: '', levels: [] }, 120)).toBe(
      'Fill the sketch at bar 3 (2 bars) with what fits there',
    )
    const brief = sketchBrief(asked, { bpm: 120, key: 'E minor' })
    expect(brief).toContain(`The sketch has the id "${sketch.id}"`)
    expect(brief).toContain('starts at 4 s (bar 3) and is 4 s long (2 bars) at 120 bpm, on rows 5 to 7 of 24')
    expect(brief).toContain('The key of the piece is E minor.')
    expect(brief).toContain('swells, as [position, level] points: [[0,0.2],[1,1]]')
    expect(brief).toContain('create_sound')
    expect(brief).toContain('Give it durationSec 4')
    expect(brief).toContain(`use_tool with name "fill_sketch" and arguments {"sketchId": "${sketch.id}"`)
    expect(brief).toContain('do not build the swell or the fade into the sound')
    expect(brief).toContain('Do not ask back')
    // A level sketch says so, and one longer than a sound can be rendered asks for a loop.
    const long = sketchBrief({ ...asked, durationSec: 90, levels: [] }, { bpm: 120, key: 'E minor' })
    expect(long).toContain('They drew it level')
    expect(long).toContain('make one that loops')
    expect(long).not.toContain('Give it durationSec')
  })

  it('asks for a sound that fills the sketch: none shorter than it, and none shorter than a sound can be', () => {
    const page = createTestHost()
    const sketch = page.sketches.add({ startSec: 0, durationSec: 4, row: 5, rows: 2, levels: [] })!
    const asked = (durationSec: number) =>
      Number(/Give it durationSec ([\d.]+),/.exec(sketchBrief({ ...sketch, durationSec }, { bpm: 72, key: 'C major' }))![1])
    expect(asked(4)).toBe(4)
    // Four beats at 72 bpm are 3.3333… s: rounded down, the sound would end before the sketch does.
    expect(asked(10 / 3)).toBe(3.34)
    // Drawn off the grid, a sketch can be shorter than create_sound renders: the shortest it does is asked for.
    const shortest = (agentTool('create_sound')!.input.properties as Record<string, { minimum: number }>).durationSec.minimum
    expect(asked(0.1)).toBe(shortest)
  })

  it('is filled whole by a sound made as long as the brief asks, where a beat is no round number of seconds', async () => {
    let view!: ReturnType<typeof field>
    const { send, requests } = fakeSend(
      (request) =>
        calls(
          '',
          call('c1', 'create_sound', {
            name: 'Two sines',
            durationSec: Number(/Give it durationSec ([\d.]+),/.exec(content(request))![1]),
            instrument: { deviceId: 'sine' },
            notes: [{ note: 60, atSec: 0, durSec: 1 }],
          }),
        ),
      (request) =>
        calls(
          '',
          call('c2', 'use_tool', {
            name: 'fill_sketch',
            arguments: { sketchId: sketches(view.page)[0].id, soundId: lastResult(request).soundId },
          }),
        ),
      says('Two sines are in the sketch.'),
    )
    view = field({ server: MODEL, send })
    // Four beats at 72 bpm: 3.3333… s.
    act(() => void view.page.sketches.add({ startSec: 0, durationSec: 10 / 3, row: 5, rows: 2, levels: [] }))
    write('two sines')
    enter()
    await eventually(() => expect(requests).toHaveLength(3))
    // The stroke is as long as the sketch was, and the agent is not told that its sound ended early.
    expect(view.page.arrangement.snapshot.strokes[0].durationSec).toBeCloseTo(10 / 3, 9)
    expect(lastResult(requests[2]).note).toBeUndefined()
  })

  it('fills the sketch itself with what the agent made, when the agent did not put it there', async () => {
    const { send } = fakeSend(
      calls('', call('c1', 'generate_sound', { kind: 'drone', seed: 2, chord: 1 })),
      says('A low drone, made for the sketch.'),
    )
    const view = field({ server: MODEL, send })
    drag(SWELL)
    const { id } = sketches(view.page)[0]
    enter()
    await eventually(() => expect(view.page.arrangement.snapshot.strokes).toHaveLength(1))
    expect(view.page.arrangement.snapshot.strokes[0]).toMatchObject({ id, startSec: 4, rows: 3 })
    await eventually(() => expect(sketches(view.page)).toEqual([]))
  })

  it('keeps the sketch and its words when nothing came of it, and says why', async () => {
    const { send, requests } = fakeSend(says('I am not sure what a glorp is.'))
    const view = field({ server: MODEL, send })
    drag(SWELL)
    write('a glorp')
    enter()
    await eventually(() => expect(question().dataset.state).toBe('failed'))
    expect(note()?.textContent).toBe('I am not sure what a glorp is.')
    expect(note()?.getAttribute('role')).toBe('alert')
    expect(boxes()[0].dataset.state).toBe('failed')
    // The words are still there to change, and Make asks again.
    expect(words().value).toBe('a glorp')
    expect(view.page.arrangement.snapshot.strokes).toEqual([])
    expect(undescribedControls(view.container)).toEqual([])
    write('a bell')
    enter()
    await eventually(() => expect(requests).toHaveLength(2))
    expect(content(requests[1], requests[1].messages.length - 1)).toMatch(/^Fill the sketch at bar 3 \(2 bars, swells\): a bell\n/)
  })

  it('stops with Stop: the question opens again with the words kept', async () => {
    const { send, requests } = fakeSend(hangs)
    const view = field({ server: MODEL, send })
    drag(SWELL)
    write('a distant bell')
    enter()
    await eventually(() => expect(requests).toHaveLength(1))
    expect(screen.getByTestId('sketch-step').textContent).toBe('Thinking')
    fireEvent.click(screen.getByTestId('sketch-stop'))
    await eventually(() => expect(question().dataset.state).toBe('asking'))
    expect(words().value).toBe('a distant bell')
    expect(note()).toBeNull()
    expect(sketches(view.page)).toHaveLength(1)
  })

  it('stops the agent when the sketch it is making is let go', async () => {
    const { send, requests } = fakeSend(hangs)
    const view = field({ server: MODEL, send })
    drag(SWELL)
    enter()
    await eventually(() => expect(requests).toHaveLength(1))
    fireEvent.click(screen.getByTestId('sketch-drop'))
    expect(sketches(view.page)).toEqual([])
    await eventually(() => expect(send.mock.calls[0][1].aborted).toBe(true))
    expect(view.page.arrangement.snapshot.strokes).toEqual([])
  })

  it('makes sketches one after another: the second waits its turn', async () => {
    const first = held()
    const { send, requests } = fakeSend(first.reply, says('Nothing for this one.'))
    const view = field({ server: MODEL, send })
    drag(SWELL)
    write('one')
    enter()
    drag([
      [400, 300],
      [500, 260],
    ])
    fireEvent.change(screen.getByTestId('sketch-words'), { target: { value: 'two' } })
    fireEvent.submit(screen.getByTestId('sketch-words').closest('form')!)

    await eventually(() => expect(requests).toHaveLength(1))
    expect(sketches(view.page).map((sketch) => sketch.state)).toEqual(['making', 'waiting'])
    // In line, its words are on the sketch and its row only says that it waits.
    const waiting = questions()[1]
    expect(waiting.dataset.state).toBe('waiting')
    expect(waiting.style.width).toBe('100px')
    expect(waiting.textContent).toContain('Waiting')
    expect(boxes()[1].textContent).toBe('two')
    expect(undescribedControls(view.container)).toEqual([])

    // The first is answered: the second is asked.
    await act(async () => first.answer(says('Nothing for this one either.')))
    await eventually(() => expect(requests).toHaveLength(2))
    await eventually(() => expect(sketches(view.page).map((sketch) => sketch.state)).toEqual(['failed', 'failed']))
    expect(content(requests[1], requests[1].messages.length - 1)).toMatch(/: two\n/)
  })

  it('waits while the agent is at work on something from its own pane', async () => {
    const pane = held()
    const { send, requests } = fakeSend(pane.reply, says('Nothing.'))
    const view = field({ server: MODEL, send })
    view.sayInPane('make it darker')
    await eventually(() => expect(requests).toHaveLength(1))
    drag(SWELL)
    enter()
    expect(sketches(view.page)[0].state).toBe('waiting')
    expect(requests).toHaveLength(1)
    await act(async () => pane.answer(says('Darker now.')))
    await eventually(() => expect(requests).toHaveLength(2))
    expect(content(requests[1], requests[1].messages.length - 1)).toMatch(/^Fill the sketch at bar 3/)
  })
})
