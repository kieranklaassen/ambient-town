import { modes } from "./modes";
import { voiceLeadingCost, voiceProgression } from "./voiceLeading";

export const keys = [
  "C",
  "C♯",
  "D",
  "E♭",
  "E",
  "F",
  "F♯",
  "G",
  "A♭",
  "A",
  "B♭",
  "B",
];
export const scales = [
  [0, 2, 3, 5, 7, 8, 10],
  [0, 2, 4, 5, 7, 9, 11],
  [0, 2, 3, 5, 7, 9, 10],
];
export const defaults: Record<string, number> = {
  enabled: 1,
  root: 2,
  scale: 0,
  style: 1,
  degree1: 0,
  degree2: 5,
  degree3: 2,
  degree4: 6,
  color: 0,
  chordColor1: -1,
  chordColor2: -1,
  chordColor3: -1,
  chordColor4: -1,
  octave: 3,
  rhythm: 0,
  bars: 0,
  width: 60,
  gate: 90,
  swing: 0,
  strum: 18,
  humanize: 8,
  velocity: 88,
  voiceLeading: 1,
  preview: 0,
  tempo: 118,
  previewGain: -9,
};
export const getDegrees = (p: Record<string, number>) => [
  p.degree1,
  p.degree2,
  p.degree3,
  p.degree4,
];
export const noteName = (note: number) =>
  `${keys[note % 12]}${Math.floor(note / 12) - 1}`;
const scaleNote = (degree: number, scale: number[]) =>
  scale[((degree % 7) + 7) % 7] + 12 * Math.floor(degree / 7);

export const colorOptions = [
  { value: 0, label: "Triad" },
  { value: 4, label: "Sus 2" },
  { value: 5, label: "6th" },
  { value: 2, label: "7th" },
  { value: 1, label: "Add 9" },
  { value: 3, label: "9th" },
];
export const partColors = [
  { value: 0, label: "Spare" },
  { value: 2, label: "Full" },
  { value: 3, label: "Bells" },
];
export function chordColor(p: Record<string, number>, step: number) {
  const color = p[`chordColor${step + 1}`] ?? -1;
  return color < 0 ? (p.style === 2 ? 0 : p.color) : color;
}

// Compose degrees from weighted harmonic relationships, not a library of progression templates.
// Replacing a chord considers both its neighbours and always leaves the other three untouched.
export function sampleDegrees(
  p: Record<string, number>,
  replace: number | null = null,
  random = Math.random,
) {
  const original = getDegrees(p);
  const result = [...original];
  const scale = scales[p.scale];
  const mode = modes.find((mode) => mode.id === p.style) ?? modes[1];
  const triad = (degree: number) =>
    [0, 2, 4].map((offset) => scale[(degree + offset) % 7]);
  const common = (a: number, b: number) =>
    triad(a).filter((note) => triad(b).includes(note)).length;
  const relation = (a: number, b: number) => {
    const motion = mode.linearMotion ? Math.abs(b - a) : (b - a + 7) % 7;
    return mode.movement[motion] + common(a, b) * mode.sharedToneWeight;
  };
  for (const index of replace === null ? [0, 1, 2, 3] : [replace]) {
    const color = chordColor(p, index);
    const previous = result[(index + 3) % 4];
    const next = result[(index + 1) % 4];
    const weights = scale.map((_, candidate) => {
      if (candidate === original[index]) return 0;
      if ((replace !== null || index > 0) && candidate === previous) return 0;
      if ((replace !== null || index === 3) && candidate === next) return 0;
      const fifth = scaleNote(candidate + 4, scale) - scale[candidate];
      if (p.style !== 2 && fifth === 6) return 0;
      // Keep extended/suspended chords open: avoid a semitone above the root.
      if (
        p.style !== 2 &&
        [1, 3, 4].includes(color) &&
        scaleNote(candidate + 1, scale) - scale[candidate] === 1
      )
        return 0;
      let weight =
        index === 0 && replace === null
          ? candidate === 0
            ? 10
            : candidate === 5
              ? 6
              : 2
          : relation(previous, candidate);
      if (replace !== null || index === 3) weight += relation(candidate, next);
      return weight;
    });
    let choice =
      Math.min(0.999999999, Math.max(0, random())) *
      weights.reduce((a, b) => a + b, 0);
    const selected = weights.findIndex((weight) => {
      choice -= weight;
      return weight > 0 && choice < 0;
    });
    result[index] = selected < 0 ? original[index] : selected;
  }
  return result;
}

// Evaluate the pitches that will sound, including the last-to-first connection.
// These weights are musical preferences, not a claim of strict counterpoint.
export function progressionCost(p: Record<string, number>, degrees: number[]) {
  const voices = voiceChords({ ...p, ...degreeParameters(degrees) });
  let cost = 0;
  const top = voices.map((chord) => chord[chord.length - 1]);
  const melody =
    p.style === 2 ? degrees.map((degree) => scales[p.scale][degree]) : top;
  for (let i = 0; i < 4; i++) {
    const next = (i + 1) % 4,
      after = (i + 2) % 4;
    if (p.style !== 2)
      cost +=
        voiceLeadingCost(voices[i], voices[next]) * (p.style === 1 ? 1 : 0.7);
    const motion = melody[next] - melody[i];
    const following = melody[after] - melody[next];
    cost += Math.abs(motion) * (p.style === 2 ? 5 : 2);
    cost += Math.max(0, Math.abs(motion) - (p.style === 2 ? 2 : 5)) ** 2 * 4;
    // A leap has a stronger sense of balance when followed by a small return.
    if (
      Math.abs(motion) > 4 &&
      (Math.sign(motion) === Math.sign(following) || Math.abs(following) > 2)
    )
      cost += 12;
  }
  const variety = new Set(degrees).size;
  cost += Math.max(0, 3 - variety) * (p.style === 2 ? 8 : 20);
  if (p.style !== 2 && !degrees.includes(0)) cost += p.style === 0 ? 18 : 8;
  return cost;
}

