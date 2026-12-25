// @vitest-environment jsdom
//
// Focus mode's bar while the piece is performed: where the hand was, the
// scenes; where Deal and the tools were, the hand's five sounds as cues, the
// three dials as bars a finger drags along, Reset and the way out. And the
// tab on the bar's top edge that goes between this bar and the hand.
//
// The bar here stands on a real rig that follows a real arrangement, as the
// page wires them (`use-perform.ts`). With no engine a move stands at once;
// where a test needs the grid, the rig is handed an engine on a clock the
// test moves.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  createEngine,
  emptyPerformSet,
  withScene,
  type PerformFollow,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { MockAudioBuffer, asAudioContext, createMockContext } from '@kieranklaassen/live-mix/testing'

import { Arrangement } from '@/pages/live/arrangement'
import { HAND_KINDS, type HandSound } from '@/pages/live/focus-hand'
import { shortcutLabel } from '@/pages/live/keymap'
import {
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  mapTargetFor,
  performActionPlace,
  performDialMacro,
} from '@/pages/live/map-targets'
import { PERFORM_DIALS, PerformRig, followPiece, soundTrack, storableSet } from '@/pages/live/perform'
import PerformStrip, { FOCUS_PERFORM_STORAGE_KEY, FocusBarTab, type FocusBar } from '@/pages/live/perform-strip'
import { KEYS_SOUND, nextSceneName, sceneIdFor, type DeckSound } from '@/pages/live/perform-view'
import { resetFocusedControl } from '@/pages/live/use-live-shortcuts'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

/** What a test started that outlives its render: a rig following its piece. */
const stops: (() => void)[] = []

afterEach(() => {
  cleanup()
  for (const stop of stops.splice(0)) stop()
  vi.useRealTimers()
})

// Three painted sounds, in the order they were first used, and the keys: a scene's dots.
const PAINTED = [
  { sampleId: 11, name: 'Low drone', colour: 2, kind: 'drone' },
  { sampleId: 12, name: 'Glass pad', colour: 4, kind: 'pad' },
  { sampleId: 13, name: 'Hill wind', colour: null, kind: null },
] as const
const [DRONE, PAD, WIND] = PAINTED.map((sound) => soundTrack(sound.sampleId))
const SOUNDS: readonly DeckSound[] = [
  ...PAINTED.map((sound) => ({ ...sound, track: soundTrack(sound.sampleId) })),
  KEYS_SOUND,
]

// The hand: one sound of each kind, which are the cues here.
const NAMES = ['Deep drone', 'Slow pad', 'Rain on a roof', 'Bowl', 'Harp phrase']
const HAND: HandSound[] = HAND_KINDS.map((kind, slot) => ({
  id: 1_000_000_100 + slot,
  name: NAMES[slot],
  url: `/factory/${slot}`,
  kind,
  durationSec: 8,
}))

function scene(id: string, name: string, over: Partial<PerformScene> = {}): PerformScene {
  return { id, name, rides: {}, dials: {}, ...over }
}

const DAWN = scene('dawn', 'Dawn', { rides: { [DRONE]: 1, [PAD]: 1, [WIND]: 1 } })
const NIGHT = scene('night', 'Night', { rides: { [DRONE]: 1, [PAD]: 0 }, dials: { tone: 0.25 }, morphBars: 4 })
const RULE: PerformFollow = { a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 8 } }

type Props = ComponentProps<typeof PerformStrip>

/** The bar over a piece that has a stroke of each sound and the set it is handed. */
function strip({ set = {}, ...over }: Partial<Props> & { set?: Partial<PerformSet> } = {}) {
  const arrangement = new Arrangement()
  arrangement.commit(
    PAINTED.map((sound, index) =>
      createSampleRegion({
        sampleId: sound.sampleId,
        name: sound.name,
        url: `/sounds/${sound.sampleId}`,
        startSec: index * 4,
        row: index * 3,
      }),
    ),
    'Paint',
  )
  arrangement.setPerform({ ...emptyPerformSet(), ...set }, 'Set')
  const rig = new PerformRig(arrangement.snapshot.perform, {
    bpm: () => arrangement.bpm,
    seed: () => arrangement.snapshot.seed,
  })
  stops.push(followPiece(rig, arrangement), () => rig.dispose())
  const props = {
    rig,
    sounds: SOUNDS,
    hand: HAND,
    playing: false,
    onPlay: vi.fn<Props['onPlay']>(),
    onGo: vi.fn<Props['onGo']>((id) => void rig.go(id)),
    onFire: vi.fn<Props['onFire']>(),
    // As the page keeps a scene: named by its place, written into the set, and the music is in it from then.
    onCapture: vi.fn<Props['onCapture']>(() => {
      const { set: now } = rig.snapshot
      const name = nextSceneName(now)
      const kept = rig.capture({ id: sceneIdFor(now, name), name })
      arrangement.setPerform(storableSet(withScene(now, kept)), 'Capture scene')
      rig.go(kept.id, { quantize: 'none', morphBars: 0 })
    }),
    onLeave: vi.fn<Props['onLeave']>(),
    ...over,
  } satisfies Props
  const view = render(<PerformStrip {...props} />)
  return {
    ...view,
    props,
    rig,
    /** The set as the piece keeps it. */
    kept: () => arrangement.snapshot.perform,
    /** How many undo steps the piece has. */
    steps: () => arrangement.undoSteps.length,
  }
}

