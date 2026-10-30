# The Radio: the Square, playing without end

The **Radio** is one page of the site, at `/radio`. It plays every piece published on the Square ([publishing.md](publishing.md)), one into the next, and it does not end: an audio piece from its file, and a playable piece live, in the listener's own browser, as its page plays it. Anyone can open it, with no account and no early access code, as anyone can open the Square. Nothing is made for it and nothing is stored for it: a piece is on the Radio from the moment it is published, and off it from the moment it is taken down.

The page is meant to be left open. It shows what plays, what follows, and a field that the sound paints while it plays.

The Radio also has an address of its own, `radio.ambient.town`, where it is the front page. That address is not set up yet: the site's side of it is built, and the two things that are left are the owner's, on the machine that deploys ("The address of its own", below).

## The words

- **The Radio** is the page and what it plays. Its name is written in `app/frontend/lib/radio.ts` and `RadiosController::TITLE`, and nowhere else.
- **Tune in** is the first press. A browser lets sound start in a press and not before, so the page plays nothing, and asks the server for no audio, until then.
- **The field** is the painted part of the page.
- **A round** is every piece played once.
- **Played live** is how a playable piece is on the Radio: the piece itself is opened in the listener's browser and plays itself there, by the instrument's own engine. The strip says so beside the maker's name.

"Station" is taken: it is one account open in several places ([stations.md](stations.md)). Nothing here is called that.

## Listening

Before the first press the page says what the Radio is and how many pieces it has, over the field's empty grid, with **Tune in**.

After the press a strip stands at the foot of the window with the piece's cover, its title, its maker (and **played live** after the name, where the piece is), and two times: how long the piece has been on the air, and how long it is on the air in all ("A turn on the air", below). The title leads to the piece's page on the Square, in a tab of its own, so the Radio goes on. Beside them are two presses, **Play or Pause** and **Skip**, and at widths over 860 pixels the piece that follows. A thin line along the head of the strip fills as the piece's turn runs out.

- **Skip** goes to the next piece at once: the next comes up as the playing one goes down, over 3 seconds.
- **Pause** stops the sound where it is, and **Play** goes on from there. A crossfade that was under way is not held: it runs out during the pause, and Play goes on with the new piece. A piece played live is stopped, and what would ring on after it (its echoes and reverbs, for seconds) is taken down with it over a fifth of a second, so a pause is quiet as a file's is. Play begins the piece again from its start, with the time it has been on the air counted on.
- **Space** plays and pauses, and the **right arrow** skips, wherever the keyboard is but on a link or a button of its own.
- The system's own controls work too: the media keys, the lock screen of a phone and the widget of a desktop show the piece and its cover, and play, pause and next do what the page's presses do.

The tab's title is the piece that plays.

With nothing published, the page says so and says where a piece is published from. If every piece was tried and none could be played (the server cannot be reached, or the pieces are gone) the page says that, with **Try again**.

## The order

A round is every piece once, in an order drawn by lot. When a round is out another is drawn, and it never begins with the piece the last one ended on. With one piece published, that piece plays again and again. Tune in begins with the round's first piece, whatever it is: a playable piece there is opened in the press and is waited for, which takes a few seconds, where a file would start at once. A file is not put first for that, since with few files on the list the Radio would begin with the same one on every visit. Every listener's order is their own: the Radio is not one broadcast that everyone hears the same moment of.

The page asks the server for the list again when a piece begins and the list is more than five minutes old. A piece published since is put into the round that is under way, at a place drawn by lot, so it is heard before the round is out. A piece taken down leaves the round. Where the Radio has looked into the round after, which it does for a playable piece, that round is drawn already: the new piece is put into it too, and the piece taken down leaves it. One that is playing when it is taken down plays on for as long as the browser has its file, and is passed over where that runs out.

The list holds the newest 500 pieces. Past that many the oldest are not played.

## A turn on the air

Each piece is on the air for a turn of three to six minutes, drawn by lot as the piece comes on. The length of the piece does not decide it:

- **A piece longer than its turn** gives way to the next when the turn is out. It plays from its start, and what is past the turn is not heard that time round.
- **A piece shorter than its turn** is begun again, crossed into itself as it would cross into another piece, and again, until the turn is out. Nothing a listener is shown changes when it does: the same title stands, and no line is drawn on the field.
- **The turn gives by a minute either way**, so that it ends with the piece's own end where that is near. A piece is not cut off within a minute of its end, and is not begun again with less than a minute of its turn to come. A piece shorter than two minutes is begun again for as little as half its own length, so that its turn ends near where it was drawn. So a piece of four minutes drawn a turn of three and a half plays whole, and one of 50 seconds drawn four minutes plays six times, which comes to just under four minutes.

