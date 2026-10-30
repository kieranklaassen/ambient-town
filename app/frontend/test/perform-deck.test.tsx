// @vitest-environment jsdom
//
// The perform deck: the bottom bar while a piece is performed. A head that
// says how moves land and where the performance stands, and under it the
// scenes, the sounds that are in, the three dials and the cues. With Edit on,
// the blocks beside the scenes are the scene that is picked.
//
// The deck here stands on a real rig that follows a real arrangement, wired
// as the page wires them (`use-perform.ts`), so what a press leaves in the
// set and on the undo history is what the page would have. With no engine a
// move stands at once; where a test needs the grid, the rig is handed an
// engine on a clock the test moves.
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
  type PerformCue,
  type PerformFollow,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { MockAudioBuffer, asAudioContext, createMockContext } from '@kieranklaassen/live-mix/testing'

import { soundFamily, type SoundFamily } from '@/audio/families'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { Arrangement } from '@/pages/live/arrangement'
import { shortcutLabel } from '@/pages/live/keymap'
import {
  PERFORM_CUE_ACTION,
  PERFORM_PLACES,
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  mapTargetFor,
  performActionPlace,
  performDialMacro,
} from '@/pages/live/map-targets'
import { KEYS_TRACK, PERFORM_DIALS, PerformRig, followPiece, soundTrack, storableSet } from '@/pages/live/perform'
import PerformDeck from '@/pages/live/perform-deck'
import { resetFocusedControl } from '@/pages/live/use-live-shortcuts'
import { KEYS_SOUND, nextSceneName, sceneIdFor, type DeckSound } from '@/pages/live/perform-view'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

/** What a test started that outlives its render: a rig following its piece. */
const stops: (() => void)[] = []

afterEach(() => {
  cleanup()
  for (const stop of stops.splice(0)) stop()
  vi.useRealTimers()
})

// Three painted sounds, in the order they were first used, and the keys. The
// Energy dial climbs through the painted ones: the drone never leaves, the
// pad comes in first and the wind last.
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
/** The cells of the sounds, in the order the deck lists them. */
const CELLS = ['11', '12', '13', 'keys']

/** The sample in hand: what Add makes a cue of. */
const BRUSH = { id: 21, name: 'Bowl' }

function scene(id: string, name: string, over: Partial<PerformScene> = {}): PerformScene {
  return { id, name, rides: {}, dials: {}, ...over }
}

const DAWN = scene('dawn', 'Dawn', { rides: { [DRONE]: 1, [PAD]: 1, [WIND]: 1 } })
const NOON = scene('noon', 'Noon', { morphBars: 4 })
const NIGHT = scene('night', 'Night', { rides: { [DRONE]: 1, [PAD]: 0 }, dials: { tone: 0.2 } })
/** On to Dawn seven times in ten, to any other scene the rest, after four bars. */
const RULE: PerformFollow = { a: { scene: 'dawn' }, b: 'other', chance: 0.7, after: { unit: 'bars', value: 4 } }

type Props = ComponentProps<typeof PerformDeck>

/** The deck over a piece that has a stroke of each sound and the set it is handed. */
function deck({ set = {}, ...over }: Partial<Props> & { set?: Partial<PerformSet> } = {}) {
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
  const write = (next: PerformSet, label: string) => arrangement.setPerform(next, label)
  const props = {
    rig,
    sounds: SOUNDS,
    onSetChange: vi.fn<Props['onSetChange']>(write),
    // As the page keeps a scene: named by its place, written into the set, and the music is in it from then.
    onCapture: vi.fn<Props['onCapture']>(() => {
      const { set: now } = rig.snapshot
      const name = nextSceneName(now)
      const kept = rig.capture({ id: sceneIdFor(now, name), name })
      write(storableSet(withScene(now, kept)), 'Capture scene')
      rig.go(kept.id, { quantize: 'none', morphBars: 0 })
      return kept
    }),
    onGo: vi.fn<Props['onGo']>((id) => void rig.go(id)),
    onCue: vi.fn<Props['onCue']>(),
    cueLook: (cue: PerformCue) => ({ name: cue.name, kind: null, known: true }),
    brush: BRUSH,
    playing: false,
    onLeave: vi.fn<Props['onLeave']>(),
    ...over,
  } satisfies Props
  const view = render(<PerformDeck {...props} />)
  return {
    ...view,
    props,
    rig,
    arrangement,
    /** The set as the piece keeps it. */
    kept: () => arrangement.snapshot.perform,
    /** The scenes the piece keeps, by id, in their order. */
    order: () => arrangement.snapshot.perform.scenes.map((item) => item.id),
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

const cell = (id: string) => screen.getByTestId(`perform-${id}`)
const gone = (id: string) => screen.queryByTestId(`perform-${id}`) === null
const info = (id: string) => findInfo(cell(id))!.entry
const line = () => cell('line').textContent
const checked = (id: string) => cell(id).getAttribute('aria-checked') === 'true'
const pressed = (id: string) => cell(id).getAttribute('aria-pressed') === 'true'
const disabled = (id: string) => (cell(id) as HTMLButtonElement).disabled
const field = (id: string) => cell(id) as HTMLInputElement
const knob = (id: string) => within(cell(`dial-${id}`)).getByRole('slider')
const press = (id: string) => fireEvent.click(cell(id))
const type = (id: string, value: string) => fireEvent.change(cell(id), { target: { value } })
/** The headings of the blocks, without the few words beside some of them. */
const blocks = () =>
  [...cell('deck').querySelectorAll('h3')].map((heading) =>
    [...heading.childNodes].map((node) => (node.nodeType === Node.TEXT_NODE ? node.textContent : '')).join(''),
  )
/** A scene's dots, one for each sound: what the scene does with it. */
const dots = (id: string) =>
  [...cell(id).querySelectorAll<HTMLElement>('.al-pad__dots > i')].map((dot) => dot.dataset.stand)

/** jsdom lays nothing out: the pad of the two dials is given its box, a square of 116 px at 100, 50. */
function padBox(): HTMLElement {
  const pad = cell('pad')
  const box = { left: 100, top: 50, width: 116, height: 116 }
  pad.getBoundingClientRect = () =>
    ({ ...box, right: box.left + box.width, bottom: box.top + box.height, x: box.left, y: box.top }) as DOMRect
  return pad
}

/** A place on that pad by where its two dials would stand: the puck stays 8 px in from each edge. */
const onPad = (energy: number, tone: number) => ({
  pointerId: 1,
  button: 0,
  clientX: 100 + 8 + energy * 100,
  clientY: 50 + 8 + (1 - tone) * 100,
})

describe('the perform deck', () => {
  it('has a head that says how moves land and where the performance stands, over four blocks', () => {
    const { props } = deck()
    expect(cell('deck').getAttribute('aria-label')).toBe('Perform')
    expect(cell('title').textContent).toBe('Perform')
    // A move waits for the bar and a scene takes two bars to come in, until the piece says otherwise.
    const go = within(screen.getByRole('radiogroup', { name: 'Go on' })).getAllByRole('radio')
    expect(go.map((radio) => radio.textContent)).toEqual(['Now', 'Beat', 'Bar', '4 bars'])
    expect(go.filter((radio) => radio.getAttribute('aria-checked') === 'true')).toEqual([cell('go-bar')])
    const morph = within(screen.getByRole('radiogroup', { name: 'Morph over' })).getAllByRole('radio')
    expect(morph.map((radio) => radio.textContent)).toEqual(['Cut', '1', '2', '4', '8'])
    expect(morph.map((radio) => radio.getAttribute('aria-label'))).toEqual([
      'No morph',
      '1 bar',
      '2 bars',
      '4 bars',
      '8 bars',
    ])
    expect(morph.filter((radio) => radio.getAttribute('aria-checked') === 'true')).toEqual([cell('morph-2')])
    expect(pressed('follow')).toBe(false)
    // How moves land is one group in the head, which a narrow bar gives a row of its own.
    expect(cell('head').contains(cell('options'))).toBe(true)
    for (const id of ['go-now', 'go-4-bars', 'morph-0', 'morph-8', 'follow']) {
      expect(cell('options').contains(cell(id)), id).toBe(true)
    }
    expect(cell('options').contains(cell('capture'))).toBe(false)
    // Nothing is being performed, and the line is read out when that changes.
    expect(line()).toBe('As composed')
    expect(cell('line').getAttribute('aria-live')).toBe('polite')
    expect(blocks()).toEqual(['Scenes', 'Sounds in', 'Dials', 'Cues'])
    expect(screen.getByRole('slider', { name: 'Energy and Tone' })).toBe(cell('pad'))
    expect(PERFORM_DIALS.map((dial) => knob(dial.id).getAttribute('aria-label'))).toEqual(['Energy', 'Space', 'Tone'])
    press('leave')
    expect(props.onLeave).toHaveBeenCalledTimes(1)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('gives the glyph of a factory bass, drum loop or glitch loop its family\'s colour, on its sound, its cue and its row of a scene', () => {
    const family = (wanted: SoundFamily) => FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === wanted)!
    const [bass, drums] = [family('bass'), family('drums')]
    const loop = { sampleId: drums.id, name: drums.name, colour: 3, kind: 'beat', track: soundTrack(drums.id) } as const
    const line: PerformCue = { id: 'line', name: 'Line', sample: String(bass.id) }
    const bowl: PerformCue = { id: 'bowl', name: 'Bowl', sample: '21' }
    deck({
      sounds: [...SOUNDS, loop],
      set: { scenes: [DAWN], cues: [line, bowl] },
      cueLook: (cue) => ({ name: cue.name, kind: 'melodic', known: true }),
    })
    const glyph = (id: string) => cell(id).querySelector('.lm-sound-icon')!.getAttribute('class')
    expect(glyph(`sound-${drums.id}`)).toContain('al-family--drums')
    expect(glyph('cue-1')).toContain('al-family--bass')
    // A sound that is no factory sound of a family, and a cue of one, have their kind's colour alone.
    expect(glyph('sound-11')).not.toContain('al-family--')
    expect(glyph('cue-2')).not.toContain('al-family--')
    // The scene's own list of sounds, with the scenes open to be changed.
    press('edit')
    expect(glyph(`scene-sound-${drums.id}`)).toContain('al-family--drums')
    expect(glyph('scene-sound-11')).not.toContain('al-family--')
  })

  it('says in its head that Freeze holds a moment, and only says it', () => {
    const { props, rerender } = deck()
    expect(screen.queryByTestId('perform-holding')).toBeNull()
    rerender(<PerformDeck {...props} holding />)
    const held = cell('holding')
    expect(held.textContent).toBe('Holding')
    // After where the performance stands, in the line that is read out when it changes; nothing to press.
    expect(cell('line').contains(held)).toBe(true)
    expect(held.closest('button')).toBeNull()
    expect(info('holding').title).toBe('Holding')
    // Folded to its one row, the bar says it too.
    rerender(<PerformDeck {...props} holding open={false} />)
    expect(cell('open').textContent).toBe('Perform · As composed · Holding')
    rerender(<PerformDeck {...props} open={false} />)
    expect(cell('open').textContent).toBe('Perform · As composed')
  })

  it('has no scenes yet and no cues: only the cells that make one, and nothing to edit or reset', () => {
    deck()
    const scenes = screen.getByRole('radiogroup', { name: 'Scenes' })
    expect(within(scenes).queryAllByRole('radio')).toEqual([])
    expect(within(scenes).getAllByRole('button')).toEqual([cell('scene-add')])
    expect(cell('scene-add').getAttribute('aria-label')).toBe('Capture a scene')
    expect(gone('scene-1')).toBe(true)
    expect(gone('cue-1')).toBe(true)
    expect(cell('cue-add').getAttribute('aria-label')).toBe('Add a cue')
    expect(disabled('edit')).toBe(true)
    expect(disabled('reset')).toBe(true)
    expect(info('reset').text).toBe('Nothing is being performed: the piece sounds as it was composed.')
    // Every sound of the piece is in, the keys last.
    expect(CELLS.map((id) => cell(`sound-${id}`).textContent)).toEqual([
      'Low droneIn',
      'Glass padIn',
      'Hill windIn',
      'KeysIn',
    ])
    expect(CELLS.every((id) => pressed(`sound-${id}`))).toBe(true)
  })

  it('says of every cell what it does, with the key there is', () => {
    deck({ set: { scenes: [DAWN, NIGHT] } })
    expect(info('deck').text).toContain('rides on top of the piece and is not written to it')
    expect(info('leave').title).toBe('Back to the Mix')
    expect(info('leave').text).toContain('a sound that is out stays out')
    expect(info('title').text).toContain(`Key: ${shortcutLabel('view.perform')}.`)
    expect(info('go-beat')).toEqual({
      title: 'Go on: Beat',
      text:
        'A scene that is pressed, and a sound brought in or out, starts on the next beat. ' +
        'The piece keeps this, so a game that plays it goes the same way.',
    })
    expect(info('morph-0').title).toBe('Morph: cut')
    expect(info('morph-0').text).toContain('comes in at once')
    expect(info('morph-1').title).toBe('Morph over 1 bar')
    expect(info('morph-4').text).toContain('comes in over 4 bars')
    expect(info('follow').text).toContain('Off, a scene stays until another is pressed.')
    expect(info('line').title).toBe('Where the performance stands')
    expect(info('capture').text).toContain('One undo step.')
    expect(info('edit').text).toContain('Opens the scene that is picked')
    // A scene says how it would come in, and a sound which way a press takes it.
    expect(info('scene-2').title).toBe('Scene 2: Night')
    expect(info('scene-2').text).toContain('Goes to this scene on the next bar, over 2 bars.')
    expect(info('sound-12').title).toBe('Glass pad')
    expect(info('sound-12').text).toContain('It is in. A press takes it out on the next bar.')
    expect(info('sound-12').text).toContain('the piece is not changed')
    expect(info('sound-keys').text).toContain('The keys: the chords and what is played on the instrument.')
    expect(info('pad').text).toContain('Across is Energy')
    expect(info('dial-space').title).toBe('Space')
    expect(info('dial-space').text).toContain('How much of the master reverb the mix is given.')
    expect(info('dial-tone').text).toContain('A scene can set it. A double click, or Delete with the keys on it, puts it back at rest.')
    expect(info('cue-add').text).toContain('Makes Bowl, the sample in hand, a cue')
  })
})

describe('how moves land', () => {
  it('sets the grid a scene and a sound wait for, and the piece keeps it', () => {
    const { props, kept, steps } = deck()
    const before = steps()
    press('go-beat')
    expect(kept().quantize).toBe('beat')
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ quantize: 'beat' }), 'Go on')
    expect(checked('go-beat')).toBe(true)
    expect(checked('go-bar')).toBe(false)
    // The blocks say it too, and each sound.
    expect(screen.getByText('Scenes').textContent).toBe('Sceneson the next beat')
    expect(screen.getByText('Sounds in').textContent).toBe('Sounds inon the next beat')
    expect(info('sound-11').text).toContain('A press takes it out on the next beat.')
    press('go-4-bars')
    expect(kept().quantize).toBe(4)
    expect(checked('go-4-bars')).toBe(true)
    expect(screen.getByText('Scenes').textContent).toBe('Sceneson the next fourth bar')
    press('go-now')
    expect(kept().quantize).toBe('none')
    expect(screen.getByText('Scenes').textContent).toBe('Scenesat once')
    // Each is one undo step, and the three dials every piece has are not among what it keeps.
    expect(steps()).toBe(before + 3)
    expect(vi.mocked(props.onSetChange).mock.calls.every(([next]) => next.dials.length === 0)).toBe(true)
    // The cues have a grid of their own, which stays.
    expect(screen.getByText('Cues').textContent).toBe('Cueson the next beat')
    expect(kept().cueQuantize).toBe('beat')
  })

  it('sets how many bars a scene takes to come in', () => {
    const { props, kept } = deck({ set: { scenes: [DAWN, NOON] } })
    press('morph-0')
    expect(kept().morphBars).toBe(0)
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ morphBars: 0 }), 'Morph over')
    expect(checked('morph-0')).toBe(true)
    expect(checked('morph-2')).toBe(false)
    expect(info('scene-1').text).toContain('Goes to this scene on the next bar, at once.')
    // A scene with a morph of its own keeps it.
    expect(info('scene-2').text).toContain('Goes to this scene on the next bar, over 4 bars.')
    press('morph-8')
    expect(kept().morphBars).toBe(8)
    expect(info('scene-1').text).toContain('over 8 bars')
  })

  it('has the set play itself by its rules, or wait for a press', () => {
    const { props, rig, kept } = deck()
    press('follow')
    expect(kept().follow).toBe(true)
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ follow: true }), 'Follow rules')
    expect(rig.snapshot.following).toBe(true)
    expect(pressed('follow')).toBe(true)
    expect(info('follow').text).toContain('The set plays itself')
    press('follow')
    expect(kept().follow).toBe(false)
    expect(rig.snapshot.following).toBe(false)
    expect(pressed('follow')).toBe(false)
  })
})

