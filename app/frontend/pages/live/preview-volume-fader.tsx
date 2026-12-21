import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Slider } from '@/pro'

import {
  DEFAULT_PREVIEW_VOLUME_DB,
  PREVIEW_VOLUME_MAX_DB,
  PREVIEW_VOLUME_MIN_DB,
  clampPreviewVolume,
  previewVolumeText,
} from './preview-volume'
import { PlayOnClickCell } from './browser-list'

/** The preview volume as the browser's pane is given it: where the fader stands, and what moves it. */
export interface PreviewVolumeProps {
  /** In dB, inside the fader's travel. */
  previewVolume?: number
  /** Left out, the pane has no preview volume. */
  onPreviewVolumeChange?: (db: number) => void
}

const INFO =
  'How loud a row is heard before you use it, here and in the pickers. What is sounding follows it. Nothing in the piece changes.'
const KEPT = 'Kept in this browser, not with a piece.'

/** How the browser's rows are heard, as its pane is given it: how loud, and whether a click on one plays it. */
export interface PreviewProps extends PreviewVolumeProps {
  previewMode?: boolean
  /** Left out, the pane has no Play on click switch. */
  onPreviewModeChange?: (on: boolean) => void
}

interface PreviewVolumeFaderProps {
  /** Where the fader stands, in dB. */
  db: number
  onChange: (db: number) => void
  /** Why it cannot be moved here, when it cannot: said in the info view in its place. */
  held?: string | null
  /** Whether a click on a row plays it, and what turns that on and off: left out, a speaker stands in its place. */
  playOnClick?: boolean
  onPlayOnClickChange?: (on: boolean) => void
}

/**
 * The foot of the browser's pane: how its rows are heard. The headphones of
 * Play on click, a line, and the level it stands at, which can be typed. It is
 * under whichever list shows, since all four are heard through it. The slider
 * leaves the wheel alone, so a scroll over the pane turns no preview up on the
 * way past.
 */
export default function PreviewVolumeFader({ db, onChange, held = null, playOnClick = false, onPlayOnClickChange }: PreviewVolumeFaderProps) {
  const at = clampPreviewVolume(db)
  const silent = at <= PREVIEW_VOLUME_MIN_DB
  const info = held ?? infoText(INFO, KEPT)
  return (
    <div
      className="al-preview-volume"
      role="group"
      aria-label="Preview volume"
      data-testid="preview-volume"
      data-off={held || silent ? '' : undefined}
      {...infoProps('Preview volume', info)}
    >
      {onPlayOnClickChange ? (
        <PlayOnClickCell on={playOnClick} onChange={onPlayOnClickChange} />
      ) : (
        <svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3" strokeLinejoin="round" strokeLinecap="round">
          <path d="M2.5 6.2H4.8L8 3.6V12.4L4.8 9.8H2.5Z" fill="currentColor" />
          {/* The waves leave the speaker once it is silent. */}
          {!silent && <path d="M10.4 6Q11.6 8 10.4 10M12.4 4.4Q14.6 8 12.4 11.6" />}
        </svg>
      )}
      <Slider
        // It runs as a level does, with more of its line near 0 dB, and is filled from silence up.
        taper="db"
        origin={PREVIEW_VOLUME_MIN_DB}
        bare
        label="Preview volume"
        value={at}
        min={PREVIEW_VOLUME_MIN_DB}
        max={PREVIEW_VOLUME_MAX_DB}
        step={0.1}
        usual={DEFAULT_PREVIEW_VOLUME_DB}
        unit="dB"
        format={previewVolumeText}
        disabled={held !== null}
        onMove={(next) => onChange(clampPreviewVolume(next))}
        data-usual={at === DEFAULT_PREVIEW_VOLUME_DB ? '' : undefined}
        data-testid="preview-volume-fader"
        {...infoProps('Preview volume', infoText(held ? '' : 'In dB: 0.0 is as loud as it was made, −∞ is silent. Double-click puts it back; the number can be typed.', info))}
      />
    </div>
  )
}
