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
  BarGroup,
  Choice,
  Dropdown,
  Figure,
  Hint,
  infoProps,
  infoText,
  SoundIcon,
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
  DEFAULT_VIBE_AMOUNT,
  VIBES,
  vibeOf,
  type Vibe,
  type VibeSetting,
} from "@/audio/vibes";
import { Slider } from "@/pro";
import { MoreCell, useBarFold } from "@/pro/bar-row";
import { familyHueClass, soundKindLabel } from "./family-hue";
import { keyLine, keysLine } from "./info-keys";
import LengthField from "./length-field";
import { shortcutLabel } from "./keymap";
import { NUMBER_DRAG_INFO } from "./number-drag";
import { DEFAULT_DEPTH_AMOUNT, DEPTH_LEVEL_DB } from "./paint-depth";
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
import { VARY_FIELDS } from "./randomize";
import RealignField, { type RealignLane } from "./realign-field";
import { gainTag } from "./timeline-clip";
import { AGE_FADE_DB_PER_ROW, AGE_ROWS, type AgeRows } from "./stroke-age";
import { ToolGlyph } from "./tool-glyph";
import { TOOLS_SHOW_FROM, TOOL_RANKS } from "./tool-ranks";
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
  /** How the selected stroke looks on the field: the number of its brush colour, and what kind of sound it is; left out, the name stands alone. */
  selectedLook?: { colour: number | null; kind: SoundKind | null } | null;
  /** How many strokes are selected, `selected` (the one picked last) among them; left out, that one alone. */
  selectedCount?: number;
  /** The strokes selected are not all of one size: Size shows none. */
  selectedMixed?: boolean;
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
   * What undo is told of a hand on the slider of Depth or of the vibe's
   * amount: `begin` when it takes it, `end` when it lets go, not kept when it
   * had moved it and put it back, as Escape does. The strokes wait to age for
   * as long.
   */
  turning?: TypedStep;
  /**
   * How far each new stroke of a factory sound is from the sound as listed,
   * kind by kind in whole percent; left out, the bar has no Vary. Only a
   * small screen has it in the bar, under Piece: a wide one has it under
   * Randomize, in the menu of a stroke or a sample and at the head of a
   * sound's chain (`randomize.tsx`).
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
    /** The loop is around a part of the piece: the choice waits. */
    braced?: boolean;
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
    /** The piece is read by tempo: the field is Bars, and takes and shows a count of them. */
    byTempo?: boolean;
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

const SIZES = Array.from({ length: MAX_STROKE_ROWS }, (_, index) => index + 1);
/** What one press of a fade field's arrows adds, in seconds. */
const FADE_STEP_SEC = 0.5;
/** What one step of a drag on a fade field adds, in seconds. */
const FADE_DRAG_STEP_SEC = 0.1;
/** The figures there is room for in a fade, "12.5", and in a level, "-12.5": the boxes are as wide whatever they show, so the row stands still while one is dragged. */
const FADE_CHARS = 4;
const LEVEL_CHARS = 5;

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
  /** What is drawn before the box, where what stands before it says the rest. */
  shown?: string;
  valueSec: number;
  maxSec: number;
  onChange: (sec: number) => void;
  typing?: TypedStep;
  testId: string;
  /** What the fade does, for the info view. */
  info: string;
}

/** A fade length in seconds: its name, and the number in its box. */
function FadeField({
  label,
  shown,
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
      className={`al-named ${shown ? "al-named--and" : ""}`}
      data-rank={TOOL_RANKS.fades}
      data-usual={valueSec === 0 || undefined}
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
      <span className="al-named__name">{shown ?? label}</span>
      <Figure unit="s" chars={FADE_CHARS}>
        <input
          type="number"
          aria-label={label}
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
          className="al-field"
          data-testid={testId}
        />
      </Figure>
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
      className="al-named"
      data-rank={TOOL_RANKS.level}
      data-usual={gainDb === 0 || undefined}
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
      <span className="al-named__name">Level</span>
      <Figure unit="dB" chars={LEVEL_CHARS}>
        <input
          type="number"
          aria-label="Level"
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
          className="al-field"
          data-testid="level-field"
        />
      </Figure>
    </label>
  );
}

interface ChanceFieldProps {
  chance: number;
  onChange: (chance: number) => void;
}

