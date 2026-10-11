// @vitest-environment jsdom
//
// What a person sees of the stations: the offer and its two answers, the one
// note that says what holds or what just happened, the station cell with its
// list and its switch, the mark on the field's corner in focus mode, and the
// panes and controls that are switched off on a remote. The page is its hooks
// put together as `index.tsx` puts them, with the stations on the line the
// tests keep in memory, the account a server in memory, and the engine a
// stand-in.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useCallback, useMemo, useRef, useState, type ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { type Score } from '@kieranklaassen/live-mix'
import { LiveMixProvider, resolveInfo } from '@kieranklaassen/live-mix/react'

import { findRoute, keymapRoute } from '@/agent/station-routes'
import { createTestHost, memoryStorage } from '@/agent/testing'
import { LiveEngine } from '@/audio/live-engine'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import AudioRows, { type AudioSettings } from '@/pages/live/audio-settings'
import { HAND_KINDS, type HandSound } from '@/pages/live/focus-hand'
import FocusStrip, { type HandSlot } from '@/pages/live/focus-strip'
import InstrumentBlock from '@/pages/live/instrument-picker'
import type { ShortcutAction } from '@/pages/live/keymap'
import { MadeLibrary } from '@/pages/live/made-library'
import MixView from '@/pages/live/mixer'
import { palettePlaces, searchPalette, type PaletteCommand } from '@/pages/live/palette'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import ReverbControls, { DEFAULT_REVERB_SETTINGS, MasterControls } from '@/pages/live/reverb-controls'
import { ServerError, type SavedSession, type SessionDraft, type SessionServer } from '@/pages/live/saved-sessions'
import type { SoundFileHost } from '@/pages/live/session-audio-files'
import SessionControls from '@/pages/live/session-controls'
import { SketchQuestion, type SketchBlank } from '@/pages/live/sketch-stroke'
import type { Sketch } from '@/pages/live/sketches'
import StationCell, { StationMark } from '@/pages/live/station-cell'
import StationOffer, { StationNoteLine, SwitchedOffLine } from '@/pages/live/station-offer'
import {
  CONTROL_MODE,
  NO_MAIN_NOTE,
  PASSING_NOTE,
  PLAYING_LINE_DOWN_NOTE,
  PLAY_HERE,
  STATION_COMMANDS,
  STATION_LIST,
  STATION_SWITCH,
  controlModeInfo,
  controlRefusedLine,
  editRefusedLine,
  followerNote,
  lineState,
  mainAudioNote,
  mainGoneNote,
  movedLine,
  offerNote,
  olderBuildNote,
  playHereInfo,
  remoteLineDownNote,
  remoteSessionCell,
  stationCell,
  stationRow,
  switchedOffInfo,
  switchedOffLine,
} from '@/pages/live/station-words'
import Timeline from '@/pages/live/timeline'
import Transport from '@/pages/live/transport'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useAudioStart } from '@/pages/live/use-audio-start'
import { useLiveShortcuts } from '@/pages/live/use-live-shortcuts'
import { usePaletteCommands, type PaletteActions } from '@/pages/live/use-palette-commands'
import { PASSING_LINE_MS, usePassingLine } from '@/pages/live/use-passing-line'
import { useSavedSessions } from '@/pages/live/use-saved-sessions'
import { useStation, useStationSwitches, type PageStation } from '@/pages/live/use-station'
import {
  LINE_DOWN_WAIT_MS,
  MAIN_GONE_WAIT_MS,
  SwitchedOffContext,
  useStationNotes,
  type StationNotes,
} from '@/pages/live/use-station-notes'
import { useWalk, type Walk, type WalkMedia } from '@/pages/live/use-walk'
import { createValueStore, useValue } from '@/pages/live/value-store'
import { WALK, walkAutoPlaceInfo, walkCatchInfo } from '@/pages/live/walk-words'
import { testStroke } from '@/station/piece-testing'
import { ROSTER_WAIT_MS } from '@/station/roster'
import { Station, type StationLine, type StationOptions } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

import { undescribedControls } from './info-coverage'
import { memoryTakeShelf } from './take-shelf'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.restoreAllMocks()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

const OWNER = { email: 'kieran@example.com' }
const MAIN = 'Mac app'

const paint = (arrangement: Arrangement, id: string, startSec = 2) =>
  void arrangement.commit([...arrangement.strokes, testStroke(id, startSec)], 'Paint')

/** The account as far as these pages ask it: nothing is saved there, and it says so. */
function emptyAccount(): SessionServer {
  return {
    signIn: async () => OWNER,
    async signOut() {},
    list: async () => ({ own: [], shared: null, account: null }),
    async open() {
      throw new ServerError('That saved session is gone.', 404)
    },
    async save({ name }: SessionDraft) {
      return { id: 1, name, updatedAt: new Date(0).toISOString(), revision: 0 } satisfies Omit<SavedSession, 'score' | 'made' | 'takes' | 'files'>
    },
    async remove() {},
    takes: async () => [],
    async uploadTake() {},
    async takeAudio() {
      throw new ServerError('The audio of that take is not in your account.', 404)
    },
    soundFiles: async () => [],
    async uploadSoundFile() {},
    async soundFile() {
      throw new ServerError("That sound's file is not in your account.", 404)
    },
  }
}

/** A browser that reaches no audio file: the sounds of these pieces are carried by name alone. */
const NO_FILES: SoundFileHost = {
  listed: () => null,
  async fetch() {
    throw new Error('Sound fetch failed (404)')
  },
  async decode() {
    throw new Error('Unable to decode audio data')
  },
}

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** A context as far as the audio start reads one. */
class FakeContext extends EventTarget {
  state: AudioContextState = 'running'
  async close(): Promise<void> {
    this.state = 'closed'
    this.dispatchEvent(new Event('statechange'))
  }
  async resume(): Promise<void> {}
}

/** What a page is opened with: its station's id, what its browser kept, and where its notes stand. */
interface Opening {
  id?: string
  /** The browser's storage: the remembered choice among it. */
  local?: ReturnType<typeof memoryStorage>
  /** The notes stand over the field, as in focus mode and under a one-row bar. */
  overField?: boolean
  /** The page is in focus mode: the field alone, with the hand's bar and the notes on its foot. */
  focus?: boolean
  /** How the page records a catch: a stand-in for a phone's microphone. */
  media?: WalkMedia
}

/** A page as its hooks are put together in `index.tsx`, with what the tests read off it. */
interface OpenPage {
  local: ReturnType<typeof memoryStorage>
  /** The hooks' results as the last render had them. */
  now: {
    arrangement: Arrangement
    station: PageStation
    notes: StationNotes
    /** Says a line in passing, as a press that was not taken does. */
    say: (line: string) => void
    /** Find's commands. */
    commands: PaletteCommand[]
    walk: Walk
  }
  /** What a key, a command of Find or a cell did on the page, in the order it was done: each by its name. */
  did: string[]
}

const infoOf = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)

// Focus mode: the field alone, with the hand's bar on its foot.

const HAND: HandSound[] = HAND_KINDS.map((kind, slot) => ({
  id: 1_000_000_100 + slot,
  name: `Sound ${slot + 1}`,
  url: `/factory/${slot}`,
  kind,
  durationSec: 8,
  description: `What sound ${slot + 1} is.`,
}))

