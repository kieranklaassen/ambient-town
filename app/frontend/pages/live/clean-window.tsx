import { useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent as ReactPointerEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { CLEAN_FADE_MS, CLEAN_JOINS, CLEAN_JOIN_LABELS, type CleanJoin } from '@/audio/clean'
import { grainWavePath } from '@/audio/grain-picture'
import { keyLine } from './info-keys'
import { NUMBER_DRAG_INFO } from './number-drag'
import { secondsShort } from './time-text'
import type { CleanPart, CleanSound } from './use-clean'

/** Clean, as the page holds it and the window shows it. */
export interface CleanTools {
  /** The sound that is open; null shuts the window. */
  sound: CleanSound | null
  /** Its parts, in order: found or made by hand, cut or left in. */
  parts: readonly CleanPart[]
  join: CleanJoin
  /** The crossfade at a join, in milliseconds. */
  fade: number
  /** How long the cleaned copy would be, in seconds. */
  afterSec: number
  /** What is being heard now. */
  hearing: 'before' | 'after' | null
  keeping: boolean
  /** Why nothing was heard or kept; null when there is nothing to say. */
  note: string | null
  onToggle: (id: number) => void
  onEdges: (id: number, fromSec: number, toSec: number) => void
  /** A press on the wave where no part is, in seconds from the sound's start. */
  onAdd: (sec: number) => void
  onJoinChange: (join: CleanJoin) => void
  onFadeChange: (ms: number) => void
  onHear: (what: 'before' | 'after') => void
  onKeep: () => void
  onClose: () => void
}

/** How far an arrow key moves an edge, in seconds. */
export const CLEAN_EDGE_STEP_SEC = 0.01
/** How much of the sound the wave shows across the window: 1 is all of it. */
export const CLEAN_ZOOMS = [1, 4, 16] as const

const JOIN_INFO: Record<CleanJoin, string> = {
  close: 'Close up: what comes after a cut is moved up to what came before it, so the copy is shorter by what was cut.',
  fill: 'Fill: the copy stays as long as the sound, and each cut is filled with the sound either side of it, turned round so it carries on without a step.',
}

/** A part over the wave: its ring, pressed to cut it or put it back, and an edge either side to drag. */
function Part({
  part,
  index,
  durationSec,
  secAt,
  onToggle,
  onEdges,
}: {
  part: CleanPart
  index: number
  durationSec: number
  /** Where a pointer is, in seconds through the sound. */
  secAt: (clientX: number) => number
  onToggle: CleanTools['onToggle']
  onEdges: CleanTools['onEdges']
}) {
  const dragging = useRef<'from' | 'to' | null>(null)
  const span = `${secondsShort(part.fromSec)} to ${secondsShort(part.toSec)}`
  const edge = (side: 'from' | 'to') => {
    const move = (sec: number) => (side === 'from' ? onEdges(part.id, Math.min(sec, part.toSec), part.toSec) : onEdges(part.id, part.fromSec, Math.max(sec, part.fromSec)))
    const now = side === 'from' ? part.fromSec : part.toSec
    return (
      <span
        role="slider"
        tabIndex={0}
        aria-label={`${side === 'from' ? 'Start' : 'End'} of part ${index + 1}`}
        aria-valuemin={0}
        aria-valuemax={Math.round(durationSec * 100) / 100}
        aria-valuenow={Math.round(now * 100) / 100}
        aria-valuetext={secondsShort(now)}
        className={`absolute inset-y-0 z-10 w-[7px] cursor-ew-resize touch-none bg-[var(--lm-accent)] opacity-60 hover:opacity-100 focus-visible:opacity-100 ${side === 'from' ? 'left-[-3px]' : 'right-[-3px]'}`}
        onPointerDown={(event: ReactPointerEvent<HTMLSpanElement>) => {
          if (event.button !== 0) return
          event.stopPropagation()
          event.currentTarget.setPointerCapture?.(event.pointerId)
          dragging.current = side
        }}
        onPointerMove={(event) => {
          if (dragging.current === side) move(secAt(event.clientX))
        }}
        onPointerUp={() => (dragging.current = null)}
        onPointerCancel={() => (dragging.current = null)}
        onClick={(event) => event.stopPropagation()}
        onKeyDown={(event: ReactKeyboardEvent<HTMLSpanElement>) => {
          if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return
          event.preventDefault()
          event.stopPropagation()
          move(now + (event.key === 'ArrowLeft' ? -CLEAN_EDGE_STEP_SEC : CLEAN_EDGE_STEP_SEC))
        }}
        data-testid={`clean-edge-${side}-${part.id}`}
        {...infoProps(
          side === 'from' ? 'Start of the part' : 'End of the part',
          infoText(
            `Where this part ${side === 'from' ? 'begins' : 'ends'}: ${secondsShort(now)} into the sound. Drag it, or with it in focus use the left and right arrows, a hundredth of a second a press.`,
            'Widen a part until all of the loud sound is inside it; narrow it to keep what lies beside it.',
          ),
        )}
      />
    )
  }
  return (
    <span
      className="absolute inset-y-0"
      style={{ left: `${(part.fromSec / durationSec) * 100}%`, width: `${((part.toSec - part.fromSec) / durationSec) * 100}%`, minWidth: 5 }}
      data-testid={`clean-part-${part.id}`}
      data-cut={part.cut}
      data-found={part.found}
    >
      <button
        type="button"
        aria-pressed={part.cut}
        aria-label={`Part ${index + 1}, ${span}: ${part.cut ? 'cut' : 'left in'}`}
        onPointerDown={(event) => event.stopPropagation()}
        onClick={() => onToggle(part.id)}
        className={`absolute inset-0 border border-[var(--lm-accent)] ${part.cut ? 'bg-[var(--lm-accent)]/45' : 'bg-transparent hover:bg-[var(--lm-accent)]/15'}`}
        data-testid={`clean-ring-${part.id}`}
        {...infoProps(
          part.cut ? 'A part that is cut' : 'A loud part',
          part.cut
            ? infoText(
                `${span} is cut: it is not in the copy, and what is left is joined across it.`,
                part.found ? 'A press puts it back in.' : 'It was marked by hand: a press takes the mark away.',
                'Its edges drag.',
              )
            : `${span}: the level jumps well above what is steady around it here, and is soon over. It is ringed, not cut. A press cuts it out of the copy; its edges drag first if the ring is not quite on it.`,
        )}
      />
      {edge('from')}
      {edge('to')}
    </span>
  )
}

/**
 * Clean, a window over the page: the open sound as a wave with its sudden
 * loud parts ringed, how the cuts are joined, the sound heard before and
 * after, and Keep, which makes the cleaned copy a take of its own.
 */
export default function CleanWindow({ enabled, clean }: { enabled: boolean; clean: CleanTools }) {
  const { sound, parts, join, fade, afterSec, hearing, keeping, note, onToggle, onEdges, onAdd, onJoinChange, onFadeChange, onHear, onKeep, onClose } = clean
  const wave = useMemo(() => (sound ? grainWavePath(sound.wave) : ''), [sound])
  const innerRef = useRef<HTMLDivElement>(null)
  const [zoom, setZoom] = useState<(typeof CLEAN_ZOOMS)[number]>(1)
  const [draft, setDraft] = useState<string | null>(null)
  if (!sound) return null

  const secAt = (clientX: number) => {
    const box = innerRef.current?.getBoundingClientRect()
    return box && box.width > 0 ? Math.min(sound.durationSec, Math.max(0, ((clientX - box.left) / box.width) * sound.durationSec)) : 0
  }
  const found = parts.filter((part) => part.found).length
  const cut = parts.filter((part) => part.cut).length

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2"
      role="presentation"
      data-testid="clean-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps('Dimmed page', infoText('The page is dimmed while Clean is open. A press here closes it; nothing is kept.', keyLine('overlay.dismiss')))}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="clean-title"
        className="flex w-full max-w-[960px] flex-col border border-al-border bg-al-panel text-[11px]"
        data-testid="clean-window"
        {...infoProps(
          'Clean',
          'A sound with its sudden loud parts found: a slammed door, a cough, a knock. Each is ringed on the wave. Press the ones to take out, hear it before and after, and Keep makes a cleaned copy. The sound itself is never changed. It finds what is loud and sudden, nothing else: it cannot tell a voice from any other sound.',
        )}
      >
        <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-raised">
          <h2 id="clean-title" className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text" data-testid="clean-title">
            Clean · {sound.name} · {secondsShort(sound.durationSec)}
          </h2>
          {CLEAN_ZOOMS.map((times) => (
            <button
              key={times}
              type="button"
              aria-pressed={zoom === times}
              onClick={() => setZoom(times)}
              className={`al-cell w-10 border-l border-r-0 ${zoom === times ? 'al-cell--on' : ''}`}
              data-testid={`clean-zoom-${times}`}
              {...infoProps(
                `Zoom ${times}×`,
                times === 1 ? 'Shows the whole sound across the window.' : `Shows the wave ${times} times as wide, to drag the edges of a short part; the wave then scrolls sideways.`,
              )}
            >
              {times}×
            </button>
          ))}
          <button
            type="button"
            onClick={onClose}
            className="al-cell w-[60px] border-l border-r-0"
            data-testid="clean-close"
            {...infoProps('Close', infoText('Closes Clean without keeping anything. The sound is as it was.', keyLine('overlay.dismiss')))}
          >
            Close
          </button>
        </div>
        <div className="relative h-[140px] shrink-0 overflow-x-auto overflow-y-hidden bg-al-sunken" data-testid="clean-display">
          <div
            ref={innerRef}
            role="group"
            aria-label="The sound and its loud parts"
            className="relative h-full cursor-crosshair touch-none select-none"
            style={{ width: `${zoom * 100}%` }}
            onPointerDown={(event) => {
              if (event.button !== 0) return
              onAdd(secAt(event.clientX))
            }}
            data-testid="clean-wave"
            {...infoProps(
              'The wave',
              infoText(
                'The sound from its start on the left to its end on the right. Each ring is a sudden loud part that was found; a filled ring is cut.',
                'A press on a ring cuts it or puts it back. A press anywhere else marks a part there by hand, a quarter of a second long and cut, whose edges then drag.',
              ),
            )}
          >
            <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="pointer-events-none absolute inset-0 size-full" aria-hidden="true" fill="none">
              <path d={wave} stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="clean-wave-path" />
            </svg>
            {parts.map((part, index) => (
              <Part key={part.id} part={part} index={index} durationSec={sound.durationSec} secAt={secAt} onToggle={onToggle} onEdges={onEdges} />
            ))}
          </div>
        </div>
        <div className="al-bar flex h-5 shrink-0 items-stretch border-t border-al-border">
          <label className="flex w-[140px] shrink-0 items-center border-r border-al-border pl-1.5 text-[10px] text-al-muted">
            <span className="shrink-0 pr-1">Join</span>
            <select
              value={join}
              onChange={(event) => onJoinChange(event.target.value as CleanJoin)}
              className="al-field min-w-0 flex-1 text-[10px]"
              aria-label="Join"
              data-testid="clean-join"
              {...infoProps('Join', infoText('How what is left is joined where a part was cut.', JOIN_INFO[join], join === 'close' ? 'Fill keeps the length instead.' : 'Close up shortens it instead.'))}
            >
              {CLEAN_JOINS.map((id) => (
                <option key={id} value={id}>
                  {CLEAN_JOIN_LABELS[id]}
                </option>
              ))}
            </select>
          </label>
          <label className="flex w-[100px] shrink-0 items-center border-r border-al-border pl-1.5 text-[10px] text-al-muted">
            <span className="shrink-0 pr-1">Fade</span>
            <input
              type="number"
              min={CLEAN_FADE_MS.min}
              max={CLEAN_FADE_MS.max}
              step={CLEAN_FADE_MS.step}
              value={draft ?? String(fade)}
              onChange={(event) => {
                const typed = event.target.valueAsNumber
                const fits = Number.isFinite(typed) && typed >= CLEAN_FADE_MS.min && typed <= CLEAN_FADE_MS.max
                setDraft(fits ? null : event.target.value)
                if (fits) onFadeChange(typed)
              }}
              onBlur={() => setDraft(null)}
              className="al-field min-w-0 flex-1 [appearance:textfield] px-1 text-right font-mono text-[10px] tabular-nums [&::-webkit-inner-spin-button]:appearance-none"
              aria-label="Fade"
              data-testid="clean-fade"
              {...infoProps(
                'Fade',
                infoText(
                  'How long the crossfade at each join is, in milliseconds: what goes fades out as what comes fades in. Short keeps the join tight and may click on a steady tone; long smooths it and blurs what lies beside the cut.',
                  `${CLEAN_FADE_MS.min} to ${CLEAN_FADE_MS.max} ms.`,
                  NUMBER_DRAG_INFO,
                ),
              )}
            />
          </label>
          <button
            type="button"
            disabled={!enabled}
            aria-pressed={hearing === 'before'}
            onClick={() => onHear('before')}
            className={`al-cell w-[100px] ${hearing === 'before' ? 'al-cell--on' : ''}`}
            data-testid="clean-hear-before"
            {...infoProps(
              'Hear before',
              hearing === 'before'
                ? 'The sound as it is plays now. A press stops it.'
                : 'Plays the sound as it is, from a little ahead of the first cut, or from its start with nothing cut. It plays beside the piece.',
            )}
          >
            {hearing === 'before' ? 'Stop' : 'Hear before'}
          </button>
          <button
            type="button"
            disabled={!enabled}
            aria-pressed={hearing === 'after'}
            onClick={() => onHear('after')}
            className={`al-cell w-[100px] ${hearing === 'after' ? 'al-cell--on' : ''}`}
            data-testid="clean-hear-after"
            {...infoProps(
              'Hear after',
              hearing === 'after'
                ? 'The cleaned copy plays now. A press stops it.'
                : 'Plays the cleaned copy as it stands, from the same place Hear before starts, so the two can be told apart.',
            )}
          >
            {hearing === 'after' ? 'Stop' : 'Hear after'}
          </button>
          <span
            className="flex min-w-0 flex-1 items-center truncate border-r border-al-border px-1.5 font-mono text-[10px] text-al-muted"
            role="status"
            data-testid="clean-readout"
            {...infoProps(
              'What was found',
              infoText(
                found === 0 ? 'No sudden loud part was found in this sound. A press on the wave marks one by hand.' : `${found} sudden loud ${found === 1 ? 'part was' : 'parts were'} found.`,
                `${cut} ${cut === 1 ? 'is' : 'are'} cut. The copy would be ${secondsShort(afterSec)} long.`,
              ),
            )}
          >
            {note ?? `${found} found · ${cut} cut · ${secondsShort(afterSec)} after`}
          </span>
          <button
            type="button"
            disabled={!enabled || keeping || cut === 0}
            onClick={onKeep}
            className="al-cell w-20 border-r-0"
            data-testid="clean-keep"
            {...infoProps(
              'Keep the cleaned copy',
              cut === 0
                ? 'Waits for a part to be cut: press a ring, or anywhere on the wave.'
                : `Makes the cleaned copy a take of its own, "${sound.name} clean", listed under Takes and put in hand as the brush. ${sound.name} itself, and every stroke painted with it, stays as it is.`,
            )}
          >
            {keeping ? 'Keeping' : 'Keep'}
          </button>
        </div>
      </div>
    </div>
  )
}
