// The account's side of the Export panel. Under the exported files, on the
// Export page: whether exports are kept in the account, and where each file
// of the last one stands. On the Kept page: every export the account keeps,
// whichever machine made it, to play, to save on this machine and to delete.

import { useEffect, useRef, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { formatDuration, formatFileSize } from '../export-file'
import { PanelAction, PanelActionRow, PanelCross, PanelGroup, PanelHeading, PanelItem, PanelList, PanelStatus, PanelSwitch } from '../panel-parts'
import { useTwoPresses } from '../use-two-presses'
import type { KeptExport } from './server'
import { KEEP_SIGNED_OUT, type KeepingFile, type KeptExports } from './use-kept-exports'

/** What the line of one file says. */
export function keepingLine(file: KeepingFile): string {
  const { state } = file
  if (state.kind === 'kept') return 'In your account'
  if (state.kind === 'waiting') return 'Waiting to be sent'
  if (state.kind === 'failed') return `Not kept: ${state.error}`
  const percent = state.totalBytes > 0 ? Math.floor((state.sentBytes / state.totalBytes) * 100) : 0
  return `Sending to your account, ${percent}%`
}

/**
 * Under the exported files: the switch that says whether exports go to the
 * account (while nobody is signed in it is off, with a line under it that
 * says to sign in), a line for each file of the last export, and Keep, which
 * sends what did not go. Nothing where the page has no account to keep them in.
 */
export function KeepingLines({ kept }: { kept: KeptExports }) {
  if (kept.state === 'no-server') return null
  const signedOut = kept.state === 'signed-out'
  const said = infoProps(
    'Kept in your account',
    'Says whether an export is also kept in your account. A kept export is listed under Kept, at the top of this panel, on the website and in the desktop app alike, whichever one made it.',
  )
  return (
    <div data-testid="export-keeping">
      <PanelSwitch
        label={
          signedOut ? (
            'Keep exports'
          ) : (
            <span data-testid="export-keeping-line" {...said}>
              {kept.keeping ? 'Exports are kept in your account' : 'Exports stay on this computer'}
            </span>
          )
        }
        on={kept.keeping && !signedOut}
        role="switch"
        aria-checked={kept.keeping && !signedOut}
        aria-label="Keep exports in your account"
        disabled={signedOut}
        onClick={() => kept.setKeeping(!kept.keeping)}
        data-testid="export-keep-switch"
        {...infoProps(
          'Keep exports',
          signedOut
            ? 'Nobody is signed in, so an export goes to the downloads of this computer only. Signed in, it is also kept in your account.'
            : kept.keeping
              ? 'On: an export is saved to your downloads and also sent to your account, so it is there on every machine you sign in on. Press to keep exports on this computer only.'
              : 'Off: an export is saved to your downloads only. Press to have each export also sent to your account; Keep sends the one that is here.',
        )}
      />
      {/* What to do is under the switch and no part of it: the switch cannot be pressed now, and its words are in the ink of that. */}
      {signedOut && (
        <PanelStatus data-testid="export-keeping-line" {...said}>
          {KEEP_SIGNED_OUT}
        </PanelStatus>
      )}
      {kept.files.map((file) => (
        <PanelStatus key={file.uid} tone={file.state.kind === 'failed' ? 'error' : 'plain'} data-testid={`export-keeping-${file.format}`}>
          <span className="al-panel__kind">{file.format.toUpperCase()}</span> {keepingLine(file)}
        </PanelStatus>
      ))}
      {kept.canKeepLast && (
        <PanelActionRow>
          <PanelAction
            onClick={() => void kept.keepLast().catch(() => {})}
            data-testid="export-keep-now"
            {...infoProps(
              'Keep',
              'Sends the files of this export to your account now: for an export made with Keep exports off, or one whose sending failed. A file that had begun to arrive carries on from where it stopped.',
            )}
          >
            Keep
          </PanelAction>
        </PanelActionRow>
      )}
    </div>
  )
}

/** How much room, as the panel writes a file's size, and in gigabytes from one up: `18.7 MB`, `5.4 GB`. */
function roomSize(bytes: number): string {
  return bytes < 999_950_000 ? formatFileSize(bytes) : `${(bytes / 1_000_000_000).toFixed(1)} GB`
}

/** When an export was kept, as a short date: `8 Oct 2026`. */
function keptOn(kept: KeptExport): string {
  if (!kept.keptAt) return ''
  const at = new Date(kept.keptAt)
  return Number.isNaN(at.getTime()) ? '' : at.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' })
}

/** One kept export in words, for its row's title and the info view. */
function keptWords(kept: KeptExport): string {
  return [
    kept.piece ? `An export of ${kept.piece}` : 'An export',
    kept.madeOn ? `made in the ${kept.madeOn === 'Website' ? 'website' : kept.madeOn}` : null,
    keptOn(kept) ? `on ${keptOn(kept)}` : null,
  ]
    .filter(Boolean)
    .join(' ')
}

/**
 * Plays a kept export from the account, one at a time, as it arrives: the
 * file is not fetched whole first. It stops when the list is off the screen.
 */
function useKeptPlayer(shown: boolean, outputDeviceId: string | null): { playing: string | null; toggle: (kept: KeptExport) => void } {
  const [playing, setPlaying] = useState<string | null>(null)
  const player = useRef<HTMLAudioElement | null>(null)

  function stop(): void {
    const audio = player.current
    player.current = null
    if (!audio) return
    audio.pause()
    audio.removeAttribute('src')
  }

  useEffect(() => {
    if (shown) return
    stop()
    setPlaying(null)
  }, [shown])

  useEffect(() => stop, [])

  /** The file is heard where the app is: the output chosen in Settings lands before it starts. */
  async function start(audio: HTMLAudioElement): Promise<void> {
    if (outputDeviceId !== null) await audio.setSinkId?.(outputDeviceId)
    if (player.current !== audio) return
    await audio.play()
  }

  function toggle(kept: KeptExport): void {
    const was = playing
    stop()
    setPlaying(null)
    if (was === kept.uid) return
    const audio = new Audio(kept.url)
    const ended = () => {
      if (player.current !== audio) return
      stop()
      setPlaying(null)
    }
    audio.onended = ended
    audio.onerror = ended
    player.current = audio
    setPlaying(kept.uid)
    void start(audio).catch(ended)
  }

  return { playing, toggle }
}

/**
 * The Kept page: what the account keeps, newest first, with how much room it
 * takes of what the account may hold.
 */
export function KeptPage({ kept, shown, outputDeviceId = null }: { kept: KeptExports; shown: boolean; outputDeviceId?: string | null }) {
  const player = useKeptPlayer(shown && kept.state !== 'signed-out', outputDeviceId)
  // A kept export may be the only copy there is: its × asks twice with a pointer too.
  const twoPresses = useTwoPresses(true)
  const [deleting, setDeleting] = useState<string | null>(null)
  const { list } = kept

  if (kept.state === 'signed-out') return <PanelStatus data-testid="kept-signed-out">{KEEP_SIGNED_OUT}</PanelStatus>

  return (
    <PanelGroup>
      <PanelHeading
        aside={
          <span data-testid="kept-room">
            {list
              ? `${list.used.files} of ${list.limits.files} files, ${roomSize(list.used.bytes)} of ${roomSize(list.limits.bytes)}`
              : ''}
          </span>
        }
      >
        In your account
      </PanelHeading>
      {kept.error && (
        <PanelStatus tone="error" data-testid="kept-error">
          {kept.error}
        </PanelStatus>
      )}
      {list === null ? (
        kept.error === null && <PanelStatus data-testid="kept-reading">Reading what your account keeps.</PanelStatus>
      ) : list.exports.length === 0 ? (
        <PanelStatus data-testid="kept-none">
          Nothing is kept yet. An export made while you are signed in is kept here, from the website and from the desktop app.
        </PanelStatus>
      ) : (
        <PanelList data-testid="kept-exports">
          {list.exports.map((each) => {
            const saving = kept.saving?.uid === each.uid ? kept.saving : null
            const armed = twoPresses.armed === each.uid
            return (
              <PanelItem
                key={each.uid}
                kind={each.format.toUpperCase()}
                name={each.name}
                figures={[formatDuration(each.durationSec), formatFileSize(each.byteSize)]}
                words={{
                  title: `${each.name}. ${keptWords(each)}.`,
                  ...infoProps('Kept export', `${keptWords(each)}: ${formatDuration(each.durationSec)} long${each.lufs === null ? '' : `, ${each.lufs.toFixed(1)} LUFS`}. It is in your account, so it is listed here on every machine you sign in on.`),
                }}
                data-testid="kept-export"
                data-uid={each.uid}
              >
                <PanelAction
                  tone="bare"
                  onClick={() => player.toggle(each)}
                  aria-pressed={player.playing === each.uid}
                  data-testid="kept-play"
                  {...(player.playing === each.uid
                    ? infoProps('Stop the file', 'Stops the kept file that is playing. It also stops when the panel closes or turns to another page.')
                    : infoProps('Play the file', 'Plays this kept export from your account, as it arrives. Press again to stop. It plays beside whatever the timeline is doing.'))}
                >
                  {player.playing === each.uid ? 'Stop' : 'Play'}
                </PanelAction>
                <PanelAction
                  tone="bare"
                  disabled={kept.saving !== null}
                  onClick={() => void kept.save(each.uid).catch(() => {})}
                  data-testid="kept-save"
                  {...infoProps(
                    'Save here',
                    saving
                      ? 'The file is being fetched from your account. It goes to the downloads of this computer when all of it is here.'
                      : 'Fetches this export from your account and saves it to the downloads of this computer: the same file, whichever machine exported it.',
                  )}
                >
                  {saving ? `${Math.floor(saving.fraction * 100)}%` : 'Save'}
                </PanelAction>
                <PanelCross
                  disabled={deleting !== null}
                  onClick={() =>
                    twoPresses.press(each.uid, () => {
                      setDeleting(each.uid)
                      void kept.remove(each.uid).then(
                        () => setDeleting(null),
                        () => setDeleting(null),
                      )
                    })
                  }
                  aria-label={armed ? `Delete ${each.name}: press again` : `Delete ${each.name}`}
                  data-armed={armed ? '' : undefined}
                  data-testid="kept-delete"
                  {...infoProps(
                    'Delete export',
                    infoText(
                      'Deletes this export from your account for good, on every machine. A copy saved to a computer’s downloads stays where it is.',
                      'It asks for a second press, so one press takes nothing away.',
                    ),
                  )}
                />
              </PanelItem>
            )
          })}
        </PanelList>
      )}
      <PanelActionRow>
        <PanelAction
          onClick={() => void kept.refresh().catch(() => {})}
          data-testid="kept-refresh"
          {...infoProps('Look again', 'Reads the list from your account again: an export made on another machine since this page was opened is then listed.')}
        >
          Look again
        </PanelAction>
      </PanelActionRow>
    </PanelGroup>
  )
}
