# Lilt, vendored

The chord generator of Lilt, Kieran's JUCE chord plugin in the kkfonie repo.

`modes.ts`, `music.ts` and `voiceLeading.ts` are Lilt's own files of the same
names (`Lilt/WebUI/src/` in kkfonie), copied at commit `808719d` and not
changed. Lilt stays the source: to take in a newer Lilt, copy the three files
again and update the hashes in `lilt.test.ts`, which fails on any other edit.
They keep Lilt's formatting and file names for that reason.

`engine-fixtures.json` is what Lilt's C++ engine (`Lilt/Source/ChordEngine.h`)
emits for six settings, rendered by `engine-fixtures.cpp` at the same commit.
`../chord-engine.ts` is this app's port of that engine and
`../chord-engine.test.ts` holds it to the fixtures, sample for sample.

What the app adds lives outside this folder: `../chords.ts` (the app's choices
mapped onto Lilt's parameters, and three more scale rows appended to Lilt's
table, the grid of chords to swap to, hold and drift) and `../chord-player.ts`
(the timer that plays the chords). `../chord-engine.ts` departs from Lilt's
engine in one more way than `join`: a chord that sounds is struck again only
when its own place changes, not when a neighbour's swap would respace it.