/**
 * The sound on: the rig plays on an engine whose clock the test moves. 120
 * in four, as the piece is: a beat is half a second and a bar two.
 */
function soundOn(rig: PerformRig) {
  const context = createMockContext({ sampleRate: 48_000, currentTime: 100 })
  const engine = createEngine({
    context: asAudioContext(context),
    loop: { enabled: true, lengthSec: 32 },
    setIntervalFn: () => 0 as unknown as ReturnType<typeof setInterval>,
    clearIntervalFn: () => {},
  })
  act(() => rig.attach({ engine, strip: () => null, host: () => {} }))
  return {
    engine,
    play: () => act(() => engine.transport.start()),
    /** Moves the clock on, the engine looking ahead every 25 ms as it does while it runs. */
    advance: (sec: number) =>
      act(() => {
        for (let step = 0; step < Math.round(sec / 0.025); step += 1) {
          context.advanceClock(0.025)
          engine.scheduler.tick('timer')
        }
      }),
  }
}

const cell = (id: string) => screen.getByTestId(`perform-strip-${id}`)
const gone = (id: string) => screen.queryByTestId(`perform-strip-${id}`) === null
const info = (id: string) => findInfo(cell(id))!.entry
const line = () => cell('line').textContent
const checked = (id: string) => cell(id).getAttribute('aria-checked') === 'true'
const disabled = (id: string) => (cell(id) as HTMLButtonElement).disabled
const press = (id: string) => fireEvent.click(cell(id))
const stands = (id: string) => cell(`dial-${id}`).getAttribute('aria-valuenow')

/** jsdom lays nothing out: a dial's bar is given its box, 200 px long from 40. */
function bar(id: string): HTMLElement {
  const track = cell(`dial-${id}`)
  const box = { left: 40, top: 10, width: 200, height: 40 }
  track.getBoundingClientRect = () =>
    ({ ...box, right: box.left + box.width, bottom: box.top + box.height, x: box.left, y: box.top }) as DOMRect
  return track
}

/** A place along that bar, by where its dial would stand. */
const along = (value: number) => ({ pointerId: 1, button: 0, clientX: 40 + value * 200, clientY: 30 })

