import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import type { FindAskLine } from './use-find-ask'

interface AgentLineProps {
  line: FindAskLine
  onStop: () => void
  onUndo: () => void
  onDismiss: () => void
  /** Shows the agent pane, where the whole exchange is. */
  onOpenAgent: () => void
  /** Whether the agent pane shows: the line says so in what a press on it does. */
  agentOpen: boolean
  className?: string
}

const SAYS: Record<FindAskLine['state'], string> = {
  working:
    'The agent is at work on the words Find handed it, and this is the step it is on. What it changes shows in the piece as it goes.',
  done: 'What the agent did with the words Find handed it. The piece has changed, and Undo beside this takes it back.',
  said: 'What the agent answered to the words Find handed it. It changed nothing.',
  failed: 'Why the agent did not get through what Find handed it.',
  stopped: 'The agent was stopped before it was through with what Find handed it.',
  undone: 'What the agent did with the words Find handed it has been taken back. Redo brings it again.',
}

/** Done, with nothing of it in the piece's history (the scale lock, a made sound): the line has no Undo to point at. */
const DONE_NO_UNDO =
  'What the agent did with the words Find handed it. None of it is a step in the piece’s history, so there is no Undo beside this.'

/**
 * What the agent is doing with the words Find handed it, where the status
 * bar has its hint (among the top bar's notes where there is no status bar):
 * the step it is on, with Stop, then what came of it, with Undo for what it
 * changed. The agent pane is not opened for any of this; a press on the line
 * opens it.
 */
export default function AgentLine({ line, onStop, onUndo, onDismiss, onOpenAgent, agentOpen, className = '' }: AgentLineProps) {
  const working = line.state === 'working'
  // The info view has room for a few lines: long words are cut there, and whole in the pane.
  const words = line.words.length > 60 ? `${line.words.slice(0, 59)}…` : line.words
  const asked = `You asked: “${words}”.`
  const press = agentOpen ? 'The agent pane has every step.' : 'A press opens the agent pane, which has every step.'
  const says = line.state === 'done' && line.undo === null ? DONE_NO_UNDO : SAYS[line.state]
  return (
    <div
      className={`al-agent-line ${className}`}
      role="status"
      aria-live="polite"
      data-testid="agent-line"
      data-state={line.state}
    >
      <button
        type="button"
        onClick={onOpenAgent}
        title={`${line.text}\nYou asked: “${line.words}”.`}
        className="al-cell al-agent-line__say"
        data-testid="agent-line-text"
        {...infoProps('Agent', infoText(says, asked, press))}
      >
        <span aria-hidden="true" className="al-agent-line__dot" />
        <span className="al-agent-line__who">Agent</span>
        <span className="al-agent-line__text">{line.text}</span>
      </button>
      {working ? (
        <button
          type="button"
          onClick={onStop}
          className="al-cell al-agent-line__press"
          data-testid="agent-line-stop"
          {...infoProps(
            'Stop',
            'Stops the agent where it is. What it has changed by then stays, and Undo takes it back as any other change.',
          )}
        >
          Stop
        </button>
      ) : (
        <>
          {line.undo !== null && (
            <button
              type="button"
              onClick={onUndo}
              className="al-cell al-agent-line__press"
              data-testid="agent-line-undo"
              {...infoProps(
                'Undo what the agent did',
                `Takes back what the agent changed for this, in one press: ${line.undo} ${line.undo === 1 ? 'change' : 'changes'} as the history stands. The history is one line, so anything changed after it goes too. Redo brings it back.`,
              )}
            >
              Undo
            </button>
          )}
          <button
            type="button"
            onClick={onDismiss}
            aria-label="Let the agent’s line go"
            className="al-cell al-agent-line__close"
            data-testid="agent-line-dismiss"
            {...infoProps(
              'Let it go',
              'Puts this line away. It also goes by itself when you next change the piece. What the agent did stays.',
            )}
          >
            <svg viewBox="0 0 10 10" width="10" height="10" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinecap="round">
              <path d="M2 2L8 8M8 2L2 8" />
            </svg>
          </button>
        </>
      )}
    </div>
  )
}
