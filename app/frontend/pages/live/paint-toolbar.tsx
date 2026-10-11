import {
  useEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from "react";

import type { SoundKind } from "@kieranklaassen/live-mix";
import type { VariationKind } from "@kieranklaassen/live-mix/dsp";
import {
  SOUND_KIND_LABELS,
  SoundIcon,
  infoProps,
  infoText,
} from "@kieranklaassen/live-mix/react";

import {
  VARY_KINDS,
  VARY_STEP,
  clampVaryAmount,
  type VaryAmounts,
} from "@/audio/factory-sounds";
import { CHANCE_CHOICES, chanceChoice } from "@/audio/passes";
import type { Realign } from "@/audio/realign";
import {
  CLEAN_VIBE,
  VIBES,
  vibeOf,
  type Vibe,
  type VibeSetting,
} from "@/audio/vibes";
import { BarGroup, Choice, Dropdown, Figure, Hint } from "@/kit";
import { familyHueClass } from "./family-hue";
import { keyLine, keysLine } from "./info-keys";
import LengthField from "./length-field";
import { shortcutLabel } from "./keymap";
import { NUMBER_DRAG_INFO } from "./number-drag";
import { DEPTH_LEVEL_DB } from "./paint-depth";
import {
  PAINT_TOOLS,
  TOOL_HINTS,
  fadeFieldValue,
  levelFieldValue,
  toolHint,
  type PaintTool,
} from "./paint-tools";
import { penWatch } from "./pen-input";
import type { PlayheadStore } from "./playhead-store";
import { proposedLabel } from "./proposals";
import RealignField, { type RealignLane } from "./realign-field";
import { gainTag } from "./timeline-clip";
import { AGE_FADE_DB_PER_ROW, AGE_ROWS, type AgeRows } from "./stroke-age";
import {
  MAX_STROKE_ROWS,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  type SampleRegion,
} from "./timeline-model";
import { useSwitchedOff } from "./use-station-notes";

interface PaintToolbarProps {
  tool: PaintTool;
  onToolChange: (tool: PaintTool) => void;
  /** The brush: the sample the paint tool lays down. */
  brushName: string | null;
  brushColour: number | null;
  brushKind: SoundKind | null;
  /** The brush's sample, by which a factory bass, drum loop or glitch loop wears its family's colour; left out, the kind's. */
  brushSampleId?: number | null;
  brushRows: number;
  onBrushRowsChange: (rows: number) => void;
  selected: SampleRegion | null;
  /** How many strokes are selected, `selected` (the one picked last) among them; left out, that one alone. */
  selectedCount?: number;
  onMuteSelected: () => void;
  onReverseSelected: () => void;
  onDuplicateSelected: () => void;
  /** Opens the selected stroke's sound in Clean; left out, the bar has no such cell. */
  onCleanSelected?: () => void;
  onDeleteSelected: () => void;
  onClearAutomation: () => void;
  /** Fade lengths of the selected stroke, in seconds. */
  onFadeInSelected: (sec: number) => void;
  onFadeOutSelected: (sec: number) => void;
  /** How often the selected stroke sounds: its chance per pass, 0 to 1. */
  onChanceSelected: (chance: number) => void;
  /** The selected stroke's own level, in dB. */
  onLevelSelected: (gainDb: number) => void;
  /**
   * What undo is told of a figure typed into a field of the selected stroke:
   * everything from its first key until the field is left is one step, and
   * none at all when Escape gives it up. Left out, every key is a step.
   */
  typing?: TypedStep;
  /** Switches to the automate tool with the stroke still selected. */
  onAutomateSelected: () => void;
  /**
   * Opens the selected stroke's menu, where its chords are set
   * (`stroke-menu.tsx`), under the cell that was pressed; left out, the row
   * has no such cell.
   */
  onChordsSelected?: (cell: Element) => void;
  /** The chords the selected stroke takes in turn, in a line; null where it has none of its own. */
  selectedChords?: string | null;
  /** How much a stroke's height on the field does to its sound, 0..1. */
  depth: number;
  onDepthChange: (depth: number) => void;
  /**
   * How far each new stroke of a factory sound is from the sound as listed,
   * kind by kind in whole percent; left out, the bar has no Vary.
   */
  vary?: {
    amounts: VaryAmounts;
    onChange: (amounts: Partial<VaryAmounts>) => void;
    /**
     * Again: the selected stroke, or with none selected the strokes just
     * laid, take another variant of their sounds; left out, the bar has no
     * such cell.
     */
    onAgain?: () => void;
    /** Whether the selected stroke is of a sound that varies: a made sound, a file or a take plays as it is. */
    selectedVaries?: boolean;
  };
  /** How many rows a stroke left alone sinks each time the loop comes round; 0 keeps them. */
  age: AgeRows;
  onAgeChange: (rows: AgeRows) => void;
  /**
   * How long before the piece comes round to the same place, with what its
   * readout shows: the Repeats group; left out, the bar has none.
   */
  realign?: {
    value: Realign;
    onChange: (realign: Realign) => void;
    loopEnabled: boolean;
    /** Where the playhead is: the countdown to when every sound is at its start together again listens to it. */
    playhead: PlayheadStore;
    /** How often every sound is at its start together, in seconds. */
    meetsEverySec: number;
    /** The sounds whose lanes have a length of their own. */
    lanes: readonly RealignLane[];
  };
  /**
   * How long the piece is, typed in seconds, and the button that doubles it;
   * left out, the bar has neither. The piece keeps whole bars at its tempo.
   */
  length?: {
    bars: number;
    bpm: number;
    onChange: (bars: number) => void;
    onDuplicate: () => void;
  };
  /** The vibe of the piece: the room behind the strokes and the medium the mix is on. */
  vibe: VibeSetting;
  onVibeChange: (change: Partial<VibeSetting>) => void;
  /** How many strokes an agent has proposed and the person has not answered. */
  proposed: number;
  /**
   * How many of them start past the end of a piece made shorter since: they
   * are not on the field and Keep all leaves them waiting.
   */
  proposedPastEnd?: number;
  onKeepProposed: () => void;
  onDropProposed: () => void;
  /**
   * A small screen (a phone, upright or on its side): the tools keep one
   * row, what belongs to the whole piece folds behind Piece, and the row of
   * the selected stroke shows only while there is one.
   */
  compact?: boolean;
  /** The piece's seed, a cell among the piece's settings; left out, the bar has none (a small screen keeps it in the menu). */
  seed?: ReactNode;
  /** What is in view, at the end of the row: Follow and the zoom where there is room, and focus mode's cell on a screen with no status bar; left out, the bar has none. */
  view?: ReactNode;
  /**
   * The pencil: whether a pen has been seen this visit, and whether it paints
   * while a finger selects. Its cell shows once a pen has been seen; left
   * out, the bar has none.
   */
  pencil?: {
    seen: boolean;
    on: boolean;
    onChange: (on: boolean) => void;
  };
}

/** After a held tool has been given back, the click that follows the lift is not a pick, for this long. */
const GIVEN_BACK_MS = 500;
const HELD_TOOL_INFO =
  "Held down with a finger, the pencil has this tool until the finger lifts.";
const PENCIL_ON_INFO =
  "The pencil paints, whatever tool is picked, and pressing harder makes the stroke louder. Scratching back and forth rubs paint out. A finger moves, trims and fades strokes, and a resting palm is ignored. Turned off, the pencil and a finger both use the tool that is picked.";
const PENCIL_OFF_INFO =
  "The pencil and a finger both use the tool that is picked. Turned on, the pencil paints whatever tool is picked, a finger moves, trims and fades strokes, and a resting palm is ignored.";

/**
 * How wide a tool's cell is: as wide as its name needs, so that the five of
 * them take no more of the row than four of one width did.
 */
export function toolCellWidth(tool: PaintTool, compact: boolean): string {
  if (tool !== "automate") return "w-10";
  return compact ? "w-[52px]" : "w-[60px]";
}

const SIZES = Array.from({ length: MAX_STROKE_ROWS }, (_, index) => index + 1);
/** What one press of a fade field's arrows adds, in seconds. */
const FADE_STEP_SEC = 0.5;
/** What one step of a drag on a fade field adds, in seconds. */
const FADE_DRAG_STEP_SEC = 0.1;

/**
 * What is being typed in a number field, kept until the field is left, so a
 * figure on its way ("1.", "-") is not rewritten under the caret. It is let
 * go sooner when the field's value changes to something the draft does not
 * give: an undo, or an agent's change, made while the field has the focus
 * is shown at once. `given` is the value a typed number comes to.
 */
function useTypedDraft(
  value: number,
  given: (typed: number) => number,
): [string | null, (draft: string | null) => void] {
  const [draft, setDraft] = useState<string | null>(null);
  const [seen, setSeen] = useState(value);
  if (seen !== value) {
    setSeen(value);
    const typed = draft === null || draft.trim() === "" ? NaN : Number(draft);
    const own = Number.isFinite(typed) && Math.abs(given(typed) - value) < 1e-6;
    if (draft !== null && !own) setDraft(null);
  }
  return [draft, setDraft];
}

/** What undo is told of a figure being typed: `begin` at every key, `end` when the field is left (kept) or Escape gives the figure up (not kept). */
export interface TypedStep {
  begin: () => void;
  end: (kept: boolean) => void;
}

/** What a field of the selected stroke adds to its info text about typing in it. */
const TYPED_STEP_INFO =
  "A typed value is one undo step, and Esc while typing puts back what was there.";

/**
 * One edit of a typed field is one undo step: `key` is told the field before
 * each value it hands on, and the rest goes on the field. A value handed on
 * while the field has no focus is a drag's, which is a step by itself. A field
 * taken off the page while it is typed in (its stroke let go of) hears no
 * blur, so its step is closed as it goes.
 */
function useTypedStep(typing: TypedStep | undefined) {
  const told = useRef(typing);
  told.current = typing;
  const open = useRef(false);
  useEffect(
    () => () => {
      if (open.current) told.current?.end(true);
      open.current = false;
    },
    [],
  );
  const end = (kept: boolean) => {
    if (open.current) typing?.end(kept);
    open.current = false;
  };
  return {
    key: (field: HTMLInputElement) => {
      if (!typing || field.ownerDocument.activeElement !== field) return;
      open.current = true;
      typing.begin();
    },
    onBlur: () => end(true),
    onKeyDown: (event: ReactKeyboardEvent<HTMLInputElement>) => {
      if (event.key === "Escape" && !event.nativeEvent.isComposing) end(false);
    },
  };
}

interface FadeFieldProps {
  label: string;
  valueSec: number;
  maxSec: number;
  onChange: (sec: number) => void;
  typing?: TypedStep;
  testId: string;
  /** What the fade does, for the info view. */
  info: string;
}

/** A fade length in seconds: a label and a number that share one cell. */
function FadeField({
  label,
  valueSec,
  maxSec,
  onChange,
  typing,
  testId,
  info,
}: FadeFieldProps) {
  // What is being typed, so "1." is not rewritten to "1" under the caret.
  const [draft, setDraft] = useTypedDraft(valueSec, (sec) =>
    Math.min(Math.max(sec, 0), maxSec),
  );
  const typed = useTypedStep(typing);
  return (
    <label
      className="flex shrink-0 items-center border-r border-al-border pl-1 text-al-muted"
      title={`${label} length of the selected stroke, in seconds`}
      {...infoProps(
        label,
        infoText(
          info,
          `The arrow keys step by ${FADE_STEP_SEC} s.`,
          NUMBER_DRAG_INFO,
          TYPED_STEP_INFO,
        ),
      )}
    >
      <span className="pr-1 whitespace-nowrap">{label}</span>
      <input
        type="number"
        min={0}
        max={fadeFieldValue(maxSec)}
        step={FADE_STEP_SEC}
        data-drag-step={FADE_DRAG_STEP_SEC}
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
          if (!Number.isFinite(kept)) return;
          typed.key(event.target);
          onChange(kept);
        }}
        onBlur={() => {
          setDraft(null);
          typed.onBlur();
        }}
        onKeyDown={typed.onKeyDown}
        // No spinner: it would take half the cell. The arrow keys still step.
        className="al-field w-9 [appearance:textfield] px-1 font-mono text-[10px] [&::-webkit-inner-spin-button]:appearance-none"
        data-testid={testId}
      />
    </label>
  );
}

