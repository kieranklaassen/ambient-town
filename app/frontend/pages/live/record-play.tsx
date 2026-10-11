import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Choice, MainAction, Row, Says, Well } from '@/kit'

import { PROMPT_KINDS, PROMPT_KIND_LABELS, PROMPT_SHAPES, staveNote, type Prompt, type PromptKind } from '@/audio/prompts'
import { BEAT_SEC } from '@/audio/tempo'
import { keyboardNoteLabel } from './keymap'
import { KeepAction, type WayState } from './record-way'
import { secondsShort, secondsWords } from './time-text'

/** Play this, as the page holds it and the panel shows it. */
export interface PlayThisTools {
  prompt: Prompt
  /** The key of the piece by name, "D minor". */
  keyName: string
  /** The chord the prompt was made on, by name; null when it is the key's own with no chord playing. */
  chordName: string | null
  /** A Keep is landing. */
  keeping: boolean
  onKindChange: (kind: PromptKind) => void
  onAnother: () => void
  onKeep: () => void
}

/** What each kind asks for, in a few words: the hint beside the kinds. */
const KIND_HINT: Record<PromptKind, string> = {
  chord: 'A few notes to hold',
  pattern: 'Notes to repeat, one by one',
  phrase: 'A short line through the key',
}

const KIND_INFO: Record<PromptKind, string> = {
  chord: 'A chord to hold: a few notes of the chord that sounds, in one of twelve voicings.',
  pattern: 'A pattern to repeat: the notes of the chord that sounds, one after another, in one of twelve figures.',
  phrase: 'A phrase to play: a short line through the notes of the key, in one of twelve contours.',
}

// The stave is drawn on a field 300 wide and 40 high; a step (a line to the
// space over it) is `STEP` high, and the bottom line of the bass stave is at `BOTTOM`.
const WIDTH = 300
const HEIGHT = 40
const STEP = 2.4
const BOTTOM = 34
const FIRST_X = 34
const LAST_X = WIDTH - 12
const lineY = (step: number) => BOTTOM - step * STEP

/**
 * The prompt on a bass stave: its five lines, the F clef, and each note where
 * it stands, with a line after it as long as it lasts. Middle C and the
 * notes over it have short lines of their own.
 */
export function Stave({ prompt }: { prompt: Prompt }) {
  const span = LAST_X - FIRST_X
  return (
    <svg viewBox={`0 0 ${WIDTH} ${HEIGHT}`} preserveAspectRatio="xMinYMid meet" className="absolute inset-0 size-full" aria-hidden="true" data-testid="play-stave">
      {[0, 2, 4, 6, 8].map((step) => (
        <path key={step} d={`M2 ${lineY(step)}H${WIDTH - 2}`} stroke="var(--lm-muted)" strokeWidth="0.6" />
      ))}
      {/* The F clef: its dot on the F line, its curl, and the two dots either side of that line. */}
      <circle cx="8" cy={lineY(6)} r="1.8" fill="var(--lm-text)" />
      <path d={`M8 ${lineY(6) - 1.8}C13 ${lineY(8) - 2} 20 ${lineY(6)} 9 ${lineY(0)}`} fill="none" stroke="var(--lm-text)" strokeWidth="1.2" strokeLinecap="round" />
      <circle cx="20" cy={lineY(7)} r="1" fill="var(--lm-text)" />
      <circle cx="20" cy={lineY(5)} r="1" fill="var(--lm-text)" />
      {prompt.notes.map((one, index) => {
        const { step, sign } = staveNote(one.note)
        const x = FIRST_X + (one.atBeat / prompt.beats) * span
        const y = lineY(step)
        const long = Math.max(0, (one.beats / prompt.beats) * span - 8)
        // The short lines of a note off the stave: middle C (10) and E over it (12), F under it (-2).
        const ledgers = [10, 12].filter((line) => step >= line).concat([-2].filter((line) => step <= line))
        return (
          <g key={index} data-testid="play-stave-note" data-note={one.note} data-step={step}>
            {ledgers.map((line) => (
              <path key={line} d={`M${x - 5} ${lineY(line)}h10`} stroke="var(--lm-muted)" strokeWidth="0.6" />
            ))}
            <path d={`M${x + 3} ${y}h${long}`} stroke="var(--lm-accent)" strokeOpacity="0.5" strokeWidth="1.6" strokeLinecap="round" />
            <ellipse cx={x} cy={y} rx="3.2" ry="2.2" fill="var(--lm-accent)" />
            {sign && (
              <text x={x - 9} y={y + 2.4} fontSize="7" fill="var(--lm-text)">
                {sign}
              </text>
            )}
          </g>
        )
      })}
    </svg>
  )
}

