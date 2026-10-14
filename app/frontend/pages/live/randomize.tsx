// What is left to chance about a stroke, in one place: how far a new stroke
// is from its sound (Vary: its chords, speed, pattern and touch), Again, which
// gives a stroke another variant of its sound, and how often a stroke sounds.
// They are met where a stroke or a sample is: in its right-click menu
// (`RandomizeSection`, a part of `stroke-menu.tsx` and of the menu of a
// sample in the list, `SampleMenu`), and in the block at the head of a
// sound's chain in the bottom bar (`randomize-block.tsx`), which a double-click on
// a stroke or a sample opens. With a stroke selected the block has the way
// the stroke is played as well (`randomize-way.tsx`), every way listed with
// a picture of what it does; the stroke's menu has it in its Way part. A small screen keeps Vary under Piece as well
// (`paint-toolbar.tsx`); a finger has no right-click on the list, and opens
// a sample's menu with the ⋯ cell on its row.
//
// The amounts of Vary are one setting for every sound, kept in the browser
// and not in the piece (`stroke-variants.ts`); how often a stroke sounds is
// the stroke's own and is saved with it (`audio/passes.ts`).

import type { VariationKind } from '@kieranklaassen/live-mix/dsp'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { VARY_KINDS, VARY_STEP, clampVaryAmount, type VaryAmounts } from '@/audio/factory-sounds'
import { CHANCE_CHOICES, chanceChoice } from '@/audio/passes'

import ContextMenu, { MenuCell, MenuCells, MenuItem, MenuNote, MenuSection, type MenuAt } from './context-menu'
import { shortcutLabel } from './keymap'
import type { RandomizeWay } from './randomize-way'
import { SoundRows, type SoundTools } from './sound-rows'
import { useSwitchedOff } from './use-station-notes'

/** The kinds of difference a new stroke may have from its sound, as they are named, with what the info view says of each. */
export const VARY_FIELDS: Record<VariationKind, { label: string; says: string }> = {
  chords: {
    label: 'Chords',
    says: 'How often a new stroke plays its sound on another chord of the key, and how far away: a third at the low end, a fourth or a fifth above a third of the way, a step above two thirds. At 100, three strokes in four are on another chord. Now and then a note is played an octave away.',
  },
  speed: {
    label: 'Speed',
    says: "How far a new stroke's speed is from its sound's. At 100 a phrase that ends is played anywhere from half to twice as fast, and one stroke in two of a phrase that comes round plays it at double or at half time. The stroke is as long as ever. A held chord has no speed to vary.",
  },
  pattern: {
    label: 'Pattern',
    says: 'How much of its phrase a new stroke leaves out or moves: rests, spread evenly through the phrase, up to two notes in five at 100, and neighbouring notes changing places. The first note and the lowest always sound. A held chord may sound without one of its upper notes.',
  },
  touch: {
    label: 'Touch',
    says: "How far the hand on a new stroke is from the sound's: each note a little harder or softer, early or late, a few cents off, and a held chord taken up at another moment.",
  },
}

/** What every amount of Vary says after what its kind does. */
export const VARY_KEEPS =
  'A stroke keeps what it was given, so the piece plays back the same every time. With all four at 0 every stroke plays its sound exactly as it is listed.'
/** Whose the amounts are: they stand at a sound and at a stroke, and are neither's alone. */
export const VARY_FOR_ALL =
  'One setting for every sound: strokes already on the field stay as they are, until Again gives one another variant at these amounts.'
/** Why Vary and Again are held at a sound that is not a factory sound. */
export const PLAYS_AS_IT_IS =
  'only factory sounds vary. A sound made here, a file or a recording has no recipe to play another way.'

/** What the page hands down for what is left to chance about a stroke. */
export interface RandomizeTools {
  /** How far each new stroke of a factory sound is from the sound as listed, kind by kind in whole per cent. */
  amounts: VaryAmounts
  onChange: (amounts: Partial<VaryAmounts>) => void
  /** Again: the selected stroke, or with none selected the strokes just laid, take another variant of their sounds. */
  onAgain: () => void
  /** The sound in hand, the selected stroke's or else the brush's: its name, and whether it is a factory sound, which varies. Null with none in hand. */
  sound: { name: string; varies: boolean } | null
  /** The selected stroke: its name, whether its sound varies, and how often it sounds (its chance per pass, 0 to 1). Null with none selected. */
  stroke: { name: string; varies: boolean; chance: number } | null
  /** How often the selected stroke sounds, as it is now to be. */
  onChance: (chance: number) => void
  /** The way the selected stroke is played, for the Way part of the block (`randomize-way.tsx`). Left out or null with none selected: the block has no Way part. */
  way?: RandomizeWay | null
  /**
   * Whether the block at the head of the chain is open. Folded, it is a spine that names it and opens it again,
   * and the effects have its room. Left out, the block is open and has no way to fold.
   */
  open?: boolean
  onOpenChange?: (open: boolean) => void
}

