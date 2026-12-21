// @vitest-environment jsdom
//
// Key Map and MIDI Map as a person meets them: what on the page can be given
// a key or a controller, how a key is given in the mode and what it does out
// of it, and the list that names every mapping. The last of them is on the
// real engine over the library's recording mocks: a knob of an effect is
// named by the device the arrangement holds, and the master's plate is one.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MidiDecoder, controlTargetKey, type ControlEvent, type ControlTarget } from '@kieranklaassen/live-mix'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { Knob, LiveMixProvider, findInfo } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { memoryStorage } from '@/agent/testing'
import { standInFor } from '@/agent/testing-engine'
import { MASTER_LIMITER, MASTER_REVERB, masterReverbOf } from '@/audio/arrangement-score'
import { KEY_MAP_STORAGE_KEY, createLiveControlSurface, liveControl } from '@/audio/live-controls'
import type { LiveEngine } from '@/audio/live-engine'
import EffectChain from '@/pages/live/effect-picker'
import { followHeldActions } from '@/pages/live/map-holds'
import MapOverlay from '@/pages/live/map-overlay'
import MapPanel, { mapHint } from '@/pages/live/map-panel'
import type { MidiLink } from '@/pages/live/midi-controls'
import {
  FREEZE_HOLD_ACTION,
  MAP_LABELS_STORAGE_KEY,
  fallbackTargetLabel,
  findMapSpots,
  mapSpotAt,
  mapTargetFor,
  mappableKeyCode,
  markerJumpAction,
  markerJumpNumber,
  markerMapTargets,
  readMapLabels,
  recordMapTargets,
  shortSourceLabel,
  uiAction,
  uiChordSwap,
  uiRecordMode,
  uiSoundWindow,
} from '@/pages/live/map-targets'
import { useMapping, type MappingModel } from '@/pages/live/use-mapping'
import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

const decoder = new MidiDecoder({ pair14Bit: false })
const pad = (note: number, velocity = 100): ControlEvent =>
  decoder.decode(Uint8Array.from([0x90, note, velocity]))[0]

/** A key going down on the page, as the shortcut listener hands it over. */
function press(code: string, init: KeyboardEventInit = {}): KeyboardEvent {
  const key = code.startsWith('Digit') ? code.slice(5) : code.startsWith('Key') ? code.slice(3).toLowerCase() : code
  return new KeyboardEvent('keydown', { code, key, bubbles: true, cancelable: true, ...init })
}

const action = (id: string): ControlTarget => ({ kind: 'action', id })

/** A piece of the page with one of everything map mode knows. */
function Page({ onLoop = () => {} }: { onLoop?: () => void }) {
  return (
    <div className="workstation-shell">
      <button type="button" data-testid="transport-loop" aria-label="Loop" onClick={onLoop}>
        Loop
      </button>
      <button type="button" data-testid="marker-set" data-map-target="marker.set" aria-label="Set a marker at the playhead">
        Set
      </button>
      <button type="button" data-testid="marker-2" data-map-target="marker.jump.2" aria-label="Marker 2, Bridge">
        Bridge
      </button>
      <section className="al-strip" aria-label="Rain strip" data-testid="mixer-strip-7">
        <div data-testid="mixer-strip-7-name">Rain</div>
        <div data-testid="mixer-strip-7-pan" />
        <button type="button" data-testid="mixer-strip-7-mute" aria-label="Mute Rain">
          M
        </button>
        <div data-testid="mixer-strip-7-fader" />
      </section>
      <section className="al-strip" aria-label="Keys strip" data-testid="mixer-strip-keys">
        <div data-testid="mixer-strip-keys-fader" />
      </section>
      <section className="al-strip" aria-label="Master strip" data-testid="mixer-strip-master">
        <div data-testid="mixer-strip-master-fader" />
        <button type="button" data-testid="mixer-strip-master-mute">
          M
        </button>
      </section>
      <div data-testid="master-gain" />
      <p data-testid="playhead-readout">0:04</p>
      <aside data-map-skip="">
        <button type="button" data-testid="map-done">
          Done
        </button>
      </aside>
      <button type="button" data-testid="save-disabled" disabled>
        Save
      </button>
    </div>
  )
}

