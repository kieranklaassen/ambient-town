// The API key the desktop app's agent window runs on, and where it comes from.
//
// Nobody should have to set anything up, so the app looks on this machine, in
// this order, and uses the first key it finds:
//
//   given         a key the person gave the app itself: ~/.ambient-live/agent.json
//   environment   ANTHROPIC_API_KEY in the environment the app was started from
//   shell         ANTHROPIC_API_KEY as a login shell sets it (an app opened from
//                 the Finder never sees what ~/.zshrc exports)
//   claude-code   ANTHROPIC_API_KEY in the "env" of Claude Code's own settings,
//                 ~/.claude/settings.json
//
// The last three are what the app finds by itself, and Settings can switch
// them off. A key the person gave is used either way.
//
// What it leaves alone, on purpose: a Claude Code login. Signing in to Claude
// Code with a Claude subscription leaves a login token (in the Keychain on a
// Mac, and `claude setup-token` prints a long-lived one). Anthropic keeps
// those for Claude Code and its own apps; another program is to use an API
// key from the Claude Console (code.claude.com/docs/en/legal-and-compliance,
// "Authentication and credential use"). So the app never opens Claude Code's
// credentials, and a login token that turns up where a key should be is
// passed over and said so.
//
// The key stays in this process. The page is told where it came from and its
// last four characters, never the key. It leaves the computer for Anthropic,
// and for the person's own account when they have the app send it there
// (`account-key.mjs`).
//
// AMBIENT_LIVE_HOME names another directory than ~/.ambient-live, as it does
// for the bridge. The same file keeps the model the person picked for the
// agent (`agent-model.mjs`).

import { spawn } from 'node:child_process'
import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { homedir, userInfo } from 'node:os'
import { basename, join } from 'node:path'

import { stateDirOf } from '../bridge/state.mjs'

/** How long a login shell gets to say what it exports; a slow one is left be. */
export const SHELL_TIMEOUT_MS = 5000

const KEY_NAME = 'ANTHROPIC_API_KEY'
/** Set beside a key, it says the key is for a gateway and not for Anthropic. */
const BASE_NAME = 'ANTHROPIC_BASE_URL'
/** Claude Code's long-lived login, by name: only ever noticed, never read. */
const LOGIN_NAME = 'CLAUDE_CODE_OAUTH_TOKEN'

/**
 * What a value found where a key should be is: an API key, a Claude Code
 * login token (`sk-ant-oat…`, or the `sk-ant-ort…` that renews one), a
 * Console admin key, which cannot ask a model anything, or nothing of use.
 */
export function kindOf(value) {
  if (typeof value !== 'string') return null
  const text = value.trim()
  if (!/^sk-ant-[A-Za-z0-9_-]{8,}$/.test(text)) return null
  if (/^sk-ant-o[ar]t/.test(text)) return 'login'
  if (/^sk-ant-admin/.test(text)) return 'admin'
  return 'key'
}

/** The end of a key, to tell one from another by; the rest is never shown. */
export function hintOf(key) {
  return `…${key.slice(-4)}`
}

/** True when a key set beside `baseUrl` is for Anthropic itself. */
function forAnthropic(baseUrl) {
  if (typeof baseUrl !== 'string' || baseUrl.trim() === '') return true
  try {
    return new URL(baseUrl).hostname === 'api.anthropic.com'
  } catch {
    return false
  }
}

function agentFileOf(stateDir) {
  return join(stateDirOf(stateDir), 'agent.json')
}

/** A model as Anthropic names one. The file is the person's to edit, so a name is checked before it is asked for. */
const MODEL_NAME = /^claude-[a-z0-9.-]{1,80}$/

/**
 * What the person has told the app: the key they gave it, whether it may look
 * for one itself, and the model they picked for it (`agent-model.mjs`); null
 * where they picked none.
 */
