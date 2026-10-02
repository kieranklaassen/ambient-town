import { useState } from "react";

import type { SoundKind } from "@kieranklaassen/live-mix";
import { SOUND_KIND_LABELS, SoundIcon } from "@kieranklaassen/live-mix/react";

import { CHANCE_CHOICES, chanceChoice } from "@/audio/passes";
import type { Realign } from "@/audio/realign";
import { shortcutLabel } from "./keymap";
import {
  PAINT_TOOLS,
  fadeFieldValue,
  levelFieldValue,
  type PaintTool,
} from "./paint-tools";
import { proposedLabel } from "./proposals";
import RealignField, { type RealignLane } from "./realign-field";
import { AGE_FADE_DB_PER_ROW, AGE_ROWS, type AgeRows } from "./stroke-age";
import {
  MAX_STROKE_ROWS,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  type SampleRegion,
} from "./timeline-model";

interface PaintToolbarProps {
  tool: PaintTool;
  onToolChange: (tool: PaintTool) => void;
  /** One line on what the tool does, or on the part of a stroke under the pointer. */
  hint: string;
  /** The hint is about what the pointer is over: it changes too often to be read out. */
  hintIsHover: boolean;
  /** The brush: the sample the paint tool lays down. */
  brushName: string | null;
  brushColour: number | null;
  brushKind: SoundKind | null;
  brushRows: number;
  onBrushRowsChange: (rows: number) => void;
  selected: SampleRegion | null;
  onMuteSelected: () => void;
  onReverseSelected: () => void;
  onDuplicateSelected: () => void;
  onDeleteSelected: () => void;
  onClearAutomation: () => void;
  /** Fade lengths of the selected stroke, in seconds. */
  onFadeInSelected: (sec: number) => void;
  onFadeOutSelected: (sec: number) => void;
  /** How often the selected stroke sounds: its chance per pass, 0 to 1. */
  onChanceSelected: (chance: number) => void;
  /** The selected stroke's own level, in dB. */
  onLevelSelected: (gainDb: number) => void;
  /** Switches to the automate tool with the stroke still selected. */
  onAutomateSelected: () => void;
  /** How much a stroke's height on the field does to its sound, 0..1. */
  depth: number;
  onDepthChange: (depth: number) => void;
  /** How many rows a stroke left alone sinks each time the loop comes round; 0 keeps them. */
  age: AgeRows;
  onAgeChange: (rows: AgeRows) => void;
  /**
   * How long before the piece comes round to the same place, with what its
   * readout shows; left out, the bar has no realign.
   */
  realign?: {
    value: Realign;
    onChange: (realign: Realign) => void;
    loopEnabled: boolean;
    /** How long until every sound is at its start together again, in seconds. */
    meetsInSec: number;
    /** The sounds whose lanes have a length of their own. */
    lanes: readonly RealignLane[];
  };
  /** Whether the bottom bar shows the mix; the Mix cell switches it with the chain. */
  mixShown: boolean;
  onMixShownChange: (shown: boolean) => void;
  /** How many strokes an agent has proposed and the person has not answered. */
  proposed: number;
  onKeepProposed: () => void;
  onDropProposed: () => void;
}

const SIZES = Array.from({ length: MAX_STROKE_ROWS }, (_, index) => index + 1);
/** What one press of a fade field's arrows adds, in seconds. */
const FADE_STEP_SEC = 0.5;

interface FadeFieldProps {
  label: string;
  valueSec: number;
  maxSec: number;
  onChange: (sec: number) => void;
  testId: string;
}

/** A fade length in seconds: a label and a number that share one cell. */
function FadeField({
  label,
  valueSec,
  maxSec,
  onChange,
  testId,
}: FadeFieldProps) {
  // What is being typed, so "1." is not rewritten to "1" under the caret.
  const [draft, setDraft] = useState<string | null>(null);
  return (
    <label
      className="flex shrink-0 items-center border-r border-al-border pl-1 text-al-muted"
      title={`${label} length of the selected stroke, in seconds`}
    >
      <span className="pr-1 whitespace-nowrap">{label}</span>
      <input
        type="number"
        min={0}
        max={fadeFieldValue(maxSec)}
        step={FADE_STEP_SEC}
        value={draft ?? fadeFieldValue(valueSec)}
        onChange={(event) => {
          const sec = event.target.valueAsNumber;
          const kept = Number.isFinite(sec)
            ? Math.min(Math.max(sec, 0), maxSec)
            : sec;
          // A value past the room the stroke has is shown as what the stroke took.
          setDraft(
            kept === sec || !Number.isFinite(sec) ? event.target.value : null,
          );
          if (Number.isFinite(kept)) onChange(kept);
        }}
        onBlur={() => setDraft(null)}
        // No spinner: it would take half the cell. The arrow keys still step.
        className="al-field w-9 [appearance:textfield] px-1 font-mono text-[10px] [&::-webkit-inner-spin-button]:appearance-none"
        data-testid={testId}
      />
    </label>
  );
}

