// The first block of a painted sound's chain in the bottom bar, left of its
// effects: what is left to chance about its strokes (`randomize.tsx`). A
// double-click on a stroke or on a sample in the list opens the chain, so it
// is where a stroke's settings are looked for. It is
// set now and then and stands in front of effects that are worked all the
// time, so it takes the least room it can: where the bar is high enough its
// knobs stand two by two, and its head folds it to a spine. With a stroke
// selected it has the way the stroke is played beside them (`randomize-way.tsx`),
// and is as much wider.

import { useEffect, useRef } from 'react'

import { Chevron, DeviceFrame, Dropdown, Group, Hint, infoProps, infoText, Knob, PlainAction } from '@kieranklaassen/live-mix/react'

import { VARY_KINDS, VARY_STEP, clampVaryAmount } from '@/audio/factory-sounds'
import { CHANCE_CHOICES, chanceChoice } from '@/audio/passes'

import { keyLine } from './info-keys'
import { STRIP_KNOB_SIZE } from './instrument-rack'
import { shortcutLabel } from './keymap'
import { PLAYS_AS_IT_IS, VARY_FIELDS, VARY_FOR_ALL, VARY_KEEPS, chanceInfo, type RandomizeTools } from './randomize'
import WayPart from './randomize-way'
import { DEFAULT_VARY } from './stroke-variants'
import { useSwitchedOff } from './use-station-notes'

interface RandomizeBlockProps extends RandomizeTools {
  /**
   * The bar has the height for the knobs two by two, with Again and Sounds each on a line under them: the block
   * is about half as wide. Left out, the four stand across it, as they do where the bar lies flat.
   */
  square?: boolean
  className?: string
}

/** What the fold cell and the spine say of where the settings are while the block is folded. */
const FOLD_KEEPS = 'Its settings stay as they are, and the right-click menu of a stroke and of a sample in the list has them too.'

/**
 * The first block of a painted sound's chain, left of its effects: what is
 * left to chance about its strokes. Four knobs for Vary, then Again and how
 * often the selected stroke sounds.
 */
