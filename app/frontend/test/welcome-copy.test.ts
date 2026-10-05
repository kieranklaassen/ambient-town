// The landing page is written by hand, so it can fall behind the app. Each figure and each
// list of names it prints is held here against the code: a number on the page is never more
// than the app has, and a name on the page is one the app still uses.

import { describe, expect, it } from 'vitest'

import { CONVOLVER_REVERB_DESCRIPTOR, NODE_DEVICES } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { isInsertDevice } from '@kieranklaassen/live-mix/react'

import { AGENT_TOOLS } from '@/agent/tools'
import { CHAINS, PRESETS } from '@/audio/factory'
import { PACKS as APP_PACKS, PACK_PRESET_COUNT } from '@/audio/factory-packs'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { SCALES as APP_SCALES } from '@/audio/play-tools'
import { VIBES as APP_VIBES } from '@/audio/vibes'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { SCHEMES } from '@/pages/live/scheme-switch'
import {
  EFFECTS,
  FIGURES,
  INSTRUMENTS,
  MARKS,
  PACKS,
  SCALES,
  SECTIONS,
  THEMES,
  VIBES,
  type Mark,
} from '@/pages/welcome/copy'
import { PICTURES } from '@/pages/welcome/pictures'

/** The figure the page prints for something, as a number. */
function figure(of: string): number {
  const found = FIGURES.find((entry) => entry.of === of)
  if (!found) throw new Error(`the page has no figure for ${of}`)
  return Number(found.figure.replaceAll(',', ''))
}

/**
 * Every effect the app can put on a channel: the library's basic ones, its reverb from a
 * recorded room, and the ones it compiles. The rack that holds other devices is not one.
 */
const APP_EFFECTS = [
  ...NODE_DEVICES,
  CONVOLVER_REVERB_DESCRIPTOR,
  ...STOCK_WASM_DEVICES.filter(isInsertDevice),
].filter((device) => device.id !== 'rack')

const listedEffects = EFFECTS.flatMap((list) => list.names)

describe('the figures on the landing page', () => {
  it('counts no more sounds than there are to paint with', () => {
    const sounds = FACTORY_SAMPLES.length + APP_PACKS.reduce((sum, pack) => sum + pack.sounds, 0)
    expect(figure('sounds to paint with')).toBeLessThanOrEqual(sounds)
  })

  it('counts no more presets than the Presets list holds', () => {
    expect(figure('presets')).toBeLessThanOrEqual(PRESETS.length + PACK_PRESET_COUNT)
  })

  it('counts no more instruments, effects, chains and packs than the app lists', () => {
    expect(figure('instruments')).toBeLessThanOrEqual(instrumentChoices().length)
    expect(figure('effects')).toBeLessThanOrEqual(APP_EFFECTS.length)
    expect(figure('effect chains')).toBeLessThanOrEqual(CHAINS.length)
    expect(figure('packs')).toBeLessThanOrEqual(APP_PACKS.length)
  })

  it('counts no more tools than an agent is given', () => {
    expect(figure('tools for an agent')).toBeLessThanOrEqual(AGENT_TOOLS.length)
  })

  it('lists as many names as each figure says', () => {
    expect(INSTRUMENTS).toHaveLength(figure('instruments'))
    expect(listedEffects).toHaveLength(figure('effects'))
    expect(PACKS).toHaveLength(figure('packs'))
  })
})

describe('the names on the landing page', () => {
  it('names packs the app has', () => {
    const names = APP_PACKS.map((pack) => pack.name)
    expect(PACKS.filter((name) => !names.includes(name))).toEqual([])
  })

  it('names instruments the keys can play', () => {
    const names = instrumentChoices().map((choice) => choice.name)
    expect(INSTRUMENTS.filter((name) => !names.includes(name))).toEqual([])
  })

  it('names effects the picker lists, each once', () => {
    const names = APP_EFFECTS.map((device) => device.name)
    expect(listedEffects.filter((name) => !names.includes(name))).toEqual([])
    expect(new Set(listedEffects).size).toBe(listedEffects.length)
  })

  it('names the scales and the vibes as the app does', () => {
    expect(SCALES).toEqual(APP_SCALES.map((scale) => scale.label))
    expect(VIBES).toEqual(APP_VIBES.map((vibe) => vibe.name))
  })

  it('offers the themes the app does, by the same names', () => {
    expect(THEMES).toEqual(SCHEMES)
  })
})

describe('the sections of the landing page', () => {
  const features = SECTIONS.flatMap((section) => section.groups.flatMap((group) => group.features))

  it('gives each section its own place on the page and its own word in the bar', () => {
    expect(new Set(SECTIONS.map((section) => section.id)).size).toBe(SECTIONS.length)
    expect(new Set(SECTIONS.map((section) => section.nav)).size).toBe(SECTIONS.length)
  })

  it('names each feature once within its section, so a row is told from the next', () => {
    for (const section of SECTIONS) {
      for (const group of section.groups) {
        const names = group.features.map((feature) => feature.name)
        expect(new Set(names).size, `${section.id}: ${group.title}`).toBe(names.length)
      }
    }
  })

  it('marks a feature only with a mark the page explains', () => {
    const explained = Object.keys(MARKS) as Mark[]
    for (const feature of features) {
      for (const mark of feature.marks ?? []) expect(explained).toContain(mark)
    }
  })

  it('shows a picture only where there is one, and says what it shows', () => {
    for (const section of SECTIONS) {
      for (const { name, caption } of section.pictures ?? []) {
        expect(PICTURES[name], name).toBeDefined()
        expect(PICTURES[name].alt.length, name).toBeGreaterThan(20)
        expect(caption.length, name).toBeGreaterThan(10)
      }
    }
  })

  it('names nobody: no maker, artist or product a sound was modelled on', () => {
    const said = JSON.stringify(SECTIONS)
    for (const name of ['Pärt', 'Valhalla', 'Leslie', 'brownface', 'Freeverb', 'Eno', 'Mellotron', 'Moog', 'Buchla', 'Rhodes']) {
      expect(said, name).not.toContain(name)
    }
  })
})
