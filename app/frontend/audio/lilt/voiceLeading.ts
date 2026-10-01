// Mirrors the fixed-storage native solver; parity tests compare both implementations.
const pitchClass = (note: number) => ((note % 12) + 12) % 12;
export function voiceLeadingCost(from: number[], to: number[]) {
  const small = Math.min(from.length, to.length),
    large = Math.max(from.length, to.length);
  let best = Infinity;
  for (let mask = 0; mask < 1 << (large - 2); mask++) {
    const selected = [0];
    for (let bit = 0; bit < large - 2; bit++)
      if (mask & (1 << bit)) selected.push(bit + 1);
    selected.push(large - 1);
    if (selected.length !== small) continue;
    const a = from.length <= to.length ? from : selected.map((i) => from[i]);
    const b = from.length <= to.length ? selected.map((i) => to[i]) : to;
    let cost = (large - small) * 8;
    for (let i = 0; i < small; i++) {
      const distance = Math.abs(b[i] - a[i]);
      cost +=
        distance * (i === 0 ? 2 : 3) +
        Math.max(0, distance - 5) * 4 +
        Math.max(0, distance - 12) * 8;
      if (distance === 0) cost -= 12;
      else if (pitchClass(a[i]) === pitchClass(b[i])) cost += 12;
      for (let j = i + 1; j < small; j++) {
        const first = pitchClass(a[j] - a[i]),
          last = pitchClass(b[j] - b[i]);
        const similar =
          Math.sign(b[i] - a[i]) !== 0 &&
          Math.sign(b[i] - a[i]) === Math.sign(b[j] - a[j]);
        if (similar && first === last && (last === 0 || last === 7))
          cost += 160;
        if (
          i === 0 &&
          j === small - 1 &&
          similar &&
          (last === 0 || last === 7) &&
          Math.abs(b[j] - a[j]) > 2
        )
          cost += 24;
        if (b[i] >= a[j] || b[j] <= a[i]) cost += 24;
      }
    }
    best = Math.min(best, cost);
  }
  return best;
}
export function spreadChord(raw: number[], width: number) {
  const chord = [...raw];
  if (width >= 25) chord[0] -= 12;
  if (width >= 50) chord[chord.length - 1] += 12;
  if (width >= 80) chord[chord.length - 2] += 12;
  return chord.sort((a, b) => a - b);
}
function registerCost(chord: number[], base: number, width: number) {
  const bass = base - (width >= 25 ? 12 : 0),
    top = base + 12 + (width >= 50 ? 12 : 0);
  let cost =
    Math.abs(chord[0] - bass) * 2 + Math.abs(chord[chord.length - 1] - top);
  for (let i = 1; i + 1 < chord.length; i++)
    cost += Math.max(0, chord[i + 1] - chord[i] - 16) * 2;
  return cost;
}
export function voicingOptions(raw: number[], base: number, width: number) {
  const literal = spreadChord(raw, width);
  const result = [{ notes: literal, cost: registerCost(literal, base, width) }];
  const bassInversion = [...raw];
  for (let bassRotation = 0; bassRotation < raw.length; bassRotation++) {
    const inversion = [...bassInversion];
    for (let rotation = 0; rotation < raw.length - 1; rotation++) {
      for (const shift of [-24, -12, 0, 12])
        for (const bassShift of [-24, -12, 0])
          for (let drop = 0; drop < (raw.length >= 4 ? 2 : 1); drop++) {
            let candidate = inversion.map(
              (note, i) => note + (i ? shift : bassShift),
            );
            if (drop) candidate[raw.length - 2] -= 12;
            candidate = [
              candidate[0],
              ...candidate.slice(1).sort((a, b) => a - b),
            ];
            if (candidate[1] <= candidate[0]) continue;
            candidate = spreadChord(candidate, width);
            const low = base - (width >= 25 ? 12 : 0);
            if (
              candidate[0] < low - 9 ||
              candidate[0] > low + 9 ||
              candidate[1] < base - 5 ||
              candidate[raw.length - 1] > base + 36
            )
              continue;
            if (
              candidate[0] < 0 ||
              candidate[raw.length - 1] > 127 ||
              candidate.some((note, i) => i > 0 && note <= candidate[i - 1])
            )
              continue;
            if (
              result.some((option) =>
                option.notes.every((note, i) => note === candidate[i]),
              )
            )
              continue;
            const cost = registerCost(candidate, base, width);
            let slot = result.length;
            if (result.length === 16) {
              slot = 1;
              for (let i = 2; i < 16; i++)
                if (result[i].cost > result[slot].cost) slot = i;
              if (cost >= result[slot].cost) continue;
            }
            result[slot] = { notes: candidate, cost };
          }
      inversion[1] += 12;
      inversion.splice(
        1,
        raw.length - 1,
        ...inversion.slice(1).sort((a, b) => a - b),
      );
    }
    bassInversion[0] += 12;
    bassInversion.sort((a, b) => a - b);
  }
  return result;
}
export function voiceProgression(
  raw: number[][],
  base: number,
  width: number,
  enabled: boolean,
) {
  let result = raw.map((chord) => spreadChord(chord, width));
  if (!enabled) return result;
  const options = raw.map((chord) => voicingOptions(chord, base, width));
  const costs = options.map((choices, step) =>
    choices.map((from) =>
      options[(step + 1) % 4].map((to) =>
        voiceLeadingCost(from.notes, to.notes),
      ),
    ),
  );
  let best = Infinity;
  for (let first = 0; first < options[0].length; first++) {
    let previous = options[0].map((choice, i) =>
      i === first ? choice.cost : Infinity,
    );
    const parents: number[][] = [[], [], [], []];
    for (let step = 1; step < 4; step++) {
      const next = options[step].map(() => Infinity);
      for (let b = 0; b < options[step].length; b++)
        for (let a = 0; a < options[step - 1].length; a++) {
          const cost =
            previous[a] + costs[step - 1][a][b] + options[step][b].cost;
          if (cost < next[b]) {
            next[b] = cost;
            parents[step][b] = a;
          }
        }
      previous = next;
    }
    for (let last = 0; last < options[3].length; last++) {
      const cost = previous[last] + costs[3][last][first];
      if (cost >= best) continue;
      best = cost;
      result = [[], [], [], []];
      let chosen = last;
      for (let step = 3; step >= 0; step--) {
        result[step] = options[step][chosen].notes;
        chosen = parents[step][chosen];
      }
    }
  }
  return result;
}
