import { useEffect, useRef } from 'react'

import { PUSH_DISPLAY_HEIGHT, PUSH_DISPLAY_WIDTH } from '@kieranklaassen/live-mix'
import { infoProps } from '@kieranklaassen/live-mix/react'

import type { PushConnection, PushStatus } from '@/push/connection'
import { PUSH_PAD_MODES, type PushPadMode } from '@/push/model'

interface PushPanelProps {
  enabled: boolean
  connection: PushConnection
  status: PushStatus
}

const PAD_LABELS: Record<PushPadMode, string> = { notes: 'Notes', chords: 'Chords', field: 'Field', perform: 'Perform' }
const PAD_TITLES: Record<PushPadMode, string> = {
  notes: 'The pads play notes in the key of the arrangement',
  chords: 'The upper pads swap and pick the four chords; the lower ones play notes',
  field: 'The pads show the field: a press selects a stroke, paints the brush or keeps what was played',
  perform: 'The pads are the performance: the scenes down, the sounds across, the cues along the near row',
}
/** What the info view says each choice makes of the pads. */
const PAD_INFO: Record<PushPadMode, string> = {
  notes:
    'All 64 pads play the instrument in the key of the arrangement, rows a fourth apart, with the notes of the scale lit. The Note button on the Push does the same.',
  chords:
    'The upper four rows become the chord grid: a row for each of the four chords, a pad for each chord of the key, in the order the Chords block has them in its row of swaps. The lower four rows stay notes, and the Push display turns to its Chords page.',
  field:
    'The 64 pads become the field: the whole piece across the eight columns, the room from front (top) to back down the eight rows. A stroke lights its pads in its sound\'s colour, and the playhead runs across. A press selects the stroke under a pad, paints the brush where the pad is empty, or keeps what was played and waits there. The Session button on the Push does the same.',
  perform:
    'The pads become the performance: the sounds across the eight columns, the scenes down the far seven rows with their buttons beside them, the cues along the near row. A pad is lit in its sound\'s colour where its scene brings that sound in, and dim where it takes it out; a press brings that one sound to where the scene has it. The Push display turns to its Perform page, with the dials on the encoders. The Session button on the Push, pressed twice, does the same and shows the perform deck here too.',
}

/** The panel's copy of the display is drawn at half size: sharp at the width it has here. */
const MIRROR_WIDTH = PUSH_DISPLAY_WIDTH / 2
const MIRROR_HEIGHT = PUSH_DISPLAY_HEIGHT / 2

