import { describe, expect, it } from 'vitest'

import {
  NO_SELECTION,
  isSelected,
  leadId,
  pickLast,
  selectAll,
  selectOnly,
  selectedIds,
  selectedStrokes,
  toggleSelected,
} from './stroke-selection'

describe('the strokes that are selected', () => {
  it('holds nothing, or one stroke by itself', () => {
    expect(selectedIds(NO_SELECTION)).toEqual([])
    expect(selectOnly(null)).toBe(NO_SELECTION)
    expect(selectOnly('a')).toEqual({ id: 'a', also: [] })
    expect(selectedIds(selectOnly('a'))).toEqual(['a'])
  })

  it('adds a stroke with Shift, and the one added is the one picked last', () => {
    const two = toggleSelected(selectOnly('a'), 'b')
    expect(two).toEqual({ id: 'b', also: ['a'] })
    const three = toggleSelected(two, 'c')
    expect(three).toEqual({ id: 'c', also: ['a', 'b'] })
    expect(selectedIds(three)).toEqual(['a', 'b', 'c'])
    expect(['a', 'b', 'c', 'd'].map((id) => isSelected(three, id))).toEqual([true, true, true, false])
  })

  it('starts a selection from nothing', () => {
    expect(toggleSelected(NO_SELECTION, 'a')).toEqual({ id: 'a', also: [] })
  })

  it('takes a stroke out again with Shift, and the one picked before it is then the last', () => {
    const three = selectAll(['a', 'b', 'c'])
    expect(toggleSelected(three, 'c')).toEqual({ id: 'b', also: ['a'] })
    // One of the others goes, and the stroke picked last stays the last.
    expect(toggleSelected(three, 'a')).toEqual({ id: 'c', also: ['b'] })
    expect(toggleSelected(selectOnly('a'), 'a')).toBe(NO_SELECTION)
  })

  it('makes a stroke the one picked last and keeps the others, whether it was selected or not', () => {
    const three = selectAll(['a', 'b', 'c'])
    // One of the others: it moves to the end, and the rest keep their order.
    expect(pickLast(three, 'a')).toEqual({ id: 'a', also: ['b', 'c'] })
    // The one picked last already: the same selection, not a copy of it.
    expect(pickLast(three, 'c')).toBe(three)
    // One that was not selected joins it.
    expect(pickLast(three, 'd')).toEqual({ id: 'd', also: ['a', 'b', 'c'] })
    expect(pickLast(NO_SELECTION, 'a')).toEqual({ id: 'a', also: [] })
  })

  it('goes by the stroke picked before, for the one stroke things are about, when the one picked last has left the field', () => {
    const three = selectAll(['a', 'b', 'c'])
    const lead = (field: { id: string }[]) => leadId(three, selectedStrokes(three, field))
    expect(lead([{ id: 'a' }, { id: 'b' }, { id: 'c' }])).toBe('c')
    // `c` is gone: `b` was picked before it. In the order picked, not the field's order.
    expect(lead([{ id: 'b' }, { id: 'a' }])).toBe('b')
    expect(lead([{ id: 'a' }])).toBe('a')
    // None of them is on the field: the id picked last, which names nothing there.
    expect(lead([{ id: 'z' }])).toBe('c')
    expect(leadId(NO_SELECTION, [])).toBeNull()
  })

  it('selects a list of strokes, each once, the last of them picked last', () => {
    expect(selectAll([])).toBe(NO_SELECTION)
    expect(selectAll(['a'])).toEqual({ id: 'a', also: [] })
    expect(selectAll(['a', 'b', 'a', 'c', 'b'])).toEqual({ id: 'c', also: ['a', 'b'] })
  })

  it('names the strokes of the field in the order they were picked, and passes over one that has gone', () => {
    const field = [{ id: 'a' }, { id: 'b' }, { id: 'c' }]
    const selection = toggleSelected(toggleSelected(selectOnly('c'), 'gone'), 'a')
    expect(selectedIds(selection)).toEqual(['c', 'gone', 'a'])
    expect(selectedStrokes(selection, field)).toEqual([{ id: 'c' }, { id: 'a' }])
    expect(selectedStrokes(NO_SELECTION, field)).toEqual([])
    // The same objects as the field's: what works on a selection edits those strokes.
    expect(selectedStrokes(selectOnly('b'), field)[0]).toBe(field[1])
  })
})
