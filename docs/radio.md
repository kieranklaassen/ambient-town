# The Radio: the Square, playing without end

The **Radio** is one page of the site, at `/radio`. It plays every audio piece published on the Square ([publishing.md](publishing.md)), and the recording of every playable piece that was published with one, one into the next, and it does not end. Anyone can open it, with no account and no early access code, as anyone can open the Square. Nothing is made for it and nothing is stored for it: a piece is on the Radio from the moment it is published, and off it from the moment it is taken down.

The page is meant to be left open. It shows what plays, what follows, and a field that the sound paints while it plays.

The Radio also has an address of its own, `radio.ambient.town`, where it is the front page. That address is not set up yet: the site's side of it is built, and the two things that are left are the owner's, on the machine that deploys ("The address of its own", below).

## The words

- **The Radio** is the page and what it plays. Its name is written in `app/frontend/lib/radio.ts` and `RadiosController::TITLE`, and nowhere else.
- **Tune in** is the first press. A browser lets sound start in a press and not before, so the page plays nothing, and asks the server for no audio, until then.
- **The field** is the painted part of the page.
- **A round** is every piece played once.

"Station" is taken: it is one account open in several places ([stations.md](stations.md)). Nothing here is called that.

## Listening

Before the first press the page says what the Radio is and how many pieces it has, over the field's empty grid, with **Tune in**.

After the press a strip stands at the foot of the window with the piece's cover, its title, its maker, and two times: how long the piece has been on the air, and how long it is on the air in all ("A turn on the air", below). The title leads to the piece's page on the Square, in a tab of its own, so the Radio goes on. Beside them are two presses, **Play or Pause** and **Skip**, and at widths over 860 pixels the piece that follows. A thin line along the head of the strip fills as the piece's turn runs out.

- **Skip** goes to the next piece at once: the next comes up as the playing one goes down, over 3 seconds.
- **Pause** stops the sound where it is, and **Play** goes on from there. A crossfade that was under way is not held: it runs out during the pause, and Play goes on with the new piece.
- **Space** plays and pauses, and the **right arrow** skips, wherever the keyboard is but on a link or a button of its own.
- The system's own controls work too: the media keys, the lock screen of a phone and the widget of a desktop show the piece and its cover, and play, pause and next do what the page's presses do.

The tab's title is the piece that plays.

With nothing published, the page says so and says where a piece is published from. If every piece was tried and none could be played (the server cannot be reached, or the pieces are gone) the page says that, with **Try again**.

## The order

A round is every piece once, in an order drawn by lot. When a round is out another is drawn, and it never begins with the piece the last one ended on. With one piece published, that piece plays again and again. Every listener's order is their own: the Radio is not one broadcast that everyone hears the same moment of.

The page asks the server for the list again when a piece begins and the list is more than five minutes old. A piece published since is put into the round that is under way, at a place drawn by lot, so it is heard before the round is out. A piece taken down leaves the round. One that is playing when it is taken down plays on for as long as the browser has its file, and is passed over where that runs out.

The list holds the newest 500 pieces. Past that many the oldest are not played.

## A turn on the air

Each piece is on the air for a turn of three to six minutes, drawn by lot as the piece comes on. The length of the piece does not decide it:

- **A piece longer than its turn** gives way to the next when the turn is out. It plays from its start, and what is past the turn is not heard that time round.
- **A piece shorter than its turn** is begun again, crossed into itself as it would cross into another piece, and again, until the turn is out. Nothing a listener is shown changes when it does: the same title stands, and no line is drawn on the field.
- **The turn gives by a minute either way**, so that it ends with the piece's own end where that is near. A piece is not cut off within a minute of its end, and is not begun again with less than a minute of its turn to come. A piece shorter than two minutes is begun again for as little as half its own length, so that its turn ends near where it was drawn. So a piece of four minutes drawn a turn of three and a half plays whole, and one of 50 seconds drawn four minutes plays six times, which comes to just under four minutes.

The strip's second time is how long the piece is on the air in all, counted through to the pass it ends in.

## One piece into the next

