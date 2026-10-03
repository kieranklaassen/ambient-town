// @vitest-environment jsdom
//
// What map mode makes of the perform deck: a scene, a cue and Reset are
// actions a key or a pad presses, and each dial is a macro a knob turns.

import { controlTargetKey, type ControlTarget } from '@kieranklaassen/live-mix'
import { afterEach, describe, expect, it } from 'vitest'

import {
  MAP_MACRO,
  MAP_TARGET,
  PERFORM_CUE_ACTION,
  PERFORM_PLACES,
  PERFORM_PLACES_LISTED,
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  fallbackTargetLabel,
  findMapSpots,
  mapSpotAt,
  mapTargetFor,
  performActionPlace,
  performDialMacro,
  performMapTargets,
} from './map-targets'

afterEach(() => {
  document.body.replaceChildren()
})

const action = (id: string): ControlTarget => ({ kind: 'action', id })
const macro = (name: string): ControlTarget => ({ kind: 'macro', macro: name })

/** An element of the deck as the page draws it, in the document. */
function el(tag: string, attributes: Record<string, string>, text = ''): HTMLElement {
  const element = document.createElement(tag)
  for (const [name, value] of Object.entries(attributes)) element.setAttribute(name, value)
  element.textContent = text
  document.body.append(element)
  return element
}

describe('a perform action’s place', () => {
  it('is the number after its prefix, counted from 1', () => {
    expect(performActionPlace('perform.scene.1', 'perform.scene.')).toBe(1)
    expect(performActionPlace('perform.scene.16', 'perform.scene.')).toBe(16)
    expect(performActionPlace('perform.cue.3', 'perform.cue.')).toBe(3)
  })

  it('is none for another action, a place before the first, or anything that is not a whole number', () => {
    expect(performActionPlace('perform.cue.3', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.reset', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.scene.0', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.scene.', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.scene.-2', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.scene.1.5', 'perform.scene.')).toBeNull()
    expect(performActionPlace('perform.scene.two', 'perform.scene.')).toBeNull()
    expect(performActionPlace('marker.jump.2', 'perform.scene.')).toBeNull()
  })
})

describe('a dial of the performance', () => {
  it('is a macro of the surface, named after the dial', () => {
    expect(performDialMacro('energy')).toBe('perform.energy')
    expect(performDialMacro('tone')).toBe('perform.tone')
  })

  it('is a spot a knob is given to: the wrapper says which macro, in the words it is labelled with', () => {
    const wrapper = el('div', { [MAP_MACRO]: performDialMacro('energy'), 'aria-label': 'Energy dial' })
    const knob = document.createElement('div')
    knob.setAttribute('role', 'slider')
    knob.setAttribute('aria-label', 'Energy')
    knob.setAttribute('data-testid', 'perform-dial-energy')
    wrapper.append(knob)
    expect(mapTargetFor(wrapper, null)).toEqual({ target: macro('perform.energy'), label: 'Energy dial' })
    // A press on the knob inside it lands on the same spot, once.
    expect(mapSpotAt(knob, null)?.key).toBe(controlTargetKey(macro('perform.energy')))
    const keys = findMapSpots(document.body, null).map((spot) => spot.key)
    expect(keys.filter((key) => key === controlTargetKey(macro('perform.energy')))).toHaveLength(1)
  })

  it('takes the name of the slider inside it when the wrapper has none', () => {
    const wrapper = el('div', { [MAP_MACRO]: performDialMacro('space') })
    const knob = document.createElement('div')
    knob.setAttribute('role', 'slider')
    knob.setAttribute('aria-label', 'Space')
    wrapper.append(knob)
    expect(mapTargetFor(wrapper, null)).toEqual({ target: macro('perform.space'), label: 'Space' })
  })
})

describe('a scene, a cue and Reset in map mode', () => {
  it('are actions by the place of the pad, whatever scene or cue is on it', () => {
    const scene = el('button', { [MAP_TARGET]: 'perform.scene.2', 'aria-label': 'Scene 2: Dusk' }, 'Dusk')
    const cue = el('button', { [MAP_TARGET]: 'perform.cue.1', 'aria-label': 'Cue 1: Bell' }, 'Bell')
    const reset = el('button', { [MAP_TARGET]: 'perform.reset' }, 'Reset')
    expect(mapTargetFor(scene, null)).toEqual({ target: action('perform.scene.2'), label: 'Scene 2: Dusk' })
    expect(mapTargetFor(cue, null)).toEqual({ target: action('perform.cue.1'), label: 'Cue 1: Bell' })
    expect(mapTargetFor(reset, null)).toEqual({ target: action('perform.reset'), label: 'Reset' })
    expect(findMapSpots(document.body, null).map((spot) => spot.key)).toEqual([
      'action:perform.scene.2',
      'action:perform.cue.1',
      'action:perform.reset',
    ])
  })
})

describe('the name of a perform mapping when the deck is not showing', () => {
  it('is the scene or the cue by its place, and the dial by its name', () => {
    expect(fallbackTargetLabel(action('perform.scene.3'))).toBe('Scene 3')
    expect(fallbackTargetLabel(action('perform.cue.12'))).toBe('Cue 12')
    expect(fallbackTargetLabel(macro('perform.energy'))).toBe('Energy dial')
    expect(fallbackTargetLabel(macro('perform.tone'))).toBe('Tone dial')
    expect(fallbackTargetLabel(action('perform.reset'))).toBe('Reset the performance')
  })

  it('leaves the markers and everything else named as they were', () => {
    expect(fallbackTargetLabel(action('marker.jump.4'))).toBe('Marker 4')
    expect(fallbackTargetLabel(action('ui:transport-loop'))).toBe('transport loop')
    // A macro that is no dial of the performance reads as the surface says it.
    expect(fallbackTargetLabel(macro('filter.sweep'))).not.toMatch(/dial$/)
  })
})

describe('what of a performance can always be mapped', () => {
  it('is the first scenes and cues by their place, Reset, and the three dials', () => {
    const targets = performMapTargets()
    expect(targets).toHaveLength(PERFORM_PLACES_LISTED * 2 + 1 + 3)
    expect(targets.slice(0, 2)).toEqual([
      { target: action(`${PERFORM_SCENE_ACTION}1`), label: 'Scene 1' },
      { target: action(`${PERFORM_SCENE_ACTION}2`), label: 'Scene 2' },
    ])
    expect(targets[PERFORM_PLACES_LISTED]).toEqual({ target: action(`${PERFORM_CUE_ACTION}1`), label: 'Cue 1' })
    expect(targets.slice(-4)).toEqual([
      { target: action(PERFORM_RESET_ACTION), label: 'Reset the performance' },
      { target: macro('perform.energy'), label: 'Energy dial' },
      { target: macro('perform.space'), label: 'Space dial' },
      { target: macro('perform.tone'), label: 'Tone dial' },
    ])
  })

  it('names each as the mapping list would name it with the deck put away, and none twice', () => {
    const targets = performMapTargets(PERFORM_PLACES)
    expect(targets).toHaveLength(PERFORM_PLACES * 2 + 4)
    for (const item of targets) expect(fallbackTargetLabel(item.target)).toBe(item.label)
    const keys = targets.map((item) => controlTargetKey(item.target))
    expect(new Set(keys).size).toBe(keys.length)
    // Every place it names is one the page's actions answer to.
    expect(performActionPlace(`${PERFORM_SCENE_ACTION}${PERFORM_PLACES}`, PERFORM_SCENE_ACTION)).toBe(PERFORM_PLACES)
  })
})
