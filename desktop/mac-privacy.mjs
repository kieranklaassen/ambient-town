// What a Mac keeps an app from until its owner allows it, as far as this app
// meets it: the microphone, for the live input, and the folders the Mac keeps
// apps out of, for a folder of the app's own in one of them: the one watched
// for voice memos, or one added under Local.
//
// A Mac remembers what it allowed an app by the app's signature. A copy
// signed otherwise than the one before it (the first build signed with a
// Developer ID after ad-hoc ones, or any ad-hoc build after another) is a
// new app to it: what the old copy was allowed is not this copy's. So the
// app says how each stands, asks again where a Mac lets an app ask, and
// takes the person to the place where it does not:
//
//   the microphone   macOS asks the person in a dialog of its own, once. An
//                    app may ask for that dialog while nobody has answered
//                    it. Refused, only System Settings changes it: Privacy &
//                    Security, Microphone.
//   the folders      There is nothing an app can ask. Full Disk Access is
//                    switched on by hand in System Settings, Privacy &
//                    Security. As far as is known an app is put in that
//                    list, switched off, the first time it is kept out of
//                    something; one that is not there is added with the +.
//
// Full Disk Access is the app's only from its next start, and the Mac says
// as much when it is switched on, which is why the app can be reopened from
// here. The app looks again each time its window comes to the front, so what
// was allowed meanwhile shows without a press.
//
// The app looks into nothing it has no use for: whether the Mac lets it into
// the kept folders is asked only while a folder of its own is kept from it,
// or once the person has pressed for it.
//
// Nothing here knows Electron: what reads the microphone's state, asks for
// it, looks into a kept folder, opens System Settings and reopens the app is
// handed in, so the steps run in a test with stand-ins. That is the only way
// they have run: this was written on a machine that is not a Mac. Expect the
// first run to need a correction.

import { open as openFile } from 'node:fs/promises'
import { join } from 'node:path'

/** What can be allowed. */
export const PERMISSIONS = ['microphone', 'files']

/** Where System Settings shows each, as an address the system opens. */
export const PANES = {
  microphone: 'x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone',
  files: 'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles',
}

/** How the microphone stands, from what the system calls it (`systemPreferences.getMediaAccessStatus`). */
const MICROPHONE = {
  granted: 'allowed',
  denied: 'refused',
  // Nobody has answered the system's question yet, so it can still be asked.
  'not-determined': 'unasked',
  // Kept off by whoever manages the Mac: no switch of the person's changes it.
  restricted: 'managed',
}

/**
 * A file in the home folder that a Mac lets an app open only with Full Disk
 * Access: its own record of what is allowed. As far as is known it is there
 * on every Mac, and being kept from it brings up no question of the system's.
 */
export const KEPT_FILE = join('Library', 'Application Support', 'com.apple.TCC', 'TCC.db')

/**
 * Whether the Mac lets the app into the folders it keeps apps out of:
 * `allowed` when the kept file opens, `refused` when the system says the app
 * may not, `unknown` when the file is not there to tell by. Nothing of the
 * file is read.
 */
export async function filesAllowed(home, { file = KEPT_FILE, open = openFile } = {}) {
  try {
    const handle = await open(join(home, file), 'r')
    await handle.close().catch(() => {})
    return 'allowed'
  } catch (error) {
    return error?.code === 'EPERM' || error?.code === 'EACCES' ? 'refused' : 'unknown'
  }
}

const NOT_OPENED = 'System Settings did not open. It is under the Apple menu: Privacy & Security.'
const HELD = 'The app did not reopen: it is still sending something. Reopen it once that is done, or quit it and open it again.'

export class MacPrivacy {
  #microphone
  #files
  #wantsFiles
  /** The person pressed for the folders once: from then on they are looked into at every look. */
  #pressed = false
  #open
  #reopen
  #onChange
  #status = { microphone: 'unknown', files: 'unknown', error: null }
  /** One look at a time: a second one asked for meanwhile is answered by the first. */
  #looking = null
  /** What the pages were last told, as one string: they are told again only of something else. */
  #told = ''