A piece gives way to the next over 16 seconds: the next starts under it and comes up as it goes down, along the curve that keeps the two together as loud as either (a sine up, a cosine down). A crossfade takes a quarter of a piece at most, so a piece of 40 seconds crosses over 10, into another piece or into itself. The next piece is asked of the server 20 seconds before it is to sound.

The crossfade ends where the piece gives way: with its turn, or with its own end. A piece that cannot be played is passed over, and the next plays in its place.

Nothing is changed in a piece. The Radio does not match loudness between pieces, and a piece exported quietly plays quietly.

## The field

The field moves under a playhead that stands still, as the instrument's own field does, at 10 pixels a second with a line every 8 seconds. At the playhead the sound lays down strokes: the spectrum is read in sixteen rows, equal steps of pitch from 40 Hz at the foot to 12 kHz at the top, and each row that sounds paints a stroke as thick as it is loud. A held tone is a long stroke, a swell is one that thickens and thins, and a quiet piece paints thin. The strokes are in the theme's five brush colours, from the lowest rows to the highest, and are carried off to the left with the seconds.

Where one piece gave way to the next a line stands with the piece's title, as a marker does on the instrument. The piece that follows is on the field too, as a dashed line with its title that comes in from the right and reaches the playhead as the crossfade starts.

What is painted is what is heard: the two decks are read after their levels, so a crossfade paints both pieces, one thinning as the other thickens. How thick a stroke is goes by how loud its row is beside the loudest row of the last while, and not by an absolute level, so a quiet piece is not an empty field.

The field is drawn on a canvas by frame, outside React. A tab that is not looked at draws nothing, and the stretch it missed is left unpainted when it is looked at again. The music does not depend on frames and plays on.

The look is the landing page's and the Square's: the graphite theme, the same bar, type, cells and labels. No colour is written in the Radio's own stylesheet.

## The addresses

| Address | What it is |
|---|---|
| `/radio` | The page. |
| `/radio/pieces` | The list as JSON, which the page asks for again while it plays. |
| `/square/<slug>/audio`, `/cover`, `/cover-small` | The Square's own, which the page plays and shows. |

The list holds, of each piece, its title, its maker's name, its length, and where its page, its audio and its covers are. It holds no email address, no uid and no row number.