The strip's second time is how long the piece is on the air in all, counted through to the pass it ends in.

## A playable piece, played live

A piece published as **Playable** is the piece itself, and has no audio file. The Radio plays it as its page on the Square does: the file is fetched, opened by the same script, and the piece plays itself, by its own follow rules where it has them and otherwise through its scenes in their order. Nobody has to press anything for it: the Radio's first press is the only one.

- **It takes its turn like any other piece.** It is drawn in the round with the audio pieces, comes up under the piece before it over the same 16 seconds, plays for a turn of three to six minutes, and goes down under the next. It has no end of its own, so its turn is never cut short or stretched to meet one. A piece whose loop is off plays through and is begun again, until its turn is out.
- **It sounds through the Radio's own mix.** The piece is not given an audio context of its own: it plays on the Radio's, into the level of the deck that plays it. So the crossfade is the same one, the field paints it, and no browser asks for another press.
- **It is made ready ahead of its turn.** A piece takes a few seconds to open, so the one that comes up soonest is opened from the moment the piece before it goes on the air, and waits, silent, until it is to sound. The script that plays it is asked of the server the first time a playable piece is about to come up, and not before: a listener to a Radio of audio pieces alone never fetches it.
- **One that is not ready gives its place away, and keeps its place in line.** Where a playable piece is to sound and is still being opened (a Skip straight after another, a slow connection), the first piece behind it that can sound goes first. The playable one stays where it stood, first in line, and sounds at the next change of piece by which it is ready. Nothing else changes place for it: the pieces that go before it are heard in the order they were drawn in, each once a round, and one that never comes to be ready stands in line once, however long that is, while the others take their turns round after round. Where a piece comes to stand twice running, in line and at the head of the round drawn after, it is not heard twice running: it goes one place on in that round, which so stays whole. A round whose pieces were heard out of their order can end on the piece the next begins with. Its place in the round after is given up instead, and it is heard once for the two, where it was waited for past a round of its own or that round is under way. The same is done when the list is read again: a piece that was taken down may have stood between the piece on the air and its next place. With nothing that could go first, the piece on the air plays on until it is ready, and a file that comes to its end in that time is begun again.
- **Looking for what follows changes nothing.** The Radio looks at what comes next many times a second near a change of piece, and whenever something is pressed. A look takes no piece out of the round and moves none: only a piece going on the air does. So however long a piece is waited for, the rounds are as they were drawn, and a piece published in that time is heard in the round it joined.
- **One piece is made ready at a time, and the one being made ready is kept to.** It is the playable piece that comes up soonest with no recording before it. One that takes long is not begun anew because another, which could not be opened, has come to stand before it. So the playable pieces that stand behind one that never opens wait with it, while the recordings take their turns: they are heard once it has opened, or once it has been taken down.
- **A recording is not begun again while another can sound.** A recording that is all there is to play follows itself. Where a piece that could not sound stands between it and the next recording, it gives way to that one, as it would with nothing between them.
- **A Skip is answered the same way, and never with silence.** A Skip is for another piece, so it goes to the first piece in line that can sound and is not the one on the air. Where the only other pieces are still being made ready, the piece on the air plays on, and is not begun again: it goes down under the next over the Skip's 3 seconds as soon as that one is ready. What comes next is said once in that time and does not change from look to look. A piece that was paused plays on for such a Skip, since the Skip is a press, and so does a recording that was begun and has not sounded yet. Where nothing has been heard yet of the piece on the air, a playable one still being opened, a Skip goes to the next at once, from a pause too: that piece may never open. Where the only piece there is plays live, a Skip leaves it playing, and plays it on where it was paused. A Skip is a press, and a press has every piece tried again: two quick Skips past a piece that cannot be opened do not turn the Radio off.
- **The piece on the air keeps its next turn.** A Skip, and a wait for a piece that is not ready, have the Radio look past the place the piece on the air has in the round to come. That place is left where it is, and the piece is heard there, so no piece goes unheard for a round because of a press.
- **One that cannot be opened is passed over**, as an audio piece whose file is gone is. The first time it is found not to have opened ahead of its turn it is opened anew at once, and where that fails too it is left alone for a minute from then (`RETRY_SECONDS`), however often the Radio looks at what comes next and however far apart its looks are: a piece that is not there is asked of the server about twice a minute. The playable pieces behind it are made ready in that time. It gives up its place in line then, and stands in the round drawn after as every piece does. A deck that is handed a piece nobody made ready, the first piece at Tune in or one that nothing could go before, asks for it once itself. One that fails once and opens the second time takes its turn as if nothing had happened. Where a Skip was waiting for it, the piece after it is made ready and the Skip goes to that one. Where every other piece is gone, the piece on the air plays on while it is on the list. Once it is not, the Radio tries what is left once and goes quiet. Where a piece is found gone while the Radio is paused, the next piece takes its place and waits for Play: a pause is not ended by a piece that failed.
- **A recording whose file is not there is left alone for a minute too.** The deck that was handed it says so, ahead of its turn or as it comes up. Until the minute is out nothing looks to it as a piece that can sound, so the piece on the air plays on for a playable piece that is on its way, and the missing file is asked of the server once a minute at most. A failure beside the piece on the air does not count towards giving up: the Radio goes quiet, saying nothing could be played, only when every piece was put on the air in a row and none played.
- **A piece that was going down comes back up** where the piece that came up over it, at a Skip or at the end of its turn, cannot be played and nothing else can sound at once. It is still open and still sounds, so it is not stopped for a piece that is yet to be made ready: it gives way as soon as one is. One that has been taken down, or that nothing was heard of yet, does not come back.
- **A piece that plays on has its next turn counted from where it stands**, and not from where its turn ran out. While a piece is put under one that is going down and is still being opened, the Radio shows as loading. Where the browser then refuses the deck, and the piece that was going down comes back up, it shows as playing again.
- **A piece published as Both** has audio beside it, and the Radio plays that audio, as it did. It is not played live there: the recording is what its maker chose to be heard.
- **Where it stands** is how long it has sounded, by the audio clock. The Radio is told so on each of the piece's beats, which the engine keeps by a clock that goes on in a tab nobody is looking at.
- **When it has gone down** it is closed, and everything it held is let go. Two playable pieces at most are open at once: the one that sounds, and the one being made ready.

