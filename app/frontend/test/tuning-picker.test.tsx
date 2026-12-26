// @vitest-environment jsdom
//
// Choosing a tuning: the cell, the list it opens, the picture, hearing one
// before it is taken, the root, and what is said where a tuning does not
// reach the notes in full. The piece's and an instrument's own open the same
// list (docs/tuning.md).

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { KEY_TUNINGS, KEY_TUNING_LABELS, KEY_TUNING_NOTES, tuneKey } from '@kieranklaassen/live-mix/dsp'
import { findInfo } from '@kieranklaassen/live-mix/react'

import { tuningHeardId, tuningSteps } from '@/audio/tuning-phrase'
import TuningBlock, { OwnTuning } from '@/pages/live/tuning-block'
import { TUNING_KINDS, centsText, tunedSteps, tuningKind, tuningName } from '@/pages/live/tuning-info'
import TuningPicker, { type TuningHearing, type TuningPickerProps } from '@/pages/live/tuning-picker'
import { TuningMark, TuningPicture, drawnAt, pictureWords } from '@/pages/live/tuning-picture'

import { undescribedControls } from './info-coverage'

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

const at = (id: string) => screen.getByTestId(id)
const gone = (id: string) => screen.queryByTestId(id)
const told = (id: string) => at(id).textContent ?? ''
const rows = () => within(at('t-list')).getAllByRole('option').map((row) => row.dataset.testid?.replace('t-row-', ''))
const infoText = (id: string) => findInfo(at(id), document.body)?.entry.text ?? ''

function hearing(over: Partial<TuningHearing> = {}): TuningHearing {
  return { on: 'Wool pad', playingId: null, renderingId: null, play: vi.fn(), warm: vi.fn(), stop: vi.fn(), ...over }
}

function shown(over: Partial<TuningPickerProps> = {}) {
  const props: TuningPickerProps = {
    of: null,
    picked: { tuning: 'equal', root: null },
    piece: { tuning: 'equal', root: 2 },
    scale: { root: 2, scale: 'major' },
    onPick: vi.fn(),
    hearing: hearing(),
    testId: 't',
    ...over,
  }
  const view = render(<TuningPicker {...props} />)
  return { ...view, props, again: (next: Partial<TuningPickerProps>) => view.rerender(<TuningPicker {...props} {...next} />) }
}

const open = () => fireEvent.click(at('t'))

describe('the kinds of tuning', () => {
  it('hold every tuning the engine has, each once', () => {
    const listed = TUNING_KINDS.flatMap(({ tunings }) => tunings)
    expect([...listed].sort()).toEqual([...KEY_TUNINGS].sort())
    expect(TUNING_KINDS.map(({ id }) => id)).not.toContain('more')
    expect(tuningKind('saba').id).toBe('quarter-tones')
  })

  it('read a tuning as its keys sound, on the root it is given', () => {
    for (const tuning of KEY_TUNINGS) {
      const steps = tunedSteps(tuning, 7)
      expect(steps[0], tuning).toMatchObject({ name: 'G', cents: 0, laid: true })
      for (const { step, cents } of steps) expect(60 + step + cents / 100, tuning).toBeCloseTo(tuneKey(60 + step, { tuning, root: 0 }), 9)
    }
    expect(centsText(-13.7)).toBe('−14')
    expect(centsText(0.4)).toBe('0')
    expect(tuningName('just', 2)).toBe('Just on D')
    expect(tuningName('equal', 2)).toBe('Equal')
  })
})

