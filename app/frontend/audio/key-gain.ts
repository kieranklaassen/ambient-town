// What a key press plays at when it carries no velocity (computer keys, the
// on-screen keyboard). The sine core takes the gain as amplitude; a library
// instrument takes it as velocity and leaves headroom for chords. On their
// own here so a render (factory.ts), which also runs in a worker, can read
// them without bringing the engine along.

export const SINE_KEY_GAIN = 0.4
export const INSTRUMENT_KEY_GAIN = 0.8

/**
 * Where the Sine's Gain knob stands in a new piece, when the Sine is picked,
 * and in its presets. Three keys struck as hard as a keyboard strikes and
 * then pressed all the way come to 0.96 of full scale here, and one note is
 * beside the library's instruments still (docs/fingers.md has the figures).
 *
 * It is written in the piece and is not the knob's default, which stays at 1:
 * a piece from before says no Gain, and so it sounds as it did, and one from
 * now says 0.2 to an earlier build too.
 */
export const SINE_GAIN = 0.2