/** How often the selected stroke sounds: on every pass of the loop, or on a share of them. */
function ChanceField({ chance, onChange }: ChanceFieldProps) {
  const choice = chanceChoice(chance);
  return (
    <label
      className="al-named"
      title="How often the selected stroke sounds: on every pass of the loop, or on a share of them. Which passes is drawn from the piece's seed, so it is the same every time; a stroke is drawn faint on a pass it sits out."
    >
      <span className="al-named__name">Sounds</span>
      <Dropdown
        value={String(choice.value)}
        onChange={(event) => onChange(Number(event.target.value))}
        label="How often the selected stroke sounds"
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
      </Dropdown>
    </label>
  );
}

/** What a slider of the row says of how it is worked, for the info view. */
const SLIDER_INFO =
  "Drag it, or press the line where it should go. Shift is finer, a double-click puts it back, and a click on the number types one. The arrow keys step by one. One drag is one undo step.";

interface AmountSliderProps {
  /** What it is called where its name is not drawn beside it. */
  label: string;
  /** 0 to 1. */
  amount: number;
  /** Where a double click puts it, 0 to 1. */
  usual: number;
  onChange: (amount: number) => void;
  /** What undo is told of the hand on it. */
  turning?: TypedStep;
  disabled?: boolean;
  testId: string;
  /** What it does, for the info view, where the group it is in has another control beside it. */
  info?: ReturnType<typeof infoProps>;
}

/** How much there is of something, in whole percent along a line. */
function AmountSlider({
  label,
  amount,
  usual,
  onChange,
  turning,
  disabled,
  testId,
  info,
}: AmountSliderProps) {
  // What the hand on it found, which may lie between two of its percents, and whether it has set anything since.
  const hand = useRef({ found: amount, moved: false });
  const percentOf = (part: number) => Math.round(part * 100);
  return (
    <span className="al-amount">
      <Slider
        bare
        label={label}
        value={percentOf(amount)}
        min={0}
        max={100}
        step={1}
        whole
        unit="%"
        usual={usual * 100}
        disabled={disabled}
        data-usual={percentOf(amount) === percentOf(usual) ? "" : undefined}
        onGrab={() => {
          hand.current = { found: amount, moved: false };
          turning?.begin();
        }}
        onMove={(percent) => {
          hand.current.moved = true;
          const { found } = hand.current;
          // Back where the hand took it, it is the amount that was there.
          onChange(percent === percentOf(found) ? found : percent / 100);
        }}
        // A hand that set nothing has nothing to give up.
        onRelease={(changed) => turning?.end(changed || !hand.current.moved)}
        data-testid={testId}
        {...info}
      />
    </span>
  );
}

interface DepthFieldProps {
  depth: number;
  onChange: (depth: number) => void;
  turning?: TypedStep;
}

/** How much the field's depth does, in percent: 100 is all of it, 0 a flat field. */
function DepthField({ depth, onChange, turning }: DepthFieldProps) {
  return (
    <BarGroup
      name="Depth"
      data-rank={TOOL_RANKS.depth}
      title="How much a stroke's height on the field does to its sound, in percent. Lower strokes play quieter, duller, off to a side and further into the room. 0 makes every row sound the same."
      {...infoProps(
        "Depth",
        infoText(
          `How much a stroke's height on the field does to its sound, in percent. At 100 a stroke low on the field plays up to ${-DEPTH_LEVEL_DB} dB quieter, duller, off to a side and further into the room. At 0 every row sounds the same.`,
          SLIDER_INFO,
        ),
      )}
    >
      <AmountSlider
        label="Depth"
        amount={depth}
        usual={DEFAULT_DEPTH_AMOUNT}
        onChange={onChange}
        turning={turning}
        testId="depth-field"
      />
    </BarGroup>
  );
}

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
    draft !== null &&
    (!Number.isFinite(typed) || clampVaryAmount(typed) === amount)
      ? draft
      : String(amount);
  const { label, says } = VARY_FIELDS[kind];
  return (
    <label
      className="al-named"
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
      <span className="al-named__name">{label}</span>
      <Figure unit="%" chars={3}>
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
          className="al-field"
          aria-label={`How far each new stroke varies from its sound in its ${label.toLowerCase()}, in percent`}
          data-testid={`vary-${kind}`}
        />
      </Figure>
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

/** Vary again: another variant of its sound for the stroke that is selected, or for the strokes just laid. */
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
        `Vary again: another variant of its sound for ${of === "selected" ? "the selected stroke" : "the strokes just laid"} (${shortcutLabel("stroke.vary")})`
      }
      className="al-cell"
      data-testid={testId}
      {...infoProps(
        "Vary again",
        infoText(
          held ?? says,
          held === undefined
            ? "Each press is the next variant and one undo step, so undo goes back to the one before."
            : null,
          keyLine("stroke.vary"),
        ),
      )}
    >
      Vary again
    </button>
  );
}