/** The bar as the page hands it its cells, with nothing going on. */
const STRIP = {
  slots: HAND.map((sound): HandSlot => ({ sound, held: false, colour: null })),
  pick: 'any',
  next: 1,
  onPick: () => {},
  onHold: () => {},
  onCarry: () => {},
  soundingId: null,
  readingId: null,
  playing: false,
  onPlay: () => {},
  onDeal: () => {},
  onScatter: () => {},
  making: false,
  tool: 'paint',
  onToolChange: () => {},
  canUndo: false,
  canRedo: false,
  onUndo: () => {},
  onRedo: () => {},
  onLeave: () => {},
} satisfies Partial<ComponentProps<typeof FocusStrip>>

/** The field in focus mode, with nothing on it: what it is handed besides its foot. */
function fieldProps(): Omit<ComponentProps<typeof Timeline>, 'footer' | 'toolbar'> {
  return {
    regions: [],
    clipFades: new Map(),
    sampleInfo: new Map(),
    brushColours: new Map(),
    tool: 'paint',
    brush: { sampleId: 1, name: 'pad', url: '/u', rows: 2 },
    selectedId: null,
    depth: 1,
    playhead: createPlayheadStore(0),
    startSec: 0,
    zoom: 1,
    onZoomChange: () => {},
    follow: false,
    playing: false,
    onFollowHold: () => {},
    onDropSample: () => {},
    onSeek: () => {},
    onSelect: () => {},
    onClipAdd: () => {},
    onClipChange: () => {},
    onClipRemove: () => {},
    onErase: () => {},
    onGestureStart: () => {},
    onGestureEnd: () => {},
    onPaintStart: () => {},
    onPaintEnd: () => {},
    focus: true,
    className: 'relative',
  }
}

/** A sketch that has just been drawn, with its question open. */
const SKETCH: Sketch = {
  id: 'sketch-1',
  startSec: 4,
  durationSec: 4,
  row: 6,
  rows: 2,
  levels: [],
  words: '',
  state: 'asking',
  note: null,
  by: 'You',
  at: 0,
}

/** What a sketch left without words gets in focus mode, as the page has it. */
const HAND_ANSWERS: SketchBlank = {
  label: 'Hand',
  placeholder: 'Say what it is, or leave it to the hand',
  says: 'Left empty, the hand answers.',
}

/** What Find's own commands call on the page, each noted by its name as it is called. */
function paletteActions(did: (what: string) => void): Omit<PaletteActions, 'onShortcut'> {
  return {
    onScheme: () => did('scheme'),
    onVibe: () => did('vibe'),
    onAge: () => did('age'),
    onRealign: () => did('realign'),
    onBrushRows: () => did('brush'),
    onReseed: () => did('reseed'),
    onExportPanel: () => did('export'),
    onUploadPanel: () => did('upload'),
    onPublishPanel: () => did('publish'),
    onAgent: () => did('agent'),
    onStopAgent: () => did('stop-agent'),
    onStripView: () => did('strip-view'),
    onFocus: () => did('focus'),
    onDeal: () => did('deal'),
    onScatter: () => did('scatter'),
    onNewInHand: () => did('new-in-hand'),
    bpm: 120,
    onTempo: () => did('tempo'),
    time: { by: 'time', signature: { beats: 4, unit: 4 }, grid: { step: '1/4', triplet: false, snap: true } },
    onTimeBase: () => did('time'),
    onSignature: () => did('time'),
    onGrid: () => did('time'),
    loopEnabled: true,
    strokeSelected: false,
    agentBusy: false,
  }
}

/** The cells of the hand's bar, by their ids, in the order they stand. What it says stands over it, and is no cell of it. */
const barCells = () =>
  [...screen.getByTestId('focus-strip').querySelectorAll('button')]
    .filter((cell) => !cell.closest('.al-hand__over'))
    .map((cell) => cell.getAttribute('data-testid'))