/** What one press of the level field's arrows adds, in dB. */
const LEVEL_STEP_DB = 1;
/** What one step of a drag on the level field adds, in dB. */
const LEVEL_DRAG_STEP_DB = 0.5;

interface LevelFieldProps {
  gainDb: number;
  onChange: (gainDb: number) => void;
  typing?: TypedStep;
}

/** The selected stroke's own level in dB: what the line across it is dragged to. */
function LevelField({ gainDb, onChange, typing }: LevelFieldProps) {
  // What is being typed, so "-" on the way to "-6" is not rewritten under the caret.
  const [draft, setDraft] = useTypedDraft(gainDb, (db) =>
    Math.min(Math.max(db, STROKE_GAIN_MIN_DB), STROKE_GAIN_MAX_DB),
  );
  const typed = useTypedStep(typing);
  return (
    <label
      className="flex shrink-0 items-center border-r border-al-border pl-1 text-al-muted"
      title={`Level of the selected stroke, in dB, ${STROKE_GAIN_MIN_DB} to +${STROKE_GAIN_MAX_DB}: the line across it. The mixer sets the level of the whole sound.`}
      {...infoProps(
        "Level",
        infoText(
          `The selected stroke's own level in dB, from ${STROKE_GAIN_MIN_DB} to +${STROKE_GAIN_MAX_DB}: the line across it. At 0 it plays as its size and its place on the field make it. The mixer sets the level of the whole sound.`,
          `The arrow keys step by ${LEVEL_STEP_DB} dB.`,
          NUMBER_DRAG_INFO,
          TYPED_STEP_INFO,
        ),
      )}
    >
      <span className="pr-1 whitespace-nowrap">Level</span>
      <input
        type="number"
        min={STROKE_GAIN_MIN_DB}
        max={STROKE_GAIN_MAX_DB}
        step={LEVEL_STEP_DB}
        data-drag-step={LEVEL_DRAG_STEP_DB}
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
          if (!Number.isFinite(kept)) return;
          typed.key(event.target);
          onChange(kept);
        }}
        onBlur={() => {
          setDraft(null);
          typed.onBlur();
        }}
        onKeyDown={typed.onKeyDown}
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
        {...infoProps(
          "Sounds",
          choice.value === 1
            ? "How often the selected stroke sounds. It sounds on every pass of the loop now; set a share and it sits some passes out, drawn faint on those."
            : `How often the selected stroke sounds: ${choice.label} passes of the loop now. Which passes is drawn from the piece's seed, so it is the same every time. On a pass it sits out it is drawn faint.`,
        )}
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
  // What is being typed, so neither clearing the field to type a new number nor a figure between two steps is
  // rewritten under the caret.
  const [draft, setDraft] = useTypedDraft(
    depth,
    (percent) => Math.min(Math.max(percent, 0), 100) / 100,
  );
  return (
    <BarGroup
      ruled
      name="Depth"
      title="How much a stroke's height on the field does to its sound, in percent. Lower strokes play quieter, duller, off to a side and further into the room. 0 makes every row sound the same."
      {...infoProps(
        "Depth",
        infoText(
          `How much a stroke's height on the field does to its sound, in percent. At 100 a stroke low on the field plays up to ${-DEPTH_LEVEL_DB} dB quieter, duller, off to a side and further into the room. At 0 every row sounds the same.`,
          `The arrow keys step by ${DEPTH_STEP}.`,
          NUMBER_DRAG_INFO,
        ),
      )}
    >
      <Figure unit="%">
        <input
          type="number"
          min={0}
          max={100}
          step={DEPTH_STEP}
          data-drag-step={1}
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
          className="al-field"
          aria-label="Depth, in percent"
          data-testid="depth-field"
        />
      </Figure>
    </BarGroup>
  );
}