/** What Play this is doing now: at the head of its controls, and on its row in the list. */
export function playState(shown: boolean): WayState {
  return {
    text: shown ? 'On the field' : 'Not shown',
    lit: shown,
    title: 'Play this, now',
    info: shown
      ? 'Its notes are drawn on the field at the playhead as ghost notes, and their keys are marked on the keyboard, for as long as Play this is open.'
      : 'Nothing is shown: its notes are on the field and on the keys only while Play this is open.',
  }
}

/**
 * Play this, in the Record panel: what it does in a sentence, Another with
 * the prompt's name and Keep beside it, the three kinds as a row, the prompt
 * on a stave, and its line of words.
 */
export default function PlayThisBody({ enabled, play }: { enabled: boolean; play: PlayThisTools }) {
  const { prompt, keyName, chordName, keeping, onKindChange, onAnother, onKeep } = play
  const lengthSec = prompt.beats * BEAT_SEC
  const notes = [...new Set(prompt.notes.map((one) => one.note))].sort((a, b) => a - b).map(keyboardNoteLabel).join(', ')
  const on = chordName ? `${chordName}, in ${keyName}` : keyName

  return (
    <div className="al-way">
      <Says>Shows something small to play, made from the key and the chord that sounds. It is a suggestion: nothing is scored.</Says>
      <div className="al-way__acts">
        <MainAction
          title="Another: a different one of this kind"
          onClick={onAnother}
          data-testid="play-another"
          {...infoProps(
            'Another',
            `Shows a different ${PROMPT_KIND_LABELS[prompt.kind].toLowerCase()}, drawn by lot from the ${PROMPT_SHAPES[prompt.kind].length} there are, on the chord that sounds now. Never the one that is shown.`,
          )}
        >
          Show another
        </MainAction>
        <span
          className="al-way__now"
          data-testid="play-name"
          {...infoProps(
            prompt.name,
            infoText(
              `${prompt.words} Its notes: ${notes}. It is ${secondsWords(lengthSec)} long as it is drawn; play it as slowly or as often as you like.`,
              `It was made on ${on}. Nothing checks what you play: it is a suggestion.`,
            ),
          )}
        >
          <span className="min-w-0 truncate text-al-text">{prompt.name}</span>
          <span className="shrink-0 text-al-dim">{secondsShort(lengthSec)}</span>
        </span>
        <KeepAction
          keeping={keeping}
          disabled={!enabled || keeping}
          title="Keep what you played"
          onClick={onKeep}
          data-testid="play-keep"
          {...infoProps(
            'Keep what you played',
            'Keep, as in the top bar: what was just played on the keys or into the live input lands on the field as takes with their strokes. The prompt is not in it, and nothing says whether you played it. One undo step.',
          )}
        />
      </div>
      <div className="al-way__rows">
        <Row name="Kind" hint={KIND_HINT[prompt.kind]}>
          <Choice
            label="What kind of thing to play"
            value={prompt.kind}
            onChange={onKindChange}
            options={PROMPT_KINDS.map((kind) => ({
              value: kind,
              label: PROMPT_KIND_LABELS[kind],
              props: {
                title: `${PROMPT_KIND_LABELS[kind]}: ${KIND_INFO[kind]}`,
                'data-testid': `play-kind-${kind}`,
                ...infoProps(
                  PROMPT_KIND_LABELS[kind],
                  infoText(
                    KIND_INFO[kind],
                    kind === prompt.kind ? 'A press makes it afresh on the chord that sounds now.' : 'A press shows the one of this kind that was last shown, made on the chord that sounds now.',
                  ),
                ),
              },
            }))}
          />
        </Row>
      </div>
      <Well
        className="al-way__well al-way__stave"
        role="img"
        aria-label={`${prompt.name}: ${notes}`}
        data-testid="play-display"
        {...infoProps(
          'The prompt on a stave',
          infoText(
            `${prompt.name} on a bass stave, left to right over ${secondsWords(lengthSec)}: ${notes}. The line after each note is how long it lasts. Middle C sits on a short line of its own over the stave.`,
            'The same notes are drawn on the field at the playhead, and their keys are marked on the keyboard in the chain of the Keys.',
          ),
        )}
      >
        <Stave prompt={prompt} />
      </Well>
      <p
        className="al-way__words"
        data-testid="play-words"
        {...infoProps('What to play', `${prompt.words} The line belongs to ${prompt.name}; Another brings a new one.`)}
      >
        {prompt.words}
      </p>
    </div>
  )
}