describe('a page among stations', () => {
  let line: TestLine
  let others: Station[]

  /** Lets the line deliver, the account answer, and every render that follows be made. */
  const settle = (ms = 600) => act(async () => void (await vi.advanceTimersByTimeAsync(ms)))
  /** Long enough for a station that opened to have come to its first decision. */
  const decided = () => settle(ROSTER_WAIT_MS + 600)

  beforeEach(() => {
    vi.useFakeTimers()
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    others = []
  })

  afterEach(() => {
    cleanup()
    for (const station of others) station.close()
    vi.unstubAllGlobals()
  })

  /** Another station of the account: no page of hooks, only what the line needs of one. It plays until it is told otherwise. */
  function otherStation(id: string, name = MAIN, about: Pick<StationOptions, 'compat'> & { build?: string; kind?: string } = {}) {
    const host = createTestHost({ engine: STARTED })
    const session = memoryStorage()
    session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    const station = new Station({
      line: { join: (as) => line.join(as) },
      arrangement: host.arrangement,
      host: () => host,
      looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
      about: { name, kind: about.kind ?? 'app', build: about.build ?? LIVE_MIX_REF, engineReady: true, packs: [], library: false },
      ...(about.compat === undefined ? {} : { compat: about.compat }),
      local: memoryStorage(),
      session,
      wakes: () => () => {},
      page: {
        ready: async () => {},
        own: () => ({ piece: host.arrangement.serialize(), link: null, saved: true }),
        swap: (place) => place(),
        restore: () => {},
      },
    })
    station.start()
    others.push(station)
    return { station, arrangement: host.arrangement, host }
  }

  function open({ id, local = memoryStorage(), overField = false, focus = false, media }: Opening = {}): OpenPage {
    const session = memoryStorage()
    if (id) session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    const made = new MadeLibrary()
    const takes = memoryTakeShelf().shelf
    const looks: ReadonlyMap<number, SoundLook> = new Map()
    const server = emptyAccount()
    const field = fieldProps()
    const page: OpenPage = { local, now: null as unknown as OpenPage['now'], did: [] }
    const did = (what: string) => void page.did.push(what)
    const actions = paletteActions(did)
    // The line is a moment in coming, as it is where a shell is asked for it.
    const opener = async (): Promise<StationLine> => {
      await new Promise((resolve) => setTimeout(resolve, 20))
      return { join: (as) => line.join(as) }
    }

    function Page() {
      const switches = useStationSwitches({ account: true, local, session })
      const { arrangement, saveNow } = useArrangement(local, switches.arrangement)
      const changeField = useCallback((place: () => void) => place(), [])
      const swap = useCallback(
        (score: Score | null) => changeField(() => arrangement.replace(score ?? undefined)),
        [arrangement, changeField],
      )
      const saved = useSavedSessions({
        server,
        account: OWNER,
        arrangement,
        made,
        takes,
        storage: local,
        swap,
        soundFiles: NO_FILES,
        station: switches.sessions,
      })
      const engineRef = useRef<LiveEngine | null>(null)
      const audio = useAudioStart({ engineRef, document: arrangement.document, on: useValue(switches.engine) })
      const station = useStation(switches, {
        line: useMemo(() => () => opener(), []),
        arrangement,
        host: () => null,
        looks,
        sessions: saved,
        saveNow,
        stopRecording: async () => {},
        changeField,
        restore: swap,
        started: audio.started,
        library: false,
        transport: () => ({ state: 'stopped', elapsedSec: 0, pass: 0, rate: 1, loop: true }),
        onRefused: async () => {},
      })
      // What a station says in passing, and the one place that decides which note holds.
      const passing = usePassingLine()
      const notes = useStationNotes({ station, passing })
      // A key, as the page takes it: one that is refused on a remote says so and does nothing.
      const onShortcut = (action: ShortcutAction) => {
        if (notes.refused(keymapRoute(action, false))) return
        did(action)
      }
      useLiveShortcuts({ onAction: onShortcut, overlayOpen: false, computerKeys: false })
      const commands = usePaletteCommands({
        ...actions,
        onShortcut,
        onStation: station.station ? notes.choose : undefined,
        refused: (id) => notes.refused(findRoute(id)),
      })
      // Walk, as the page has it: Catch calls the main station through the remote's own commands.
      const walkRemote = station.snapshot?.remote ?? null
      const walkCall = useMemo(() => (walkRemote ? (tool: string, args: unknown) => walkRemote.commands.call(tool, args) : null), [walkRemote])
      const walk = useWalk({ call: walkCall, mainName: notes.main, storage: local, media: media ?? null })
      page.now = { arrangement, station, notes, say: passing.say, commands, walk }
      const [panel, setPanel] = useState<ComponentProps<typeof SessionControls>['panel']>(null)
      // What the hand's bar says of the last press.
      const [handSay, setHandSay] = useState<string | null>(null)
      const row = (
        <>
          <StationOffer station={notes} overField={focus || overField} />
          <StationNoteLine station={notes} />
        </>
      )
      return (
        <div data-lm-theme="night">
          {focus ? (
            <Timeline
              {...field}
              // As on the page: the field has no tool row in focus mode, and the mark stands in its place.
              toolbar={<StationMark station={notes} walk={walk} />}
              footer={
                <>
                  <SwitchedOffContext value={notes.off}>
                    <FocusStrip {...STRIP} onNew={() => did('new')} say={handSay} onSay={setHandSay} notes={row} />
                  </SwitchedOffContext>
                  <SketchQuestion
                    sketch={SKETCH}
                    pxPerSec={25}
                    rowPx={20}
                    loopPx={800}
                    fieldPx={480}
                    held="No model here."
                    blank={notes.sketchBlank(HAND_ANSWERS)}
                    onAsk={(id, words) => {
                      // Left without words the hand fills it at once; with words a sound is made, where one can be.
                      if (words.trim() === '') return did(`hand fills ${id}`)
                      const line = notes.sketchRefused(true)
                      if (line) return setHandSay(line)
                      did(`makes ${id}: ${words}`)
                    }}
                    onDrop={() => {}}
                    onStop={() => {}}
                  />
                </>
              }
            />
          ) : (
            <LiveMixProvider engine={null} arbiter={null}>
              <SwitchedOffContext value={notes.off}>
                <header className="al-bar" data-testid="bar">
                  <SessionControls
                    sessions={saved}
                    saveState="saved"
                    panel={panel}
                    onPanelChange={setPanel}
                    onSave={() => did('save')}
                    onSaveFile={() => did('save-file')}
                    onOpen={() => did('open')}
                    onPickFile={() => did('pick-file')}
                    onOpenFile={() => did('open-file')}
                    fileAsk={null}
                    menu={false}
                    remote={notes.session}
                  />
                  <StationCell station={notes} walk={walk} />
                </header>
                <div data-testid="notes">{row}</div>
                <MixView
                  live={null}
                  channels={[]}
                  activeSampleId={null}
                  onSelect={() => {}}
                  keys={{ level: 1, pan: 0, onLevelChange: () => {}, onPanChange: () => {} }}
                  maxLevel={2}
                  instrument="Felt piano"
                  mic={{ on: false, monitor: false, level: 1, pan: 0, onMonitorChange: () => {}, onLevelChange: () => {}, onPanChange: () => {} }}
                  master={{ level: 1, onLevelChange: () => {} }}
                  meters={{ keys: null, mic: null }}
                  onOpenChain={() => {}}
                />
              </SwitchedOffContext>
            </LiveMixProvider>
          )}
        </div>
      )
    }

    vi.spyOn(LiveEngine, 'openContext').mockImplementation(() => new FakeContext() as unknown as AudioContext)
    vi.spyOn(LiveEngine, 'start').mockImplementation(
      async (_document, _devices, context) =>
        ({ context, close: async () => void (await context.close()) }) as unknown as LiveEngine,
    )
    render(<Page />)
    return page
  }

  const role = (page: OpenPage) => page.now.station.snapshot?.role
  /**
   * Something happens on the line, and the pages have drawn it before a wait
   * is counted from it: a station's socket drops, the server says it is gone.
   */
  const happens = async (what: () => void) => {
    act(what)
    await settle(50)
  }
  /** The lasting note that shows, by its line; null when none does. */
  const lasting = () => screen.queryByTestId('station-note')?.textContent ?? null
  /** The line that passes, while one shows. */
  const passingLine = () => screen.queryByTestId('station-passing')?.textContent ?? null

  /** The main station with a piece of one stroke, and a page beside it that plays and is asked. */
  async function beside(opening: Opening = {}) {
    const a = otherStation('a')
    await decided()
    paint(a.arrangement, 'theirs', 1)
    const b = open({ id: 'b', ...opening })
    await decided()
    return { a, b }
  }

  /** The same, with the page in control mode and the main station's piece on its field. */
  async function remoteOf(opening: Opening = {}) {
    const { a, b } = await beside(opening)
    act(() => b.now.notes.choose('control'))
    await settle()
    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
    return { a, b }
  }

  describe('the offer', () => {
    it('names the main station and has the two answers, each with its words in the info view', async () => {
      await beside()
      const offer = screen.getByTestId('station-offer')
      expect(offer.getAttribute('role')).toBe('status')
      expect(offer.textContent).toContain(offerNote(MAIN).text)
      expect(infoOf('station-offer')).toEqual({ title: offerNote(MAIN).heading, text: offerNote(MAIN).info })
      expect(screen.getByTestId('station-offer-control').textContent).toBe('Control mode')
      expect(screen.getByTestId('station-offer-play').textContent).toBe('Play here')
      expect(infoOf('station-offer-control')).toEqual({ title: CONTROL_MODE, text: controlModeInfo(MAIN) })
      expect(infoOf('station-offer-play')).toEqual({ title: PLAY_HERE, text: playHereInfo('offered', MAIN) })
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('goes with Control mode, which makes the station a remote at one press and is remembered', async () => {
      const { b } = await beside()
      const choose = vi.spyOn(b.now.station.station!, 'choose')
      fireEvent.click(screen.getByTestId('station-offer-control'))
      await settle()
      expect(choose).toHaveBeenCalledTimes(1)
      expect(screen.queryByTestId('station-offer')).toBeNull()
      expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('control')
    })

    it('goes with Play here, which leaves the station playing its own piece and is remembered', async () => {
      const { b } = await beside()
      const choose = vi.spyOn(b.now.station.station!, 'choose')
      fireEvent.click(screen.getByTestId('station-offer-play'))
      await settle()
      expect(choose).toHaveBeenCalledTimes(1)
      expect(screen.queryByTestId('station-offer')).toBeNull()
      expect(b.now.station.snapshot).toMatchObject({ role: 'alone', follows: false })
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('play')
    })

    it('is not shown to a station that plays alone, or to the main station', async () => {
      const a = open({ id: 'a' })
      await decided()
      expect(role(a)).toBe('main')
      expect(screen.queryByTestId('station-offer')).toBeNull()
    })

    it('has cells a finger lands on where it stands over the field, and cells of the row in the two-row bar', async () => {
      // No layout in jsdom: the classes are what a coarse pointer gets.
      await beside({ overField: true })
      expect(screen.getByTestId('station-offer').className).toContain('pointer-coarse:h-10!')
      for (const id of ['station-offer-control', 'station-offer-play']) {
        expect(screen.getByTestId(id).className).toContain('pointer-coarse:min-w-16')
      }
      // Two rows tall, its question is read whole on two lines: a phone is too narrow for it on one.
      const words = () => screen.getByTestId('station-offer').querySelector('span')!
      expect(words().textContent).toBe(offerNote(MAIN).text)
      expect(words().className).toContain('pointer-coarse:line-clamp-2')
      expect(words().className).toContain('pointer-coarse:whitespace-normal')
      cleanup()
      await beside()
      expect(screen.getByTestId('station-offer').className).not.toContain('pointer-coarse:h-10!')
      expect(words().className).not.toContain('line-clamp')
      expect(screen.getByTestId('station-offer-control').className).toContain('pointer-coarse:min-w-16')
    })
  })

  describe('the note that stays while its condition holds', () => {
    it('says the piece is being taken until the main station\'s is on the field', async () => {
      const { b } = await beside()
      // The piece is a while on its way.
      line.set({ delayMs: 400 })
      act(() => b.now.notes.choose('control'))
      await settle(300)
      expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: false })
      expect(lasting()).toBe(followerNote('waiting', MAIN)!.text)
      expect(screen.getByTestId('station-note').getAttribute('role')).toBe('status')
      expect(infoOf('station-note')).toEqual({
        title: followerNote('waiting', MAIN)!.heading,
        text: followerNote('waiting', MAIN)!.info,
      })
      await settle(1500)
      expect(b.now.station.snapshot).toMatchObject({ follows: true })
      expect(lasting()).toBeNull()
    })

    it('says the main station is gone once it has been gone a while, and no more when it is back', async () => {
      const { b } = await remoteOf()
      await happens(() => {
        line.cut('a')
        line.gone('a')
      })
      expect(role(b)).toBe('waiting')
      await settle(MAIN_GONE_WAIT_MS - 500)
      expect(role(b)).toBe('waiting')
      expect(lasting()).toBeNull()
      await settle(600)
      expect(lasting()).toBe(mainGoneNote(MAIN).text)
      await happens(() => line.restore('a'))
      await settle()
      expect(role(b)).toBe('remote')
      expect(lasting()).toBeNull()
    })

    it('says nothing of a main station that is gone for the moment a deploy takes', async () => {
      const { b } = await remoteOf()
      await happens(() => {
        line.cut('a')
        line.gone('a')
      })
      await settle(900)
      expect(role(b)).toBe('waiting')
      expect(lasting()).toBeNull()
      await happens(() => line.restore('a'))
      for (let waited = 0; waited < MAIN_GONE_WAIT_MS + 1000; waited += 500) {
        await settle(500)
        expect(lasting()).toBeNull()
      }
      expect(role(b)).toBe('remote')
      expect(lasting()).toBeNull()
    })

    it('says the line is down on the main station once it has been down a while, and no more when it is back', async () => {
      const a = open({ id: 'a' })
      await decided()
      expect(role(a)).toBe('main')
      await happens(() => line.cut('a'))
      expect(a.now.station.snapshot?.line).toBe('connecting')
      await settle(LINE_DOWN_WAIT_MS - 500)
      expect(lasting()).toBeNull()
      await settle(600)
      expect(lasting()).toBe(PLAYING_LINE_DOWN_NOTE.text)
      expect(infoOf('station-note')).toEqual({ title: PLAYING_LINE_DOWN_NOTE.heading, text: PLAYING_LINE_DOWN_NOTE.info })
      await happens(() => line.restore('a'))
      expect(a.now.station.snapshot?.line).toBe('on')
      expect(lasting()).toBeNull()
    })

    it('says nothing of a line that a deploy cuts for under a second', async () => {
      const a = open({ id: 'a' })
      await decided()
      await happens(() => line.cut('a'))
      await settle(900)
      expect(a.now.station.snapshot?.line).toBe('connecting')
      expect(lasting()).toBeNull()
      await happens(() => line.restore('a'))
      for (let waited = 0; waited < LINE_DOWN_WAIT_MS + 1000; waited += 500) {
        await settle(500)
        expect(lasting()).toBeNull()
      }
    })

    it('says on a remote that its presses do not reach the main station while its line is down', async () => {
      await remoteOf()
      await happens(() => line.cut('b'))
      await settle(LINE_DOWN_WAIT_MS)
      expect(lasting()).toBe(remoteLineDownNote(MAIN).text)
      await happens(() => line.restore('b'))
      await settle()
      expect(lasting()).toBeNull()
    })

    it('says that no main station is open on a browser remembered as a remote, until one is', async () => {
      const local = memoryStorage()
      local.setItem(STATION_CHOICE_KEY, 'control')
      const b = open({ id: 'b', local })
      await decided()
      expect(role(b)).toBe('alone-unclaimed')
      expect(lasting()).toBe(NO_MAIN_NOTE.text)
      otherStation('a')
      await decided()
      expect(role(b)).toBe('remote')
      expect(lasting()).toBeNull()
    })

    it('says the main station is waiting for a click, until it sounds', async () => {
      const { a } = await remoteOf()
      a.host.page.audio = { started: false, status: 'held', error: null }
      a.station.changed()
      await settle()
      expect(lasting()).toBe(mainAudioNote('held', MAIN).text)
      a.host.page.audio = { started: true, status: 'live', error: null }
      a.station.changed()
      await settle()
      expect(lasting()).toBeNull()
    })

    it('names the older of two stations that carry another compatibility number, and offers nothing', async () => {
      otherStation('a', MAIN, { compat: 99, build: 'engine-9c0' })
      await decided()
      const b = open({ id: 'b' })
      await decided()
      expect(role(b)).toBe('alone')
      const { self, main } = b.now.station.snapshot!
      expect(lasting()).toBe(olderBuildNote({ older: 'this', self, other: main! }).text)
      expect(lasting()).toContain('is older than Mac app')
      expect(screen.queryByTestId('station-offer')).toBeNull()
    })
  })

  describe('a line that passes', () => {
    it('takes the note for its few seconds, and the lasting line is back after it', async () => {
      const local = memoryStorage()
      local.setItem(STATION_CHOICE_KEY, 'control')
      const b = open({ id: 'b', local })
      await decided()
      expect(lasting()).toBe(NO_MAIN_NOTE.text)
      act(() => b.now.say('Mac app did not take that press. Press again.'))
      expect(passingLine()).toBe('Mac app did not take that press. Press again.')
      expect(screen.getByTestId('station-passing').getAttribute('role')).toBe('status')
      expect(infoOf('station-passing')).toEqual({ title: PASSING_NOTE.heading, text: PASSING_NOTE.info })
      // One note at a time.
      expect(lasting()).toBeNull()
      await settle(PASSING_LINE_MS)
      expect(passingLine()).toBeNull()
      expect(lasting()).toBe(NO_MAIN_NOTE.text)
    })

    it('says that Control mode was refused where no other station plays, and the station plays on', async () => {
      const a = open({ id: 'a' })
      await decided()
      act(() => a.now.notes.choose('control'))
      expect(passingLine()).toBe(controlRefusedLine('no-main'))
      expect(role(a)).toBe('main')
    })

    it('says that this remote now follows another station when the one it was with goes into control mode', async () => {
      const { a, b } = await remoteOf()
      const c = otherStation('c', 'Studio')
      await decided()
      act(() => void c.station.choose('play'))
      await settle()
      act(() => void a.station.choose('control'))
      await settle()
      expect(b.now.station.snapshot?.main?.name).toBe('Studio')
      expect(passingLine()).toBe(movedLine(MAIN, 'Studio'))
    })

    it('says that an edit made here was not taken by the main station', async () => {
      const { a, b } = await remoteOf()
      line.set({ delayMs: 100 })
      // The stroke is erased where the piece plays; the remote, which has not heard, moves it.
      void a.arrangement.commit([], 'Erase')
      act(() => {
        void b.now.arrangement.commit(
          b.now.arrangement.strokes.map((stroke) => ({ ...stroke, startSec: 5 })),
          'Move',
        )
      })
      await settle()
      expect(b.now.station.snapshot?.piece).toMatchObject({ refused: 1 })
      expect(passingLine()).toBe(editRefusedLine(MAIN))
    })
  })

  describe('the station cell', () => {
    /** The rows of the open list, as each says its station. */
    const rows = () =>
      within(screen.getByTestId('station-list'))
        .getAllByTestId('station-row')
        .map((row) => ({
          id: row.getAttribute('data-station'),
          self: row.hasAttribute('data-self'),
          text: row.textContent,
        }))
    const openList = () => fireEvent.click(screen.getByTestId('station-cell'))

    it('is not there on a station that plays alone, and is once another station is open', async () => {
      const a = open({ id: 'a' })
      await decided()
      expect(role(a)).toBe('main')
      expect(screen.queryByTestId('station-cell')).toBeNull()
      otherStation('b', 'iPhone')
      await decided()
      const cell = screen.getByTestId('station-cell')
      expect(cell.textContent).toBe(stationCell('main', null).label)
      expect(infoOf('station-cell')).toEqual({ title: STATION_LIST, text: stationCell('main', null).info })
    })

    it('on a remote lists the main station first, marks this station, and has Play here', async () => {
      const { b } = await remoteOf()
      expect(screen.getByTestId('station-cell').textContent).toBe('Control mode')
      openList()
      const panel = screen.getByTestId('station-cell-panel')
      expect(panel.getAttribute('aria-label')).toBe(STATION_LIST)
      const snapshot = b.now.station.snapshot!
      expect(rows()).toEqual([
        { id: 'a', self: false, text: expect.stringContaining(MAIN) },
        { id: 'b', self: true, text: expect.stringContaining(stationRow(snapshot.self, snapshot).says) },
      ])
      expect(rows()[0].text).toContain('main station')
      expect(rows()[1].text).toContain('control mode, this one')
      const group = screen.getByTestId('station-switch')
      expect(group.getAttribute('role')).toBe('radiogroup')
      expect(group.getAttribute('aria-label')).toBe(STATION_SWITCH.label)
      expect(screen.getByTestId('station-control').getAttribute('aria-checked')).toBe('true')
      expect(screen.getByTestId('station-play').getAttribute('aria-checked')).toBe('false')
      expect(screen.getByTestId('station-play').textContent).toBe('Play here')
      expect(infoOf('station-play')).toEqual({ title: PLAY_HERE, text: playHereInfo('remote', MAIN) })

      fireEvent.click(screen.getByTestId('station-play'))
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ role: 'alone', follows: false })
      expect(screen.getByTestId('station-cell').textContent).toBe(stationCell('alone', MAIN).label)
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('play')
    })

    it('on the main station lists its remotes, and says why Control mode would do nothing', async () => {
      const a = open({ id: 'a' })
      await decided()
      const b = otherStation('b', 'iPhone')
      await decided()
      act(() => void b.station.choose('control'))
      await settle()
      openList()
      expect(rows()).toEqual([
        { id: 'a', self: true, text: expect.stringContaining('main station, this one') },
        { id: 'b', self: false, text: expect.stringContaining('iPhone') },
      ])
      expect(rows()[1].text).toContain('control mode')
      expect(screen.getByTestId('station-play').getAttribute('aria-checked')).toBe('true')
      expect(infoOf('station-control')).toEqual({ title: CONTROL_MODE, text: controlModeInfo(null, 'no-main') })
      fireEvent.click(screen.getByTestId('station-control'))
      expect(passingLine()).toBe(controlRefusedLine('no-main'))
      expect(role(a)).toBe('main')
    })

    it('goes into control mode from the switch on a station that answered Play here', async () => {
      const { b } = await beside()
      fireEvent.click(screen.getByTestId('station-offer-play'))
      await settle()
      openList()
      expect(screen.getByTestId('station-play').getAttribute('aria-checked')).toBe('true')
      expect(infoOf('station-control')).toEqual({ title: CONTROL_MODE, text: controlModeInfo(MAIN) })
      fireEvent.click(screen.getByTestId('station-control'))
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('control')
    })

    it('says the main station is gone while a remote waits, and still has Play here', async () => {
      const { b } = await remoteOf()
      await happens(() => {
        line.cut('a')
        line.gone('a')
      })
      // For the moment a deploy takes, the cell reads as it did.
      expect(role(b)).toBe('waiting')
      expect(screen.getByTestId('station-cell').textContent).toBe('Control mode')
      await settle(MAIN_GONE_WAIT_MS)
      expect(lasting()).toBe(mainGoneNote(MAIN).text)
      expect(screen.getByTestId('station-cell').textContent).toBe(stationCell('waiting', MAIN).label)
      openList()
      expect(rows()[0]).toEqual({ id: 'a', self: false, text: expect.stringContaining('main station, gone') })
      expect(infoOf('station-play')).toEqual({ title: PLAY_HERE, text: playHereInfo('waiting', MAIN) })
      fireEvent.click(screen.getByTestId('station-play'))
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ follows: false })
      expect(b.now.station.snapshot?.role).not.toBe('waiting')
      expect(lasting()).toBeNull()
      // A way out for now: the browser is still remembered as a remote.
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('control')
    })

    it('names the older of two stations with another compatibility number, and has no Control mode', async () => {
      otherStation('a', MAIN, { compat: 99, build: 'engine-9c0' })
      await decided()
      const b = open({ id: 'b' })
      await decided()
      openList()
      const { self, main } = b.now.station.snapshot!
      const older = olderBuildNote({ older: 'this', self, other: main! })
      expect(screen.getByTestId('station-older').textContent).toBe(older.text)
      expect(infoOf('station-older')).toEqual({ title: older.heading, text: older.info })
      expect(screen.getByTestId('station-build').textContent).toBe('build engine-9c0')
      expect(screen.queryByTestId('station-control')).toBeNull()
      expect(screen.getByTestId('station-play')).toBeTruthy()
    })

    it('shows the build of a station of another build with the same number, and has Control mode', async () => {
      otherStation('a', MAIN, { build: 'engine-9c0' })
      await decided()
      const b = open({ id: 'b' })
      await decided()
      expect(role(b)).toBe('offered')
      openList()
      expect(screen.getByTestId('station-build').textContent).toBe('build engine-9c0')
      expect(screen.queryByTestId('station-older')).toBeNull()
      expect(screen.getByTestId('station-control').textContent).toBe('Control mode')
    })

    it('says how this station\'s own line stands', async () => {
      await beside()
      openList()
      const state = screen.getByTestId('station-line')
      expect(state.textContent).toBe(lineState('on').label)
      expect(state.getAttribute('data-line')).toBe('on')
      expect(infoOf('station-line')).toEqual({ title: lineState('on').heading, text: lineState('on').info })
      await happens(() => line.cut('b'))
      expect(screen.getByTestId('station-line').textContent).toBe(lineState('connecting').label)
      expect(screen.getByTestId('station-line').getAttribute('data-line')).toBe('connecting')
    })

    it('has an info view entry for everything in it that takes a press, with the offer up beside it', async () => {
      await beside()
      openList()
      expect(screen.getByTestId('station-offer')).toBeTruthy()
      expect(screen.getByTestId('station-cell-panel')).toBeTruthy()
      expect(undescribedControls(document.body)).toEqual([])
    })
  })

  describe('Walk on a remote', () => {
    /** A phone's microphone: its recorder hands over 200 KB when it is stopped. */
    function microphone() {
      const state = { open: false }
      const file = Uint8Array.from({ length: 200_000 }, (_, index) => (index * 11) & 255)
      const media: WalkMedia = {
        record: async () => {
          state.open = true
          return {
            mime: 'audio/webm;codecs=opus',
            stop: async () => {
              state.open = false
              return file
            },
            cancel: () => void (state.open = false),
          }
        },
      }
      return { media, state }
    }
    const press = async (testId: string) => {
      fireEvent.click(screen.getByTestId(testId))
      await settle()
    }

    it('is not in the list of a station that plays', async () => {
      const a = open({ id: 'a', media: microphone().media })
      await decided()
      otherStation('b', 'iPhone')
      await decided()
      expect(a.now.walk.remote).toBe(false)
      fireEvent.click(screen.getByTestId('station-cell'))
      expect(screen.queryByTestId('walk')).toBeNull()
    })

    it('has Catch and Auto place in the list, each with its words in the info view', async () => {
      await remoteOf({ media: microphone().media })
      fireEvent.click(screen.getByTestId('station-cell'))
      expect(screen.getByTestId('walk-catch').textContent).toBe('Catch')
      expect(infoOf('walk-catch')).toEqual({ title: WALK.catch, text: walkCatchInfo('idle', MAIN) })
      expect(screen.getByTestId('walk-auto-place').getAttribute('aria-checked')).toBe('false')
      expect(infoOf('walk-auto-place')).toEqual({ title: WALK.autoPlace, text: walkAutoPlaceInfo(false, MAIN) })
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('records at a press, and at the next the main station has the catch as a take', async () => {
      const { media, state } = microphone()
      const { a, b } = await remoteOf({ media })
      fireEvent.click(screen.getByTestId('station-cell'))
      await press('walk-auto-place')
      expect(screen.getByTestId('walk-auto-place').getAttribute('aria-checked')).toBe('true')
      await press('walk-catch')
      expect(state.open).toBe(true)
      expect(screen.getByTestId('walk-catch').textContent).toBe('Stop 0:00')
      expect(screen.getByTestId('walk-catch').getAttribute('aria-pressed')).toBe('true')
      expect(infoOf('walk-catch')).toEqual({ title: WALK.catch, text: walkCatchInfo('recording', MAIN) })
      expect(undescribedControls(document.body)).toEqual([])
      await settle(3000)
      expect(screen.getByTestId('walk-catch').textContent).toBe('Stop 0:03')
      await press('walk-catch')
      await settle(1000)
      // The microphone is closed; the file crossed the line in three parts and is a take there.
      expect(state.open).toBe(false)
      expect(a.host.log.filter((line) => line.startsWith('take catch')).map((line) => line.split(' ').pop())).toEqual(['1/3', '2/3', '3/3'])
      const take = a.host.state().sounds.find((sound) => sound.source === 'take')
      expect(take).toMatchObject({ name: 'Walk 1' })
      expect(b.now.walk.last).toMatchObject({ soundId: take!.id, name: 'Walk 1', placed: true })
      expect(screen.getByTestId('walk-catch').textContent).toBe('Catch')
      expect(screen.getByTestId('walk-note').textContent).toBe(`${MAIN} has it: Walk 1, 20.0 s, laid at the playhead.`)
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('is in the mark\'s list in focus mode, under a finger', async () => {
      await remoteOf({ focus: true, media: microphone().media })
      fireEvent.click(screen.getByTestId('station-mark'))
      expect(screen.getByTestId('walk').className).toContain('pointer-coarse:h-\[41px\]')
      expect(screen.getByTestId('walk-catch').textContent).toBe('Catch')
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('says so when the main station goes while the catch is sent', async () => {
      const { media } = microphone()
      const { b } = await remoteOf({ media })
      fireEvent.click(screen.getByTestId('station-cell'))
      await press('walk-catch')
      line.cut('a')
      line.gone('a')
      await press('walk-catch')
      await settle(12_000)
      expect(b.now.walk.phase).toBe('idle')
      expect(b.now.walk.last).toBeNull()
      expect(b.now.walk.note).toMatchObject({ error: true, text: expect.stringMatching(/^The catch did not reach /) })
      expect(screen.getByTestId('walk-note').textContent).toBe(b.now.walk.note!.text)
    })
  })

  describe('focus mode', () => {
    beforeEach(() => {
      Object.assign(HTMLElement.prototype, {
        setPointerCapture: () => {},
        releasePointerCapture: () => {},
        hasPointerCapture: () => false,
      })
      vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
      vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(480)
    })

    it('has the offer and the mark on the field\'s corner inside the field\'s pane, and the bar has the cells it had', async () => {
      // The bar as it is with no station at all.
      render(<FocusStrip {...STRIP} onNew={() => {}} say={null} />)
      const had = barCells()
      cleanup()

      await beside({ focus: true })
      const pane = screen.getByTestId('paint-timeline')
      expect(pane.contains(screen.getByTestId('station-offer'))).toBe(true)
      expect(pane.contains(screen.getByTestId('station-mark'))).toBe(true)
      expect(screen.getByTestId('focus-strip').contains(screen.getByTestId('station-mark'))).toBe(false)
      expect(had).toContain('hand-new')
      expect(barCells()).toEqual(had)
      expect(screen.queryByTestId('station-cell')).toBeNull()
      // Tall enough for a finger: no layout in jsdom, so the classes say it.
      expect(screen.getByTestId('station-offer').className).toContain('pointer-coarse:h-10!')
      const mark = screen.getByTestId('station-mark')
      expect(mark.getAttribute('aria-label')).toBe(STATION_LIST)
      expect(mark.className).toContain('pointer-coarse:size-10')
      expect(infoOf('station-mark')).toEqual({ title: STATION_LIST, text: stationCell('offered', MAIN).info })
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('opens the same list from the mark, with the switch', async () => {
      const { b } = await beside({ focus: true })
      fireEvent.click(screen.getByTestId('station-offer-play'))
      await settle()
      fireEvent.click(screen.getByTestId('station-mark'))
      const panel = screen.getByTestId('station-mark-panel')
      expect(within(panel).getAllByTestId('station-row').map((row) => row.getAttribute('data-station'))).toEqual(['a', 'b'])
      expect(undescribedControls(document.body)).toEqual([])
      fireEvent.click(within(panel).getByTestId('station-control'))
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
    })

    it('has no mark on a station that plays alone', async () => {
      const a = open({ id: 'a', focus: true })
      await decided()
      expect(role(a)).toBe('main')
      expect(screen.queryByTestId('station-mark')).toBeNull()
    })

    it('shows a lasting line over the bar with the list shut, and no more when its condition is gone', async () => {
      const local = memoryStorage()
      local.setItem(STATION_CHOICE_KEY, 'control')
      const b = open({ id: 'b', local, focus: true })
      await decided()
      expect(role(b)).toBe('alone-unclaimed')
      expect(screen.queryByTestId('station-mark-panel')).toBeNull()
      expect(screen.getByTestId('paint-timeline').contains(screen.getByTestId('station-note'))).toBe(true)
      expect(lasting()).toBe(NO_MAIN_NOTE.text)
      otherStation('a')
      await decided()
      expect(role(b)).toBe('remote')
      expect(lasting()).toBeNull()

      // And the main station that goes: said once it has been gone a while, and no more when it is back.
      await happens(() => {
        line.cut('a')
        line.gone('a')
      })
      await settle(MAIN_GONE_WAIT_MS)
      expect(lasting()).toBe(mainGoneNote(MAIN).text)
      await happens(() => line.restore('a'))
      await settle()
      expect(lasting()).toBeNull()
    })
  })

  describe('what is switched off on a remote', () => {
    const infoText = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)?.text ?? ''
    /** A key pressed on the page, with the platform's command key held. */
    const press = (key: string, code: string) =>
      act(() => {
        document.body.dispatchEvent(new KeyboardEvent('keydown', { bubbles: true, cancelable: true, key, code, metaKey: true }))
      })

    it('says on the mixer where the mix is worked, and of each of its controls why it takes no press', async () => {
      await remoteOf()
      expect(screen.getByTestId('mixer-off').textContent).toBe(switchedOffLine('mixer', MAIN))
      expect(infoOf('mixer-gap')).toEqual({ title: 'Switched off', text: switchedOffInfo('mixer', MAIN) })
      for (const id of ['mixer-strip-keys-mute', 'mixer-strip-keys-solo', 'mixer-strip-mic-mute']) {
        expect((screen.getByTestId(id) as HTMLButtonElement).disabled, id).toBe(true)
        expect(infoText(id), id).toContain(switchedOffInfo('mixer', MAIN))
        expect(infoText(id), id).not.toContain('once audio has started')
      }
      expect(infoText('mixer-strip-master-meter')).toContain(switchedOffInfo('meters', MAIN))
      expect(infoText('mix-open-chain-keys')).toContain(switchedOffInfo('chain', MAIN))
      expect(infoText('mix-open-chain-keys')).not.toContain('once audio has started')
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('leaves the mixer of a station that plays as it was before its audio started', async () => {
      const a = open({ id: 'a' })
      await decided()
      expect(role(a)).toBe('main')
      expect(screen.queryByTestId('mixer-off')).toBeNull()
      expect(screen.getByTestId('mixer-gap').textContent).toBe('Each sound you paint adds a strip')
      expect(infoText('mixer-strip-keys-mute')).toContain('Works once audio has started.')
    })

    it('shows the main station\'s session in the name cell, with its unsaved dot, and switches the session controls off', async () => {
      const { a } = await remoteOf()
      a.host.page.session = {
        ...a.host.page.session,
        current: { id: 4, file: null, name: 'Rain', edited: false, revision: 0, behind: false },
      }
      a.station.changed()
      await settle()
      const name = screen.getByTestId('save-state') as HTMLButtonElement
      const said = { name: 'Rain', unsaved: true }
      expect(name.textContent).toBe('Rain')
      expect(name.getAttribute('data-session-name')).toBe('Rain')
      expect(name.disabled).toBe(true)
      // The stroke painted there since is not saved.
      expect(within(name).getByLabelText('edited')).toBeTruthy()
      expect(infoOf('save-state')).toEqual({ title: 'Session', text: remoteSessionCell(MAIN, said).info })
      for (const id of ['session-new', 'session-open', 'session-save']) {
        const cell = screen.getByTestId(id) as HTMLButtonElement
        expect(cell.disabled, id).toBe(true)
        expect(cell.title, id).toBe(switchedOffLine('session', MAIN))
        expect(infoText(id), id).toBe(switchedOffInfo('session', MAIN))
      }
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('says the session controls\' line for Mod+S, Mod+N and Mod+O, and does nothing', async () => {
      const { b } = await remoteOf()
      for (const [key, code] of [['s', 'KeyS'], ['n', 'KeyN'], ['o', 'KeyO']]) {
        press(key, code)
        expect(passingLine(), key).toBe(switchedOffLine('session', MAIN))
        await settle(PASSING_LINE_MS)
        expect(passingLine(), key).toBeNull()
      }
      expect(b.did).toEqual([])
      // A key that is not refused is the page's own to take.
      press('z', 'KeyZ')
      expect(b.did).toEqual(['history.undo'])
      expect(passingLine()).toBeNull()
    })

    it('takes the same keys on a station that plays', async () => {
      const a = open({ id: 'a' })
      await decided()
      press('s', 'KeyS')
      press('o', 'KeyO')
      expect(a.did).toEqual(['session.save', 'session.open'])
      expect(passingLine()).toBeNull()
    })

    it('says the line of a command of Find that is refused, and does nothing', async () => {
      const { b } = await remoteOf()
      const run = (id: string) => act(() => void b.now.commands.find((command) => command.id === id)!.run())
      run('hand.new')
      expect(passingLine()).toBe(switchedOffLine('sounds', MAIN))
      run('panel.export')
      expect(passingLine()).toBe(switchedOffLine('export', MAIN))
      run('session.save')
      expect(passingLine()).toBe(switchedOffLine('session', MAIN))
      expect(b.did).toEqual([])
      // One that is this station's own to do is done.
      run('scheme.night')
      expect(b.did).toEqual(['scheme'])
    })

    describe('in focus mode', () => {
      beforeEach(() => {
        Object.assign(HTMLElement.prototype, {
          setPointerCapture: () => {},
          releasePointerCapture: () => {},
          hasPointerCapture: () => false,
        })
        vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
        vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(480)
      })

      it('has New switched off: a press says its line over the bar, and makes nothing', async () => {
        const { b } = await remoteOf({ focus: true })
        const cell = screen.getByTestId('hand-new')
        expect(cell.getAttribute('aria-disabled')).toBe('true')
        // It still takes the press: the info view is put away here, so the bar is where it says why.
        expect((cell as HTMLButtonElement).disabled).toBe(false)
        expect(infoOf('hand-new')).toEqual({ title: 'New', text: switchedOffInfo('new', MAIN) })
        expect(screen.queryByTestId('focus-say')).toBeNull()
        fireEvent.click(cell)
        expect(screen.getByTestId('focus-say').textContent).toBe(switchedOffLine('new', MAIN))
        expect(b.did).toEqual([])
        expect(undescribedControls(document.body)).toEqual([])
      })

      it('has a sketch with words switched off: Make says its line over the bar, and one without words is the hand\'s', async () => {
        const { b } = await remoteOf({ focus: true })
        const words = screen.getByTestId('sketch-words') as HTMLInputElement
        expect(words.placeholder).toBe(switchedOffLine('sketch', MAIN))
        expect(infoText('sketch-words')).toContain(switchedOffInfo('sketch', MAIN))
        fireEvent.change(words, { target: { value: 'a distant bell' } })
        fireEvent.click(screen.getByTestId('sketch-make'))
        expect(screen.getByTestId('focus-say').textContent).toBe(switchedOffLine('sketch', MAIN))
        expect(b.did).toEqual([])
        fireEvent.change(words, { target: { value: '' } })
        fireEvent.click(screen.getByTestId('sketch-make'))
        expect(b.did).toEqual(['hand fills sketch-1'])
      })

      it('makes a sound for New and for a sketch with words on a station that plays', async () => {
        const { b } = await beside({ focus: true })
        fireEvent.click(screen.getByTestId('station-offer-play'))
        await settle()
        expect(screen.getByTestId('hand-new').hasAttribute('aria-disabled')).toBe(false)
        fireEvent.click(screen.getByTestId('hand-new'))
        const words = screen.getByTestId('sketch-words') as HTMLInputElement
        expect(words.placeholder).toBe(HAND_ANSWERS.placeholder)
        fireEvent.change(words, { target: { value: 'a distant bell' } })
        fireEvent.click(screen.getByTestId('sketch-make'))
        expect(b.did).toEqual(['new', 'makes sketch-1: a distant bell'])
        expect(screen.queryByTestId('focus-say')).toBeNull()
      })
    })
  })

  describe('Find', () => {
    const first = (page: OpenPage, query: string) => {
      const [found] = searchPalette(query, page.now.commands, palettePlaces())
      return found?.kind === 'command' ? found.command : null
    }

    it('lists Control mode first for "control mode" and Play here first for "play here", with no key for either', async () => {
      const { b } = await beside()
      expect(first(b, 'control mode')).toMatchObject({
        id: 'station.control',
        title: STATION_COMMANDS.control.title,
        group: STATION_COMMANDS.group,
        words: STATION_COMMANDS.control.words,
      })
      expect(first(b, 'play here')).toMatchObject({
        id: 'station.play',
        title: STATION_COMMANDS.play.title,
        group: STATION_COMMANDS.group,
        words: STATION_COMMANDS.play.words,
      })
      expect(first(b, 'control mode')!.keys).toBeUndefined()
      expect(first(b, 'play here')!.keys).toBeUndefined()
    })

    it('goes into control mode and back to playing here from its two commands', async () => {
      const { b } = await beside()
      act(() => void first(b, 'control mode')!.run())
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('control')
      act(() => void first(b, 'play here')!.run())
      await settle()
      expect(b.now.station.snapshot).toMatchObject({ role: 'alone', follows: false })
      expect(b.local.getItem(STATION_CHOICE_KEY)).toBe('play')
    })

    it('says which station is older when Control mode is refused for another compatibility number', async () => {
      otherStation('a', MAIN, { compat: 99 })
      await decided()
      const b = open({ id: 'b' })
      await decided()
      const { self, main } = b.now.station.snapshot!
      act(() => void first(b, 'control mode')!.run())
      await settle()
      expect(passingLine()).toBe(controlRefusedLine('older-build', { older: 'this', self, other: main! }))
      expect(role(b)).toBe('alone')
    })
  })
})

describe('the panes of a remote', () => {
  const infoText = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)?.text ?? ''

  /** The settings panel's Audio rows as a page hands them, with nothing chosen. */
  const AUDIO: AudioSettings = {
    output: {
      supported: true,
      devices: [{ id: 'speakers', label: 'Speakers' }],
      systemLabel: 'Speakers',
      deviceId: null,
      deviceLabel: null,
      missing: false,
      activeLabel: 'Speakers',
      namesHidden: false,
      resampledFromHz: null,
      error: null,
      onDeviceChange: () => {},
      onShowNames: () => {},
    },
    input: { devices: [{ id: 'mic', label: 'Microphone' }], deviceId: null, onDeviceChange: () => {} },
    buffer: 'min',
    runningBuffer: 'min',
    onBufferChange: () => {},
    latency: null,
    onRestart: () => {},
  }

  /** Panes that work the audio engine, as they stand on a page that has none. */
  function panes(remote: boolean) {
    const drawn = (
      <>
        <Transport
          transport="stopped"
          playhead={createPlayheadStore(0)}
          loopEnabled
          onTransportChange={() => {}}
          onLoopEnabledChange={() => {}}
          recording="idle"
          onRecordToggle={() => {}}
          keep={{ state: 'idle', source: 'keys', heldSec: createValueStore(0) }}
          onKeep={() => {}}
          onKeepSourceChange={() => {}}
        />
        <SwitchedOffLine what="chain" />
        <ReverbControls enabled={false} settings={DEFAULT_REVERB_SETTINGS} onChange={() => {}} />
        <MasterControls enabled={false} settings={DEFAULT_REVERB_SETTINGS} onChange={() => {}} />
        <InstrumentBlock device={null} registry={null} choices={[]} name="Felt piano" loadingId={null} onInstrumentChange={() => {}} />
        <AudioRows audio={AUDIO} />
      </>
    )
    return render(remote ? <SwitchedOffContext value={{ main: MAIN }}>{drawn}</SwitchedOffContext> : drawn)
  }

  it('say where each is worked: recording, Keep, the chain and its instrument, the master and the audio settings', () => {
    panes(true)
    const record = screen.getByTestId('transport-record') as HTMLButtonElement
    expect(record.disabled).toBe(true)
    expect(record.title).toBe(switchedOffLine('recording', MAIN))
    expect(infoText('transport-record')).toBe(switchedOffInfo('recording', MAIN))
    const keep = screen.getByTestId('transport-keep') as HTMLButtonElement
    expect(keep.disabled).toBe(true)
    expect(keep.title).toBe(switchedOffLine('keep', MAIN))
    expect(infoText('transport-keep')).toBe(switchedOffInfo('keep', MAIN))

    expect(screen.getByTestId('switched-off-chain').textContent).toBe(switchedOffLine('chain', MAIN))
    expect(infoOf('switched-off-chain')).toEqual({ title: 'Switched off', text: switchedOffInfo('chain', MAIN) })
    expect(infoText('reverb-mix')).toContain(switchedOffInfo('chain', MAIN))
    expect(infoText('master-gain')).toContain(switchedOffInfo('mixer', MAIN))
    expect(infoText('preset-next')).toBe(switchedOffInfo('chain', MAIN))

    const status = screen.getByTestId('audio-status')
    expect(status.textContent).toBe(switchedOffLine('audio', MAIN))
    expect(infoOf('audio-status')).toEqual({ title: 'Switched off', text: switchedOffInfo('audio', MAIN) })
    expect((screen.getByTestId('audio-output-select') as HTMLSelectElement).disabled).toBe(true)
    expect((screen.getByTestId('audio-input-select') as HTMLSelectElement).disabled).toBe(true)
    expect((screen.getByTestId('audio-buffer-min') as HTMLButtonElement).disabled).toBe(true)

    for (const id of ['transport-record', 'reverb-mix', 'master-gain', 'preset-next']) {
      expect(infoText(id), id).not.toContain('once audio has started')
      expect(infoText(id), id).not.toContain('Sound is off')
    }
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('say what they said before audio on a station that plays', () => {
    panes(false)
    expect((screen.getByTestId('transport-record') as HTMLButtonElement).title).not.toBe(switchedOffLine('recording', MAIN))
    expect(infoText('transport-record')).toContain('Waits for the audio engine')
    expect(infoText('transport-keep')).toContain('It listens once the sound is on')
    expect(screen.queryByTestId('switched-off-chain')).toBeNull()
    expect(infoText('reverb-mix')).toContain('Works once audio has started.')
    expect(infoText('master-gain')).toContain('Works once audio has started.')
    expect(infoText('preset-next')).toContain('Sound is off')
    expect(screen.getByTestId('audio-status').textContent).toBe('Audio has not started.')
    expect((screen.getByTestId('audio-input-select') as HTMLSelectElement).disabled).toBe(false)
    expect((screen.getByTestId('audio-buffer-min') as HTMLButtonElement).disabled).toBe(false)
  })
})