Every listener hears a playable piece their own way: what it plays is made as it plays, and no two turns of it are the same.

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
| `/square/<slug>/piece` | The Square's own too: the file of a playable piece, which the page opens and plays live. |

The list is two lists. `pieces` are the pieces there is audio of, each with where that audio is (`audio`): an audio piece, and a piece published as Both. `playable` are the playable pieces with no audio, each with where the piece itself is (`file`). Of each piece either list holds its title, its maker's name, its length, and where its page and its covers are, and no email address, no uid and no row number. The page plays the two as one list. The page is also told where the script that plays a playable piece is (`engine`), as the build named it.

They are two lists for the tabs that were tuned in before the build that plays playable pieces went live, and play on across the deploy. Such a tab asks for the list every few minutes, reads `pieces` alone, and hands a deck whatever `audio` says. So `pieces` is what it always was, and that tab goes on playing the recordings until it is loaded again. The other way round, a tab of this build that plays on across a rollback to the build before is answered with `pieces` alone: the playable pieces leave its round as pieces taken down do. One that is on the air plays its turn out, one that was being made ready is closed, and the rest of the round is the recordings.

The page and its list ask for no sign-in, and no cookie is sent with either. While the site asks for an early access code both are behind it, as the Square is: a browser that has not been let in is sent to the page that asks for the code, which leads back to the radio, and a link's preview shows nothing. With `AMBIENT_OWNER_ONLY=true` the sign-in stands in front of both as well. The page is not rendered on the server: it is a canvas and a sound, and its head (title, description, the tags a link's preview reads) is written by the server without waiting for a script.

The Square's top bar has a link to the Radio. The landing page has none: it is left as it is.

## The address of its own

`radio.ambient.town` is the Radio's own address. What is built:

- A host is the Radio's when its name begins with `radio.` and the rest of the name is one of the site's own host names (`APP_HOSTS`, which Kamal fills from `KAMAL_PROXY_HOSTS`). No setting of its own names it (`app/models/radio_address.rb`).
- There the Radio is the front page, `/`. Its list, the audio and the covers of the pieces, the file of a playable piece, the picture its head names for a link's preview, and the health check are answered there as they are at the site. The audio has to be: a browser hands sound from another address to the page's mix as silence.
- Every other address there is sent to the same address at the site (`radio.ambient.town/square` to `ambient.town/square`), so the site is not found a second time under the Radio's name and nobody signs in there. `/radio` there is sent to `/`.
- While the site asks for an early access code, the front page there sends a browser to `/radio` at the site instead. The code is given at the site's own address and the cookie that says so is kept for that address, so at the Radio's own no browser has it: at the site, a browser that has been let in hears the Radio, and the others are asked for the code and brought back to it. Once the site is opened the Radio is the front page there again.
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

print `200`, and `302 https://ambient.town/square`. While `EARLY_ACCESS_PASSWORD` is set the first prints `302` too, to `https://ambient.town/radio`.

To take it back, take the name out of `KAMAL_PROXY_HOSTS` and deploy. `ambient.town/radio` is not touched by either.

