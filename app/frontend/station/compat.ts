// The number two stations pair on.
//
// A station attaches to a main station only when both carry the same
// `STATION_COMPAT`. It is not the build: the engine's pin moves several times
// a day and the Mac app is built by hand, so two honest builds seldom match.
// They pair as long as they say the same messages to each other and read and
// write the same piece.
//
// The number is raised by hand, and `compat.test.ts` says when: it keeps a
// fingerprint of what the number stands for, and fails with a sentence when
// that has changed and the number has not. A station with another number is
// listed and never paired with, and the lower number is the older build, the
// one to reload or update (`roster.ts`).
//
// What came in under a number that no released build had yet is part of what
// that number means. Under 12 that is also the desk of the mix: the strips of
// a desk in the chains (`audio/desk-strip.ts`), and `score.meta.desk`, which
// keeps the desk before. A build without them paints a new sound with no strip.

/** Raised whenever a message between stations, an operation on the piece, or what a build writes into a piece changes. */
export const STATION_COMPAT = 12