/** What one press of the level field's arrows adds, in dB. */
const LEVEL_STEP_DB = 1;

interface LevelFieldProps {
  gainDb: number;
  onChange: (gainDb: number) => void;
}

/** The selected stroke's own level in dB: what the line across it is dragged to. */
function LevelField({ gainDb, onChange }: LevelFieldProps) {
  // What is being typed, so "-" on the way to "-6" is not rewritten under the caret.
  const [draft, setDraft] = useState<string | null>(null);
  return (
    <label
      className="flex shrink-0 items-center border-r border-al-border pl-1 text-al-muted"
      title={`Level of the selected stroke, in dB, ${STROKE_GAIN_MIN_DB} to +${STROKE_GAIN_MAX_DB}: the line across it. The mixer sets the level of the whole sound.`}
    >
      <span className="pr-1 whitespace-nowrap">Level</span>
      <input
        type="number"
        min={STROKE_GAIN_MIN_DB}
        max={STROKE_GAIN_MAX_DB}
        step={LEVEL_STEP_DB}
        value={draft ?? levelFieldValue(gainDb)}
        onChange={(event) => {
          const db = event.target.valueAsNumber;
          const kept = Number.isFinite(db)
            ? Math.min(Math.max(db, STROKE_GAIN_MIN_DB), STROKE_GAIN_MAX_DB)
            : db;
          // A value past the range is shown as what the stroke took.
          setDraft(
            kept === db || !Number.isFinite(db) ? event.target.value : null,
          );
          if (Number.isFinite(kept)) onChange(kept);
        }}
        onBlur={() => setDraft(null)}
        className="al-field w-10 [appearance:textfield] px-1 font-mono text-[10px] [&::-webkit-inner-spin-button]:appearance-none"
        data-testid="level-field"
      />
    </label>
  );
}

/** What one press of the depth field's arrows adds, in percent. */
const DEPTH_STEP = 10;

interface ChanceFieldProps {
  chance: number;
  onChange: (chance: number) => void;
}

/** How often the selected stroke sounds: on every pass of the loop, or on a share of them. */
function ChanceField({ chance, onChange }: ChanceFieldProps) {
  const choice = chanceChoice(chance);
  return (
    <label
      className="flex shrink-0 items-center border-r border-al-border pl-1 text-al-muted"
      title="How often the selected stroke sounds: on every pass of the loop, or on a share of them. Which passes is drawn from the piece's seed, so it is the same every time; a stroke is drawn faint on a pass it sits out."
    >
      <span className="pr-1 whitespace-nowrap">Sounds</span>
      <select
        value={String(choice.value)}
        onChange={(event) => onChange(Number(event.target.value))}
        className="al-field"
        aria-label="How often the selected stroke sounds"
        data-testid="stroke-chance"
      >
        {CHANCE_CHOICES.map(({ value, label }) => (
          <option key={label} value={String(value)}>
            {label}
          </option>
        ))}
      </select>
    </label>
  );
}

interface DepthFieldProps {
  depth: number;
  onChange: (depth: number) => void;
}

/** How much the field's depth does, in percent: 100 is all of it, 0 a flat field. */
function DepthField({ depth, onChange }: DepthFieldProps) {
  // What is being typed, so clearing the field to type a new number is not rewritten under the caret.
  const [draft, setDraft] = useState<string | null>(null);
  return (
    <label
      className="flex shrink-0 items-center border-l border-al-border pl-1 text-al-muted"
      title="How much a stroke's height on the field does to its sound, in percent. Lower strokes play quieter, duller, off to a side and further into the room. 0 makes every row sound the same."
    >
      <span className="pr-1 whitespace-nowrap">Depth</span>
      <input
        type="number"
        min={0}
        max={100}
        step={DEPTH_STEP}
        value={draft ?? String(Math.round(depth * 100))}
        onChange={(event) => {
          const percent = event.target.valueAsNumber;
          const kept = Number.isFinite(percent)
            ? Math.min(Math.max(percent, 0), 100)
            : percent;
          setDraft(
            kept === percent || !Number.isFinite(percent)
              ? event.target.value
              : null,
          );
          if (Number.isFinite(kept)) onChange(kept / 100);
        }}
        onBlur={() => setDraft(null)}
        className="al-field w-9 [appearance:textfield] px-1 font-mono text-[10px] [&::-webkit-inner-spin-button]:appearance-none"
        data-testid="depth-field"
      />
    </label>
  );
}

interface AgeFieldProps {
  age: AgeRows;
  onChange: (rows: AgeRows) => void;
}

