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
  HOW,
  INSTRUMENTS,
  MARKS,
  PACKS,
  SCALES,
  SECTIONS,
  THEMES,
  VIBES,
  type Mark,
} from '@/pages/welcome/copy'
import { DRY, HEARD, plate } from '@/pages/welcome/effects'
import { ICON_NAMES } from '@/pages/welcome/icons'
import { PICTURE_NAMES, picture } from '@/pages/welcome/pictures'
import { FIELD, LOOP, PIECES, pieceAt, shot } from '@/pages/welcome/pieces'

const SCHEMES_SHOWN = THEMES.map((theme) => theme.scheme)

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
        expect(PICTURE_NAMES, name).toContain(name)
        expect(picture(name, 'graphite').alt.length, name).toBeGreaterThan(20)
        expect(caption.length, name).toBeGreaterThan(10)
      }
    }
  })

  it('says a few things first in each part, each under an icon the page draws, and marks them as it marks a feature', () => {
    const explained = Object.keys(MARKS) as Mark[]
    for (const section of SECTIONS) {
      expect(section.highlights.length, section.id).toBeGreaterThanOrEqual(4)
      expect(section.highlights.length, section.id).toBeLessThanOrEqual(8)
      expect(new Set(section.highlights.map((highlight) => highlight.name)).size, section.id).toBe(section.highlights.length)
      for (const highlight of section.highlights) {
        expect(ICON_NAMES, highlight.name).toContain(highlight.icon)
        expect(highlight.text.length, highlight.name).toBeLessThanOrEqual(120)
        for (const mark of highlight.marks ?? []) expect(explained).toContain(mark)
      }
    }
    for (const step of HOW.steps) expect(ICON_NAMES, step.name).toContain(step.icon)
  })

  it('names nobody: no maker, artist or product a sound was modelled on', () => {
    const said = JSON.stringify([SECTIONS, HOW, HEARD, DRY])
    for (const name of ['Pärt', 'Valhalla', 'Leslie', 'brownface', 'Freeverb', 'Eno', 'Mellotron', 'Moog', 'Buchla', 'Rhodes']) {
      expect(said, name).not.toContain(name)
    }
  })
})

describe('the pictures on the landing page', () => {
  it('has every picture in every theme, in one shape, and no two themes share a file', () => {
    for (const name of PICTURE_NAMES) {
      const taken = SCHEMES_SHOWN.map((scheme) => picture(name, scheme))
      expect(new Set(taken.map((one) => one.src)).size, name).toBe(SCHEMES_SHOWN.length)
      for (const one of taken) {
        expect(one.width, name).toBeGreaterThan(0)
        expect(one.height, name).toBeGreaterThan(0)
      }
    }
  })
})

describe('the pieces to hear', () => {
  it('has a sound for every piece and a picture of it in every theme', () => {
    expect(PIECES.length).toBeGreaterThan(1)
    expect(PIECES.map((piece) => piece.n)).toEqual(PIECES.map((_, at) => at + 1))
    expect(new Set(PIECES.map((piece) => piece.sound)).size).toBe(PIECES.length)
    for (const piece of PIECES) {
      expect(new Set(SCHEMES_SHOWN.map((scheme) => shot(piece, scheme).src)).size, `piece ${piece.n}`).toBe(SCHEMES_SHOWN.length)
      expect(piece.strokes, `piece ${piece.n}`).toBeGreaterThan(0)
      expect(piece.key.length, `piece ${piece.n}`).toBeGreaterThan(0)
    }
  })

  it('writes the vibe of a piece as the app names it', () => {
    const names = APP_VIBES.map((vibe) => vibe.name)
    expect(PIECES.filter((piece) => !names.includes(piece.vibe)).map((piece) => piece.vibe)).toEqual([])
  })

  it('takes any whole number for a piece, and counts round', () => {
    expect(pieceAt(0)).toBe(PIECES[0])
    expect(pieceAt(PIECES.length)).toBe(PIECES[0])
    expect(pieceAt(-1)).toBe(PIECES[PIECES.length - 1])
    expect(pieceAt(PIECES.length * 3 + 1)).toBe(PIECES[1])
  })

  it('knows where time runs in the picture, and how the file goes round', () => {
    expect(FIELD.left).toBeGreaterThanOrEqual(0)
    expect(FIELD.right).toBeLessThanOrEqual(1)
    expect(FIELD.right - FIELD.left).toBeGreaterThan(0.3)
    expect(FIELD.bottom).toBeGreaterThan(FIELD.top)
    expect(LOOP.seconds).toBeGreaterThan(0)
    expect(LOOP.overlap).toBeGreaterThan(0)
    expect(LOOP.overlap).toBeLessThan(LOOP.seconds)
  })
})

describe('the effects to hear', () => {
  it('names each by the name and the kind the page lists it under, each once', () => {
    for (const effect of HEARD) {
      expect(EFFECTS.find((list) => list.title === effect.kind)?.names, effect.name).toContain(effect.name)
    }
    expect(new Set(HEARD.map((effect) => effect.id)).size).toBe(HEARD.length)
  })

  it('has a sound for each, with the phrase dry beside them, and a picture of its plate', () => {
    expect(new Set([DRY.sound, ...HEARD.map((effect) => effect.sound)]).size).toBe(HEARD.length + 1)
    expect(new Set(HEARD.map((effect) => plate(effect.id).src)).size).toBe(HEARD.length)
    for (const effect of HEARD) {
      expect(effect.says.length, effect.name).toBeLessThanOrEqual(90)
      expect(effect.seconds, effect.name).toBeGreaterThan(0)
      expect(plate(effect.id).width, effect.name).toBeGreaterThan(0)
    }
  })
})
