import { describe, expect, it } from 'vitest'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Record<string, unknown>
}

describe('set_glass', () => {
  it('says how the glass stands, and changes nothing, without arguments', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_glass')).toEqual({
      keysChainShows: 'keys',
      layout: 'scale',
      octave: 0,
      rows: 'auto',
      settle: true,
      slideToPress: true,
      slideToPressBy: 'this screen has not felt a finger press yet',
      heightPx: 'auto',
    })
  })

  it('makes every choice a person has on it, without an undo step', async () => {
    const host = createTestHost()
    expect(
      await call(host, 'set_glass', { keysChain: 'glass', layout: 'ribbon', octave: -1, rows: 3, settle: false, slideToPress: false, heightPx: 260 }),
    ).toEqual({ keysChainShows: 'glass', layout: 'ribbon', octave: -1, rows: 3, settle: false, slideToPress: false, heightPx: 260 })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(await call(host, 'set_glass', { rows: 0, heightPx: 0 })).toMatchObject({ rows: 'auto', heightPx: 'auto', layout: 'ribbon' })
  })

  it('is put up in focus mode by set_layout, which get_state and the hand then say', async () => {
    const host = createTestHost()
    await call(host, 'set_layout', { focus: true, focusBar: 'play' })
    expect(await call(host, 'set_glass')).toMatchObject({ focusModeShows: 'play' })
    expect(JSON.stringify(await call(host, 'get_state'))).toContain('the glass under the field')
    expect(String((await call(host, 'get_hand')).note)).toContain('The glass is up')
  })
})