/** What a share of the passes says in the info view. */
export function chanceInfo(chance: number, of: string): string {
  const choice = chanceChoice(chance)
  return choice.value === 1
    ? `How often ${of} sounds. It sounds on every pass of the loop now; set a share and it sits some passes out, drawn faint on those.`
    : `How often ${of} sounds: ${choice.label} passes of the loop now. Which passes is drawn from the piece's seed, so it is the same every time. On a pass it sits out it is drawn faint.`
}

// The section of a right-click menu ----------------------------------------------------------------------------

/** How often a stroke sounds, as a cell names it: a share of the passes, or every one. */
const chanceCell = (choice: (typeof CHANCE_CHOICES)[number]): string => (choice.value === 1 ? 'Every' : choice.short)

interface RandomizeSectionProps {
  amounts: VaryAmounts
  onChange: (amounts: Partial<VaryAmounts>) => void
  /** Why Vary and Again are held, where they are: the sound is one that does not vary. On a remote the amounts are held and say so themselves; Again is not, since it is the main station's to answer. */
  held?: string
  /** Again, for the stroke the menu is of, under the test id its row has always had; left out, the menu is of a sample and has no stroke to vary. */
  again?: { onPick: () => void; testId: string }
  /** How often the stroke sounds, and the way to set it; left out, the menu is of a sample and has no stroke. */
  chance?: { value: number; onChange: (chance: number) => void }
  /** Again alone: a small screen has the amounts and how often the stroke sounds in its bar, and its menu is as short as it was. */
  brief?: boolean
  testId: string
}

/** The word a row of cells starts with, as `MenuCells` draws its own: the row of Sounds keeps its word a line of its own under a finger. */
const ROW_WORD = 'al-menu-word flex h-5 w-[60px] shrink-0 items-center px-1.5 text-[10px] text-al-muted'
/** A place an amount jumps to. Under a finger the middle one is left out, so that a row is no wider than the menu (`application.css`). */
const JUMP = 'min-w-0 flex-1'

/**
 * Randomize, as a section of a right-click menu: Again, an amount for each
 * kind of Vary, and how often the stroke sounds. An amount has a step down
 * and up, its figure between them, and three places to jump to. The menu
 * stays open while they are set.
 */