describe('scenes', () => {
  it('draws each with its number, its name, a dot for each sound and what follows it', () => {
    deck({ set: { scenes: [DAWN, { ...NIGHT, follow: RULE }] } })
    const pads = within(screen.getByRole('radiogroup', { name: 'Scenes' })).getAllByRole('radio')
    expect(pads).toEqual([cell('scene-1'), cell('scene-2')])
    expect(cell('scene-1').textContent).toBe('1Dawn')
    expect(cell('scene-2').textContent).toBe('2NightDawn 70%, any other 30%, after 4 bars')
    // The drone, the pad, the wind, the keys.
    expect(dots('scene-1')).toEqual(['in', 'in', 'in', 'leaves'])
    expect(dots('scene-2')).toEqual(['in', 'out', 'leaves', 'leaves'])
    expect(info('scene-2').text).toContain('Then: Dawn 70%, any other 30%, after 4 bars.')
    expect(info('scene-1').text).not.toContain('Then:')
    // Neither is in play.
    expect(pads.map((pad) => pad.getAttribute('aria-checked'))).toEqual(['false', 'false'])
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('goes to the scene that is pressed: its sounds and its dials, and nothing is written to the piece', () => {
    const { props, rig, steps } = deck({ set: { scenes: [DAWN, NIGHT] } })
    const before = steps()
    press('scene-2')
    // The scene and nothing more: the grid and the morph are the set's, which the rig has.
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null, performing: true })
    expect(rig.snapshot.rides).toEqual({ [DRONE]: 1, [PAD]: 0 })
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.2 })
    expect(checked('scene-2')).toBe(true)
    expect(cell('scene-2').hasAttribute('data-here')).toBe(true)
    expect(checked('scene-1')).toBe(false)
    expect(line()).toBe('Night')
    expect(info('scene-2').text).toContain('The music is in this scene. A press sets it again')
    // The pad is out, and its cell says so; the knob stands where the scene put it.
    expect(cell('sound-12').textContent).toBe('Glass padOut')
    expect(pressed('sound-12')).toBe(false)
    expect(knob('tone').getAttribute('aria-valuenow')).toBe('20')
    expect(disabled('reset')).toBe(false)
    expect(props.onSetChange).not.toHaveBeenCalled()
    expect(steps()).toBe(before)
    // Pressed again it is set again, which undoes what a hand moved since.
    press('sound-12')
    expect(rig.rideOf(PAD)).toBe(1)
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledTimes(2)
    expect(rig.rideOf(PAD)).toBe(0)
    // On to the other: the pad comes back, and the dial that scene does not name stays.
    press('scene-1')
    expect(props.onGo).toHaveBeenLastCalledWith('dawn')
    expect(rig.snapshot.scene).toBe('dawn')
    expect(rig.snapshot.rides).toEqual({ [DRONE]: 1, [PAD]: 1, [WIND]: 1 })
    expect(rig.snapshot.dials.tone).toBe(0.2)
    expect(checked('scene-1')).toBe(true)
    expect(checked('scene-2')).toBe(false)
    expect(line()).toBe('Dawn')
  })

  it('marks the scene that waits for its line, counts the beats down, and a second press calls it off', () => {
    const { props, rig } = deck({ set: { scenes: [DAWN, NIGHT] }, playing: true })
    const sound = soundOn(rig)
    sound.play()
    // 1.3 s to the bar: the third beat from here.
    sound.advance(0.7)
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
    expect(rig.snapshot).toMatchObject({ scene: null, queued: 'night' })
    expect(cell('scene-2').hasAttribute('data-next')).toBe(true)
    expect(cell('scene-1').hasAttribute('data-next')).toBe(false)
    // It is next, not yet where the music is.
    expect(checked('scene-2')).toBe(false)
    expect(line()).toBe('As composed · Night in 3 beats')
    expect(info('scene-2').text).toContain('Waiting for its line. A press calls it off.')
    expect(disabled('reset')).toBe(false)
    sound.advance(0.3)
    expect(line()).toBe('As composed · Night in 2 beats')
    sound.advance(0.5)
    expect(line()).toBe('As composed · Night in 1 beat')
    press('scene-2')
    // No second go: the wait is over.
    expect(props.onGo).toHaveBeenCalledTimes(1)
    expect(rig.snapshot.queued).toBeNull()
    expect(cell('scene-2').hasAttribute('data-next')).toBe(false)
    expect(line()).toBe('As composed')
    // Asked for again, it comes in on the bar.
    press('scene-2')
    expect(props.onGo).toHaveBeenCalledTimes(2)
    sound.advance(0.7)
    expect(rig.snapshot).toMatchObject({ scene: 'night', queued: null })
    expect(checked('scene-2')).toBe(true)
    expect(cell('scene-2').hasAttribute('data-next')).toBe(false)
    expect(line()).toBe('Night')
    // Another one waits while the music is still in this one.
    press('scene-1')
    expect(checked('scene-2')).toBe(true)
    expect(checked('scene-1')).toBe(false)
    expect(cell('scene-1').hasAttribute('data-next')).toBe(true)
    expect(line()).toBe('Night · Dawn in 4 beats')
  })

  it('says of the scene in play that waits to be set again that a press calls that off', () => {
    const { props, rig } = deck({ set: { scenes: [DAWN, NIGHT] }, playing: true })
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

  it('names the line a scene waits for while the page does not say the piece plays', () => {
    const { rig } = deck({ set: { scenes: [DAWN, NIGHT] } })
    const sound = soundOn(rig)
    sound.play()
    sound.advance(0.7)
    press('scene-1')
    expect(line()).toBe('As composed · Dawn on the next bar')
  })

  it('keeps what is sounding as a new scene at the end of the row, and the music is in it', () => {
    const { props, rig, kept, steps } = deck()
    const before = steps()
    press('sound-12')
    fireEvent.keyDown(knob('space'), { key: 'ArrowUp' })
    press('capture')
    expect(props.onCapture).toHaveBeenCalledTimes(1)
    expect(kept().scenes).toEqual([
      {
        id: 'scene-1',
        name: 'Scene 1',
        rides: { [DRONE]: 1, [PAD]: 0, [WIND]: 1 },
        dials: { energy: 1, space: 0.51, tone: 0.5 },
      },
    ])
    expect(steps()).toBe(before + 1)
    expect(cell('scene-1').textContent).toBe('1Scene 1')
    expect(dots('scene-1')).toEqual(['in', 'out', 'in', 'leaves'])
    expect(checked('scene-1')).toBe(true)
    expect(rig.snapshot.scene).toBe('scene-1')
    expect(line()).toBe('Scene 1')
    // There is something to edit now.
    expect(disabled('edit')).toBe(false)
    // The cell at the end of the row does the same.
    press('sound-12')
    press('scene-add')
    expect(props.onCapture).toHaveBeenCalledTimes(2)
    expect(kept().scenes.map((item) => item.name)).toEqual(['Scene 1', 'Scene 2'])
    expect(kept().scenes[1].rides[PAD]).toBe(1)
    expect(checked('scene-2')).toBe(true)
    expect(checked('scene-1')).toBe(false)
    expect(steps()).toBe(before + 2)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('opens a scene captured while Edit is on, ready to be named', () => {
    const { order } = deck({ set: { scenes: [DAWN] } })
    press('edit')
    expect(field('scene-name').value).toBe('Dawn')
    press('capture')
    expect(order()).toEqual(['dawn', 'scene-2'])
    expect(field('scene-name').value).toBe('Scene 2')
    expect(checked('scene-2')).toBe(true)
    expect(cell('scene-2').hasAttribute('data-sel')).toBe(true)
    expect(checked('scene-1')).toBe(false)
  })

  it('draws as many scenes as the set has', () => {
    const scenes = Array.from({ length: PERFORM_PLACES + 2 }, (_, index) => scene(`s${index + 1}`, `Part ${index + 1}`))
    const { rig } = deck({ set: { scenes } })
    const pads = within(screen.getByRole('radiogroup', { name: 'Scenes' })).getAllByRole('radio')
    expect(pads).toHaveLength(18)
    expect(pads[17].textContent).toBe('18Part 18')
    // One past the places a key can be given is pressed like any other.
    press('scene-17')
    expect(rig.snapshot.scene).toBe('s17')
    expect(checked('scene-17')).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('the sounds that are in', () => {
  it('takes a sound out and brings it in again, and the piece is not changed', () => {
    const { props, rig, steps } = deck()
    const before = steps()
    press('sound-12')
    expect(rig.snapshot.rides).toEqual({ [PAD]: 0 })
    expect(pressed('sound-12')).toBe(false)
    expect(cell('sound-12').textContent).toBe('Glass padOut')
    expect(cell('sound-12').dataset.stand).toBe('out')
    expect(cell('sound-12').querySelector('.al-pad__dot')?.hasAttribute('data-in')).toBe(false)
    expect(info('sound-12').text).toContain('It is out: its strokes are drawn faint and nothing of it is heard.')
    // The others stay as they were.
    expect(pressed('sound-11')).toBe(true)
    // Moved by hand, with no scene in play.
    expect(line()).toBe('By hand')
    expect(disabled('reset')).toBe(false)
    press('sound-12')
    expect(rig.rideOf(PAD)).toBe(1)
    expect(pressed('sound-12')).toBe(true)
    expect(cell('sound-12').textContent).toBe('Glass padIn')
    expect(cell('sound-12').querySelector('.al-pad__dot')?.hasAttribute('data-in')).toBe(true)
    // The keys are a sound like the others.
    press('sound-keys')
    expect(rig.rideOf(KEYS_TRACK)).toBe(0)
    expect(cell('sound-keys').textContent).toBe('KeysOut')
    expect(props.onSetChange).not.toHaveBeenCalled()
    expect(steps()).toBe(before)
  })

  it('says a sound is waiting while its line has not come, and a second press calls that off', () => {
    const { rig } = deck({ playing: true })
    const sound = soundOn(rig)
    sound.play()
    sound.advance(0.7)
    press('sound-12')
    expect(cell('sound-12').textContent).toBe('Glass padGoing out')
    expect(cell('sound-12').dataset.stand).toBe('going')
    expect(info('sound-12').text).toContain('It is waiting to go out. A press calls that off.')
    press('sound-12')
    expect(cell('sound-12').textContent).toBe('Glass padIn')
    press('sound-12')
    sound.advance(1.5)
    expect(rig.rideOf(PAD)).toBe(0)
    expect(cell('sound-12').textContent).toBe('Glass padOut')
    // And the way back in.
    press('sound-12')
    expect(cell('sound-12').textContent).toBe('Glass padComing in')
    expect(cell('sound-12').dataset.stand).toBe('coming')
    expect(pressed('sound-12')).toBe(true)
    expect(info('sound-12').text).toContain('It is waiting to come in. A press calls that off.')
    sound.advance(2)
    expect(cell('sound-12').textContent).toBe('Glass padIn')
  })

  it('shows a sound the Energy dial holds down as in, and says the dial has it', () => {
    const { rig } = deck()
    const pad = padBox()
    // Energy in the middle: the pad is up, the wind has not begun to come.
    fireEvent.pointerDown(pad, onPad(0.5, 0.5))
    expect(rig.snapshot.dials.energy).toBe(0.5)
    expect(CELLS.map((id) => cell(`sound-${id}`).textContent)).toEqual([
      'Low droneIn',
      'Glass padIn',
      'Hill windEnergy',
      'KeysIn',
    ])
    expect(cell('sound-13').dataset.stand).toBe('low')
    // It is in as far as the scene goes: nothing has ridden it out.
    expect(pressed('sound-13')).toBe(true)
    expect(rig.rideOf(WIND)).toBe(1)
    expect(cell('sound-13').querySelector('.al-pad__dot')?.hasAttribute('data-in')).toBe(false)
    expect(info('sound-13').text).toContain('the Energy dial is holding it down. Turn Energy up to hear it.')
    // All the way down, only the first sound painted is left of them, and the keys.
    fireEvent.pointerMove(pad, onPad(0, 0.5))
    expect(CELLS.map((id) => cell(`sound-${id}`).dataset.stand)).toEqual(['in', 'low', 'low', 'in'])
    // A sound taken out by hand is out, whatever the dial does.
    press('sound-13')
    expect(cell('sound-13').textContent).toBe('Hill windOut')
    expect(pressed('sound-13')).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('the dials', () => {
  it('turns each from its knob, and a double click puts it back at rest', () => {
    const { props, rig, steps } = deck()
    const before = steps()
    expect(PERFORM_DIALS.map((dial) => knob(dial.id).getAttribute('aria-valuenow'))).toEqual(['100', '50', '50'])
    fireEvent.keyDown(knob('energy'), { key: 'ArrowDown' })
    fireEvent.keyDown(knob('space'), { key: 'ArrowUp' })
    fireEvent.keyDown(knob('tone'), { key: 'ArrowDown' })
    expect(rig.snapshot.dials).toEqual({ energy: 0.99, space: 0.51, tone: 0.49 })
    expect(PERFORM_DIALS.map((dial) => knob(dial.id).getAttribute('aria-valuenow'))).toEqual(['99', '51', '49'])
    expect(line()).toBe('By hand')
    expect(rig.snapshot.performing).toBe(true)
    for (const dial of PERFORM_DIALS) fireEvent.doubleClick(knob(dial.id))
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(line()).toBe('As composed')
    // A dial is the performance's: the piece keeps none of it.
    expect(props.onSetChange).not.toHaveBeenCalled()
    expect(steps()).toBe(before)
  })

  it('moves Energy and Tone together under one finger on the pad', () => {
    const { rig } = deck()
    const pad = padBox()
    expect(pad.getAttribute('aria-valuetext')).toBe('Energy 100, Tone 50')
    fireEvent.pointerDown(pad, onPad(0.25, 0.75))
    expect(rig.snapshot.dials).toEqual({ energy: 0.25, space: 0.5, tone: 0.75 })
    expect(pad.getAttribute('aria-valuenow')).toBe('25')
    expect(pad.getAttribute('aria-valuetext')).toBe('Energy 25, Tone 75')
    // The knobs beside it follow.
    expect(knob('energy').getAttribute('aria-valuenow')).toBe('25')
    expect(knob('tone').getAttribute('aria-valuenow')).toBe('75')
    fireEvent.pointerMove(pad, onPad(0.75, 0.25))
    expect(rig.snapshot.dials).toMatchObject({ energy: 0.75, tone: 0.25 })
    // Past an edge is the end of the dial.
    fireEvent.pointerMove(pad, { pointerId: 1, clientX: 400, clientY: 0 })
    expect(rig.snapshot.dials).toMatchObject({ energy: 1, tone: 1 })
    // Another pointer over the pad moves nothing, nor does this one once it is let go.
    fireEvent.pointerMove(pad, { ...onPad(0.25, 0.25), pointerId: 2 })
    fireEvent.pointerUp(pad, onPad(1, 1))
    fireEvent.pointerMove(pad, onPad(0.25, 0.25))
    expect(rig.snapshot.dials).toMatchObject({ energy: 1, tone: 1 })
    // The other button is not a press.
    fireEvent.pointerDown(pad, { ...onPad(0.25, 0.25), button: 2 })
    expect(rig.snapshot.dials).toMatchObject({ energy: 1, tone: 1 })
    // A press the system takes away is over too.
    fireEvent.pointerDown(pad, onPad(0.5, 0.25))
    fireEvent.pointerCancel(pad, onPad(0.5, 0.25))
    fireEvent.pointerMove(pad, onPad(0.75, 0.75))
    expect(rig.snapshot.dials).toMatchObject({ energy: 0.5, tone: 0.25 })
    // A double click puts both back at rest.
    fireEvent.doubleClick(pad)
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(pad.getAttribute('aria-valuetext')).toBe('Energy 100, Tone 50')
    // Delete with the keys on it is that double click, handed over by the key map; its Info text says so.
    fireEvent.pointerDown(pad, onPad(0.25, 0.25))
    fireEvent.pointerUp(pad, onPad(0.25, 0.25))
    pad.focus()
    expect(resetFocusedControl()).toBe(true)
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(info('pad').text).toContain('A double click, or Delete with the keys on it, puts both back at rest.')
  })

  it('steps the pad with the arrow keys: across is Energy, up and down is Tone', () => {
    const { rig } = deck()
    const pad = cell('pad')
    fireEvent.keyDown(pad, { key: 'ArrowLeft' })
    fireEvent.keyDown(pad, { key: 'ArrowUp' })
    expect(rig.snapshot.dials.energy).toBeCloseTo(0.98)
    expect(rig.snapshot.dials.tone).toBeCloseTo(0.52)
    fireEvent.keyDown(pad, { key: 'ArrowLeft', shiftKey: true })
    fireEvent.keyDown(pad, { key: 'ArrowDown', shiftKey: true })
    expect(rig.snapshot.dials.energy).toBeCloseTo(0.88)
    expect(rig.snapshot.dials.tone).toBeCloseTo(0.42)
    fireEvent.keyDown(pad, { key: 'ArrowRight', shiftKey: true })
    fireEvent.keyDown(pad, { key: 'ArrowRight', shiftKey: true })
    // No further than the end.
    expect(rig.snapshot.dials.energy).toBe(1)
    // An arrow is the pad's own; any other key goes on to the page.
    expect(fireEvent.keyDown(pad, { key: 'ArrowUp' })).toBe(false)
    expect(fireEvent.keyDown(pad, { key: 'a' })).toBe(true)
  })

  it('takes no press on a pad that has no size yet', () => {
    const { rig } = deck()
    fireEvent.pointerDown(cell('pad'), { pointerId: 1, button: 0, clientX: 40, clientY: 40 })
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(rig.snapshot.performing).toBe(false)
  })
})

describe('Reset', () => {
  it('gives the piece back as it was composed, and keeps the scenes', () => {
    const { rig, order } = deck({ set: { scenes: [DAWN, NIGHT] } })
    expect(disabled('reset')).toBe(true)
    press('scene-2')
    press('sound-13')
    fireEvent.keyDown(knob('energy'), { key: 'ArrowDown' })
    expect(disabled('reset')).toBe(false)
    expect(info('reset').text).toContain('Gives the piece back as it was composed')
    press('reset')
    expect(rig.snapshot).toMatchObject({ scene: null, queued: null, performing: false, rides: {} })
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.5, tone: 0.5 })
    expect(line()).toBe('As composed')
    expect(checked('scene-2')).toBe(false)
    expect(CELLS.every((id) => pressed(`sound-${id}`))).toBe(true)
    expect(knob('tone').getAttribute('aria-valuenow')).toBe('50')
    expect(disabled('reset')).toBe(true)
    expect(order()).toEqual(['dawn', 'night'])
  })

  it('calls off a scene that waits, though nothing is being performed yet', () => {
    const { rig } = deck({ set: { scenes: [DAWN] }, playing: true })
    const sound = soundOn(rig)
    sound.play()
    sound.advance(0.7)
    press('scene-1')
    expect(rig.snapshot).toMatchObject({ performing: false, queued: 'dawn' })
    expect(disabled('reset')).toBe(false)
    press('reset')
    expect(rig.snapshot.queued).toBeNull()
    expect(cell('scene-1').hasAttribute('data-next')).toBe(false)
    expect(disabled('reset')).toBe(true)
  })
})

describe('cues', () => {
  const BOWL: PerformCue = { id: 'bowl', name: 'Bowl', sample: '21' }
  const BELL: PerformCue = { id: 'bell', name: 'Bell', sample: '22', quantize: 'bar' }

  it('makes the sample in hand a cue, one undo step each', () => {
    const { props, kept, steps } = deck()
    const before = steps()
    press('cue-add')
    expect(kept().cues).toEqual([BOWL])
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ cues: [BOWL] }), 'Add cue')
    expect(cell('cue-1').textContent).toBe('Bowl')
    expect(steps()).toBe(before + 1)
    // The same sample again is a cue of its own.
    press('cue-add')
    expect(kept().cues).toEqual([BOWL, { id: 'bowl-2', name: 'Bowl', sample: '21' }])
    expect(cell('cue-2').textContent).toBe('Bowl')
    expect(steps()).toBe(before + 2)
    // With a cue there is something to edit.
    expect(disabled('edit')).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says of the cue + the line the piece has its cues land on', () => {
    deck()
    expect(info('cue-add').text).toBe(
      'Makes Bowl, the sample in hand, a cue: a pad that plays it once on the next beat. One undo step.',
    )
    cleanup()
    // The agent can have the cues land on another line: the block's head says so, and the cue it would make is on it.
    deck({ set: { cueQuantize: 'bar' } })
    expect(screen.getByText('Cues').textContent).toBe('Cueson the next bar')
    expect(info('cue-add').text).toBe(
      'Makes Bowl, the sample in hand, a cue: a pad that plays it once on the next bar. One undo step.',
    )
  })

  it('has no cue to add with no sample in hand, and says to pick one', () => {
    const { props } = deck({ brush: null })
    expect(disabled('cue-add')).toBe(true)
    expect(info('cue-add').text).toBe('Makes the sample in hand a cue. Pick one as the brush first.')
    press('cue-add')
    expect(props.onSetChange).not.toHaveBeenCalled()
  })

  it('plays the cue that is pressed, and says on which line it lands', () => {
    const { props } = deck({ set: { cues: [BOWL, BELL] } })
    press('cue-2')
    expect(props.onCue).toHaveBeenCalledExactlyOnceWith(BELL)
    press('cue-1')
    expect(props.onCue).toHaveBeenLastCalledWith(BOWL)
    expect(info('cue-1').title).toBe('Cue 1: Bowl')
    expect(info('cue-1').text).toContain('Plays Bowl once, on the next beat')
    // A cue with a grid of its own lands on that.
    expect(info('cue-2').text).toContain('Plays Bell once, on the next bar')
  })

  it('shows what the page knows of a cue\'s sound, and takes no press on one it does not list', () => {
    const { props } = deck({
      set: { cues: [BOWL, BELL] },
      cueLook: (cue) =>
        cue.id === 'bowl'
          ? { name: 'Singing bowl', kind: 'oneshot', known: true }
          : { name: cue.name, kind: null, known: false },
    })
    expect(cell('cue-1').querySelector('svg')).toBeTruthy()
    expect(info('cue-1').text).toContain('Plays Singing bowl once')
    expect(disabled('cue-2')).toBe(true)
    expect(cell('cue-2').querySelector('svg')).toBeNull()
    expect(info('cue-2').text).toBe('Its sound is not among the ones the page lists now, so it cannot be played here.')
    press('cue-2')
    expect(props.onCue).not.toHaveBeenCalled()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('lights the pad of a cue for a moment once it is played', async () => {
    const { rig } = deck({ set: { cues: [BOWL, BELL] } })
    const sound = soundOn(rig)
    await sound.engine.samples.load('21', new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    vi.useFakeTimers()
    act(() => void rig.cue('bowl'))
    expect(cell('cue-1').hasAttribute('data-hit')).toBe(true)
    expect(cell('cue-2').hasAttribute('data-hit')).toBe(false)
    act(() => void vi.advanceTimersByTime(359))
    expect(cell('cue-1').hasAttribute('data-hit')).toBe(true)
    act(() => void vi.advanceTimersByTime(1))
    expect(cell('cue-1').hasAttribute('data-hit')).toBe(false)
  })

  it('takes a cue away in Edit, one undo step, and still plays the ones that stay', () => {
    const { props, kept, steps } = deck({ set: { cues: [BOWL, BELL] } })
    expect(gone('cue-remove-1')).toBe(true)
    press('edit')
    expect(pressed('edit')).toBe(true)
    expect(cell('cue-remove-1').getAttribute('aria-label')).toBe('Take the cue Bowl away')
    expect(info('cue-remove-2').text).toContain('Takes Bell out of the cues. The sound itself stays where it was.')
    expect(undescribedControls(document.body)).toEqual([])
    const before = steps()
    press('cue-remove-1')
    expect(kept().cues).toEqual([BELL])
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ cues: [BELL] }), 'Remove cue')
    expect(steps()).toBe(before + 1)
    expect(cell('cue-1').textContent).toBe('Bell')
    expect(gone('cue-2')).toBe(true)
    press('cue-1')
    expect(props.onCue).toHaveBeenCalledExactlyOnceWith(BELL)
    press('edit')
    expect(gone('cue-remove-1')).toBe(true)
  })

  // With a scene in the set, Edit shows the scene in place of the sounds and the dials: the cues stay beside it.
  it('takes a cue away in Edit when the set has scenes too', () => {
    const { kept } = deck({ set: { scenes: [DAWN], cues: [BOWL, BELL] } })
    press('edit')
    press('cue-remove-1')
    expect(kept().cues).toEqual([BELL])
  })
})

describe('a key held down', () => {
  it('presses a cell once for a Return that is held: the repeats are kept from the browser', () => {
    deck({ set: { scenes: [DAWN], cues: [{ id: 'bowl', name: 'Bowl', sample: '21' }] } })
    // The browser presses the button in focus for every repeat of the key: a voice of the cue each, all on one beat.
    for (const id of ['cue-1', 'cue-add', 'capture', 'scene-add', 'scene-1', 'sound-12', 'go-beat', 'leave']) {
      expect(fireEvent.keyDown(cell(id), { key: 'Enter', repeat: true }), id).toBe(false)
    }
    // Let go and pressed again, Return is the cell's own press. Space held is the browser's, which presses once as it comes up.
    expect(fireEvent.keyDown(cell('cue-1'), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(cell('cue-1'), { key: ' ', repeat: true })).toBe(true)
    // The cells of a scene's settings are the deck's as well; the field of its name keeps its keys.
    press('edit')
    for (const id of ['scene-duplicate', 'scene-later', 'scene-never', 'cue-remove-1']) {
      expect(fireEvent.keyDown(cell(id), { key: 'Enter', repeat: true }), id).toBe(false)
    }
    expect(fireEvent.keyDown(field('scene-name'), { key: 'Enter', repeat: true })).toBe(true)
  })

  it('goes on walking the pad of the two dials with an arrow that is held', () => {
    const { rig } = deck()
    fireEvent.keyDown(cell('pad'), { key: 'ArrowLeft' })
    fireEvent.keyDown(cell('pad'), { key: 'ArrowLeft', repeat: true })
    fireEvent.keyDown(cell('pad'), { key: 'ArrowLeft', repeat: true })
    expect(rig.snapshot.dials.energy).toBeCloseTo(0.94)
  })
})

describe('what a key or a controller can be given', () => {
  it('names the first sixteen scenes by their place, and no further', () => {
    const scenes = Array.from({ length: PERFORM_PLACES + 2 }, (_, index) => scene(`s${index + 1}`, `Part ${index + 1}`))
    deck({ set: { scenes } })
    expect(PERFORM_PLACES).toBe(16)
    for (let place = 1; place <= PERFORM_PLACES; place += 1) {
      const target = cell(`scene-${place}`).getAttribute('data-map-target')
      expect(target, `scene ${place}`).toBe(`perform.scene.${place}`)
      expect(performActionPlace(target!, PERFORM_SCENE_ACTION)).toBe(place)
    }
    expect(cell('scene-17').hasAttribute('data-map-target')).toBe(false)
    expect(cell('scene-18').hasAttribute('data-map-target')).toBe(false)
    // What the surface makes of a pad: an action, called by what the pad says.
    expect(mapTargetFor(cell('scene-3'), null)).toEqual({
      target: { kind: 'action', id: 'perform.scene.3' },
      label: '3 Part 3',
    })
    // The cell that captures a scene is no place in the set.
    expect(cell('scene-add').hasAttribute('data-map-target')).toBe(false)
  })

  it('names the first sixteen cues the same way', () => {
    const cues = Array.from({ length: PERFORM_PLACES + 1 }, (_, index) => ({
      id: `c${index + 1}`,
      name: `Hit ${index + 1}`,
      sample: String(30 + index),
    }))
    deck({ set: { cues } })
    for (let place = 1; place <= PERFORM_PLACES; place += 1) {
      const target = cell(`cue-${place}`).getAttribute('data-map-target')
      expect(target, `cue ${place}`).toBe(`perform.cue.${place}`)
      expect(performActionPlace(target!, PERFORM_CUE_ACTION)).toBe(place)
    }
    expect(cell('cue-17').textContent).toBe('Hit 17')
    expect(cell('cue-17').hasAttribute('data-map-target')).toBe(false)
    expect(mapTargetFor(cell('cue-2'), null)).toEqual({
      target: { kind: 'action', id: 'perform.cue.2' },
      label: 'Hit 2',
    })
    expect(cell('cue-add').hasAttribute('data-map-target')).toBe(false)
  })

  it('names Reset, and each of the three dials as a macro a knob can turn', () => {
    deck()
    expect(cell('reset').getAttribute('data-map-target')).toBe(PERFORM_RESET_ACTION)
    expect(mapTargetFor(cell('reset'), null)).toEqual({
      target: { kind: 'action', id: 'perform.reset' },
      label: 'Reset',
    })
    for (const dial of PERFORM_DIALS) {
      // The cell around the knob carries it, so the whole knob is the spot.
      const around = cell(`dial-${dial.id}`).parentElement!
      expect(around.getAttribute('data-map-macro'), dial.id).toBe(performDialMacro(dial.id))
      expect(mapTargetFor(around, null)).toEqual({
        target: { kind: 'macro', macro: `perform.${dial.id}` },
        label: `${dial.name} dial`,
      })
    }
  })
})

describe('Edit', () => {
  it('shows the scene that is picked in place of the sounds and the dials, with the cues beside it', () => {
    const { props, rig } = deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    expect(pressed('edit')).toBe(false)
    expect(gone('scene-editor')).toBe(true)
    press('edit')
    expect(pressed('edit')).toBe(true)
    expect(info('edit').text).toContain('A press on a scene picks it and does not go to it.')
    expect(blocks()).toEqual(['Scenes', 'Scene 1', 'Sounds it sets', 'Dials it sets', 'Then', 'Cues'])
    expect(screen.getByText('Scenes').textContent).toBe('Scenespress to pick')
    for (const id of ['sound-11', 'pad', 'dial-energy']) expect(gone(id), id).toBe(true)
    expect(gone('cue-add')).toBe(false)
    // With nothing in play it is the first scene.
    expect(field('scene-name').value).toBe('Dawn')
    expect(checked('scene-1')).toBe(true)
    expect(cell('scene-1').hasAttribute('data-sel')).toBe(true)
    // A press picks, and goes nowhere.
    press('scene-3')
    expect(props.onGo).not.toHaveBeenCalled()
    expect(rig.snapshot.scene).toBeNull()
    expect(blocks()[1]).toBe('Scene 3')
    expect(field('scene-name').value).toBe('Night')
    expect(checked('scene-3')).toBe(true)
    expect(checked('scene-1')).toBe(false)
    expect(info('scene-3').text).toContain('A press picks this scene for the blocks at the right.')
    expect(undescribedControls(document.body)).toEqual([])
    // Off again, the blocks are back and a press goes there.
    press('edit')
    expect(gone('scene-editor')).toBe(true)
    expect(blocks()).toEqual(['Scenes', 'Sounds in', 'Dials', 'Cues'])
    press('scene-3')
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
  })

  it('opens on the scene the music is in, and marks it beside the one that is picked', () => {
    deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    press('scene-2')
    press('edit')
    expect(field('scene-name').value).toBe('Noon')
    expect(checked('scene-2')).toBe(true)
    press('scene-1')
    expect(cell('scene-2').hasAttribute('data-here')).toBe(true)
    expect(cell('scene-1').hasAttribute('data-sel')).toBe(true)
    expect(checked('scene-2')).toBe(false)
  })

  it('names the scene on Enter and when the field is left, and keeps its id', () => {
    const { props, kept, steps } = deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    const before = steps()
    const name = field('scene-name')
    name.focus()
    type('scene-name', '  First light ')
    // Nothing is kept while it is typed.
    expect(props.onSetChange).not.toHaveBeenCalled()
    fireEvent.keyDown(name, { key: 'Enter' })
    expect(kept().scenes[0]).toMatchObject({ id: 'dawn', name: 'First light' })
    expect(props.onSetChange).toHaveBeenCalledExactlyOnceWith(expect.anything(), 'Rename scene')
    expect(steps()).toBe(before + 1)
    expect(name.value).toBe('First light')
    expect(cell('scene-1').textContent).toBe('1First light')
    expect(document.activeElement).not.toBe(name)
    name.focus()
    type('scene-name', 'Daybreak')
    fireEvent.blur(name)
    expect(kept().scenes[0].name).toBe('Daybreak')
    expect(steps()).toBe(before + 2)
    expect(name.maxLength).toBe(40)
  })

  it('goes on taking the name while a word of it is being composed: Enter and Esc are the input method\'s then', () => {
    const { props } = deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    const name = field('scene-name')
    name.focus()
    type('scene-name', 'あさ')
    // Esc calls off the word, Enter takes it: neither is the end of the name.
    fireEvent.keyDown(name, { key: 'Escape', isComposing: true })
    fireEvent.keyDown(name, { key: 'Enter', isComposing: true })
    expect(name.value).toBe('あさ')
    expect(document.activeElement).toBe(name)
    expect(props.onSetChange).not.toHaveBeenCalled()
  })

  it('leaves the name as it was on Esc, when it is emptied, and when nothing was typed', () => {
    const { props, kept } = deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    const name = field('scene-name')
    name.focus()
    type('scene-name', 'Something else')
    fireEvent.keyDown(name, { key: 'Escape' })
    expect(name.value).toBe('Dawn')
    expect(document.activeElement).not.toBe(name)
    name.focus()
    type('scene-name', '   ')
    fireEvent.blur(name)
    expect(name.value).toBe('Dawn')
    name.focus()
    fireEvent.blur(name)
    expect(kept().scenes[0].name).toBe('Dawn')
    expect(props.onSetChange).not.toHaveBeenCalled()
  })

  it('gives a scene named as another is the next number after the name, so no two share one', () => {
    const { kept } = deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    press('edit')
    const name = field('scene-name')
    name.focus()
    type('scene-name', 'Night')
    fireEvent.keyDown(name, { key: 'Enter' })
    expect(kept().scenes.map((item) => item.name)).toEqual(['Night 2', 'Noon', 'Night'])
    // The field shows the name it was given, not the one typed.
    expect(name.value).toBe('Night 2')
    expect(cell('scene-1').textContent).toBe('1Night 2')
    // And the number after that for the next one.
    press('scene-2')
    field('scene-name').focus()
    type('scene-name', ' Night ')
    fireEvent.blur(field('scene-name'))
    expect(kept().scenes.map((item) => item.name)).toEqual(['Night 2', 'Night 3', 'Night'])
    expect(field('scene-name').value).toBe('Night 3')
    // Its own name typed again is no other scene's.
    field('scene-name').focus()
    type('scene-name', 'Night 3')
    fireEvent.blur(field('scene-name'))
    expect(kept().scenes[1].name).toBe('Night 3')
    // A name typed with its number counts on from it: Night 2 and Night 3 are taken.
    press('scene-3')
    field('scene-name').focus()
    type('scene-name', 'Night 2')
    fireEvent.blur(field('scene-name'))
    expect(kept().scenes.map((item) => item.name)).toEqual(['Night 2', 'Night 3', 'Night 4'])
    // The ids stay as they were: a rule that names a scene still finds it.
    expect(kept().scenes.map((item) => item.id)).toEqual(['dawn', 'noon', 'night'])
  })

  it('gives the scene a morph of its own, or the set\'s again', () => {
    const { props, kept } = deck({ set: { scenes: [DAWN, NOON] } })
    press('edit')
    // The scene's own choice has the set's five and Set before them.
    const own = cell('scene-morph-set').parentElement!
    expect(own.getAttribute('role')).toBe('radiogroup')
    const choices = within(own).getAllByRole('radio')
    expect(choices.map((radio) => radio.textContent)).toEqual(['Set', 'Cut', '1', '2', '4', '8'])
    // Dawn comes in as the head says.
    expect(checked('scene-morph-set')).toBe(true)
    expect(info('scene-morph-set').text).toContain('over 2 bars now')
    expect([0, 1, 2, 4, 8].some((bars) => checked(`scene-morph-${bars}`))).toBe(false)
    press('scene-morph-8')
    expect(kept().scenes[0].morphBars).toBe(8)
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Scene morph')
    expect(checked('scene-morph-8')).toBe(true)
    expect(checked('scene-morph-set')).toBe(false)
    // The set's own morph is not touched.
    expect(kept().morphBars).toBe(2)
    expect(checked('morph-2')).toBe(true)
    press('scene-morph-0')
    expect(kept().scenes[0].morphBars).toBe(0)
    expect(checked('scene-morph-0')).toBe(true)
    press('scene-morph-set')
    expect(kept().scenes[0]).not.toHaveProperty('morphBars')
    expect(checked('scene-morph-set')).toBe(true)
    // Noon has four bars of its own.
    press('scene-2')
    expect(checked('scene-morph-4')).toBe(true)
    expect(checked('scene-morph-set')).toBe(false)
  })

  it('makes the scene what is sounding now, and keeps its name, its morph and its rule', () => {
    const { props, kept, steps } = deck({ set: { scenes: [DAWN, { ...NOON, follow: RULE }] } })
    // Outside Edit: the wind out and Space up a step.
    press('sound-13')
    fireEvent.keyDown(knob('space'), { key: 'ArrowUp' })
    press('edit')
    press('scene-2')
    const before = steps()
    press('scene-update')
    expect(kept().scenes[1]).toEqual({
      id: 'noon',
      name: 'Noon',
      rides: { [DRONE]: 1, [PAD]: 1, [WIND]: 0 },
      dials: { energy: 1, space: 0.51, tone: 0.5 },
      morphBars: 4,
      follow: RULE,
    })
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Update scene')
    expect(steps()).toBe(before + 1)
    // The other scene is as it was.
    expect(kept().scenes[0]).toEqual(DAWN)
  })

  it('copies the scene after itself under the next free name, and picks the copy', () => {
    const { props, kept, order, steps } = deck({ set: { scenes: [DAWN, { ...NOON, follow: RULE }, NIGHT] } })
    press('edit')
    press('scene-2')
    const before = steps()
    press('scene-duplicate')
    expect(order()).toEqual(['dawn', 'noon', 'noon-2', 'night'])
    expect(kept().scenes[2]).toEqual({ ...NOON, follow: RULE, id: 'noon-2', name: 'Noon 2' })
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Duplicate scene')
    expect(steps()).toBe(before + 1)
    expect(blocks()[1]).toBe('Scene 3')
    expect(field('scene-name').value).toBe('Noon 2')
    expect(checked('scene-3')).toBe(true)
    expect(cell('scene-4').textContent).toBe('4Night')
    // Copied again, the first is Noon 3: Noon 2 is taken.
    press('scene-2')
    press('scene-duplicate')
    expect(kept().scenes.map((item) => item.name)).toEqual(['Dawn', 'Noon', 'Noon 3', 'Noon 2', 'Night'])
    expect(field('scene-name').value).toBe('Noon 3')
  })

  it('counts on from the number a scene\'s name ends in, to the first one no scene has', () => {
    const { kept } = deck({ set: { scenes: [scene('scene-1', 'Scene 1'), scene('scene-2', 'Scene 2')] } })
    press('edit')
    press('scene-duplicate')
    // Scene 2 is taken: the copy of Scene 1 is Scene 3, not "Scene 1 2".
    expect(kept().scenes.map((item) => item.name)).toEqual(['Scene 1', 'Scene 3', 'Scene 2'])
    expect(field('scene-name').value).toBe('Scene 3')
    // The copy is picked: back to the first, whose next copy finds that name taken too.
    press('scene-1')
    press('scene-duplicate')
    expect(kept().scenes.map((item) => item.name)).toEqual(['Scene 1', 'Scene 4', 'Scene 3', 'Scene 2'])
    // No two scenes share an id either.
    expect(new Set(kept().scenes.map((item) => item.id)).size).toBe(4)
  })

  it('deletes the scene, and is on the first one left', () => {
    const { props, order, steps } = deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    press('edit')
    press('scene-2')
    const before = steps()
    press('scene-delete')
    expect(order()).toEqual(['dawn', 'night'])
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Delete scene')
    expect(steps()).toBe(before + 1)
    expect(field('scene-name').value).toBe('Dawn')
    expect(checked('scene-1')).toBe(true)
    expect(cell('scene-2').textContent).toBe('2Night')
  })

  it('has the plain blocks again once the last scene is deleted, and Edit can still be let go of', () => {
    const { order } = deck({ set: { scenes: [DAWN] } })
    press('edit')
    press('scene-delete')
    expect(order()).toEqual([])
    expect(gone('scene-editor')).toBe(true)
    expect(blocks()).toEqual(['Scenes', 'Sounds in', 'Dials', 'Cues'])
    expect(undescribedControls(document.body)).toEqual([])
    // It is still on, and not stuck there: a press lets go of it, and then there is nothing to edit.
    expect(pressed('edit')).toBe(true)
    expect(disabled('edit')).toBe(false)
    press('edit')
    expect(pressed('edit')).toBe(false)
    expect(disabled('edit')).toBe(true)
    expect(screen.getByText('Scenes').textContent).toBe('Sceneson the next bar')
  })

  it('moves the scene earlier and later in the row, and not past its ends', () => {
    const { props, order, steps } = deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    press('edit')
    // The first has nowhere earlier to go.
    expect(disabled('scene-earlier')).toBe(true)
    expect(disabled('scene-later')).toBe(false)
    expect(cell('scene-earlier').getAttribute('aria-label')).toBe('Move the scene earlier')
    expect(cell('scene-later').getAttribute('aria-label')).toBe('Move the scene later')
    const before = steps()
    press('scene-later')
    expect(order()).toEqual(['noon', 'dawn', 'night'])
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Move scene')
    // It is still the scene picked, in its new place.
    expect(blocks()[1]).toBe('Scene 2')
    expect(field('scene-name').value).toBe('Dawn')
    expect(checked('scene-2')).toBe(true)
    expect(disabled('scene-earlier')).toBe(false)
    press('scene-later')
    expect(order()).toEqual(['noon', 'night', 'dawn'])
    // The last has nowhere later.
    expect(disabled('scene-later')).toBe(true)
    press('scene-later')
    expect(order()).toEqual(['noon', 'night', 'dawn'])
    press('scene-earlier')
    press('scene-earlier')
    expect(order()).toEqual(['dawn', 'noon', 'night'])
    expect(disabled('scene-earlier')).toBe(true)
    expect(steps()).toBe(before + 4)
  })

  it('goes to the scene from its Go, as a press on its pad does outside Edit', () => {
    const { props, rig } = deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    press('scene-2')
    press('scene-go')
    expect(props.onGo).toHaveBeenCalledExactlyOnceWith('night')
    expect(rig.snapshot.scene).toBe('night')
    expect(cell('scene-2').hasAttribute('data-here')).toBe(true)
    expect(line()).toBe('Night')
    expect(info('scene-go').text).toBe('Goes to this scene on the next bar, to hear it as it now is.')
  })

  it('takes each sound of the scene round: in, out, left as it is', () => {
    const { props, kept } = deck({ set: { scenes: [NIGHT] } })
    press('edit')
    const words = () => CELLS.map((id) => cell(`scene-sound-${id}`).textContent)
    expect(words()).toEqual(['Low droneIn', 'Glass padOut', 'Hill windLeaves', 'KeysLeaves'])
    expect(CELLS.map((id) => pressed(`scene-sound-${id}`))).toEqual([true, false, false, false])
    expect(info('scene-sound-13').text).toBe(
      'This scene leaves it as it is: in if it was in, out if it was out.\nA press goes round: in, out, leaves.',
    )
    // Left alone, then in.
    press('scene-sound-13')
    expect(kept().scenes[0].rides).toEqual({ [DRONE]: 1, [PAD]: 0, [WIND]: 1 })
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Scene sounds')
    expect(words()[2]).toBe('Hill windIn')
    expect(cell('scene-sound-13').dataset.stand).toBe('in')
    // In, then out.
    press('scene-sound-13')
    expect(kept().scenes[0].rides[WIND]).toBe(0)
    expect(words()[2]).toBe('Hill windOut')
    expect(info('scene-sound-13').text).toContain('This scene takes it out.')
    // Out, then left alone again.
    press('scene-sound-13')
    expect(kept().scenes[0].rides).toEqual({ [DRONE]: 1, [PAD]: 0 })
    expect(words()[2]).toBe('Hill windLeaves')
    // The keys go round the same way, and the scene's pad shows it.
    press('scene-sound-keys')
    expect(kept().scenes[0].rides[KEYS_TRACK]).toBe(1)
    expect(dots('scene-1')).toEqual(['in', 'out', 'leaves', 'in'])
  })

  it('has the scene set a dial or leave it where it stands', () => {
    const { props, rig, kept } = deck({ set: { scenes: [NIGHT] } })
    // Space stands a step up when the scene is opened.
    fireEvent.keyDown(knob('space'), { key: 'ArrowUp' })
    press('edit')
    // Night sets Tone and leaves the other two.
    expect(pressed('scene-dial-sets-tone')).toBe(true)
    expect(cell('scene-dial-sets-tone').textContent).toBe('Sets')
    expect(field('scene-dial-tone').value).toBe('20')
    expect(field('scene-dial-tone').disabled).toBe(false)
    expect(pressed('scene-dial-sets-space')).toBe(false)
    expect(cell('scene-dial-sets-space').textContent).toBe('Leaves')
    // A dial it leaves shows where it stands now, and takes no number.
    expect(field('scene-dial-space').value).toBe('51')
    expect(field('scene-dial-space').disabled).toBe(true)
    expect(field('scene-dial-energy').value).toBe('100')
    expect(field('scene-dial-space').getAttribute('aria-label')).toBe('Space in this scene')
    expect(info('scene-dial-space').text).toContain('This scene leaves Space where it is.')
    expect(info('scene-dial-tone').text).toContain('Where this scene puts Tone, from 0 to 100.')
    // Typed, it is where the scene puts the dial, kept between 0 and 100.
    type('scene-dial-tone', '65')
    expect(kept().scenes[0].dials).toEqual({ tone: 0.65 })
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Scene dials')
    type('scene-dial-tone', '250')
    expect(kept().scenes[0].dials.tone).toBe(1)
    type('scene-dial-tone', '-4')
    expect(kept().scenes[0].dials.tone).toBe(0)
    // Sets on a dial it left: it starts from where the dial stands.
    press('scene-dial-sets-space')
    expect(kept().scenes[0].dials).toEqual({ tone: 0, space: 0.51 })
    expect(pressed('scene-dial-sets-space')).toBe(true)
    expect(cell('scene-dial-sets-space').textContent).toBe('Sets')
    expect(field('scene-dial-space').disabled).toBe(false)
    // And leaves it again.
    press('scene-dial-sets-tone')
    expect(kept().scenes[0].dials).toEqual({ space: 0.51 })
    expect(cell('scene-dial-sets-tone').textContent).toBe('Leaves')
    expect(field('scene-dial-tone').disabled).toBe(true)
    // None of this moved the dials themselves.
    expect(rig.snapshot.dials).toEqual({ energy: 1, space: 0.51, tone: 0.5 })
  })

  it('gives the scene a rule for what follows it: after how many bars, where to, how often, and where else', () => {
    const { props, kept } = deck({ set: { scenes: [DAWN, NOON, NIGHT] } })
    press('edit')
    const rule = ['scene-after', 'scene-goto', 'scene-chance', 'scene-else']
    // No rule yet: the scene stays, and the fields show what a rule would start as.
    expect(pressed('scene-never')).toBe(true)
    expect(rule.map((id) => field(id).disabled)).toEqual([true, true, true, true])
    expect(rule.map((id) => field(id).value)).toEqual(['8', 'next', '100', 'stay'])
    expect(info('scene-never').text).toContain('This scene stays until another is pressed.')
    press('scene-never')
    expect(kept().scenes[0].follow).toEqual({ a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 8 } })
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.anything(), 'Scene follow rule')
    expect(pressed('scene-never')).toBe(false)
    expect(cell('scene-1').textContent).toBe('1Dawnnext, after 8 bars')
    // Always to Go to: there is no else to pick yet.
    expect(rule.map((id) => field(id).disabled)).toEqual([false, false, false, true])
    // The targets by name, then the other scenes.
    expect([...field('scene-goto').querySelectorAll('option')].map((option) => option.textContent)).toEqual([
      'Next',
      'Previous',
      'First',
      'Last',
      'Any',
      'Any other',
      'Stay',
      'Noon',
      'Night',
    ])
    type('scene-after', '4')
    expect(kept().scenes[0].follow?.after).toEqual({ unit: 'bars', value: 4 })
    // Between one bar and 256.
    type('scene-after', '900')
    expect(kept().scenes[0].follow?.after.value).toBe(256)
    type('scene-after', '0')
    expect(kept().scenes[0].follow?.after.value).toBe(1)
    type('scene-goto', 'scene:night')
    expect(kept().scenes[0].follow?.a).toEqual({ scene: 'night' })
    expect(field('scene-goto').value).toBe('scene:night')
    type('scene-chance', '70')
    expect(kept().scenes[0].follow?.chance).toBe(0.7)
    expect(field('scene-else').disabled).toBe(false)
    type('scene-else', 'other')
    expect(kept().scenes[0].follow).toEqual({
      a: { scene: 'night' },
      b: 'other',
      chance: 0.7,
      after: { unit: 'bars', value: 1 },
    })
    expect(cell('scene-1').textContent).toBe('1DawnNight 70%, any other 30%, after 1 bar')
    type('scene-chance', '140')
    expect(kept().scenes[0].follow?.chance).toBe(1)
    expect(undescribedControls(document.body)).toEqual([])
    // Never takes the rule away.
    press('scene-never')
    expect(kept().scenes[0]).not.toHaveProperty('follow')
    expect(pressed('scene-never')).toBe(true)
    expect(cell('scene-1').textContent).toBe('1Dawn')
  })

  it('shows the rule a scene has', () => {
    deck({ set: { scenes: [DAWN, { ...NIGHT, follow: RULE }] } })
    press('edit')
    press('scene-2')
    expect(pressed('scene-never')).toBe(false)
    expect(['scene-after', 'scene-goto', 'scene-chance', 'scene-else'].map((id) => field(id).value)).toEqual([
      '4',
      'scene:dawn',
      '70',
      'other',
    ])
    expect(info('scene-never').text).toContain('This scene hands over by its rule.')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('shows Stay where a rule names a scene that is gone, as the pad says and the music does', () => {
    const toNight: PerformFollow = { ...RULE, a: { scene: 'night' }, b: { scene: 'night' } }
    const { kept } = deck({ set: { scenes: [{ ...DAWN, follow: toNight }, NOON, NIGHT] } })
    press('edit')
    expect(['scene-goto', 'scene-else'].map((id) => field(id).value)).toEqual(['scene:night', 'scene:night'])
    press('scene-3')
    press('scene-delete')
    // The rule still names it, and the music stays where it is when the time comes.
    expect(field('scene-name').value).toBe('Dawn')
    expect(kept().scenes[0].follow).toEqual(toNight)
    expect(cell('scene-1').textContent).toBe('1Dawnstay, after 4 bars')
    // A list with no line for the scene would show its first one, Next, which is not what happens.
    expect(['scene-goto', 'scene-else'].map((id) => field(id).value)).toEqual(['stay', 'stay'])
  })

  it('shows Stay where a rule names the scene itself, which the list has no line for', () => {
    deck({ set: { scenes: [{ ...DAWN, follow: { ...RULE, a: { scene: 'dawn' } } }, NOON] } })
    press('edit')
    expect(['scene-goto', 'scene-else'].map((id) => field(id).value)).toEqual(['stay', 'other'])
  })
})

describe('folded', () => {
  it('is one row that says where the performance stands, and a press opens it', () => {
    const onOpenChange = vi.fn<(open: boolean) => void>()
    const { rig } = deck({ set: { scenes: [DAWN, NIGHT] }, open: false, onOpenChange })
    expect(cell('folded')).toBeTruthy()
    expect(cell('open').textContent).toBe('Perform · As composed')
    // The head and the blocks are put away: nothing in them is there to be found.
    expect(cell('head').hidden).toBe(true)
    expect(screen.queryByRole('radiogroup', { name: 'Scenes' })).toBeNull()
    expect(screen.queryByRole('button', { name: 'Capture' })).toBeNull()
    expect(info('open').text).toContain('A press opens it on Perform')
    expect(undescribedControls(document.body)).toEqual([])
    // The row follows the performance.
    act(() => void rig.go('night'))
    expect(cell('open').textContent).toBe('Perform · Night')
    press('open')
    expect(onOpenChange).toHaveBeenCalledExactlyOnceWith(true)
    // The cell at the end of the row opens it too.
    const fold = within(cell('folded')).getByTestId('bar-fold')
    expect(fold.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(fold)
    expect(onOpenChange).toHaveBeenCalledTimes(2)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)
  })

  it('folds from the cell in its head, where it is handed the way to', () => {
    const onOpenChange = vi.fn<(open: boolean) => void>()
    deck({ onOpenChange })
    expect(gone('folded')).toBe(true)
    expect(cell('head').hidden).toBe(false)
    const fold = screen.getByTestId('bar-fold')
    expect(cell('head').contains(fold)).toBe(true)
    expect(fold.getAttribute('aria-expanded')).toBe('true')
    fireEvent.click(fold)
    expect(onOpenChange).toHaveBeenCalledExactlyOnceWith(false)
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    // With no way to fold it there is no such cell.
    deck()
    expect(screen.queryByTestId('bar-fold')).toBeNull()
  })

  it('keeps the divider it is handed, open and folded', () => {
    deck({ children: <hr data-testid="the-divider" /> })
    expect(cell('deck').firstElementChild).toBe(screen.getByTestId('the-divider'))
    cleanup()
    deck({ open: false, children: <hr data-testid="the-divider" /> })
    expect(cell('deck').firstElementChild).toBe(screen.getByTestId('the-divider'))
  })
})

describe('more scenes than the list shows', () => {
  const NAMES = ['Dawn', 'Mist', 'Ford', 'Mill', 'Noon', 'Lane', 'Dusk', 'Lamp', 'Rain', 'Night']
  const TEN = NAMES.map((name) => scene(name.toLowerCase(), name))

  /**
   * jsdom lays nothing out: the list is given 136px to show its scenes in, one to a row of 60px in the order they
   * stand in now, and says where it was asked to scroll to.
   */
  function listBox() {
    const list = screen.getByRole('radiogroup', { name: 'Scenes' })
    const box = (top: number, height: number) =>
      ({ top, bottom: top + height, left: 0, right: 180, width: 180, height, x: 0, y: top }) as DOMRect
    Object.defineProperty(list, 'clientHeight', { configurable: true, get: () => 136 })
    Object.defineProperty(list, 'clientWidth', { configurable: true, get: () => 180 })
    const plain = HTMLElement.prototype.getBoundingClientRect
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this === list) return box(500, 136)
      if (this.parentElement === list) return box(500 + [...list.children].indexOf(this) * 60 - list.scrollTop, 60)
      return plain.call(this)
    })
    const scrollTo = vi.fn((to: ScrollToOptions) => {
      list.scrollTop = to.top ?? 0
    })
    list.scrollTo = scrollTo as unknown as typeof list.scrollTo
    return { list, scrollTo }
  }

  afterEach(() => {
    vi.restoreAllMocks()
  })

  it('brings the scene the music goes to into sight, and the one that waits for its line', () => {
    const { rig } = deck({ set: { scenes: TEN } })
    const { list, scrollTo } = listBox()
    // No press on its pad: a key, a follow rule, the Push or the agent goes there.
    act(() => void rig.go('night', { quantize: 'none', morphBars: 0 }))
    expect(checked('scene-10')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 464, left: 0, behavior: 'smooth' })
    // A scene in sight already moves nothing.
    act(() => void rig.go('rain', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).toHaveBeenCalledTimes(1)
    act(() => void rig.go('dawn', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 0, left: 0, behavior: 'smooth' })
    // With the sound on a scene waits for the bar: the one that waits is shown, before the music is in it.
    const sound = soundOn(rig)
    sound.play()
    sound.advance(0.7)
    act(() => void rig.go('lamp'))
    expect(rig.snapshot).toMatchObject({ scene: 'dawn', queued: 'lamp' })
    expect(cell('scene-8').hasAttribute('data-next')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 344, left: 0, behavior: 'smooth' })
    expect(list.scrollTop).toBe(344)
  })

  it('brings the scene that is picked in Edit into sight: as Edit opens, as it is moved, and as one is captured', () => {
    const { rig } = deck({ set: { scenes: TEN } })
    act(() => void rig.go('rain', { quantize: 'none', morphBars: 0 }))
    const { list, scrollTo } = listBox()
    // Edit opens on the scene the music is in, and lays the list out anew.
    press('edit')
    expect(checked('scene-9')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 404, left: 0, behavior: 'smooth' })
    // A scene picked by a press on its pad is in sight already.
    scrollTo.mockClear()
    press('scene-8')
    expect(scrollTo).not.toHaveBeenCalled()
    // Moved earlier it goes up the list, a row at a time, and the list goes with it.
    press('scene-earlier')
    expect(checked('scene-7')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 360, left: 0, behavior: 'smooth' })
    press('scene-earlier')
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 300, left: 0, behavior: 'smooth' })
    // Captured, the new scene is the last of the row and the one that is picked.
    press('capture')
    expect(checked('scene-11')).toBe(true)
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 524, left: 0, behavior: 'smooth' })
    expect(list.scrollTop).toBe(524)
    expect(undescribedControls(document.body)).toEqual([])
  })

  /**
   * The body the list stands in: 180px tall at 400 down the page, with the list 20px under its top and as tall as
   * its ten scenes (stacked, nothing of the list scrolls), and it says where it was asked to scroll to.
   */
  function bodyBox(stacked: boolean) {
    const list = screen.getByRole('radiogroup', { name: 'Scenes' })
    const body = list.closest<HTMLElement>('.al-deck__body')!
    if (stacked) body.style.flexDirection = 'column'
    const box = (top: number, height: number) =>
      ({ top, bottom: top + height, left: 0, right: 390, width: 390, height, x: 0, y: top }) as DOMRect
    for (const [el, height] of [
      [body, 180],
      [list, 600],
    ] as const) {
      Object.defineProperty(el, 'clientHeight', { configurable: true, get: () => height })
      Object.defineProperty(el, 'clientWidth', { configurable: true, get: () => 390 })
    }
    // More to scroll down to than shows, as when something sticks out under a short bar.
    Object.defineProperty(body, 'scrollHeight', { configurable: true, get: () => 1400 })
    const plain = HTMLElement.prototype.getBoundingClientRect
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this === body) return box(400, 180)
      if (this === list) return box(420 - body.scrollTop, 600)
      if (this.parentElement === list) return box(420 + [...list.children].indexOf(this) * 60 - body.scrollTop, 60)
      return plain.call(this)
    })
    const scrollTo = vi.fn((to: ScrollToOptions) => {
      body.scrollTop = to.top ?? 0
    })
    body.scrollTo = scrollTo as unknown as typeof body.scrollTo
    const listTo = vi.fn()
    list.scrollTo = listTo as unknown as typeof list.scrollTo
    return { body, scrollTo, listTo }
  }

  it('stacked in a narrow bar, scrolls the deck down to the scene, and only while the scenes show', () => {
    const { rig } = deck({ set: { scenes: TEN } })
    const { body, scrollTo, listTo } = bodyBox(true)
    act(() => void rig.go('night', { quantize: 'none', morphBars: 0 }))
    // Down only: sideways the deck stays where it is.
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 440, left: 0, behavior: 'smooth' })
    expect(listTo).not.toHaveBeenCalled()
    act(() => void rig.go('dawn', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).toHaveBeenLastCalledWith({ top: 20, left: 0, behavior: 'smooth' })
    // Down at the cues the scenes are out of sight above: the music moving on pulls nobody back.
    scrollTo.mockClear()
    body.scrollTop = 900
    act(() => void rig.go('night', { quantize: 'none', morphBars: 0 }))
    expect(scrollTo).not.toHaveBeenCalled()
    expect(body.scrollTop).toBe(900)
  })

  it('side by side, never moves the row of blocks, whatever sticks out of it', () => {
    const { rig } = deck({ set: { scenes: TEN } })
    const { body, scrollTo } = bodyBox(false)
    body.scrollLeft = 168
    act(() => void rig.go('night', { quantize: 'none', morphBars: 0 }))
    expect(checked('scene-10')).toBe(true)
    expect(scrollTo).not.toHaveBeenCalled()
    expect([body.scrollLeft, body.scrollTop]).toEqual([168, 0])
  })
})

