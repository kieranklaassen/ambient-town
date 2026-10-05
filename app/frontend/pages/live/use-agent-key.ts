import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import type { SendTurn } from '@/agent/chat'
import {
  desktopSendTurn,
  findDesktopAgent,
  type AgentKeyAction,
  type AgentKeyAnswer,
  type AgentKeyStatus,
  type DesktopAgent,
} from '@/agent/desktop'

import type { AgentServer } from './use-agent'

/** The key the desktop app's agent window runs on, as Settings shows and changes it. */
export interface AgentKey {
  /** Null until the shell has looked, which takes a moment the first time. */
  status: AgentKeyStatus | null
  /** The shell is looking again or keeping a change. */
  busy: boolean
  /** What came of the last press, when it changed nothing: why the clipboard was not kept, say. */
  note: string | null
  /** Whether the app looks for a key by itself. Each of these resolves once the shell has answered. */
  setAutomatic: (automatic: boolean) => Promise<void>
  lookAgain: () => Promise<void>
  /** Keeps the API key that was copied as the app's own. The shell reads the clipboard; the page never holds the key. */
  useClipboard: () => Promise<void>
  /** Lets the given key go. */
  forget: () => Promise<void>
  /** Picks the model the agent asks, by its name, from the next message on. */
  setModel: (id: string) => Promise<void>
  /**
   * Gives the signed-in account the key the app is using, to keep on its
   * server for the agent on the site. The shell sends it; the page never holds the key.
   */
  sendToAccount: () => Promise<void>
  /** Has the account forget the key it keeps. The app's own key stays. */
  forgetAccountKey: () => Promise<void>
}

/** Why the clipboard was not kept, or the account not told, for the line under the switch. */
export function refusalNote(answer: Pick<AgentKeyAnswer, 'refused' | 'failed' | 'accountFailed'>): string | null {
  if (answer.failed) return `The app could not keep that: ${answer.failed}`
  switch (answer.refused) {
    case 'login':
      return 'That is a Claude Code login, not an API key. The app does not use it.'
    case 'admin':
      return 'That is an admin key. It cannot ask a model anything.'
    case 'nothing':
      return 'No API key on the clipboard. Copy one that starts with sk-ant- first.'
    default:
      // The app did its own part; the account's did not go through.
      return answer.accountFailed ? `Your account: ${answer.accountFailed}` : null
  }
}

interface UseAgentKey {
  /** Null in a browser: the key is the server's business there, or there is no chat. */
  key: AgentKey | null
  /** What the agent window is told in the desktop app; null in a browser. */
  server: AgentServer | null
  /** How the window asks its model in the desktop app; undefined in a browser. */
  send: SendTurn | undefined
}

/**
 * The desktop app's own way to the agent's model: the shell finds an API key
 * on this machine and asks with it. In a browser this is all null and the
 * page asks the Rails app as before.
 */
export function useAgentKey(find: () => DesktopAgent | null = findDesktopAgent, signedIn = false): UseAgentKey {
  const [agent] = useState(find)
  const [shellStatus, setStatus] = useState<AgentKeyStatus | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts the asks: what an answer says of the key is taken from the newest one alone.
  const asks = useRef(0)
  // The asks the shell has not answered yet, and the presses made so far: the line under the
  // switch is the newest press's to clear.
  const out = useRef(0)
  const presses = useRef(0)
  // Counts the changes of who is signed in: what an answer asked before one says of an
  // account is about the last person, and is not held for the next to be shown as theirs.
  const person = useRef({ signedIn, changes: 0 })
  if (person.current.signedIn !== signedIn) person.current = { signedIn, changes: person.current.changes + 1 }

  // `quiet` is for what nobody pressed: it leaves the line under the switch as it is, whatever comes of it.
  const ask = useCallback(
    (request: (agent: DesktopAgent) => Promise<AgentKeyAnswer | null>, quiet = false): Promise<void> => {
      if (!agent) return Promise.resolve()
      const mine = ++asks.current
      const press = quiet ? null : ++presses.current
      const whose = person.current.changes
      out.current += 1
      setBusy(true)
      if (!quiet) setNote(null)
      // What an older press has to say is still said; with nothing to say it leaves the newer one's line.
      const say = (said: string | null) => {
        if (press !== null && (press === presses.current || said !== null)) setNote(said)
      }
      return request(agent)
        .then(
          (answer) => {
            if (!answer) return
            const { refused, failed, accountFailed, ...next } = answer
            const theirs = whose === person.current.changes
            if (mine === asks.current) {
              setStatus(theirs || !next.account ? next : { ...next, account: null })
            } else if (theirs && next.account) {
              // An older ask's answer says of the key how it stood when the shell began on it, which the
              // asks since may have changed: a slow look is not to put "no key" over one given meanwhile.
              // What the account keeps is read once the shell is done, so that much is taken: a slow
              // word from the account's server is not dropped for a quicker ask made after it.
              const { account } = next
              setStatus((held) => held && { ...held, account })
            }
            say(refusalNote({ refused, failed, accountFailed }))
          },
          () => say('The app did not answer. Try again.'),
        )
        .finally(() => {
          out.current -= 1
          if (out.current === 0) setBusy(false)
        })
    },
    [agent],
  )

  const act = useCallback(
    (action: AgentKeyAction, quiet = false) => ask((shell) => shell.key(action), quiet),
    [ask],
  )

  useEffect(() => void act('status'), [act])

  // Signed in to the account: its server is asked what key it keeps, once the shell has said where
  // the app's own stands, so the window does not wait on the network for that.
  const looked = shellStatus !== null
  useEffect(() => {
    if (signedIn && looked) void act('account', true)
  }, [act, looked, signedIn])

  // What the account kept is nobody's to see once they have signed out, nor the next
  // person's to be shown as theirs while the server is asked about their own.
  useEffect(() => {
    if (!signedIn) setStatus((held) => (held?.account ? { ...held, account: null } : held))
  }, [signedIn])
  const status = useMemo(
    () => (shellStatus && !signedIn && shellStatus.account ? { ...shellStatus, account: null } : shellStatus),
    [shellStatus, signedIn],
  )

  const key = useMemo<AgentKey | null>(
    () =>
      agent && {
        status,
        busy,
        note,
        setAutomatic: (automatic) => act(automatic ? 'automatic' : 'manual'),
        lookAgain: () => act('look'),
        useClipboard: () => act('clipboard'),
        forget: () => act('forget'),
        setModel: (id) => ask((shell) => shell.model(id)),
        sendToAccount: () => act('send'),
        forgetAccountKey: () => act('forget-account'),
      },
    [act, agent, ask, busy, note, status],
  )
  const server = useMemo<AgentServer | null>(
    () =>
      agent &&
      (status
        ? { available: status.available, model: status.model, key: status }
        : { available: false, model: '', key: 'looking' }),
    [agent, status],
  )
  const send = useMemo(() => (agent ? desktopSendTurn(agent) : undefined), [agent])

  return { key, server, send }
}
