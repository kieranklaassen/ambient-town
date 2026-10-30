// The link to the saved session on the field, as the browser keeps it: which
// account it was made under, a piece that is someone else's kept where a
// page of the build before this one reads no link at all, and what a page
// that starts makes of a link whose piece is not the one kept beside it.

import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { earlierSessionLinkOf } from '@/test/earlier-build'

import { Arrangement } from './arrangement'
import { storeArrangement } from './arrangement-storage'
import { SESSION_LINK_KEY, keptLink, readSessionLink, storeSessionLink, type SessionLink } from './session-link'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  /** What is kept of the link, as it was parsed. */
  const kept = () => JSON.parse(items.get(SESSION_LINK_KEY) ?? 'null') as unknown
  return { storage, items, kept }
}

/** The opaque id of the account the links were made under. */
const SAM = '5a3c9e1b7d2f4a60'

const OWN: SessionLink = {
  id: 4,
  file: null,
  name: 'Rain study',
  edited: true,
  revision: 3,
  behind: false,
  account: SAM,
  shared: null,
  mark: null,
}

/** Robin's piece, opened here at its second save. */
const SHARED: SessionLink = {
  id: 7,
  file: null,
  name: 'Evening',
  edited: false,
  revision: 2,
  behind: false,
  account: SAM,
  shared: { by: 'Robin' },
  mark: 'mark-1',
}

describe('the link to a piece that is someone else’s, as it is kept', () => {
  it('is no link to a page of the build before, and only its file where it is on one', () => {
    const { storage, kept } = memoryStorage()
    storeSessionLink(storage, SHARED)
    expect(earlierSessionLinkOf(kept())).toBeNull()

    // In the Mac app the piece may be on a file too: that build keeps the file, and nothing of the account.
    const onFile = { ...SHARED, file: '/music/Evening.ambient', edited: true, behind: true }
    storeSessionLink(storage, onFile)
    expect(earlierSessionLinkOf(kept())).toEqual({
      id: null,
      file: '/music/Evening.ambient',
      name: 'Evening',
      edited: true,
      revision: null,
      behind: false,
    })
    // This build reads all of it back.
    expect(readSessionLink(storage)).toEqual(onFile)
  })

  it('is read back with its id and revision where an own link has them, and kept with neither at the top', () => {
    const { storage, kept } = memoryStorage()
    storeSessionLink(storage, SHARED)
    expect(kept()).toEqual({
      id: null,
      file: null,
      name: 'Evening',
      edited: false,
      revision: null,
      behind: false,
      account: SAM,
      shared: { id: 7, revision: 2, by: 'Robin' },
      mark: 'mark-1',
    })
    expect(readSessionLink(storage)).toEqual(SHARED)
  })
})

describe('the account a link was made under', () => {
  it('is kept with an own link, which a page of the build before reads as it always did', () => {
    const { storage, kept } = memoryStorage()
    storeSessionLink(storage, OWN)
    expect(readSessionLink(storage)).toEqual(OWN)
    expect(earlierSessionLinkOf(kept())).toEqual({
      id: 4,
      file: null,
      name: 'Rain study',
      edited: true,
      revision: 3,
      behind: false,
    })
  })

  it('is none for a link kept before links named one, and the link is written back saying so', () => {
    const before = { id: 4, file: null, name: 'Rain study', edited: true, revision: 3, behind: false }
    const { storage, kept } = memoryStorage({ [SESSION_LINK_KEY]: JSON.stringify(before) })

    const link = readSessionLink(storage)
    expect(link).toEqual({ ...before, account: null, shared: null, mark: null })
    storeSessionLink(storage, link)
    expect(kept()).toEqual({ ...before, account: null, shared: null, mark: null })
  })
})

describe('a link to a piece of the account’s own, when the page starts', () => {
  const PLACE = '/music/Rain study.ambient'

  /** A browser that kept `link`, and beside it a piece written with `mark`. */
  function browserWith(link: SessionLink, mark: string | null) {
    const { storage } = memoryStorage()
    storeSessionLink(storage, link)
    storeArrangement(storage, new Arrangement().serialize(), undefined, mark)
    return storage
  }

  it('is cut where the piece kept beside it carries a mark, which only someone else’s piece does: on its file alone where it has one', () => {
    const storage = browserWith(OWN, 'mark-1')
    expect(keptLink(storage)).toBeNull()
    expect(readSessionLink(storage)).toBeNull()

    const onFile = browserWith({ ...OWN, file: PLACE, edited: false, behind: true }, 'mark-1')
    const cut = { ...OWN, id: null, file: PLACE, edited: true, revision: null, behind: false, account: null }
    expect(keptLink(onFile)).toEqual(cut)
    expect(readSessionLink(onFile)).toEqual(cut)
  })

  it('stays where the piece kept beside it carries no mark', () => {
    const storage = browserWith(OWN, null)
    expect(keptLink(storage)).toEqual(OWN)
    expect(readSessionLink(storage)).toEqual(OWN)
  })

  it('is left alone where it names no session of the account, whatever the piece kept beside it carries', () => {
    const onFile = { ...OWN, id: null, file: PLACE, revision: null, account: null }
    const storage = browserWith(onFile, 'mark-1')
    expect(keptLink(storage)).toEqual(onFile)
    expect(readSessionLink(storage)).toEqual(onFile)
  })
})