describe('the picture', () => {
  it('draws each key as far over or under the line as it lies from Equal, small distances larger than they are', () => {
    expect(drawnAt(0)).toBe(0)
    expect(drawnAt(-14)).toBe(-drawnAt(14))
    expect(drawnAt(14)).toBeGreaterThan(14 / 145)
    expect(drawnAt(100)).toBeGreaterThan(drawnAt(50))
    expect(drawnAt(400)).toBe(1)
  })

  it('has a shape of its own for each tuning, and a flat one for Equal alone', () => {
    const shapes = KEY_TUNINGS.map((tuning) => {
      const { container } = render(<TuningMark tuning={tuning} />)
      const shape = container.innerHTML
      cleanup()
      return shape
    })
    // By ear is Just moved along with the chord, so on one root the two are one picture.
    expect(new Set(shapes).size).toBe(KEY_TUNINGS.length - 1)
    expect(shapes[KEY_TUNINGS.indexOf('by-ear')]).toBe(shapes[KEY_TUNINGS.indexOf('just')])
  })

  it('names every key from the root up with its cents, says it in words, and lights what sounds', () => {
    const onPoint = vi.fn()
    render(<TuningPicture tuning="just" root={9} lit={new Set([4])} onPoint={onPoint} />)
    expect(at('tuning-key-0').textContent).toBe('0A')
    expect(at('tuning-key-4').textContent).toBe('−14C♯')
    expect(at('tuning-key-4').hasAttribute('data-lit')).toBe(true)
    expect(at('tuning-key-4').hasAttribute('data-black')).toBe(true)
    expect(at('tuning-key-7').hasAttribute('data-lit')).toBe(false)
    expect(at('tuning-picture').getAttribute('aria-label')).toBe(pictureWords(tunedSteps('just', 9)))
    fireEvent.pointerDown(at('tuning-key-7'))
    expect(onPoint).toHaveBeenLastCalledWith(7)
  })

  it('draws faint, and gives no cents for, a key the tuning is not laid on', () => {
    render(<TuningPicture tuning="slendro" root={0} />)
    expect([...Array(12).keys()].filter((step) => !at(`tuning-key-${step}`).hasAttribute('data-off'))).toEqual([0, 2, 4, 7, 9])
    expect(at('tuning-key-1').textContent).toBe('C♯')
  })
})