describe('the perform bar of focus mode', () => {
  it('has where the performance stands, Play, the scenes, the hand as cues, the dials, Reset and Leave', () => {
    strip({ set: { scenes: [DAWN, NIGHT] } })
    expect(screen.getByTestId('perform-strip').hasAttribute('data-compact')).toBe(false)
    expect(screen.getByRole('status')).toBe(cell('line'))
    expect(line()).toBe('As composed')
    expect(cell('play').getAttribute('aria-label')).toBe('Play')
    const scenes = within(screen.getByRole('radiogroup', { name: 'Scenes' })).getAllByRole('radio')
    expect(scenes.map((pad) => pad.textContent)).toEqual(['1Dawn', '2Night'])
    expect(cell('capture').getAttribute('aria-label')).toBe('Capture a scene')
    // The five sounds of the hand, by kind, each with its name.
    const cues = within(screen.getByRole('group', { name: 'Cues' })).getAllByRole('button')
    expect(cues).toEqual(HAND_KINDS.map((kind) => cell(`cue-${kind}`)))
    expect(cues.map((cue) => cue.textContent)).toEqual(NAMES)
    expect(cues.map((cue) => cue.getAttribute('aria-label'))).toEqual(NAMES.map((name) => `Play ${name}`))
    expect(cues.every((cue) => cue.querySelector('svg') !== null)).toBe(true)
    // The three dials, each a bar of its own, at rest.
    expect(screen.getAllByRole('slider').map((slider) => slider.getAttribute('aria-label'))).toEqual([
      'Energy',
      'Space',
      'Tone',
    ])
    expect(PERFORM_DIALS.map((dial) => stands(dial.id))).toEqual(['100', '50', '50'])
    expect(PERFORM_DIALS.map((dial) => cell(`dial-${dial.id}`).textContent)).toEqual(['Energy', 'Space', 'Tone'])
    expect(gone('dial-turn')).toBe(true)
    expect(cell('reset').textContent).toBe('Reset')
    expect(cell('leave').textContent).toBe('Leave')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says of every cell what it does, with the keys there are', () => {
    strip({ set: { scenes: [DAWN, { ...NIGHT, follow: RULE }] } })
    expect(findInfo(screen.getByTestId('perform-strip'))!.entry.text).toContain(
      'A press on a stroke on the field brings its sound in or takes it out.',
    )
    expect(info('line').title).toBe('Where the performance stands')
    expect(info('play').title).toBe('Play')
    expect(info('play').text).toContain('A press on a scene starts it too.')
    expect(info('play').text).toContain(`Key: ${shortcutLabel('transport.spaceStop')}.`)
    expect(info('scene-1')).toEqual({
      title: 'Scene 1: Dawn',
      text: 'Goes to this scene on the next bar, over 2 bars.',
    })
    // A scene with a morph and a rule of its own says both.
    expect(info('scene-2').text).toBe('Goes to this scene on the next bar, over 4 bars.\nThen: next, after 8 bars.')
    expect(info('capture').text).toContain('Scenes are changed and deleted in the perform deck of the whole app.')
    expect(info('cue-oneshot').title).toBe('Bowl')
    expect(info('cue-oneshot').text).toContain('Plays Bowl, the hit of the hand, once, on the next beat.')
    expect(info('cue-oneshot').text).toContain('nothing is laid on the field')
    expect(cell('cue-oneshot').getAttribute('title')).toBe('Bowl: once, on the next beat')
    expect(info('dial-energy').text).toContain('to the left the sounds leave one after another')
    expect(info('dial-space').text).toContain('How much of the reverb the mix is given.')
    expect(info('dial-tone').text).toContain('Drag along it, or move it with the arrow keys. Pressed twice quickly, or with Delete while the keys are on it, it goes back to rest.')
    expect(info('reset').text).toBe('Nothing is being performed: the piece sounds as it was composed.')
    expect(info('leave').text).toContain('with the perform deck in its bottom bar')
    expect(info('leave').text).toContain(`${shortcutLabel('view.fullScreen')} twice`)
  })

  it('says in the line over the field that Freeze holds a moment, and only says it', () => {
    const { props, rerender } = strip()
    expect(screen.queryByTestId('perform-strip-holding')).toBeNull()
    expect(cell('line').textContent).toBe('As composed')
    rerender(<PerformStrip {...props} holding />)
    const held = cell('holding')
    expect(held.textContent).toBe('Holding')
    // After where the performance stands, in the line that is read out when it changes; nothing to press.
    expect(cell('line').contains(held)).toBe(true)
    expect(cell('line').firstElementChild?.textContent).toBe('As composed')
    expect(held.closest('button')).toBeNull()
    expect(held.querySelector('i')?.getAttribute('aria-hidden')).toBe('true')
    expect(info('holding').title).toBe('Holding')
    expect(info('holding').text).toContain('A moment is held by Freeze')
    expect(undescribedControls(document.body)).toEqual([])
    rerender(<PerformStrip {...props} />)
    expect(screen.queryByTestId('perform-strip-holding')).toBeNull()
  })

  it('says a line over the field, and has the top bar\'s notes and the tab beside it', () => {
    strip({
      notes: <p data-testid="a-note">Click once for sound</p>,
      tab: <FocusBarTab bar="perform" onChange={() => {}} />,
    })
    const over = cell('line').parentElement!
    expect(over.contains(screen.getByTestId('a-note'))).toBe(true)
    // The tab comes after the notes.
    const notes = screen.getByTestId('a-note').parentElement!
    expect([...notes.children]).toEqual([screen.getByTestId('a-note'), screen.getByTestId('focus-bar-tab')])
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    // With neither there is only the line.
    strip()
    expect(cell('line').parentElement!.children).toHaveLength(1)
  })
})

