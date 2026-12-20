import type { ComponentProps, ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { CloseSign, PanelChoice } from './panel-parts'

/** How much of the sound the wave shows across the window: 1 is all of it. */
export const WAVE_ZOOMS = [1, 4, 16] as const
export type WaveZoom = (typeof WAVE_ZOOMS)[number]

/** The page behind a window that asks for all of the attention: dimmed, with the window in its middle. */
export const SHADE = 'fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2'

interface WaveWindowProps extends Omit<ComponentProps<'div'>, 'title' | 'about'> {
  /** What the test ids of its parts begin with. */
  name: string
  /** What the window is. */
  title: string
  /** What it is open on: the sound, and how long it is. */
  about: ReactNode
  zoom: WaveZoom
  onZoom: (zoom: WaveZoom) => void
  /** What a closer look is for, after "Shows the wave 4 times as wide, ". */
  zoomFor: string
  /** What becomes of the work when the window shuts, as Close and as the dimmed page say it. */
  closeSays: string
  shadeSays: string
  onClose: () => void
  children: ReactNode
}

/**
 * A window over the page that works on one sound as a wave: Clean, Pull
 * instrument and Edit sounds. Its head says what it is open on, and holds
 * how wide the wave is drawn and the way out; the rest is the window's own.
 */
export function WaveWindow({ name, title, about, zoom, onZoom, zoomFor, closeSays, shadeSays, onClose, children, ...rest }: WaveWindowProps) {
  return (
    <div
      className={SHADE}
      role="presentation"
      data-testid={`${name}-backdrop`}
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps('Dimmed page', infoText(`The page is dimmed while ${title} is open. A press here closes it; ${shadeSays}`, keyLine('overlay.dismiss')))}
    >
      <div role="dialog" aria-modal="true" aria-labelledby={`${name}-title`} className="al-panel al-window" {...rest}>
        <div className="al-window__head" data-testid={`${name}-head`}>
          <h2 id={`${name}-title`} className="al-panel__title" data-testid={`${name}-title`}>
            {title}
            <span className="al-window__about"> · {about}</span>
          </h2>
          <PanelChoice
            aria-label="Zoom"
            value={zoom}
            onChoose={onZoom}
            options={WAVE_ZOOMS.map((times) => ({
              value: times,
              label: `${times}×`,
              testId: `${name}-zoom-${times}`,
              info: infoProps(`Zoom ${times}×`, times === 1 ? 'Shows the whole sound across the window.' : `Shows the wave ${times} times as wide, ${zoomFor}; the wave then scrolls sideways.`),
            }))}
          />
          <button
            type="button"
            onClick={onClose}
            className="al-panel__close"
            aria-label="Close"
            data-testid={`${name}-close`}
            {...infoProps('Close', infoText(`Closes ${title}${closeSays}`, keyLine('overlay.dismiss')))}
          >
            <CloseSign />
          </button>
        </div>
        {children}
      </div>
    </div>
  )
}
