// What a Mac allows the app, with stand-ins for the system: nothing here
// reads a microphone's state, opens System Settings or quits anything, and
// the one file that is opened is in a folder of the test's own.

import assert from 'node:assert/strict'
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import { KEPT_FILE, MacPrivacy, PANES, PERMISSIONS, filesAllowed } from '../mac-privacy.mjs'
import { KEPT_OUT, WatchedFolder } from '../watched-folder.mjs'

const refusal = (code) => Object.assign(new Error(code), { code })

/**
 * A Mac: how its microphone stands, in the system's words (`microphone`),
 * what the person answers when the Mac asks (`answers`), how the kept folders
 * stand (`files`), whether a folder of the app's own is kept from it
 * (`keptOut`), and whether System Settings opens (`opens`). Everything that
 * was asked, looked into, opened and told is kept.
 */
function mac({ microphone = 'granted', answers = 'granted', files = 'allowed', keptOut = false, opens = true } = {}) {
  const there = { microphone, files, keptOut, asked: 0, looked: 0, opened: [], reopened: 0, told: [] }
  const privacy = new MacPrivacy({
    microphone: {
      status: () => there.microphone,
      ask: async () => {
        there.asked += 1
        there.microphone = answers
        return answers === 'granted'
      },
    },
    files: async () => {
      there.looked += 1
      return there.files
    },
    wantsFiles: () => there.keptOut,
    open: async (address) => {
      if (!opens) throw new Error('no handler for the address')
      there.opened.push(address)
    },
    reopen: () => {
      there.reopened += 1
    },
    onChange: (status) => there.told.push(status),
  })
  return { there, privacy }
}

describe('how things stand', () => {
  it('is unknown until the app has looked, and says nothing went wrong', () => {
    const { privacy } = mac()
    assert.deepEqual(privacy.status(), { microphone: 'unknown', files: 'unknown', error: null })
  })

  for (const [said, stands] of [
    ['granted', 'allowed'],
    ['denied', 'refused'],
    ['not-determined', 'unasked'],
    ['restricted', 'managed'],
    ['something new', 'unknown'],
  ]) {
    it(`reads a microphone the system calls ${said} as ${stands}`, async () => {
      const { privacy } = mac({ microphone: said })
      assert.equal((await privacy.look()).microphone, stands)
    })
  }

  it('does not look into the kept folders while no folder of the app is kept from it', async () => {
    const { there, privacy } = mac({ files: 'refused' })
    assert.deepEqual(await privacy.look(), { microphone: 'allowed', files: 'unknown', error: null })
    assert.equal(there.looked, 0)
  })

  it('looks into them while one is, and says what it found', async () => {
    const { there, privacy } = mac({ files: 'refused', keptOut: true })
    assert.equal((await privacy.look()).files, 'refused')
    // Allowed since, and the app started again: the folder reads, and nothing is looked into any more.
    there.files = 'allowed'
    assert.equal((await privacy.look()).files, 'allowed')
    there.keptOut = false
    there.files = 'refused'
    assert.equal((await privacy.look()).files, 'allowed')
    assert.equal(there.looked, 2)
  })

  it('tells of a change once, and not of a look that found the same', async () => {
    const { there, privacy } = mac({ microphone: 'denied' })
    await privacy.look()
    await privacy.look()
    assert.deepEqual(there.told, [{ microphone: 'refused', files: 'unknown', error: null }])
    there.microphone = 'granted'
    await privacy.look()
    assert.equal(there.told.length, 2)
    assert.equal(there.told[1].microphone, 'allowed')
  })

  it('answers two looks asked at once with one', async () => {
    const { there, privacy } = mac({ keptOut: true })
    const [first, second] = await Promise.all([privacy.look(), privacy.look()])
    assert.deepEqual(first, second)
    assert.equal(there.looked, 1)
  })

  it('leaves what it knew when the system does not say', async () => {
    const privacy = new MacPrivacy({
      microphone: {
        status: () => {
          throw new Error('not on this system')
        },
        ask: async () => false,
      },
      files: async () => {
        throw new Error('nor this')
      },
      wantsFiles: () => true,
      open: async () => {},
      reopen: () => {},
    })
    assert.deepEqual(await privacy.look(), { microphone: 'unknown', files: 'unknown', error: null })
  })

  it('hands out a copy: what the page is told is not what is kept', async () => {
    const { privacy } = mac()
    const status = await privacy.look()
    status.microphone = 'refused'
    assert.equal(privacy.status().microphone, 'allowed')
  })
})