/**
 * An Ableton Push 2 or 3 as a note source and control surface: connect it,
 * see what its display shows, and say what its pads are. Everything else is
 * done on the device, where every button has a job (docs/push.md).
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
      <p
        className="p-1.5 text-[10px] text-al-dim"
        data-testid="push-status"
        {...infoProps(
          'No Push here',
          'A Push is reached over Web MIDI, which this browser does not have. Open the page in Chrome or Edge, or use the desktop app, and a Push 2 or 3 can be connected in this block.',
        )}
      >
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
          {...infoProps(
            'Connect Push',
            status.midi === 'connecting'
              ? 'Looking for the Push among the MIDI devices. If the browser asks for MIDI, allow it.'
              : !enabled
                ? 'Waits for the audio engine. Once it runs, this looks for a Push 2 or 3 and takes it up.'
                : 'Looks for a Push 2 or 3 among the MIDI devices and takes it up: the pads light in the key and play the instrument. The browser asks for MIDI the first time; after that the Push comes back by itself.',
          )}
        >
          {status.midi === 'connecting' ? 'Connecting…' : 'Connect Push'}
        </button>
        {status.error ? (
          <p
            className="text-[10px] text-al-danger"
            data-testid="push-status"
            {...infoProps(
              'Push not connected',
              'Why the Push could not be taken up, or why it was let go of. Connect Push tries again.',
            )}
          >
            {status.error}
          </p>
        ) : (
          <p
            className="text-[10px] text-al-dim"
            {...infoProps(
              'Before connecting',
              'The Push\'s own software holds the Push display while it runs, and on Windows its MIDI ports too: quit it, or switch its Push control surface off. A Push 3 standalone has to be in controller mode.',
            )}
          >
            Push 2 or 3 over USB. Quit the Push's own software first: it holds the pads and the screen.
          </p>
        )}
      </div>
    )
  }

  return (
    <div className="space-y-1 p-1.5" data-testid="push-controls">
      <div className="flex items-center gap-1.5 text-[10px] text-al-dim">
        <span
          className="min-w-0 flex-1 truncate text-al-text"
          data-testid="push-status"
          {...infoProps(
            'Connected Push',
            'The model that is connected, and whether its display is taken up too. While it is connected its ports leave the list of MIDI inputs above, so a pad is not played twice.',
          )}
        >
          Push {status.model}
          {status.screen === 'on' ? ' with its screen' : ''}
        </span>
        <button
          type="button"
          onClick={() => void connection.disconnect()}
          className="lm-button lm-button--neutral"
          data-testid="push-disconnect"
          {...infoProps(
            'Disconnect',
            'Lets go of the Push: it gets back its own colours and settings, and no longer comes back by itself. Its ports return to the list of MIDI inputs above, where it is a keyboard like any other.',
          )}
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
        {...infoProps(
          'Push screen',
          'A small copy of what the Push display shows: the labels of the buttons above and below it, and the name and value at each of the eight encoders. It is drawn here whether or not the display itself is connected.',
        )}
      />
      <div className="flex h-5 border border-al-border" role="group" aria-label="Pads">
        {PUSH_PAD_MODES.map((mode) => (
          <button
            key={mode}
            type="button"
            aria-pressed={status.settings.pads === mode}
            title={PAD_TITLES[mode]}
            onClick={() =>
              // The chord grid and the performance each bring their page of the display with them.
              connection.set({
                pads: mode,
                page: mode === 'chords' || mode === 'perform' ? mode : status.settings.page,
              })
            }
            className={`al-cell flex-1 last:border-r-0 ${status.settings.pads === mode ? 'al-cell--on' : ''}`}
            data-testid={`push-pads-${mode}`}
            {...infoProps(`Pads: ${PAD_LABELS[mode]}`, PAD_INFO[mode])}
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
          {...infoProps(
            'Connect screen',
            status.screen === 'connecting'
              ? 'Taking up the Push display. If the browser shows its USB chooser, pick the Push there.'
              : 'Takes up the Push display over USB, so it shows names, values and bars as the page has them. In a browser the USB chooser comes up the first time: pick the Push. After that the display comes back by itself.',
          )}
        >
          {status.screen === 'connecting' ? 'Connecting…' : 'Connect screen'}
        </button>
      )}
      {status.screenError && (
        <p
          className="text-[10px] text-al-danger"
          data-testid="push-screen-status"
          {...infoProps(
            'Screen not connected',
            'Why the Push display could not be taken up, or why it stopped. Pads, buttons and encoders work without it.',
          )}
        >
          {status.screenError}
        </p>
      )}
      {!status.usbSupported && (
        <p
          className="text-[10px] text-al-dim"
          data-testid="push-screen-status"
          {...infoProps(
            'No screen here',
            'The Push display is reached over WebUSB, which this browser does not have. Chrome, Edge and the desktop app have it. The copy of the display above is drawn all the same.',
          )}
        >
          No WebUSB in this browser: the Push screen stays dark. Pads, buttons and encoders work.
        </p>
      )}
      {!status.ownColors && (
        <p
          className="text-[10px] text-al-dim"
          {...infoProps(
            'Pad colours',
            'The colours of the page reach the pads as sysex messages, which the browser did not allow. The pads play as they should and light in the colours built into the Push.',
          )}
        >
          The browser gave MIDI without sysex: the pads light in Push's own colours.
        </p>
      )}
    </div>
  )
}
