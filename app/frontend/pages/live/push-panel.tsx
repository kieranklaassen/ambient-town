import { useEffect, useRef } from 'react'

import { PUSH_DISPLAY_HEIGHT, PUSH_DISPLAY_WIDTH } from '@kieranklaassen/live-mix'

import type { PushConnection, PushStatus } from '@/push/connection'
import { PUSH_PAD_MODES, type PushPadMode } from '@/push/model'

interface PushPanelProps {
  enabled: boolean
  connection: PushConnection
  status: PushStatus
}

const PAD_LABELS: Record<PushPadMode, string> = { notes: 'Notes', chords: 'Chords' }
const PAD_TITLES: Record<PushPadMode, string> = {
  notes: 'The pads play notes in the key of the arrangement',
  chords: 'The upper pads swap and pick the four chords; the lower ones play notes',
}

/** The panel's copy of the display is drawn at half size: sharp at the width it has here. */
const MIRROR_WIDTH = PUSH_DISPLAY_WIDTH / 2
const MIRROR_HEIGHT = PUSH_DISPLAY_HEIGHT / 2

/**
 * An Ableton Push 2 or 3 as a note source and control surface: connect it,
 * see what its display shows, and say what its pads are. Everything else is
 * done on the device.
 */
export default function PushPanel({ enabled, connection, status }: PushPanelProps) {
  const mirrorRef = useRef<HTMLCanvasElement | null>(null)
  const on = status.midi === 'on'
  useEffect(() => {
    if (!on) return
    connection.mirror(mirrorRef.current)
    return () => connection.mirror(null)
  }, [connection, on])

  if (!status.midiSupported) {
    return (
      <p className="p-1.5 text-[10px] text-al-dim" data-testid="push-status">
        No MIDI in this browser, so no Push. Chrome and Edge have it, and the desktop app.
      </p>
    )
  }

  if (!on) {
    return (
      <div className="space-y-1 p-1.5" data-testid="push-controls">
        <button
          type="button"
          disabled={!enabled || status.midi === 'connecting'}
          onClick={() => void connection.connect()}
          className="lm-button lm-button--neutral"
          data-testid="push-connect"
        >
          {status.midi === 'connecting' ? 'Connecting…' : 'Connect Push'}
        </button>
        {status.error ? (
          <p className="text-[10px] text-al-danger" data-testid="push-status">
            {status.error}
          </p>
        ) : (
          <p className="text-[10px] text-al-dim">
            Push 2 or 3 over USB. Quit Ableton Live first: it holds the pads and the screen.
          </p>
        )}
      </div>
    )
  }

  return (
    <div className="space-y-1 p-1.5" data-testid="push-controls">
      <div className="flex items-center gap-1.5 text-[10px] text-al-dim">
        <span className="min-w-0 flex-1 truncate text-al-text" data-testid="push-status">
          Push {status.model}
          {status.screen === 'on' ? ' with its screen' : ''}
        </span>
        <button
          type="button"
          onClick={() => void connection.disconnect()}
          className="lm-button lm-button--neutral"
          data-testid="push-disconnect"
        >
          Disconnect
        </button>
      </div>
      <canvas
        ref={mirrorRef}
        width={MIRROR_WIDTH}
        height={MIRROR_HEIGHT}
        role="img"
        aria-label="What the Push screen shows"
        className="block w-full border border-al-border"
        style={{ aspectRatio: `${PUSH_DISPLAY_WIDTH} / ${PUSH_DISPLAY_HEIGHT}` }}
        data-testid="push-mirror"
      />
      <div className="flex h-5 border border-al-border" role="group" aria-label="Pads">
        {PUSH_PAD_MODES.map((mode) => (
          <button
            key={mode}
            type="button"
            aria-pressed={status.settings.pads === mode}
            title={PAD_TITLES[mode]}
            onClick={() => connection.set({ pads: mode, page: mode === 'chords' ? 'chords' : status.settings.page })}
            className={`al-cell flex-1 last:border-r-0 ${status.settings.pads === mode ? 'al-cell--on' : ''}`}
            data-testid={`push-pads-${mode}`}
          >
            {PAD_LABELS[mode]}
          </button>
        ))}
      </div>
      {status.usbSupported && status.screen !== 'on' && (
        <button
          type="button"
          disabled={status.screen === 'connecting'}
          onClick={() => void connection.connectScreen(true)}
          className="lm-button lm-button--neutral"
          data-testid="push-connect-screen"
        >
          {status.screen === 'connecting' ? 'Connecting…' : 'Connect screen'}
        </button>
      )}
      {status.screenError && (
        <p className="text-[10px] text-al-danger" data-testid="push-screen-status">
          {status.screenError}
        </p>
      )}
      {!status.usbSupported && (
        <p className="text-[10px] text-al-dim" data-testid="push-screen-status">
          No WebUSB in this browser: the Push screen stays dark. Pads, buttons and encoders work.
        </p>
      )}
      {!status.ownColors && (
        <p className="text-[10px] text-al-dim">
          The browser gave MIDI without sysex: the pads light in Push's own colours.
        </p>
      )}
    </div>
  )
}