/** The kinds of difference a new stroke may have from its sound, as the row names them, with what the info view says of each. */
const VARY_FIELDS: Record<VariationKind, { label: string; says: string }> = {
  chords: {
    label: "Chords",
    says: "How often a new stroke plays its sound on another chord of the key, and how far away: a third at the low end, a fourth or a fifth above a third of the way, a step above two thirds. At 100, three strokes in four are on another chord. Now and then a note is played an octave away.",
  },
  speed: {
    label: "Speed",
    says: "How far a new stroke's speed is from its sound's. At 100 a phrase that ends is played anywhere from half to twice as fast, and one stroke in two of a phrase that comes round plays it at double or at half time. The stroke is as long as ever. A held chord has no speed to vary.",
  },
  pattern: {
    label: "Pattern",
    says: "How much of its phrase a new stroke leaves out or moves: rests, spread evenly through the phrase, up to two notes in five at 100, and neighbouring notes changing places. The first note and the lowest always sound. A held chord may sound without one of its upper notes.",
  },
  touch: {
    label: "Touch",
    says: "How far the hand on a new stroke is from the sound's: each note a little harder or softer, early or late, a few cents off, and a held chord taken up at another moment.",
  },
};

interface VaryFieldProps {
  kind: VariationKind;
  amount: number;
  onChange: (amount: number) => void;
}

/** How much of one kind of difference a new stroke has from its sound, in percent. */
function VaryField({ kind, amount, onChange }: VaryFieldProps) {
  // On a remote Vary is switched off: a stroke laid there takes the plain sound.
  const off = useSwitchedOff("vary");
  // What is being typed, so neither clearing the field to type a new number nor a figure between two steps is
  // rewritten under the caret.
  const [draft, setDraft] = useState<string | null>(null);
  // Shown only while it is what gives the amount: one set from elsewhere meanwhile (an agent's) is shown at once.
  const typed = draft === null || draft.trim() === "" ? NaN : Number(draft);
  const shown =
    draft !== null && (!Number.isFinite(typed) || clampVaryAmount(typed) === amount)
      ? draft
      : String(amount);
  const { label, says } = VARY_FIELDS[kind];
  return (
    <label
      className="flex shrink-0 items-center pl-1 text-al-muted"
      title={
        off
          ? off.text
          : `Vary ${label.toLowerCase()}, in percent: how far each new stroke of a factory sound is from the sound as listed`
      }
      {...infoProps(
        `Vary: ${label}`,
        off
          ? off.info
          : infoText(
              `In percent. ${says}`,
              "A stroke keeps what it was given, so the piece plays back the same every time. With all four at 0 every stroke plays its sound exactly as it is listed.",
              "Strokes already on the field stay as they are, and so do the list and its preview.",
              `The arrow keys step by ${VARY_STEP}.`,
              NUMBER_DRAG_INFO,
            ),
      )}
    >
      <span className="pr-1 whitespace-nowrap">{label}</span>
      <input
        type="number"
        min={0}
        max={100}
        step={VARY_STEP}
        data-drag-step={VARY_STEP}
        value={shown}
        disabled={off !== null}
        onChange={(event) => {
          const percent = event.target.valueAsNumber;
          // A figure within range stays as it is typed: 25 is a 2 first, and the amount is the nearest step
          // meanwhile. The field shows the amount again when it is left. Only a figure out of range is rewritten.
          setDraft(
            !Number.isFinite(percent) || (percent >= 0 && percent <= 100)
              ? event.target.value
              : null,
          );
          if (Number.isFinite(percent)) onChange(clampVaryAmount(percent));
        }}
        onBlur={() => setDraft(null)}
        className="al-field w-8 [appearance:textfield] px-1 font-mono text-[10px] [&::-webkit-inner-spin-button]:appearance-none"
        aria-label={`How far each new stroke varies from its sound in its ${label.toLowerCase()}, in percent`}
        data-testid={`vary-${kind}`}
      />
    </label>
  );
}

interface AgainCellProps {
  /** What it varies: the stroke that is selected, or the strokes just laid. */
  of: "selected" | "laid";
  /** Why it is held, where it is: the selected stroke's sound is one that does not vary. */
  held?: string;
  onPress: () => void;
  testId: string;
}

/** Again: another variant of its sound for the stroke that is selected, or for the strokes just laid. */
function AgainCell({ of, held, onPress, testId }: AgainCellProps) {
  const says =
    of === "selected"
      ? "Gives the selected stroke another variant of its sound: the sound played once more at the amounts Vary is at, with other notes where it has them. A line says what it plays now."
      : "Gives the strokes just laid another variant of their sounds, at the amounts Vary is at and with other notes where a sound has them. With a stroke selected it is that one.";
  return (
    <button
      type="button"
      onClick={onPress}
      disabled={held !== undefined}
      title={
        held ??
        `Again: another variant of its sound for ${of === "selected" ? "the selected stroke" : "the strokes just laid"} (${shortcutLabel("stroke.vary")})`
      }
      className="al-cell w-10"
      data-testid={testId}
      {...infoProps(
        "Again",
        infoText(
          held ?? says,
          held === undefined
            ? "Each press is the next variant and one undo step, so undo goes back to the one before."
            : null,
          keyLine("stroke.vary"),
        ),
      )}
    >
      Again
    </button>
  );
}