describe('asking for the microphone', () => {
  it('has the Mac ask while it has not, and says what the person answered', async () => {
    const { there, privacy } = mac({ microphone: 'not-determined', answers: 'granted' })
    assert.equal((await privacy.ask('microphone')).microphone, 'allowed')
    assert.equal(there.asked, 1)
    assert.deepEqual(there.opened, [])
  })

  it('says a refusal the person gave the Mac', async () => {
    const { there, privacy } = mac({ microphone: 'not-determined', answers: 'denied' })
    assert.deepEqual(await privacy.ask('microphone'), { microphone: 'refused', files: 'unknown', error: null })
    assert.deepEqual(there.opened, [])
  })

  it('opens System Settings at the microphone once it was refused: the Mac does not ask twice', async () => {
    const { there, privacy } = mac({ microphone: 'denied' })
    assert.equal((await privacy.ask('microphone')).microphone, 'refused')
    assert.equal(there.asked, 0)
    assert.deepEqual(there.opened, [PANES.microphone])
  })

  it('leaves alone one that whoever manages the Mac keeps off: no switch of the person’s changes it', async () => {
    const { there, privacy } = mac({ microphone: 'restricted' })
    assert.equal((await privacy.ask('microphone')).microphone, 'managed')
    assert.equal(there.asked, 0)
    assert.deepEqual(there.opened, [])
  })

  it('leaves alone what is allowed', async () => {
    const { there, privacy } = mac()
    assert.equal((await privacy.ask('microphone')).microphone, 'allowed')
    assert.equal(there.asked, 0)
    assert.deepEqual(there.opened, [])
  })

  it('goes on when the Mac’s dialog does not come', async () => {
    const privacy = new MacPrivacy({
      microphone: {
        status: () => 'not-determined',
        ask: async () => {
          throw new Error('no dialog')
        },
      },
      files: async () => 'unknown',
      open: async () => {},
      reopen: () => {},
    })
    assert.deepEqual(await privacy.ask('microphone'), { microphone: 'unasked', files: 'unknown', error: null })
  })
})

describe('asking for the folders', () => {
  it('looks into them from then on, and opens System Settings at Full Disk Access when the app is kept out', async () => {
    const { there, privacy } = mac({ files: 'refused' })
    assert.equal((await privacy.ask('files')).files, 'refused')
    assert.deepEqual(there.opened, [PANES.files])
    // Pressed for once, they are looked into at every look, whether or not a folder is kept from the app.
    there.files = 'allowed'
    assert.equal((await privacy.look()).files, 'allowed')
  })

  it('opens it there when nothing could be told', async () => {
    const { there, privacy } = mac({ files: 'unknown' })
    await privacy.ask('files')
    assert.deepEqual(there.opened, [PANES.files])
  })

  it('leaves alone what is allowed', async () => {
    const { there, privacy } = mac({ files: 'allowed' })
    assert.equal((await privacy.ask('files')).files, 'allowed')
    assert.deepEqual(there.opened, [])
  })

  it('looks into them though a look that had begun did not', async () => {
    const { there, privacy } = mac({ files: 'refused' })
    const earlier = privacy.look()
    const asked = privacy.ask('files')
    assert.equal((await earlier).files, 'unknown')
    assert.equal((await asked).files, 'refused')
    assert.equal(there.looked, 1)
  })

  it('says so when System Settings does not open, and no more once it does', async () => {
    const { there, privacy } = mac({ files: 'refused', opens: false })
    const status = await privacy.ask('files')
    assert.equal(status.error, 'System Settings did not open. It is under the Apple menu: Privacy & Security.')
    assert.equal(there.told.at(-1).error, status.error)
    const { privacy: other } = mac({ files: 'refused' })
    assert.equal((await other.ask('files')).error, null)
  })
})

