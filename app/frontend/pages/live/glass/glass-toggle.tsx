import { Tick, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { useValue } from '../value-store'
import type { GlassPrefsStore } from './glass-prefs'

/** Shows the glass in the Keys chain, or leaves the keys on the screen to the small keyboard. */
export function GlassToggle({ prefs, testId }: { prefs: GlassPrefsStore; testId: string }) {
  const on = useValue(prefs).playedOn === 'glass'
  return (
    <Tick
      on={on}
      onChange={(next) => prefs.change({ playedOn: next ? 'glass' : 'keys' })}
      data-testid={testId}
      {...infoProps(
        'Glass',
        infoText(
          on
            ? 'On: the glass stands in the Keys chain, keys that hear a finger bend, press and slide. Off, the keys on the screen are the small keyboard behind Set up inputs.'
            : 'Puts the glass in the Keys chain: keys to play with fingers, each of which bends, presses and slides its own note.',
          'In focus mode it is under Play, across the whole screen.',
        ),
      )}
    >
      Glass
    </Tick>
  )
}