/** Why Again is held on a stroke whose sound does not vary. */
const AGAIN_HELD =
  "This stroke plays as it is: only factory sounds vary. A sound made here, a file or a recording has no recipe to play another way.";

interface VaryFieldsProps {
  amounts: VaryAmounts;
  onChange: (amounts: Partial<VaryAmounts>) => void;
  /** Again for the strokes just laid; left out, the row has no such cell. */
  onAgain?: () => void;
  /** Which side their line is on: the right beside the brush, the left among the cells folded under Piece. */
  line: "left" | "right";
}

/** How far each new stroke of a factory sound is from the sound as listed, kind by kind: at 0 in all it is the sound itself. */
function VaryFields({ amounts, onChange, onAgain, line }: VaryFieldsProps) {
  const off = useSwitchedOff("vary");
  return (
    <div
      role="group"
      aria-label="Vary: how far each new stroke is from its sound"
      // Cells of the bar that belong together: each is a cell high, as the bar's own fields are, and in a bar narrower than the four (a phone at 320) they go onto the next row one by one.
      className={`al-wrapbar__group ${line === "left" ? "border-l" : "border-r"} border-al-border pl-1 text-al-muted`}
      title={off?.text}
      data-testid="vary-field"
      data-off={off ? "" : undefined}
    >
      <span
        className="flex items-center whitespace-nowrap text-al-dim"
        data-testid="vary-label"
        {...infoProps(
          "Vary",
          off
            ? off.info
            : infoText(
                "How far each new stroke of a factory sound is from the sound as listed: its chords, its speed, its pattern and its touch, each in percent. The stroke plays the sound once more, that much differently, and keeps what it was given, so the piece plays back the same every time.",
                "With all four at 0 every stroke plays its sound exactly as it is listed. Strokes already on the field stay as they are, and so do the list and its preview.",
                "Sounds made here, files and recordings play as they are.",
              ),
        )}
      >
        Vary
      </span>
      {VARY_KINDS.map((kind) => (
        <VaryField
          key={kind}
          kind={kind}
          amount={amounts[kind]}
          onChange={(amount) => onChange({ [kind]: amount })}
        />
      ))}
      {onAgain && <AgainCell of="laid" onPress={onAgain} testId="vary-again" />}
    </div>
  );
}

