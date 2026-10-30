// The picture of Grains: the open sound as a wave, and the grains that are
// sounding as marks on it. Pure: no Web Audio and no page.
//
// The grain device (`grain-synth` in live-mix) does not say where its grains
// are, so the marks are worked out here by the device's own rules, from the
// same settings: a grain is born every Size / Density, lasts Size, and
// starts within Spray² / 2 of the sound's length either side of the spot.
// Which way each one falls is drawn by chance in the device and by chance
// here: the picture shows how wide and how thick the cloud is, not the very
// grains that sound.

/** How many columns the wave of the open sound is drawn in. */
export const GRAIN_WAVE_COLUMNS = 300

/** The highest sample, either side, of each column of a sound: 0 to 1. */
export function grainWave(channels: readonly Float32Array[], columns = GRAIN_WAVE_COLUMNS): Float32Array {
  const frames = channels[0]?.length ?? 0
  const wave = new Float32Array(columns)
  if (frames === 0) return wave
  // A long sound is read in strides: a picture needs no more.
  const stride = Math.max(1, Math.floor(frames / (columns * 256)))
  for (let column = 0; column < columns; column += 1) {
    const from = Math.floor((column / columns) * frames)
    const to = Math.max(from + 1, Math.floor(((column + 1) / columns) * frames))
    let peak = 0
    for (const channel of channels) {
      for (let index = from; index < to; index += stride) peak = Math.max(peak, Math.abs(channel[index]!))
    }
    wave[column] = Math.min(1, peak)
  }
  return wave
}

/** The wave as one `d` attribute on a field 100 wide and 100 high, mirrored about its middle. */
export function grainWavePath(wave: Float32Array): string {
  let d = ''
  for (let column = 0; column < wave.length; column += 1) {
    const reach = Math.max(0.5, wave[column]! * 46)
    const x = (((column + 0.5) / wave.length) * 100).toFixed(2)
    d += `M${x} ${(50 - reach).toFixed(1)}V${(50 + reach).toFixed(1)}`
  }
  return d
}

export interface GrainCloud {
  /** Where the grains are taken from, 0 to 1 through the sound. */
  spot: number
  /** How long a grain lasts, in seconds. */
  sizeSec: number
  /** How many grains overlap. */
  density: number
  /** 0 to 1: how far from the spot a grain may start. */
  spray: number
  /** How long the open sound is, in seconds. */
  durationSec: number
  /** How fast a grain reads the sound: 1 at the sound's own pitch, 2 an octave up. */
  speed: number
}

/** A grain that is sounding: where it reads the sound now, and how loud it is in its fade. */
export interface GrainMark {
  /** 0 to 1 through the sound. */
  at: number
  /** 0 to 1: a grain fades in and out as a bell. */
  level: number
}

/** A number from 0 to 1 that is always the same for the same grain. */
function chance(grain: number): number {
  let state = (Math.imul(grain | 0, 0x9e3779b1) ^ 0x85ebca6b) >>> 0
  state = Math.imul(state ^ (state >>> 15), 0x2c1b3c6d) >>> 0
  state = Math.imul(state ^ (state >>> 12), 0x297a2d39) >>> 0
  return ((state ^ (state >>> 15)) >>> 0) / 0x100000000
}

/** How far either side of the spot a grain may start, as a share of the sound: the device's rule. */
export function sprayReach(spray: number): number {
  return spray * spray * 0.5
}

/** The grains sounding `sec` seconds after the cloud began. */
export function grainMarks(sec: number, cloud: GrainCloud): GrainMark[] {
  const { spot, sizeSec, density, spray, durationSec, speed } = cloud
  if (!(sizeSec > 0) || !(density > 0) || !(durationSec > 0) || sec < 0) return []
  const every = sizeSec / density
  const newest = Math.floor(sec / every)
  const oldest = Math.max(0, Math.floor((sec - sizeSec) / every) + 1)
  const marks: GrainMark[] = []
  for (let grain = oldest; grain <= newest; grain += 1) {
    const age = (sec - grain * every) / sizeSec
    if (age < 0 || age >= 1) continue
    const start = spot + (chance(grain) * 2 - 1) * sprayReach(spray)
    const at = start + (age * sizeSec * speed) / durationSec
    marks.push({ at: Math.min(1, Math.max(0, at)), level: Math.sin(Math.PI * age) ** 2 })
  }
  return marks
}

/** The marks as `d` attributes by how loud they are, faint, middling and full, on a field 100 wide and 100 high. */
export function grainMarkPaths(marks: readonly GrainMark[]): [string, string, string] {
  const paths: [string, string, string] = ['', '', '']
  for (const mark of marks) {
    const reach = 10 + mark.level * 36
    const x = (mark.at * 100).toFixed(2)
    paths[mark.level < 0.34 ? 0 : mark.level < 0.67 ? 1 : 2] += `M${x} ${(50 - reach).toFixed(1)}V${(50 + reach).toFixed(1)}`
  }
  return paths
}
