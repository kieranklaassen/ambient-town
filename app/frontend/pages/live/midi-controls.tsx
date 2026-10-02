import { useCallback, useEffect, useRef, useState, type ReactNode } from 'react'

import {
  MidiInput,
  controlEventsFromMidi,
  isMapped,
  isWebMidiSupported,
  type ControlSurface,
  type MidiAccessLike,
  type MidiMessage,
  type StorageLike,
} from '@kieranklaassen/live-mix'

import { midiToFrequency, velocityToGain } from '@/audio/midi'

interface MidiControlsProps {
  enabled: boolean
  /** Takes every control event from the selected port; a note it maps or learns never reaches the synth. */
  surface: ControlSurface
  onNoteOn: (noteId: number, frequency: number, gain: number) => void
  onNoteOff: (noteId: number) => void
  /** The sustain pedal (controller 64) went down or came up; one mapped to a control is that control instead. */
  onSustain?: (down: boolean) => void
  /**
   * Where the choice is kept: with it, MIDI comes back by itself on the next
   * visit, once the browser no longer has to ask.
   */
  storage?: StorageLike | null
  /**
   * Ports left out of the picker, by name: a device something else on the
   * page has taken (a connected Push plays through its own script, and would
   * sound every pad twice from here).
   */
  hidePort?: (name: string) => boolean
  /** Rendered under the input picker once MIDI is connected (the mapping table). */
  children?: ReactNode
}

type MidiStatus =
  | { kind: 'idle' }
  | { kind: 'unsupported' }
  | { kind: 'connecting' }
  | { kind: 'denied'; message: string }
  | { kind: 'ready' }

interface MidiInputOption {
  id: string
  name: string
}

/** What the library listens on (one port, or every one there is), and how to let go of it. */
interface AttachedPort {
  selection: string
  ids: readonly string[]
  detach: () => void
}

/** The picker's choice for every connected input at once: whatever is plugged in plays. */
export const ALL_INPUTS = '*'
/** The sustain pedal's controller number. */
const SUSTAIN_CONTROLLER = 64

export const MIDI_STORAGE_KEY = 'ambient-live:midi'

/** What is kept between visits: that MIDI was connected, and the input by name (ids differ between browsers). */
interface StoredMidi {
  connected: boolean
  /** `ALL_INPUTS`, a port's name, or '' for none. */
  input: string
}

function readStored(storage: StorageLike | null | undefined): StoredMidi {
  try {
    const parsed = JSON.parse(storage?.getItem(MIDI_STORAGE_KEY) ?? 'null') as Partial<StoredMidi> | null
    return {
      connected: parsed?.connected === true,
      input: typeof parsed?.input === 'string' ? parsed.input : ALL_INPUTS,
    }
  } catch {
    return { connected: false, input: ALL_INPUTS }
  }
}

/** True when the browser will hand over MIDI without asking the person again. */
async function midiAllowed(): Promise<boolean> {
  try {
    const status = await navigator.permissions.query({ name: 'midi' } as PermissionDescriptor)
    return status.state === 'granted'
  } catch {
    return false
  }
}

function listInputs(access: MIDIAccess, hidePort?: (name: string) => boolean): MidiInputOption[] {
  return Array.from(access.inputs.values())
    .filter((input) => input.state === 'connected' && !hidePort?.(input.name ?? ''))
    .map((input) => ({
      id: input.id,
      name: input.name || input.id,
    }))
}

/**
 * The access as the library sees it. `MidiInput` owns `onstatechange` on the
 * object it is given, so the picker keeps the real one and forwards. The
 * library reads only `id`, `name`, `manufacturer`, `state` and
 * `onmidimessage` from a port, which the browser's objects provide.
 */
function bridgeAccess(access: MIDIAccess, onStateChange: () => void): MidiAccessLike {
  const bridge: MidiAccessLike = {
    inputs: access.inputs as unknown as MidiAccessLike['inputs'],
    onstatechange: null,
  }
  access.onstatechange = () => {
    onStateChange()
    bridge.onstatechange?.({})
  }
  return bridge
}

