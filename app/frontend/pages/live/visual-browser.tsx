// The Visuals tab of the browser: the picture at its top with what it shows and what makes it larger, under it where
// else it is drawn and what it follows, and then the visuals the piece has, every style there is, or the pedals that
// lie on the picture.
//
// In piece (`visual-piece-part.tsx`) has the piece's visuals as layers, what the music does now, and the knobs of the
// one that is selected with what moves each. Styles (`visual-styles-part.tsx`) has every style and bend with a still of
// its picture: a picked one is tried, which is to say the picture shows it alone, and Add, Return or a double-click
// puts it in the piece. Pedals (`visual-pedals-part.tsx`) lists every effect of the piece: a press lays one on the
// picture as its own plate. What is listed can be dragged onto the timeline.
//
// The tab keeps nothing of the piece itself. What it shows and every edit it makes go through the control the page
// hands it (`visuals-control.ts`), and the picture is the page's own, given its place here.

import { useEffect, useRef, useState, type ReactNode } from 'react'

import { Fader, infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { visualById, visualKindName } from '@kieranklaassen/live-mix/visuals'

import { useFolds } from './browser-list'
import type { VisualLooks } from './use-visual-looks'
import { BEHIND_FIRST, BEHIND_LEAST } from './visual-behind'
import type { VisualDragPayload } from './visual-drag'
import { wornName } from './visual-looks'
import PedalsPart from './visual-pedals-part'
import PiecePart from './visual-piece-part'
import StylesPart from './visual-styles-part'
import type { VisualsControl } from './visuals-control'

export interface VisualBrowserProps {
  control: VisualsControl
  /** The looks of the styles the person saved, and the ones made by chance in this visit (`use-visual-looks.ts`). */
  looks: VisualLooks
  /** The picture, drawn by the page: the tab only gives it its place at the top. */
  picture: ReactNode
  /** The Sync view of that picture, drawn by the page while it is on: it lies under the picture. */
  sync?: ReactNode
  /** What the stroke a visual is linked to is called (its sound's name); null where that stroke is gone. */
  strokeName(strokeId: string): string | null
  /** The stroke that is selected on the field, for Link; null where none is. */
  selectedStrokeId: string | null
  /** Beats in a bar, for saying where a visual is drawn ("bar 3, 4 bars"). */
  beatsPerBar: number
  /** Told when a row starts being dragged (the payload) and when the drag ends (null). */
  onDragChange?: (dragged: VisualDragPayload | null) => void
}

/** The three parts of the tab under the picture. */
type Part = 'piece' | 'styles' | 'pedals'

const PARTS: readonly { id: Part; label: string; info: string }[] = [
  {
    id: 'piece',
    label: 'In piece',
    info: 'The visuals this piece has, with the palette and the grain that lie over all of them. Select one for its knobs, and to link it to a stroke or take it out. The picture shows the piece again.',
  },
  {
    id: 'styles',
    label: 'Styles',
    info: 'Every style there is, in its group, and the bends. A picked row is shown alone in the picture; Add puts it in the piece, and a row can be dragged onto the timeline.',
  },
  {
    id: 'pedals',
    label: 'Pedals',
    info: 'The effects of the piece, each of which can lie on the picture as its own plate, the way gear lies on a table that is filmed from above. A press lays one there; on the picture it is dragged to where it should lie.',
  },
]

/** What the picture does as it follows a performance, as the Follow cell says it. */
const FOLLOWING = 'fewer sounds in thin it out, Tone filters it as it does the mix, and Space lets its light ring on'

/**
 * The Follow cell's info: how the link stands, and while the performance moves the picture, what it does there
 * in a sentence (`pictureWords`) with the way back.
 */
export function followInfo(on: boolean, says: string | null): string {
  if (!on) return `The picture is drawn as its visuals alone make it, whatever is performed. Pressed, it follows the performance with nothing to set up: ${FOLLOWING}.`
  if (says) return `The picture follows the performance, and the dot says it is moved now. ${says}`
  return `The picture follows the performance, with nothing to set up: ${FOLLOWING}. It is on: a press draws the picture as its visuals alone make it.`
}

/** The Behind cell's info: what it does, and how long it lies there. */
function behindInfo({ on, stays }: VisualsControl['behind']): string {
  const does = 'Draws this picture behind the strokes of the field, as it would look on a screen behind them.'
  if (!on) return `${does} It is off now.`
  return `${does} It is on now, ${stays ? 'and stays when this tab is put away.' : 'for as long as this tab is open: Stay keeps it there.'} A style that is tried shows there too.`
}

export { visualWhere } from './visual-where'

/** The body of the browser's Visuals tab. */
export default function VisualBrowser({ control, looks, picture, sync, strokeName, selectedStrokeId, beatsPerBar, onDragChange }: VisualBrowserProps) {
  // A piece with nothing in it starts where something can be picked. So does a tab that comes back while a style
  // is still tried: its row is the picked one.
  const [part, setPart] = useState<Part>(() => (control.tried !== null || control.set.list.length === 0 ? 'styles' : 'piece'))
  const [filter, setFilter] = useState('')
  const [group, setGroup] = useState<string | null>(null)
  const { folded, toggle } = useFolds()

  /** With nothing selected, the first visual is: its knobs are there rather than an empty pane. */
  function selectSome() {
    if (control.selectedId === null && control.set.list.length > 0) control.select(control.set.list[0].id)
  }
  /** Turns to a part. Leaving Styles ends the look at one style alone: the picture is the piece's again. */
  function show(next: Part) {
    if (part === 'styles' && next !== 'styles') control.setTried(null)
    if (next === 'piece') selectSome()
    setPart(next)
  }
  // The same for a tab that opens there.
  const opened = useRef({ part, selectSome })
  useEffect(() => {
    if (opened.current.part === 'piece') opened.current.selectSome()
  }, [])
  const showNow = useRef(show)
  showNow.current = show

  // A visual picked elsewhere, in the timeline or by the agent, is shown where its knobs are. Only a change of
  // what is picked turns the tab, and only once the piece has that visual: a pick may be told before its visual is.
  const selectedWas = useRef(control.selectedId)
  useEffect(() => {
    if (selectedWas.current === control.selectedId) return
    if (control.selectedId !== null && visualById(control.set, control.selectedId) === null) return
    selectedWas.current = control.selectedId
    if (control.selectedId !== null) showNow.current('piece')
  }, [control.selectedId, control.set])

  // A pedal picked on the picture, or by the agent, is shown where its knobs are.
  const pickedWas = useRef(control.pickedPedal)
  useEffect(() => {
    if (pickedWas.current === control.pickedPedal) return
    pickedWas.current = control.pickedPedal
    if (control.pickedPedal !== null) showNow.current('pedals')
  }, [control.pickedPedal])

  // Put away with a style still being tried: the try ends with the tab, so nothing goes on listening for it.
  const endTry = useRef(control.setTried)
  endTry.current = control.setTried
  useEffect(() => () => endTry.current(null), [])

  const { tried, behind } = control
  const triedIn = tried && wornName({ preset: tried.preset ?? null, look: tried.look ?? null })
  const triedName = tried && (triedIn === null ? visualKindName(tried.kind) : `${visualKindName(tried.kind)}: ${triedIn}`)
  const counts = { piece: control.set.list.length, pedals: control.laid.length }
  return (
    <div className="al-vbrowser flex min-h-0 flex-1 flex-col" data-testid="visual-browser" data-part={part}>
      {!control.drawn && (
        <p
          role="status"
          className="shrink-0 border-b border-al-line px-1.5 py-0.5 text-[10px] leading-4 text-al-muted"
          data-testid="visual-not-drawn"
          {...infoProps(
            'No picture here',
            'Drawing the picture needs WebGL 2, which this browser does not have or has turned off. All else about visuals works: they are added, set and saved with the piece, and show wherever the picture can be drawn.',
          )}
        >
          This browser cannot draw the picture (it needs WebGL 2). Visuals can still be added and are kept in the piece.
        </p>
      )}
      {/* One cell that is the box's size whatever the picture asks for, so the picture fills it and never makes it taller. */}
      <div
        className="relative grid min-h-0 w-full shrink-0 grid-cols-[minmax(0,1fr)] grid-rows-[minmax(0,1fr)] overflow-hidden bg-al-sunken al-vpicture"
        data-testid="visual-picture-box"
      >
        {picture}
        <span
          className="al-vshows"
          data-testid="visual-shows"
          data-tried={tried ? '' : undefined}
          {...infoProps(
            'Picture',
            tried
              ? `The picture shows ${triedName} alone. While the piece plays it follows the piece; while it stands still, a small piece of its own, so it is seen moving. In piece, or adding it, brings the picture of the piece back.`
              : 'The picture shows the visuals of the piece as they follow the music now. While the piece stands still it shows the place of the playhead, and is dark where nothing sounds. A style picked under Styles is shown alone in their place.',
          )}
        >
          <span className="truncate">{tried ? `Trying: ${triedName}` : 'Piece'}</span>
        </span>
        <span className="al-vover">
          <button
            type="button"
            aria-pressed={control.full}
            aria-label="Full"
            title="Fill the window with it"
            onClick={() => control.setFull(!control.full)}
            className="al-vover__cell"
            data-testid="visual-full"
            {...infoProps(
              'Full',
              control.full
                ? 'The picture fills the window now. Escape or a click on the picture brings the page back.'
                : 'Makes the picture fill the window. Escape or a click on the picture brings the page back.',
            )}
          >
            <svg viewBox="0 0 12 12" width="11" height="11" fill="none" stroke="currentColor" strokeWidth="1.2" aria-hidden="true">
              <path d="M1.5 4.5v-3h3M7.5 1.5h3v3M10.5 7.5v3h-3M4.5 10.5h-3v-3" />
            </svg>
          </button>
          <button
            type="button"
            aria-pressed={control.screen}
            aria-label="Screen"
            title="Show it in a window of its own"
            onClick={() => control.openScreen()}
            className="al-vover__cell"
            data-testid="visual-screen"
            {...infoProps(
              'Screen',
              control.screen
                ? 'The picture shows in a window of its own now. A press brings that window forward; closing the window ends it. It shows the visuals of the piece, never a style that is only being tried here.'
                : `${control.screenRefused ? 'The browser did not let a window open here. ' : ''}Opens the picture in a window of its own, to put on a second screen or to share in a call. It shows the visuals of the piece as they follow the music, never a style that is only being tried here. In that window a double click or F fills the screen.`,
            )}
          >
            <svg viewBox="0 0 12 12" width="11" height="11" fill="none" stroke="currentColor" strokeWidth="1.2" aria-hidden="true">
              <path d="M1 2h10v6.5H1zM4 10.5h4" />
            </svg>
          </button>
        </span>
      </div>
      <div className="al-bar flex h-5 shrink-0 border-b border-al-line" role="group" aria-label="The picture">
        <button
          type="button"
          aria-pressed={behind.on}
          title="Draw it behind the strokes"
          onClick={() => control.setBehind({ on: !behind.on })}
          className={`al-cell min-w-0 flex-[1.2] ${behind.on ? 'al-cell--on' : ''} border-r-0`}
          data-testid="visual-behind"
          {...infoProps('Behind', behindInfo(behind))}
        >
          Behind
        </button>
        <button
          type="button"
          aria-pressed={control.sectionShown}
          onClick={() => control.setSectionShown(!control.sectionShown)}
          className={`al-cell min-w-0 flex-1 border-l border-r-0 ${control.sectionShown ? 'al-cell--on' : ''}`}
          data-testid="visual-section"
          {...infoProps(
            'Section',
            `Shows the Visuals section in the timeline, under the ruler, where visuals are drawn for a stretch of the piece. ${
              control.sectionShown ? 'It shows now: a press puts it away.' : 'It is put away now.'
            }`,
          )}
        >
          Section
        </button>
        <button
          type="button"
          aria-pressed={control.perform}
          onClick={() => control.setPerform(!control.perform)}
          className={`al-cell min-w-0 flex-1 gap-1 border-l border-r-0 ${control.perform ? 'al-cell--on' : ''}`}
          data-testid="visual-perform"
          data-performing={control.performSays ? '' : undefined}
          {...infoProps('Follow', followInfo(control.perform, control.performSays))}
        >
          {/* The dot keeps its room whether or not the picture is moved now (`al-perform-dot--kept`), so the cells before this one never move under a finger aimed at them. */}
          <span aria-hidden="true" className="al-perform-dot al-perform-dot--on al-perform-dot--kept" />
          Follow
        </button>
        <button
          type="button"
          aria-pressed={control.syncShown}
          onClick={() => control.setSyncShown(!control.syncShown)}
          className={`al-cell min-w-0 flex-1 border-l border-r-0 ${control.syncShown ? 'al-cell--on' : ''}`}
          data-testid="visual-sync"
          {...infoProps(
            'Sync',
            infoText(
              `Measures how far the picture is behind the sound on this machine while the piece plays. ${control.syncShown ? 'It is on: a press puts it away.' : 'It is off now.'}`,
              'Draws the sound, the strokes and the picture against each other and says how far apart they move. It needs sounds that come in. Shows in Full and in the Screen window too.',
            ),
          )}
        >
          Sync
        </button>
      </div>
      {behind.on && (
        <div className="al-vbehind" role="group" aria-label="Behind the strokes" data-testid="visual-behind-row">
          <span className="al-vbehind__name">Strength</span>
          <span className="al-vbehind__fader">
            <Fader
              label="Strength"
              value={Math.round(behind.strength * 100)}
              defaultValue={Math.round(BEHIND_FIRST * 100)}
              min={Math.round(BEHIND_LEAST * 100)}
              max={100}
              step={1}
              unit="%"
              orientation="horizontal"
              wheel={false}
              hideLabel
              hideValue
              info="How strong the picture is behind the strokes. Faint, the strokes are read with no effort; at full it is the picture itself."
              onChange={(value) => control.setBehind({ strength: value / 100 })}
              data-testid="visual-behind-strength"
            />
          </span>
          <span className="al-vbehind__value">{`${Math.round(behind.strength * 100)} %`}</span>
          <button
            type="button"
            aria-pressed={behind.stays}
            title="Keep it behind the strokes when this tab is put away"
            onClick={() => control.setBehind({ stays: !behind.stays })}
            className={`al-cell w-12 shrink-0 border-l border-r-0 ${behind.stays ? 'al-cell--on' : ''}`}
            data-testid="visual-behind-stays"
            {...infoProps(
              'Stay',
              behind.stays
                ? 'The picture stays behind the strokes when this tab is put away. A press makes it a preview: there while the tab is open.'
                : 'Keeps the picture behind the strokes when this tab is put away. Until then it is a preview, there while the tab is open.',
            )}
          >
            Stay
          </button>
        </div>
      )}
      {control.syncShown && sync}
      <div className="al-bar flex h-5 shrink-0 border-b border-al-rule" role="tablist" aria-label="Visuals">
        {PARTS.map(({ id, label, info }, index) => (
          <button
            key={id}
            type="button"
            role="tab"
            aria-selected={part === id}
            onClick={() => show(id)}
            className={`al-cell flex-1 ${part === id ? 'al-cell--on' : ''} ${index === PARTS.length - 1 ? 'border-r-0' : ''}`}
            data-testid={`visual-part-${id}`}
            {...infoProps(label, info)}
          >
            {label}
            {id !== 'styles' && counts[id] > 0 && <span className="al-vcount">{counts[id]}</span>}
          </button>
        ))}
      </div>
      {part === 'piece' ? (
        <PiecePart control={control} looks={looks} strokeName={strokeName} selectedStrokeId={selectedStrokeId} beatsPerBar={beatsPerBar} onDragChange={onDragChange} />
      ) : part === 'pedals' ? (
        <PedalsPart control={control} />
      ) : (
        <StylesPart
          control={control}
          looks={looks}
          filter={filter}
          onFilterChange={setFilter}
          group={group}
          onGroup={setGroup}
          folded={folded}
          onFold={toggle}
          onAdded={() => setPart('piece')}
          onDragChange={onDragChange}
        />
      )}
    </div>
  )
}
