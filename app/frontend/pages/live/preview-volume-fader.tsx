import { Fader, infoProps, infoText, normalizeValue } from '@kieranklaassen/live-mix/react'

import {
  DEFAULT_PREVIEW_VOLUME_DB,
  PREVIEW_VOLUME_MAX_DB,
  PREVIEW_VOLUME_MIN_DB,
  clampPreviewVolume,
  previewVolumeText,
} from './preview-volume'

/** The preview volume as the browser's pane is given it: where the fader stands, and what moves it. */
export interface PreviewVolumeProps {
  /** In dB, inside the fader's travel. */
  previewVolume?: number
  /** Left out, the pane has no preview volume. */
  onPreviewVolumeChange?: (db: number) => void
}

/** Where 0 dB is along the fader: a tick there, as on a mixer strip. */
const UNITY = [normalizeValue(DEFAULT_PREVIEW_VOLUME_DB, PREVIEW_VOLUME_MIN_DB, PREVIEW_VOLUME_MAX_DB, 'fader')] as const

const INFO =
  'How loud a row is heard before you use it: a sample, a preset, a chain, an effect or an instrument, here and in the pickers. What is sounding follows it. Nothing in the piece changes, and painting sounds as loud as the stroke will.'
const KEPT = 'One setting, remembered in this browser and not saved with a piece.'

interface PreviewVolumeFaderProps {
  /** Where the fader stands, in dB. */
  db: number
  onChange: (db: number) => void
  /** Why it cannot be moved here, when it cannot: said in the info view in its place. */
  held?: string | null
}

/**
 * The foot of the browser's pane: how loud its previews are. A speaker where
 * the search row at the head has its magnifier, the fader, and the level it
 * stands at. It is under whichever list shows, since all four are heard
 * through it.
 */
export default function PreviewVolumeFader({ db, onChange, held = null }: PreviewVolumeFaderProps) {
  const at = clampPreviewVolume(db)
  const silent = at <= PREVIEW_VOLUME_MIN_DB
  const info = held ?? infoText(INFO, KEPT)
  return (
    <div
      className="al-preview-volume flex h-5 shrink-0 items-center border-t border-al-rule"
      role="group"
      aria-label="Preview volume"
      data-testid="preview-volume"
      {...infoProps('Preview volume', info)}
    >
      <span aria-hidden="true" className={`flex w-5 shrink-0 items-center justify-center ${held || silent ? 'text-al-dim' : 'text-al-muted'}`}>
        <svg viewBox="0 0 10 10" width="9" height="9" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinejoin="round" strokeLinecap="round">
          <path d="M1 3.8H2.7L5 1.8V8.2L2.7 6.2H1Z" fill="currentColor" stroke="none" />
          {/* The waves leave the speaker once it is silent. */}
          {!silent && <path d="M6.6 3.4Q7.5 5 6.6 6.6M8 2.2Q9.6 5 8 7.8" />}
        </svg>
      </span>
      <Fader
        label="Preview volume"
        value={at}
        defaultValue={DEFAULT_PREVIEW_VOLUME_DB}
        resetValue={DEFAULT_PREVIEW_VOLUME_DB}
        min={PREVIEW_VOLUME_MIN_DB}
        max={PREVIEW_VOLUME_MAX_DB}
        step={0.1}
        unit="dB"
        taper="fader"
        orientation="horizontal"
        // The wheel over the pane scrolls its list: it does not turn a preview up on the way past.
        wheel={false}
        hideLabel
        hideValue
        ticks={UNITY}
        format={previewVolumeText}
        disabled={held !== null}
        info={info}
        onChange={(next) => onChange(clampPreviewVolume(next))}
        data-testid="preview-volume-fader"
      />
      <output
        className="w-14 shrink-0 whitespace-nowrap pr-1.5 text-right font-mono text-[9px] text-al-muted"
        data-testid="preview-volume-db"
        {...infoProps('Preview volume', infoText('Where the preview volume stands, in dB: 0.0 is a preview as loud as it was made, −∞ is silent.', held))}
      >
        {previewVolumeText(at)}
      </output>
    </div>
  )
}