describe('scenes on the perform bar', () => {
  it('has no scenes yet: says how the first one is made', () => {
    strip()
    expect(within(screen.getByRole('radiogroup', { name: 'Scenes' })).queryAllByRole('radio')).toEqual([])
    expect(cell('none').textContent).toBe('No scenes yet. Take sounds out on the field, then press +.')
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    strip({ set: { scenes: [DAWN] } })
    expect(gone('none')).toBe(true)
  })

  it('draws a dot for each sound: what the scene does with it', () => {
    strip({ set: { scenes: [DAWN, NIGHT] } })
    const dots = (id: string) =>
      [...cell(id).querySelectorAll<HTMLElement>('.al-pad__dots > i')].map((dot) => dot.dataset.stand)
    // The drone, the pad, the wind, the keys.
    expect(dots('scene-1')).toEqual(['in', 'in', 'in', 'leaves'])
    expect(dots('scene-2')).toEqual(['in', 'out', 'leaves', 'leaves'])
  })

  it('goes to the scene that is pressed, and says the music is in it', () => {
    const { props, rig, steps } = strip({ set: { scenes: [DAWN, NIGHT] } })
    const before = steps()
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null, performing: true })
    expect(rig.snapshot.rides).toEqual({ [DRONE]: 1, [PAD]: 0 })
    expect(checked('scene-2')).toBe(true)
    expect(checked('scene-1')).toBe(false)
    expect(cell('scene-2').className).toContain('al-cell--here')
    expect(line()).toBe('Night')
    expect(info('scene-2').text).toContain('The music is in this scene. A press sets it again')
    // The dial the scene sets stands where it put it.
    expect(stands('tone')).toBe('25')
    // Nothing of it is written to the piece.
    expect(steps()).toBe(before)
    press('scene-1')
    expect(props.onGo).toHaveBeenLastCalledWith('dawn')
    expect(checked('scene-1')).toBe(true)
    expect(checked('scene-2')).toBe(false)
    expect(line()).toBe('Dawn')
  })

  it('marks the scene that waits for its line, counts the beats down, and a second press calls it off', () => {
    const { props, rig } = strip({ set: { scenes: [DAWN, NIGHT] }, playing: true })
    const sound = soundOn(rig)
    sound.play()
    // 1.3 s to the bar: the third beat from here.
    sound.advance(0.7)
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
    expect(rig.snapshot).toMatchObject({ scene: null, queued: 'night' })
    expect(cell('scene-2').hasAttribute('data-next')).toBe(true)
    expect(cell('scene-1').hasAttribute('data-next')).toBe(false)
    expect(checked('scene-2')).toBe(false)
    expect(line()).toBe('As composed · Night in 3 beats')
    expect(info('scene-2').text).toContain('Waiting for its line. A press calls it off.')
    sound.advance(0.8)
    expect(line()).toBe('As composed · Night in 1 beat')
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledTimes(1)
    expect(rig.snapshot.queued).toBeNull()
    expect(cell('scene-2').hasAttribute('data-next')).toBe(false)
    expect(line()).toBe('As composed')
    // Asked for again, it comes in on the bar.
    press('scene-2')
    sound.advance(0.7)
    expect(checked('scene-2')).toBe(true)
    expect(line()).toBe('Night')
  })

  it('says of the scene in play that waits to be set again that a press calls that off', () => {
    const { props, rig } = strip({ set: { scenes: [DAWN, NIGHT] }, playing: true })
    const sound = soundOn(rig)
    sound.play()
    press('scene-2')
    // Past the bar it came in on, and 1.3 s short of the next.
    sound.advance(2.7)
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null })
    expect(info('scene-2').text).toContain('The music is in this scene. A press sets it again')
    // Set again, it waits for its line as any scene does, and the next press is the one that calls it off.
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledTimes(2)
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: 'night' })
    expect(info('scene-2').text).toContain('Waiting for its line. A press calls it off.')
    expect(info('scene-2').text).not.toContain('A press sets it again')
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledTimes(2)
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null })
    expect(info('scene-2').text).toContain('The music is in this scene. A press sets it again')
  })

  it('keeps what is sounding as a new scene from +, and the music is in it', () => {
    const { props, rig, kept, steps } = strip({ set: { scenes: [DAWN] } })
    const before = steps()
    act(() => void rig.toggle(PAD))
    press('capture')
    expect(props.onCapture).toHaveBeenCalledTimes(1)
    expect(kept().scenes.map((item) => item.name)).toEqual(['Dawn', 'Scene 2'])
    expect(kept().scenes[1].rides).toEqual({ [DRONE]: 1, [PAD]: 0, [WIND]: 1 })
    expect(steps()).toBe(before + 1)
    expect(cell('scene-2').textContent).toBe('2Scene 2')
    expect(checked('scene-2')).toBe(true)
    expect(line()).toBe('Scene 2')
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('more scenes than the row shows', () => {
  afterEach(() => {
    vi.restoreAllMocks()
  })

  it('brings the scene the music goes to into sight, and moves nothing for one that shows already', () => {
    const names = ['Dawn', 'Mist', 'Ford', 'Mill', 'Noon', 'Lane', 'Dusk', 'Lamp', 'Rain', 'Night']
    const { rig } = strip({ set: { scenes: names.map((name) => scene(name.toLowerCase(), name)) } })
    // jsdom lays nothing out: the row shows 400px of its scenes, each 72px wide, and says where it was asked to go.
    const row = screen.getByRole('radiogroup', { name: 'Scenes' })
    const box = (left: number, width: number) =>
      ({ left, right: left + width, top: 0, bottom: 40, width, height: 40, x: left, y: 0 }) as DOMRect
    Object.defineProperty(row, 'clientWidth', { configurable: true, get: () => 400 })
    Object.defineProperty(row, 'clientHeight', { configurable: true, get: () => 40 })
    const plain = HTMLElement.prototype.getBoundingClientRect
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this === row) return box(60, 400)
      if (this.parentElement === row) return box(60 + [...row.children].indexOf(this) * 72 - row.scrollLeft, 72)
      return plain.call(this)
    })
    const scrollTo = vi.fn((to: ScrollToOptions) => {
      row.scrollLeft = to.left ?? 0
    })
    row.scrollTo = scrollTo as unknown as typeof row.scrollTo
    // No press on its cell: a key, a follow rule or the agent goes there.
    act(() => void rig.go('night', { quantize: 'none', morphBars: 0 }))
    expect(checked('scene-10')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 0, left: 320, behavior: 'smooth' })
    act(() => void rig.go('lamp', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).toHaveBeenCalledTimes(1)
    act(() => void rig.go('mist', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 0, left: 72, behavior: 'smooth' })
  })
})

