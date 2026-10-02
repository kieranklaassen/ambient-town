import { describe, expect, it } from 'vitest'

import { PUSH_SCREEN_COLORS } from './colors'
import { emptyColumns, pushSettingsFrom, type PushScreen, type PushScreenButton, type PushScreenCell } from './model'
import { drawPushScreen, fitText } from './screen'
import { recorder } from './testing'

function screen(patch: Partial<PushScreen> = {}): PushScreen {
  return {
    title: 'Keys · Tape Echo',
    status: 'C Major · Stopped',
    top: emptyColumns<PushScreenButton>(),
    cells: emptyColumns<PushScreenCell>(),
    bottom: emptyColumns<PushScreenButton>(),
    progress: null,
    ...patch,
  }
}

describe('the Push display', () => {
  it('fills the whole 960 × 160 with the graphite ground first', () => {
    const { context, rects } = recorder()
    drawPushScreen(context, screen())
    expect(rects[0]).toEqual({ x: 0, y: 0, w: 960, h: 160, fill: PUSH_SCREEN_COLORS.bg })
  })

  it('writes the title at the left and the status at the right', () => {
    const { context, texts } = recorder()
    drawPushScreen(context, screen())
    expect(texts.find((entry) => entry.text === 'Keys · Tape Echo')).toMatchObject({ x: 8, align: 'left' })
    expect(texts.find((entry) => entry.text === 'C Major · Stopped')).toMatchObject({ x: 952, align: 'right' })
  })

  it('puts each button label in its own column, the chosen one on a filled ground', () => {
    const { context, rects, texts } = recorder()
    const top = emptyColumns<PushScreenButton>()
    top[0] = { label: 'Sine', on: true }
    top[2] = { label: 'Out' }
    const bottom = emptyColumns<PushScreenButton>()
    bottom[7] = { label: 'Rain', color: '#5a9ac0' }
    drawPushScreen(context, screen({ top, bottom }))
    expect(texts.find((entry) => entry.text === 'Sine')).toMatchObject({ x: 8, y: 11, fill: PUSH_SCREEN_COLORS.border })
    expect(rects).toContainEqual({ x: 1, y: 1, w: 118, h: 18, fill: PUSH_SCREEN_COLORS.accent })
    expect(texts.find((entry) => entry.text === 'Out')).toMatchObject({ x: 248, fill: PUSH_SCREEN_COLORS.muted })
    // A sound's label sits after its colour mark, on the bottom row.
    expect(texts.find((entry) => entry.text === 'Rain')).toMatchObject({ x: 858, y: 151 })
    expect(rects).toContainEqual({ x: 848, y: 147, w: 6, h: 6, fill: '#5a9ac0' })
  })

  it('draws a column for each encoder: name, value and a bar as long as the value', () => {
    const { context, rects, texts } = recorder()
    const cells = emptyColumns<PushScreenCell>()
    cells[1] = { label: 'Feedback', value: '0.45', bar: 0.5 }
    cells[3] = { label: 'Pan', value: 'L 50', bar: 0.25, from: 0.5, touched: true }
    drawPushScreen(context, screen({ cells }))
    expect(texts.find((entry) => entry.text === 'Feedback')).toMatchObject({ x: 128, fill: PUSH_SCREEN_COLORS.muted })
    expect(texts.find((entry) => entry.text === '0.45')).toMatchObject({ x: 128, fill: PUSH_SCREEN_COLORS.text })
    expect(rects).toContainEqual({ x: 128, y: 100, w: 104, h: 6, fill: PUSH_SCREEN_COLORS.hairline })
    expect(rects).toContainEqual({ x: 128, y: 100, w: 52, h: 6, fill: PUSH_SCREEN_COLORS.accent })
    // A pan grows from the middle, and a touched column is lit.
    expect(rects).toContainEqual({ x: 368 + 26, y: 100, w: 26, h: 6, fill: PUSH_SCREEN_COLORS.accent })
    expect(texts.find((entry) => entry.text === 'L 50')).toMatchObject({ fill: PUSH_SCREEN_COLORS.accent })
  })

  it('shows the playhead across the display, and a note when there is nothing to turn', () => {
    const { context, rects, texts } = recorder()
    drawPushScreen(context, screen({ progress: 0.25, note: 'Audio is starting' }))
    expect(rects).toContainEqual({ x: 0, y: 125, w: 240, h: 3, fill: PUSH_SCREEN_COLORS.accent })
    expect(texts.find((entry) => entry.text === 'Audio is starting')).toMatchObject({ x: 480, align: 'center' })
  })

  it('cuts text that does not fit its column', () => {
    const { context, texts } = recorder()
    expect(fitText(context, 'Short', 100)).toBe('Short')
    context.font = '12px sans-serif'
    const cut = fitText(context, 'A very long parameter name', 104)
    expect(cut.endsWith('…')).toBe(true)
    expect(context.measureText(cut).width).toBeLessThanOrEqual(104)
    const cells = emptyColumns<PushScreenCell>()
    cells[0] = { label: 'A very long parameter name', value: '1', bar: null }
    drawPushScreen(context, screen({ cells }))
    expect(texts.some((entry) => entry.text === 'A very long parameter name')).toBe(false)
  })
})

describe('Push settings', () => {
  it('reads back what was stored, and falls back where it cannot', () => {
    expect(pushSettingsFrom({ pads: 'chords', page: 'mix', layout: 'chromatic', octave: 4, accent: true })).toEqual({
      pads: 'chords',
      page: 'mix',
      layout: 'chromatic',
      octave: 4,
      accent: true,
    })
    expect(pushSettingsFrom(null)).toEqual({
      pads: 'notes',
      page: 'device',
      layout: 'in-key',
      octave: 2,
      accent: false,
    })
    expect(pushSettingsFrom({ pads: 'drums', octave: 40, layout: 7 })).toMatchObject({
      pads: 'notes',
      octave: 7,
      layout: 'in-key',
    })
  })
})
