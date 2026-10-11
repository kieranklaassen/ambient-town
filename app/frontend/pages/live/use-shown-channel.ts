import { useCallback, useState } from 'react'

import type { DeviceChannel } from './device-strip'
import type { WorkstationPanes } from './use-workstation-panes'

/**
 * The channel the device strip shows, which the browser's chains load onto,
 * and the page's own way of bringing one up from anywhere else: a stroke
 * double-clicked, an effect added, an agent's show_channel, the record
 * note's Show Input.
 */
export interface ShownChannel {
  channel: DeviceChannel
  setChannel: (channel: DeviceChannel) => void
  /**
   * How many times the page has asked the strip for a chain. The strip's
   * Plug-ins tab is its own and the page cannot see it: at each one it gives
   * way to the channel.
   */
  asked: number
  /**
   * Brings a channel up in the bottom bar as its chain, where its effects are:
   * the bar opens if it was folded, and the mix or the plug-in list gives way.
   * What the door of a mixer strip does, from anywhere else on the page.
   */
  showChain: (channel: DeviceChannel) => void
  /** The Input tab, brought up like any chain: where the device is picked and a refusal is spelled out. */
  showInput: () => void
  /**
   * The chain of the sound in hand, brought up for what a double-click on a stroke or on a sample looks for
   * there: the stroke's settings are in Randomize at its head, which opens if it was folded.
   */
  showSettings: () => void
}

type BarPanes = Pick<WorkstationPanes, 'setStripView' | 'setBarOpen' | 'setRandomizeOpen'>

export function useShownChannel({ setStripView, setBarOpen, setRandomizeOpen }: BarPanes): ShownChannel {
  const [channel, setChannel] = useState<DeviceChannel>('instrument')
  const [asked, setAsked] = useState(0)

  const showChain = useCallback(
    (next: DeviceChannel) => {
      setChannel(next)
      setStripView('chain')
      setBarOpen(true)
      setAsked((count) => count + 1)
    },
    [setStripView, setBarOpen],
  )

  // As any chain is brought up: on a folded bar, or behind the Plug-ins tab, the Input tab would not be in front of anything.
  const showInput = useCallback(() => showChain('input'), [showChain])

  const showSettings = useCallback(() => {
    setRandomizeOpen(true)
    showChain('sound')
  }, [setRandomizeOpen, showChain])

  return { channel, setChannel, asked, showChain, showInput, showSettings }
}