export default function RandomizeBlock({
  amounts,
  onChange,
  onAgain,
  stroke,
  onChance,
  sound,
  way = null,
  open = true,
  onOpenChange,
  square = false,
  className = '',
}: RandomizeBlockProps) {
  // On a remote Vary is switched off: a stroke laid there takes the plain sound.
  const off = useSwitchedOff('vary')
  const held = off ? off.info : !sound || sound.varies ? null : `${sound.name} plays as it is: ${PLAYS_AS_IT_IS}`
  // Again is about the selected stroke where there is one, whatever sound the chain is of. A remote has it too: the main station answers.
  const againHeld = stroke && !stroke.varies ? `This stroke plays as it is: ${PLAYS_AS_IT_IS}` : null
  const choice = stroke ? chanceChoice(stroke.chance) : null
  // The fold cell and the spine stand in for each other: the one that was pressed is gone, and the focus goes to the other.
  const foldCell = useRef<HTMLButtonElement>(null)
  const spine = useRef<HTMLButtonElement>(null)
  const pressed = useRef(false)
  useEffect(() => {
    if (!pressed.current) return
    pressed.current = false
    ;(open ? foldCell : spine).current?.focus()
  }, [open])
  const fold = (next: boolean) => {
    pressed.current = true
    onOpenChange?.(next)
  }
  if (!open && onOpenChange) {
    return (
      <section className={`lm-device al-randomize-spine ${className}`} aria-label="Randomize" data-testid="device-randomize" data-folded="">
        <button
          ref={spine}
          type="button"
          onClick={() => fold(true)}
          aria-expanded={false}
          aria-label="Open Randomize"
          title="Open Randomize"
          className="al-randomize-spine__open"
          data-testid="randomize-spine"
          {...infoProps(
            'Randomize',
            infoText(
              'Randomize, folded to this spine to leave the effects the room. A press opens it again: how far each new stroke is from the sound as listed, Again, how often the selected stroke sounds, and the way it is played.',
              FOLD_KEEPS,
            ),
          )}
        >
          <span className="al-randomize-spine__head">
            <Chevron />
          </span>
          <span className="al-randomize-spine__name">Randomize</span>
        </button>
      </section>
    )
  }
  return (
    <DeviceFrame
      title="Randomize"
      info="What is left to chance about the strokes of this sound: how far each new stroke is from the sound as listed, Again for another variant, how often the selected stroke sounds, and the way it is played, with every way listed and drawn. The same settings are in the right-click menu of a stroke and of a sample in the list."
      className={`${way ? (square ? 'al-randomize-block al-randomize-block--square w-[358px]' : 'al-randomize-block al-randomize-block--flat w-[700px]') : `${square ? 'w-[114px]' : 'w-[212px]'} shrink-0`} ${className}`}
      data-testid="device-randomize"
      actions={
        onOpenChange && (
          <button
            ref={foldCell}
            type="button"
            onClick={() => fold(false)}
            aria-expanded
            aria-label="Fold Randomize"
            title="Fold Randomize to a spine"
            className="al-randomize__fold"
            data-testid="randomize-fold"
            {...infoProps(
              'Fold Randomize',
              infoText('Folds Randomize to a spine at the head of the chain and gives its room to the effects. A press on the spine opens it again.', FOLD_KEEPS),
            )}
          >
            <Chevron back />
          </button>
        )
      }
    >
      <div className="al-randomize-room" data-way={way ? '' : undefined}>
        <div className="al-randomize" data-off={held ? '' : undefined} data-square={square ? '' : undefined}>
          <Group
            name="New strokes vary"
            className="al-randomize__group"
            {...infoProps(
              'Vary',
              held ??
                infoText(
                  'How far each new stroke of a factory sound is from the sound as listed: its chords, its speed, its pattern and its touch, each in per cent. The stroke plays the sound once more, that much differently.',
                  VARY_KEEPS,
                  VARY_FOR_ALL,
                ),
            )}
          >
            <div className="al-randomize__knobs" data-testid="randomize-vary">
              {VARY_KINDS.map((kind) => (
                <Knob
                  key={kind}
                  label={VARY_FIELDS[kind].label}
                  value={amounts[kind]}
                  min={0}
                  max={100}
                  step={VARY_STEP}
                  // An amount is a whole step: a key with Shift moves one too, where a tenth of one would be rounded away.
                  wholeSteps
                  defaultValue={DEFAULT_VARY[kind]}
                  unit="%"
                  size={STRIP_KNOB_SIZE}
                  disabled={held !== null}
                  info={held ?? infoText(`In per cent. ${VARY_FIELDS[kind].says}`, VARY_KEEPS, VARY_FOR_ALL)}
                  onChange={(amount) => onChange({ [kind]: clampVaryAmount(amount) })}
                  data-testid={`randomize-${kind}`}
                />
              ))}
            </div>
          </Group>
          <Group name={stroke ? 'Selected stroke' : 'Strokes just laid'} className="al-randomize__group">
            <div className="al-randomize__line">
              <PlainAction
                onClick={onAgain}
                disabled={againHeld !== null}
                title={againHeld ?? `Again: another variant of its sound for ${stroke ? 'the selected stroke' : 'the strokes just laid'} (${shortcutLabel('stroke.vary')})`}
                data-testid="randomize-again"
                {...infoProps(
                  'Again',
                  againHeld ??
                    infoText(
                      stroke
                        ? 'Gives the selected stroke another variant of its sound: the sound played once more at the amounts Vary is at, with other notes where it has them. A line says what it plays now.'
                        : 'Gives the strokes just laid another variant of their sounds, at the amounts Vary is at and with other notes where a sound has them. With a stroke selected it is that one.',
                      'Each press is the next variant and one undo step, so undo goes back to the one before.',
                      keyLine('stroke.vary'),
                    ),
                )}
              >
                Again
              </PlainAction>
              {choice ? (
                <label className="al-randomize__sounds">
                  <Hint>Sounds</Hint>
                  <Dropdown
                    label="How often the selected stroke sounds"
                    value={String(choice.value)}
                    onChange={(event) => onChance(Number(event.target.value))}
                    data-testid="randomize-chance"
                    {...infoProps('Sounds', chanceInfo(stroke?.chance ?? 1, 'the selected stroke'))}
                  >
                    {CHANCE_CHOICES.map(({ value, label }) => (
                      <option key={label} value={String(value)}>
                        {label}
                      </option>
                    ))}
                  </Dropdown>
                </label>
              ) : (
                <Hint
                  data-testid="randomize-no-stroke"
                  {...infoProps(
                    'Sounds',
                    'How often a stroke sounds, on every pass of the loop or on a share of them, is set for the stroke that is selected. Select one to set it here; its right-click menu has it too.',
                  )}
                >
                  Select a stroke to set how often it sounds.
                </Hint>
              )}
            </div>
          </Group>
        </div>
        {way && <WayPart {...way} square={square} />}
      </div>
    </DeviceFrame>
  )
}
