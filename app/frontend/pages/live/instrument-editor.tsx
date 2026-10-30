import { useEffect, useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent as ReactPointerEvent } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { GRAIN_WAVE_COLUMNS, grainWave, grainWavePath } from '@/audio/grain-picture'
import {
  INSTRUMENT_NAME_MAX,
  SOUND_FRAMES_MIN,
  SOUND_GAIN_MAX_DB,
  SOUND_GAIN_MIN_DB,
  isSoundEdited,
  keyName,
  soundEdit,
  withSoundEdit,
  type InstrumentSound,
  type MadeInstrument,
  type SoundEdit,
} from '@/audio/made-instruments'
import { keyLine, keysLine } from './info-keys'
import { levelReadout } from './paint-tools'
import { commaAsPoint } from './time-text'
import type { EditScope } from './instrument-edits'

/** Edit sounds, as the page holds it and the window shows it. */
export interface InstrumentEditorTools {
  /** The instrument whose sounds are open; null shuts the window. */
  instrument: MadeInstrument | null
  /** The recording that holds its sounds. */
  take: PlanarAudio | null
  /** The sound that is picked. */
  sound: InstrumentSound | null
  /** The sound being heard, by name. */
  hearing: string | null
  /** Why nothing was heard; null when there is nothing to say. */
  note: string | null
  /**
   * Where an edit made here goes. The open piece, where it plays this
   * instrument: the edit stays in the piece and is under the keys as soon as
   * it is made. Else the instrument in the library.
   */
  where: EditScope
  /** The piece keeps edits of its own for this instrument's sounds, in place of the library's. */
  own: boolean
  /** How many of the sounds play otherwise in the piece than the library's instrument has them. */
  differs: number
  onPick: (name: string) => void
  /** Changes one sound's edit, or every sound's (`name` null); `change` null puts it back as it was made. */
  onEdit: (name: string | null, change: SoundEdit | null) => void
  /** Saves the piece's edits to the instrument in the library. */
  onSave: () => void
  /** Saves the instrument as the piece plays it as a new one of the library, under `name`, and has the piece play that one. */
  onSaveAs: (name: string) => void
  /** Lets go of the piece's own edits: it plays the instrument as the library has it again. */
  onRevert: () => void
  /** Plays a sound as it is edited now; null stops. */
  onHear: (name: string | null) => void
  onClose: () => void
}

/** What the window says of where an edit goes: first where, then how the piece's sounds stand to the library's. */
export function scopeLine(where: EditScope, own: boolean, differs: number, sounds: number): string {
  if (where === 'library') return 'Edits go to your library · this piece does not play it'
  if (!own) return 'Edits stay in this piece · it plays as your library has it'
  if (differs === 0) return 'Edits stay in this piece · the same as your library now'
  return `Edits stay in this piece · ${differs} of ${sounds} ${sounds === 1 ? 'sound differs' : 'sounds differ'} from your library`
}

/** How much of the sound the wave shows across the window: 1 is all of it. */
export const EDITOR_ZOOMS = [1, 4, 16] as const

/** What one press of an arrow key moves a handle by, in seconds; with Shift, ten times that. */
const NUDGE_SEC = 0.001
/** What the arrow keys step a field of seconds by. */
const FIELD_STEP_SEC = 0.01

/** The part of a sound that a drag takes hold of. */
type Part = 'start' | 'end' | 'fade-in' | 'fade-out'

/** Seconds as a field shows them: thousandths at most, no trailing zeros. */
export function secondsField(sec: number): string {
  return String(Math.round(Math.max(0, sec) * 1000) / 1000)
}

/** Seconds beside the wave: "1.2 s", "0.045 s". */
function secondsRead(sec: number): string {
  return `${secondsField(sec)} s`
}

/** The keys a sound plays on, as its zones have them: "C3", or "A2 to D#3". */
function keysOf(instrument: MadeInstrument, name: string): string | null {
  const zones = instrument.zones.filter((zone) => zone.sample === name)
  if (zones.length === 0) return null
  const lo = Math.min(...zones.map((zone) => zone.loKey ?? zone.rootKey))
  const hi = Math.max(...zones.map((zone) => zone.hiKey ?? zone.rootKey))
  return lo === hi ? keyName(lo) : `${keyName(lo)} to ${keyName(hi)}`
}

