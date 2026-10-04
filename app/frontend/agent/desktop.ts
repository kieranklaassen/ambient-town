// The agent window's model in the desktop app.
//
// There is no server there, so the shell asks the model itself, with an API
// key it found on the person's machine (`desktop/agent-key.mjs`,
// `desktop/agent-turn.mjs`). The key never comes to the page: all the page
// learns is where it came from and its last four characters. This is the
// page's end of that: `findDesktopAgent` is what the preload script set, and
// `desktopSendTurn` stands where the request to the Rails app does.

import { ChatError, type SendTurn, type TurnReply, type TurnRequest } from './chat'

/**
 * Where the key in use was found: `given` the person gave it to the app,
 * `environment` ANTHROPIC_API_KEY where the app was started, `shell` the same
 * as a login shell sets it, `claude-code` the env of Claude Code's settings.
 */
export type KeySource = 'given' | 'environment' | 'shell' | 'claude-code'

/**
 * What was seen and left alone: `login` a Claude Code login, which is for
 * Claude Code only, `gateway` a key for a gateway named beside it, `admin` a
 * Console admin key, which cannot ask a model anything.
 */
export type KeyPassed = 'login' | 'gateway' | 'admin'

/** A model Settings offers: the name Anthropic knows it by, and the one a person does. */
export interface AgentModel {
  id: string
  name: string
  /** How it stands beside the others; none for a model the list does not know. */
  note?: string
}

/**
 * Where the model in use came from: `chosen` it was picked in Settings,
 * `environment` AMBIENT_LIVE_AGENT_MODEL names it, `default` neither.
 */
export type ModelFrom = 'chosen' | 'environment' | 'default'

/**
 * The API key the signed-in account keeps on its server, for the agent on the
 * site to ask with: whether it keeps one, and how that one ends.
 */
export interface AccountKeyKept {
  kept: boolean
  hint: string | null
}

export interface AgentKeyStatus {
  /** There is a key, so the window can talk. */
  available: boolean
  source: KeySource | null
  /** How the key ends, to tell it from another; never more of it. */
  hint: string | null
  /** The app looks for a key by itself. Off, only one the person gave counts. */
  automatic: boolean
  passed: readonly KeyPassed[]
  /** The model the shell asks. */
  model: string
  modelFrom: ModelFrom
  /** The models there are to pick from, the one in use among them. */
  models: readonly AgentModel[]
  /**
   * What the account keeps, as far as the shell has asked its server. Null
   * or left out while nobody is signed in, there is no server, or it has not
   * answered yet.
   */
  account?: AccountKeyKept | null
}

/** What came of giving the app the key on the clipboard, or of a change it could not keep. */
export interface AgentKeyAnswer extends AgentKeyStatus {
  /** Why the clipboard was not kept: what it held, as in `KeyPassed`, or `nothing` like a key. */
  refused?: 'login' | 'admin' | 'nothing' | null
  /** Why the change was not kept, in the system's words. */
  failed?: string
  /** Why the account was not asked or told what the press meant it to be, in a sentence. */
  accountFailed?: string
}

/**
 * `account` asks the server what the account keeps, `send` gives the account
 * the key the app is using, and `forget-account` has the account forget its
 * own. `clipboard` sends the key it keeps to the account too, signed in.
 */
export type AgentKeyAction =
  | 'status'
  | 'look'
  | 'automatic'
  | 'manual'
  | 'clipboard'
  | 'forget'
  | 'account'
  | 'send'
  | 'forget-account'

type TurnAnswer = { reply: TurnReply } | { error: string; status: number } | { stopped: true } | null

/** `ambientLiveDesktop.agent`, as the preload script exposes it. */
export interface DesktopAgent {
  key: (action: AgentKeyAction) => Promise<AgentKeyAnswer | null>
  /** Picks the model asked from the next request on; one that is not on offer changes nothing. */
  model: (id: string) => Promise<AgentKeyAnswer | null>
  turn: (id: string, request: TurnRequest) => Promise<TurnAnswer>
  stop: (id: string) => void
}

/** The shell's agent, in the desktop app; null in a browser. */
export function findDesktopAgent(): DesktopAgent | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { agent?: Partial<DesktopAgent> } }).ambientLiveDesktop?.agent
  return candidate &&
    typeof candidate.key === 'function' &&
    typeof candidate.model === 'function' &&
    typeof candidate.turn === 'function' &&
    typeof candidate.stop === 'function'
    ? (candidate as DesktopAgent)
    : null
}

let turns = 0

/** Asks the shell for the model's next message, as `sendTurn` asks the Rails app. */
export function desktopSendTurn(agent: DesktopAgent): SendTurn {
  return async (request, signal) => {
    signal.throwIfAborted()
    turns += 1
    const id = `turn-${turns}`
    const stop = () => agent.stop(id)
    signal.addEventListener('abort', stop, { once: true })
    let answer: TurnAnswer
    try {
      answer = await agent.turn(id, request)
    } catch {
      throw new ChatError('The app could not ask the model. Try again.', 0)
    } finally {
      signal.removeEventListener('abort', stop)
    }
    signal.throwIfAborted()
    if (answer && 'reply' in answer) return answer.reply
    if (answer && 'error' in answer) throw new ChatError(answer.error, answer.status)
    throw new ChatError('The app could not ask the model. Try again.', 0)
  }
}
