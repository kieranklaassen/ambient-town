import { describe, expect, it } from 'vitest'

import { PUSH_SCREEN_COLORS } from './colors'
import { emptyColumns, pushSettingsFrom, type PushScreen, type PushScreenButton, type PushScreenCell } from './model'
import { drawPushScreen, fitText, wrapText } from './screen'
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

  it('draws a row of a list as what it is and its name, the row the cursor is on lifted with a mark', () => {
    const { context, rects, texts } = recorder()
    const cells = emptyColumns<PushScreenCell>()
    cells[0] = { label: 'drone', value: 'Low drone D', bar: null, row: true }
    cells[1] = { label: 'pad', value: 'Warm pad', bar: null, row: true, picked: true }
    cells[2] = { label: 'Take', value: 'Keys 1', bar: null, row: true, color: '#5a9ac0' }
    drawPushScreen(context, screen({ cells }))
    expect(texts.find((entry) => entry.text === 'drone')).toMatchObject({ x: 8, fill: PUSH_SCREEN_COLORS.dim })
    expect(texts.find((entry) => entry.text === 'Low drone D')).toMatchObject({ x: 8, fill: PUSH_SCREEN_COLORS.muted })
    // The picked row: its cell on the panel colour, a mark down its left edge, its name bright.
    expect(rects).toContainEqual({ x: 121, y: 42, w: 119, h: 76, fill: PUSH_SCREEN_COLORS.panel })
    expect(rects).toContainEqual({ x: 121, y: 42, w: 3, h: 76, fill: PUSH_SCREEN_COLORS.accent })
    expect(texts.find((entry) => entry.text === 'Warm pad')).toMatchObject({ x: 128, fill: PUSH_SCREEN_COLORS.text })
    // A sound's colour is a mark before what it is; a list has no bars.
    expect(rects).toContainEqual({ x: 248, y: 52, w: 6, h: 6, fill: '#5a9ac0' })
    expect(texts.find((entry) => entry.text === 'Take')).toMatchObject({ x: 258 })
    expect(rects.some((rect) => rect.y === 100 && rect.h === 6)).toBe(false)
  })

  it('breaks a long name over up to three lines at its spaces, and cuts only the last', () => {
    const { context, texts } = recorder()
    context.font = '14px sans-serif'
    expect(wrapText(context, 'Rain', 104, 3)).toEqual(['Rain'])
    const lines = wrapText(context, 'A slow rain over the harbour at night in late autumn', 104, 3)
    expect(lines).toHaveLength(3)
    expect(lines[2].endsWith('…')).toBe(true)
    for (const line of lines) expect(context.measureText(line).width).toBeLessThanOrEqual(104)
    expect(lines.join(' ').startsWith('A slow rain over')).toBe(true)
    const cells = emptyColumns<PushScreenCell>()
    cells[0] = { label: 'pad', value: 'Harmonium drone G sharp', bar: null, row: true }
    drawPushScreen(context, screen({ cells }))
    const drawn = texts.filter((entry) => entry.x === 8 && entry.y >= 74 && entry.y <= 106)
    expect(drawn.length).toBeGreaterThan(1)
    expect(drawn.map((entry) => entry.text).join(' ')).toBe('Harmonium drone G sharp')
  })

  it('says something across the title line for a moment, in place of the title and the status', () => {
    const { context, texts } = recorder()
    drawPushScreen(context, screen({ message: 'Marker 1 set at 5.1' }))
    expect(texts.find((entry) => entry.text === 'Marker 1 set at 5.1')).toMatchObject({
      x: 8,
      y: 31,
      align: 'left',
      fill: PUSH_SCREEN_COLORS.accent,
    })
    expect(texts.some((entry) => entry.text === 'Keys · Tape Echo')).toBe(false)
    expect(texts.some((entry) => entry.text === 'C Major · Stopped')).toBe(false)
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
      beat: false,
      ledBrightness: null,
      displayBrightness: null,
    })
    expect(pushSettingsFrom(null)).toEqual({
      pads: 'notes',
      page: 'device',
      layout: 'in-key',
      octave: 2,
      accent: false,
      beat: false,
      ledBrightness: null,
      displayBrightness: null,
    })
    // The field on the pads, the pages added since, the beat light and the lights' brightness are kept too.
    expect(
      pushSettingsFrom({ pads: 'field', page: 'browse', beat: true, ledBrightness: 0.4, displayBrightness: 7 }),
    ).toMatchObject({ pads: 'field', page: 'browse', beat: true, ledBrightness: 0.4, displayBrightness: 1 })
    expect(pushSettingsFrom({ pads: 'drums', octave: 40, layout: 7 })).toMatchObject({
      pads: 'notes',
      octave: 7,
      layout: 'in-key',
    })
  })
})