describe('the hand as cues', () => {
  it('plays the sound of the cell that is pressed', () => {
    const { props } = strip()
    press('cue-oneshot')
    expect(props.onFire).toHaveBeenCalledExactlyOnceWith(HAND[3])
    press('cue-drone')
    expect(props.onFire).toHaveBeenLastCalledWith(HAND[0])
    // A cue is no scene and no move: nothing is being performed for it.
    expect(line()).toBe('As composed')
    expect(disabled('reset')).toBe(true)
  })

  it('has a cell that takes no press where the hand has no sound of that kind', () => {
    const hand = HAND.map((sound, slot) => (slot === 2 ? null : sound))
    const { props } = strip({ hand })
    expect(disabled('cue-texture')).toBe(true)
    expect(cell('cue-texture').textContent).toBe('None')
    expect(cell('cue-texture').getAttribute('aria-label')).toBe('No texture')
    expect(cell('cue-texture').getAttribute('title')).toBe('No texture in the hand')
    expect(info('cue-texture')).toEqual({ title: 'Texture', text: 'The hand has no texture.' })
    press('cue-texture')
    expect(props.onFire).not.toHaveBeenCalled()
    // The others are as they were.
    expect(disabled('cue-pad')).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('has five cells that take no press while the hand is empty', () => {
    strip({ hand: [] })
    expect(HAND_KINDS.map((kind) => disabled(`cue-${kind}`))).toEqual([true, true, true, true, true])
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says the line a cue lands on, as the piece has it', () => {
    strip({ set: { cueQuantize: 'bar' } })
    expect(cell('cue-pad').getAttribute('title')).toBe('Slow pad: once, on the next bar')
    expect(info('cue-pad').text).toContain('once, on the next bar.')
  })

  it('lights the cell of a sound for a moment once it is played', async () => {
    const { rig } = strip()
    const sound = soundOn(rig)
    const bowl = HAND[3]
    await sound.engine.samples.load(String(bowl.id), new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    vi.useFakeTimers()
    act(() => void rig.fire(bowl.id))
    expect(cell('cue-oneshot').hasAttribute('data-hit')).toBe(true)
    expect(cell('cue-pad').hasAttribute('data-hit')).toBe(false)
    act(() => void vi.advanceTimersByTime(359))
    expect(cell('cue-oneshot').hasAttribute('data-hit')).toBe(true)
    act(() => void vi.advanceTimersByTime(1))
    expect(cell('cue-oneshot').hasAttribute('data-hit')).toBe(false)
  })
})

describe('the dials as bars', () => {
  it('puts a dial where a finger comes down on its bar, and follows the finger along it', () => {
    const { rig, steps } = strip()
    const before = steps()
    const energy = bar('energy')
    fireEvent.pointerDown(energy, along(0.25))
    expect(rig.snapshot.dials).toEqual({ energy: 0.25, space: 0.5, tone: 0.5 })
    expect(stands('energy')).toBe('25')
    fireEvent.pointerMove(energy, along(0.75))
    expect(rig.snapshot.dials.energy).toBe(0.75)
    // Past an end is the end.
    fireEvent.pointerMove(energy, { pointerId: 1, clientX: 900, clientY: 30 })
    expect(rig.snapshot.dials.energy).toBe(1)
    fireEvent.pointerMove(energy, { pointerId: 1, clientX: 0, clientY: 30 })
    expect(rig.snapshot.dials.energy).toBe(0)
    // Another pointer over the bar moves nothing, nor does this one once it is let go.
    fireEvent.pointerMove(energy, { ...along(0.5), pointerId: 2 })
    fireEvent.pointerUp(energy, along(0))
    fireEvent.pointerMove(energy, along(0.5))
    expect(rig.snapshot.dials.energy).toBe(0)
    // The other button is not a press, and a press the system takes away is over.
    fireEvent.pointerDown(energy, { ...along(0.5), button: 2 })
    expect(rig.snapshot.dials.energy).toBe(0)
    fireEvent.pointerDown(energy, along(0.25))
    fireEvent.pointerCancel(energy, along(0.25))
    fireEvent.pointerMove(energy, along(0.75))
    expect(rig.snapshot.dials.energy).toBe(0.25)
    // Each bar is its own dial.
    fireEvent.pointerDown(bar('space'), along(0.75))
    fireEvent.pointerDown(bar('tone'), along(0.125))
    expect(rig.snapshot.dials).toEqual({ energy: 0.25, space: 0.75, tone: 0.125 })
    expect(line()).toBe('By hand')
    // A dial is the performance's: the piece keeps none of it.
    expect(steps()).toBe(before)
  })

  it('goes back to rest when pressed twice quickly, and steps with the arrow keys', () => {
    const { rig } = strip()
    fireEvent.pointerDown(bar('energy'), along(0.25))
    fireEvent.pointerDown(bar('tone'), along(0.25))
    fireEvent.doubleClick(cell('dial-energy'))
    fireEvent.doubleClick(cell('dial-tone'))
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(line()).toBe('As composed')
    // Delete with the keys on a bar is that same press, handed over by the key map.
    fireEvent.pointerDown(bar('tone'), along(0.25))
    cell('dial-tone').focus()
    expect(resetFocusedControl()).toBe(true)
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    const space = cell('dial-space')
    fireEvent.keyDown(space, { key: 'ArrowRight' })
    expect(rig.snapshot.dials.space).toBeCloseTo(0.52)
    fireEvent.keyDown(space, { key: 'ArrowUp' })
    expect(rig.snapshot.dials.space).toBeCloseTo(0.54)
    fireEvent.keyDown(space, { key: 'ArrowLeft', shiftKey: true })
    expect(rig.snapshot.dials.space).toBeCloseTo(0.44)
    fireEvent.keyDown(space, { key: 'ArrowDown' })
    expect(rig.snapshot.dials.space).toBeCloseTo(0.42)
    expect(stands('space')).toBe('42')
    // An arrow is the bar's own; any other key goes on to the page, and moves nothing.
    expect(fireEvent.keyDown(space, { key: 'ArrowDown' })).toBe(false)
    expect(fireEvent.keyDown(space, { key: 'h' })).toBe(true)
    expect(rig.snapshot.dials.space).toBeCloseTo(0.4)
  })

  it('fills Energy from the left, and Space and Tone from the middle where they rest', () => {
    strip()
    const fill = (id: string) => cell(`dial-${id}`).querySelector<HTMLElement>('.al-stage__fill')!.style
    const thumb = (id: string) => cell(`dial-${id}`).querySelector<HTMLElement>('.al-stage__thumb')!.style
    // The mark stands where the dial does, and whole inside the bar: a pixel in from an end, where half of it lay outside.
    const at = (percent: number) => `clamp(1px, ${percent}%, calc(100% - 1px))`
    expect([fill('energy').insetInlineStart, fill('energy').inlineSize]).toEqual(['0%', '100%'])
    expect(thumb('energy').insetInlineStart).toBe(at(100))
    // At rest there is nothing of Tone to fill, and its rest is marked.
    expect([fill('tone').insetInlineStart, fill('tone').inlineSize]).toEqual(['50%', '0%'])
    expect(cell('dial-tone').querySelector('.al-stage__rest')).toBeTruthy()
    expect(cell('dial-energy').querySelector('.al-stage__rest')).toBeNull()
    fireEvent.pointerDown(bar('energy'), along(0.25))
    expect([fill('energy').insetInlineStart, fill('energy').inlineSize]).toEqual(['0%', '25%'])
    expect(thumb('energy').insetInlineStart).toBe(at(25))
    // Down from the middle, and up from it.
    fireEvent.pointerDown(bar('tone'), along(0.25))
    expect([fill('tone').insetInlineStart, fill('tone').inlineSize]).toEqual(['25%', '25%'])
    fireEvent.pointerDown(bar('space'), along(0.75))
    expect([fill('space').insetInlineStart, fill('space').inlineSize]).toEqual(['50%', '25%'])
    expect(thumb('space').insetInlineStart).toBe(at(75))
  })

  it('takes no press on a bar that has no size yet', () => {
    const { rig } = strip()
    fireEvent.pointerDown(cell('dial-space'), { pointerId: 1, button: 0, clientX: 80, clientY: 30 })
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
  })
})

describe('Play, Reset and Leave', () => {
  it('plays and stops the loop, and says which a press does', () => {
    const { props, rerender } = strip()
    const play = cell('play')
    expect(play.getAttribute('aria-pressed')).toBe('false')
    expect(play.getAttribute('title')).toBe(`Play the loop (${shortcutLabel('transport.spaceStop')})`)
    press('play')
    expect(props.onPlay).toHaveBeenCalledTimes(1)
    rerender(<PerformStrip {...props} playing />)
    expect(play.getAttribute('aria-pressed')).toBe('true')
    expect(play.getAttribute('aria-label')).toBe('Stop')
    expect(play.className).toContain('al-cell--on')
    expect(info('play').title).toBe('Stop')
    expect(info('play').text).toContain('The performance stays as it is.')
    press('play')
    expect(props.onPlay).toHaveBeenCalledTimes(2)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('gives the piece back as it was composed on Reset, and keeps the scenes', () => {
    const { rig, kept } = strip({ set: { scenes: [DAWN, NIGHT] } })
    expect(disabled('reset')).toBe(true)
    press('scene-2')
    fireEvent.pointerDown(bar('energy'), along(0.5))
    expect(disabled('reset')).toBe(false)
    expect(info('reset').text).toContain('Gives the piece back as it was composed')
    press('reset')
    expect(rig.snapshot).toMatchObject({ scene: null, queued: null, performing: false, rides: {} })
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(PERFORM_DIALS.map((dial) => stands(dial.id))).toEqual(['100', '50', '50'])
    expect(checked('scene-2')).toBe(false)
    expect(line()).toBe('As composed')
    expect(disabled('reset')).toBe(true)
    expect(kept().scenes.map((item) => item.id)).toEqual(['dawn', 'night'])
  })

  it('resets what was played on the field too: a sound taken out by a press on its stroke', () => {
    const { rig } = strip()
    // As the page does for a press on a stroke of the pad.
    act(() => void rig.toggle(PAD))
    expect(line()).toBe('By hand')
    expect(disabled('reset')).toBe(false)
    press('reset')
    expect(rig.rideOf(PAD)).toBe(1)
    expect(line()).toBe('As composed')
  })

  it('calls off a scene that waits, though nothing is being performed yet', () => {
    const { rig } = strip({ set: { scenes: [DAWN] }, playing: true })
    const sound = soundOn(rig)
    sound.play()
    sound.advance(0.7)
    press('scene-1')
    expect(rig.snapshot).toMatchObject({ performing: false, queued: 'dawn' })
    expect(disabled('reset')).toBe(false)
    press('reset')
    expect(rig.snapshot.queued).toBeNull()
    expect(disabled('reset')).toBe(true)
  })

  it('leaves focus mode from Leave, and the performance goes on', () => {
    const { props, rig } = strip({ set: { scenes: [DAWN] } })
    press('scene-1')
    press('leave')
    expect(props.onLeave).toHaveBeenCalledTimes(1)
    expect(rig.snapshot.scene).toBe('dawn')
  })
})

describe('a key held down on this bar', () => {
  it('presses a cell once for a Return that is held: the repeats are kept from the browser', () => {
    strip({ set: { scenes: [DAWN] } })
    // The browser presses the button in focus for every repeat of the key: a voice of the hand's sound each, a scene kept each.
    for (const id of ['cue-drone', 'capture', 'scene-1', 'play', 'leave']) {
      expect(fireEvent.keyDown(cell(id), { key: 'Enter', repeat: true }), id).toBe(false)
    }
    // Let go and pressed again, Return is the cell's own press. Space held is the browser's, which presses once as it comes up.
    expect(fireEvent.keyDown(cell('cue-drone'), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(cell('cue-drone'), { key: ' ', repeat: true })).toBe(true)
  })

  it('goes on walking a dial with an arrow that is held', () => {
    const { rig } = strip()
    fireEvent.keyDown(cell('dial-energy'), { key: 'ArrowLeft' })
    fireEvent.keyDown(cell('dial-energy'), { key: 'ArrowLeft', repeat: true })
    expect(rig.snapshot.dials.energy).toBeLessThan(1)
    const once = rig.snapshot.dials.energy
    fireEvent.keyDown(cell('dial-energy'), { key: 'ArrowLeft', repeat: true })
    expect(rig.snapshot.dials.energy).toBeLessThan(once)
  })
})

describe('what a key or a controller can be given on this bar', () => {
  it('is the scenes and Reset by their place, and each dial as a macro, as on the deck', () => {
    strip({ set: { scenes: [DAWN, NIGHT] } })
    for (const place of [1, 2]) {
      const target = cell(`scene-${place}`).getAttribute('data-map-target')
      expect(target, `scene ${place}`).toBe(`${PERFORM_SCENE_ACTION}${place}`)
      expect(performActionPlace(target!, PERFORM_SCENE_ACTION)).toBe(place)
    }
    // The cell that captures a scene is no place in the set.
    expect(cell('capture').hasAttribute('data-map-target')).toBe(false)
    expect(cell('reset').getAttribute('data-map-target')).toBe(PERFORM_RESET_ACTION)
    for (const dial of PERFORM_DIALS) {
      expect(mapTargetFor(cell(`dial-${dial.id}`), null), dial.id).toEqual({
        target: { kind: 'macro', macro: performDialMacro(dial.id) },
        label: dial.name,
      })
    }
  })
})

describe('the perform bar on a narrow screen', () => {
  it('draws a cue as its icon, and has one slider for the three dials', () => {
    strip({ set: { scenes: [DAWN, NIGHT] }, compact: true })
    expect(screen.getByTestId('perform-strip').hasAttribute('data-compact')).toBe(true)
    // A cue has no room for its name: the icon says its kind, and the cell still says which sound.
    for (const [slot, kind] of HAND_KINDS.entries()) {
      const cue = cell(`cue-${kind}`)
      expect(cue.textContent, kind).not.toContain(NAMES[slot])
      expect(cue.querySelector('svg'), kind).toBeTruthy()
      expect(cue.getAttribute('aria-label')).toBe(`Play ${NAMES[slot]}`)
    }
    expect(screen.getAllByRole('slider').map((slider) => slider.getAttribute('aria-label'))).toEqual(['Energy'])
    expect(cell('dial-turn').textContent).toBe('Energy')
    expect(cell('dial-turn').getAttribute('aria-label')).toBe('Energy: press for the next dial')
    expect(info('dial-turn').text).toContain('A press here goes to the next of the three.')
    // The scenes, Play, Reset and Leave are as on a wide screen.
    for (const id of ['play', 'scene-1', 'scene-2', 'capture', 'reset', 'leave']) expect(cell(id), id).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('goes round the three dials on a press of the name, and the slider moves the one that is shown', () => {
    const { rig } = strip({ compact: true })
    fireEvent.pointerDown(bar('energy'), along(0.25))
    expect(rig.snapshot.dials).toEqual({ energy: 0.25, space: 0.5, tone: 0.5 })
    press('dial-turn')
    expect(screen.getAllByRole('slider').map((slider) => slider.getAttribute('aria-label'))).toEqual(['Space'])
    expect(cell('dial-turn').textContent).toBe('Space')
    expect(gone('dial-energy')).toBe(true)
    expect(stands('space')).toBe('50')
    fireEvent.pointerDown(bar('space'), along(0.75))
    expect(rig.snapshot.dials).toEqual({ energy: 0.25, space: 0.75, tone: 0.5 })
    press('dial-turn')
    expect(cell('dial-turn').getAttribute('aria-label')).toBe('Tone: press for the next dial')
    fireEvent.keyDown(cell('dial-tone'), { key: 'ArrowLeft', shiftKey: true })
    expect(rig.snapshot.dials.tone).toBeCloseTo(0.4)
    expect(undescribedControls(document.body)).toEqual([])
    // Round to the first again, which stands where it was left.
    press('dial-turn')
    expect(cell('dial-turn').textContent).toBe('Energy')
    expect(stands('energy')).toBe('25')
    fireEvent.doubleClick(cell('dial-energy'))
    expect(rig.snapshot.dials.energy).toBe(1)
  })

  it('has an empty cue cell that still says what is missing', () => {
    strip({ hand: [HAND[0], null, null, null, null], compact: true })
    expect(disabled('cue-pad')).toBe(true)
    expect(cell('cue-pad').getAttribute('aria-label')).toBe('No pad')
    expect(disabled('cue-drone')).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('the tab between the three bars of focus mode', () => {
  function tab(bar: FocusBar) {
    const onChange = vi.fn<(bar: FocusBar) => void>()
    const view = render(<FocusBarTab bar={bar} onChange={onChange} />)
    return { ...view, onChange }
  }

  it('is a choice of three, Draw, Perform and Play, and marks the bar that shows', () => {
    const { onChange, rerender } = tab('hand')
    const radios = within(screen.getByRole('radiogroup', { name: 'Focus mode\'s bar' })).getAllByRole('radio')
    expect(radios).toEqual(['hand', 'perform', 'play'].map((id) => screen.getByTestId(`focus-bar-${id}`)))
    expect(radios.map((radio) => radio.textContent)).toEqual(['Draw', 'Perform', 'Play'])
    expect(radios.map((radio) => radio.getAttribute('aria-checked'))).toEqual(['true', 'false', 'false'])
    expect(radios[0].className).toContain('al-cell--on')
    expect(undescribedControls(document.body)).toEqual([])
    rerender(<FocusBarTab bar="perform" onChange={onChange} />)
    expect(radios.map((radio) => radio.getAttribute('aria-checked'))).toEqual(['false', 'true', 'false'])
    expect(radios[1].className).toContain('al-cell--on')
    expect(radios[0].className).not.toContain('al-cell--on')
  })

  it('asks for the bar that is pressed', () => {
    const { onChange } = tab('hand')
    fireEvent.click(screen.getByTestId('focus-bar-perform'))
    expect(onChange).toHaveBeenCalledExactlyOnceWith('perform')
    fireEvent.click(screen.getByTestId('focus-bar-hand'))
    expect(onChange).toHaveBeenLastCalledWith('hand')
    fireEvent.click(screen.getByTestId('focus-bar-play'))
    expect(onChange).toHaveBeenLastCalledWith('play')
  })

  it('says what each bar is for, and the key that goes between them', () => {
    tab('perform')
    const draw = findInfo(screen.getByTestId('focus-bar-hand'))!.entry
    const perform = findInfo(screen.getByTestId('focus-bar-perform'))!.entry
    expect(draw.title).toBe('Draw')
    expect(draw.text).toContain('five sounds to draw with on the field')
    expect(perform.title).toBe('Perform')
    expect(perform.text).toContain('A press on a stroke brings its sound in or takes it out, and nothing is drawn.')
    for (const entry of [draw, perform]) expect(entry.text).toContain(`Key: ${shortcutLabel('view.perform')}.`)
  })

  it('is kept between visits under a name of its own', () => {
    expect(FOCUS_PERFORM_STORAGE_KEY).toBe('ambient-live.focus-perform')
  })
})