describe('what can be mapped', () => {
  it('is what the page says a control is: an action by name, a strip’s parts, a button by its test id', () => {
    render(<Page />)
    const target = (testId: string) => mapTargetFor(screen.getByTestId(testId), null)
    expect(target('marker-set')).toEqual({ target: action('marker.set'), label: 'Set a marker at the playhead' })
    expect(target('marker-2')).toEqual({ target: action('marker.jump.2'), label: 'Marker 2, Bridge' })
    expect(target('transport-loop')).toEqual({ target: action('ui:transport-loop'), label: 'Loop' })
    expect(target('mixer-strip-7-fader')).toEqual({
      target: { kind: 'strip', track: 'brush-7', control: 'level' },
      label: 'Rain level',
    })
    expect(target('mixer-strip-7-pan')?.target).toEqual({ kind: 'strip', track: 'brush-7', control: 'pan' })
    expect(target('mixer-strip-7-mute')).toEqual({
      target: { kind: 'strip', track: 'brush-7', control: 'mute' },
      label: 'Rain mute',
    })
    expect(target('mixer-strip-keys-fader')?.target).toEqual({ kind: 'strip', track: 'synth', control: 'level' })
    expect(target('mixer-strip-master-fader')?.target).toEqual({ kind: 'master', control: 'level' })
    // The workstation's one fixed fader, by the test id it is drawn with: the Master strip's own level.
    expect(target('master-gain')).toEqual({ target: { kind: 'master', control: 'level' }, label: 'Master Gain' })
  })

  it('is the strip of a file of a local folder too, whose id is below zero', () => {
    render(
      <section className="al-strip" aria-label="Field strip" data-testid="mixer-strip--1">
        <div data-testid="mixer-strip--1-pan" />
        <button type="button" data-testid="mixer-strip--1-mute" aria-label="Mute Field">
          M
        </button>
        <div data-testid="mixer-strip--1-fader" />
      </section>,
    )
    const target = (testId: string) => mapTargetFor(screen.getByTestId(testId), null)
    expect(target('mixer-strip--1-fader')).toEqual({
      target: { kind: 'strip', track: 'brush--1', control: 'level' },
      label: 'Field level',
    })
    expect(target('mixer-strip--1-pan')?.target).toEqual({ kind: 'strip', track: 'brush--1', control: 'pan' })
    // A switch of the strip, as any other sound's is, and not a press of the button that draws it.
    expect(target('mixer-strip--1-mute')).toEqual({
      target: { kind: 'strip', track: 'brush--1', control: 'mute' },
      label: 'Field mute',
    })
  })

  it('is not a readout, a name, a part the master does not have, or map mode’s own controls', () => {
    render(<Page />)
    const target = (testId: string) => mapTargetFor(screen.getByTestId(testId), null)
    expect(target('playhead-readout')).toBeNull()
    expect(target('mixer-strip-7-name')).toBeNull()
    expect(target('mixer-strip-master-mute')).toBeNull()
    expect(target('map-done')).toBeNull()
  })

  it('finds each control once, and the control a press landed in', () => {
    const { container } = render(<Page />)
    const keys = findMapSpots(container, null).map((spot) => spot.key)
    expect(new Set(keys).size).toBe(keys.length)
    expect(keys).toContain('action:marker.jump.2')
    expect(keys).toContain('action:ui:transport-loop')
    expect(keys).toContain(controlTargetKey({ kind: 'strip', track: 'brush-7', control: 'mute' }))
    expect(keys).not.toContain('action:ui:map-done')
    expect(mapSpotAt(screen.getByTestId('mixer-strip-7-mute'), null)?.label).toBe('Rain mute')
    expect(mapSpotAt(screen.getByTestId('mixer-strip-7-name'), null)).toBeNull()
  })

  it('presses a button by its test id while it is there to be pressed', () => {
    const onLoop = vi.fn()
    const { unmount } = render(<Page onLoop={onLoop} />)
    uiAction('ui:transport-loop')?.()
    expect(onLoop).toHaveBeenCalledTimes(1)
    expect(uiAction('ui:save-disabled')).toBeUndefined()
    expect(uiAction('ui:nowhere')).toBeUndefined()
    expect(uiAction('marker.set')).toBeUndefined()
    unmount()
    expect(uiAction('ui:transport-loop')).toBeUndefined()
  })

  it('opens the folded bar for a key kept from when a button of its own did it, and folds none by it', () => {
    const onFold = vi.fn()
    const Fold = ({ open }: { open: boolean }) => <button type="button" data-testid="bar-fold" aria-expanded={open} onClick={onFold} />
    const { rerender } = render(<Fold open={false} />)
    uiAction('ui:bar-open')?.()
    expect(onFold).toHaveBeenCalledTimes(1)
    // The old button was there while the bar was folded alone.
    rerender(<Fold open />)
    expect(uiAction('ui:bar-open')).toBeUndefined()
    // By the name it has now the fold goes both ways.
    uiAction('ui:bar-fold')?.()
    expect(onFold).toHaveBeenCalledTimes(2)
  })

  it('is a pad that is held by the name it carries, and keeps its name while it reads what it is doing', () => {
    render(
      <button type="button" data-testid="freeze-hold" data-map-target={FREEZE_HOLD_ACTION}>
        Holding
      </button>,
    )
    expect(mapTargetFor(screen.getByTestId('freeze-hold'), null)).toEqual({
      target: action('freeze.hold'),
      label: 'Freeze hold',
    })
    // It is offered whatever the Record panel shows, and named so in a list that never saw the pad.
    expect(recordMapTargets()).toEqual([{ target: action('freeze.hold'), label: 'Freeze hold' }])
    expect(fallbackTargetLabel(action('freeze.hold'))).toBe('Freeze hold')
  })

  it('flips between the two of a choice of two: a press given to the picked one goes to the other', () => {
    const onPick = vi.fn()
    render(
      <>
        <div className="lm-choice">
          <button type="button" className="lm-choice__option" aria-pressed="true" data-testid="take-wet" onClick={() => onPick('wet')} />
          <button type="button" className="lm-choice__option" aria-pressed="false" data-testid="take-dry" onClick={() => onPick('dry')} />
        </div>
        <div className="lm-choice">
          <button type="button" className="lm-choice__option" aria-pressed="true" data-testid="one" onClick={() => onPick('one')} />
          <button type="button" className="lm-choice__option" aria-pressed="false" data-testid="two" onClick={() => onPick('two')} />
          <button type="button" className="lm-choice__option" aria-pressed="false" data-testid="three" onClick={() => onPick('three')} />
        </div>
      </>,
    )
    uiAction('ui:take-wet')?.()
    uiAction('ui:take-dry')?.()
    // Of three there is no other one: the press stays where it was given.
    uiAction('ui:one')?.()
    expect(onPick.mock.calls.map(([value]) => value)).toEqual(['dry', 'dry', 'one'])
  })

  it('reads the way of recording and the chord swap a stored action names', () => {
    expect(uiRecordMode('ui:record-mode-tape')).toBe('tape')
    expect(uiRecordMode('ui:record-back')).toBeNull()
    expect(uiChordSwap('ui:chord-cell-2-5')).toEqual({ slot: 2, degree: 5 })
    expect(uiChordSwap('ui:chord-2')).toBeNull()
  })

  it('reads the window a stored action of a sound\'s row names, now that the two cells are rows of its menu', () => {
    expect(uiSoundWindow('ui:sample-clean')).toBe('clean')
    expect(uiSoundWindow('ui:sample-pull')).toBe('pull')
    expect(uiSoundWindow('ui:sample-play')).toBeNull()
    expect(uiSoundWindow('sample-clean')).toBeNull()
  })

  it('names the markers by number, and whatever else by what it is', () => {
    expect(markerJumpAction(3)).toBe('marker.jump.3')
    expect(markerJumpNumber('marker.jump.3')).toBe(3)
    expect(markerJumpNumber('marker.jump.0')).toBeNull()
    expect(markerJumpNumber('marker.jump.99')).toBeNull()
    expect(markerJumpNumber('marker.set')).toBeNull()
    expect(markerMapTargets().map((item) => item.label)).toEqual([
      ...Array.from({ length: 9 }, (_, index) => `Marker ${index + 1}`),
      'Set marker',
      'Previous marker',
      'Next marker',
    ])
    expect(fallbackTargetLabel(action('marker.jump.12'))).toBe('Marker 12')
    expect(fallbackTargetLabel(action('marker.next'))).toBe('Next marker')
    expect(fallbackTargetLabel(action('ui:transport-loop'))).toBe('transport loop')
    expect(shortSourceLabel({ kind: 'key', code: 'Digit1' })).toBe('1')
    expect(shortSourceLabel({ kind: 'cc', channel: 1, controller: 21 })).toMatch(/21/)
  })

  it('takes a bare key for a mapping, and leaves the keys the app needs', () => {
    const bare = { metaKey: false, ctrlKey: false, altKey: false, shiftKey: false }
    expect(mappableKeyCode({ code: 'Digit1', ...bare })).toBe('Digit1')
    expect(mappableKeyCode({ code: 'KeyQ', ...bare })).toBe('KeyQ')
    expect(mappableKeyCode({ code: 'Space', ...bare })).toBe('Space')
    expect(mappableKeyCode({ code: 'Escape', ...bare })).toBeNull()
    expect(mappableKeyCode({ code: 'Delete', ...bare })).toBeNull()
    expect(mappableKeyCode({ code: 'ShiftLeft', ...bare })).toBeNull()
    expect(mappableKeyCode({ code: '', ...bare })).toBeNull()
    // A key's code starts with a capital: a word that does not is no key, whoever wrote it.
    expect(mappableKeyCode({ code: 'space', ...bare })).toBeNull()
    expect(mappableKeyCode({ code: 'constructor', ...bare })).toBeNull()
    for (const held of ['metaKey', 'ctrlKey', 'altKey', 'shiftKey'] as const) {
      expect(mappableKeyCode({ code: 'KeyK', ...bare, [held]: true })).toBeNull()
    }
  })
})

