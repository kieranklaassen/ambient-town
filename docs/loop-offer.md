# A sound longer than the loop

A sound dropped on the field lands cut at the end of the loop where it runs
over it. Where the sound is longer than the whole loop, the page asks once,
in a window in the middle of the dimmed page: **Extend the loop**, or **Keep
the loop**.

- **Extend the loop** makes the piece long enough for the whole sound from
  where its stroke starts, and the stroke as long as the sound. The piece
  still comes round: it is a longer loop, not a sound played once. Nothing
  else moves. It is one undo step, and undo puts the piece and the stroke
  back as the drop left them.
- **Keep the loop** leaves the piece and the stroke as they are, and the
  window goes. Length (Bars, in a piece read by BPM), in the row over the
  field, still makes the piece longer at any time.

## When it asks

After a sound is put on the field whole:

- dragged out of the browser and dropped,
- a sound of the hand carried onto the field in focus mode,
- laid with a click of the brush (a tap of a finger or a pen), which lays
  the whole sound from that point,
- laid with Return on a row of the browser,
- painted by the agent's `add_strokes` with no `durationSec`.

And only while the sound is longer than the whole loop. A sound that fits
in the loop and is cut only because it was dropped late in it is not asked
about. A stroke the brush was dragged over is as long as it was drawn, so
it is not asked about either.

The window is about one stroke, the last one laid whole. It stands for as
long as that stroke is as it was laid: it goes by itself when the stroke
is moved, trimmed, reversed or erased, or the piece is made long enough
some other way (by the agent, or from another station), and it is not
raised again for that stroke. A sound whose audio is still being read is
asked about once its length is known.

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
| The page | A window in the middle of the page, which is dimmed behind it, on every screen and in focus mode alike. Its title names the sound; under it, how long the sound and the piece are and how long the piece would be. Its two answers are two rows tall. Extend the loop is the lit one, and Enter gives it. Keep the loop, Esc and a press on the dimmed page keep the loop |
| The keys | While it asks, the keys are the window's, as with every window over the page: nothing else is done by key or by press until it is answered. The keyboard is on the window and not on an answer, so a space typed as it opens (an agent's stroke can open it mid-sentence) presses nothing. When it closes, the focus goes back where it was |
| The agent | `get_state` has the offer as `timeline.loopOffer` while it is up, and `add_strokes` answers with it; `answer_loop_offer` with `extend` true or false is the two presses |
| A station in control mode | The window is the station's own, and extending is an edit made there, as the piece's length is |

The offer is not saved with the piece and is no undo step: a piece opened
again asks nothing.

## How it is done

`pages/live/loop-offer.ts` is the reckoning, the words and the one stroke
the offer is up for (`LoopOffers`, held beside the arrangement and not in
it). `loopOfferFor` says whether a stroke is up for an offer in a piece and
to how many bars; `Arrangement.extendToHold` is the one step that sets the
piece's length and the stroke's, with the length's own ops, so everything a
change of length carries (the lanes, the realign) goes with it.
`loop-offer-window.tsx` draws the window, from the parts the other windows
over the page are made of. The field says when a click of the brush laid a
whole sound (`onLaidWhole`), and the page asks for that stroke as it does
after a drop.

## Measured, and not

Measured in headless Chromium on the static build, at 1440 by 900, on a
phone's screen (390 by 844, touched) and a tablet's (1024 by 768, touched):
the drop, the window and where it stands, both answers, Enter, Esc and a
press on the dimmed page, undo, Return in the browser, a click and a tap of
the brush, the agent's stroke, a piece read by BPM, and that a short sound,
a stroke the brush was dragged over and a trimmed stroke raise nothing.
Nothing here was heard.
