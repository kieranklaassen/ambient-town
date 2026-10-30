import type { PointerEvent as ReactPointerEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { describeStart, type PieceStart } from '@/audio/piece-start'

import { keyLine } from './info-keys'

interface StartNoteProps {
  /** What the piece started on; null for a plain start. */
  start: PieceStart | null
  /**
   * The buttons take presses. With a brush in hand the field is for painting,
   * so the line stays to be read and nothing on it comes between the pointer
   * and the stroke.
   */
  pressable: boolean
  onAnother: () => void
  onPlain: () => void
}

/** What an empty piece started on, and what the buttons beside it would do. */
export function startInfo(start: PieceStart | null): { title: string; text: string } {
  return {
    title: 'This start',
    text: start
      ? `This piece started in ${describeStart(start)}, with the Master's EQ and compressor on. A new piece starts somewhere else every time. All of it is the piece's own: change it at Key, Seed and the Master's chain, where the reverb is.`
      : 'This piece is on a plain start: the plate reverb first on the Master, as it always was, and only the limiter after it.',
  }
}

/**
 * The line on an empty field that says where this piece starts: its key, the
 * space it sits in and its seed, with a press to draw another start and one
 * to go back to a plain one. It goes with the first stroke, as the line above
 * it does.
 *
 * On a field too narrow for one row (a phone, a wide browser pane) the
 * buttons go under the sentence, and a sentence still too long breaks: it is
 * never wider than the field, and the buttons are never off it. Each part has
 * its own border and overlaps its neighbour's by a pixel, so that the lines
 * between them are single in one row and in two.
 */
export function StartNote({ start, pressable, onAnother, onPlain }: StartNoteProps) {
  // The field under it would move the playhead: the press is the button's.
  const hold = (event: ReactPointerEvent<HTMLElement>) => event.stopPropagation()
  const entry = startInfo(start)
  return (
    <span
      className={`al-start flex max-w-full flex-wrap items-stretch justify-center pt-px pl-px ${pressable ? 'pointer-events-auto' : ''}`}
      role="group"
      aria-label="This start"
      data-testid="start-note"
      data-space={start?.space ?? 'plain'}
    >
      <span
        className="al-start__line -mt-px -ml-px flex min-h-5 min-w-0 items-center border border-al-border bg-al-sunken px-2 text-center leading-[18px]"
        data-testid="start-line"
        {...infoProps(entry.title, entry.text)}
      >
        {start ? `Starts in ${describeStart(start)}` : 'A plain start'}
      </span>
      {pressable && (
        // Taller under a finger, as the cells of the phone's top row are.
        <span className="al-start__press -mt-px -ml-px flex min-h-5 border border-al-border bg-al-sunken pointer-coarse:min-h-[30px]">
          <button
            type="button"
            className={`al-cell px-2 ${start ? '' : 'border-r-0'}`}
            onPointerDown={hold}
            onClick={(event) => {
              event.stopPropagation()
              onAnother()
            }}
            data-testid="start-another"
            {...infoProps(
              'Another start',
              infoText(
                'Draws another start for this piece: another reverb, from a small one to a large one, another key and another seed. The Master keeps its EQ and compressor on.',
                `Undo brings the last one back. ${keyLine('history.undo')}`,
              ),
            )}
          >
            {start ? 'Another' : 'Draw a start'}
          </button>
          {start && (
            <button
              type="button"
              className="al-cell border-r-0 px-2"
              onPointerDown={hold}
              onClick={(event) => {
                event.stopPropagation()
                onPlain()
              }}
              data-testid="start-plain"
              {...infoProps(
                'Plain start',
                infoText(
                  'Puts the piece back on a plain start: the plate reverb as it always was, and the EQ and compressor on the Master switched off. The key and the seed stay.',
                  `Undo brings this start back. ${keyLine('history.undo')}`,
                ),
              )}
            >
              Plain
            </button>
          )}
        </span>
      )}
    </span>
  )
}