The page and its list stand in front of early access and of sign-in, and no cookie is sent with either. With `AMBIENT_OWNER_ONLY=true` both are behind the code and the sign-in, as the Square is. The page is not rendered on the server: it is a canvas and a sound, and its head (title, description, the tags a link's preview reads) is written by the server without waiting for a script.

The Square's top bar has a link to the Radio. The landing page has none: it is left as it is.

## The address of its own

`radio.ambient.town` is the Radio's own address. What is built:

- A host is the Radio's when its name begins with `radio.` and the rest of the name is one of the site's own host names (`APP_HOSTS`, which Kamal fills from `KAMAL_PROXY_HOSTS`). No setting of its own names it (`app/models/radio_address.rb`).
- There the Radio is the front page, `/`. Its list, the audio and the covers of the pieces, and the health check are answered there as they are at the site. The audio has to be: a browser hands sound from another address to the page's mix as silence.
- Every other address there is sent to the same address at the site (`radio.ambient.town/square` to `ambient.town/square`), so the site is not found a second time under the Radio's name and nobody signs in there. `/radio` there is sent to `/`.
- At `ambient.town` nothing is different, and `/radio` stays.

Until the host name is one the proxy answers for, no request can come by it, so this part does nothing.

What is left, which only the owner's machines can do:

1. **DNS.** Give `radio.ambient.town` an `A` record with the server's address, the same one `ambient.town` has.
2. **The proxy.** In `.kamal/deploy.env` on the machine that deploys, add the name to the proxy's hosts:

   ```
   KAMAL_PROXY_HOSTS=ambient.town,radio.ambient.town
   ```

3. **Deploy.** `bin/kamal deploy`. The proxy asks Let's Encrypt for the certificate once the name resolves to the server, so do step 1 first and give it a few minutes.

To check it:

```bash
curl --silent --output /dev/null --write-out "%{http_code}\n" https://radio.ambient.town/
curl --silent --output /dev/null --write-out "%{http_code} %{redirect_url}\n" https://radio.ambient.town/square
```

print `200`, and `302 https://ambient.town/square`.

To take it back, take the name out of `KAMAL_PROXY_HOSTS` and deploy. `ambient.town/radio` is not touched by either.

The name comes out of the list as well before a rollback to a build from before the Radio: with the name still in the list, such a build answers at `radio.ambient.town` as the whole site (`DEPLOYING.md`, "The Radio, and an address of its own").

## What plays where

The Radio needs a browser that can play an MP3 in an audio element, which is all of them. Where the browser has an audio context (all current ones) the crossfade is kept on the audio clock and the field paints.

- **A browser with no audio context** plays the pieces with the crossfade moved by a timer, and the field stays empty.
- **A browser that will only start sound in a press**, and takes that to mean each audio element: both decks are started in the first press, the second silent and stopped at once, which is what such browsers ask. Where the second deck is refused all the same, the Radio plays through one deck, with no crossfade: each piece for its turn, started over at its end where the turn has more to come and cut for the next where the turn runs out first.
- **A tab in the background** plays on. The Radio is moved by the playing element's own clock, which a browser goes on giving to a tab nobody looks at, and never by frames or timers of the page.

## What is left as it is

- **A playable piece**, one published as the piece itself for the visitor's browser to play live, is not on the Radio. The Radio plays audio files. One that was published as Both has an audio file beside it, and the Radio plays that as it plays an audio piece, under the piece's title, which leads to its page, where it is played live.
- **No loudness matching** between pieces, and no silence cut from a piece's head or end.
- **Nothing is remembered** between visits: not where the round was, nor the piece.
- **No shared moment.** Two listeners do not hear the same piece at the same time.
- **No count of listeners**, and nothing is recorded about a listener or a play.
- **No link from the landing page.**

## Picks the owner can change

Each is one number in one place.

| Pick | Where | Now |
|---|---|---|
| The crossfade | `CROSSFADE_SECONDS`, `radio.ts` | 16 s, and a quarter of a piece at most |
| Skip's crossfade | `SKIP_SECONDS`, `radio.ts` | 3 s |
| How long a piece is on the air | `TURN_SECONDS`, `radio.ts` | 3 to 6 minutes, drawn by lot |
| How far a turn gives to end with the piece | `SPARE_SECONDS`, `radio.ts` | a minute either way, or half the piece where it is shorter than two minutes |
| How far ahead the next piece is fetched | `CUE_SECONDS`, `radio.ts` | 20 s |
| How often the list is asked for again | `LIST_AGE_MS`, `show.tsx` | when a piece begins and the list is 5 minutes old |
| How many pieces are played | `PIECE_LIMIT`, `radios_controller.rb` | the newest 500 |
| How fast the field moves | `PX_PER_SECOND`, `field.ts` | 10 pixels a second |
| The field's rows | `ROWS`, `field.ts` | 16, from 40 Hz to 12 kHz |
| How far under the loudest row a row is still painted | `RANGE_DB`, `field.ts` | 36 dB |

## Where the code is

| Part | File |
|---|---|
| The page and its list | `app/controllers/radios_controller.rb`, `app/views/layouts/radio.html.erb` |
| The address of its own | `app/models/radio_address.rb`, the head of `config/routes.rb` |
| The page's entry and stylesheet | `app/frontend/entrypoints/radio.tsx`, `radio.css` |
| What is drawn | `app/frontend/pages/radio/show.tsx`, with its words in `copy.ts` |
| What plays, and when one piece gives way | `app/frontend/pages/radio/radio.ts` |
| The order | `app/frontend/pages/radio/order.ts` |
| The two decks' levels, and the ear on their sum | `app/frontend/pages/radio/mix.ts` |
| The field | `app/frontend/pages/radio/field.ts` |
| The tests | `test/controllers/radios_controller_test.rb`, `test/integration/radio_address_test.rb`, `app/frontend/pages/radio/*.test.ts`, `app/frontend/test/radio.test.tsx` |

## What was measured, and what was never heard

No session that built or checked this hears audio. That the Radio plays was read from the audio elements' own clocks, from the levels the mix was set to, and from the field painting, which it does only from sound that reaches the page's mix. Whether a crossfade sounds right, and whether 16 seconds is the right length, nobody knows yet.

Measured, on one machine, in headless Chromium only, against the development server with four stand-in pieces of 40 to 64 seconds, made in code:

- **Before the press** the server is asked for no audio. **Tune in** plays the first piece, and the second deck holds the next piece, stopped at its start.
- **A crossfade by itself**: the next piece starts as the playing one comes to a quarter of its length from its end; halfway, the two levels were 0.512 and 0.859, whose squares add to one; at the end the first deck is stopped and the second is at full level.
- **Skip**: the same over 3 seconds, the levels 0.704 and 0.71 halfway. **Pause** stops both decks' clocks and **Play** moves them again. **Space** and the **right arrow** do the same.
- **A whole turn**, watched for seven and a half minutes: a stand-in of 48 seconds was on the air for 3:48, in six passes. Twelve seconds before the end of each of the first five it came up from its start on the other deck as the pass that played went down, the two levels' squares adding to one on the way; the deck that went down was stopped at its end, and the title stood and the times ran on. Twelve seconds before the end of the sixth, the next piece came up in its place, with its times at 0:00 and a turn of its own, of 3:10, which it began the same way.
- **A piece whose file answers 404** is passed over and the next plays.
- **The list** is answered as JSON, and a piece taken down is gone from it. With a playable piece published beside the four, the list held the four.
- **At 1280 by 800, at 1440 by 900 at two pixels to a point, and at 390 by 844 with touch at three**: the field paints in rows, the lines and titles stand where the pieces changed, the next piece's line comes in, the strip fits and nothing scrolls.
- **At its own address**, asked for as `radio.localhost`: the Radio is the front page and plays, and the field paints, which says the audio came from the page's own address; the Square there is sent to the site.
- **The tests**: the order (9), what plays, for how long, and when one piece gives way, against stand-in audio elements and a stand-in mix (43), the field's reading of a spectrum (13), the page in jsdom with a stand-in audio context (21), the page and its list on the server (20) and the address of its own (11). The whole page suite (9,568 tests) and the whole Rails suite (852 tests) passed, on Ruby 3.3.6, where the repository pins 3.4.2. GitHub Actions ran none of it.

Not checked:

- **Nothing was listened to.**
- **Safari, Firefox and a real phone.** The phone above is a narrow window with touch in Chromium. Safari on a phone is where a second deck is most likely to be refused, and where sound through an audio context behaves least like elsewhere: with the phone locked, with the ringer switch off, and with the tab in the background.
- **A tab left in the background for an hour.** The Radio is built not to need frames or timers there, and a test holds it to the element's own events, and no browser was left that long.
- **The production build**, behind Thruster and the proxy the sites share, and **the live site**. No session reaches it.
- **`radio.ambient.town` itself**: the DNS record, the certificate, the proxy. The site's side was asked for by host name on one machine.
- **A link's preview in a real app.**
- **A piece longer than its turn, in a browser.** Every stand-in is under a minute, so a piece cut at its turn is held by the tests alone.
- **Real pieces.** The stand-ins are tones and noise made in code. How the field looks under a real piece, of many minutes, nobody has seen.

### Look at these once it is live

- **Listen** to the Radio through two crossfades and a Skip. Say whether 16 seconds is right.
- **Hear a turn end**: a long piece give way before its own end, and a short one begun again under itself. Say whether three to six minutes is right, and whether a piece begun again should rather give way to the next.
- **Leave it playing** in a background tab, and on a phone with the screen locked, through a change of piece.
- **Open it in Safari on a phone**, tune in, and hear whether the second piece comes in under the first or only after it.
- **Look at the field** under a real piece: whether the rows are too thick or too thin, and whether the five colours read as the instrument's.
- **Once the address is set up**, the two `curl` lines above.