The name comes out of the list as well before a rollback to a build from before the Radio: with the name still in the list, such a build answers at `radio.ambient.town` as the whole site (`DEPLOYING.md`, "The Radio, and an address of its own").

## What plays where

The Radio needs a browser that can play an MP3 in an audio element, which is all of them. Where the browser has an audio context (all current ones) the crossfade is kept on the audio clock and the field paints.

- **A browser with no audio context** plays the pieces with the crossfade moved by a timer, and the field stays empty. It plays no playable piece: the engine needs an audio context, so those are passed over and the audio pieces play.
- **A browser that will only start sound in a press**, and takes that to mean each audio element: both decks are started in the first press, the second silent and stopped at once, which is what such browsers ask. Where the second deck is refused all the same, the Radio plays through one deck, with no crossfade: each piece for its turn, started over at its end where the turn has more to come and cut for the next where the turn runs out first. A playable piece asks nothing of the audio elements, so it plays there too, on the one deck. A deck that has no file to play in the first press, since it plays a piece live or waits for one, plays a twentieth of a second of silence in that press in its place, so that its element may play a file later. That happens where the first piece is a playable one: the deck that plays it plays the silence, and so does the deck beside it where the piece after is playable too.
- **A tab in the background** plays on. The Radio is moved by the playing element's own clock, which a browser goes on giving to a tab nobody looks at, and never by frames or timers of the page.

## What is left as it is

- **A piece published as Both is not played live.** It has an audio file beside it, and the Radio plays that as it plays an audio piece, under the piece's title, which leads to its page, where it is played live.
- **A playable piece is not touched.** The Radio does not play it louder or quieter, does not choose its scenes, and shows none of its field: it shows the Radio's own, painted from the sound.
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
| A playable piece opened ahead of its turn, on the mix's audio context | `app/frontend/pages/radio/live.ts` |
| A deck: an audio element, and the same deck playing a piece live | `app/frontend/pages/radio/deck.ts` |
| The stage a playable piece plays on, here and on its own page | `app/frontend/player/stage.ts`, `piece.ts`, `app/frontend/entrypoints/playable.ts` |
| Where the engine's sound is led into a node of another's choosing | `soundInto`, `app/frontend/audio/live-engine.ts` |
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
- **The list** is answered as JSON, and a piece taken down is gone from it.
- **At 1280 by 800, at 1440 by 900 at two pixels to a point, and at 390 by 844 with touch at three**: the field paints in rows, the lines and titles stand where the pieces changed, the next piece's line comes in, the strip fits and nothing scrolls.
- **At its own address**, asked for as `radio.localhost`: the Radio is the front page and plays, and the field paints, which says the audio came from the page's own address; the Square there is sent to the site.
- **The tests**: the order (12), what plays, for how long, and when one piece gives way, against stand-in audio elements and a stand-in mix (96), the field's reading of a spectrum (13), a playable piece opened ahead of its turn (8), a deck playing one live, against a stand-in stage (24), the page in jsdom with a stand-in audio context (28), the page and its list on the server (30) and the address of its own (12). The whole page suite and the whole Rails suite passed on the last head, on Ruby 3.3.6, where the repository pins 3.4.2: their counts are in the pull request, since they move with every merge. GitHub Actions ran none of it.