export default function MidiControls({
  enabled,
  surface,
  onNoteOn,
  onNoteOff,
  onSustain,
  storage = null,
  hidePort,
  children,
}: MidiControlsProps) {
  const [status, setStatus] = useState<MidiStatus>(() =>
    isWebMidiSupported() ? { kind: 'idle' } : { kind: 'unsupported' },
  )
  const [inputs, setInputs] = useState<MidiInputOption[]>([])
  const [selectedId, setSelectedId] = useState('')
  const accessRef = useRef<MIDIAccess | null>(null)
  const bridgeRef = useRef<MidiAccessLike | null>(null)
  const portRef = useRef<AttachedPort | null>(null)
  const activeNotesRef = useRef<Set<number>>(new Set())
  const pedalDownRef = useRef(false)
  const surfaceRef = useRef(surface)
  const onNoteOnRef = useRef(onNoteOn)
  const onNoteOffRef = useRef(onNoteOff)
  const onSustainRef = useRef(onSustain)
  /** The choice as the handlers below read it; `selectedId` is the same value for the picker. */
  const selectionRef = useRef('')
  const mountedRef = useRef(true)
  const refreshInputsRef = useRef<(access: MIDIAccess) => void>(() => {})

  useEffect(() => {
    surfaceRef.current = surface
    onNoteOnRef.current = onNoteOn
    onNoteOffRef.current = onNoteOff
    onSustainRef.current = onSustain
  }, [surface, onNoteOn, onNoteOff, onSustain])

  const releaseAll = useCallback(() => {
    for (const note of activeNotesRef.current) {
      onNoteOffRef.current(note)
    }
    activeNotesRef.current.clear()
    // A pedal that was down when its keyboard went holds nothing any more.
    if (pedalDownRef.current) onSustainRef.current?.(false)
    pedalDownRef.current = false
  }, [])

  const select = useCallback(
    (selection: string, name: string = selection) => {
      selectionRef.current = selection
      setSelectedId(selection)
      try {
        storage?.setItem(MIDI_STORAGE_KEY, JSON.stringify({ connected: true, input: name }))
      } catch {
        // A full or closed store: the choice lasts for this visit.
      }
    },
    [storage],
  )

  // Notes for the synth. Control events reach the surface through
  // `surface.connect`, which fires after this for the same message.
  const handleMessage = useCallback((message: MidiMessage) => {
    switch (message.type) {
      case 'note-on': {
        // A mapped note — or one an armed learn is about to bind — is a control, not a key.
        const current = surfaceRef.current
        const taken =
          current.learning !== null ||
          controlEventsFromMidi(message).some((event) => isMapped(current.table, event))
        if (taken) return
        // Skip duplicate note-ons so the shared refcount only sees one hold per pitch.
        if (activeNotesRef.current.has(message.note)) return
        activeNotesRef.current.add(message.note)
        onNoteOnRef.current(
          message.note,
          midiToFrequency(message.note),
          velocityToGain(message.velocity),
        )
        return
      }
      case 'note-off':
        // A sounding note always releases, even if it was mapped mid-hold; only
        // release notes this MIDI path actually started (avoid silencing keyboard holds).
        if (activeNotesRef.current.delete(message.note)) onNoteOffRef.current(message.note)
        return
      case 'cc': {
        if (message.controller !== SUSTAIN_CONTROLLER) return
        // A pedal mapped to a control, or about to be, is that control and not the sustain.
        const current = surfaceRef.current
        const taken =
          current.learning !== null ||
          controlEventsFromMidi(message).some((event) => isMapped(current.table, event))
        if (taken) return
        pedalDownRef.current = message.value >= 64
        onSustainRef.current?.(pedalDownRef.current)
        return
      }
      case 'pitchbend':
      case 'aftertouch':
      case 'program':
        return
      default: {
        const _exhaustive: never = message
        return _exhaustive
      }
    }
  }, [])

  const detachInput = useCallback(() => {
    portRef.current?.detach()
    portRef.current = null
    releaseAll()
  }, [releaseAll])

  const attachInput = useCallback(
    (access: MIDIAccess, bridge: MidiAccessLike, selection: string, ids: readonly string[]): boolean => {
      detachInput()
      if (!selection) return false
      if (selection !== ALL_INPUTS) {
        const port = access.inputs.get(selection)
        if (!port || port.state !== 'connected') return false
      }
      if (ids.length === 0) {
        // Every input, and there is none yet: the first one plugged in is taken up.
        portRef.current = { selection, ids, detach: () => {} }
        return true
      }
      const input = new MidiInput({ requestAccess: () => Promise.resolve(bridge), ports: ids })
      const disconnect = surfaceRef.current.connect(input)
      const unsubscribe = input.onMessage(handleMessage)
      let ready = false
      const opened = input.open().then(() => {
        ready = true
      })
      portRef.current = {
        selection,
        ids,
        detach: () => {
          unsubscribe()
          disconnect()
          // Closing lets go of the ports' handlers, so it has to come before the
          // next input takes the same ports: at once when this one has opened,
          // else right after it does (`open` settles in a microtask).
          if (ready) input.close()
          else void opened.then(() => input.close())
        },
      }
      return true
    },
    [detachInput, handleMessage],
  )

  /** Listens to what `selection` names among the inputs there are; false when that one port is not there. */
  const listenTo = useCallback(
    (access: MIDIAccess, selection: string, listed: readonly MidiInputOption[]): boolean => {
      const bridge = bridgeRef.current
      if (!bridge) return false
      const ids = selection === ALL_INPUTS ? listed.map((entry) => entry.id) : [selection]
      return attachInput(access, bridge, selection, ids)
    },
    [attachInput],
  )

  const refreshInputs = useCallback(
    (access: MIDIAccess) => {
      const next = listInputs(access, hidePort)
      setInputs(next)
      const selection = selectionRef.current
      if (selection === ALL_INPUTS) {
        // A keyboard was plugged in or pulled: listen to what is there now.
        const ids = next.map((entry) => entry.id)
        const attached = portRef.current?.ids ?? []
        if (ids.length !== attached.length || ids.some((id) => !attached.includes(id))) {
          listenTo(access, ALL_INPUTS, next)
        }
        return
      }
      if (selection && !next.some((entry) => entry.id === selection)) {
        // The one port that was picked is gone. The stored choice stays, for when it is back.
        detachInput()
        selectionRef.current = ''
        setSelectedId('')
      }
    },
    [detachInput, hidePort, listenTo],
  )

  useEffect(() => {
    refreshInputsRef.current = refreshInputs
    // What is hidden changed: a port that went is let go of, one that came back is offered.
    if (accessRef.current) refreshInputs(accessRef.current)
  }, [refreshInputs])

  useEffect(() => {
    mountedRef.current = true
    return () => {
      mountedRef.current = false
      const access = accessRef.current
      if (access) access.onstatechange = null
      detachInput()
      accessRef.current = null
      bridgeRef.current = null
    }
  }, [detachInput])

  async function connectMidi() {
    if (!enabled || status.kind === 'unsupported' || status.kind === 'connecting') return
    if (!isWebMidiSupported()) {
      setStatus({ kind: 'unsupported' })
      return
    }

    setStatus({ kind: 'connecting' })
    try {
      const access = await navigator.requestMIDIAccess({ sysex: false })
      if (!mountedRef.current) return
      accessRef.current = access
      bridgeRef.current = bridgeAccess(access, () => {
        if (!mountedRef.current || accessRef.current !== access) return
        refreshInputsRef.current(access)
      })
      refreshInputs(access)
      setStatus({ kind: 'ready' })
      const listed = listInputs(access, hidePort)
      const wanted = readStored(storage).input
      const named = listed.find((entry) => entry.name === wanted)
      if (wanted === '') {
        select('', '')
      } else if (named && listenTo(access, named.id, listed)) {
        select(named.id, named.name)
      } else if (listenTo(access, ALL_INPUTS, listed)) {
        // Every input: the choice to begin with, and what plays while the one
        // picked on an earlier visit is not plugged in (its name stays kept).
        select(ALL_INPUTS, wanted)
      }
    } catch (error) {
      if (!mountedRef.current) return
      const message = error instanceof Error ? error.message : String(error)
      setStatus({ kind: 'denied', message })
    }
  }

  function selectInput(id: string) {
    const access = accessRef.current
    if (!access || !bridgeRef.current) return
    if (!id) {
      detachInput()
      select('', '')
      return
    }
    if (!listenTo(access, id, inputs)) {
      selectionRef.current = ''
      setSelectedId('')
      return
    }
    select(id, id === ALL_INPUTS ? ALL_INPUTS : (inputs.find((entry) => entry.id === id)?.name ?? id))
  }

  // MIDI that was connected on an earlier visit comes back once audio runs,
  // as long as the browser hands it over without asking.
  const connectRef = useRef(connectMidi)
  useEffect(() => {
    connectRef.current = connectMidi
  })
  useEffect(() => {
    if (!enabled || !readStored(storage).connected) return
    let cancelled = false
    void midiAllowed().then((allowed) => {
      if (allowed && !cancelled && mountedRef.current && !accessRef.current) void connectRef.current()
    })
    return () => {
      cancelled = true
    }
  }, [enabled, storage])

  if (status.kind === 'unsupported') {
    return (
      <p className="p-1.5 text-[10px] text-al-dim" data-testid="midi-status">
        No MIDI in this browser.
      </p>
    )
  }

  return (
    <div className="space-y-1 p-1.5" data-testid="midi-controls">
      {status.kind !== 'ready' && (
        <button
          type="button"
          disabled={!enabled || status.kind === 'connecting'}
          onClick={() => void connectMidi()}
          className="lm-button lm-button--neutral"
        >
          {status.kind === 'connecting' ? 'Connecting…' : 'Connect MIDI'}
        </button>
      )}

      {status.kind === 'denied' && (
        <p className="text-[10px] text-al-danger" data-testid="midi-status">
          MIDI permission denied — {status.message}. Pointer and computer keys still work.
        </p>
      )}

      {status.kind === 'ready' && (
        <label className="flex flex-col gap-1 text-[10px] text-al-dim">
          MIDI input
          <select
            value={selectedId}
            disabled={!enabled}
            onChange={(event) => selectInput(event.target.value)}
            className="al-field al-field--boxed disabled:opacity-40"
            data-testid="midi-input-select"
          >
            <option value={ALL_INPUTS}>All inputs</option>
            {inputs.map((input) => (
              <option key={input.id} value={input.id}>
                {input.name}
              </option>
            ))}
            <option value="">None</option>
          </select>
          {inputs.length === 0 && (
            <span>None found. A keyboard plays as soon as it is plugged in.</span>
          )}
        </label>
      )}

      {status.kind === 'ready' && children}
    </div>
  )
}
