import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { MAKE_KINDS, type Make, type MakeKind } from './use-make'

/** What each kind is, for its cell in the info view. */
const KIND_INFO: Record<MakeKind, string> = {
  sample:
    'A sound to paint with, made from the app’s instruments and effects to fit your words. It is kept under Samples, Made, and becomes the brush.',
  instrument:
    'An instrument preset: an instrument with its settings and its effects, to play from the keys. It is kept under Presets, Made, and loads onto Keys like any other.',
  effect:
    'An effect preset: a chain of effects with their settings, to load onto Keys, Strokes, Mic or Master. It is kept under Chains, Made.',
}

/** What the field suggests writing, by kind: short enough to read in a narrow pane. */
const PLACEHOLDERS: Record<MakeKind, string> = {
  sample: 'Rain on a tin roof, far off',
  instrument: 'A warm tape piano in a hall',
  effect: 'A dark echo falling into fog',
}

/** Where a made thing is kept, as the line under the field says it. */
const KEPT: Record<MakeKind, string> = {
  sample: 'It is the brush now.',
  instrument: 'It is under Presets, Made.',
  effect: 'It is under Chains, Made.',
}

/**
 * Make, at the head of the browser's made things: pick a sample, an
 * instrument or an effect, say what it should be in a few words, and the
 * agent makes it. The line under the field says how far it is, what was
 * made, or why nothing was.
 */
export default function MakeRow({ make }: { make: Make }) {
  const { kind, phase, unavailable } = make
  const making = phase.state === 'making'
  const held = unavailable !== null || make.agentBusy
  const noun = MAKE_KINDS.find((entry) => entry.id === kind)!.noun
  const line =
    unavailable ??
    (make.agentBusy
      ? 'The agent is at work on something else. Make is free once it is done.'
      : phase.state === 'making'
        ? make.step
        : phase.state === 'made'
          ? `Made “${phase.thing.name}”. ${KEPT[phase.thing.kind]}`
          : phase.state === 'failed'
            ? phase.text
            : null)
  return (
    <div
      className="shrink-0 border-b border-al-border"
      data-testid="make"
      data-kind={kind}
      data-state={unavailable !== null ? 'unavailable' : phase.state}
      {...infoProps(
        'Make',
        'Makes something new from a few words: a sample to paint with, an instrument preset or an effect preset. The agent builds it from the app’s own instruments and effects and keeps it under Made.',
      )}
    >
      <div
        className="al-bar flex h-5 items-stretch text-[10px]"
        role="radiogroup"
        aria-label="What to make"
      >
        <span className="flex w-10 shrink-0 items-center border-r border-al-border px-1.5 text-al-muted">
          Make
        </span>
        {MAKE_KINDS.map(({ id, label }, index) => (
          <button
            key={id}
            type="button"
            role="radio"
            aria-checked={kind === id}
            disabled={making}
            onClick={() => make.setKind(id)}
            className={`al-cell min-w-0 flex-1 text-[10px] ${kind === id ? 'al-cell--on' : ''} ${
              index === MAKE_KINDS.length - 1 ? 'border-r-0' : ''
            }`}
            data-testid={`make-kind-${id}`}
            {...infoProps(
              label,
              making ? `Held while the agent is making. ${KIND_INFO[id]}` : KIND_INFO[id],
            )}
          >
            <span className="truncate">{label}</span>
          </button>
        ))}
      </div>
      <form
        className="al-bar flex h-5 items-stretch border-t border-al-line"
        onSubmit={(event) => {
          event.preventDefault()
          make.start()
        }}
      >
        <input
          type="text"
          value={make.words}
          onChange={(event) => make.setWords(event.target.value)}
          disabled={unavailable !== null || making}
          maxLength={400}
          placeholder={unavailable !== null ? 'Needs the agent' : PLACEHOLDERS[kind]}
          aria-label={`What the ${noun} should be`}
          className="al-field min-w-0 flex-1"
          data-testid="make-words"
          {...infoProps(
            'What to make',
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
          <button
            type="submit"
            disabled={held || !make.words.trim()}
            className={`al-cell w-10 border-l border-r-0 ${!held && make.words.trim() ? 'al-cell--on' : ''}`}
            data-testid="make-start"
            {...infoProps(
              'Make',
              unavailable !== null
                ? `Held: ${unavailable}`
                : make.agentBusy
                  ? 'Held while the agent is at work on something else. It is free once that is done or stopped.'
                  : !make.words.trim()
                    ? `Waits for words: say what the ${noun} should be in the field beside it.`
                    : `Hands your words to the agent, which makes the ${noun} and keeps it under Made. Each thing it does is a step in the agent pane.`,
            )}
          >
            Make
          </button>
        )}
      </form>
      {line && (
        <p
          className={`border-t border-al-line px-1.5 py-0.5 text-[10px] leading-4 ${
            phase.state === 'failed' && unavailable === null && !make.agentBusy
              ? 'text-al-danger'
              : phase.state === 'made' && unavailable === null && !make.agentBusy
                ? 'text-al-text'
                : 'text-al-muted'
          }`}
          role={phase.state === 'failed' ? 'alert' : 'status'}
          data-testid="make-line"
          {...infoProps(
            unavailable !== null
              ? 'Not available'
              : make.agentBusy
                ? 'Agent at work'
                : making
                  ? 'Making'
                  : phase.state === 'made'
                    ? 'Made'
                    : 'Not made',
            unavailable !== null
              ? 'Why nothing can be made in words here. The rest of the browser works as it does without the agent.'
              : make.agentBusy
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
