import { describe, expect, it } from 'vitest'

import { movedAcross } from './moved-across'

/** An element with an animation that only keeps what it is told. */
function standIn() {
  const said: unknown[] = []
  const animation = {
    currentTime: null as number | null,
    pause: () => said.push('pause'),
    cancel: () => said.push('cancel'),
  }
  const style = { transform: '' }
  let frames: { transform: string }[] = []
  let options: { duration: number; fill: string } | null = null
  const element = {
    style,
    animate: (asked: typeof frames, how: NonNullable<typeof options>) => {
      frames = asked
      options = how
      return animation
    },
  } as unknown as HTMLElement
  return { element, animation, style, said, frames: () => frames, options: () => options! }
}

/** Where an animation at that millisecond has put the element. */
function pxAt(frames: { transform: string }[], duration: number, time: number): number {
  const [from, to] = frames.map((frame) => Number(/translateX\((-?\d+)px\)/.exec(frame.transform)![1]))
  return from + (to - from) * (time / duration)
}

describe('movedAcross', () => {
  it('puts an element whole pixels along, to either side, by an animation that stands still', () => {
    const { element, animation, style, said, frames, options } = standIn()
    const across = movedAcross(element)
    expect(said).toEqual(['pause'])
    expect(options().fill).toBe('both')
    for (const px of [0, 1, 137, 41_999, -12]) {
      across.put(px)
      expect(pxAt(frames(), options().duration, animation.currentTime!)).toBe(px)
    }
    expect(style.transform).toBe('')
    across.end()
    expect(said).toEqual(['pause', 'cancel'])
  })

  it('writes the transform where an element cannot be animated', () => {
    const style = { transform: '' }
    const across = movedAcross({ style } as unknown as HTMLElement)
    across.put(42)
    expect(style.transform).toBe('translateX(42px)')
    across.end()
  })
})