describe('what is neither', () => {
  it('is left alone, whatever it is called', async () => {
    const { there, privacy } = mac({ microphone: 'denied', files: 'refused', keptOut: true })
    for (const name of ['camera', '', 'constructor', '__proto__', undefined, 7]) await privacy.ask(name)
    assert.deepEqual(there.opened, [])
    assert.equal(there.asked, 0)
    assert.deepEqual(PERMISSIONS, ['microphone', 'files'])
  })
})

describe('reopening the app', () => {
  it('is handed on, and clears what went wrong before', async () => {
    const { there, privacy } = mac({ files: 'refused', opens: false })
    await privacy.ask('files')
    assert.equal(privacy.reopen().error, null)
    assert.equal(there.reopened, 1)
  })

  it('says why when a window kept the app open', () => {
    const { there, privacy } = mac()
    privacy.reopen()
    privacy.reopenHeld()
    assert.equal(
      privacy.status().error,
      'The app did not reopen: it is still sending something. Reopen it once that is done, or quit it and open it again.',
    )
    assert.equal(there.told.at(-1).error, privacy.status().error)
  })
})

describe('filesAllowed', () => {
  let home
  beforeEach(() => {
    home = mkdtempSync(join(tmpdir(), 'ambient-town-privacy-'))
  })
  afterEach(() => rmSync(home, { recursive: true, force: true }))

  it('is allowed when the kept file opens, and reads nothing of it', async () => {
    mkdirSync(dirname(join(home, KEPT_FILE)), { recursive: true })
    writeFileSync(join(home, KEPT_FILE), 'what the Mac keeps')
    assert.equal(await filesAllowed(home), 'allowed')

    const opened = []
    const open = async (path, flags) => {
      opened.push([path, flags])
      return { close: async () => opened.push('closed') }
    }
    assert.equal(await filesAllowed(home, { open }), 'allowed')
    assert.deepEqual(opened, [[join(home, KEPT_FILE), 'r'], 'closed'])
  })

  it('is refused when the system says the app may not', async () => {
    for (const code of ['EPERM', 'EACCES']) {
      assert.equal(await filesAllowed(home, { open: async () => Promise.reject(refusal(code)) }), 'refused')
    }
  })

  it('is unknown when the file is not there to tell by', async () => {
    assert.equal(await filesAllowed(home), 'unknown')
    assert.equal(await filesAllowed(home, { open: async () => Promise.reject(refusal('EIO')) }), 'unknown')
  })

  it('looks in the Mac’s own record of what is allowed', () => {
    assert.equal(KEPT_FILE, join('Library', 'Application Support', 'com.apple.TCC', 'TCC.db'))
  })
})

describe('the watched folder’s line for a folder the Mac keeps the app out of', () => {
  let dir
  beforeEach(() => {
    dir = mkdtempSync(join(tmpdir(), 'ambient-town-privacy-'))
  })
  afterEach(() => rmSync(dir, { recursive: true, force: true }))

  /** A watched folder on `platform` whose folder the system answers `code` for. */
  async function unread(platform, code) {
    writeFileSync(join(dir, 'watched-folder.json'), JSON.stringify({ version: 1, folder: join(dir, 'recordings'), names: {} }))
    const watched = new WatchedFolder({
      dir,
      platform,
      fs: { readdir: async () => Promise.reject(refusal(code)), stat: async () => Promise.reject(refusal(code)) },
      watch: () => ({ close: () => {} }),
    })
    await watched.look()
    const { error } = watched.status()
    watched.close()
    return error
  }

  it('begins as the shell tells it by, on a Mac alone', async () => {
    assert.equal((await unread('darwin', 'EPERM')).startsWith(KEPT_OUT), true)
    assert.equal((await unread('darwin', 'EACCES')).startsWith(KEPT_OUT), true)
    assert.equal((await unread('linux', 'EPERM')).startsWith(KEPT_OUT), false)
  })

  it('does not begin so for a folder that is not there', async () => {
    assert.equal((await unread('darwin', 'ENOENT')).startsWith(KEPT_OUT), false)
  })

  it('is told by the same words on the page, which has the presses under such a folder', () => {
    const page = fileURLToPath(new URL('../../app/frontend/pages/live/app-privacy.ts', import.meta.url))
    assert.equal(readFileSync(page, 'utf8').includes(`export const KEPT_OUT_LINE = '${KEPT_OUT}'`), true)
  })
})