/** Why Vary again is held on a stroke whose sound does not vary. */
const AGAIN_HELD =
  "This stroke plays as it is: only factory sounds vary. A sound made here, a file or a recording has no recipe to play another way.";

interface VaryFieldsProps {
  amounts: VaryAmounts;
  onChange: (amounts: Partial<VaryAmounts>) => void;
  /** Vary again for the strokes just laid; left out, the row has no such cell. */
  onAgain?: () => void;
}

/** How far each new stroke of a factory sound is from the sound as listed, kind by kind: at 0 in all it is the sound itself. */
function VaryFields({ amounts, onChange, onAgain }: VaryFieldsProps) {
  const off = useSwitchedOff("vary");
  return (
    <div
      role="group"
      aria-label="Vary: how far each new stroke is from its sound"
      // In a row narrower than the four of them (a phone held upright) they go onto the next one by one.
      className="al-vary"
      title={off?.text}
      data-testid="vary-field"
      data-off={off ? "" : undefined}
    >
      <span
        className="al-named__name"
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

interface SoundNameProps {
  name: string;
  /** By which a factory bass, drum loop or glitch loop wears its family's colour. */
  sampleId: number | null;
  /** The number of its brush colour; null shows no dot. */
  colour: number | null;
  kind: SoundKind | null;
}

/** A sound as it is known on the field: a small stroke in the colour of its strokes with the glyph of its kind in it, and its name. */
function SoundName({ name, sampleId, colour, kind }: SoundNameProps) {
  const glyph = kind && (
    <SoundIcon
      kind={kind}
      label={soundKindLabel(kind, sampleId)}
      className={familyHueClass(sampleId)}
    />
  );
  return (
    <>
      {colour === null ? (
        glyph
      ) : (
        <span
          aria-hidden="true"
          className="al-in-hand__stroke"
          style={{
            background: `var(--lm-brush-${colour})`,
            color: `var(--pro-on-clip-${colour})`,
          }}
        >
          {glyph}
        </span>
      )}
      <span className="al-in-hand__name">{name}</span>
    </>
  );
}

/** What a brush size does, for the info view: how tall it paints and how loud a stroke that tall plays. */
function brushSizeInfo(
  rows: number,
  resizes: boolean,
  mixed: boolean,
): string {
  const gain = gainTag(rows);
  return `Sets the brush ${rows} ${rows === 1 ? "row" : "rows"} tall. Height is loudness: a stroke this tall plays ${
    gain
      ? `at ${gain} against the sample's own level`
      : "the sample at its own level"
  }.${resizes ? " The selected stroke takes this size too, and the one that is lit is its own." : ""}${
    resizes && mixed
      ? " The strokes selected are not all of one size, so none is lit."
      : ""
  }`;
}

const AGE_INFO = `How fast strokes left alone sink through the room each time the loop comes round, in rows a pass. At the back wall a stroke fades (${AGE_FADE_DB_PER_ROW} dB a row) until it is gone. Never leaves every stroke where it was put.`;
interface VibeFieldProps {
  vibe: VibeSetting;
  onChange: (change: Partial<VibeSetting>) => void;
  turning?: TypedStep;
}

/** What the Vibe picker says in the info view: what a vibe is, then the one that is picked. */
export function vibeInfo(vibe: Vibe): string {
  return `The sound of the whole piece: the room behind the strokes, and what the mix is put on after the reverb. ${vibe.name}: ${vibe.text}`;
}

/** Why the amount is off while the piece is on Clean. */
const CLEAN_HAS_NONE =
  "How much of the vibe there is, in percent. Clean has none to turn up: pick a vibe first.";

/** The vibe of the piece: which one, and how much of it in percent. */
function VibeField({ vibe, onChange, turning }: VibeFieldProps) {
  const picked = vibeOf(vibe.id);
  const clean = picked.id === CLEAN_VIBE;
  return (
    <BarGroup
      name="Vibe"
      data-rank={TOOL_RANKS.vibe}
      data-testid="vibe-field"
      data-vibe={picked.id}
      title={
        clean
          ? CLEAN_HAS_NONE
          : `How much of ${picked.name} there is, in percent. 0 is the clean piece; 100 is all of its room, wear and noise.`
      }
    >
      <Dropdown
        label="Vibe"
        value={picked.id}
        onChange={(event) => onChange({ id: event.target.value })}
        className="al-piece__vibe"
        data-usual={clean || undefined}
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
      <AmountSlider
        label="Vibe amount"
        amount={vibe.amount}
        usual={DEFAULT_VIBE_AMOUNT}
        disabled={clean}
        onChange={(amount) => onChange({ amount })}
        turning={turning}
        testId="vibe-amount"
        info={infoProps(
          "Vibe amount",
          clean
            ? CLEAN_HAS_NONE
            : infoText(
                `How much of ${picked.name} there is, in percent. 0 is the clean piece; 100 is all of its room, wear and noise. It fades in from nothing.`,
                SLIDER_INFO,
              ),
        )}
      />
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
      name="Age"
      data-rank={TOOL_RANKS.age}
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
            "data-neutral": rows === 0 ? "" : undefined,
            ...infoProps(
              rows === 0 ? "Never" : `Age ${rows}`,
              infoText(
                rows === 0
                  ? "Strokes do not age: every stroke stays where it was put, however often the loop comes round."
                  : `Each time the loop comes round, a stroke not painted or changed since sinks ${rows} ${rows === 1 ? "row" : "rows"} back through the room: quieter, duller and further off. At the back wall it fades by ${AGE_FADE_DB_PER_ROW} dB a row until it is gone.`,
                rows > 0 &&
                  "The aging is part of the piece and is no undo step.",
              ),
            ),
          },
        }))}
      />
      <Hint data-rank={TOOL_RANKS.hints}>rows a pass</Hint>
    </BarGroup>
  );
}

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
    "The brush is in hand: the sample the Paint tool lays down and how tall it paints. How far each stroke it lays varies from its sound is under Randomize: a right-click on the sample in the list, or a double-click on it, which opens its effects in the bottom bar with Randomize at their head.",
  stroke:
    "The picked stroke is in hand: its size, its fades and level, mute, reverse, chords, duplicate and delete. The Automate tool draws its level. How often it sounds, and Vary again, are under Randomize: a right-click on the stroke, or a double-click on it, which opens its effects in the bottom bar with Randomize at their head.",
};

/**
 * Above the ruler, one row at every width: the tools, then the settings of
 * what is in hand (the piece, the brush, or the picked stroke), and at its
 * end what of the piece is in view. What has no room is behind More, in the
 * order of `tool-ranks.ts`, so the field stands where it stood whatever is in
 * hand. On a small screen the piece folds behind Piece and the picked stroke
 * has a row of its own.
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
  selectedLook = null,
  selectedCount = 1,
  selectedMixed = false,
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
  turning,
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

  const rowRef = useRef<HTMLDivElement>(null);
  const fold = useBarFold(rowRef, !compact, TOOLS_SHOW_FROM);
  // What is on or set though its cell may be behind More: More then has a dot.
  const lit =
    (inHand === "stroke"
      ? [
          selected?.muted && TOOL_RANKS.mute,
          selected?.reversed && TOOL_RANKS.reverse,
          selectedChords && TOOL_RANKS.chords,
        ]
      : inHand === "piece"
        ? [
            realign !== undefined &&
              realign.value !== "off" &&
              TOOL_RANKS.repeats,
            age > 0 && TOOL_RANKS.age,
            vibe.id !== CLEAN_VIBE && TOOL_RANKS.vibe,
          ]
        : []
    )
      .filter(Boolean)
      .join(" ") || undefined;

  const toolCells = (
    <>
      <div className="al-joined al-tools" role="radiogroup" aria-label="Tool">
        {PAINT_TOOLS.map((entry) => (
          <button
            key={entry.tool}
            type="button"
            role="radio"
            aria-checked={tool === entry.tool}
            title={`${entry.hint} (${entry.usualKey ? `${entry.key}, or ${entry.usualKey}` : entry.key})`}
            onPointerDown={(event) => holdTool(event, entry.tool)}
            onPointerUp={letGoOfTool}
            onPointerCancel={letGoOfTool}
            onClick={() => {
              // The lift that gave a held tool back is followed by its click.
              if (performance.now() - givenBackAtRef.current < GIVEN_BACK_MS)
                return;
              onToolChange(entry.tool);
            }}
            className={`al-cell al-tool ${tool === entry.tool ? "al-cell--on al-cell--here" : ""}`}
            aria-label={entry.label}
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
                  entry.usualKey
                    ? `${entry.key}, or ${entry.usualKey}`
                    : entry.key,
                ),
              ),
            )}
          >
            <ToolGlyph tool={entry.tool} />
            <span className="al-tool__name">{entry.label}</span>
            <kbd className="al-tool__key" aria-hidden="true">
              {entry.key}
            </kbd>
          </button>
        ))}
      </div>
      {/* Drawn where the five are signs alone, on a screen that is touched: the word of the one in hand. */}
      <span className="al-tools__said" aria-hidden="true" data-testid="tool-said">
        {PAINT_TOOLS.find((entry) => entry.tool === tool)?.label}
      </span>
    </>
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
      className={`al-cell ${pencil.on ? "al-cell--on" : ""}`}
      data-testid="pencil-toggle"
      {...infoProps("Pencil", pencil.on ? PENCIL_ON_INFO : PENCIL_OFF_INFO)}
    >
      Pencil
    </button>
  );

  const brushReadout = (
    <div
      className="al-in-hand"
      data-rank={TOOL_RANKS.inHand}
      data-testid="brush-readout"
      {...infoProps(
        "Brush",
        brushName
          ? "The sample the Paint tool lays down. The small stroke before its name has the colour its strokes have on the field. Picking another sample in the browser changes the brush."
          : "No sample is picked as the brush, so the Paint tool has nothing to lay down. Picking a sample in the browser makes it the brush and switches to the Paint tool.",
      )}
    >
      {brushName ? (
        <SoundName
          name={brushName}
          sampleId={brushSampleId}
          colour={brushColour ?? 1}
          kind={brushKind}
        />
      ) : (
        <span className="al-in-hand__none">No brush. Pick a sample.</span>
      )}
    </div>
  );

  // With Select in hand on a picked stroke a press here sizes that stroke, so its size is what is shown;
  // of several that differ, none.
  const sizesStroke = selected !== null && tool === "select";
  const shownRows = !sizesStroke
    ? brushRows
    : selectedMixed
      ? null
      : selected.rows;
  const sizeCells = (
    <BarGroup name="Size" data-rank={TOOL_RANKS.size}>
      <div
        className="al-joined al-sizes"
        role="radiogroup"
        aria-label={sizesStroke ? "Stroke size" : "Brush size"}
        data-mixed={(sizesStroke && selectedMixed) || undefined}
      >
        {SIZES.map((rows) => (
          <button
            key={rows}
            type="button"
            role="radio"
            aria-checked={shownRows === rows}
            title={`${sizesStroke ? "Stroke" : "Brush"} ${rows} ${rows === 1 ? "row" : "rows"} tall`}
            onClick={() => onBrushRowsChange(rows)}
            className={`al-cell ${shownRows === rows ? "al-cell--on al-cell--here" : ""}`}
            data-testid={`brush-size-${rows}`}
            {...infoProps(
              "Brush size",
              brushSizeInfo(rows, sizesStroke, selectedMixed),
            )}
          >
            {rows}
          </button>
        ))}
      </div>
    </BarGroup>
  );

  // What the brush lays next: on a small screen it folds out under Piece with
  // the rest. A wide one has it under Randomize (`randomize.tsx`), in the menu
  // of a stroke or a sample and at the head of a sound's chain.
  const varyCell = compact && vary && (
    <VaryFields
      amounts={vary.amounts}
      onChange={vary.onChange}
      onAgain={vary.onAgain}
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
    <div className="al-proposals" data-testid="proposals-bar">
      <span
        className="al-proposals__count"
        data-rank={TOOL_RANKS.inHand}
        title={proposedTitle}
        role="status"
        data-testid="proposals-count"
        data-past-end={proposedPastEnd}
        {...proposedInfo}
      >
        {proposedLabel(proposed)}
        {/* How many wait past the end is drawn after the buttons where there is room, and read out here either way. */}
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
        className="al-cell"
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
        className="al-cell"
        data-testid="proposals-drop"
        {...infoProps(
          "Drop all",
          "Drops every proposed stroke: the ghosts leave the field. Nothing was painted, so there is nothing to undo, and the agent can read that they were dropped.",
        )}
      >
        Drop all
      </button>
      {proposedPastEnd > 0 && (
        <span
          className="al-proposals__past"
          data-rank={TOOL_RANKS.hints}
          title={proposedTitle}
          aria-hidden="true"
          data-testid="proposals-past-end"
          {...proposedInfo}
        >
          {proposedPastEnd} past the end
        </span>
      )}
    </div>
  );

  const pieceCells = (
    <>
      {length && (
        <LengthField
          bars={length.bars}
          bpm={length.bpm}
          byTempo={length.byTempo}
          onChange={length.onChange}
          onDuplicate={length.onDuplicate}
        />
      )}
      {/* How long it is and when it comes round stand together in the one row; on a small screen's rows the short groups stand first. */}
      {!compact && realign && (
        <RealignField
          realign={realign.value}
          onChange={realign.onChange}
          loopEnabled={realign.loopEnabled}
          braced={realign.braced}
          playhead={realign.playhead}
          meetsEverySec={realign.meetsEverySec}
          lanes={realign.lanes}
        />
      )}
      <VibeField vibe={vibe} onChange={onVibeChange} turning={turning} />
      <DepthField
        depth={depth}
        onChange={onDepthChange}
        turning={turning}
      />
      <AgeField age={age} onChange={onAgeChange} />
      {compact && realign && (
        <RealignField
          realign={realign.value}
          onChange={realign.onChange}
          loopEnabled={realign.loopEnabled}
          braced={realign.braced}
          playhead={realign.playhead}
          meetsEverySec={realign.meetsEverySec}
          lanes={realign.lanes}
        />
      )}
      {seed}
    </>
  );

  // Apart from the rest: at the one row's end, where nothing else that is pressed often stands beside it.
  const deleteCell = selected && (
    <button
      type="button"
      onClick={onDeleteSelected}
      title="Remove the selected stroke (Delete)"
      className="al-cell al-delete"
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
  );

  // The strokes selected with the one this row is about: the row says how many.
  const alsoSelected = selected ? Math.max(0, selectedCount - 1) : 0;
  const strokeCells = selected && (
    <>
      <span
        className="al-in-hand al-in-hand--last"
        data-rank={TOOL_RANKS.inHand}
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
                "Mute, Reverse and Delete work on all of them, and so do Copy, Cut, Duplicate, the arrow keys and a drag on one of them. The size, the fades, the level, how often it sounds and the rest of this row are the one picked last's.",
              )
            : "The sample the selected stroke plays. Everything to its right in this row works on that stroke.",
        )}
      >
        <SoundName
          name={selected.name}
          sampleId={selected.sampleId}
          colour={selectedLook?.colour ?? null}
          kind={selectedLook?.kind ?? null}
        />
        {/* Where the name gives way the count is still whole. */}
        {alsoSelected > 0 && (
          <span className="al-in-hand__count" data-testid="stroke-count">
            <span aria-hidden="true">+{alsoSelected}</span>
            <span className="sr-only"> and {alsoSelected} more</span>
          </span>
        )}
      </span>
      {/* A small screen's row runs on past its edge: there Delete stands after the name, and stays in sight. */}
      {compact && deleteCell}
      {/* With Select in hand the sizes set how tall the picked stroke is. */}
      {!compact && tool === "select" && sizeCells}
      {/* What is grouped for a reader is still the row's own cells, each of which goes behind More by itself. */}
      <div className="contents" data-testid="selection-actions">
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
          shown="out"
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
        {/* In the one row how often it sounds is the stroke's menu's and the chain's (`randomize.tsx`): a row of its own keeps it. */}
        {compact && (
          <ChanceField chance={selected.chance} onChange={onChanceSelected} />
        )}
        {/* In the one row the Automate tool is a few cells to the left: only a row of its own repeats it. */}
        {compact && (
          <button
            type="button"
            aria-pressed={tool === "automate"}
            onClick={onAutomateSelected}
            title="Draw the selected stroke's level with the automate tool (4)"
            className={`al-cell ${tool === "automate" ? "al-cell--on" : ""}`}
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
          className={`al-cell al-mute ${selected.muted ? "al-cell--on" : ""}`}
          data-rank={TOOL_RANKS.mute}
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
          onClick={onDuplicateSelected}
          title={`Duplicate the selected stroke (${shortcutLabel("stroke.duplicate")})`}
          className="al-cell"
          data-rank={TOOL_RANKS.duplicate}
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
        <button
          type="button"
          aria-pressed={selected.reversed}
          onClick={onReverseSelected}
          title="Play the selected stroke backwards (R)"
          className={`al-cell ${selected.reversed ? "al-cell--on" : ""}`}
          data-rank={TOOL_RANKS.reverse}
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
        {compact && vary?.onAgain && (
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
            className={`al-cell ${selectedChords ? "al-cell--on" : ""}`}
            data-rank={TOOL_RANKS.chords}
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
        {onCleanSelected && (
          <button
            type="button"
            onClick={onCleanSelected}
            title="Clean: find the sudden loud parts of this stroke's sound and cut them out of a copy"
            className="al-cell"
            data-rank={TOOL_RANKS.clean}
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
            className="al-cell"
            data-rank={TOOL_RANKS.clearAuto}
            {...infoProps(
              "Clear automation",
              "Removes every level point from the selected stroke, so it plays at one level again. Shown only while the stroke has points.",
            )}
          >
            Clear auto
          </button>
        )}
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
        className="al-fold-room"
        data-testid="paint-toolbar"
        {...infoProps(
          "In hand",
          infoText(
            "The tools for the field, then the settings of what is in hand: the piece, the brush while the Paint tool is picked, or the picked stroke. Follow and the zoom close the row.",
            IN_HAND_INFO[inHand],
          ),
        )}
      >
        <div
          ref={rowRef}
          className="al-toolbar al-fold"
          data-testid="tool-bar"
          data-in-hand={inHand}
          data-lit={lit}
        >
          {toolCells}
          {pencilCell}
          <button
            type="button"
            aria-pressed={inHand === "piece"}
            onClick={() =>
              setPiecePin(
                piecePinned || underPiece === "piece"
                  ? null
                  : { tool, strokeId },
              )
            }
            title={
              inHand === "piece"
                ? "The piece's settings are in this row"
                : "Show the piece's settings in this row: length, repeats, vibe, depth, age and seed"
            }
            className={`al-cell al-gap ${inHand === "piece" ? "al-cell--on" : ""}`}
            data-rank={TOOL_RANKS.piece}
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
            </>
          )}
          {inHand === "stroke" && strokeCells}
          {proposalCells}
          {/* What room is left stands between what is in hand and the row's end. */}
          <span className="al-toolbar__space" aria-hidden="true" />
          {inHand === "stroke" && deleteCell}
          <div className="al-toolbar__view">{view}</div>
          <MoreCell fold={fold} of="tools" testId="tools-more" />
        </div>
      </div>
    );
  }

  return (
    <div
      className="al-toolroom"
      data-testid="paint-toolbar"
      {...infoProps(
        "Paint toolbar",
        "The tools for the field, the brush and its size, and Piece, which opens the piece's settings under them. A picked stroke has a row of its own below.",
      )}
    >
      {/* The tools and Piece, then the brush. Where the field is too narrow for them in one row the brush goes onto the next, so nothing is pushed off the end. */}
      <div
        ref={rowRef}
        className="al-toolbar al-toolrows"
        data-testid="tool-bar"
      >
        {toolCells}
        {pencilCell}
        <button
          type="button"
          aria-expanded={pieceOpen}
          onClick={() => setPieceOpen(!pieceOpen)}
          title={
            pieceOpen
              ? "Fold the piece's settings away"
              : "The piece's settings: length, vibe, depth, age and repeats"
          }
          className={`al-cell ${pieceOpen ? "al-cell--on" : ""}`}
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
        {brushReadout}
        {sizeCells}
        {proposalCells}
        <span className="al-toolbar__space" aria-hidden="true" />
        <div className="al-toolbar__view">{view}</div>
        {pieceOpen && (
          <>
            {/* Folded out under the tools, the piece's settings start a row of their own. */}
            <span className="al-toolrows__break" aria-hidden="true" />
            {pieceCells}
            {varyCell}
          </>
        )}
      </div>
      {selected && (
        <div
          className="al-scrollbar al-strokebar"
          data-testid="stroke-bar"
          {...infoProps(
            "Selected stroke",
            "What can be set on the selected stroke: its fades and its level, automation, mute, reverse, duplicate and delete.",
          )}
        >
          {strokeCells}
        </div>
      )}
    </div>
  );
}