/** The two maps of a page, and what its actions did. */
function setup(options: { blocked?: boolean } = {}) {
  const storage = memoryStorage()
  const done: string[] = []
  const run = (id: string) => () => void done.push(id)
  const keys = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY, action: run })
  const midi = createLiveControlSurface(() => null, { storage, action: run })
  const hook = renderHook(
    ({ blocked }: { blocked: boolean }) => useMapping({ keys, midi, storage, blocked }),
    { initialProps: { blocked: options.blocked ?? false } },
  )
  return { storage, done, keys, midi, hook, model: () => hook.result.current }
}

const MARKER_2 = { target: action('marker.jump.2'), label: 'Bridge' }
const LOOP = { target: action('ui:transport-loop'), label: 'Loop' }

describe('Key Map mode', () => {
  it('gives the next key pressed to the control that was picked', () => {
    const { model, keys, storage } = setup()
    act(() => model().toggle('key'))
    expect(model().mode).toBe('key')
    // With nothing picked a key is nobody's yet.
    expect(model().takeKey(press('Digit2'))).toBe(false)
    act(() => model().select(MARKER_2))
    let taken = false
    act(() => {
      taken = model().takeKey(press('Digit2'))
    })
    expect(taken).toBe(true)
    expect(keys.table).toHaveLength(1)
    expect(keys.table[0]).toMatchObject({ source: { kind: 'key', code: 'Digit2' }, target: MARKER_2.target })
    expect(model().keyTable).toHaveLength(1)
    expect(model().labelFor(MARKER_2.target)).toBe('Bridge')
    // The name is kept for the list of a later visit, when the marker may not be on the page.
    expect(readMapLabels(storage)).toEqual({ 'action:marker.jump.2': 'Bridge' })
    expect(storage.getItem(MAP_LABELS_STORAGE_KEY)).toContain('Bridge')
  })

  it('names a control as another tab of the app named it, once that tab has written the name', () => {
    const storage = memoryStorage()
    const tab = () => {
      const keys = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY })
      const midi = createLiveControlSurface(() => null, { storage })
      return renderHook(() => useMapping({ keys, midi, storage, blocked: false }))
    }
    const here = tab()
    const there = tab()
    act(() => there.result.current.map('key', { kind: 'key', code: 'Digit2' }, MARKER_2))
    // The browser tells every other tab of a write to storage.
    act(() => void window.dispatchEvent(new StorageEvent('storage', { key: MAP_LABELS_STORAGE_KEY })))
    expect(here.result.current.labelFor(MARKER_2.target)).toBe('Bridge')
    // And a name given here is written with that one, not over it.
    act(() => here.result.current.map('key', { kind: 'key', code: 'Digit3' }, LOOP))
    expect(readMapLabels(storage)).toEqual({ 'action:marker.jump.2': 'Bridge', 'action:ui:transport-loop': 'Loop' })
    // A write of anything else is not read as names.
    storage.removeItem(MAP_LABELS_STORAGE_KEY)
    act(() => void window.dispatchEvent(new StorageEvent('storage', { key: 'ambient-live.made' })))
    expect(here.result.current.labelFor(MARKER_2.target)).toBe('Bridge')
    // Everything cleared: the names went with it.
    act(() => void window.dispatchEvent(new StorageEvent('storage', { key: null })))
    expect(here.result.current.labelFor(MARKER_2.target)).toBe('Marker 2')
  })

  it('takes the keys from a field that had them when a control is picked, so the key is the control\'s and is not typed', () => {
    const { model, keys } = setup()
    const field = document.createElement('input')
    document.body.append(field)
    try {
      act(() => model().toggle('key'))
      // A field clicked in the mode has the keys, and the click that picks a control does not move them: the box keeps the press.
      field.focus()
      expect(document.activeElement).toBe(field)
      act(() => model().select(LOOP))
      // The key goes where the keys are, as in a browser.
      const event = press('KeyQ')
      ;(document.activeElement ?? document.body).dispatchEvent(event)
      let taken = false
      act(() => {
        taken = model().takeKey(event)
      })
      expect(taken).toBe(true)
      expect(keys.table).toHaveLength(1)
      expect(keys.table[0]).toMatchObject({ source: { kind: 'key', code: 'KeyQ' }, target: LOOP.target })
    } finally {
      field.remove()
    }
  })

  it('does not do what a mapped key does while the mode is on', () => {
    const { model, done } = setup()
    act(() => model().toggle('key'))
    act(() => model().select(MARKER_2))
    act(() => void model().takeKey(press('Digit2')))
    act(() => model().select(null))
    expect(model().takeKey(press('Digit2'))).toBe(false)
    expect(done).toEqual([])
  })

  it('leaves a press with a modifier to the shortcuts, so Mod+Shift+K still leaves the mode', () => {
    const { model, keys } = setup()
    act(() => model().toggle('key'))
    act(() => model().select(LOOP))
    expect(model().takeKey(press('KeyK', { ctrlKey: true, shiftKey: true }))).toBe(false)
    expect(model().takeKey(press('KeyK', { metaKey: true, shiftKey: true }))).toBe(false)
    expect(keys.table).toEqual([])
  })

  it('takes the key away with Delete, and leaves with Esc', () => {
    const { model, keys } = setup()
    act(() => model().toggle('key'))
    act(() => model().select(LOOP))
    act(() => void model().takeKey(press('KeyQ')))
    expect(keys.table).toHaveLength(1)
    act(() => void model().takeKey(press('Delete')))
    expect(keys.table).toEqual([])
    let taken = false
    act(() => {
      taken = model().takeKey(press('Escape'))
    })
    expect(taken).toBe(true)
    expect(model().mode).toBeNull()
    expect(model().selected).toBeNull()
  })

  it('gives the digits to the markers in one go', () => {
    const { model, keys, done } = setup()
    act(() => model().mapDigitsToMarkers())
    expect(keys.table.map((mapping) => [mapping.source, mapping.target])).toEqual(
      Array.from({ length: 9 }, (_, index) => [
        { kind: 'key', code: `Digit${index + 1}` },
        action(`marker.jump.${index + 1}`),
      ]),
    )
    act(() => void model().takeKey(press('Digit7')))
    expect(done).toEqual(['marker.jump.7'])
  })
})

