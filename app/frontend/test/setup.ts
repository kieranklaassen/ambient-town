// Run before every test file.
//
// A new piece is drawn a start of its own in the app (`audio/piece-start.ts`).
// Under the test runner it is the plain piece, so a test that counts on what a
// piece starts with does not depend on chance. A test of the start hands its
// own numbers in with `setStartChance`.

import { setStartChance } from '@/audio/start-chance'

import './pro-stand-in'

setStartChance(null)