describe('a row longer than the bar', () => {
  /**
   * jsdom lays nothing out: the row is given blocks of these widths, 4px apart, in a bar this wide, and told it
   * was scrolled to `at`. The arrows take 48px of the bar from the row while they are there (a cell and a gap each).
   */
  function laidOut(widths: readonly number[], bar: number, at = 0) {
    const well = cell('more-before').parentElement!
    const row = cell('more-before').nextElementSibling as HTMLElement
    const kids = [...row.children] as HTMLElement[]
    expect(kids).toHaveLength(widths.length)
    let left = 0
    kids.forEach((kid, index) => {
      const start = left
      Object.defineProperty(kid, 'offsetLeft', { configurable: true, get: () => start })
      Object.defineProperty(kid, 'offsetWidth', { configurable: true, get: () => widths[index] })
      left += widths[index] + 4
    })
    const full = left - 4
    Object.defineProperty(well, 'clientWidth', { configurable: true, get: () => bar })
    Object.defineProperty(row, 'clientWidth', { configurable: true, get: () => (well.hasAttribute('data-more') ? bar - 48 : bar) })
    Object.defineProperty(row, 'scrollWidth', { configurable: true, get: () => Math.max(full, row.clientWidth) })
    row.scrollLeft = at
    const scrollTo = vi.fn((to: ScrollToOptions) => {
      row.scrollLeft = to.left ?? 0
      fireEvent.scroll(row)
    })
    row.scrollTo = scrollTo as unknown as typeof row.scrollTo
    // Twice, as the page hears of it: once for the row as it was, once more when the arrows have taken their room.
    fireEvent.scroll(row)
    fireEvent.scroll(row)
    return { well, row, scrollTo }
  }

  it('has an arrow at each end of the row, out of the way until the row is longer than the bar', () => {
    deck({ set: { scenes: [DAWN, NIGHT] } })
    const well = cell('more-before').parentElement!
    expect(well.lastElementChild).toBe(cell('more-after'))
    expect(cell('more-before').nextElementSibling?.contains(cell('scene-1'))).toBe(true)
    expect(well.hasAttribute('data-more')).toBe(false)
    expect(cell('more-before').getAttribute('aria-label')).toBe('Show what is to the left')
    expect(cell('more-after').getAttribute('aria-label')).toBe('Show what is to the right')
    expect(info('more-before').title).toBe('More to the left')
    expect(info('more-after').title).toBe('More to the right')
    // A key reaches every cell of the row by itself: the arrows are not a stop on the way.
    expect(cell('more-before').tabIndex).toBe(-1)
    expect(cell('more-after').tabIndex).toBe(-1)
    // Four blocks that fit: no arrows, and a press that reached one all the same would go nowhere.
    const { scrollTo } = laidOut([300, 240, 224, 164], 940)
    expect(well.hasAttribute('data-more')).toBe(false)
    expect(disabled('more-before')).toBe(true)
    expect(disabled('more-after')).toBe(true)
    press('more-after')
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 0, behavior: 'smooth' })
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says so in Edit, where a scene has more settings than the bar is wide, and a press turns the page', () => {
    deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    expect(blocks()).toEqual(['Scenes', 'Scene 1', 'Sounds it sets', 'Dials it sets', 'Then', 'Cues'])
    const { well, row, scrollTo } = laidOut([180, 556, 180, 336, 480, 120], 940)
    expect(well.hasAttribute('data-more')).toBe(true)
    expect(row.clientWidth).toBe(892)
    expect(disabled('more-before')).toBe(true)
    expect(disabled('more-after')).toBe(false)
    // The sounds are cut by the end of the bar: they start the next page, with the dials whole beside them.
    press('more-after')
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 744, behavior: 'smooth' })
    expect(disabled('more-before')).toBe(false)
    expect(disabled('more-after')).toBe(false)
    press('more-after')
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 980, behavior: 'smooth' })
    expect(disabled('more-after')).toBe(true)
    press('more-before')
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 372, behavior: 'smooth' })
    press('more-before')
    expect(scrollTo).toHaveBeenLastCalledWith({ left: 0, behavior: 'smooth' })
    expect(disabled('more-before')).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('follows a row that is scrolled by hand, and takes the arrows away when the row fits again', () => {
    deck({ set: { scenes: [DAWN, NIGHT] } })
    press('edit')
    const { well, row } = laidOut([180, 556, 180, 336, 480, 120], 940)
    row.scrollLeft = 500
    fireEvent.scroll(row)
    expect(disabled('more-before')).toBe(false)
    expect(disabled('more-after')).toBe(false)
    row.scrollLeft = 980
    fireEvent.scroll(row)
    expect(disabled('more-after')).toBe(true)
    // Out of Edit the row is the four blocks again, which fit.
    press('edit')
    laidOut([300, 240, 224, 164], 940)
    expect(well.hasAttribute('data-more')).toBe(false)
  })
})