Measured for the playable pieces, on 2026-10-10, the same way: one machine, headless Chromium, the development server, three stand-in audio pieces and two playable ones. Both playable ones are the demo piece the standalone build ships (`standalone/public/town.ambient`, 8 KB, factory sounds alone). The scripts and their logs are kept outside the repository (`radio/playable/` in the project's files).

- **Nothing more before the press**: with playable pieces on the list the page asked the server for nothing until Tune in. The script that plays a playable piece and the piece's file were asked for once one was the next piece, and not before.
- **A piece opens in 2.3 seconds** on that machine, alone, and the script arrives in 0.3: so one that became the next piece seven seconds before a Skip was ready for it.
- **A whole turn into a playable piece, with nothing pressed after Tune in**: an audio piece's turn of 2:36 ran out and "A small town" came up under it over 16 seconds, the two decks' levels crossing as they do for two files, the sound on its way out never falling silent. The strip read "by Rig · played live" and "0:00 / 3:00". It played its turn of three minutes and went down under the next audio piece the same way, and was closed when it had.
- **A playable piece into a playable piece**: crossed the same way, and the second was opened while the first played.
- **Skip into and out of one**: the same over 3 seconds.
- **Pause and Play on one**: Pause stopped it and the sound on its way out was at nothing within the second, where before the hush was built it had rung on for five. Play began it again and the time went on from where it stood (0:08). This one was measured on the engine with the ten new effects.
- **A piece whose file was held back 15 seconds** was not ready at a Skip: the audio piece after it played instead, with the playable one shown as next, and it played at the Skip after that.
- **A piece whose file answered 404** was passed over, and the round went on.
- **A Skip onto a piece whose file was held back 15 seconds, with only playable pieces published**: the piece on the air played on, the sound never fell silent, and twelve seconds after the Skip, once the next was open, the two crossed over 3 seconds.
- **A Skip from a file, with one other piece published, a playable one whose file was held back 15 seconds**: the file played on from where it stood and was not begun again, and sixteen seconds after the Skip, once the piece was open, the two crossed over 3 seconds. The sound never fell silent. Measured again on 2026-10-11 after the last mends, with the Skip at five seconds: the two crossed twelve seconds after it, and the piece's file was asked for once.
- **A Skip one second after the press, with only playable pieces published and the first still being opened**: the Radio went to the other piece at once, and showed as loading until it sounded.
- **A Skip onto a piece whose file answered 404, with only playable pieces published**, measured on 2026-10-11 after the last mends: the piece was the first at Tune in, was passed over, and the other played within three seconds. At the Skip the piece on the air played on and showed itself as the next. In 80 seconds the file was asked of the server three times: at Tune in, ahead of its turn a second later, and at the Skip, and not again in the 70 seconds after that.
- **Six thousand runs drawn by lot** of presses, list changes, and pieces that open late or not at all, against the Radio's own decks with stand-in audio, in a harness kept outside the repository: they found the faults in a Skip and in a piece that is gone that are mended here. Each round of mends was run again, and the second and third rounds mended what the round before had brought in. After the fourth, below, they find two things. With the Radio off and every piece gone, each press asks the server for each piece about twice. And a piece that left the list while it was going down is shown once more where the browser refuses the piece after it its deck, which the Radio did before playable pieces too.
- **A fourth read, on 2026-10-11, after the third round had been merged and was live**: sequences written for it, and 4,000 more runs of a second harness that also listens for silence and counts how long a piece goes unheard. It found three faults the third round had brought in, each only with playable pieces on the list. With two audio pieces and a playable piece whose file never arrived, the audio pieces took three turns and then the Radio showed the playable piece as loading and was silent for good. With one audio piece and two playable pieces that could not be opened, a Skip, a Pause a minute later and another Skip ended, in one of twelve rounds drawn, with the Radio off and saying nothing could be played. And one Skip a second after Tune in, before a playable piece was ready, could keep the audio piece that was on the air out of the round after: in two of sixteen rounds drawn it was heard again only as the tenth or eleventh piece, with four pieces published. The three special cases behind them were taken out for the one rule above, the line. On it the same sequences run as they should: the two audio pieces take turn about for as long as the playable one stays away, and it sounds at the first change of piece after it has opened; the Skip from a pause ends on the audio piece in every round; every round is whole. The second harness finds two things on it that are left as they are, and that the build before has too. Where a playable piece is waited for in silence, because nothing else could sound when it was begun, and a recording comes onto the list in that time, the piece is still waited for, for as long as it takes to open. And where the piece on the air has left the list and nothing that is left can be opened, a piece was asked of the server five times in the Radio's last minute before it went quiet, in one run of the 4,000, and the title of the next piece changed with each look.
- **A fifth read, on 2026-10-11, of the line as it was first written, before it was merged**: a reader with the harness wrote sequences against it and found three faults of its own, each only with playable pieces on the list. Every look for what follows took pieces out of the round and into the line, so with a piece that could not be opened the line grew with every look (2,392 lots drawn in 300 looks, in the test that now holds it), and a recording published later went unheard for hours. Two playable pieces that were waited for stood in line again every round, and the second was never asked for. And a Skip that waited was looked for in two ways, so that what came next changed from look to look, the recording on the air was begun again, and the Skip was lost. The rule was written again so that a look changes nothing, which is what stands above, and each of these is held by a test that fails on the first writing. Two of the reader's sequences are left as they are. The playable pieces behind one that never opens wait with it, since one piece is made ready at a time. And at Tune in with only playable pieces published, the first of which takes long to open, the Radio waits for it in silence, though the second would be ready sooner.
- **A sixth read, on 2026-10-11, of the line as it stood then**: a second reader with the harness, asked for sequences and not for opinions, wrote thirty of its own, a fuzzer with a dozen settings, runs of twelve hours and held keys. It found the line worse than the build before in three ways, each mended here and held by a test that fails without the mend. A recording whose file is not there, beside a recording that plays and a playable piece on its way, turned the Radio off within a minute and a half in 40 runs of 40, where the build before played on: the missing file counted as a piece that can sound at every look, was handed over once a second, and after as many failures as there are pieces the Radio gave up while a piece played. A playable piece that fails to open was never found lost where the looks are more than a minute apart, in a browser that plays one deck or where the server takes long to say no, so the playable piece behind it was heard once in two hours where the build before played it twenty times. And a Pause and then a Skip while the first playable piece was still being opened waited for that piece for good. It also found a Skip from a playable piece that sounds onto a missing recording answered with silence for as long as the next piece takes to open, in 12 runs of 30 on the build before and 30 of 30 on the line: the piece that was going down comes back up now, and the longest silence after that Skip is a second. Its model of a missing file was checked in the browser, below. In twelve hours of listening in the harness the line held three pieces at most, three rounds were drawn at most, and the lots drawn, the looks and the requests of the server were the same in the twelfth hour as in the first. The twelve hours were run again on the line as it stands, with the same result.
- **A round one piece short, found in the browser on 2026-10-11** in the scenario of the third fault, on the line as it stood after the sixth read: one recording, Dusk, and two playable pieces came by as Dusk, A small town, Tide table, Dusk, A small town, Dusk, and Tide table was left out of the second round. Nothing is ready at the press, so a round that a playable piece heads is heard with the recording first, and can then end on the piece the round after begins with. That piece's place there was given up so that it was not heard twice running. It goes one place on in that round now, and two tests hold it: one over forty lots, and one for a piece that was waited for past a round of its own, which is still heard once. In the harness, a Skip a second after Tune in and one every 20 seconds left a round short in 40 lots of 200 with that list before the mend, and in 69 of 200 on the build that is live. After it: none in 200, for each of six lists of three and four pieces. Pressed as the rehearsal presses, with one recording and three playable pieces and each Skip 15 seconds after a new piece is seen, no lot of 500 hears a piece a third time before every piece twice, where pieces open in 14 seconds or less. On the build that is live 160 of 500 do.
- **A piece begun again right after itself where the list changed, found by a last read of the diff on 2026-10-11**: a reader with a checker of its own, asked for sequences, ran sixteen lists of two to five pieces. Where every piece opens when asked and Skips come no faster than pieces open, 85,600 lots: no piece twice running and no round short. Where the list changes it found one: a recording published while the Radio played was heard, went one place on in the round after, and began again at its turn's end once the piece before it there was taken down, while two others could sound. The build that is live does as much with no new piece: of three recordings, the one taken down that stood between the piece on the air and its next place leaves that piece to follow itself. What `take()` did for the piece it took is `once()` now, and `update()` does it for the piece on the air. Two tests hold it: one sequence, and thirty turns over forty lots with a piece going down or coming back at each. In the reader's harness, 2,400 lots with 18,816 changes of the list and turns that end by themselves: 132 lots began a piece again while another could sound on the form before, none after. With Skips pressed as well, 2,400 more: none.
- **The harnesses on the line as it stands**: with recordings alone and every file there, 600 runs drawn by lot, the list changing in each: 404 play as the build before playable pieces did, press for press. 195 part from it where the list is read again and the piece on the air stands next, most often a list of one piece that another joins: that build names the piece on the air as next and begins it again, and this one names the other. One differs in what is shown as next. With that one line of `update()` left out, two of the 600 differ, in what is shown as next, as before it was written. With a quarter of the recordings' files missing, 1,500 runs: in none is the Radio off where that build plays, in 26 it plays where that build gave up, in 32 it stays paused where that build ended the pause for a piece that failed or sounded while it said paused, which is meant, and in 1,087 the two play the same piece and differ in what is shown as next, since a missing file is no longer named and neither is the piece on the air. Seven lists of two to six pieces, each played for 576 turns: no round was broken, and every piece on a list was on the air the same number of times. The second harness, 4,000 runs: three waits in silence of the kind named under the fourth read, one run where a piece taken down and published again within the minute was asked of the server five times in it, and one where a recording was on the air for five minutes of sound while a playable piece that takes 159 seconds to open was made ready, with a quicker one waiting behind it. The first, 6,000 runs: the presses with the Radio off and every piece gone that are named above, and one run where four Skips in twenty seconds asked for a piece that cannot be opened nine times. The second reader's fuzzer, 300 runs in each of four settings (as drawn, a browser that refuses a deck, a list read again just after a piece begins, no audio context): nothing. With pieces whose loop is off, and with recordings missing, it finds what is named below. With an error dealt at random to a deck that plays, the recording on it is left alone for its minute like any other, so a round is not whole there.
- **The same three, in the browser, on the line as it stands**, on 2026-10-11, with the five scenarios above run again beside them, all on the last tree. Two recordings and a playable piece whose file was held back 400 seconds, nothing pressed after Tune in: the recordings took turn about, for turns of 2:48, 2:23 and 2:48, the sound never fell silent, the piece's file was asked for once, and 79 seconds after it arrived, at the next change of piece, the piece came up under the recording and played. One recording and two playable pieces whose files answered 404, with a Skip at 5 seconds, a Pause at 75 and a Skip at 80: the recording played on at the first Skip and showed itself as the next, and at the second it played on from where it was paused. It did not go off. Each of the two pieces was asked of the server four times in the 110 seconds: twice in the first six, and twice more once a minute had passed. One recording and two playable pieces, with a Skip one second after Tune in and one every 20 seconds after: the pieces came by in whole rounds of three, four rounds running. The same with a Skip every 10 seconds, in four lots drawn from a seed: fourteen pieces each, and every round whole. In the scenarios from before, the piece whose file answered 404 was asked of the server twice in 80 seconds where the other piece was drawn first, ahead of its turn and at the Skip, and three times where it was the first at Tune in.
- **A recording whose file is not there, in the browser**, on the last tree: a recording that plays, one whose file answered 404 and a playable piece whose file was held back 300 seconds, nothing pressed after Tune in. The recording that plays stayed on the air for 349 seconds, begun again from its start when its first turn was out. The missing file was asked for once in the seven minutes, when it was handed over ahead of that turn's end. The Radio was never off, and the playable piece came up 49 seconds after its file arrived. This is the second reader's case, which in its harness turned the Radio off within a minute and a half before the mend.
- **The list changing in the browser**, with `update()` as it stands, and the nine scenarios above run again beside it with the same results. The page reads the list when a piece begins and the list is five minutes old, so the scenario is timed to that: three recordings and two playable pieces, a Skip every 25 seconds for twelve and a half minutes, and a recording taken down 100 seconds in and published again five minutes later. Until the list was read the recording kept its place, and its file was no longer there: it came up twice, gave way within a second each time, and was left alone for its minute between. The list was read at the piece that began at 300 seconds. From there the rounds were of four, each whole, without the recording. The list was read again at 600 seconds, the recording joined the round under way and was heard 75 seconds later. No title was heard twice running and the sound never fell silent. A first run of this scenario, timed as if the list were read once a minute, read it once, after the piece was back, and showed nothing. A Skip never begins the piece on the air again, so the repeat itself, which comes at a turn's end, is held by the tests and the harness and was not seen here.
- **The first piece drawn by lot from every piece, on 2026-10-20**, in a second reader's harness against the build before, on the same seeds: 800 runs over five kinds of list, in a browser that plays one deck and one that refuses a file on a deck the press did not start, with Skips, pauses and the list read again, about 510 of them beginning with a playable piece. Every round was whole in 400 runs where every piece opens, no piece the opener calls gone went first while a recording was listed, and no deck was refused a file later. It found the two waits named under "Known": a first piece that never opens, and one that fails once. Not run in a browser.
- **Two playable pieces on one audio context**, each into a node of its own: each sounded, each was silent with its node at level 0, closing one left the context running and the other sounding, and a third opened after a close.
- **Nothing is left behind**: over ten minutes with a Skip every 12 seconds, a playable piece was on the air 20 times and 2,417 audio nodes were made. The browser's own count of audio nodes stayed between 61 and 278 and did not climb, and the only nodes still held at the end were those of the two pieces then open. The page's heap went from 10.5 MB after the first piece to 12.8 MB, with the measuring itself in it.
- **At 390 by 844 with touch at three pixels to a point**: the strip fits with "played live" on it, and the field paints the piece as it paints a file.
- **At its own address**, as `radio.localhost`: the piece's file is answered there and the piece plays.
- **The moment of silence** a deck with no file is started with in the first press plays on an audio element and ends: 0.05 seconds, with no error.

Known, and left as it is:

- **The playable pieces behind one that never opens wait with it**, while the recordings take their turns, since one piece is made ready at a time. A file that is never answered is the case: one that answers 404 is passed over.
- **Tune in where the round begins with a playable piece** waits in silence for it, however long it takes to open, though a recording could start at once and another piece might be ready sooner. A piece opens in about three seconds, and the first also waits for the script that plays it. One whose file is never answered keeps the Radio silent until Skip is pressed, which goes to the next at once: one that answers 404 is passed over. One that fails to open is passed over at once, with no second try, and is next heard in the round after. This is the price of a first piece drawn by lot from every piece; the Radio of playable pieces alone did all of this before.
- **A recording that comes onto the list while a playable piece is waited for in silence** does not end the wait.
- **A playable piece whose loop is off, with nothing else ready at the end of its turn**, is closed and opened anew where it ends by itself within a minute of that end: silence for as long as it takes to open. The build before does the same.
- **A playable piece that is on the air when the list is emptied** plays on without end, where a recording plays to its end and the Radio goes quiet. The build before does the same.
- **A piece that was taken down while it was on the air** does not come back up where the piece that follows it cannot be played: the next piece is opened, in silence for as long as that takes.
- **Several recordings missing at once**: a Skip from a playable piece tries each in turn once their minute is out, a second apiece in the harness, before the piece that was going down comes back.
- **While the piece on the air plays on for one that is not ready, at a Skip or past its turn's end, and a recording is missing**, that recording is tried once a minute over the piece on the air, which dips for a second, and for that second the strip names the missing recording.
- **Skips pressed faster than a playable piece opens**, which takes about three seconds: where the next piece is still being made ready and a recording stands further on, in the round after too, the Skip goes to the recording. Its place in that round is taken early, so rounds are not whole while the presses come that fast, and the recording is heard every second or third piece. Each piece is still heard as often as the others in the end. In the harness, with pieces that open in 3 seconds, every round was whole in 100 lots of 100 with a Skip every 8 seconds or slower, and in none with one every 5. A piece whose first opening failed is opened a second time, and a Skip in that time goes past it in the same way, however slowly the presses come.
- **A recording whose file is not there, where it is the last of its round**: it is tried over the piece on the air, and where the round after begins with that piece, that piece is begun again when the missing one fails, though another could sound: it has two turns running. The build that is live does the same.
- **A list of one piece is not read again.** The page asks for the list when a piece begins, and with one piece on the list the same one begins every time, which the page does not take for a new piece. A second piece published later is heard only once the page is loaded anew. Found by reading on 2026-10-11, not run. The build before does the same.
- **Two presses in the same instant**, with no turn of the page between them, can leave the strip saying paused or loading while a piece sounds. Keys and clicks have a turn between them, and held keys were run: nothing. The build before does the same.

Not checked:

- **Nothing was listened to.**
- **Safari, Firefox and a real phone.** The phone above is a narrow window with touch in Chromium. Safari on a phone is where a second deck is most likely to be refused, and where sound through an audio context behaves least like elsewhere: with the phone locked, with the ringer switch off, and with the tab in the background.
- **A tab left in the background for an hour.** The Radio is built not to need frames or timers there, and a test holds it to the element's own events, and no browser was left that long.
- **The production build**, behind Thruster and the proxy the sites share, and **the live site**. No session reaches it.
- **`radio.ambient.town` itself**: the DNS record, the certificate, the proxy. The site's side was asked for by host name on one machine.
- **A link's preview in a real app.**
- **A piece longer than its turn, in a browser.** Every stand-in is under a minute, so a piece cut at its turn is held by the tests alone.
- **Real pieces.** The stand-ins are tones and noise made in code. How the field looks under a real piece, of many minutes, nobody has seen.
- **A playable piece was never heard on the Radio.** Whether one sits well beside the recordings, whether it is as loud as they are, and how a crossfade into and out of one sounds, nobody knows. Nothing is done to its level.
- **A playable piece with recordings of its own.** The stand-in is 8 KB. One of many megabytes is fetched whole ahead of its turn, on whatever connection the listener has. Where it is not there in time it gives its place away, which was measured with a file held back and not with a large one.
- **A playable piece on a phone.** While one plays, no audio element does. Whether a phone goes on playing it with the screen locked or the tab in the background, and whether the lock screen's controls stay, was not tried on any phone. A file plays on there because an audio element plays it.
- **What opening a piece costs the one that plays.** Opening the next piece kept the page busy for up to a quarter of a second, two to four times, on that machine. Whether that is heard in a playable piece that is on the air at that moment, nobody knows. A file is not touched by it.
- **A playable piece in Safari and Firefox.** It plays on the audio context the Radio made at Tune in, which is why no second press should be asked for anywhere, and that was seen in Chromium alone.

### Look at these once it is live

- **Listen** to the Radio through two crossfades and a Skip. Say whether 16 seconds is right.
- **Hear a turn end**: a long piece give way before its own end, and a short one begun again under itself. Say whether three to six minutes is right, and whether a piece begun again should rather give way to the next.
- **Leave it playing** in a background tab, and on a phone with the screen locked, through a change of piece.
- **Open it in Safari on a phone**, tune in, and hear whether the second piece comes in under the first or only after it.
- **Look at the field** under a real piece: whether the rows are too thick or too thin, and whether the five colours read as the instrument's.
- **Hear a playable piece come by**: Tune in and Skip until one is the next piece, wait some seconds, Skip again. Hear it come up under the piece before it, play by itself, and go down. Say whether it is as loud as the recordings beside it.
- **Leave a playable piece playing on a phone**, lock the screen, and hear whether it goes on.
- **Once the address is set up**, the two `curl` lines above.
