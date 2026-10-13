# A sound longer than the loop

A sound dropped on the field lands cut at the end of the loop where it runs
over it. Where the sound is longer than the whole loop, the page asks once:
**Extend the loop**, or **Keep the loop**.

- **Extend the loop** makes the piece long enough for the whole sound from
  where its stroke starts, and the stroke as long as the sound. The piece
  still comes round: it is a longer loop, not a sound played once. Nothing
  else moves. It is one undo step, and undo puts the piece and the stroke
  back as the drop left them.
- **Keep the loop** leaves the piece and the stroke as they are, and the
  note goes. Length (Bars, in a piece read by BPM), in the row over the
  field, still makes the piece longer at any time.

## When it asks

After a sound is put on the field whole:

- dragged out of the browser and dropped,
- a sound of the hand carried onto the field in focus mode,
- laid with Return on a row of the browser,
- painted by the agent's `add_strokes` with no `durationSec`.

And only while the sound is longer than the whole loop. A sound that fits
in the loop and is cut only because it was dropped late in it is not asked
about. A stroke painted with the brush is as long as it was drawn, so it is
not asked about either.

The note is about one stroke, the last one dropped. It stands for as long
as that stroke is as the drop left it: it goes by itself when the stroke is
moved, trimmed, reversed or erased, or the piece is made long enough some
other way, and it is not raised again for that stroke. A sound whose audio
is still being read is asked about once its length is known.

## How long the piece gets

The first whole bar that holds the sound from where its stroke starts. A
sound 16 seconds long dropped at the start of a piece of 4 seconds (two bars
of four at 120) makes it 16 seconds, eight bars; dropped two seconds in, 18
seconds, nine bars. The sum is the same in a piece read by time and one read
by BPM: a piece is whole bars underneath either way, and one read by time
says the seconds.

A piece is 256 bars of four at most. A sound longer than that from where
its stroke starts is offered the longest piece there is, and the info view
says that it is still cut at the end.

## Where it is

| | |
|---|---|
| The page | A note on the foot of the field, at the right. In focus mode, among the notes of the bar under the field. Under a finger it is 40px tall with its words on two lines |
| Find (Mod+K) | "Extend the loop to hold …" and "Keep the loop: leave … cut at its end", in Piece, while the note asks. Neither has a key: Live has none for this |
| The agent | `get_state` has the offer as `timeline.loopOffer` while it is up, and `add_strokes` answers with it; `answer_loop_offer` with `extend` true or false is the two presses |
| A station in control mode | The note is the station's own, and extending is an edit made there, as the piece's length is |

The note is not saved with the piece and is no undo step: a piece opened
again asks nothing.

## How it is done

`pages/live/loop-offer.ts` is the reckoning, the words and the one stroke
the offer is up for (`LoopOffers`, held beside the arrangement and not in
it). `loopOfferFor` says whether a stroke is up for an offer in a piece and
to how many bars; `Arrangement.extendToHold` is the one step that sets the
piece's length and the stroke's, with the length's own ops, so everything a
change of length carries (the lanes, the realign) goes with it.
`loop-offer-note.tsx` draws the note.

## Measured, and not

Measured in headless Chromium on the static build, at 1440 by 900, on a
phone's screen (390 by 844, touched) and a tablet's (1024 by 768, touched):
the drop, the note and where it stands, both presses, undo, Return in the
browser, the agent's stroke, a piece read by BPM in 3/4, Find's rows, and
that a short sound and a trimmed stroke raise nothing. Nothing here was
heard.
