import { useEffect, useRef } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Choice, MainAction, Row, Says, Tick, Well } from '@/kit'

import { ANSWER_BEATS, type AnswerBeats } from '@/audio/answer'
import RecordNote from './record-mode-note'
import { KeepAction, WAY_ICONS, type WayState } from './record-way'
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
  return <div ref={lineRef} className="absolute inset-y-0 w-px bg-al-accent" style={{ display: 'none' }} data-testid="answer-line" />
}

/** What Answer is doing now: at the head of its controls, and on its row in the list. */
export function answerState(answer: AnswerTools): WayState {
  const { on, phase, round, beats } = answer
  const lengthSec = answerLengthSec(beats)
  return {
    text: !on ? 'Off' : phase === 'answer' ? `Round ${round} · your turn` : `Round ${round} · the call`,
    lit: on,
    title: 'Answer, now',
    info: !on
      ? 'Off: nothing calls.'
      : phase === 'answer'
        ? `Round ${round}: the call is over and ${secondsWords(lengthSec)} are left empty. Play now.`
        : `Round ${round}: the call sounds, ${secondsWords(lengthSec)} long. The answer comes after it.`,
    testId: 'answer-status',
  }
}

/**
 * Answer the piece, in the Record panel: what it does in a sentence, the
 * switch that starts the calling with Keep beside it, where the call comes
 * from, how long it is and whether the answer leads as three rows, and
 * under them the round as it runs.
 */
export default function AnswerBody({ enabled, answer }: { enabled: boolean; answer: AnswerTools }) {
  const { on, phase, from, beats, lead, note, keeping, keyName, chordName, strokeName, view, onChange, onFromChange, onBeatsChange, onLeadChange, onKeep, onNoteDismiss } = answer
  const calls =
    from === 'stroke'
      ? strokeName
        ? `The start of ${strokeName}`
        : 'No stroke selected'
      : chordName
        ? `${chordName}, in ${keyName}`
        : `In ${keyName}`

  return (
    <div className="al-way">
      <Says>A short call sounds, then the same length is left empty for your answer on the keys or the live input. Round after round.</Says>
      <div className="al-way__acts">
        <MainAction
          icon={on ? WAY_ICONS.stop : WAY_ICONS.start}
          tone={on ? 'line' : 'fill'}
          aria-pressed={on}
          disabled={!enabled}
          title="Answer: a short call sounds, then as long again is left for your answer"
          onClick={() => onChange(!on)}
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
          {on ? 'Stop' : 'Start calling'}
        </MainAction>
        <KeepAction
          keeping={keeping}
          more="the answers"
          disabled={!enabled || keeping}
          title="Keep what you played in answer as takes with their strokes"
          onClick={onKeep}
          data-testid="answer-keep"
          {...infoProps(
            'Keep the answers',
            infoText(
              'Lays what was played in answer on the field: takes of the keys and of the live input, with their strokes where they were played. The call is not in them. One undo step.',
              'While the timeline runs, only what lies where an answer had the floor is kept; standing still, all that was played. Answer is switched off first.',
            ),
          )}
        />
      </div>
      <div className="al-way__rows">
        <Row name="Call" hint={from === 'stroke' ? (strokeName ? `The start of ${strokeName}` : 'Select a stroke on the field') : 'From the chord that sounds now'}>
          <Choice
            label="Where the call comes from"
            value={from}
            onChange={onFromChange}
            options={[
              {
                value: 'key',
                label: 'The key',
                props: {
                  title: 'Call from the key and the chord that sounds',
                  'data-testid': 'answer-from-key',
                  ...infoProps(
                    'Call from the key',
                    infoText(
                      'The call is made by rule from the piece\'s key and the chord that sounds now: the notes of that chord, walked in one of six shapes, another each round. With no chord playing it is the key\'s own chord.',
                      'It is played on a second copy of the instrument under the keys, so it sounds like the keys and is not kept with them.',
                    ),
                  ),
                },
              },
              {
                value: 'stroke',
                label: 'A stroke',
                props: {
                  title: 'Call with the start of the selected stroke',
                  'data-testid': 'answer-from-stroke',
                  ...infoProps(
                    'Call from a stroke',
                    infoText(
                      'The call is lifted from the selected stroke: its sound from where the stroke begins in it, for the length of the call or of the stroke, whichever is shorter.',
                      strokeName ? `Now that is ${strokeName}.` : 'No stroke is selected: select one on the field.',
                    ),
                  ),
                },
              },
            ]}
          />
        </Row>
        <Row name="Length" hint="Call and answer, each">
          <Choice
            label="How long the call is"
            value={beats}
            onChange={onBeatsChange}
            options={ANSWER_BEATS.map((one) => ({
              value: one,
              label: secondsShort(answerLengthSec(one)),
              props: {
                title: `The call is ${secondsWords(answerLengthSec(one))} long, and so is the room for the answer`,
                'data-testid': `answer-beats-${one}`,
                ...infoProps(
                  `${secondsShort(answerLengthSec(one))} call`,
                  infoText(
                    `The call is ${secondsWords(answerLengthSec(one))} long (${one} beats at the piece's tempo), and the same length is left for the answer.`,
                    'A change is heard from the next round.',
                  ),
                ),
              },
            }))}
          />
        </Row>
        <Row name="Lead" hint={lead ? 'What you answer is the next call' : 'Every call is made afresh'}>
          <Tick
            on={lead}
            onChange={onLeadChange}
            title="The answer you play becomes the next call"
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
            My answer leads
          </Tick>
        </Row>
      </div>
      <Well
        className="al-way__well"
        data-testid="answer-display"
        data-phase={phase ?? undefined}
        {...infoProps(
          'The round',
          'One round from left to right: the call in the left half, the room for the answer in the right. The line is where the round is now. The same room is marked on the field, at the playhead.',
        )}
      >
        <div className="al-way__half" data-now={phase === 'call' ? '' : undefined}>
          <span className="al-way__half-name">The call</span>
          <span className="al-way__half-says">{on ? (phase === 'call' ? 'Listen: it sounds now.' : 'It comes again after your turn.') : 'A call sounds here first.'}</span>
        </div>
        <div className="al-way__half" data-now={phase === 'answer' ? '' : undefined}>
          <span className="al-way__half-name">Your answer</span>
          <span className="al-way__half-says">{on ? (phase === 'answer' ? 'Play now. It is caught as you go.' : 'Your turn comes after the call.') : 'Then this much is yours to play in.'}</span>
        </div>
        <Round view={view} on={on} />
      </Well>
      <p
        className="al-way__foot"
        data-testid="answer-calls"
        {...infoProps(
          'What it calls with',
          from === 'stroke'
            ? 'The call is the start of the selected stroke\'s sound, played once, a little under its own level.'
            : 'The call is made from the chord that sounds now in the piece\'s key, on the instrument under the keys.',
        )}
      >
        <span className="al-way__foot-name">Calls</span>
        <span className="min-w-0 truncate">{calls}</span>
      </p>
      <RecordNote note={note} testId="answer-note" closes="Shuts this note and shows the controls it stands over again. The next press on Answer or Keep tries again." onDismiss={onNoteDismiss} />
    </div>
  )
}