describe('the tuning of the piece', () => {
  it('says which it is on the cell, quietly for the usual one, and what one hears in it in the info view', () => {
    const { container, again } = shown()
    expect(told('t')).toContain('Equal')
    expect(at('t').hasAttribute('data-usual')).toBe(true)
    expect(findInfo(at('t'), container)?.entry.title).toBe('Tuning')
    expect(infoText('t')).toContain(KEY_TUNING_NOTES.equal.about)
    again({ picked: { tuning: 'just', root: 7 } })
    expect(told('t')).toContain('Just on G')
    expect(at('t').hasAttribute('data-usual')).toBe(false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('opens on all of them under their kinds, with the one in use under the cursor', () => {
    shown({ picked: { tuning: 'meantone', root: null } })
    open()
    expect(rows()).toEqual(TUNING_KINDS.flatMap(({ tunings }) => tunings))
    // The piece has nothing to follow.
    expect(gone('t-row-follow')).toBeNull()
    expect(at('t-row-meantone').getAttribute('aria-selected')).toBe('true')
    expect(told('t-row-meantone')).toContain('in use')
    expect(told('t-name')).toBe('Meantone')
    expect(told('t-says')).toBe(KEY_TUNING_NOTES.meantone.about)
    // It is on already: there is nothing to take.
    expect(at('t-take').hasAttribute('disabled')).toBe(true)
    expect(told('t-take')).toContain('Meantone is on the piece')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('shows the one that is clicked and takes nothing until it is asked to', () => {
    const { props } = shown()
    open()
    fireEvent.click(at('t-row-just'))
    expect(told('t-name')).toBe('Just')
    expect(at('tuning-key-0').textContent).toBe('0D')
    expect(props.onPick).not.toHaveBeenCalled()
    fireEvent.click(at('t-take'))
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith({ tuning: 'just', root: null })
    expect(gone('t-panel')).toBeNull()
  })

  it('takes with a double-click, with Return, and with Shift and Return without closing', () => {
    const { props } = shown()
    open()
    fireEvent.doubleClick(at('t-row-well'))
    expect(props.onPick).toHaveBeenLastCalledWith({ tuning: 'well', root: null })
    open()
    fireEvent.keyDown(at('t-search'), { key: 'ArrowDown' })
    fireEvent.keyDown(at('t-search'), { key: 'Enter', shiftKey: true })
    expect(props.onPick).toHaveBeenLastCalledWith({ tuning: 'by-ear', root: null })
    expect(gone('t-panel')).not.toBeNull()
    fireEvent.keyDown(at('t-search'), { key: 'ArrowDown' })
    fireEvent.keyDown(at('t-search'), { key: 'Enter' })
    expect(props.onPick).toHaveBeenLastCalledWith({ tuning: 'just', root: null })
    expect(gone('t-panel')).toBeNull()
  })

  it('sets a tuning on a root of its own, and changes the root of the one in use', () => {
    const { props, again } = shown()
    open()
    // Equal is the same from every note.
    expect(gone('t-root')).toBeNull()
    fireEvent.click(at('t-row-just'))
    const root = at('t-root') as HTMLSelectElement
    expect(root.selectedOptions[0].textContent).toBe('D, the key')
    fireEvent.change(root, { target: { value: '7' } })
    expect(at('tuning-key-0').textContent).toBe('0G')
    fireEvent.click(at('t-take'))
    expect(props.onPick).toHaveBeenLastCalledWith({ tuning: 'just', root: 7 })

    again({ picked: { tuning: 'just', root: 7 } })
    open()
    fireEvent.change(at('t-root'), { target: { value: '' } })
    expect(told('t-take')).toContain('Set it on D')
    fireEvent.click(at('t-take'))
    expect(props.onPick).toHaveBeenLastCalledWith({ tuning: 'just', root: null })
  })

  it('says that a tuning laid on a scale takes the piece there', () => {
    shown()
    open()
    fireEvent.click(at('t-row-rast'))
    // Rast lies on the major scale the piece is in.
    expect(gone('t-fine')).toBeNull()
    fireEvent.click(at('t-row-pelog'))
    expect(told('t-fine')).toContain('goes to its scale, minor')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('narrows to a kind, and finds by name, by kind and by what is said', () => {
    shown()
    open()
    fireEvent.click(at('t-kind-quarter-tones'))
    expect(rows()).toEqual(['rast', 'bayati', 'hijaz', 'saba', 'sikah', 'shur'])
    fireEvent.click(at('t-kind-quarter-tones'))
    expect(rows()).toHaveLength(KEY_TUNINGS.length)

    const search = (value: string) => fireEvent.change(at('t-search'), { target: { value } })
    search('sle')
    expect(rows()).toContain('slendro')
    expect(told('t-name')).toBe('Slendro')
    search('gamelan')
    expect(rows()).toEqual(expect.arrayContaining(['slendro', 'pelog']))
    expect(undescribedControls(document.body)).toEqual([])
    search('zzz')
    expect(told('t-empty')).toContain('zzz')
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('hearing a tuning before it is taken', () => {
  const ask = (heard: 'chord' | 'scale', tuning: 'just' | 'pelog') => ({ heard, tuning, root: 2, scale: 'major' }) as const

  it('plays a chord from a row, and a chord or a scale of the one in hand, and picks nothing', () => {
    const heard = hearing()
    const { props } = shown({ hearing: heard })
    open()
    fireEvent.click(at('t-play-just'))
    expect(heard.play).toHaveBeenLastCalledWith(ask('chord', 'just'), false)
    expect(told('t-name')).toBe('Just')
    fireEvent.click(at('t-hear-scale'))
    expect(heard.play).toHaveBeenLastCalledWith(ask('scale', 'just'), false)
    fireEvent.click(at('t-plain').querySelector('input') ?? at('t-plain'))
    fireEvent.click(at('t-hear-chord'))
    expect(heard.play).toHaveBeenLastCalledWith(ask('chord', 'just'), true)
    expect(props.onPick).not.toHaveBeenCalled()
  })

  it('has the one in hand ready before it is asked for', () => {
    const heard = hearing()
    shown({ hearing: heard })
    open()
    fireEvent.click(at('t-row-pelog'))
    act(() => vi.advanceTimersByTime(100))
    expect(heard.warm).toHaveBeenCalledWith(ask('chord', 'pelog'), false)
    expect(heard.warm).toHaveBeenCalledWith(ask('scale', 'pelog'), false)
  })

  it('lights each key as it sounds and says where it lies, and stops with a second press or as the list closes', () => {
    const heard = hearing()
    const { again } = shown({ hearing: heard })
    open()
    fireEvent.click(at('t-row-just'))
    const playing = { ...heard, playingId: tuningHeardId(ask('scale', 'just'), false) }
    again({ hearing: playing })
    const third = tuningSteps(ask('scale', 'just')).find(({ step, drone }) => step === 4 && !drone)!
    act(() => vi.advanceTimersByTime(third.atSec * 1000 + 5))
    expect(at('tuning-key-4').hasAttribute('data-lit')).toBe(true)
    // The low root goes on under it.
    expect(at('tuning-key-0').hasAttribute('data-lit')).toBe(true)
    expect(told('t-told')).toBe('F♯ lies 5/4 over D, −14 from Equal')
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(at('t-hear-scale'))
    expect(heard.stop).toHaveBeenCalledTimes(1)
    fireEvent.keyDown(at('t-search'), { key: 'Escape' })
    expect(heard.stop).toHaveBeenCalledTimes(2)
    expect(gone('t-panel')).toBeNull()
  })

  it('leaves alone what something else plays, as it closes', () => {
    const heard = hearing({ playingId: 'low-drone' })
    shown({ hearing: heard })
    open()
    fireEvent.keyDown(at('t-search'), { key: 'Escape' })
    expect(heard.stop).not.toHaveBeenCalled()
  })

  it('offers no plain tone where that is all it is heard on, and nothing to hear where nothing can be', () => {
    const { again } = shown({ hearing: hearing({ on: null }) })
    open()
    expect(gone('t-plain')).toBeNull()
    fireEvent.click(at('t-row-just'))
    expect(gone('t-hear-chord')).not.toBeNull()
    again({ hearing: null })
    expect(gone('t-hear-chord')).toBeNull()
    expect(gone('t-play-just')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('a tuning of one instrument alone', () => {
  const own = { of: 'Wool pad', picked: null, piece: { tuning: 'just', root: 9 } } as const

  it('follows the piece until it is given one, and says what that is', () => {
    const { props } = shown(own)
    expect(told('t')).toContain('As the piece')
    expect(at('t').hasAttribute('data-usual')).toBe(true)
    expect(infoText('t')).toContain('Just on A')
    open()
    expect(rows()[0]).toBe('follow')
    expect(told('t-name')).toBe('As the piece')
    // The picture is of what it follows, where that stands.
    expect(at('tuning-key-0').textContent).toBe('0A')
    expect(told('t-take')).toContain('Wool pad follows the piece')
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(at('t-row-rast'))
    expect((at('t-root') as HTMLSelectElement).selectedOptions[0].textContent).toBe('A, the piece')
    fireEvent.click(at('t-take'))
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith({ tuning: 'rast', root: null })
  })

  it('gives its own up from the top of the list, and says that the scale of the piece stays', () => {
    const { props } = shown({ ...own, picked: { tuning: 'pelog', root: 4 } })
    expect(told('t')).toContain('Pelog on E')
    open()
    expect(told('t-row-pelog')).toContain('on')
    expect(told('t-fine')).toContain('The scale of the piece stays as it is')
    fireEvent.click(at('t-row-follow'))
    expect(told('t-take')).toContain('Follow the piece')
    fireEvent.click(at('t-take'))
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith(null)
  })

  it('says as it was made of a sound whose recipe names a tuning', () => {
    shown({ ...own, madeIn: 'blue' })
    expect(told('t')).toContain('As it was made')
    expect(infoText('t')).toContain(KEY_TUNING_LABELS.blue)
    open()
    expect(told('t-says')).toContain('does not go along')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says that one from a preset goes with it', () => {
    shown({ ...own, picked: { tuning: 'blue', root: null }, fromPreset: true })
    expect(infoText('t')).toContain('came with its preset')
  })
})

describe('where it is chosen for one instrument', () => {
  const choice = { of: 'Felt piano', picked: null, piece: { tuning: 'just', root: 0 }, scale: { root: 0, scale: 'major' }, onPick: vi.fn(), hearing: null } as const

  it('says quietly of one that plays whole keys that it does, and only where a tuning is on', () => {
    const { container, rerender } = render(<OwnTuning choice={{ ...choice, tunes: 'whole-keys' }} testId="t" />)
    expect(told('t-note')).toBe('Plays whole keys')
    expect(infoText('t-note')).toContain('the key nearest its pitch')
    expect(undescribedControls(container)).toEqual([])
    rerender(<OwnTuning choice={{ ...choice, tunes: 'whole-keys', picked: { tuning: 'equal', root: null } }} testId="t" />)
    expect(gone('t-note')).toBeNull()
    rerender(<OwnTuning choice={{ ...choice, tunes: 'notes' }} testId="t" />)
    expect(gone('t-note')).toBeNull()
  })

  it('has nothing to choose for drums and for what has no notes', () => {
    for (const tunes of ['drums', 'none'] as const) {
      expect(render(<OwnTuning choice={{ ...choice, tunes }} testId="t" />).container.innerHTML).toBe('')
      expect(render(<TuningBlock choice={{ ...choice, tunes }} />).container.innerHTML).toBe('')
      cleanup()
    }
  })

  it('stands as a block in the chain of a painted sound, with the shape of the tuning it is in', () => {
    const { container, rerender } = render(<TuningBlock choice={choice} />)
    expect(within(at('device-tuning')).getByTestId('sound-tuning')).toBeDefined()
    expect(gone('tuning-mark')).not.toBeNull()
    expect(undescribedControls(container)).toEqual([])
    rerender(<TuningBlock choice={{ ...choice, piece: { tuning: 'equal', root: 0 } }} />)
    expect(gone('tuning-mark')).toBeNull()
  })
})
