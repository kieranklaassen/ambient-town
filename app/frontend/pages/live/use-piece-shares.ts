import { useCallback, type Dispatch, type SetStateAction } from 'react'

import { ServerError, ShareEnded, type SavedSummary, type SessionServer, type SharedSummary } from './saved-sessions'
import type { SavedSessions, SessionBusy } from './saved-sessions-contract'

/** What sharing is handed of the saved sessions it is part of (`use-saved-sessions.ts`). */
interface UsePieceSharesOptions {
  /** Asks the server, with a sign-in that has lapsed and a share that has ended seen to. */
  asking: <T>(what: SessionBusy, ask: () => Promise<T>) => Promise<T>
  /** Throws the line every session control is refused with while the station is a remote. */
  requireOwnPiece: () => void
  /** The account's server; throws where the build has none. */
  requireServer: () => SessionServer
  /** Sets the account's own sessions as they are listed: a row says how many it is shared with. */
  setSessions: Dispatch<SetStateAction<readonly SavedSummary[]>>
  /** Says what is shared with the account, where that is known to have changed. */
  sharing: (rows: readonly SharedSummary[] | null, none: boolean) => void
  /** What is shared with the account, and whether the server shares no pieces at all, as `sharing` last said them. */
  sharedRef: { readonly current: readonly SharedSummary[] | null }
  sharesNoneRef: { readonly current: boolean }
  /** A piece that was someone else's is no longer shared with the account: the field's link to it is cut where it is on the field. */
  unshared: (id: number | null, say: boolean) => boolean
}

/**
 * Sharing, as the saved sessions do it: who a session of the account's own
 * is shared with, sharing it and ending a share, and what the account does
 * with a piece someone else shares with it other than open and save it,
 * which is to take it off its list or copy it as a session of its own.
 */
export function usePieceShares({
  asking,
  requireOwnPiece,
  requireServer,
  setSessions,
  sharing,
  sharedRef,
  sharesNoneRef,
  unshared,
}: UsePieceSharesOptions): Pick<SavedSessions, 'shares' | 'share' | 'endShare' | 'leaveShared' | 'copyShared'> {
  const shares = useCallback(
    async (id: number) => {
      requireOwnPiece()
      const target = requireServer()
      const listed = await asking(null, () => target.shares(id))
      // How many it is shared with is on its row too.
      setSessions((rows) =>
        rows.some((row) => row.id === id && row.sharedWith !== listed.length)
          ? rows.map((row) => (row.id === id ? { ...row, sharedWith: listed.length } : row))
          : rows,
      )
      return listed
    },
    [asking, requireOwnPiece, requireServer, setSessions],
  )

  const share = useCallback(
    async (id: number, address: string) => {
      requireOwnPiece()
      const target = requireServer()
      return asking(null, () => target.share(id, address))
    },
    [asking, requireOwnPiece, requireServer],
  )

  const endShare = useCallback(
    async (id: number, ending: number) => {
      requireOwnPiece()
      const target = requireServer()
      await asking(null, () => target.endShare(id, ending))
      setSessions((rows) => rows.map((row) => (row.id === id && row.sharedWith ? { ...row, sharedWith: row.sharedWith - 1 } : row)))
    },
    [asking, requireOwnPiece, requireServer, setSessions],
  )

  const leaveShared = useCallback(
    async (id: number) => {
      requireOwnPiece()
      const target = requireServer()
      await asking('deleting', async () => {
        try {
          await target.leave(id)
        } catch (error) {
          // No longer shared with the account, or gone, is what was asked for.
          if (!(error instanceof ShareEnded || (error instanceof ServerError && error.status === 404))) throw error
        }
      })
      sharing(sharedRef.current?.filter((row) => row.id !== id) ?? null, sharesNoneRef.current)
      // What is on the field stays, as a piece saved nowhere in the account. Nobody but the person ended this share.
      unshared(id, false)
    },
    [asking, requireOwnPiece, requireServer, sharedRef, sharesNoneRef, sharing, unshared],
  )

  const copyShared = useCallback(
    async (id: number) => {
      requireOwnPiece()
      const target = requireServer()
      const copy = await asking('saving', () => target.copy(id))
      const { leftOut: _leftOut, ...row } = copy
      setSessions((rows) => [row, ...rows.filter((entry) => entry.id !== row.id)])
      return copy
    },
    [asking, requireOwnPiece, requireServer, setSessions],
  )

  return { shares, share, endShare, leaveShared, copyShared }
}