describe('in the shell', () => {
  it('says when the bar is narrow, and has every cell it has in a wide one', () => {
    deck({ set: { scenes: [DAWN], cues: [{ id: 'bowl', name: 'Bowl', sample: '21' }] }, narrow: true })
    expect(cell('deck').hasAttribute('data-narrow')).toBe(true)
    const cells = ['leave', 'go-bar', 'morph-2', 'follow', 'line', 'capture', 'edit', 'reset']
    for (const id of [...cells, 'scene-1', 'sound-11', 'pad', 'dial-space', 'cue-1', 'cue-add']) {
      expect(cell(id), id).toBeTruthy()
    }
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    deck()
    expect(cell('deck').hasAttribute('data-narrow')).toBe(false)
  })

  it('has how moves land as a block of its own under the cues in a narrow bar, and the head is one row of cells', () => {
    const { props } = deck({ set: { scenes: [DAWN, NIGHT] }, narrow: true })
    expect(blocks()).toEqual(['Scenes', 'Sounds in', 'Dials', 'Cues', 'How moves land'])
    // Out of the head, which keeps the way back, where the performance stands, Capture, Edit and Reset.
    expect(cell('head').contains(cell('options'))).toBe(false)
    for (const id of ['leave', 'line', 'capture', 'edit', 'reset']) expect(cell('head').contains(cell(id)), id).toBe(true)
    expect(cell('options').querySelector('h3')?.textContent).toBe('How moves land')
    expect(cell('options').previousElementSibling?.querySelector('h3')?.textContent).toContain('Cues')
    for (const id of ['go-now', 'go-4-bars', 'morph-0', 'morph-8', 'follow']) {
      expect(cell('options').contains(cell(id)), id).toBe(true)
    }
    // The same cells, named and working as in the head.
    const go = within(screen.getByRole('radiogroup', { name: 'Go on' })).getAllByRole('radio')
    expect(go.map((radio) => radio.textContent)).toEqual(['Now', 'Beat', 'Bar', '4 bars'])
    const morph = within(screen.getByRole('radiogroup', { name: 'Morph over' })).getAllByRole('radio')
    expect(morph.map((radio) => radio.textContent)).toEqual(['Cut', '1', '2', '4', '8'])
    press('go-beat')
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ quantize: 'beat' }), 'Go on')
    expect(checked('go-beat')).toBe(true)
    press('morph-4')
    expect(props.onSetChange).toHaveBeenLastCalledWith(expect.objectContaining({ morphBars: 4 }), 'Morph over')
    press('follow')
    expect(pressed('follow')).toBe(true)
    // In Edit it stays the last block, after the scene's own and the cues.
    press('edit')
    expect(blocks()).toEqual(['Scenes', 'Scene 1', 'Sounds it sets', 'Dials it sets', 'Then', 'Cues', 'How moves land'])
    // The scene's own morph and the set's are two groups, each with its name.
    expect(screen.getAllByRole('radiogroup', { name: 'Morph over' })).toHaveLength(2)
    expect(undescribedControls(document.body)).toEqual([])
  })

  describe('in a bar taller than the ten rows it was drawn for', () => {
    afterEach(() => vi.unstubAllGlobals())

    const SET = { scenes: [DAWN, NIGHT], cues: [{ id: 'bowl', name: 'Bowl', sample: '21' }] }
    const knob = () => cell('dial-space').querySelector<HTMLElement>('.lm-knob__control')!

    it('is as it was drawn in ten rows, and with no rows said', () => {
      deck({ set: SET })
      for (const name of ['data-tall', 'data-scene', 'data-sound', 'data-cue', 'data-knobs']) {
        expect(cell('deck').hasAttribute(name), name).toBe(false)
      }
      expect(cell('deck').style.getPropertyValue('--deck-scene')).toBe('')
      expect(knob().style.width).toBe('28px')
      cleanup()
      deck({ set: SET, rows: 10, cols: 60 })
      expect(cell('deck').hasAttribute('data-tall')).toBe(false)
      expect(knob().style.width).toBe('28px')
    })

    it('says how tall its pads are and where the knobs stand, and keeps the place it is given', () => {
      deck({ set: SET, rows: 20, cols: 60, style: { height: 400 } })
      const section = cell('deck')
      expect(section.hasAttribute('data-tall')).toBe(true)
      expect(section.dataset).toMatchObject({ scene: '4', sound: '3', cue: '3', knobs: 'under' })
      expect(section.style.height).toBe('400px')
      expect(section.style.getPropertyValue('--deck-scene')).toBe('80px')
      expect(section.style.getPropertyValue('--deck-sound')).toBe('60px')
      expect(section.style.getPropertyValue('--deck-cue')).toBe('60px')
      expect(section.style.getPropertyValue('--deck-xy')).toBe('264px')
      expect(knob().style.width).toBe('44px')
      // Every cell is there as in ten rows, each with what it says in the info view.
      for (const id of ['scene-1', 'scene-2', 'scene-add', 'sound-11', 'sound-keys', 'pad', 'dial-energy', 'dial-space', 'dial-tone', 'cue-1', 'cue-add']) {
        expect(cell(id), id).toBeTruthy()
      }
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('has the knobs beside the pad in a bar wide enough for a square as tall as the block', () => {
      deck({ set: SET, rows: 20, cols: 78 })
      expect(cell('deck').dataset.knobs).toBe('beside')
      expect(cell('deck').style.getPropertyValue('--deck-xy')).toBe('344px')
    })

    it('keeps a scene\'s sounds two cells in Edit, where they are its settings', () => {
      deck({ set: SET, rows: 20, cols: 60 })
      press('edit')
      expect(cell('deck').dataset).toMatchObject({ scene: '4', sound: '2', cue: '3' })
      expect(cell('deck').style.getPropertyValue('--deck-sound')).toBe('40px')
      press('edit')
      expect(cell('deck').dataset.sound).toBe('3')
    })

    it('is as it was drawn under a finger, in a narrow bar and folded', () => {
      vi.stubGlobal('matchMedia', (query: string) => ({ matches: query === '(pointer: coarse)' }))
      deck({ set: SET, rows: 20, cols: 60 })
      expect(cell('deck').hasAttribute('data-tall')).toBe(false)
      expect(knob().style.width).toBe('28px')
      cleanup()
      vi.unstubAllGlobals()
      deck({ set: SET, rows: 20, cols: 30, narrow: true })
      expect(cell('deck').hasAttribute('data-tall')).toBe(false)
      cleanup()
      deck({ set: SET, rows: 20, cols: 60, open: false })
      expect(cell('deck').hasAttribute('data-tall')).toBe(false)
    })

    it('reads the pad by its own ends: its corners are 0 and 100 of both dials', () => {
      const { rig } = deck({ set: SET, rows: 20, cols: 60 })
      const pad = cell('pad')
      pad.getBoundingClientRect = () => ({ left: 0, top: 0, width: 264, height: 264, right: 264, bottom: 264, x: 0, y: 0, toJSON: () => ({}) })
      // The dials end 10px in from the pad's edges there, half its larger puck and a little air.
      fireEvent.pointerDown(pad, { button: 0, pointerId: 1, clientX: 10, clientY: 254 })
      expect(rig.snapshot.dials.energy).toBe(0)
      expect(rig.snapshot.dials.tone).toBe(0)
      fireEvent.pointerMove(pad, { pointerId: 1, clientX: 254, clientY: 10 })
      expect(rig.snapshot.dials.energy).toBe(1)
      expect(rig.snapshot.dials.tone).toBe(1)
      fireEvent.pointerMove(pad, { pointerId: 1, clientX: 132, clientY: 132 })
      expect(rig.snapshot.dials.energy).toBeCloseTo(0.5, 5)
      expect(rig.snapshot.dials.tone).toBeCloseTo(0.5, 5)
    })
  })

  it('stands on the foot of the page unless a bar is under it, and takes the place it is given', () => {
    deck({ className: 'a-place', style: { height: 200 } })
    expect(cell('deck').hasAttribute('data-fill-block-end')).toBe(true)
    expect(cell('deck').className).toContain('a-place')
    expect(cell('deck').style.height).toBe('200px')
    cleanup()
    deck({ fillsFoot: false })
    expect(cell('deck').hasAttribute('data-fill-block-end')).toBe(false)
  })
})