/** What a brush size does, for the info view: how tall it paints and how loud a stroke that tall plays. */
function brushSizeInfo(rows: number, resizes: boolean): string {
  const gain = gainTag(rows);
  return `Sets the brush ${rows} ${rows === 1 ? "row" : "rows"} tall. Height is loudness: a stroke this tall plays ${
    gain
      ? `at ${gain} against the sample's own level`
      : "the sample at its own level"
  }.${resizes ? " The selected stroke takes this size too." : ""}`;
}

const AGE_INFO = `How fast strokes left alone sink through the room each time the loop comes round, in rows a pass. At the back wall a stroke fades (${AGE_FADE_DB_PER_ROW} dB a row) until it is gone. Never leaves every stroke where it was put.`;
/** What one press of the vibe amount's arrows adds, in percent. */
const VIBE_STEP = 10;

interface VibeFieldProps {
  vibe: VibeSetting;
  onChange: (change: Partial<VibeSetting>) => void;
}

/** What the Vibe picker says in the info view: what a vibe is, then the one that is picked. */
export function vibeInfo(vibe: Vibe): string {
  return `The sound of the whole piece: the room behind the strokes, and what the mix is put on after the reverb. ${vibe.name}: ${vibe.text}`;
}

/** The vibe of the piece: which one, and how much of it in percent. */
function VibeField({ vibe, onChange }: VibeFieldProps) {
  // What is being typed, so neither clearing the field to type a new number nor a figure between two steps is
  // rewritten under the caret.
  const [draft, setDraft] = useTypedDraft(
    vibe.amount,
    (percent) => Math.min(Math.max(percent, 0), 100) / 100,
  );
  const picked = vibeOf(vibe.id);
  const clean = picked.id === CLEAN_VIBE;
  return (
    <BarGroup ruled name="Vibe" data-testid="vibe-field" data-vibe={picked.id}>
      <Dropdown
        label="Vibe"
        value={picked.id}
        onChange={(event) => onChange({ id: event.target.value })}
        className="al-piece__vibe"
        title={`The vibe of the whole piece: the room strokes further back are sent into, and what the mix is put on after the reverb. ${picked.name}: ${picked.text}`}
        data-testid="vibe-select"
        {...infoProps("Vibe", vibeInfo(picked))}
      >
        {VIBES.map(({ id, name, text }) => (
          <option key={id} value={id} title={text}>
            {name}
          </option>
        ))}
      </Dropdown>
      <Figure
        unit="%"
        title={
          clean
            ? "How much of the vibe there is, in percent. Clean has none to turn up: pick a vibe first."
            : `How much of ${picked.name} there is, in percent. 0 is the clean piece; 100 is all of its room, wear and noise.`
        }
        {...infoProps(
          "Vibe amount",
          clean
            ? "How much of the vibe there is, in percent. Clean has none to turn up: pick a vibe first."
            : infoText(
                `How much of ${picked.name} there is, in percent. 0 is the clean piece; 100 is all of its room, wear and noise. It fades in from nothing, and is one undo step however far it is stepped.`,
                `The arrow keys step by ${VIBE_STEP}.`,
                NUMBER_DRAG_INFO,
              ),
        )}
      >
        <input
          type="number"
          min={0}
          max={100}
          step={VIBE_STEP}
          data-drag-step={1}
          disabled={clean}
          aria-label="Vibe amount"
          value={draft ?? String(Math.round(vibe.amount * 100))}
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
            if (Number.isFinite(kept)) onChange({ amount: kept / 100 });
          }}
          onBlur={() => setDraft(null)}
          className="al-field"
          data-testid="vibe-amount"
        />
      </Figure>
    </BarGroup>
  );
}

interface AgeFieldProps {
  age: AgeRows;
  onChange: (rows: AgeRows) => void;
}

/** How fast strokes left alone sink through the room: rows each time the loop comes round, or Never. */
function AgeField({ age, onChange }: AgeFieldProps) {
  return (
    <BarGroup
      ruled
      name="Age"
      title={`Strokes age: each time the loop comes round, a stroke that was not painted or changed since sinks this many rows back through the room, and at the back wall it fades (${AGE_FADE_DB_PER_ROW} dB a row) until it is gone. Never leaves every stroke where it was put.`}
      data-testid="age-field"
      data-age={age}
      {...infoProps("Age", AGE_INFO)}
    >
      <Choice
        label="How fast strokes age, in rows a pass"
        value={age}
        onChange={onChange}
        options={AGE_ROWS.map((rows) => ({
          value: rows,
          label: rows === 0 ? "Never" : rows,
          props: {
            "aria-label":
              rows === 0
                ? "Never"
                : `${rows} ${rows === 1 ? "row" : "rows"} a pass`,
            "data-testid": `age-${rows}`,
            ...infoProps(
              rows === 0 ? "Never" : `Age ${rows}`,
              infoText(
                rows === 0
                  ? "Strokes do not age: every stroke stays where it was put, however often the loop comes round."
                  : `Each time the loop comes round, a stroke not painted or changed since sinks ${rows} ${rows === 1 ? "row" : "rows"} back through the room: quieter, duller and further off. At the back wall it fades by ${AGE_FADE_DB_PER_ROW} dB a row until it is gone.`,
                rows > 0 && "The aging is part of the piece and is no undo step.",
              ),
            ),
          },
        }))}
      />
      <Hint className="al-piece__per">rows a pass</Hint>
    </BarGroup>
  );
}

/**
 * Where the row over the field turns onto its second row, in a window where
 * it has two: what is in hand starts the first, and the rest of its settings
 * the second. In a row of one it is not there.
 */
const ROW_TURN = <span className="al-toolbar__turn" aria-hidden="true" />;

/** What the row over the field shows the settings of. */
export type InHand = "piece" | "brush" | "stroke";

/**
 * What is in hand: the brush while the Paint tool is, else the picked stroke,
 * else the piece. Piece, pressed, keeps the piece's settings up over either.
 */
export function inHandOf(
  tool: PaintTool,
  hasSelection: boolean,
  piecePinned: boolean,
): InHand {
  if (piecePinned) return "piece";
  if (tool === "paint") return "brush";
  return hasSelection ? "stroke" : "piece";
}

const IN_HAND_INFO: Record<InHand, string> = {
  piece:
    "The piece is in hand: its length, how long before it repeats, its vibe, the depth of the field, how strokes age and its seed.",
  brush:
    "The brush is in hand: the sample the Paint tool lays down, how tall it paints, and how far each stroke it lays varies from its sound, in its chords, speed, pattern and touch.",
  stroke:
    "The picked stroke is in hand: its size, its fades and level, how often it sounds, mute, reverse, duplicate and delete. The Automate tool draws its level.",
};

/**
 * Above the ruler, one row: the tools, then the settings of what is in hand
 * (the piece, the brush, or the picked stroke), and at its end what of the
 * piece is in view. Over a field too narrow for the picked stroke's settings
 * in one row it is two rows tall whatever is in hand (`ROW_TURN`), so the
 * field does not move when a stroke is picked. On a small screen the piece
 * folds behind Piece and the picked stroke has a row of its own, which keeps
 * its place while no stroke is picked.
 */
export default function PaintToolbar({
  tool,
  onToolChange,
  brushName,
  brushColour,
  brushKind,
  brushSampleId = null,
  brushRows,
  onBrushRowsChange,
  selected,
  selectedCount = 1,
  onMuteSelected,
  onReverseSelected,
  onDuplicateSelected,
  onCleanSelected,
  onDeleteSelected,
  onClearAutomation,
  onFadeInSelected,
  onFadeOutSelected,
  onChanceSelected,
  onLevelSelected,
  typing,
  onAutomateSelected,
  onChordsSelected,
  selectedChords = null,
  depth,
  onDepthChange,
  vary,
  age,
  onAgeChange,
  realign,
  length,
  vibe,
  onVibeChange,
  proposed,
  proposedPastEnd = 0,
  onKeepProposed,
  onDropProposed,
  pencil,
  compact = false,
  seed,
  view,
}: PaintToolbarProps) {
  // Folded until asked for, where the screen is small: the field has the rows.
  const [pieceOpen, setPieceOpen] = useState(false);
  // Piece, pressed while the brush or a stroke is in hand, keeps the piece's
  // settings up until another tool or another stroke is picked: the pin is
  // for the tool and the stroke it was made over.
  const [piecePin, setPiecePin] = useState<{
    tool: PaintTool;
    strokeId: string | null;
  } | null>(null);
  const strokeId = selected?.id ?? null;
  const piecePinned =
    piecePin !== null &&
    piecePin.tool === tool &&
    piecePin.strokeId === strokeId;
  const inHand = inHandOf(tool, selected !== null, piecePinned);
  // What would be in hand with the pin let go: with nothing else to show, Piece has nothing to switch.
  const underPiece = inHandOf(tool, selected !== null, false);
  // The pen paints and the hand selects: a finger can lend the pen a tool by holding its cell.
  const handSelects = pencil?.seen === true && pencil.on;
  // The cell a finger holds down: the tool it took the place of, and how often the pen had come down by then.
  const heldRef = useRef<{
    pointerId: number;
    before: PaintTool;
    presses: number;
  } | null>(null);
  const givenBackAtRef = useRef(-Infinity);
  // Fingers still down on a cell that another finger has taken the lending from.
  const passedRef = useRef(new Set<number>());

  function holdTool(event: ReactPointerEvent, held: PaintTool) {
    if (!handSelects || event.pointerType !== "touch" || held === tool) return;
    // A second finger on another cell, with the first still down, lends that
    // tool instead. What is given back is still the tool that was picked
    // before either came down, not the one the first finger lent.
    const first = heldRef.current;
    if (first) passedRef.current.add(first.pointerId);
    heldRef.current = {
      pointerId: event.pointerId,
      before: first ? first.before : tool,
      presses: penWatch.presses,
    };
    // The cell is a small one: a finger that slips off it is still holding on.
    try {
      event.currentTarget.setPointerCapture(event.pointerId);
    } catch {
      // No capture for this pointer; the lift on the cell itself still gives the tool back.
    }
    onToolChange(held);
  }

  function letGoOfTool(event: ReactPointerEvent) {
    if (passedRef.current.delete(event.pointerId)) {
      // Its tool was no longer the one lent: the click that follows this lift picks nothing.
      givenBackAtRef.current = performance.now();
      return;
    }
    const held = heldRef.current;
    if (!held || held.pointerId !== event.pointerId) return;
    heldRef.current = null;
    // The pen did nothing meanwhile: this was a tap, and the tool stays picked.
    if (penWatch.presses === held.presses) return;
    givenBackAtRef.current = performance.now();
    onToolChange(held.before);
  }

  const toolCells = (
    <div className="flex" role="radiogroup" aria-label="Tool">
      {PAINT_TOOLS.map((entry) => (
        <button
          key={entry.tool}
          type="button"
          role="radio"
          aria-checked={tool === entry.tool}
          title={`${entry.hint} (${entry.liveKey ? `${entry.key}, or ${entry.liveKey}` : entry.key})`}
          onPointerDown={(event) => holdTool(event, entry.tool)}
          onPointerUp={letGoOfTool}
          onPointerCancel={letGoOfTool}
          onClick={() => {
            // The lift that gave a held tool back is followed by its click.
            if (performance.now() - givenBackAtRef.current < GIVEN_BACK_MS)
              return;
            onToolChange(entry.tool);
          }}
          className={`al-cell ${toolCellWidth(entry.tool, compact)} ${tool === entry.tool ? "al-cell--on al-cell--here" : ""}`}
          data-testid={`tool-${entry.tool}`}
          {...infoProps(
            entry.label,
            infoText(
              TOOL_HINTS[entry.tool],
              entry.tool === "paint" &&
                !brushName &&
                toolHint("paint", null, { hasBrush: false }),
              handSelects && HELD_TOOL_INFO,
              keysLine(
                entry.liveKey ? `${entry.key}, or ${entry.liveKey}` : entry.key,
              ),
            ),
          )}
        >
          {entry.label}
        </button>
      ))}
    </div>
  );

  // Only once a pen has touched the screen: nobody else has a use for it.
  const pencilCell = pencil?.seen && (
    <button
      type="button"
      aria-pressed={pencil.on}
      title={
        pencil.on
          ? "The pencil paints and a finger selects. Turn off to have both use the tool that is picked"
          : "Have the pencil paint whatever tool is picked, and a finger select"
      }
      onClick={() => pencil.onChange(!pencil.on)}
      className={`al-cell w-[52px] ${pencil.on ? "al-cell--on" : ""}`}
      data-testid="pencil-toggle"
      {...infoProps("Pencil", pencil.on ? PENCIL_ON_INFO : PENCIL_OFF_INFO)}
    >
      Pencil
    </button>
  );

  const brushReadout = (
    <div
      // It gives room up before a cell goes onto the next row: down to a few letters of the name, or on a small screen to the dot, which is enough to know the brush by.
      className={`flex min-w-0 max-w-max ${compact ? "flex-[1000_1_24px]" : "flex-[1000_1_96px]"} items-center gap-1.5 overflow-hidden border-r border-al-border px-1.5 al-gap`}
      data-testid="brush-readout"
      {...infoProps(
        "Brush",
        brushName
          ? "The sample the Paint tool lays down. The dot is the colour its strokes have on the field. Picking another sample in the browser changes the brush."
          : "No sample is picked as the brush, so the Paint tool has nothing to lay down. Picking a sample in the browser makes it the brush and switches to the Paint tool.",
      )}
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
              className={familyHueClass(brushSampleId)}
            />
          )}
          <span className="truncate text-al-text">{brushName}</span>
        </>
      ) : (
        <span className="truncate text-al-dim">No brush. Pick a sample.</span>
      )}
    </div>
  );

  const sizeCells = (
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
          {...infoProps(
            "Brush size",
            brushSizeInfo(rows, selected !== null && tool === "select"),
          )}
        >
          {rows}
        </button>
      ))}
    </div>
  );

  // The brush's own: beside its size, since it is about what the brush lays
  // next. A small screen has no room for it in the tools' one row: there it
  // folds out under Piece with the rest.
  const varyCell = vary && (
    <VaryFields
      amounts={vary.amounts}
      onChange={vary.onChange}
      onAgain={vary.onAgain}
      line={compact ? "left" : "right"}
    />
  );

  // Only while an agent's proposals wait as ghosts. One that starts past the
  // end of a piece made shorter is not on the field and cannot be kept: the
  // count says how many those are, and Keep all is held when they are all.
  const proposedOnField = proposed - proposedPastEnd;
  const pastEndInfo =
    proposedPastEnd === 0
      ? undefined
      : `${proposedPastEnd === 1 ? "1 of them starts" : `${proposedPastEnd} of them start`} past the end of the piece as long as it is now, so ${proposedPastEnd === 1 ? "it is" : "they are"} not on the field. A longer piece has ${proposedPastEnd === 1 ? "it" : "them"} again; Drop all lets ${proposedPastEnd === 1 ? "it" : "them"} go.`;
  const keepHeld =
    proposedOnField > 0
      ? undefined
      : "Held: every proposed stroke starts past the end of the piece. Make the piece longer to keep them, or drop them.";
  const proposedTitle =
    proposedPastEnd > 0
      ? `Strokes an agent has proposed. ${proposedPastEnd === 1 ? "1 starts" : `${proposedPastEnd} start`} past the end of the piece, and ${proposedPastEnd === 1 ? "is" : "are"} not on the field until the piece is longer.`
      : "Strokes an agent has proposed: the ghosts on the field. They do not sound and are not saved. Paint over one to keep it, erase it to drop it.";
  const proposedInfo = infoProps(
    "Proposed strokes",
    infoText(
      "How many strokes an agent has proposed and you have not answered: the ghosts on the field. They do not sound and are not saved. Paint over one to keep it, erase it to drop it.",
      pastEndInfo,
    ),
  );
  const proposalCells = proposed > 0 && (
    <>
      <div className="flex shrink-0" data-testid="proposals-bar">
        <span
          className="flex items-center border-r border-al-border px-1.5 whitespace-nowrap text-al-accent"
          title={proposedTitle}
          role="status"
          data-testid="proposals-count"
          data-past-end={proposedPastEnd}
          {...proposedInfo}
        >
          {proposedLabel(proposed)}
          {/* The cell is as wide as the count alone; how many wait past the end is said beside the row's cells where there is room, and read out here either way. */}
          {proposedPastEnd > 0 && (
            <span className="sr-only">
              {proposedLabel(proposed, proposedPastEnd).slice(
                proposedLabel(proposed).length,
              )}
            </span>
          )}
        </span>
        <button
          type="button"
          onClick={onKeepProposed}
          disabled={keepHeld !== undefined}
          title={
            keepHeld ??
            (proposedPastEnd > 0
              ? "Keep every proposed stroke on the field: they become strokes, in one undo step"
              : "Keep every proposed stroke: they become strokes, in one undo step")
          }
          className="al-cell w-[52px]"
          data-testid="proposals-keep"
          {...infoProps(
            "Keep all",
            infoText(
              "Keeps every proposed stroke: each ghost becomes a stroke like any other, and from then on it sounds and is saved. All of them are one undo step.",
              keepHeld ??
                (proposedPastEnd > 0
                  ? "One that starts past the end of the piece is not kept: it goes on waiting."
                  : undefined),
            ),
          )}
        >
          Keep all
        </button>
        <button
          type="button"
          onClick={onDropProposed}
          title="Drop every proposed stroke"
          className="al-cell w-[52px]"
          data-testid="proposals-drop"
          {...infoProps(
            "Drop all",
            "Drops every proposed stroke: the ghosts leave the field. Nothing was painted, so there is nothing to undo, and the agent can read that they were dropped.",
          )}
        >
          Drop all
        </button>
      </div>
      {/* Whole where the row has the room for it, and not there where it has not: it never costs the bar a row. */}
      {proposedPastEnd > 0 && (
        <span
          className="al-wrapbar__spare text-al-accent"
          title={proposedTitle}
          aria-hidden
          data-testid="proposals-past-end"
          {...proposedInfo}
        >
          <span />
          <span className="flex items-center px-1.5 whitespace-nowrap">
            {proposedPastEnd} past the end
          </span>
        </span>
      )}
    </>
  );

  const pieceCells = (
    <>
      {length && (
        <LengthField
          bars={length.bars}
          bpm={length.bpm}
          onChange={length.onChange}
          onDuplicate={length.onDuplicate}
        />
      )}
      {/* Where the piece has a row to itself its cells follow as they did; in the one row, how long it is and when it comes round stand together. */}
      {!compact && realign && (
        <RealignField
          realign={realign.value}
          onChange={realign.onChange}
          loopEnabled={realign.loopEnabled}
          playhead={realign.playhead}
          meetsEverySec={realign.meetsEverySec}
          lanes={realign.lanes}
        />
      )}
      <VibeField vibe={vibe} onChange={onVibeChange} />
      {!compact && ROW_TURN}
      <DepthField depth={depth} onChange={onDepthChange} />
      <AgeField age={age} onChange={onAgeChange} />
      {compact && realign && (
        <RealignField
          realign={realign.value}
          onChange={realign.onChange}
          loopEnabled={realign.loopEnabled}
          playhead={realign.playhead}
          meetsEverySec={realign.meetsEverySec}
          lanes={realign.lanes}
        />
      )}
      {seed}
    </>
  );

  // The strokes selected with the one this row is about: the row says how many.
  const alsoSelected = selected ? Math.max(0, selectedCount - 1) : 0;
  const strokeCells = selected && (
    <>
      <span
        className={`flex items-center truncate border-r border-al-border px-1.5 text-al-text ${
          compact
            ? "w-[120px] shrink-0"
            : "al-gap max-w-[120px] min-w-0 flex-[1000_1_40px]"
        }`}
        title={
          alsoSelected > 0
            ? `${selected.name}, picked last, and ${alsoSelected} more: ${alsoSelected + 1} strokes are selected`
            : selected.name
        }
        data-testid="stroke-name"
        {...infoProps(
          "Stroke name",
          alsoSelected > 0
            ? infoText(
                `${alsoSelected + 1} strokes are selected: this is the sample of the one picked last, and +${alsoSelected} counts the others.`,
                "Mute, Reverse and Delete work on all of them. The size, the fades, the level, how often it sounds and the rest of this row are the one picked last's.",
              )
            : "The sample the selected stroke plays. Everything to its right in this row works on that stroke.",
        )}
      >
        <span className="truncate">{selected.name}</span>
        {/* Inside the name's cell, which is no wider for it: the name gives way, the count is whole. */}
        {alsoSelected > 0 && (
          <span
            className="shrink-0 pl-1 font-mono text-[10px] text-al-accent"
            data-testid="stroke-count"
          >
            <span aria-hidden="true">+{alsoSelected}</span>
            <span className="sr-only"> and {alsoSelected} more</span>
          </span>
        )}
      </span>
      {/* With Select in hand the sizes set how tall the picked stroke is. */}
      {!compact && tool === "select" && sizeCells}
      <div
        // Over the field its cells are cells of the row itself (`al-toolbar__stroke` lays out none of its own); a row of its own scrolls.
        className={
          compact ? "flex shrink-0" : "al-wrapbar__group al-toolbar__stroke"
        }
        data-testid="selection-actions"
      >
        <FadeField
          key={`in-${selected.id}`}
          label="Fade in"
          valueSec={selected.fadeInSec}
          maxSec={selected.durationSec - selected.fadeOutSec}
          onChange={onFadeInSelected}
          typing={typing}
          testId="fade-in-field"
          info="How long the selected stroke takes to rise from silence to its level, in seconds. The left knob on the stroke's top edge sets the same. The two fades together fit inside the stroke's length."
        />
        <FadeField
          key={`out-${selected.id}`}
          label="Fade out"
          valueSec={selected.fadeOutSec}
          maxSec={selected.durationSec - selected.fadeInSec}
          onChange={onFadeOutSelected}
          typing={typing}
          testId="fade-out-field"
          info="How long the selected stroke takes to fall to silence at its end, in seconds. The right knob on the stroke's top edge sets the same. It has the stroke's length less the fade in to grow into."
        />
        <LevelField
          key={`level-${selected.id}`}
          gainDb={selected.gainDb}
          onChange={onLevelSelected}
          typing={typing}
        />
        <ChanceField chance={selected.chance} onChange={onChanceSelected} />
        {/* Two rows tall, the row has what the stroke is set to on its first and what is done to it on its second. */}
        {!compact && ROW_TURN}
        {/* In the one row the Automate tool is a few cells to the left: only a row of its own repeats it. */}
        {compact && (
          <button
            type="button"
            aria-pressed={tool === "automate"}
            onClick={onAutomateSelected}
            title="Draw the selected stroke's level with the automate tool (4)"
            className={`al-cell w-[60px] ${tool === "automate" ? "al-cell--on" : ""}`}
            data-testid="automate-stroke"
            {...infoProps(
              "Automate",
              infoText(
                tool === "automate"
                  ? "The Automate tool is on, with this stroke still selected: points on the stroke shape its level along its length. Another tool leaves it."
                  : "Switches to the Automate tool with this stroke still selected, to draw how its level rises and falls along its length.",
                keyLine("tool.automate"),
              ),
            )}
          >
            Automate
          </button>
        )}
        <button
          type="button"
          aria-pressed={selected.muted}
          onClick={onMuteSelected}
          title={`Mute the selected stroke (${shortcutLabel("stroke.mute")})`}
          className={`al-cell w-10 ${selected.muted ? "al-cell--on" : ""}`}
          {...infoProps(
            "Mute",
            infoText(
              selected.muted
                ? "The selected stroke is muted: it stays on the field and is left out of playback. Turning this off plays it again."
                : "Silences the selected stroke: it stays on the field and is left out of playback until this is turned off.",
              keyLine("stroke.mute"),
            ),
          )}
        >
          Mute
        </button>
        <button
          type="button"
          aria-pressed={selected.reversed}
          onClick={onReverseSelected}
          title="Play the selected stroke backwards (R)"
          className={`al-cell w-12 ${selected.reversed ? "al-cell--on" : ""}`}
          data-testid="reverse-stroke"
          {...infoProps(
            "Reverse",
            infoText(
              selected.reversed
                ? "The selected stroke plays backwards. Turning this off plays it forwards again."
                : "Plays the selected stroke backwards. Its place and its length on the field stay as they are.",
              keyLine("stroke.reverse"),
            ),
          )}
        >
          Reverse
        </button>
        {vary?.onAgain && (
          <AgainCell
            of="selected"
            held={vary.selectedVaries === false ? AGAIN_HELD : undefined}
            onPress={vary.onAgain}
            testId="vary-stroke"
          />
        )}
        {onChordsSelected && (
          <button
            type="button"
            onClick={(event) => onChordsSelected(event.currentTarget)}
            title={
              selectedChords
                ? `The selected stroke's chords: ${selectedChords}`
                : "Set the chords the selected stroke plays"
            }
            aria-haspopup="menu"
            className={`al-cell w-12 ${selectedChords ? "al-cell--on" : ""}`}
            data-testid="stroke-chords"
            {...infoProps(
              "Chords",
              infoText(
                selectedChords
                  ? // The line is "Am, F, changing every 4 passes" or "held on F": it reads after a colon either way.
                    `The selected stroke's chords: ${selectedChords}.`
                  : "The selected stroke stays on one chord. It can take several in turn, a new one every few passes of the loop, or be held on another chord of the key.",
                "Opens the stroke's menu, where its chords are set: the same menu a right-click on the stroke, or a finger held on it, opens.",
              ),
            )}
          >
            Chords
          </button>
        )}
        <button
          type="button"
          onClick={onDuplicateSelected}
          title={`Duplicate the selected stroke (${shortcutLabel("stroke.duplicate")})`}
          className="al-cell w-14"
          {...infoProps(
            "Duplicate",
            infoText(
              "Puts a copy of the selected stroke right after it on the same rows, or at the start of the loop when there is no room after it. The copy becomes the selected stroke.",
              keyLine("stroke.duplicate"),
            ),
          )}
        >
          Duplicate
        </button>
        {onCleanSelected && (
          <button
            type="button"
            onClick={onCleanSelected}
            title="Clean: find the sudden loud parts of this stroke's sound and cut them out of a copy"
            className="al-cell w-10"
            data-testid="clean-stroke"
            {...infoProps(
              "Clean",
              "Opens the sound of the selected stroke in a window with its sudden loud parts ringed: a slammed door, a cough, a knock. Press the ones to take out, and Keep makes a cleaned copy under Takes, in hand as the brush. The stroke and its sound stay as they are. It finds what is loud and sudden; it cannot tell a voice from another sound.",
            )}
          >
            Clean
          </button>
        )}
        {selected.automation.length > 0 && (
          <button
            type="button"
            onClick={onClearAutomation}
            title="Remove the selected stroke's automation"
            className="al-cell w-[60px]"
            {...infoProps(
              "Clear automation",
              "Removes every level point from the selected stroke, so it plays at one level again. Shown only while the stroke has points.",
            )}
          >
            Clear auto
          </button>
        )}
        <button
          type="button"
          onClick={onDeleteSelected}
          title="Remove the selected stroke (Delete)"
          className="al-cell w-10"
          {...infoProps(
            "Delete",
            infoText(
              "Removes the selected stroke from the field. Undo brings it back.",
              keyLine("stroke.delete"),
            ),
          )}
        >
          Delete
        </button>
      </div>
    </>
  );

  if (!compact) {
    const pieceInfo =
      inHand !== "piece"
        ? `Shows the piece's settings in this row, in place of the ${inHand === "brush" ? "brush" : "picked stroke"}: its length, how long before it repeats, its vibe, the depth of the field, how strokes age and its seed. They stay until another tool or another stroke is picked.`
        : underPiece === "piece"
          ? "The piece's settings are in this row: its length, how long before it repeats, its vibe, the depth of the field, how strokes age and its seed. They show whenever the Paint tool is not in hand and no stroke is picked."
          : `The piece's settings are in this row. A press gives the row back to the ${underPiece === "brush" ? "brush" : "picked stroke"}.`;
    return (
      <div
        className="al-toolroom shrink-0 text-[11px]"
        data-testid="paint-toolbar"
        {...infoProps(
          "In hand",
          infoText(
            "The tools for the field, then the settings of what is in hand: the piece, the brush while the Paint tool is picked, or the picked stroke. Follow and the zoom close the row.",
            IN_HAND_INFO[inHand],
          ),
        )}
      >
        {/* Where the field is too narrow for the row its cells go onto the next, so nothing is pushed off the end. */}
        <div
          className="al-bar al-wrapbar al-toolbar bg-al-panel"
          data-testid="tool-bar"
          data-in-hand={inHand}
        >
          {toolCells}
          {pencilCell}
          <button
            type="button"
            aria-pressed={inHand === "piece"}
            onClick={() =>
              setPiecePin(
                piecePinned || underPiece === "piece" ? null : { tool, strokeId },
              )
            }
            title={
              inHand === "piece"
                ? "The piece's settings are in this row"
                : "Show the piece's settings in this row: length, repeats, vibe, depth, age and seed"
            }
            className={`al-cell al-gap w-10 ${inHand === "piece" ? "al-cell--on border-r-0" : ""}`}
            data-testid="piece-toggle"
            {...infoProps("Piece", pieceInfo)}
          >
            Piece
          </button>
          {inHand === "piece" && pieceCells}
          {inHand === "brush" && (
            <>
              {brushReadout}
              {sizeCells}
              {ROW_TURN}
              {varyCell}
            </>
          )}
          {inHand === "stroke" && strokeCells}
          {proposalCells}
          {/* What room is left stands between what is in hand and the view. */}
          <span className="al-toolbar__space" aria-hidden="true" />
          {view}
        </div>
      </div>
    );
  }

  return (
    <div
      className="al-toolroom shrink-0 text-[11px]"
      data-testid="paint-toolbar"
      {...infoProps(
        "Paint toolbar",
        "The tools for the field, the brush and its size, and Piece, which opens the piece's settings under them. A picked stroke has a row of its own below.",
      )}
    >
      {/* The tools, then the picked stroke. Where the field is too narrow for the first in one row its cells go onto the next, so nothing is pushed off the end. */}
      <div
        className="al-bar al-wrapbar al-toolbar bg-al-panel"
        data-testid="tool-bar"
      >
        {toolCells}
        {pencilCell}
        {brushReadout}
        {sizeCells}
        {proposalCells}
        <button
          type="button"
          aria-expanded={pieceOpen}
          onClick={() => setPieceOpen(!pieceOpen)}
          title={
            pieceOpen
              ? "Fold the piece's settings away"
              : "The piece's settings: length, vibe, depth, age and repeats"
          }
          className={`al-cell w-10 border-r-0 ${pieceOpen ? "al-cell--on" : ""}`}
          data-testid="piece-toggle"
          {...infoProps(
            "Piece",
            pieceOpen
              ? "Folds away what belongs to the whole piece, and the field takes the rows again."
              : `Opens what belongs to the whole piece, under the tools: its length, its vibe, the depth of the field, how strokes age and how long before it repeats.${vary ? " Vary, how far each new stroke is from its sound in its chords, speed, pattern and touch, is there too." : ""}`,
          )}
        >
          Piece
        </button>
        <span className="al-toolbar__space" aria-hidden="true" />
        {view}
        {pieceOpen && (
          <>
            {/* Folded out under the tools, the piece's settings start a row of their own. */}
            <span className="al-wrapbar__break" aria-hidden="true" />
            {pieceCells}
            {varyCell}
          </>
        )}
      </div>
      {/* The stroke's row is there whether one is picked or not, so the field does not move when one is. */}
      <div
        className="al-bar al-scrollbar al-strokebar flex h-5 items-stretch overflow-x-auto"
        data-testid="stroke-bar"
        {...infoProps(
          "Selected stroke",
          selected
            ? "What can be set on the selected stroke: its fades and its level, automation, mute, reverse, duplicate and delete."
            : "The row of the selected stroke, and none is selected now. With the Select tool, a press on a stroke on the field picks it, and its fades, its level, mute, reverse, duplicate and delete show here. The row keeps its place while it is empty, so the field stands still when a stroke is picked.",
        )}
      >
        {strokeCells || (
          <span
            className="flex min-w-0 flex-1 items-center px-1.5 text-al-dim"
            data-testid="stroke-none"
          >
            <span className="truncate">
              No stroke is picked. Select one to set it here.
            </span>
          </span>
        )}
      </div>
    </div>
  );
}