/** The change a drag of `part` to `frame` asks for, held so that the sound keeps a length, its other end stays put and a fade stops where the other begins. */
function dragged(part: Part, frame: number, edit: Required<SoundEdit>, frames: number): SoundEdit {
  const least = Math.min(SOUND_FRAMES_MIN, frames)
  if (part === 'start') return { start: Math.max(0, Math.min(frame, edit.end - least)) }
  if (part === 'end') return { end: Math.max(edit.start + least, Math.min(frame, frames)) }
  if (part === 'fade-in') return { fadeIn: Math.max(0, Math.min(frame, edit.end - edit.fadeOut) - edit.start) }
  return { fadeOut: Math.max(0, edit.end - Math.max(frame, edit.start + edit.fadeIn)) }
}

const PART_INFO: Record<Part, { title: string; text: string }> = {
  start: {
    title: 'Trim start',
    text: 'Drag to set where the sound starts: what is left of it no longer plays. A double-click puts the start back where the sound was made to begin. With the keys on it, Left and Right move it by a thousandth of a second, ten with Shift.',
  },
  end: {
    title: 'Trim end',
    text: 'Drag to set where the sound stops: what is right of it no longer plays. A double-click puts the end back where the sound was made to end. With the keys on it, Left and Right move it by a thousandth of a second, ten with Shift.',
  },
  'fade-in': {
    title: 'Fade in',
    text: 'Drag along the top edge to set how long the sound takes to rise from silence, from where it starts; it stops where the fade out begins. A double-click takes the fade away. With the keys on it, Left and Right move it by a thousandth of a second, ten with Shift.',
  },
  'fade-out': {
    title: 'Fade out',
    text: 'Drag along the top edge to set how long the sound takes to fall to silence, to where it stops; it stops where the fade in ends. A double-click takes the fade away. With the keys on it, Left and Right move it by a thousandth of a second, ten with Shift.',
  },
}

interface FigureCellProps {
  label: string
  /** The value as it is kept. */
  value: number
  min: number
  max: number
  step: number
  /** The value as the field writes it. */
  write: (value: number) => string
  unit: string
  onCommit: (value: number) => void
  info: string
  testId: string
}

/** A figure with its label in one cell: kept when the field is left, at Return, and at each step of the arrow keys. */
function FigureCell({ label, value, min, max, step, write, unit, onCommit, info, testId }: FigureCellProps) {
  // What is being typed, so "0." on the way to "0.25" is not rewritten under the caret.
  const [draft, setDraft] = useState<string | null>(null)
  const held = (typed: number) => Math.min(max, Math.max(min, typed))
  const commit = (text: string | null) => {
    setDraft(null)
    if (text === null) return
    const typed = Number(commaAsPoint(text.trim()))
    if (text.trim() !== '' && Number.isFinite(typed) && held(typed) !== value) onCommit(held(typed))
  }
  return (
    <label className="al-sounds__figure flex shrink-0 items-center border-r border-al-border pl-1.5 text-[10px] text-al-muted" {...infoProps(label, infoText(info, `Return keeps what is typed; Esc leaves it as it was. Up and Down step by ${step} ${unit}.`))}>
      <span className="pr-1 whitespace-nowrap">{label}</span>
      <input
        type="text"
        inputMode="decimal"
        value={draft ?? write(value)}
        onChange={(event) => setDraft(event.target.value)}
        onBlur={() => commit(draft)}
        onKeyDown={(event) => {
          // The keys typed here are the field's: none of them reaches the page's own.
          event.stopPropagation()
          if (event.key === 'Enter') commit(draft)
          else if (event.key === 'Escape') setDraft(null)
          else if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
            event.preventDefault()
            const from = draft === null ? value : Number(commaAsPoint(draft.trim()))
            const next = held((Number.isFinite(from) ? from : value) + (event.key === 'ArrowUp' ? step : -step))
            setDraft(null)
            if (next !== value) onCommit(next)
          }
        }}
        aria-label={`${label}, in ${unit}`}
        className="al-field w-12 grow px-1 font-mono text-[10px]"
        data-testid={testId}
      />
    </label>
  )
}

/**
 * Edit sounds, a window over the page: the sounds of an instrument of the
 * person's own, listed at the left, and the picked one as a wave. Its ends
 * are dragged to set where it starts and stops and its top corners to fade
 * it in and out, as a stroke's are on the field; the fields under the wave
 * set the same in figures, with its level. The recording is never changed.
 */
