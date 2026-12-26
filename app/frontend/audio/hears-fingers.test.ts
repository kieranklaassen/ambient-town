import { expect, it } from 'vitest'

import { hearsFingers } from './hears-fingers'

it('says which instruments hear a finger: the Sine and those that say so of themselves', () => {
  for (const id of ['sine', 'ensemble-poly', 'three-waves', 'step-line', 'fingertip', 'solo-cello', 'solo-viola', 'solo-violin', 'double-bass', 'string-section', 'two-gates', 'ribbon', 'glow-organ', 'struck-filters']) {
    expect(hearsFingers(id), id).toBe(true)
  }
  for (const id of ['felt-piano', 'drum-kit', 'native:not-here', 'tape-echo']) expect(hearsFingers(id), id).toBe(false)
})
