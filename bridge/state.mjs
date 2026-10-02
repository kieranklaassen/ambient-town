// The bridge's state file, bridge.json: where the bridge listens, the token an
// agent shows it, and the tools the page last said it has. It is how the stdio
// server finds a running bridge, and how an agent can still list the tools
// while the app is closed.
//
//   ~/.ambient-live/bridge.json     { version: 1, port, token, tools?, instructions? }
//
// AMBIENT_LIVE_HOME names another directory; a `stateDir` passed in wins over both.

import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'

/** The directory the state file lives in. */
export function stateDirOf(stateDir) {
  // An empty AMBIENT_LIVE_HOME is no directory: the token must not land in whatever folder this runs in.
  return stateDir || process.env.AMBIENT_LIVE_HOME || join(homedir(), '.ambient-live')
}

/** The state file itself. */
export function stateFileOf(stateDir) {
  return join(stateDirOf(stateDir), 'bridge.json')
}

/** What the state file holds, or null when it is missing, unreadable or not JSON. */
export function readState(stateDir) {
  try {
    const state = JSON.parse(readFileSync(stateFileOf(stateDir), 'utf8'))
    return state && typeof state === 'object' && !Array.isArray(state) ? state : null
  } catch {
    return null
  }
}

/** Merges `patch` into the state file and returns what it now holds. */
export function writeState(stateDir, patch) {
  const dir = stateDirOf(stateDir)
  const file = stateFileOf(stateDir)
  const state = { ...readState(stateDir), ...patch, version: 1 }
  // The token is a password: the folder and the file are the owner's alone.
  mkdirSync(dir, { recursive: true, mode: 0o700 })
  // Written beside the file and moved over it, so a reader never sees half of it.
  const temp = `${file}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
  try {
    writeFileSync(temp, `${JSON.stringify(state, null, 1)}\n`, { mode: 0o600 })
    renameSync(temp, file)
  } catch (error) {
    rmSync(temp, { force: true })
    throw error
  }
  return state
}

/** The token in the state file; made and stored the first time. */
export function ensureToken(stateDir) {
  const existing = readState(stateDir)?.token
  if (typeof existing === 'string' && existing.length > 0) return existing
  const token = randomBytes(32).toString('hex')
  writeState(stateDir, { token })
  return token
}