/** How fast strokes left alone sink through the room: rows each time the loop comes round, or Keep. */
function AgeField({ age, onChange }: AgeFieldProps) {
  return (
    <div
      className="flex shrink-0 items-stretch border-l border-al-border text-al-muted"
      role="radiogroup"
      aria-label="Age"
      title={`Strokes age: each time the loop comes round, a stroke that was not painted or changed since sinks this many rows back through the room, and at the back wall it fades (${AGE_FADE_DB_PER_ROW} dB a row) until it is gone. Keep leaves every stroke where it was put.`}
      data-testid="age-field"
      data-age={age}
    >
      <span className="flex items-center border-r border-al-border px-1 whitespace-nowrap">
        Age
      </span>
      {AGE_ROWS.map((rows, index) => (
        <button
          key={rows}
          type="button"
          role="radio"
          aria-checked={age === rows}
          aria-label={
            rows === 0
              ? "Keep"
              : `${rows} ${rows === 1 ? "row" : "rows"} a pass`
          }
          onClick={() => onChange(rows)}
          className={`al-cell ${rows === 0 ? "w-10" : "w-5 font-mono text-[10px]"} ${age === rows ? "al-cell--on" : ""} ${index === AGE_ROWS.length - 1 ? "border-r-0" : ""}`}
          data-testid={`age-${rows}`}
        >
          {rows === 0 ? "Keep" : rows}
        </button>
      ))}
    </div>
  );
}

