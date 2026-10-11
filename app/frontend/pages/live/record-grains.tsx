import { useEffect, useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent as ReactPointerEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { MainAction, Row, Says, Tick, Well } from '@/kit'

import RecordNote from './record-mode-note'
import { grainMarkPaths, grainMarks, grainWavePath } from '@/audio/grain-picture'
import { keyboardNoteLabel } from './keymap'
import { NUMBER_DRAG_INFO } from './number-drag'
import { KeepAction, WAY_ICONS, type WayState } from './record-way'
import { secondsShort } from './time-text'
import { GRAIN_HOME_NOTE, GRAIN_RANGES, type GrainSound, type GrainView } from './use-grains'

/** Grains, as the page holds it and the panel shows it. */
export interface GrainsTools {
  /** The sound that is open as the wave; null before one is. */
  sound: GrainSound | null
  /** What Open would open now: the selected stroke's sound, else the brush; null when there is neither. */
  openable: string | null
  /** A sound is being decoded. */
  busy: boolean
  /** Grains sound. */
  sounding: boolean
  /** The pitch the keys last set, as a note number. */
  pitch: number
  size: number
  spray: number
  density: number
  hold: boolean
  /** The wave is scrubbed: the sound is heard under the hand, and no grains play. */
  scrub: boolean
  /** Why nothing was opened, played or kept; null when there is nothing to say. */
  note: string | null
  /** A Keep is waiting for a sound to die away, or landing. */
  keeping: boolean
  /** The cloud, read each frame by the drawing. */
  view: GrainView
  onOpen: () => void
  /** A spot is pressed, 0 to 1 through the sound. */
  onPress: (at: number) => void
  onMove: (at: number) => void
  onRelease: () => void
  onHoldChange: (hold: boolean) => void
  onScrubChange: (scrub: boolean) => void
  onSet: (name: 'size' | 'spray' | 'density', value: number) => void
  onKeep: () => void
  onInstrument: () => void
  onNoteDismiss: () => void
}

const NUMBER_FIELD = 'al-field al-way__figure'

/** How far an arrow key moves the spot: a fiftieth of the sound. */
export const GRAIN_KEY_STEP = 0.02

/** One of the three settings: its name and its number, dragged or typed. */
function Setting({
  name,
  label,
  value,
  unit,
  text,
  onSet,
}: {
  name: 'size' | 'spray' | 'density'
  label: string
  value: number
  unit: string
  text: string
  onSet: GrainsTools['onSet']
}) {
  const range = GRAIN_RANGES[name]
  const [draft, setDraft] = useState<string | null>(null)
  return (
    <label className="al-way__number" title={text}>
      <span>{label}</span>
      <input
        type="number"
        min={range.min}
        max={range.max}
        step={range.step}
        value={draft ?? String(value)}
        onChange={(event) => {
          const typed = event.target.valueAsNumber
          const fits = Number.isFinite(typed) && typed >= range.min && typed <= range.max
          setDraft(fits ? null : event.target.value)
          if (fits) onSet(name, typed)
        }}
        onBlur={() => setDraft(null)}
        className={NUMBER_FIELD}
        aria-label={label}
        data-testid={`grains-${name}`}
        {...infoProps(label, infoText(text, `${range.min} to ${range.max}${unit ? ` ${unit}` : ''}.`, NUMBER_DRAG_INFO))}
      />
    </label>
  )
}

/**
 * The grains that sound and the spot they are taken from, over the wave.
 * They move every frame, so they are drawn straight onto the page from what
 * the cloud is set to, and React is not told.
 */
function Cloud({ view, sounding }: { view: GrainView; sounding: boolean }) {
  const spotRef = useRef<SVGPathElement>(null)
  const faintRef = useRef<SVGPathElement>(null)
  const midRef = useRef<SVGPathElement>(null)
  const fullRef = useRef<SVGPathElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view

  useEffect(() => {
    const put = () => {
      const { cloud, sec, spot } = viewRef.current.read()
      spotRef.current?.setAttribute('d', spot === null ? '' : `M${(spot * 100).toFixed(2)} 0V100`)
      const [faint, mid, full] = cloud ? grainMarkPaths(grainMarks(sec, cloud)) : ['', '', '']
      faintRef.current?.setAttribute('d', faint)
      midRef.current?.setAttribute('d', mid)
      fullRef.current?.setAttribute('d', full)
    }
    put()
    if (!sounding || typeof requestAnimationFrame === 'undefined') return
    let frame = 0
    const draw = () => {
      put()
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => {
      cancelAnimationFrame(frame)
      // Let go: the marks go, the spot stays.
      put()
    }
  }, [sounding])

  return (
    <>
      <path ref={faintRef} stroke="var(--lm-accent)" strokeOpacity="0.3" strokeWidth="2" vectorEffect="non-scaling-stroke" data-testid="grains-marks-faint" />
      <path ref={midRef} stroke="var(--lm-accent)" strokeOpacity="0.6" strokeWidth="2" vectorEffect="non-scaling-stroke" data-testid="grains-marks-mid" />
      <path ref={fullRef} stroke="var(--lm-accent)" strokeWidth="2" vectorEffect="non-scaling-stroke" data-testid="grains-marks" />
      <path ref={spotRef} stroke="var(--lm-text)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="grains-spot" />
    </>
  )
}

/** What Grains is doing now: at the head of its controls, and on its row in the list. */
export function grainsState(grains: GrainsTools): WayState {
  const { sound, sounding, scrub } = grains
  return {
    text: sounding ? 'Sounding' : sound ? 'Sound open' : 'No sound open',
    lit: sounding,
    title: 'Grains, now',
    info: sounding
      ? 'Grains sound: small pieces of the open sound, played from the spot that is pressed.'
      : sound
        ? scrub
          ? `${sound.name} is open, and Scrub is on: drag across its wave to hear it under the hand.`
          : `${sound.name} is open: press a spot of its wave and grains play from there.`
        : 'No sound is open yet, so there is nothing to press.',
  }
}

/**
 * Grains, in the Record panel: what it does in a sentence, Open with the
 * sound that is open and Keep beside it, the three settings, Hold and Scrub
 * and the way to the keys as rows, and under them the sound as a wave that
 * is pressed to play grains from a spot.
 */
export default function GrainsBody({ enabled, grains }: { enabled: boolean; grains: GrainsTools }) {
  const {
    sound,
    openable,
    busy,
    sounding,
    pitch,
    size,
    spray,
    density,
    hold,
    scrub,
    note,
    keeping,
    view,
    onOpen,
    onPress,
    onMove,
    onRelease,
    onHoldChange,
    onScrubChange,
    onSet,
    onKeep,
    onInstrument,
    onNoteDismiss,
  } = grains
  const wave = useMemo(() => (sound ? grainWavePath(sound.wave) : ''), [sound])
  const waveRef = useRef<HTMLDivElement>(null)
  const down = useRef(false)

  /** Where a pointer is, 0 to 1 across the wave. */
  const at = (event: ReactPointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect()
    return box.width > 0 ? Math.min(1, Math.max(0, (event.clientX - box.left) / box.width)) : 0
  }
  const lift = () => {
    if (!down.current) return
    down.current = false
    onRelease()
  }
  const key = (event: ReactKeyboardEvent<HTMLDivElement>) => {
    if (!sound) return
    const spot = view.read().spot ?? 0.5
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') {
      event.preventDefault()
      const next = Math.min(1, Math.max(0, spot + (event.key === 'ArrowLeft' ? -GRAIN_KEY_STEP : GRAIN_KEY_STEP)))
      // An arrow plays the spot it moves to for as long as it is held, and moves it while it repeats.
      if (down.current) onMove(next)
      else {
        down.current = true
        onPress(next)
      }
      return
    }
    if (event.key === ' ' || event.key === 'Enter') {
      event.preventDefault()
      if (event.repeat || down.current) return
      down.current = true
      onPress(spot)
    }
  }
  const keyUp = (event: ReactKeyboardEvent<HTMLDivElement>) => {
    if ([' ', 'Enter', 'ArrowLeft', 'ArrowRight'].includes(event.key)) lift()
  }
  const pitchName = keyboardNoteLabel(pitch)
  const away = pitch - GRAIN_HOME_NOTE

  return (
    <div className="al-way">
      <Says>Open any sound as a wave and press a spot of it: small grains of the sound play from there for as long as you press. The keys set their pitch.</Says>
      <div className="al-way__acts">
        <MainAction
          icon={WAY_ICONS.open}
          tone={sound ? 'line' : 'fill'}
          disabled={!enabled || busy || openable === null}
          title={openable ? `Open ${openable} as the wave` : 'Open a sound as the wave: pick one in the browser, or select a stroke'}
          onClick={onOpen}
          data-testid="grains-open"
          {...infoProps(
            'Open',
            !enabled
              ? 'Waits for the audio engine: until it runs no sound can be opened.'
              : infoText(
                  'Opens a sound as the wave below: the sound of the selected stroke, with the spot where the stroke begins in it, or else the sound in hand in the browser. Any sample, take or stroke can be opened.',
                  openable ? `Now it would open ${openable}.` : 'Nothing is in hand: pick a sound in the browser, or select a stroke.',
                ),
          )}
        >
          {busy ? 'Opening' : sound ? 'Open another' : 'Open a sound'}
        </MainAction>
        <span
          className="al-way__now"
          data-testid="grains-sound"
          {...infoProps(
            'The open sound',
            sound
              ? `${sound.name}, ${secondsShort(sound.durationSec)} long, is open: its wave is below, and a press on it plays grains from that spot.`
              : 'No sound is open yet. Open takes the selected stroke\'s sound, or the one in hand in the browser.',
          )}
        >
          {sound ? `${sound.name} · ${secondsShort(sound.durationSec)}` : openable ? `It would open ${openable}` : 'Pick a sound or select a stroke first'}
        </span>
        <KeepAction
          keeping={keeping}
          disabled={!enabled || keeping}
          title="Keep what was heard as a take with its stroke"
          onClick={onKeep}
          data-testid="grains-keep"
          {...infoProps(
            'Keep what was heard',
            infoText(
              scrub
                ? 'Lays the last drag across the wave on the field: a take of what was heard under the hand, from where it began to move to where it stopped, at most one pass of the loop long. One undo step.'
                : 'Lays what the grains just played on the field: a take of the sound itself, from the first press to where it died away, at most one pass of the loop long. One undo step.',
              scrub ? 'A new drag takes the place of the one before it.' : 'Presses with less than two seconds between them are one phrase. Grains that still sound are let go first.',
            ),
          )}
        />
      </div>
      <div className="al-way__rows">
        <Row name="Grain">
          <Setting name="size" label="Size" unit="ms" value={size} onSet={onSet} text="How long each grain lasts, in milliseconds. Short grains turn the spot into a grainy buzz; long ones let more of the sound through." />
          <Setting name="spray" label="Spray" unit="" value={spray} onSet={onSet} text="How far from the spot a grain may start. At 0 every grain starts on the spot; at 1 they come from all over the sound." />
          <Setting name="density" label="Density" unit="" value={density} onSet={onSet} text="Density: how many grains overlap at once. Few leave a pulsing, broken sound; many a smooth cloud at the same loudness." />
        </Row>
        <Row name="Press" hint={scrub ? 'Drag to hear the sound itself' : hold ? 'Grains go on after you let go' : 'Grains sound while you press'}>
          <Tick
            on={hold}
            onChange={onHoldChange}
            title="Hold: grains go on sounding after the press is let go"
            data-testid="grains-hold"
            {...infoProps(
              'Hold',
              hold
                ? 'On: grains go on sounding after the press is let go, and a new press moves the spot under them. Off lets them go.'
                : 'Off: grains sound while the wave is pressed. On, they go on after the press is let go, so the hands are free for the keys and the settings.',
            )}
          >
            Hold
          </Tick>
          <Tick
            on={scrub}
            onChange={onScrubChange}
            title="Scrub: drag across the wave and hear the sound under the hand"
            data-testid="grains-scrub"
            {...infoProps(
              'Scrub',
              scrub
                ? 'On: dragging across the wave plays the sound under the hand, forwards or backwards and as fast as the hand goes, and it is silent while the hand is still. No grains play. Keep keeps the last drag as a take. Off gives the wave back to the grains.'
                : 'Off: a press on the wave plays grains. On, dragging across the wave plays the sound itself under the hand, like a reel pulled past a head, and Keep keeps that drag as a take.',
            )}
          >
            Scrub
          </Tick>
        </Row>
        <Row name="Keys" hint="The pitch the keys set">
          <MainAction
            small
            tone="plain"
            disabled={!enabled || sound === null}
            title="Play the open sound from the keys, as the Grain instrument on this spot and these settings"
            onClick={onInstrument}
            data-testid="grains-instrument"
            {...infoProps(
              'Instrument',
              sound
                ? 'Puts the Grain instrument under the keys, on this spot, Size, Spray and Density, playing the open sound: every key is then a cloud from the spot at its own pitch. The sound becomes the sound in hand. One undo step takes the instrument back.'
                : 'Waits for a sound to be open. Then it puts the Grain instrument under the keys, on the spot and settings set here.',
            )}
          >
            Make it the instrument
          </MainAction>
          <span
            className="al-way__read"
            data-testid="grains-pitch"
            {...infoProps(
              'Pitch',
              infoText(
                `The keys set the pitch of the grains: ${pitchName} now, ${away === 0 ? 'the sound at its own pitch' : `${Math.abs(away)} ${Math.abs(away) === 1 ? 'semitone' : 'semitones'} ${away > 0 ? 'above' : 'below'} its own`}. ${keyboardNoteLabel(GRAIN_HOME_NOTE)} is its own pitch.`,
                'While grains sound a key changes their pitch and does not play the instrument.',
              ),
            )}
          >
            {pitchName}
          </span>
        </Row>
      </div>
      <Well
        className="al-way__well"
        caption={sound ? (scrub ? 'Drag across the wave to hear the sound under your hand.' : 'Press a spot and grains play from there. Drag and they follow.') : 'The sound shows here as a wave once it is open.'}
        data-testid="grains-display"
      >
        <div
          ref={waveRef}
          role="slider"
          tabIndex={sound ? 0 : -1}
          aria-label="Spot in the sound"
          aria-valuemin={0}
          aria-valuemax={100}
          aria-valuenow={Math.round((view.read().spot ?? 0) * 100)}
          aria-disabled={sound === null}
          className={`absolute inset-0 touch-none select-none ${sound ? 'cursor-crosshair' : ''}`}
          onPointerDown={(event) => {
            if (event.button !== 0 || !sound) return
            // The press is the wave's until the pointer comes up, wherever it has drifted to.
            event.currentTarget.setPointerCapture?.(event.pointerId)
            down.current = true
            onPress(at(event))
          }}
          onPointerMove={(event) => {
            if (down.current) onMove(at(event))
          }}
          onPointerUp={lift}
          onPointerCancel={lift}
          onKeyDown={key}
          onKeyUp={keyUp}
          onBlur={lift}
          data-testid="grains-wave"
          data-sounding={sounding}
          data-scrub={scrub}
          {...infoProps(
            'The wave',
            sound && scrub
              ? infoText(
                  'The open sound from its start on the left to its end on the right. Scrub is on: press and drag, and the sound is heard under the hand, forwards to the right and backwards to the left, at the speed of the hand. Held still it is silent. The line is where it is read.',
                  'A mouse, a trackpad or a finger drags it. With the wave in focus the left and right arrows move through it a step at a time.',
                )
              : sound
              ? infoText(
                  'The open sound from its start on the left to its end on the right. Press a spot and grains play from there, drawn as they sound; drag and they follow. The line is the spot.',
                  hold ? 'Hold is on: they go on after the press is let go.' : 'They sound while it is pressed.',
                  'With the wave in focus the left and right arrows move the spot and play it, and Space or Enter plays it where it is.',
                )
              : 'Empty until a sound is open. Then it shows that sound as a wave, and a press on it plays grains from the spot pressed.',
          )}
        >
          <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="absolute inset-0 size-full" aria-hidden="true" fill="none">
            <path d={wave} stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="grains-wave-path" />
            <Cloud view={view} sounding={sounding} />
          </svg>
        </div>
      </Well>
      <RecordNote note={note} testId="grains-note" closes="Shuts this note and shows the controls it stands over again. The next press tries again." onDismiss={onNoteDismiss} />
    </div>
  )
}
