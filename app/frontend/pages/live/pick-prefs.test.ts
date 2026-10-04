import { describe, expect, it, vi } from 'vitest'

import {
  RECENT_LIMIT,
  RECENT_STORAGE_KEY,
  STARRED_STORAGE_KEY,
  createPickPrefs,
  deviceKey,
  presetKey,
  sampleKey,
} from './pick-prefs'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

describe('pick-prefs', () => {
  it('keys a sample by its id, and a local file, whose id is new on every visit, by its name', () => {
    expect(sampleKey(1_000_000_103, 'Glass bell A')).toBe('sample:1000000103')
    expect(sampleKey(12)).toBe('sample:12')
    expect(sampleKey(-3, 'rain.wav')).toBe('sample:local:rain.wav')
  })

  it('keys a preset by the name it is kept under, however its spaces were typed', () => {
    expect(presetKey('repeat', ' My  echo ')).toBe('preset:repeat:My echo')
    // A star set under an older spelling of one name is read back under that name.
    const storage = memoryStorage({ [STARRED_STORAGE_KEY]: JSON.stringify(['preset:repeat:My  echo']) })
    expect([...createPickPrefs(storage).getSnapshot().starred]).toEqual([presetKey('repeat', 'My echo')])
  })

  it('reads a star on a preset of a plug-in back as the key made for it, colons and spaces in its id and all', () => {
    const plugin = 'vst3:0123:Far  Room'
    const prefs = createPickPrefs(memoryStorage({ [STARRED_STORAGE_KEY]: JSON.stringify([`preset:${plugin}:My  hall`]) }))
    expect(prefs.getSnapshot().starred.has(presetKey(plugin, 'My hall'))).toBe(true)
    // And one kept today is found again after a reload.
    const storage = memoryStorage()
    createPickPrefs(storage).setStarred(presetKey(plugin, 'Big'), true)
    expect(createPickPrefs(storage).getSnapshot().starred.has(presetKey(plugin, 'Big'))).toBe(true)
  })

  it('stars and unstars, tells its listeners and keeps the stars in storage', () => {
    const storage = memoryStorage()
    const prefs = createPickPrefs(storage)
    const listener = vi.fn()
    prefs.subscribe(listener)
    prefs.toggleStar(deviceKey('tape-echo'))
    expect(prefs.getSnapshot().starred.has('device:tape-echo')).toBe(true)
    expect(listener).toHaveBeenCalledTimes(1)
    expect(createPickPrefs(storage).getSnapshot().starred.has('device:tape-echo')).toBe(true)
    prefs.toggleStar(deviceKey('tape-echo'))
    expect(prefs.getSnapshot().starred.size).toBe(0)
    expect(storage.getItem(STARRED_STORAGE_KEY)).toBe('[]')
  })

  it('keeps recent picks newest first, each once, up to the limit', () => {
    const storage = memoryStorage()
    const prefs = createPickPrefs(storage)
    for (let i = 0; i < RECENT_LIMIT + 3; i++) prefs.noteRecent(presetKey('ember', `p${i}`))
    prefs.noteRecent(presetKey('ember', 'p5'))
    const { recent } = prefs.getSnapshot()
    expect(recent).toHaveLength(RECENT_LIMIT)
    expect(recent[0]).toBe('preset:ember:p5')
    expect(recent.filter((key) => key === 'preset:ember:p5')).toHaveLength(1)
    expect(JSON.parse(storage.getItem(RECENT_STORAGE_KEY) ?? '[]')).toEqual(recent)
  })

  it('lets go of a thing that is no more: its star and its place among the recent picks', () => {
    const storage = memoryStorage()
    const prefs = createPickPrefs(storage)
    const gone = presetKey('tape-echo', 'Mine')
    prefs.setStarred(gone, true)
    prefs.setStarred(deviceKey('tape-echo'), true)
    prefs.noteRecent(gone)
    prefs.noteRecent(deviceKey('chorus'))
    prefs.forget(gone)
    expect([...prefs.getSnapshot().starred]).toEqual(['device:tape-echo'])
    expect(prefs.getSnapshot().recent).toEqual(['device:chorus'])
    expect(JSON.parse(storage.getItem(STARRED_STORAGE_KEY) ?? '[]')).toEqual(['device:tape-echo'])
    expect(JSON.parse(storage.getItem(RECENT_STORAGE_KEY) ?? '[]')).toEqual(['device:chorus'])
    // What it never held changes nothing.
    const before = prefs.getSnapshot()
    prefs.forget(presetKey('tape-echo', 'Never there'))
    expect(prefs.getSnapshot()).toBe(before)
  })

  it('starts empty when storage is missing or holds something else', () => {
    expect(createPickPrefs(null).getSnapshot().recent).toEqual([])
    const prefs = createPickPrefs(memoryStorage({ [STARRED_STORAGE_KEY]: '{"not":"a list"}', [RECENT_STORAGE_KEY]: 'x' }))
    expect(prefs.getSnapshot().starred.size).toBe(0)
    expect(prefs.getSnapshot().recent).toEqual([])
  })

  it('leaves the snapshot alone when nothing changes', () => {
    const prefs = createPickPrefs(memoryStorage())
    prefs.noteRecent('sound:a')
    const before = prefs.getSnapshot()
    prefs.noteRecent('sound:a')
    prefs.setStarred('sound:a', false)
    expect(prefs.getSnapshot()).toBe(before)
  })
})
