import { useEffect, useRef } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { ANSWER_BEATS, type AnswerBeats } from '@/audio/answer'
import RecordNote from './record-mode-note'
import { RECORD_BAR, RECORD_GAP } from './record-sing'
import { secondsShort, secondsWords } from './time-text'
import { answerLengthSec, type AnswerFrom, type AnswerPhase, type AnswerView } from './use-answer'

/** Answer, as the page holds it and the panel shows it. */
export interface AnswerTools {
  on: boolean
  /** Which half of the round it is; null while off. */
  phase: AnswerPhase | null
  /** The round it is in, from 1; 0 before the first. */
  round: number
  from: AnswerFrom
  beats: AnswerBeats
  /** The answer just played is the next call. */
  lead: boolean
  /** Why it did not switch on or nothing was kept; null when there is nothing to say. */
  note: string | null
  /** A Keep is landing. */
  keeping: boolean
  /** The key of the piece by name, "D minor". */
  keyName: string
  /** The chord that sounds, by name; null while no chord plays. */
  chordName: string | null
  /** The selected stroke, by name; null with none selected. */
  strokeName: string | null
  /** How far through the round it is, read each frame by the drawing. */
  view: AnswerView
  onChange: (on: boolean) => void
  onFromChange: (from: AnswerFrom) => void
  onBeatsChange: (beats: AnswerBeats) => void
  onLeadChange: (lead: boolean) => void
  onKeep: () => void
  onNoteDismiss: () => void
}

/**
 * Where the round is: a line that crosses the call's half and then the
 * answer's. It moves every frame, so it is put straight onto the page.
 */
