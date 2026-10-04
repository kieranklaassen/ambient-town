import { describe, expect, it, vi } from 'vitest'

import {
  RECENT_LIMIT,
  RECENT_STORAGE_KEY,
  STARRED_STORAGE_KEY,
  createPickPrefs,
  deviceKey,
  followOtherTabs,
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

const kept = (storage: ReturnType<typeof memoryStorage>, key: string): string[] =>
  JSON.parse(storage.getItem(key) ?? '[]') as string[]

/** A window, as far as storage events go: `tell` is another tab writing a key. */
function otherTabs() {
  const heard = new Set<(event: { key: string | null }) => void>()
  return {
    addEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) => void heard.add(listener),
    removeEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) =>
      void heard.delete(listener),
    tell: (key: string | null) => heard.forEach((listener) => listener({ key })),
    listening: () => heard.size,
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

describe('two tabs of the app', () => {
  it('keeps the star the other tab set, though this one never heard of it', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    const there = createPickPrefs(storage)
    here.setStarred(presetKey('tape-echo', 'Three heads'), true)
    there.setStarred(presetKey('tape-echo', 'Dub wash'), true)
    expect(kept(storage, STARRED_STORAGE_KEY)).toEqual(['preset:tape-echo:Three heads', 'preset:tape-echo:Dub wash'])
    // And the other way round, with a star taken off: the list in storage is the one that is changed.
    there.setStarred(deviceKey('chorus'), true)
    here.setStarred(presetKey('tape-echo', 'Three heads'), false)
    expect(kept(storage, STARRED_STORAGE_KEY)).toEqual(['preset:tape-echo:Dub wash', 'device:chorus'])
    expect([...here.getSnapshot().starred]).toEqual(['preset:tape-echo:Dub wash', 'device:chorus'])
  })

  it('keeps the picks of the other tab among the recent ones, newest first and up to the limit', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    const there = createPickPrefs(storage)
    here.noteRecent(presetKey('tape-echo', 'Warm repeats'))
    there.noteRecent(presetKey('tape-echo', 'Dub wash'))
    expect(kept(storage, RECENT_STORAGE_KEY)).toEqual(['preset:tape-echo:Dub wash', 'preset:tape-echo:Warm repeats'])
    // The pick this tab made last was made in the other one since: it goes to the head again.
    here.noteRecent(presetKey('tape-echo', 'Warm repeats'))
    expect(here.getSnapshot().recent).toEqual(['preset:tape-echo:Warm repeats', 'preset:tape-echo:Dub wash'])
    for (let i = 0; i < RECENT_LIMIT; i++) there.noteRecent(deviceKey(`d${i}`))
    here.noteRecent(deviceKey('chorus'))
    expect(kept(storage, RECENT_STORAGE_KEY)).toHaveLength(RECENT_LIMIT)
    expect(kept(storage, RECENT_STORAGE_KEY).slice(0, 2)).toEqual(['device:chorus', `device:d${RECENT_LIMIT - 1}`])
  })

  it('lets go of a thing in the list as the other tab left it', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    const there = createPickPrefs(storage)
    const gone = presetKey('tape-echo', 'Mine')
    here.noteRecent(gone)
    there.setStarred(gone, true)
    there.setStarred(deviceKey('chorus'), true)
    there.noteRecent(deviceKey('chorus'))
    here.forget(gone)
    expect(kept(storage, STARRED_STORAGE_KEY)).toEqual(['device:chorus'])
    expect(kept(storage, RECENT_STORAGE_KEY)).toEqual(['device:chorus'])
  })

  it('takes up what the other tab starred and picked as it happens, and tells its listeners', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    const there = createPickPrefs(storage)
    const events = otherTabs()
    const changed = vi.fn()
    here.subscribe(changed)
    followOtherTabs(here, events)

    there.setStarred(presetKey('tape-echo', 'Three heads'), true)
    events.tell(STARRED_STORAGE_KEY)
    expect([...here.getSnapshot().starred]).toEqual(['preset:tape-echo:Three heads'])
    expect(changed).toHaveBeenCalledTimes(1)

    there.noteRecent(deviceKey('chorus'))
    events.tell(RECENT_STORAGE_KEY)
    expect(here.getSnapshot().recent).toEqual(['device:chorus'])
    expect(changed).toHaveBeenCalledTimes(2)

    // A star taken off there is off here.
    there.setStarred(presetKey('tape-echo', 'Three heads'), false)
    events.tell(STARRED_STORAGE_KEY)
    expect(here.getSnapshot().starred.size).toBe(0)
  })

  it('hears only of its own two keys, and of everything being cleared', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    here.setStarred(deviceKey('chorus'), true)
    here.noteRecent(deviceKey('chorus'))
    const events = otherTabs()
    const changed = vi.fn()
    here.subscribe(changed)
    const stop = followOtherTabs(here, events)
    const before = here.getSnapshot()
    events.tell('ambient-live.made')
    // Its own key, with nothing new under it, is no change either.
    events.tell(STARRED_STORAGE_KEY)
    expect(changed).not.toHaveBeenCalled()
    expect(here.getSnapshot()).toBe(before)
    storage.removeItem(STARRED_STORAGE_KEY)
    storage.removeItem(RECENT_STORAGE_KEY)
    events.tell(null)
    expect(here.getSnapshot().starred.size).toBe(0)
    expect(here.getSnapshot().recent).toEqual([])
    expect(changed).toHaveBeenCalledTimes(1)
    stop()
    expect(events.listening()).toBe(0)
  })

  it('reads what the other tab wrote under the id and the spelling of today', () => {
    const storage = memoryStorage()
    const here = createPickPrefs(storage)
    const events = otherTabs()
    followOtherTabs(here, events)
    // A tab opened before an effect was renamed still writes its former id, and one name with two spaces.
    storage.setItem(STARRED_STORAGE_KEY, JSON.stringify(['device:dattorro', 'preset:repeat:My  echo', 'device:plate-reverb']))
    storage.setItem(RECENT_STORAGE_KEY, JSON.stringify(Array.from({ length: RECENT_LIMIT + 4 }, (_, i) => `device:d${i}`)))
    events.tell(STARRED_STORAGE_KEY)
    expect([...here.getSnapshot().starred]).toEqual(['device:plate-reverb', presetKey('repeat', 'My echo')])
    expect(here.getSnapshot().recent).toHaveLength(RECENT_LIMIT)
    expect(here.getSnapshot().recent[0]).toBe('device:d0')
    // Unheard of, the same holds for the list a change starts from.
    storage.setItem(STARRED_STORAGE_KEY, JSON.stringify(['device:dattorro', 'preset:repeat:Other  one']))
    here.setStarred(deviceKey('chorus'), true)
    expect(kept(storage, STARRED_STORAGE_KEY)).toEqual(['device:plate-reverb', 'preset:repeat:Other one', 'device:chorus'])
  })

  it('keeps what it holds once its own writes fail: nothing in storage has it', () => {
    const storage = memoryStorage()
    let full = false
    const failing = {
      ...storage,
      setItem: (key: string, value: string) => {
        if (full) throw new Error('full')
        storage.setItem(key, value)
      },
    }
    const here = createPickPrefs(failing)
    const events = otherTabs()
    followOtherTabs(here, events)
    here.setStarred(deviceKey('chorus'), true)
    full = true
    here.setStarred(deviceKey('phaser'), true)
    here.noteRecent(deviceKey('phaser'))
    // Neither the next change nor word from the other tab takes away what only this tab has.
    events.tell(STARRED_STORAGE_KEY)
    events.tell(null)
    here.setStarred(deviceKey('flanger'), true)
    expect([...here.getSnapshot().starred]).toEqual(['device:chorus', 'device:phaser', 'device:flanger'])
    expect(here.getSnapshot().recent).toEqual(['device:phaser'])
    // Once a write goes through again, storage has all of it and is read as before.
    full = false
    here.setStarred(deviceKey('flanger'), false)
    expect(kept(storage, STARRED_STORAGE_KEY)).toEqual(['device:chorus', 'device:phaser'])
    createPickPrefs(storage).setStarred(deviceKey('delay'), true)
    events.tell(STARRED_STORAGE_KEY)
    expect([...here.getSnapshot().starred]).toEqual(['device:chorus', 'device:phaser', 'device:delay'])
  })

  it('holds its stars for the visit where there is no storage at all', () => {
    const prefs = createPickPrefs(null)
    prefs.setStarred(deviceKey('chorus'), true)
    prefs.setStarred(deviceKey('phaser'), true)
    prefs.noteRecent(deviceKey('chorus'))
    prefs.noteRecent(deviceKey('phaser'))
    prefs.reload()
    expect([...prefs.getSnapshot().starred]).toEqual(['device:chorus', 'device:phaser'])
    expect(prefs.getSnapshot().recent).toEqual(['device:phaser', 'device:chorus'])
  })
})