export const degreeParameters = (degrees: number[]) =>
  Object.fromEntries(degrees.map((degree, i) => [`degree${i + 1}`, degree]));

export function generateDegrees(
  p: Record<string, number>,
  replace: number | null = null,
  random = Math.random,
) {
  // Occasionally keep a single proposal so discovery does not collapse into a
  // small set of minimum-motion loops. Even these obey the harmonic sampler.
  const budget = random() < 0.25 ? 1 : 4;
  let best: number[] = getDegrees(p),
    cost = Infinity;
  const seen = new Set<string>();
  // A fixed budget keeps this on the UI thread; no search enters the audio callback.
  for (let attempt = 0; attempt < budget; attempt++) {
    const candidate = sampleDegrees(p, replace, random);
    const key = candidate.join(",");
    if (seen.has(key)) continue;
    seen.add(key);
    const score = progressionCost(p, candidate);
    if (score < cost) {
      best = candidate;
      cost = score;
    }
  }
  return best;
}

export function chordLabel(
  p: Record<string, number>,
  degree: number,
  step = 0,
  bass?: number,
) {
  const label = harmonicLabel(p, degree, step);
  const root = (p.root + scales[p.scale][degree]) % 12;
  return p.style !== 2 && bass !== undefined && bass % 12 !== root
    ? `${label}/${keys[bass % 12]}`
    : label;
}

function harmonicLabel(
  p: Record<string, number>,
  degree: number,
  step: number,
) {
  const scale = scales[p.scale];
  if (p.style === 2) {
    const pair = tintinnabuliNotes(p, degree);
    return `${keys[pair[2] % 12]} · ${keys[pair[1] % 12]}`;
  }
  const interval = (offset: number) =>
    scaleNote(degree + offset, scale) - scale[degree];
  const diminished = interval(4) === 6,
    minor = interval(2) === 3;
  const root = keys[(p.root + scale[degree]) % 12];
  const color = chordColor(p, step);
  if (color === 4) return root + (diminished ? "sus2♭5" : "sus2");
  if (color === 0) return root + (diminished ? "dim" : minor ? "m" : "");
  if (color === 5)
    return (
      root +
      (diminished ? "dim" : minor ? "m" : "") +
      (interval(5) === 8 ? "(♭6)" : "6")
    );
  const ninth = interval(8) === 13 ? "♭9" : "9";
  if (color === 1)
    return root + (diminished ? "dim" : minor ? "m" : "") + `(add${ninth})`;
  if (diminished) return root + (color === 3 ? `ø7(${ninth})` : "ø7");
  return (
    root +
    (minor ? "m" : interval(6) === 11 ? "maj" : "") +
    (color === 3 ? (ninth === "♭9" ? "7(♭9)" : "9") : "7")
  );
}
export function roman(scale: number, degree: number) {
  return (
    scale === 1
      ? ["I", "ii", "iii", "IV", "V", "vi", "vii°"]
      : scale === 2
        ? ["i", "ii", "III", "IV", "v", "vi°", "VII"]
        : ["i", "ii°", "III", "iv", "v", "VI", "VII"]
  )[degree];
}

// A melody note and the nearest strictly lower tonic-triad note above a tonic bass.
function tintinnabuliNotes(p: Record<string, number>, degree: number) {
  const base = 12 * (p.octave + 1) + p.root;
  const scale = scales[p.scale];
  const melody = base + 12 + scale[degree];
  let tintinnabuli = melody - 1;
  while (![0, scale[2], scale[4]].includes((tintinnabuli - base) % 12))
    tintinnabuli--;
  return [base, tintinnabuli, melody];
}

// Browser-only voicing preview. Native views receive the engine's notes. Parity-tested against C++.
export function voiceChords(p: Record<string, number>): number[][] {
  const result: number[][] = [];
  const base = 12 * (p.octave + 1) + p.root,
    scale = scales[p.scale];
  for (const [step, degree] of getDegrees(p).entries()) {
    const color = chordColor(p, step);
    if (p.style === 2) {
      const notes = tintinnabuliNotes(p, degree);
      const count = color === 0 ? 3 : color === 3 ? 5 : 4;
      for (let note = base + 1; notes.length < count; note++) {
        if (
          [0, scale[2], scale[4]].includes((note - base) % 12) &&
          !notes.includes(note)
        )
          notes.push(note);
      }
      result.push(notes.sort((a, b) => a - b));
      continue;
    }
    const count = color === 0 || color === 4 ? 3 : color === 3 ? 5 : 4;
    const intervals = [
      0,
      color === 4 ? 1 : 2,
      4,
      color === 1 ? 8 : color === 5 ? 5 : 6,
      8,
    ].slice(0, count);
    const notes = intervals.map(
      (interval) => base + scaleNote(degree + interval, scale),
    );
    result.push(notes);
  }
  return voiceProgression(
    result,
    base,
    p.width,
    !!p.voiceLeading && p.style !== 2,
  );
}