describe('a mapped key, out of the mode', () => {
  function mapped() {
    const made = setup()
    act(() => made.model().map('key', { kind: 'key', code: 'Digit2' }, MARKER_2))
    return made
  }

  it('does what it was given and is nobody else’s', () => {
    const { model, done } = mapped()
    expect(model().takeKey(press('Digit2'))).toBe(true)
    expect(done).toEqual(['marker.jump.2'])
    // A key nobody mapped is still a shortcut or a note.
    expect(model().takeKey(press('Digit3'))).toBe(false)
  })

  it('does it once however long it is held', () => {
    const { model, done } = mapped()
    model().takeKey(press('Digit2'))
    expect(model().takeKey(press('Digit2', { repeat: true }))).toBe(true)
    expect(done).toEqual(['marker.jump.2'])
  })

  it('is a shortcut still with a modifier held', () => {
    const { model, done } = mapped()
    expect(model().takeKey(press('Digit2', { shiftKey: true }))).toBe(false)
    expect(model().takeKey(press('Digit2', { metaKey: true }))).toBe(false)
    expect(done).toEqual([])
  })

  it('is typed, not done, in a text field', () => {
    const { model, done } = mapped()
    const field = document.createElement('input')
    document.body.append(field)
    const event = press('Digit2')
    Object.defineProperty(event, 'target', { value: field })
    expect(model().takeKey(event)).toBe(false)
    expect(done).toEqual([])
    field.remove()
  })

  it('waits while a sheet or a dialog is open', () => {
    const { model, done, hook } = mapped()
    hook.rerender({ blocked: true })
    expect(model().takeKey(press('Digit2'))).toBe(false)
    hook.rerender({ blocked: false })
    expect(model().takeKey(press('Digit2'))).toBe(true)
    expect(done).toEqual(['marker.jump.2'])
  })

  it('leaves Esc and the keys to a sheet that is open over the mode', () => {
    const { model, keys, hook } = setup()
    act(() => model().toggle('key'))
    act(() => model().select(MARKER_2))
    // The settings, or the sheet of keys, opened over the map: Esc closes that, and a letter is not a mapping.
    hook.rerender({ blocked: true })
    expect(model().takeKey(press('Escape'))).toBe(false)
    expect(model().mode).toBe('key')
    expect(model().takeKey(press('Digit2'))).toBe(false)
    expect(keys.table).toHaveLength(0)
    hook.rerender({ blocked: false })
    let taken = false
    act(() => {
      taken = model().takeKey(press('Escape'))
    })
    expect(taken).toBe(true)
    expect(model().mode).toBeNull()
  })

  it('says to its surface that it came up, which is how a button it holds down is let go', () => {
    const { model, keys } = mapped()
    const heard: ControlEvent[] = []
    keys.onChange((change) => {
      if (change.type === 'event') heard.push(change.event)
    })
    const lift = (code: string, init: KeyboardEventInit = {}) =>
      act(() => model().liftKey(new KeyboardEvent('keyup', { code, bubbles: true, ...init })))
    act(() => void model().takeKey(press('Digit2')))
    lift('Digit2')
    expect(heard.map((event) => event.kind === 'trigger' && event.on)).toEqual([true, false])
    // With Shift gone down meanwhile it is the same key coming up; a key nobody mapped says nothing.
    lift('Digit2', { shiftKey: true })
    lift('Digit3')
    expect(heard).toHaveLength(3)
  })

  it('holds a held button down for as long as it is down, and lets it go as it comes up', () => {
    const made = setup()
    const freeze: string[] = []
    followHeldActions([made.midi, made.keys], (id) =>
      id === FREEZE_HOLD_ACTION ? { press: () => {}, release: () => void freeze.push('up') } : undefined,
    )
    act(() => made.model().map('key', { kind: 'key', code: 'KeyF' }, { target: action(FREEZE_HOLD_ACTION), label: 'Freeze hold' }))
    act(() => void made.model().takeKey(press('KeyF')))
    act(() => void made.model().takeKey(press('KeyF', { repeat: true })))
    expect(made.done).toEqual(['freeze.hold'])
    expect(freeze).toEqual([])
    act(() => made.model().liftKey(new KeyboardEvent('keyup', { code: 'KeyF', bubbles: true })))
    expect(freeze).toEqual(['up'])
  })

  it('is its shortcut again once the mapping is removed', () => {
    const { model } = mapped()
    act(() => model().unmap('key', MARKER_2.target))
    expect(model().takeKey(press('Digit2'))).toBe(false)
    act(() => model().map('key', { kind: 'key', code: 'Digit2' }, MARKER_2))
    act(() => model().clear('key'))
    expect(model().takeKey(press('Digit2'))).toBe(false)
  })
})

describe('MIDI Map mode', () => {
  it('gives the next thing moved on the controller to the control that was picked', () => {
    const { model, midi, keys, done } = setup()
    act(() => model().toggle('midi'))
    expect(model().waiting).toBe(false)
    act(() => model().select(MARKER_2))
    expect(model().waiting).toBe(true)
    act(() => void midi.handle(pad(36)))
    expect(model().waiting).toBe(false)
    expect(model().midiTable).toHaveLength(1)
    expect(model().midiTable[0]).toMatchObject({ source: { kind: 'note', note: 36 }, target: MARKER_2.target })
    expect(keys.table).toEqual([])
    // The pad that was learned from was not also the jump.
    expect(done).toEqual([])
    act(() => void midi.handle(pad(36)))
    expect(done).toEqual(['marker.jump.2'])
  })

  it('does not give a key of the computer keyboard to a control', () => {
    const { model, keys, midi } = setup()
    act(() => model().toggle('midi'))
    act(() => model().select(LOOP))
    expect(model().takeKey(press('KeyQ'))).toBe(false)
    expect(keys.table).toEqual([])
    expect(midi.table).toEqual([])
  })

  it('takes the controller away with Delete and goes on waiting for another', () => {
    const { model, midi } = setup()
    act(() => model().toggle('midi'))
    act(() => model().select(LOOP))
    act(() => void midi.handle(pad(40)))
    expect(midi.table).toHaveLength(1)
    act(() => void model().takeKey(press('Backspace')))
    expect(midi.table).toEqual([])
    expect(model().waiting).toBe(true)
  })

  it('goes on waiting too when the picked control’s controller is taken off in the list, by its × or by Clear all', () => {
    const { model, midi } = setup()
    act(() => model().toggle('midi'))
    act(() => model().select(LOOP))
    act(() => void midi.handle(pad(40)))
    expect(model().waiting).toBe(false)
    // The × of its row: the control is still the picked one, with nothing, so it waits as after Delete.
    act(() => model().unmap('midi', LOOP.target))
    expect(midi.table).toEqual([])
    expect(model().waiting).toBe(true)
    act(() => void midi.handle(pad(41)))
    expect(midi.table).toMatchObject([{ source: { kind: 'note', note: 41 }, target: LOOP.target }])
    expect(model().waiting).toBe(false)
    act(() => model().clear('midi'))
    expect(model().waiting).toBe(true)
    // Another control's mapping taken off leaves the picked one as it is: mapped, and not waiting.
    act(() => void midi.handle(pad(42)))
    act(() => model().map('midi', { kind: 'cc', channel: 1, controller: 21 }, MARKER_2))
    act(() => model().unmap('midi', MARKER_2.target))
    expect(model().waiting).toBe(false)
    // And out of the mode nothing waits.
    act(() => model().leave())
    act(() => model().clear('midi'))
    expect(model().waiting).toBe(false)
  })

  it('stops waiting when the mode is left, or the other mode is entered', () => {
    const { model, midi } = setup()
    act(() => model().toggle('midi'))
    act(() => model().select(LOOP))
    act(() => model().toggle('midi'))
    expect(model().mode).toBeNull()
    act(() => void midi.handle(pad(40)))
    expect(midi.table).toEqual([])
    act(() => model().enter('midi'))
    act(() => model().select(LOOP))
    act(() => model().enter('key'))
    expect(model().mode).toBe('key')
    expect(model().selected).toBeNull()
    act(() => void midi.handle(pad(40)))
    expect(midi.table).toEqual([])
  })
})

