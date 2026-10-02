// What a key press plays at when it carries no velocity (computer keys, the
// on-screen keyboard). The sine core takes the gain as amplitude; a library
// instrument takes it as velocity and leaves headroom for chords. On their
// own here so a render (factory.ts), which also runs in a worker, can read
// them without bringing the engine along.

export const SINE_KEY_GAIN = 0.4
export const INSTRUMENT_KEY_GAIN = 0.8
