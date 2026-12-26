// The glass outside React: it holds the keys that are laid, reads the fingers on them, hands what they do
// to the notes, and draws. It draws only while something moves; a glass nobody touches costs nothing.

import type { FingerEvent, GlassPointer } from '@kieranklaassen/live-mix'
import type { DeviceSkin } from '@kieranklaassen/live-mix/react'

import type { FingerHands } from '@/audio/finger-hands'

import { type GlassPiece, type GlassSheet, glassSheet } from './glass-layout'
import { readLook, watchLook } from './glass-look'
import { GlassPainter } from './glass-paint'
import { takePointers } from './glass-pointers'
import { type GlassPrefs, pressesByMoving } from './glass-prefs'
import { GlassTouch } from './glass-touch'

/** The screen is drawn no finer than this: past it nothing more is seen, and every frame costs more. */
const RATIO_MAX = 2

export interface GlassStageOptions {
  hands: Pick<FingerHands, 'play' | 'cut'>
  onFelt: () => void
  /** The keys were laid: how many rows there are, and how many there is room for. */
  onLaid: (sheet: GlassSheet) => void
}

export interface GlassSetting {
  prefs: GlassPrefs
  piece: GlassPiece
  skin: Pick<DeviceSkin, 'plate' | 'accent'> | null
}

const sameKeys = (a: GlassSetting | null, b: GlassSetting) =>
  a !== null &&
  a.prefs.layout === b.prefs.layout &&
  a.prefs.octave === b.prefs.octave &&
  a.prefs.rows === b.prefs.rows &&
  a.prefs.settle === b.prefs.settle &&
  a.piece.kit === b.piece.kit &&
  a.piece.low === b.piece.low &&
  a.piece.locked === b.piece.locked &&
  a.piece.scale.root === b.piece.scale.root &&
  a.piece.scale.scale === b.piece.scale.scale

export class GlassStage {
  private readonly painter: GlassPainter
  private readonly stops: (() => void)[]
  private setting: GlassSetting | null = null
  private sheet: GlassSheet | null = null
  private touch: GlassTouch | null = null
  private width = 0
  private height = 0
  private frame: number | null = null

  constructor(
    private readonly glass: HTMLElement,
    private readonly canvas: HTMLCanvasElement,
    private readonly options: GlassStageOptions,
  ) {
    this.painter = new GlassPainter(canvas)
    const sized = typeof ResizeObserver === 'function' ? new ResizeObserver(() => this.measure()) : null
    sized?.observe(glass)
    this.stops = [
      () => sized?.disconnect(),
      watchLook(glass, () => this.lay(false)),
      takePointers(glass, {
        down: (pointer) => this.play(this.touch?.down(pointer)),
        move: (pointer: GlassPointer) => this.play(this.touch?.move(pointer)),
        up: (id) => this.play(this.touch?.up(id)),
        cancel: (id) => this.play(this.touch?.cancel(id)),
        release: () => this.letGo(),
      }),
    ]
  }

  /** What the glass is set to. Fingers on it are lifted where the keys under them change. */
  set(setting: GlassSetting): void {
    const same = sameKeys(this.setting, setting)
    const lit = this.setting?.skin === setting.skin
    this.setting = setting
    if (this.width === 0) this.measure()
    else if (!same) this.lay(true)
    else if (!lit) this.lay(false)
  }

  /** The notes the latch holds: their keys stay lit. */
  stand(notes: readonly number[]): void {
    this.painter.stand(notes)
    this.wake()
  }

  dispose(): void {
    this.letGo()
    for (const stop of this.stops) stop()
    if (this.frame !== null) cancelAnimationFrame(this.frame)
    this.frame = null
  }

  private measure(): void {
    const { clientWidth, clientHeight } = this.glass
    if (clientWidth === this.width && clientHeight === this.height) return
    this.width = clientWidth
    this.height = clientHeight
    this.lay(true)
  }

  private lay(keysToo: boolean): void {
    const { setting, width, height } = this
    if (!setting || width === 0 || height === 0) return
    if (keysToo || !this.sheet) {
      this.letGo()
      this.sheet = glassSheet({ width, height }, setting.prefs, setting.piece)
      this.touch = new GlassTouch({
        keys: this.sheet.keys,
        width,
        height,
        settle: setting.prefs.settle,
        byMoving: () => pressesByMoving(this.setting?.prefs ?? setting.prefs),
        onFelt: this.options.onFelt,
      })
      this.options.onLaid(this.sheet)
    }
    const ratio = Math.min(RATIO_MAX, window.devicePixelRatio || 1)
    // What the canvas has over the glass is where the light goes past its edge.
    const spill = Math.max(0, this.canvas.clientHeight - height)
    this.painter.lay(this.sheet, { width, height, spill, ratio }, readLook(this.glass, this.canvas, setting.skin))
    this.wake()
  }

  private play(events: FingerEvent[] | undefined): void {
    if (!events || events.length === 0) return
    this.options.hands.play(events)
    this.wake()
  }

  private letGo(): void {
    this.touch?.release()
    this.options.hands.cut()
    this.wake()
  }

  private wake(): void {
    this.frame ??= requestAnimationFrame(this.draw)
  }

  private readonly draw = (timeMs: number): void => {
    this.frame = null
    const { touch } = this
    const settled = touch?.tick(timeMs)
    if (settled && settled.length > 0) this.options.hands.play(settled)
    if (this.painter.draw(touch?.held ?? [], timeMs)) this.wake()
  }
}