describe('the list of mappings', () => {
  const surfaces = () => {
    const storage = memoryStorage()
    return {
      storage,
      keys: createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY }),
      midi: createLiveControlSurface(() => null, { storage }),
    }
  }
  let current = surfaces()
  /** The list over the two maps of `current`, with how MIDI stands. */
  function Panel({ kind, midi }: { kind: 'key' | 'midi'; midi?: MidiLink }) {
    return <MapPanel model={useMapping({ ...current, blocked: false })} kind={kind} midi={midi} />
  }

  it('says what to do next', () => {
    expect(mapHint('key', null, false)).toMatch(/Click a control, then press the key/)
    expect(mapHint('key', 'Loop', false)).toMatch(/^Loop: press a key/)
    expect(mapHint('midi', null, false)).toMatch(/move a knob or fader or hit a pad/)
    expect(mapHint('midi', 'Loop', true)).toMatch(/^Loop: move a knob/)
    expect(mapHint('midi', 'Loop', false)).toMatch(/^Loop: mapped/)
    // Delete is named only where there is something to take away.
    expect(mapHint('key', 'Loop', false, true)).toBe('Loop: press a key. Delete takes its key away.')
    expect(mapHint('key', 'Loop', false, false)).toBe('Loop: press a key.')
    expect(mapHint('midi', 'Loop', true, false)).toBe('Loop: move a knob or fader, or hit a pad.')
  })

  it.each(['key', 'midi'] as const)('has Done at its foot, last of all, where no line that opens under the top bar lies over it (%s)', (kind) => {
    current = surfaces()
    render(<Panel kind={kind} />)
    const buttons = screen.getByTestId('map-panel').querySelectorAll('button')
    expect(buttons[buttons.length - 1]).toBe(screen.getByTestId('map-done'))
    expect(screen.getByTestId('map-done').parentElement).toBe(screen.getByTestId('map-clear').parentElement)
  })

  it('offers the markers before there is one, and gives them the digits at a click', () => {
    current = surfaces()
    render(<Panel kind="key" />)
    expect(screen.getByTestId('map-panel').getAttribute('data-map-kind')).toBe('key')
    const rows = () => screen.getAllByTestId('map-row')
    expect(rows()).toHaveLength(12)
    expect(screen.getByTestId('map-count').textContent).toBe('0')
    expect(screen.getByTestId('map-empty')).toBeTruthy()
    fireEvent.click(screen.getByTestId('map-digits-to-markers'))
    expect(current.keys.table).toHaveLength(9)
    expect(screen.getByTestId('map-count').textContent).toBe('9')
    expect(rows()[2].textContent).toContain('Marker 3')
    expect(rows()[2].querySelector('[data-testid="map-row-source"]')?.textContent).toBe('3')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('marks the row that waits for its key in a way of its own, and a row with nothing in another', () => {
    current = surfaces()
    render(<Panel kind="key" />)
    const [first, second] = screen.getAllByTestId('map-row')
    const mark = (row: HTMLElement) => row.querySelector<HTMLElement>('[data-testid="map-row-source"]')!
    fireEvent.click(first.querySelector('[data-testid="map-row-pick"]')!)
    expect(mark(first).textContent).toBe('…')
    // The sheet draws each by what it says here (`.al-map__source` in panels.css).
    expect(mark(first).dataset.stands).toBe('waiting')
    expect(mark(second).textContent).toBe('')
    expect(mark(second).dataset.stands).toBe('none')
  })

  it('picks a row, lists what else is mapped, and takes a mapping off or all of them', () => {
    current = surfaces()
    current.keys.map({ source: { kind: 'key', code: 'KeyQ' }, target: action('ui:transport-loop') })
    current.keys.map({ source: { kind: 'key', code: 'Digit1' }, target: action('marker.jump.1') })
    render(<Panel kind="key" />)
    const others = screen.getByTestId('map-mapped').querySelectorAll('[data-testid="map-row"]')
    expect(others).toHaveLength(1)
    expect(others[0].textContent).toContain('transport loop')
    expect(others[0].querySelector('[data-testid="map-row-source"]')?.textContent).toBe('Q')
    fireEvent.click(others[0].querySelector('[data-testid="map-row-pick"]')!)
    expect(screen.getByTestId('map-hint').textContent).toContain('transport loop: press a key')
    // The Clear cell counts what it takes off, and one is not "all 1".
    const clears = () => findInfo(screen.getByTestId('map-clear'), document.body)?.entry.text
    expect(clears()).toBe('Removes all 2 key mappings. Every key is its shortcut and its note again.')
    fireEvent.click(others[0].querySelector('[data-testid="map-row-unmap"]')!)
    expect(current.keys.table).toHaveLength(1)
    expect(clears()).toBe('Removes the one key mapping. Every key is its shortcut and its note again.')
    fireEvent.click(screen.getByTestId('map-clear'))
    expect(current.keys.table).toEqual([])
    expect((screen.getByTestId('map-clear') as HTMLButtonElement).disabled).toBe(true)
  })

  it.each([
    ['off', 'No controller connected.', 'Connect MIDI'],
    ['refused', 'The browser refused MIDI.Allow it for this page in the settings of the browser, then connect again.', 'Connect MIDI'],
    ['unheard', 'No controller is listened to.', 'Listen to all'],
  ] as const)('says one thing while no controller can be moved, and has the one button that mends it (%s)', (state, says, does) => {
    current = surfaces()
    const connect = vi.fn()
    render(<Panel kind="midi" midi={{ state, connect }} />)
    expect(screen.getByTestId('map-hint').textContent).toBe(says)
    const button = screen.getByTestId('map-connect') as HTMLButtonElement
    expect(button.textContent).toBe(does)
    fireEvent.click(button)
    expect(connect).toHaveBeenCalledTimes(1)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it.each([
    ['held', 'No controller connected.', 'Connect MIDI'],
    ['asking', 'No controller connected.', 'Connecting…'],
  ] as const)('holds the button while it can do nothing (%s)', (state, says, does) => {
    current = surfaces()
    render(<Panel kind="midi" midi={{ state, connect: vi.fn() }} />)
    expect(screen.getByTestId('map-hint').textContent).toBe(says)
    const button = screen.getByTestId('map-connect') as HTMLButtonElement
    expect([button.textContent, button.disabled]).toEqual([does, true])
    expect(undescribedControls(document.body)).toEqual([])
  })

  it.each([
    ['none', 'No MIDI in this browser.The desktop app has it. What is mapped stays.'],
    ['empty', 'No controller found.One is ready as soon as it is plugged in.'],
  ] as const)('has no button where a press mends nothing (%s)', (state, says) => {
    current = surfaces()
    render(<Panel kind="midi" midi={{ state, connect: vi.fn() }} />)
    expect(screen.getByTestId('map-hint').textContent).toBe(says)
    expect(screen.queryByTestId('map-connect')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says what to do with the controller once one is listened to, and nothing of MIDI in Key Map', () => {
    current = surfaces()
    const { rerender } = render(<Panel kind="midi" midi={{ state: 'on', connect: vi.fn() }} />)
    expect(screen.getByTestId('map-hint').textContent).toContain(mapHint('midi', null, false))
    expect(screen.queryByTestId('map-connect')).toBeNull()
    rerender(<Panel kind="key" midi={{ state: 'off', connect: vi.fn() }} />)
    expect(screen.getByTestId('map-hint').textContent).toContain(mapHint('key', null, false))
    expect(screen.queryByTestId('map-connect')).toBeNull()
  })

  it('has no digits cell in MIDI Map, and shows the controllers', () => {
    current = surfaces()
    current.midi.map({ source: { kind: 'cc', channel: 1, controller: 21 }, target: action('marker.next') })
    render(<Panel kind="midi" />)
    expect(findInfo(screen.getByTestId('map-clear'), document.body)?.entry.text).toBe(
      'Removes the one MIDI mapping. The pads play notes again.',
    )
    expect(screen.queryByTestId('map-digits-to-markers')).toBeNull()
    const next = screen.getAllByTestId('map-row').find((row) => row.textContent?.includes('Next marker'))
    expect(next?.querySelector('[data-testid="map-row-source"]')?.textContent).toMatch(/21/)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('the boxes over the page', () => {
  it('keeps a press from the control it lands on and picks the control instead', () => {
    const onLoop = vi.fn()
    const onSelect = vi.fn()
    render(
      <>
        <Page onLoop={onLoop} />
        <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={onSelect} />
      </>,
    )
    fireEvent.click(screen.getByTestId('transport-loop'))
    expect(onLoop).not.toHaveBeenCalled()
    expect(onSelect).toHaveBeenCalledTimes(1)
    expect(onSelect.mock.calls[0][0]).toMatchObject({ target: action('ui:transport-loop'), label: 'Loop' })
    // Shift and a click works the control as usual.
    fireEvent.click(screen.getByTestId('transport-loop'), { shiftKey: true })
    expect(onLoop).toHaveBeenCalledTimes(1)
    expect(onSelect).toHaveBeenCalledTimes(1)
    // What is not a control is left alone, and so are the mode's own buttons.
    fireEvent.click(screen.getByTestId('playhead-readout'))
    fireEvent.click(screen.getByTestId('map-done'))
    expect(onSelect).toHaveBeenCalledTimes(1)
  })

  it('boxes and picks only what it is told to: a knob for the voice, with the buttons working as they do', () => {
    const onLoop = vi.fn()
    const onSelect = vi.fn()
    render(
      <>
        <Page onLoop={onLoop} />
        <MapOverlay
          kind="voice"
          only={(target) => target.kind !== 'action' && !(target.kind === 'strip' && target.control === 'mute')}
          table={[]}
          selectedKey={null}
          waiting={false}
          live={null}
          onSelect={onSelect}
        />
      </>,
    )
    expect(screen.getByTestId('map-overlay').getAttribute('data-map-kind')).toBe('voice')
    // A button is no knob: its press is its own.
    fireEvent.click(screen.getByTestId('transport-loop'))
    expect(onLoop).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('mixer-strip-7-mute'))
    expect(onSelect).not.toHaveBeenCalled()
    // A fader is picked, and is not worked by the press that picks it.
    fireEvent.click(screen.getByTestId('mixer-strip-7-fader'))
    expect(onSelect).toHaveBeenCalledTimes(1)
    expect(onSelect.mock.calls[0][0]).toMatchObject({ target: { kind: 'strip', track: 'brush-7', control: 'level' }, label: 'Rain level' })
  })

  it('tells the key on the corner of a box how far from the top of the window it is, so it never stands out of it', () => {
    const rect = vi.spyOn(Element.prototype, 'getBoundingClientRect').mockReturnValue(new DOMRect(300, 7, 66, 26))
    // jsdom lays nothing out, so it is told what lies there: Loop, which is then in sight.
    document.elementFromPoint = () => screen.getByTestId('transport-loop')
    try {
      const { container } = render(
        <>
          <Page onLoop={vi.fn()} />
          <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={vi.fn()} />
        </>,
      )
      const box = container.querySelector<HTMLElement>('[data-map-label="Loop"]')
      expect(box?.style.top).toBe('7px')
      expect(box?.style.getPropertyValue('--al-box-top')).toBe('7px')
    } finally {
      rect.mockRestore()
      Reflect.deleteProperty(document, 'elementFromPoint')
    }
  })

  it('holds the key inside the corner of a strip’s pan and its upright fader, and of nothing that has words there', () => {
    // As the page draws them: how high each of them is.
    const high = { 'mixer-strip-7-pan': 28, 'mixer-strip-7-mute': 24, 'mixer-strip-7-fader': 157, 'mixer-strip-mic-fader': 24, energy: 66, 'chord-1': 132 }
    const rect = vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
      return new DOMRect(300, 100, 66, high[this.getAttribute('data-testid') as keyof typeof high] ?? 0)
    })
    document.elementFromPoint = () => document.body
    try {
      const { container } = render(
        <div className="workstation-shell">
          <div data-testid="mixer-strip-7-pan" />
          <button type="button" data-testid="mixer-strip-7-mute" />
          <div data-testid="mixer-strip-7-fader" />
          {/* One that lies flat has its figure in that corner. */}
          <div data-testid="mixer-strip-mic-fader" />
          {/* A dial of the perform deck has its name over it, and a chord's card its length: both are taller than any cell. */}
          <div data-testid="energy" data-map-macro="perform.energy" />
          <button type="button" data-testid="chord-1" />
          <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={vi.fn()} />
        </div>,
      )
      const boxes = [...container.querySelectorAll<HTMLElement>('.al-map-box')]
      expect(boxes).toHaveLength(Object.keys(high).length)
      const holding = boxes.filter((box) => box.hasAttribute('data-holds')).map((box) => [box.style.height, box.dataset.holds])
      expect(holding).toEqual([
        ['28px', 'wide'],
        ['157px', 'wide'],
      ])
    } finally {
      rect.mockRestore()
      Reflect.deleteProperty(document, 'elementFromPoint')
    }
  })

  it('knows a pan that is its dial alone, whose key stands at the dial’s side', () => {
    const rect = vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(() => new DOMRect(300, 100, 28, 28))
    document.elementFromPoint = () => document.body
    try {
      const { container } = render(
        <div className="workstation-shell">
          <div data-testid="mixer-strip-7-pan" />
          <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={vi.fn()} />
        </div>,
      )
      expect(container.querySelector<HTMLElement>('.al-map-box')?.dataset.holds).toBe('dial')
    } finally {
      rect.mockRestore()
      Reflect.deleteProperty(document, 'elementFromPoint')
    }
  })

  it('writes Vowel or Loudness in the box of a knob the voice moves', () => {
    expect(shortSourceLabel({ kind: 'osc', address: '/voice/vowel', arg: 0 })).toBe('Vowel')
    expect(shortSourceLabel({ kind: 'osc', address: '/voice/loudness', arg: 0 })).toBe('Loudness')
  })

  it('leaves a finger to the browser, so its tap still ends in the click that picks and its drag still scrolls', () => {
    const onLoop = vi.fn()
    const onSelect = vi.fn()
    render(
      <>
        <Page onLoop={onLoop} />
        <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={onSelect} />
      </>,
    )
    const loop = screen.getByTestId('transport-loop')
    const heard = vi.fn()
    for (const type of ['touchstart', 'touchend', 'pointerdown', 'mousedown']) loop.addEventListener(type, heard)
    // `fireEvent` answers false when the event was cancelled. A touch that is
    // cancelled where it starts has no click at its end, and scrolls nothing.
    expect(fireEvent.touchStart(loop)).toBe(true)
    expect(fireEvent.touchEnd(loop)).toBe(true)
    // A mouse's press is cancelled: the control is not focused, nothing is dragged.
    expect(fireEvent.pointerDown(loop)).toBe(false)
    expect(fireEvent.mouseDown(loop)).toBe(false)
    // None of it reaches the control, and none of it picks: the click does.
    expect(heard).not.toHaveBeenCalled()
    expect(onSelect).not.toHaveBeenCalled()
    fireEvent.click(loop)
    expect(onSelect).toHaveBeenCalledTimes(1)
    expect(onSelect.mock.calls[0][0]).toMatchObject({ target: action('ui:transport-loop') })
    expect(onLoop).not.toHaveBeenCalled()
    // With Shift held, a finger's press reaches the control as a mouse's does.
    fireEvent.touchStart(loop, { shiftKey: true })
    expect(heard).toHaveBeenCalledTimes(1)
  })

  it('leaves the end of a press to the control that had its start: one that was down before the mode, or went down with Shift', () => {
    const onSelect = vi.fn()
    const { rerender } = render(<Page />)
    const fader = screen.getByTestId('mixer-strip-7-fader')
    const ended = vi.fn()
    for (const type of ['pointerup', 'mouseup']) fader.addEventListener(type, ended)
    // A fader is being dragged, and the mode comes on by its key.
    rerender(
      <>
        <Page />
        <MapOverlay kind="midi" table={[]} selectedKey={null} waiting={false} live={null} onSelect={onSelect} />
      </>,
    )
    // The release is the fader's: kept from it, the fader would go on following the pointer with no button down.
    expect(fireEvent.pointerUp(fader, { pointerId: 1 })).toBe(true)
    expect(fireEvent.mouseUp(fader)).toBe(true)
    expect(ended).toHaveBeenCalledTimes(2)
    // A press that goes down in the mode is the mode's from its start to its end.
    fireEvent.pointerDown(fader, { pointerId: 1 })
    fireEvent.mouseDown(fader)
    expect(fireEvent.pointerUp(fader, { pointerId: 1 })).toBe(false)
    expect(fireEvent.mouseUp(fader)).toBe(false)
    expect(ended).toHaveBeenCalledTimes(2)
    // Shift works the control as usual, to the end of the press: Shift may come up before the button does.
    fireEvent.pointerDown(fader, { pointerId: 1, shiftKey: true })
    fireEvent.mouseDown(fader, { shiftKey: true })
    expect(fireEvent.pointerUp(fader, { pointerId: 1 })).toBe(true)
    expect(fireEvent.mouseUp(fader)).toBe(true)
    expect(ended).toHaveBeenCalledTimes(4)
    expect(onSelect).not.toHaveBeenCalled()
  })

  // The kit's knob of two places (an effect's switch) is switched by a press, and by Return with the keys
  // on it. In a map mode both are the mode's, as a press on a button is.
  it('picks a switch on a press and on Return and leaves it where it stands; Shift and a press switches it', () => {
    const onSelect = vi.fn()
    const onChange = vi.fn()
    render(
      <>
        <div className="workstation-shell">
          <div data-map-macro="lamp" aria-label="Lamp switch">
            <Knob label="Lamp" value={0} defaultValue={0} min={0} max={1} step={1} wholeSteps onChange={onChange} />
          </div>
        </div>
        <MapOverlay kind="midi" table={[]} selectedKey={null} waiting={false} live={null} onSelect={onSelect} />
      </>,
    )
    const knob = screen.getByRole('slider', { name: 'Lamp' })
    const pressed = (init: { shiftKey?: boolean } = {}) => {
      const at = { pointerId: 1, button: 0, clientX: 20, clientY: 20, ...init }
      fireEvent.pointerDown(knob, at)
      fireEvent.pointerUp(knob, at)
      fireEvent.click(knob, { ...at, detail: 1 })
    }
    pressed()
    expect(onChange).not.toHaveBeenCalled()
    expect(onSelect).toHaveBeenCalledTimes(1)
    expect(onSelect.mock.calls[0][0]).toMatchObject({ target: { kind: 'macro', macro: 'lamp' }, label: 'Lamp switch' })
    // Return: the knob leaves the switching to the click the browser makes of the key, and that click is the mode's.
    knob.focus()
    fireEvent.keyDown(knob, { key: 'Enter', code: 'Enter' })
    fireEvent.click(knob, { detail: 0 })
    expect(onChange).not.toHaveBeenCalled()
    expect(onSelect).toHaveBeenCalledTimes(2)
    // Shift and a press works the control as usual, and for a switch that is going over.
    pressed({ shiftKey: true })
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenLastCalledWith(1)
    expect(onSelect).toHaveBeenCalledTimes(2)
  })

  // The two ways a switch could be left half pressed by a mode: a press that was down when the mode came
  // on, and Return in the mode, of which the knob heard the key and never the click.
  it('leaves a switch its own press that was down when the mode came on, and no Return to act on after the mode', () => {
    const onSelect = vi.fn()
    const onChange = vi.fn()
    const Switch = () => (
      <div className="workstation-shell">
        <div data-map-macro="lamp" aria-label="Lamp switch">
          <Knob label="Lamp" value={0} defaultValue={0} min={0} max={1} step={1} wholeSteps onChange={onChange} />
        </div>
      </div>
    )
    const overlay = <MapOverlay kind="midi" table={[]} selectedKey={null} waiting={false} live={null} onSelect={onSelect} />
    const { rerender } = render(<Switch />)
    const knob = screen.getByRole('slider', { name: 'Lamp' })
    // Away from where the test before pressed: a press at that place so soon after would be taken for its second.
    const at = { pointerId: 1, button: 0, clientX: 200, clientY: 120 }
    // The press goes down, and the mode comes on by its key under it.
    fireEvent.pointerDown(knob, at)
    rerender(
      <>
        <Switch />
        {overlay}
      </>,
    )
    // Its end is the switch's, as a fader's is: it goes over once. The click the press ends in picks it.
    fireEvent.pointerUp(knob, at)
    fireEvent.click(knob, { ...at, detail: 1 })
    expect(onChange.mock.calls).toEqual([[1]])
    expect(onSelect).toHaveBeenCalledTimes(1)

    // Return in the mode: the key is the knob's and its click the mode's, so the knob waits for a click that never came.
    knob.focus()
    fireEvent.keyDown(knob, { key: 'Enter', code: 'Enter' })
    fireEvent.click(knob, { detail: 0 })
    expect(onSelect).toHaveBeenCalledTimes(2)
    rerender(<Switch />)
    // Whatever key is pressed next with the keys still on it ends the wait: Space and the click a browser makes of it switch nothing.
    fireEvent.keyDown(knob, { key: ' ', code: 'Space' })
    fireEvent.click(knob, { detail: 0 })
    expect(onChange.mock.calls).toEqual([[1]])
  })

  it('lets go of the page when the mode ends', () => {
    const onLoop = vi.fn()
    const { rerender } = render(
      <>
        <Page onLoop={onLoop} />
        <MapOverlay kind="key" table={[]} selectedKey={null} waiting={false} live={null} onSelect={() => {}} />
      </>,
    )
    rerender(<Page onLoop={onLoop} />)
    fireEvent.click(screen.getByTestId('transport-loop'))
    expect(onLoop).toHaveBeenCalledTimes(1)
  })
})

describe('a knob of the master’s plate, in map mode', () => {
  const here = dirname(fileURLToPath(import.meta.url))
  const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
    (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode
  const cc = (controller: number, value: number): ControlEvent =>
    decoder.decode(Uint8Array.from([0xb0, controller, value]))[0]

  async function buildEngine() {
    const { LiveEngine } = await import('@/audio/live-engine')
    const wasm = async (path: string) => WebAssembly.compile(await readFile(join(here, path)))
    const ctx = createMockContext({ sampleRate: 48000 })
    return LiveEngine.create(asAudioContext(ctx) as AudioContext, {
      instrument: { wasm: await wasm('../audio/engine.wasm'), createNode: mockNodeFactory },
      plate: {
        wasm: await wasm('../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm'),
        createNode: mockNodeFactory,
        processorUrl: '/wasm-device.js',
      },
      // Every arrangement has the master's limiter, and node cannot load its module.
      register: (devices) => standInFor(devices, MASTER_LIMITER),
    })
  }

  /** The master's chain as the device strip draws it, on a page with its two maps and the boxes of the mode that is on. */
  function setupPage(live: LiveEngine) {
    const storage = memoryStorage()
    const keys = createLiveControlSurface(() => live, { storage, key: KEY_MAP_STORAGE_KEY })
    const midi = createLiveControlSurface(() => live, { storage })
    const held: { model: MappingModel | null } = { model: null }
    function Mapped() {
      const model = useMapping({ keys, midi, storage, blocked: false })
      held.model = model
      return (
        <div className="workstation-shell">
          <LiveMixProvider engine={live.effectsEngine} arbiter={live.arbiter}>
            <EffectChain strip={live.masterEffects} live={live} channel="master" channelLabel="Master" data-testid="master-chain" />
          </LiveMixProvider>
          {model.mode && (
            <MapOverlay
              kind={model.mode}
              table={model.table(model.mode)}
              selectedKey={model.selected?.key ?? null}
              waiting={model.waiting}
              live={live}
              onSelect={model.select}
            />
          )}
        </div>
      )
    }
    render(<Mapped />)
    return { midi, model: () => held.model! }
  }

  it('is the plate’s own knob in the arrangement, the target the Reverb controls always had, and a controller given to it turns it', async () => {
    const live = await buildEngine()
    const { midi, model } = setupPage(live)
    const mix = screen.getByTestId('master-chain-device-0-mix')
    const PLATE_MIX = { kind: 'device', device: MASTER_REVERB, param: 'mix' } as const
    expect(mapTargetFor(mix, live)).toEqual({ target: PLATE_MIX, label: 'Plate Reverb Mix' })
    // A map saved while the plate had a block of its own named the same thing: it lands where it did.
    expect(liveControl('reverb.mix').target).toEqual(PLATE_MIX)
    // Every knob of the box, each by its own name, and the limiter's after it by the id the piece has for that.
    for (const param of ['decay', 'damping', 'predelayMs']) {
      expect(mapTargetFor(screen.getByTestId(`master-chain-device-0-${param}`), live)?.target).toEqual({ ...PLATE_MIX, param })
    }
    expect(mapTargetFor(screen.getByTestId('master-chain-device-1-ceiling'), live)?.target).toEqual({
      kind: 'device',
      device: 'ambient-limiter-1',
      param: 'ceiling',
    })

    act(() => model().toggle('midi'))
    // The press picks the knob and does not turn it.
    fireEvent.click(mix)
    expect(model().selected).toMatchObject({ target: PLATE_MIX, label: 'Plate Reverb Mix', key: controlTargetKey(PLATE_MIX) })
    expect(masterReverbOf(live.document.score)!.params.mix).toBe(0.35)
    expect(model().waiting).toBe(true)
    act(() => void midi.handle(cc(21, 64)))
    expect(model().waiting).toBe(false)
    expect(model().midiTable).toHaveLength(1)
    expect(model().midiTable[0]).toMatchObject({ source: { kind: 'cc', controller: 21 }, target: PLATE_MIX })
    // The move that was learned from turned nothing.
    expect(masterReverbOf(live.document.score)!.params.mix).toBe(0.35)

    // Out of the mode the controller turns the plate: in the arrangement, and so in the sound.
    act(() => model().toggle('midi'))
    act(() => void midi.handle(cc(21, 127)))
    expect(masterReverbOf(live.document.score)!.params.mix).toBe(1)
    await act(async () => {
      await live.whenRendered()
    })
    expect(live.masterPlate()!.getParam('mix')).toBe(1)
    act(() => void midi.handle(cc(21, 0)))
    expect(masterReverbOf(live.document.score)!.params.mix).toBe(0)
    await act(async () => {
      await live.whenRendered()
    })
    expect(live.masterPlate()!.getParam('mix')).toBe(0)
    // The plate stays on the chain at a mix of nothing: only its cross takes it off.
    expect(live.effectIds('master')).toEqual(['plate-reverb', MASTER_LIMITER])
  })
})