export function readGiven(stateDir) {
  let kept = null
  try {
    kept = JSON.parse(readFileSync(agentFileOf(stateDir), 'utf8'))
  } catch {
    // Missing or unreadable: nothing was given, and looking is on.
  }
  const key = typeof kept?.key === 'string' ? kept.key.trim() : null
  return {
    key: kindOf(key) === 'key' ? key : null,
    automatic: kept?.automatic !== false,
    model: typeof kept?.model === 'string' && MODEL_NAME.test(kept.model) ? kept.model : null,
  }
}

/** Merges `patch` into agent.json; a null `key` forgets it, a null `model` unpicks it. */
export function writeGiven(stateDir, patch) {
  const dir = stateDirOf(stateDir)
  const file = agentFileOf(stateDir)
  const { key, automatic, model } = { ...readGiven(stateDir), ...patch }
  // The key is a password: the folder and the file are the owner's alone.
  mkdirSync(dir, { recursive: true, mode: 0o700 })
  // Written beside the file and moved over it, so a reader never sees half of it.
  const temp = `${file}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
  try {
    const kept = { version: 1, automatic, ...(model ? { model } : {}), ...(key ? { key } : {}) }
    writeFileSync(temp, `${JSON.stringify(kept, null, 1)}\n`, { mode: 0o600 })
    renameSync(temp, file)
  } catch (error) {
    rmSync(temp, { force: true })
    throw error
  }
}

/** The lines between the two marks, whatever the shell's own files printed around them. */
export function parseShellAnswer(text, mark, names) {
  const lines = text.split(/\r?\n/)
  const start = lines.indexOf(mark)
  const end = lines.indexOf(mark, start + 1)
  if (start < 0 || end !== start + 1 + names.length) return {}
  return Object.fromEntries(
    names.map((name, index) => [name, lines[start + 1 + index]]).filter(([, value]) => value !== ''),
  )
}

/** The person's shell: the one the environment names, else the one their account has. */
function shellOf(env) {
  if (env.SHELL) return env.SHELL
  try {
    return userInfo().shell || null
  } catch {
    return null
  }
}

/**
 * What a login shell exports under `names`. An app started from the Finder
 * or the Dock gets launchd's environment, which knows nothing of ~/.zshrc, so
 * the shell is started once, as a terminal would start it, and asked.
 * Resolves to {} where there is no such shell, or it fails or takes too long.
 */
export function readShellEnvironment(
  names,
  { env = process.env, platform = process.platform, timeoutMs = SHELL_TIMEOUT_MS } = {},
) {
  const shell = platform === 'win32' ? null : shellOf(env)
  if (!shell) return Promise.resolve({})
  const mark = `ambient-town-${randomBytes(8).toString('hex')}`
  const shellName = basename(shell)
  // printf reads the same in zsh, bash and fish. "${NAME-}" is an empty line
  // where there is no such name, so a shell the person's own files put under
  // `set -u` answers instead of stopping; fish, where a name never is unset,
  // has no such form and needs none.
  const read = (name) => (shellName === 'fish' ? `"$${name}"` : `"\${${name}-}"`)
  // An empty line first: the shell's own files may have printed something and not ended the line
  // (the terminal's title, a greeting), and the mark is only found on a line of its own.
  const script = `printf '%s\\n' ${["''", mark, ...names.map(read), mark].join(' ')}`
  // zsh, bash and fish read the person's own files only when interactive.
  const flags = /^(zsh|bash|fish)$/.test(shellName) ? '-ilc' : '-lc'
  return new Promise((resolve) => {
    let out = ''
    let child
    const finish = (found) => {
      clearTimeout(timer)
      resolve(found)
    }
    const timer = setTimeout(() => {
      try {
        // Its own group, so whatever its files started goes with it.
        process.kill(-child.pid, 'SIGKILL')
      } catch {
        child?.kill('SIGKILL')
      }
      finish({})
    }, timeoutMs)
    try {
      child = spawn(shell, [flags, script], {
        // No terminal to take over, nothing to wait on at a prompt, and no update check from oh-my-zsh.
        detached: true,
        stdio: ['ignore', 'pipe', 'ignore'],
        env: { ...env, DISABLE_AUTO_UPDATE: 'true' },
      })
    } catch {
      finish({})
      return
    }
    child.stdout.setEncoding('utf8')
    child.stdout.on('data', (chunk) => {
      out += chunk
    })
    child.on('error', () => finish({}))
    child.on('close', () => finish(parseShellAnswer(out, mark, names)))
  })
}

/** The "env" of Claude Code's user settings: what it sets for every session it starts. */
function claudeCodeEnvironment({ env, home }) {
  try {
    const settings = JSON.parse(
      readFileSync(join(env.CLAUDE_CONFIG_DIR || join(home, '.claude'), 'settings.json'), 'utf8'),
    )
    return settings?.env && typeof settings.env === 'object' ? settings.env : {}
  } catch {
    return {}
  }
}

/**
 * Looks for a key and says where it was. `passed` names what was seen and
 * left alone: `login` a Claude Code login, `gateway` a key that is for a
 * gateway named beside it, `admin` a Console admin key.
 */
export async function findKey({
  env = process.env,
  home = homedir(),
  stateDir,
  platform = process.platform,
  shellEnvironment = readShellEnvironment,
} = {}) {
  const { key: given, automatic } = readGiven(stateDir)
  const passed = new Set()
  const none = { key: null, source: null, automatic, passed: [] }
  if (given) return { ...none, key: given, source: 'given' }
  if (!automatic) return none

  /** The key among `values`, when it is one for Anthropic; otherwise what it was is noted. */
  const keyIn = (values) => {
    if (LOGIN_NAME in values) passed.add('login')
    const kind = kindOf(values[KEY_NAME])
    if (kind === 'key' && forAnthropic(values[BASE_NAME])) return values[KEY_NAME].trim()
    if (kind) passed.add(kind === 'key' ? 'gateway' : kind)
    return null
  }

  const places = [
    ['environment', () => env],
    ['shell', () => shellEnvironment([KEY_NAME, BASE_NAME], { env, platform })],
    ['claude-code', () => claudeCodeEnvironment({ env, home })],
  ]
  for (const [source, read] of places) {
    const key = keyIn(await read())
    if (key) return { ...none, key, source }
  }
  return { ...none, passed: [...passed] }
}

/**
 * The key the app runs its agent on, as the shell holds it: found once at
 * launch and again whenever the person changes something or asks.
 */
export class AgentKey {
  #options
  #found = null

  constructor(options = {}) {
    this.#options = options
  }

  /** Looks again in every place. */
  look() {
    this.#found = findKey(this.#options).catch(() => ({ key: null, source: null, automatic: true, passed: [] }))
    return this.status()
  }

  /** The key itself, for the request to Anthropic and for the account it is sent to, nothing else; null when there is none. */
  async key() {
    return (await (this.#found ?? (this.look(), this.#found))).key
  }

  /** What the page may know: where the key came from and how it ends. */
  async status() {
    const { key, source, automatic, passed } = await (this.#found ?? (this.look(), this.#found))
    return { available: key !== null, source, hint: key ? hintOf(key) : null, automatic, passed }
  }

  /** Whether the app looks for a key by itself. */
  setAutomatic(automatic) {
    writeGiven(this.#options.stateDir, { automatic: automatic === true })
    return this.look()
  }

  /**
   * Keeps `text` as the app's own key when it is one. `refused` says why it
   * was not kept: `login` and `admin` as in `kindOf`, `nothing` anything else.
   */
  async give(text) {
    const kind = kindOf(text)
    if (kind !== 'key') return { ...(await this.status()), refused: kind ?? 'nothing' }
    writeGiven(this.#options.stateDir, { key: text.trim() })
    return { ...(await this.look()), refused: null }
  }

  /** Lets the given key go; the app is back to what it finds. */
  forget() {
    writeGiven(this.#options.stateDir, { key: null })
    return this.look()
  }
}
