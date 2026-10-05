import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { MAKE_KINDS, type Make, type MakeKind } from './use-make'

/** What the row of each list makes, for the info view. */
const KIND_INFO: Record<MakeKind, string> = {
  sample:
    'Makes a new sound to paint with from a few words: the agent builds it from the app’s instruments and effects. It is kept here, under Samples, Made, and becomes the brush.',
  instrument:
    'Makes a new instrument preset from a few words: the agent picks an instrument, its settings and its effects. It is kept at the head of this list, under Made, and loads onto Keys like any other.',
  effect:
    'Makes a new chain of effects from a few words: the agent picks the effects and their settings. It is kept at the head of this list, under Made, and loads onto Keys, Strokes, Mic or Master like any other.',
}

/** What the field suggests writing, by kind: short enough to read in a narrow pane. */
const PLACEHOLDERS: Record<MakeKind, string> = {
  sample: 'Rain on a tin roof, far off',
  instrument: 'Warm tape piano in a hall',
  effect: 'Dark echo falling into fog',
}

/** Where a made thing is kept, as the line under the field says it. */
const KEPT: Record<MakeKind, string> = {
  sample: 'It is the brush now.',
  instrument: 'It is under Presets, Made.',
  effect: 'It is under Chains, Made.',
}

/**
 * Make, one row at the head of a list of the browser: say in a few words
 * what the new sound, preset or chain should be, and the agent makes it and
 * keeps it in that list, under Made. A list makes what it lists, so the row
 * has nothing to choose: its label says what it makes. A line under it says
 * how far the agent is, what was made, or why nothing was. Where the agent
 * cannot be asked the row is one dim line that says what is missing.
 */
export default function MakeRow({ make }: { make: Make }) {
  const { kind, phase, unavailable } = make
  const making = phase.state === 'making'
  const held = unavailable !== null || make.agentBusy
  const { label, noun } = MAKE_KINDS.find((entry) => entry.id === kind)!
  const line =
    unavailable !== null
      ? null
      : make.agentBusy
        ? 'The agent is at work on something else. Make is free once it is done.'
        : phase.state === 'making'
          ? make.step
          : phase.state === 'made'
            ? `Made “${phase.thing.name}”. ${KEPT[phase.thing.kind]}`
            : phase.state === 'failed'
              ? phase.text
              : null
  return (
    <div
      className="shrink-0 border-b border-al-border"
      data-testid="make"
      data-kind={kind}
      data-state={unavailable !== null ? 'unavailable' : phase.state}
      title={unavailable ?? undefined}
      {...infoProps(label, unavailable !== null ? `Held: ${unavailable} ${KIND_INFO[kind]}` : KIND_INFO[kind])}
    >
      <form
        className="al-bar flex h-5 items-stretch text-[10px]"
        onSubmit={(event) => {
          event.preventDefault()
          make.start()
        }}
      >
        <label
          htmlFor={`make-words-${kind}`}
          className={`flex shrink-0 items-center border-r border-al-border px-1.5 ${unavailable !== null ? 'text-al-dim' : 'text-al-muted'}`}
          data-testid="make-label"
        >
          {label}
        </label>
        <input
          id={`make-words-${kind}`}
          type="text"
          value={make.words}
          onChange={(event) => make.setWords(event.target.value)}
          disabled={unavailable !== null || making}
          maxLength={400}
          placeholder={make.unavailableShort ?? PLACEHOLDERS[kind]}
          aria-label={`What the ${noun} should be`}
          className="al-field min-w-0 flex-1"
          data-testid="make-words"
          {...infoProps(
            'In words',
            unavailable !== null
              ? `Held: ${unavailable}`
              : making
                ? 'Held while the agent is making what was asked for. Stop, beside it, halts the agent.'
                : infoText(
                    `Say in a few words what the ${noun} should be: how it sounds, what it is for. The agent picks the devices and settings, measures the result since it cannot hear, and keeps it under Made.`,
                    keysLine('Enter'),
                  ),
          )}
        />
        {making ? (
          <button
            type="button"
            onClick={make.stop}
            className="al-cell w-10 border-l border-r-0"
            data-testid="make-stop"
            {...infoProps(
              'Stop',
              'Stops the agent where it is. What it has kept so far stays under Made; the agent pane has every step it took.',
            )}
          >
            Stop
          </button>
        ) : (
          // Where the agent cannot be asked there is nothing to press: the field says what is missing.
          unavailable === null && (
            <button
              type="submit"
              disabled={held || !make.words.trim()}
              className={`al-cell w-10 border-l border-r-0 ${!held && make.words.trim() ? 'al-cell--on' : ''}`}
              data-testid="make-start"
              {...infoProps(
                'Make',
                make.agentBusy
                  ? 'Held while the agent is at work on something else. It is free once that is done or stopped.'
                  : !make.words.trim()
                    ? `Waits for words: say what the ${noun} should be in the field beside it.`
                    : `Hands your words to the agent, which makes the ${noun} and keeps it under Made. Each thing it does is a step in the agent pane.`,
              )}
            >
              Make
            </button>
          )
        )}
      </form>
      {line && (
        <p
          className={`border-t border-al-line px-1.5 py-0.5 text-[10px] leading-4 ${
            phase.state === 'failed' && !make.agentBusy
              ? 'text-al-danger'
              : phase.state === 'made' && !make.agentBusy
                ? 'text-al-text'
                : 'text-al-muted'
          }`}
          // The line of an agent busy elsewhere is no failure, whatever the last Make came to.
          role={phase.state === 'failed' && !make.agentBusy ? 'alert' : 'status'}
          data-testid="make-line"
          {...infoProps(
            make.agentBusy ? 'Agent at work' : making ? 'Making' : phase.state === 'made' ? 'Made' : 'Not made',
            make.agentBusy
              ? 'The agent takes one request at a time. The agent pane shows what it is working on, and Stop there halts it.'
              : making
                ? 'How far the agent is with what you asked for: thinking, or the step it is on. The agent pane lists every step.'
                : phase.state === 'made'
                  ? 'What the agent made for your words, and where it is kept. The agent pane has its answer and every step it took.'
                  : 'Why nothing was made: what went wrong, or what the agent said instead. Your words are still in the field to try again.',
          )}
        >
          {line}
        </p>
      )}
    </div>
  )
}
