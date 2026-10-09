// Searching a picker: the effect picker, the instrument and preset picker and
// the browser's lists all match the same way, so a word finds the same things
// wherever it is typed. The matching is live-mix's, which its own pick list
// searches with; this file is the name the app's lists know it by.
export {
  matchRanges,
  queryWords,
  searchRows,
  searchScore,
  type MatchRange,
  type Searchable,
} from '@kieranklaassen/live-mix/react'
