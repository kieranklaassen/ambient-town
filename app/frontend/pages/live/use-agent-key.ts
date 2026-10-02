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
}

/** Why the clipboard was not kept, for the line under the switch. */
export function refusalNote(answer: Pick<AgentKeyAnswer, 'refused' | 'failed'>): string | null {
  if (answer.failed) return `The app could not keep that: ${answer.failed}`
  switch (answer.refused) {
    case 'login':
      return 'That is a Claude Code login, not an API key. The app does not use it.'
    case 'admin':
      return 'That is an admin key. It cannot ask a model anything.'
    case 'nothing':
      return 'No API key on the clipboard. Copy one that starts with sk-ant- first.'
    default:
      return null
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
export function useAgentKey(find: () => DesktopAgent | null = findDesktopAgent): UseAgentKey {
  const [agent] = useState(find)
  const [status, setStatus] = useState<AgentKeyStatus | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts the asks: an answer that comes back after a later one was asked is stale.
  const asks = useRef(0)

  const ask = useCallback(
    (request: (agent: DesktopAgent) => Promise<AgentKeyAnswer | null>): Promise<void> => {
      if (!agent) return Promise.resolve()
      const mine = ++asks.current
      setBusy(true)
      setNote(null)
      return request(agent)
        .then(
          (answer) => {
            if (mine !== asks.current || !answer) return
            const { refused, failed, ...next } = answer
            setStatus(next)
            setNote(refusalNote({ refused, failed }))
          },
          () => {
            if (mine === asks.current) setNote('The app did not answer. Try again.')
          },
        )
        .finally(() => {
          if (mine === asks.current) setBusy(false)
        })
    },
    [agent],
  )

  const act = useCallback((action: AgentKeyAction) => ask((shell) => shell.key(action)), [ask])

  useEffect(() => void act('status'), [act])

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
