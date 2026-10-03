import { describe, expect, it } from 'vitest'

import { historyLine } from './history-line'

describe('The line for an undo or a redo', () => {
  it('names the step the page named', () => {
    expect(historyLine('undo', 'Paint stroke', true)).toBe('Undo: Paint stroke')
    expect(historyLine('redo', 'Scatter the hand', true)).toBe('Redo: Scatter the hand')
  })

  it('does not read out a step named by its track, or one with no name', () => {
    expect(historyLine('undo', 'mute brush-3000000001', true)).toBe('Undone')
    expect(historyLine('redo', null, true)).toBe('Redone')
  })

  it('says so when there was nothing to take', () => {
    expect(historyLine('undo', 'Paint stroke', false)).toBe('Nothing to undo')
    expect(historyLine('redo', null, false)).toBe('Nothing to redo')
  })
})