function Round({ view, on }: { view: AnswerView; on: boolean }) {
  const lineRef = useRef<HTMLDivElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view
  useEffect(() => {
    const put = () => {
      const line = lineRef.current
      if (!line) return
      const through = viewRef.current.read()
      line.style.display = through === null ? 'none' : ''
      if (through !== null) line.style.left = `${(through * 100).toFixed(2)}%`
    }
    put()
    if (!on || typeof requestAnimationFrame === 'undefined') return
    let frame = 0
    const draw = () => {
      put()
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => {
      cancelAnimationFrame(frame)
      put()
    }
  }, [on])
  return <div ref={lineRef} className="absolute inset-y-0 w-px bg-al-text" style={{ display: 'none' }} data-testid="answer-line" />
}

/**
 * Answer the piece, in the Record panel: the switch, where the call comes
 * from, how long it is, whether the answer leads, Keep, and under them the
 * round as it runs.
 */
export default function AnswerBody({ enabled, answer }: { enabled: boolean; answer: AnswerTools }) {
  const { on, phase, round, from, beats, lead, note, keeping, keyName, chordName, strokeName, view, onChange, onFromChange, onBeatsChange, onLeadChange, onKeep, onNoteDismiss } = answer
  const lengthSec = answerLengthSec(beats)
  const calls =
    from === 'stroke'
      ? strokeName
        ? `The start of ${strokeName}`
        : 'No stroke selected'
      : chordName
        ? `${chordName}, in ${keyName}`
        : `In ${keyName}`

  return (
    <>
      <div className={RECORD_BAR}>
        <button
          type="button"
          aria-pressed={on}
          disabled={!enabled}
          title="Answer: a short call sounds, then as long again is left for your answer"
          onClick={() => onChange(!on)}
          className={`al-cell w-[60px] ${on ? 'al-cell--on' : ''}`}
          data-testid="answer-on"
          {...infoProps(
            'Answer',
            !enabled
              ? 'Waits for the audio engine: until it runs no call can sound.'
              : infoText(
                  on
                    ? 'On: a call sounds, then the same length is left empty for an answer, round after round. Off stops it.'
                    : 'Sounds a short call and then leaves the same length empty for an answer, round after round, until it is switched off.',
                  'Play the answer on the keys or into the live input. Nothing is scored: there is no right answer.',
                ),
          )}
        >
          {on ? 'On' : 'Off'}
        </button>
        <span
          className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted"
          data-testid="answer-status"
          {...infoProps(
            'Answer, now',
            !on
              ? 'Off: nothing calls.'
              : phase === 'answer'
                ? `Round ${round}: the call is over and ${secondsWords(lengthSec)} are left empty. Play now.`
                : `Round ${round}: the call sounds, ${secondsWords(lengthSec)} long. The answer comes after it.`,
          )}
        >
          {!on ? 'A call, then room to answer' : phase === 'answer' ? `Round ${round} · your turn` : `Round ${round} · the call`}
        </span>
      </div>
      <div className={RECORD_BAR}>
        <button
          type="button"
          aria-pressed={from === 'key'}
          title="Call from the key and the chord that sounds"
          onClick={() => onFromChange('key')}
          className={`al-cell w-[50px] shrink ${from === 'key' ? 'al-cell--on' : ''}`}
          data-testid="answer-from-key"
          {...infoProps(
            'Call from the key',
            infoText(
              'The call is made by rule from the piece\'s key and the chord that sounds now: the notes of that chord, walked in one of six shapes, another each round. With no chord playing it is the key\'s own chord.',
              'It is played on a second copy of the instrument under the keys, so it sounds like the keys and is not kept with them.',
            ),
          )}
        >
          Key
        </button>
        <button
          type="button"
          aria-pressed={from === 'stroke'}
          title="Call with the start of the selected stroke"
          onClick={() => onFromChange('stroke')}
          className={`al-cell w-[60px] shrink ${from === 'stroke' ? 'al-cell--on' : ''}`}
          data-testid="answer-from-stroke"
          {...infoProps(
            'Call from a stroke',
            infoText(
              'The call is lifted from the selected stroke: its sound from where the stroke begins in it, for the length of the call or of the stroke, whichever is shorter.',
              strokeName ? `Now that is ${strokeName}.` : 'No stroke is selected: select one on the field.',
            ),
          )}
        >
          Stroke
        </button>
        <span className={RECORD_GAP} />
        {ANSWER_BEATS.map((one, index) => (
          <button
            key={one}
            type="button"
            aria-pressed={one === beats}
            title={`The call is ${secondsWords(answerLengthSec(one))} long, and so is the room for the answer`}
            onClick={() => onBeatsChange(one)}
            className={`al-cell min-w-0 flex-1 ${index === ANSWER_BEATS.length - 1 ? 'border-r-0' : ''} ${one === beats ? 'al-cell--on' : ''}`}
            data-testid={`answer-beats-${one}`}
            {...infoProps(
              `${secondsShort(answerLengthSec(one))} call`,
              infoText(
                `The call is ${secondsWords(answerLengthSec(one))} long (${one} beats at the piece's tempo), and the same length is left for the answer.`,
                'A change is heard from the next round.',
              ),
            )}
          >
            {secondsShort(answerLengthSec(one))}
          </button>
        ))}
      </div>
      <div className={RECORD_BAR}>
        <button
          type="button"
          aria-pressed={lead}
          title="The answer you play becomes the next call"
          onClick={() => onLeadChange(!lead)}
          className={`al-cell w-[60px] ${lead ? 'al-cell--on' : ''}`}
          data-testid="answer-lead"
          {...infoProps(
            'Lead',
            infoText(
              lead
                ? 'On: the notes you answer with on the keys are the next call, so the two of you pass a phrase back and forth as it changes.'
                : 'Off: every call is made afresh. On, the notes you answer with on the keys become the next call.',
              'An answer with no key in it leaves the call as it was. It takes keys, not the live input, and only with the call from the key.',
            ),
          )}
        >
          Lead
        </button>
        <span className={RECORD_GAP} />
        <button
          type="button"
          disabled={!enabled || keeping}
          title="Keep what you played in answer as takes with their strokes"
          onClick={onKeep}
          className="al-cell min-w-0 flex-1 border-r-0"
          data-testid="answer-keep"
          {...infoProps(
            'Keep the answers',
            infoText(
              'Lays what was played in answer on the field: takes of the keys and of the live input, with their strokes where they were played. The call is not in them. One undo step.',
              'While the timeline runs, only what lies where an answer had the floor is kept; standing still, all that was played. Answer is switched off first.',
            ),
          )}
        >
          {keeping ? 'Keeping' : 'Keep'}
        </button>
      </div>
      <div
        className="relative min-h-0 flex-1 overflow-hidden bg-al-sunken"
        data-testid="answer-display"
        data-phase={phase ?? undefined}
        {...infoProps(
          'The round',
          'One round from left to right: the call in the left half, the room for the answer in the right. The line is where the round is now. The same room is marked on the field, at the playhead.',
        )}
      >
        <div className="absolute inset-y-0 left-0 flex w-1/2 items-center justify-center border-r border-al-border text-[10px] text-al-dim">
          <span className={phase === 'call' ? 'text-al-text' : ''}>Call</span>
        </div>
        <div className="absolute inset-y-0 right-0 flex w-1/2 items-center justify-center text-[10px] text-al-dim">
          <span className={phase === 'answer' ? 'text-al-text' : ''}>You</span>
        </div>
        <Round view={view} on={on} />
      </div>
      <p
        className="flex h-5 shrink-0 items-center gap-1.5 border-t border-al-border px-1.5 text-[10px] text-al-muted"
        data-testid="answer-calls"
        {...infoProps(
          'What it calls with',
          from === 'stroke'
            ? 'The call is the start of the selected stroke\'s sound, played once, a little under its own level.'
            : 'The call is made from the chord that sounds now in the piece\'s key, on the instrument under the keys.',
        )}
      >
        <span className="shrink-0 text-al-dim">Calls</span>
        <span className="min-w-0 truncate">{calls}</span>
      </p>
      <RecordNote note={note} testId="answer-note" closes="Shuts this note and shows the controls it stands over again. The next press on Answer or Keep tries again." onDismiss={onNoteDismiss} />
    </>
  )
}