  /**
   * `microphone.status()` answers what the system calls the microphone's
   * state and `microphone.ask()` has the system ask the person; `files()`
   * answers as `filesAllowed` does, and `wantsFiles()` whether a folder of
   * the app's own is kept from it now; `open(address)` opens an address with
   * the system; `reopen()` quits the app and starts it again;
   * `onChange(status)` hears of every change.
   */
  constructor({ microphone, files, wantsFiles = () => false, open, reopen, onChange = () => {} }) {
    this.#microphone = microphone
    this.#files = files
    this.#wantsFiles = wantsFiles
    this.#open = open
    this.#reopen = reopen
    this.#onChange = onChange
  }

  /**
   * How things stand: `microphone` is `allowed`, `refused`, `unasked` (the
   * Mac has not asked the person yet), `managed` (kept off by whoever manages
   * the Mac) or `unknown`; `files`, which is Full Disk Access, is `allowed`,
   * `refused`, or `unknown` while the app has had no cause to look; `error`
   * says in words for the person why the last thing asked of the app here did
   * not happen, or is null.
   */
  status() {
    return { ...this.#status }
  }

  #set(next) {
    this.#status = { ...this.#status, ...next }
    const told = JSON.stringify(this.#status)
    if (told === this.#told) return
    this.#told = told
    this.#onChange(this.status())
  }

  /** Reads both again, and answers how things stand then. A look that fails leaves that one as it was. */
  look() {
    if (this.#looking) return this.#looking
    // Let go of once it has ended, which is never before it is kept here: a look with nothing to wait for ends at once.
    const looking = this.#read().finally(() => {
      if (this.#looking === looking) this.#looking = null
    })
    this.#looking = looking
    return looking
  }

  async #read() {
    const next = {}
    try {
      next.microphone = MICROPHONE[this.#microphone.status()] ?? 'unknown'
    } catch {
      // A system that does not say.
    }
    if (this.#pressed || this.#wantsFiles()) {
      try {
        const files = await this.#files()
        if (files === 'allowed' || files === 'refused' || files === 'unknown') next.files = files
      } catch {
        // Nothing could be told.
      }
    }
    this.#set(next)
    return this.status()
  }

  /**
   * Does what can be done about one of the two, and answers how things stand
   * after it. The microphone, while the Mac has not asked: the Mac asks now,
   * in its own dialog, and this answers once the person has. Anything else
   * that is not allowed: System Settings opens where it is switched on. What
   * is allowed already is left alone, and so is a microphone that whoever
   * manages the Mac keeps off, which no switch of the person's changes, and a
   * name that is neither.
   */
  async ask(permission) {
    if (!PERMISSIONS.includes(permission)) return this.status()
    if (permission === 'files') this.#pressed = true
    // A look that began before this press may not have looked into the folders: this one does.
    await this.#looking
    const now = await this.look()
    if (now[permission] === 'allowed' || now[permission] === 'managed') {
      this.#set({ error: null })
      return this.status()
    }
    if (permission === 'microphone' && now.microphone === 'unasked') {
      try {
        await this.#microphone.ask()
      } catch {
        // The system's dialog did not come: how things stand after it says the rest.
      }
      this.#set({ error: null })
      return this.look()
    }
    let error = null
    try {
      await this.#open(PANES[permission])
    } catch {
      error = NOT_OPENED
    }
    this.#set({ error })
    return this.status()
  }

  /**
   * Quits the app and starts it again, which is when a Mac lets a copy have
   * what was switched on for it. The person's press alone: nothing else calls
   * it. A window that is sending something keeps the app open
   * (`reopenHeld`).
   */
  reopen() {
    this.#set({ error: null })
    this.#reopen()
    return this.status()
  }

  /** The app was asked to reopen and a window kept it open: it says so, and does not reopen later by itself. */
  reopenHeld() {
    this.#set({ error: HELD })
  }
}