/** One row above the ruler: the tools, the brush and its size, what can be done to the selection, and the field's depth, age and realign. */
export default function PaintToolbar({
  tool,
  onToolChange,
  brushName,
  brushColour,
  brushKind,
  brushRows,
  onBrushRowsChange,
  selected,
  onMuteSelected,
  onReverseSelected,
  onDuplicateSelected,
  onDeleteSelected,
  onClearAutomation,
  onFadeInSelected,
  onFadeOutSelected,
  onChanceSelected,
  onLevelSelected,
  onAutomateSelected,
  depth,
  onDepthChange,
  age,
  onAgeChange,
  realign,
  mixShown,
  onMixShownChange,
  proposed,
  onKeepProposed,
  onDropProposed,
  hint,
  hintIsHover,
}: PaintToolbarProps) {
  return (
    <div className="shrink-0 text-[11px]" data-testid="paint-toolbar">
      {/* Two rows, so nothing is pushed off the end when the field is narrow: the tools, then the picked stroke. */}
      <div className="al-bar flex h-5 items-stretch border-b border-al-border bg-al-panel">
        <div className="flex" role="radiogroup" aria-label="Tool">
          {PAINT_TOOLS.map((entry) => (
            <button
              key={entry.tool}
              type="button"
              role="radio"
              aria-checked={tool === entry.tool}
              title={`${entry.hint} (${entry.liveKey ? `${entry.key}, or ${entry.liveKey}` : entry.key})`}
              onClick={() => onToolChange(entry.tool)}
              className={`al-cell w-[60px] ${tool === entry.tool ? "al-cell--on" : ""}`}
              data-testid={`tool-${entry.tool}`}
            >
              {entry.label}
            </button>
          ))}
        </div>
        <div
          className="flex min-w-0 items-center gap-1.5 border-r border-al-border px-1.5"
          data-testid="brush-readout"
        >
          {brushName ? (
            <>
              <span
                aria-hidden="true"
                className="size-2 shrink-0 rounded-full"
                style={{ background: `var(--lm-brush-${brushColour ?? 1})` }}
              />
              {brushKind && (
                <SoundIcon
                  kind={brushKind}
                  label={SOUND_KIND_LABELS[brushKind]}
                />
              )}
              <span className="truncate text-al-text">{brushName}</span>
            </>
          ) : (
            <span className="truncate text-al-dim">
              No brush. Pick a sample.
            </span>
          )}
        </div>
        <div className="flex" role="radiogroup" aria-label="Brush size">
          {SIZES.map((rows) => (
            <button
              key={rows}
              type="button"
              role="radio"
              aria-checked={brushRows === rows}
              title={`Brush ${rows} ${rows === 1 ? "row" : "rows"} tall`}
              onClick={() => onBrushRowsChange(rows)}
              className={`al-cell w-5 font-mono text-[10px] ${brushRows === rows ? "al-cell--on" : ""}`}
              data-testid={`brush-size-${rows}`}
            >
              {rows}
            </button>
          ))}
        </div>
        {/* Only while an agent's proposals wait on the field as ghosts. */}
        {proposed > 0 && (
          <div className="flex shrink-0" data-testid="proposals-bar">
            <span
              className="flex items-center border-r border-al-border px-1.5 whitespace-nowrap text-al-accent"
              title="Strokes an agent has proposed: the ghosts on the field. They do not sound and are not saved. Paint over one to keep it, erase it to drop it."
              role="status"
              data-testid="proposals-count"
            >
              {proposedLabel(proposed)}
            </span>
            <button
              type="button"
              onClick={onKeepProposed}
              title="Keep every proposed stroke: they become strokes, in one undo step"
              className="al-cell w-[52px]"
              data-testid="proposals-keep"
            >
              Keep all
            </button>
            <button
              type="button"
              onClick={onDropProposed}
              title="Drop every proposed stroke"
              className="al-cell w-[52px]"
              data-testid="proposals-drop"
            >
              Drop all
            </button>
          </div>
        )}
        {/* The hint takes what room is left and gives it up first when the bar is narrow. */}
        <p
          className="min-w-0 flex-1 truncate px-1.5 text-[10px] leading-5 text-al-muted"
          title={hint}
          aria-live={hintIsHover ? "off" : "polite"}
          data-testid="tool-hint"
        >
          {hint}
        </p>
        <DepthField depth={depth} onChange={onDepthChange} />
        <AgeField age={age} onChange={onAgeChange} />
        {realign && (
          <RealignField
            realign={realign.value}
            onChange={realign.onChange}
            loopEnabled={realign.loopEnabled}
            meetsInSec={realign.meetsInSec}
            lanes={realign.lanes}
          />
        )}
        <button
          type="button"
          aria-pressed={mixShown}
          title={
            mixShown
              ? "Show the bottom bar as a chain again"
              : "Show the mix in the bottom bar: a strip for every sound, the keys, the mic and the master"
          }
          onClick={() => onMixShownChange(!mixShown)}
          className={`al-cell w-10 border-l border-r-0 ${mixShown ? "al-cell--on" : ""}`}
          data-testid="mixer-toggle"
        >
          Mix
        </button>
      </div>
      <div
        className="al-bar flex h-5 items-stretch overflow-x-auto border-b border-al-border bg-al-panel"
        data-testid="stroke-bar"
      >
        {selected ? (
          <>
            <span
              className="flex w-[120px] shrink-0 items-center truncate border-r border-al-border px-1.5 text-al-text"
              title={selected.name}
              data-testid="stroke-name"
            >
              <span className="truncate">{selected.name}</span>
            </span>
            <div className="flex shrink-0" data-testid="selection-actions">
              <FadeField
                key={`in-${selected.id}`}
                label="Fade in"
                valueSec={selected.fadeInSec}
                maxSec={selected.durationSec - selected.fadeOutSec}
                onChange={onFadeInSelected}
                testId="fade-in-field"
              />
              <FadeField
                key={`out-${selected.id}`}
                label="Fade out"
                valueSec={selected.fadeOutSec}
                maxSec={selected.durationSec - selected.fadeInSec}
                onChange={onFadeOutSelected}
                testId="fade-out-field"
              />
              <LevelField
                key={`level-${selected.id}`}
                gainDb={selected.gainDb}
                onChange={onLevelSelected}
              />
              <ChanceField
                chance={selected.chance}
                onChange={onChanceSelected}
              />
              <button
                type="button"
                aria-pressed={tool === "automate"}
                onClick={onAutomateSelected}
                title="Draw the selected stroke's level with the automate tool (4)"
                className={`al-cell w-[60px] ${tool === "automate" ? "al-cell--on" : ""}`}
                data-testid="automate-stroke"
              >
                Automate
              </button>
              <button
                type="button"
                aria-pressed={selected.muted}
                onClick={onMuteSelected}
                title="Mute the selected stroke (0)"
                className={`al-cell w-10 ${selected.muted ? "al-cell--on" : ""}`}
              >
                Mute
              </button>
              <button
                type="button"
                aria-pressed={selected.reversed}
                onClick={onReverseSelected}
                title="Play the selected stroke backwards (R)"
                className={`al-cell w-[52px] ${selected.reversed ? "al-cell--on" : ""}`}
                data-testid="reverse-stroke"
              >
                Reverse
              </button>
              <button
                type="button"
                onClick={onDuplicateSelected}
                title={`Duplicate the selected stroke (${shortcutLabel("stroke.duplicate")})`}
                className="al-cell w-[60px]"
              >
                Duplicate
              </button>
              {selected.automation.length > 0 && (
                <button
                  type="button"
                  onClick={onClearAutomation}
                  title="Remove the selected stroke's automation"
                  className="al-cell w-[60px]"
                >
                  Clear auto
                </button>
              )}
              <button
                type="button"
                onClick={onDeleteSelected}
                title="Remove the selected stroke (Delete)"
                className="al-cell w-10"
              >
                Delete
              </button>
            </div>
          </>
        ) : (
          <p
            className="truncate px-1.5 text-[10px] leading-5 text-al-dim"
            data-testid="stroke-bar-empty"
          >
            No stroke picked. Click one with Select to set its fades, level and
            more.
          </p>
        )}
      </div>
    </div>
  );
}
