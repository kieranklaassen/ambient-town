// What a menu has for the sound itself: Clean audio and Pull instrument, each
// of which opens the sound in a window over the page (`clean-window.tsx`,
// `pull-window.tsx`). They are rows of the menu of a sample in the list
// (`SampleMenu` in `randomize.tsx`) and of a stroke on the field
// (`stroke-menu.tsx`): a right-click on either, the menu key on the picked
// row, and under a finger the ⋯ cell on a row and a long press on a stroke.
// Find has both for the sound in hand (`use-palette-commands.ts`).

import { MenuItem } from './context-menu'

/** What the two rows are called, in a menu and in Find. */
export const CLEAN_AUDIO = 'Clean audio'
export const PULL_INSTRUMENT = 'Pull instrument'

/** Why neither opens before the audio engine runs. */
export const SOUND_WAITS = 'Waits for the audio engine: until it runs no sound can be opened.'
/** Why neither opens a sound that was tried and could not be read. */
export const SOUND_UNREADABLE = 'This sound cannot be read, so there is nothing to open. Its row in the browser says why.'

/** What the page hands a menu to open its sound in a window. */
export interface SoundTools {
  /** Opens the sound in Clean, to cut its sudden loud parts out of a copy. */
  onClean: () => void
  /** Opens the sound in Pull instrument, to make an instrument of the notes and hits in it. */
  onPull: () => void
  /** Why neither opens now: the audio engine is not running yet, or the sound cannot be read. Left out, both open. */
  held?: string
}

/** What each row says in the info view, of a sample in the list and of a stroke's sound. */
export function soundRowInfo(of: 'sample' | 'stroke'): { clean: string; pull: string } {
  const opens = of === 'stroke' ? 'Opens the sound of this stroke' : 'Opens this sound'
  const stays = of === 'stroke' ? 'The stroke and its sound stay as they are.' : 'This sound is never changed.'
  return {
    clean: `${opens} in a window with its sudden loud parts ringed: a slammed door, a cough, a knock. Press the ones to take out, hear it before and after, and Keep makes a cleaned copy under Takes, in hand as the brush. ${stays} It finds what is loud and sudden; it cannot tell a voice from another sound.`,
    pull: `${opens} in a window with every note and hit in it marked and named. Press one to hear it and again to keep it; the kept notes land on their keys, the kept hits on keys of their own, and Make instrument makes an instrument of them. ${stays}`,
  }
}

/** The two rows, for a menu to put where it has the sound: each opens its window and shuts the menu. */
export function SoundRows({ tools, of, testId }: { tools: SoundTools; of: 'sample' | 'stroke'; testId: string }) {
  const info = soundRowInfo(of)
  return (
    <>
      <MenuItem label={CLEAN_AUDIO} held={tools.held} info={{ title: 'Clean', text: info.clean }} onPick={tools.onClean} testId={`${testId}-clean`} />
      <MenuItem label={PULL_INSTRUMENT} held={tools.held} info={{ title: 'Pull instrument', text: info.pull }} onPick={tools.onPull} testId={`${testId}-pull`} />
    </>
  )
}