export default function InstrumentEditorWindow({ enabled, editor }: { enabled: boolean; editor: InstrumentEditorTools }) {
  const { instrument, take, sound, hearing, note, where, own, differs, onPick, onEdit, onSave, onSaveAs, onRevert, onHear, onClose } = editor
  const playing = where === 'piece'
  const [zoom, setZoom] = useState<(typeof EDITOR_ZOOMS)[number]>(1)
  /** The name being typed for Save as new, and the instrument it is for; null while none is asked for. */
  const [naming, setNaming] = useState<{ id: string; name: string } | null>(null)
  /** The edit as a drag has it, until the drag is let go and it is kept. */
  const [drag, setDrag] = useState<{ sound: string; part: Part; change: SoundEdit } | null>(null)
  const waveRef = useRef<HTMLDivElement>(null)
  const start = sound?.start ?? 0
  const frames = sound ? Math.max(1, Math.round(sound.frames)) : 1
  const wave = useMemo(() => {
    if (!take || !sound) return ''
    const channels = take.channels.slice(0, sound.channels).map((channel) => channel.subarray(start, start + frames))
    return grainWavePath(grainWave(channels, GRAIN_WAVE_COLUMNS * Math.min(zoom, 4)))
  }, [take, sound?.name, sound?.channels, start, frames, zoom])
  const open = Boolean(instrument && take && sound)
  // The focus goes back where it was when the window shuts: to the Edit sounds cell it was opened from.
  useEffect(() => {
    if (!open) return
    const before = document.activeElement
    return () => {
      // What took the focus meanwhile keeps it: only a focus that went with the window is put back.
      const active = document.activeElement
      if ((!active || active === document.body) && before instanceof HTMLElement && before.isConnected) before.focus()
    }
  }, [open])
  if (!instrument || !take || !sound) {
    // A drag the window was shut under is let go of: it is not painted when the window opens again.
    if (drag) setDrag(null)
    if (naming) setNaming(null)
    return null
  }
  // A name was being typed for another instrument, or the piece left this one meanwhile: it is not asked for here.
  const typing = naming && naming.id === instrument.id && playing ? naming : null
  const saveAs = () => {
    if (!typing) return
    setNaming(null)
    onSaveAs(typing.name)
  }

  const rate = take.sampleRate
  const kept = soundEdit(sound)
  // A drag is shown as it would be kept, so a fade stops where the other begins while it is dragged too.
  const edit = drag && drag.sound === sound.name ? soundEdit(withSoundEdit(sound, drag.change)) : kept
  const sec = (count: number) => count / rate
  const at = (frame: number) => `${(frame / frames) * 100}%`
  const edited = instrument.sounds.filter(isSoundEdited).length
  const keys = keysOf(instrument, sound.name)

  /** The frame of the sound under a pointer. */
  const frameAt = (clientX: number): number => {
    const box = waveRef.current?.getBoundingClientRect()
    if (!box || box.width === 0) return 0
    return Math.round(Math.min(1, Math.max(0, (clientX - box.left) / box.width)) * frames)
  }
  const handle = (part: Part) => ({
    onPointerDown: (event: ReactPointerEvent<HTMLElement>) => {
      if (event.button !== 0) return
      event.preventDefault()
      event.currentTarget.setPointerCapture?.(event.pointerId)
      event.currentTarget.focus()
      setDrag({ sound: sound.name, part, change: {} })
    },
    onPointerMove: (event: ReactPointerEvent<HTMLElement>) => {
      if (!drag || drag.part !== part) return
      setDrag({ sound: sound.name, part, change: dragged(part, frameAt(event.clientX), kept, frames) })
    },
    onPointerUp: (event: ReactPointerEvent<HTMLElement>) => {
      event.currentTarget.releasePointerCapture?.(event.pointerId)
      if (!drag || drag.part !== part) return
      const { change } = drag
      setDrag(null)
      if (Object.keys(change).length > 0) onEdit(sound.name, change)
    },
    onPointerCancel: () => setDrag(null),
    onDoubleClick: () => onEdit(sound.name, part === 'start' ? { start: 0 } : part === 'end' ? { end: 0 } : part === 'fade-in' ? { fadeIn: 0 } : { fadeOut: 0 }),
    onKeyDown: (event: ReactKeyboardEvent<HTMLElement>) => {
      if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return
      event.preventDefault()
      event.stopPropagation()
      const by = Math.max(1, Math.round((event.shiftKey ? 10 : 1) * NUDGE_SEC * rate)) * (event.key === 'ArrowRight' ? 1 : -1)
      const from = part === 'start' ? kept.start : part === 'end' ? kept.end : part === 'fade-in' ? kept.start + kept.fadeIn : kept.end - kept.fadeOut
      onEdit(sound.name, dragged(part, from + by, kept, frames))
    },
  })
  const slider = (part: Part, now: number, text: string) => ({
    role: 'slider' as const,
    tabIndex: 0,
    'aria-label': PART_INFO[part].title,
    'aria-orientation': 'horizontal' as const,
    'aria-valuemin': 0,
    'aria-valuemax': Math.round(sec(frames) * 1000),
    'aria-valuenow': Math.round(now * 1000),
    'aria-valuetext': text,
    'data-hot': drag?.part === part || undefined,
    ...infoProps(PART_INFO[part].title, PART_INFO[part].text),
  })
  const hot = (part: Part) => drag?.part === part

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2"
      role="presentation"
      data-testid="instrument-editor-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps('Dimmed page', infoText('The page is dimmed while Edit sounds is open. A press here closes it; every edit made is kept.', keyLine('overlay.dismiss')))}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="instrument-editor-title"
        className="al-sounds flex w-full max-w-[960px] flex-col border border-al-border bg-al-panel text-[11px]"
        data-testid="instrument-editor"
        data-instrument-id={instrument.id}
        {...infoProps(
          'Edit sounds',
          infoText(
            'The sounds of an instrument of your own, each as a wave: where it starts and stops, how it fades in and out, and its level beside the others. An edit is kept as it is made. The recording that holds the sounds is never changed, so Reset puts a sound back as it was made.',
            playing
              ? 'This piece plays the instrument, so an edit stays in this piece, as a device\'s settings stay in a set: the instrument in your library is left as it is until you save to it.'
              : 'This piece does not play the instrument, so an edit goes to the instrument in your library.',
          ),
        )}
      >
        <div className="al-bar al-sounds__head flex shrink-0 items-stretch border-b border-al-border bg-al-raised" data-testid="instrument-editor-head">
          <h2 id="instrument-editor-title" className="al-sounds__title flex min-w-0 items-center truncate px-1.5 text-[10px] text-al-text" data-testid="instrument-editor-title">
            Edit sounds · {instrument.name} · {instrument.sounds.length} {instrument.sounds.length === 1 ? 'sound' : 'sounds'}
            {playing ? ' · on Keys now' : ''}
          </h2>
          {EDITOR_ZOOMS.map((times) => (
            <button
              key={times}
              type="button"
              aria-pressed={zoom === times}
              onClick={() => setZoom(times)}
              className={`al-cell w-10 border-l border-r-0 ${zoom === times ? 'al-cell--on' : ''}`}
              data-testid={`instrument-editor-zoom-${times}`}
              {...infoProps(`Zoom ${times}×`, times === 1 ? 'Shows the whole sound across the window.' : `Shows the wave ${times} times as wide, to set a start or a fade closely; the wave then scrolls sideways.`)}
            >
              {times}×
            </button>
          ))}
          <button type="button" onClick={onClose} className="al-cell w-[60px] border-l border-r-0" data-testid="instrument-editor-close" {...infoProps('Close', infoText('Closes Edit sounds. Every edit made is kept already.', keyLine('overlay.dismiss')))}>
            Close
          </button>
        </div>
        <div className="al-bar al-sounds__scope flex shrink-0 items-stretch border-b border-al-border" data-testid="instrument-editor-scope" data-where={where} data-own={own || undefined} data-differs={differs}>
          {typing ? (
            <>
              <label htmlFor="instrument-editor-new-name" className="flex shrink-0 items-center px-1.5 text-[10px] whitespace-nowrap text-al-muted">
                New instrument
              </label>
              <input
                id="instrument-editor-new-name"
                autoFocus
                value={typing.name}
                maxLength={INSTRUMENT_NAME_MAX}
                onChange={(event) => setNaming({ id: instrument.id, name: event.target.value })}
                onFocus={(event) => event.currentTarget.select()}
                onKeyDown={(event) => {
                  // The keys typed here are the field's: Esc lets go of the name, and the window stays open.
                  event.stopPropagation()
                  if (event.key === 'Enter') saveAs()
                  if (event.key === 'Escape') setNaming(null)
                }}
                className="al-field min-w-0 flex-1 px-1 text-[10px]"
                data-testid="instrument-editor-new-name"
                {...infoProps('Name of the new instrument', infoText('The name the new instrument is listed under in your library. A name another instrument has is given a number. Esc lets go of it, and nothing is saved.', keysLine('Enter')))}
              />
              <button type="button" onClick={saveAs} className="al-cell w-[50px] shrink-0 border-l" data-testid="instrument-editor-new-save" {...infoProps('Save', 'Saves the instrument as this piece plays it as a new instrument of your library under this name, and has this piece play that one. The instrument it played is left as it is.')}>
                Save
              </button>
              <button type="button" onClick={() => setNaming(null)} className="al-cell w-[56px] shrink-0 border-r-0" data-testid="instrument-editor-new-cancel" {...infoProps('Cancel', 'Lets go of the name. Nothing is saved, and this piece keeps its edits.')}>
                Cancel
              </button>
            </>
          ) : (
            <>
              <span
                role="status"
                className="al-sounds__where flex min-w-0 items-center px-1.5 text-[10px] text-al-muted"
                data-testid="instrument-editor-where"
                {...infoProps(
                  'Where an edit goes',
                  playing
                    ? infoText(
                        'This piece plays the instrument, so an edit made here stays in this piece, as a device\'s settings stay in a set: it is saved with the piece, it is on Undo, and it is under the keys as soon as it is made. The instrument in your library is left as it is, for every other piece, until you press Save to instrument or Save as new.',
                        !own
                          ? 'No edit has been made in this piece yet: it plays the instrument as your library has it, and follows it when the library\'s is changed.'
                          : differs === 0
                            ? 'This piece keeps edits of its own, and they are the same as the library\'s now. It keeps them when the library\'s is changed.'
                            : `This piece keeps edits of its own: ${differs} of its ${instrument.sounds.length} ${instrument.sounds.length === 1 ? 'sound plays' : 'sounds play'} otherwise here than in your library.`,
                      )
                    : 'This piece does not play the instrument, so an edit made here goes to the instrument in your library: every piece that plays it as the library has it plays it so. A piece that keeps edits of its own for it is left as it is. An edit here is not on Undo; Reset puts a sound back.',
                )}
              >
                <span>{scopeLine(where, own, differs, instrument.sounds.length)}</span>
              </span>
              {playing && (
                <>
                  <button
                    type="button"
                    disabled={!own || differs === 0}
                    onClick={onSave}
                    className="al-cell w-[104px] shrink-0"
                    data-testid="instrument-editor-save"
                    {...infoProps(
                      'Save to instrument',
                      !own
                        ? 'This piece has no edits of its own to save: it plays the instrument as your library has it.'
                        : differs === 0
                          ? 'The instrument in your library already has this piece\'s edits.'
                          : `Writes this piece's edits over the ones “${instrument.name}” has in your library: ${differs} ${differs === 1 ? 'sound changes' : 'sounds change'} there. Every piece that plays it as the library has it plays it so from then on. This piece keeps its own edits.`,
                    )}
                  >
                    Save to instrument
                  </button>
                  <button
                    type="button"
                    onClick={() => setNaming({ id: instrument.id, name: instrument.name })}
                    className="al-cell w-[76px] shrink-0"
                    data-testid="instrument-editor-save-new"
                    {...infoProps('Save as new', `Saves the instrument as this piece plays it as a new instrument of your library, on the same recording, and has this piece play that one. “${instrument.name}” is left as it is. A name is asked for first.`)}
                  >
                    Save as new
                  </button>
                  <button
                    type="button"
                    disabled={!own}
                    onClick={onRevert}
                    className="al-cell w-[50px] shrink-0 border-r-0"
                    data-testid="instrument-editor-revert"
                    {...infoProps(
                      'Revert',
                      !own
                        ? 'This piece plays the instrument as your library has it: there is nothing to let go of.'
                        : `Lets go of this piece's own edits: it plays “${instrument.name}” as your library has it again, and follows it from then on. One undo step brings them back.`,
                    )}
                  >
                    Revert
                  </button>
                </>
              )}
            </>
          )}
        </div>
        <div className="al-sounds__body flex shrink-0 items-stretch">
          <ul
            role="list"
            aria-label="The sounds of the instrument"
            className="al-list al-sounds__list shrink-0 overflow-y-auto bg-al-sunken"
            data-testid="instrument-editor-sounds"
            {...infoProps('Sounds', 'Every sound of the instrument, in the order they lie in its recording. A press picks one to edit. The figure is how long it plays; a mark says it was edited.')}
          >
            {instrument.sounds.map((one) => {
              const mine = soundEdit(one)
              const changed = isSoundEdited(one)
              const on = one.name === sound.name
              return (
                <li key={one.name} className={`flex h-5 items-stretch border-b border-al-line ${on ? 'bg-al-raised' : 'hover:bg-al-raised'}`}>
                  <button
                    type="button"
                    aria-pressed={on}
                    onClick={() => onPick(one.name)}
                    className="flex min-w-0 flex-1 items-center gap-1 px-1.5 text-left text-al-text"
                    data-testid="instrument-editor-sound"
                    data-sound={one.name}
                    data-edited={changed || undefined}
                    {...infoProps(
                      `Sound: ${one.name}`,
                      infoText(
                        on ? 'Picked: its wave is shown, and the fields under it are its own.' : 'Picks this sound: its wave is shown, and the fields under it are then its own.',
                        `It plays ${secondsRead(sec(mine.end - mine.start))}${changed ? ` of the ${secondsRead(sec(one.frames))} it was made with` : ', as it was made'}${keysOf(instrument, one.name) ? `, on ${keysOf(instrument, one.name)}` : ''}.`,
                      ),
                    )}
                  >
                    <span className="min-w-0 flex-1 truncate">{one.name}</span>
                    {changed && <span aria-hidden="true" className="size-[5px] shrink-0 bg-[var(--lm-accent)]" data-testid="instrument-editor-edited" />}
                    <span className={`shrink-0 font-mono text-[9px] ${on ? 'text-al-muted' : 'text-al-dim'}`}>{secondsRead(sec(mine.end - mine.start))}</span>
                  </button>
                </li>
              )
            })}
          </ul>
          <div className="relative min-h-0 min-w-0 flex-1 overflow-x-auto overflow-y-hidden bg-al-sunken" data-testid="instrument-editor-display">
            <div
              ref={waveRef}
              role="group"
              aria-label={`The sound ${sound.name}`}
              className="relative h-full touch-none select-none"
              style={{ width: `${zoom * 100}%` }}
              data-testid="instrument-editor-wave"
              data-start={edit.start}
              data-end={edit.end}
              data-fade-in={edit.fadeIn}
              data-fade-out={edit.fadeOut}
              {...infoProps('The wave', 'The picked sound as it was made, from its start on the left to its end on the right. The lit part is what plays; the sloping line at each end is its fade. Drag an end to trim it, a top corner to fade it.')}
            >
              <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="pointer-events-none absolute inset-0 size-full" aria-hidden="true" fill="none">
                <path d={wave} stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="instrument-editor-wave-path" />
                {/* How loud it plays from its start to its end: up through the fade in, level, down through the fade out. */}
                <path
                  d={`M${(edit.start / frames) * 100} 100L${((edit.start + edit.fadeIn) / frames) * 100} 0L${((edit.end - edit.fadeOut) / frames) * 100} 0L${(edit.end / frames) * 100} 100`}
                  stroke="var(--lm-accent)"
                  strokeWidth="1"
                  vectorEffect="non-scaling-stroke"
                  data-testid="instrument-editor-shape"
                />
              </svg>
              {/* What a trim leaves out, dimmed on either side. */}
              {edit.start > 0 && <div aria-hidden="true" className="pointer-events-none absolute inset-y-0 left-0 bg-al-chrome/70" style={{ width: at(edit.start) }} data-testid="instrument-editor-cut-start" />}
              {edit.end < frames && <div aria-hidden="true" className="pointer-events-none absolute inset-y-0 right-0 bg-al-chrome/70" style={{ left: at(edit.end) }} data-testid="instrument-editor-cut-end" />}
              {/* The ends: a grip of two ticks, as a stroke has on the field. */}
              <div
                {...slider('start', sec(edit.start), `Starts at ${secondsRead(sec(edit.start))}`)}
                {...handle('start')}
                className={`absolute inset-y-0 z-[1] w-[11px] cursor-ew-resize border-l ${hot('start') ? 'border-al-text' : 'border-[var(--lm-accent)]'}`}
                style={{ left: at(edit.start) }}
                data-testid="instrument-editor-trim-start"
              >
                <span aria-hidden="true" className="absolute top-1/2 left-[4px] h-[10px] w-px -translate-y-1/2 bg-al-text" />
                <span aria-hidden="true" className="absolute top-1/2 left-[7px] h-[10px] w-px -translate-y-1/2 bg-al-text" />
              </div>
              <div
                {...slider('end', sec(edit.end), `Stops at ${secondsRead(sec(edit.end))}`)}
                {...handle('end')}
                className={`absolute inset-y-0 z-[1] w-[11px] -translate-x-full cursor-ew-resize border-r ${hot('end') ? 'border-al-text' : 'border-[var(--lm-accent)]'}`}
                style={{ left: at(edit.end) }}
                data-testid="instrument-editor-trim-end"
              >
                <span aria-hidden="true" className="absolute top-1/2 right-[4px] h-[10px] w-px -translate-y-1/2 bg-al-text" />
                <span aria-hidden="true" className="absolute top-1/2 right-[7px] h-[10px] w-px -translate-y-1/2 bg-al-text" />
              </div>
              {/* The top corners: a knob each, as a stroke has on the field. */}
              <div
                {...slider('fade-in', sec(edit.fadeIn), `Fades in over ${secondsRead(sec(edit.fadeIn))}`)}
                {...handle('fade-in')}
                className={`absolute top-0 z-[2] size-[7px] cursor-ew-resize border border-al-text ${hot('fade-in') || edit.fadeIn > 0 ? 'bg-al-text' : 'bg-al-sunken'}`}
                style={{ left: at(edit.start + edit.fadeIn), transform: edit.start + edit.fadeIn === 0 ? undefined : 'translateX(-50%)' }}
                data-testid="instrument-editor-fade-in"
              />
              <div
                {...slider('fade-out', sec(edit.fadeOut), `Fades out over ${secondsRead(sec(edit.fadeOut))}`)}
                {...handle('fade-out')}
                className={`absolute top-0 z-[2] size-[7px] cursor-ew-resize border border-al-text ${hot('fade-out') || edit.fadeOut > 0 ? 'bg-al-text' : 'bg-al-sunken'}`}
                style={{ left: at(edit.end - edit.fadeOut), transform: edit.end - edit.fadeOut === frames ? 'translateX(-100%)' : 'translateX(-50%)' }}
                data-testid="instrument-editor-fade-out"
              />
            </div>
          </div>
        </div>
        <div className="al-bar al-sounds__foot flex shrink-0 items-stretch border-t border-al-border" data-testid="instrument-editor-foot">
          <FigureCell
            label="Start"
            value={sec(edit.start)}
            min={0}
            max={sec(edit.end - Math.min(SOUND_FRAMES_MIN, frames))}
            step={FIELD_STEP_SEC}
            write={secondsField}
            unit="s"
            onCommit={(value) => onEdit(sound.name, { start: Math.round(value * rate) })}
            info="Where the sound starts, in seconds from where it was made to begin: what is before it no longer plays. The left end of the wave sets the same."
            testId="instrument-editor-start"
          />
          <FigureCell
            label="End"
            value={sec(edit.end)}
            min={sec(edit.start + Math.min(SOUND_FRAMES_MIN, frames))}
            max={sec(frames)}
            step={FIELD_STEP_SEC}
            write={secondsField}
            unit="s"
            onCommit={(value) => onEdit(sound.name, { end: Math.max(1, Math.round(value * rate)) })}
            info={`Where the sound stops, in seconds from where it was made to begin: what is after it no longer plays. It was made ${secondsRead(sec(frames))} long. The right end of the wave sets the same.`}
            testId="instrument-editor-end"
          />
          <FigureCell
            label="Fade in"
            value={sec(edit.fadeIn)}
            min={0}
            max={sec(edit.end - edit.start - edit.fadeOut)}
            step={FIELD_STEP_SEC}
            write={secondsField}
            unit="s"
            onCommit={(value) => onEdit(sound.name, { fadeIn: Math.round(value * rate) })}
            info="How long the sound takes to rise from silence, in seconds from where it starts; at most up to where the fade out begins. A few thousandths take a click off a start that was cut into the sound. The left knob on the top edge sets the same."
            testId="instrument-editor-fade-in-field"
          />
          <FigureCell
            label="Fade out"
            value={sec(edit.fadeOut)}
            min={0}
            max={sec(edit.end - edit.start - edit.fadeIn)}
            step={FIELD_STEP_SEC}
            write={secondsField}
            unit="s"
            onCommit={(value) => onEdit(sound.name, { fadeOut: Math.round(value * rate) })}
            info="How long the sound takes to fall to silence, in seconds to where it stops; at most back to where the fade in ends. The right knob on the top edge sets the same."
            testId="instrument-editor-fade-out-field"
          />
          <FigureCell
            label="Level"
            value={edit.gainDb}
            min={SOUND_GAIN_MIN_DB}
            max={SOUND_GAIN_MAX_DB}
            step={1}
            write={(value) => String(Math.round(value * 10) / 10 || 0)}
            unit="dB"
            onCommit={(value) => onEdit(sound.name, { gainDb: value })}
            info={`This sound's level beside the others of its instrument, in dB, from ${SOUND_GAIN_MIN_DB} to +${SOUND_GAIN_MAX_DB}: ${levelReadout(edit.gainDb)} now. At 0 it plays as it was made. The Zone Sampler's Volume sets the level of the whole instrument.`}
            testId="instrument-editor-level"
          />
          <span
            className="al-sounds__readout flex min-w-[80px] items-center truncate border-r border-al-border px-1.5 font-mono text-[10px] text-al-muted"
            role="status"
            data-testid="instrument-editor-readout"
            {...infoProps(
              'What plays',
              infoText(
                `“${sound.name}” plays ${secondsRead(sec(edit.end - edit.start))} of the ${secondsRead(sec(frames))} it was made with${keys ? `, on ${keys}` : ''}.`,
                edited === 0 ? 'No sound of this instrument is edited.' : `${edited} of its ${instrument.sounds.length} ${instrument.sounds.length === 1 ? 'sound is' : 'sounds are'} edited.`,
                playing ? 'This piece plays the instrument: an edit is under the keys as soon as it is made, and stays in this piece.' : null,
              ),
            )}
          >
            <span className="truncate">{note ?? `${keys ? `${keys} · ` : ''}${secondsRead(sec(edit.end - edit.start))} of ${secondsRead(sec(frames))} · ${edited} edited`}</span>
          </span>
          <button
            type="button"
            disabled={!enabled}
            aria-pressed={hearing === sound.name}
            onClick={() => onHear(hearing === sound.name ? null : sound.name)}
            className={`al-cell w-[50px] shrink-0 ${hearing === sound.name ? 'al-cell--on' : ''}`}
            data-testid="instrument-editor-hear"
            {...infoProps(
              hearing === sound.name ? 'Stop' : 'Hear',
              !enabled ? 'Waits for the audio engine: sound turns on with your first click on the page.' : hearing === sound.name ? 'Stops the sound. Nothing else changes.' : 'Plays the picked sound once as it is edited now, at the pitch it was recorded at, beside the piece. The keys play it tuned to each key.',
            )}
          >
            {hearing === sound.name ? 'Stop' : 'Hear'}
          </button>
          <button
            type="button"
            disabled={instrument.sounds.length < 2}
            onClick={() => onEdit(null, { fadeIn: kept.fadeIn, fadeOut: kept.fadeOut })}
            className="al-cell w-[80px] shrink-0"
            data-testid="instrument-editor-fades-to-all"
            {...infoProps(
              'Fades to all',
              instrument.sounds.length < 2
                ? 'This instrument has one sound, so there is no other to give its fades to.'
                : `Gives every sound of the instrument this sound's fades: ${secondsRead(sec(kept.fadeIn))} in and ${secondsRead(sec(kept.fadeOut))} out, or as much of them as a shorter sound has room for. Where each starts and stops is left as it is.`,
            )}
          >
            Fades to all
          </button>
          <button
            type="button"
            disabled={!isSoundEdited(sound)}
            onClick={() => onEdit(sound.name, null)}
            className="al-cell w-[50px] shrink-0"
            data-testid="instrument-editor-reset"
            {...infoProps('Reset', isSoundEdited(sound) ? 'Puts the picked sound back as it was made: whole, with no fade, at its own level.' : 'The picked sound is as it was made.')}
          >
            Reset
          </button>
          <button
            type="button"
            disabled={edited === 0}
            onClick={() => onEdit(null, null)}
            className="al-cell w-[66px] shrink-0 border-r-0"
            data-testid="instrument-editor-reset-all"
            {...infoProps('Reset all', edited === 0 ? 'Every sound of the instrument is as it was made.' : `Puts every sound of the instrument back as it was made: ${edited} ${edited === 1 ? 'is' : 'are'} edited now.`)}
          >
            Reset all
          </button>
        </div>
      </div>
    </div>
  )
}