export function RandomizeSection({ amounts, onChange, held, again, chance, brief = false, testId }: RandomizeSectionProps) {
  // On a remote Vary is switched off: a stroke laid there takes the plain sound.
  const off = useSwitchedOff('vary')
  const why = off ? off.text : held
  const picked = chance ? chanceChoice(chance.value) : null
  return (
    <MenuSection title="Randomize" testId={testId}>
      {again && (
        <MenuItem
          label="Again"
          keys={shortcutLabel('stroke.vary')}
          held={held}
          info={{ title: 'Again', text: 'Gives this stroke another variant of its sound: the sound played once more at the amounts Vary is at, with other notes where it has them. Its chords stay as they are set here, and so does the way it is played, counted anew on the new notes.' }}
          onPick={again.onPick}
          testId={again.testId}
        />
      )}
      {brief ? null : why ? (
        <MenuNote testId={`${testId}-held`}>{why}</MenuNote>
      ) : (
        VARY_KINDS.map((kind) => {
          const { label, says } = VARY_FIELDS[kind]
          const amount = amounts[kind]
          const set = (next: number) => onChange({ [kind]: clampVaryAmount(next) })
          return (
            <MenuCells key={kind} label={label} testId={`${testId}-${kind}`}>
              <MenuCell
                label="−"
                name={`${label}, now ${amount}: ${VARY_STEP} less`}
                width="w-5"
                held={amount <= 0 ? `${label} is at 0: no stroke varies in it.` : undefined}
                info={{ title: `Vary: ${label}`, text: `${VARY_STEP} less, in per cent. ${says}` }}
                onPick={() => set(amount - VARY_STEP)}
                testId={`${testId}-${kind}-less`}
              />
              <span
                className="flex h-5 w-8 shrink-0 items-center justify-center border-r border-al-border font-mono text-[10px] text-al-text"
                data-testid={`${testId}-${kind}-amount`}
                {...infoProps(`Vary: ${label}`, infoText(`In per cent. ${says}`, VARY_KEEPS, VARY_FOR_ALL))}
              >
                {amount}
              </span>
              <MenuCell
                label="+"
                name={`${label}, now ${amount}: ${VARY_STEP} more`}
                width="w-5"
                held={amount >= 100 ? `${label} is at 100, as far as it goes.` : undefined}
                info={{ title: `Vary: ${label}`, text: `${VARY_STEP} more, in per cent. ${says}` }}
                onPick={() => set(amount + VARY_STEP)}
                testId={`${testId}-${kind}-more`}
              />
              {[0, 50, 100].map((place) => (
                <MenuCell
                  key={place}
                  label={String(place)}
                  name={`${label} at ${place}`}
                  width={place === 50 ? `${JUMP} al-menu-jump--mid` : JUMP}
                  on={amount === place}
                  info={{
                    title: `Vary: ${label}`,
                    text: place === 0 ? `Sets it to 0: no new stroke varies in its ${label.toLowerCase()}. ${VARY_FOR_ALL}` : `Sets it to ${place} per cent. ${says}`,
                  }}
                  onPick={() => set(place)}
                  testId={`${testId}-${kind}-${place}`}
                />
              ))}
            </MenuCells>
          )
        })
      )}
      {!brief && chance && picked && (
        <MenuCells testId={`${testId}-chance`}>
          <span className={ROW_WORD}>Sounds</span>
          {CHANCE_CHOICES.map((choice) => (
            <MenuCell
              key={choice.label}
              label={chanceCell(choice)}
              name={choice.value === 1 ? 'Sounds on every pass' : `Sounds ${choice.label} passes`}
              width={choice.value === 1 ? 'w-10' : undefined}
              on={picked.value === choice.value}
              info={{
                title: choice.value === 1 ? 'Sounds on every pass' : `Sounds ${choice.label} passes`,
                text:
                  choice.value === 1
                    ? 'This stroke sounds on every pass of the loop.'
                    : `This stroke sounds on ${choice.label} passes of the loop and sits the others out, drawn faint on those. Which passes is drawn from the piece's seed, so it is the same every time.`,
              }}
              onPick={() => chance.onChange(choice.value)}
              testId={`${testId}-chance-${choice.short || 'every'}`}
            />
          ))}
        </MenuCells>
      )}
    </MenuSection>
  )
}

// The menu of a sample in the list ---------------------------------------------------------------------------

interface SampleMenuProps {
  at: MenuAt
  /** The sample's name, and whether it is a factory sound, which varies. */
  sample: { name: string; varies: boolean }
  amounts: VaryAmounts
  onChange: (amounts: Partial<VaryAmounts>) => void
  /** Makes it the brush, with the Paint tool in hand. */
  onPaint: () => void
  /** Opens its effects in the bottom bar, where the Randomize block stands at their head. */
  onOpenChain: () => void
  /** Clean audio and Pull instrument, which open it in a window. Left out, the menu has neither: on a remote both are the main station's to work. */
  sound?: SoundTools
  onClose: () => void
}

/** The menu of a sample in the list: what a click and a double-click on its row do, Clean audio and Pull instrument, and Randomize for the strokes it lays. */
export function SampleMenu({ at, sample, amounts, onChange, onPaint, onOpenChain, sound, onClose }: SampleMenuProps) {
  return (
    <ContextMenu at={at} label={`Sample ${sample.name}`} onClose={onClose} testId="sample-menu">
      <MenuItem
        label="Paint with it"
        info={{ title: 'Paint with it', text: 'Makes this sound the brush and switches to the Paint tool, as a click on its row does.' }}
        onPick={onPaint}
        testId="sample-menu-paint"
      />
      <MenuItem
        label="Open its effects"
        info={{ title: 'Open its effects', text: 'Opens the chain of this sound in the bottom bar, as a double-click on its row does: Randomize at its head, then its effects.' }}
        onPick={onOpenChain}
        testId="sample-menu-chain"
      />
      {sound && <SoundRows tools={sound} of="sample" testId="sample-menu" />}
      <RandomizeSection
        amounts={amounts}
        onChange={onChange}
        held={sample.varies ? undefined : `${sample.name} plays as it is: ${PLAYS_AS_IT_IS}`}
        testId="sample-menu-randomize"
      />
    </ContextMenu>
  )
}
