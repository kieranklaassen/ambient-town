---
title: A Public Place for Published Pieces - Plan
type: feat
date: 2026-10-07
deepened: 2026-10-07
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# A Public Place for Published Pieces - Plan

## Goal Capsule

- **Objective:** Anyone can open a public page on the site, find pieces people made in Ambient Town and listen to them, and a person with an account can put a piece there from the instrument and take it down again.
- **Means:** The page renders the piece to an MP3 and sends it to the server in slices (KTD1); the server keeps it on its own disk and serves it on purpose from pages that stand in front of early access (KTD4, KTD5).
- **Authority:** the owner's request, then the Key Decisions marked session-settled, then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are picks the owner has not confirmed, and a word from the owner outranks them.
- **Stop conditions:** stop and report if a public address can be made to serve anything but a published piece's own audio or covers, if the landing page's door or its kept rendering would change behaviour, if any step needs sign-in changed, if the shared proxy's configuration or a new server setting is needed, or if evidence shows that one of the two session-settled decisions cannot work.
- **Execution profile:** one pull request in `ambient-live` from main, no change to `live-mix`, every check run locally because GitHub Actions starts no jobs on this repository.
- **Who finishes:** the pull request is opened as a draft and held. It merges only after the deploy rehearsal has run its head as an upgrade from the live build and back. Listening by ear, publishing a first real piece and confirming the place's name are the owner's.

---

## Product Contract

### Summary

The Upload panel gets a second destination beside SoundCloud: a public place on the site itself, called the Square. Publish renders the piece on the field to an MP3 and sends it to the server with the panel's title, description, tags and cover. The Square lists what has been published, newest first, for anyone to open without an account or the early access code, and each piece has a page of its own with a player. An account sees what it has published, takes a piece down, and has a limit on how much it can hold.

### Problem Frame

A piece made in Ambient Town can leave the site only as a file or as a SoundCloud track. Nothing on ambient.town shows what people have made there, so a visitor has the landing page's twenty built-in pieces and nothing by a person. The owner asked for a place on the site itself where music can be discovered and pushed to, with a player, fed by a render sent to the server.

Three things do not exist yet. The server has no audio a stranger may fetch: every audio endpoint is the account's own and answers as a download. No account has a storage limit, on a server whose one disk also holds the databases. No page uses an audio element: everything that sounds is made by the engine in the page.

### Key Decisions

- **The public place lives in Ambient Town itself, beside the SoundCloud upload.** (session-settled: user-directed — chosen over SoundCloud as the only way to publish: the owner wants what people make to be discovered on the app's own site.) Governs R1, R14 to R25.
- **A published piece is rendered audio stored on the server.** (session-settled: user-directed — chosen over the listener's browser playing the piece live from its score with the engine: the owner named a render to the cloud and a player for it.) Governs R1, R2, R19, R31.
- **Anyone listens; only a signed-in account publishes.** The landing page is open in the same way, and accounts are by invitation. Governs R7, R14, R22.
- **One account holds a limited amount.** Rendered audio lands on the one shared server, and accounts have no other limit. Governs R10 to R13.
- **The place is called the Square, at `/square`.** A name of its own, after no product: a town has a square. The town game on the landing page already has a scene called Square (`standalone/demo.ts`), so the page would carry the word twice. The owner has a card open on the name, so it is written in one place per side. Governs R14, KTD9.
- **Publishing is the person's own press.** An agent prepares the text and the cover and reads the result, as it does for a public SoundCloud track. Governs R28.
- **The title, description, tags and cover are one set for both destinations.** They describe the piece, not where it goes. Governs R3.
- **Sign-in is not changed.** Another piece of work owns it. Governs R7.

### Requirements

**Publishing from the instrument**

- R1. A signed-in account publishes the piece on the field from the Upload panel. The page renders it, sends the audio to the server with the panel's title, description, tags and cover, and the piece is then on the Square.
- R2. What is published is an MP3 as the export makes it. A picked MP3 export goes up as it is. With a WAV picked or nothing picked, Publish makes a new MP3 render, and the panel says so before the press.
- R3. The Upload panel has one switch at its top between its two destinations, SoundCloud and the Square. The cover, title, description and tags are the same for both. The Square's side shows whether or not the server has SoundCloud set up and whether or not an account is connected there. Until the person chooses, the panel opens on SoundCloud where a SoundCloud account is connected and on the Square otherwise; the choice is then remembered in the browser.
- R4. While a publish runs the panel shows rendering and then sending, with how far each has got, and leaving the page asks first. When it ends the panel shows the piece's public address with Open and Copy. One transfer runs at a time from a page: while SoundCloud renders or sends, Publish is off and says why, and the other way round.
- R5. A render over full scale stops before anything is sent and offers Publish anyway, which sends the same render.
- R6. The panel lists the account's published pieces with title, length and date, each with Open and Take down. Take down asks once and says the address stops working. It removes the piece, its audio and its covers from the server, and its address then answers 404. A piece that was already gone counts as taken down.
- R7. Publishing needs a signed-in account that has a name. Signed out, the panel shows what it shows for SoundCloud. With no name it says that listeners see the name and where to set it, and Publish is off.
- R8. In a build with no server (the static build, the try-it page, the Mac app) the Square's side of the panel says that publishing is done on the site and links to the Square there.
- R9. A publish that is cut off leaves nothing public. The page keeps the rendered file through any refusal or failure, so the next press sends it without rendering again and carries on from the bytes the server holds. A changed piece or a reload starts again with a new render.

**Limits**

- R10. An account holds at most 20 published pieces and 250 MB of published audio, and one piece is at most 60 MB, which is about 26 minutes. A megabyte here is 1,048,576 bytes, as the server's other limits count it, in every size the feature checks or shows. The panel shows both counts, used and allowed, before anything is rendered.
- R11. A publish that would pass a limit is refused with a sentence that names the numbers and says what frees room. The page refuses before rendering when the count is full or when the export's length says the piece will not fit; the server refuses whatever the page did.
- R12. The server refuses a publish that would leave the disk it stores on with less than 500 MB free.
- R13. The limits count published pieces, and the one being sent takes its room when it starts. An account has one unfinished publish at most: a new one takes its place. An unfinished publish that nobody has sent to for an hour is removed.

**The Square**

- R14. `/square` lists published pieces, newest first, to anyone: no account, no early access code, any browser. A page holds 24 pieces, and older ones are at `/square/page/2` and on.
- R15. Each piece shows its cover, title, the name of the account that published it, its length, the date it was published and a drawn wave. The name is the account's current one. No email address is in any public page or answer.
- R16. Each piece has a page of its own at `/square/<slug>` with its description, its tags and Copy link. The address does not change for as long as the piece is published.
- R17. A piece is played and paused, and sought by pressing or dragging on its wave or with the arrow keys. The elapsed and whole time are shown. One piece plays at a time.
- R18. A bar at the foot of the window shows what is playing. It keeps playing while the visitor moves between the list and a piece's page. When a piece ends, the next row of the list it was started from plays; at the end of that list, or on a piece's page opened by its address, the sound stops.
- R19. A published piece's audio is served as `audio/mpeg` to play in the page, with byte ranges, and its covers as `image/jpeg`, to any browser and to whatever fetches a link's preview. An unfinished, taken-down or unknown piece answers 404 at its page, its audio and its covers.
- R20. The Square's pages are rendered on the server. Each has its own title, description, canonical address and link-preview tags, written without the page's script; a piece's preview carries its title, its maker's name and its cover.
- R21. Each public address is written one way. A query, a closing slash or a doubled slash is redirected to it, and a format suffix answers 404.
- R22. The Square's pages, audio and covers set no cookie. On a site that is the owner's alone (`AMBIENT_OWNER_ONLY`) the code and the sign-in stand in front of them as in front of everything else.
- R23. Without the page's script, or in a browser it does not run in, the list can be read, each title leads to its piece's page, and the piece plays there with the browser's own audio control.
- R24. With nothing published the Square says so and says where publishing is done.
- R33. A piece that cannot be played while it is open (taken down, or bytes the browser cannot play) says so in the player in a sentence. A visit inside the Square to a piece that is gone says so in place, and the page and the sound stay as they were.

**Links**

- R25. The landing page links to the Square in its bar and names it among its features, marked Account and Untried. The Square's pages link back to Ambient Town. The Square's side of the Upload panel links to the Square, and Find opens that side.

**Agents and the app's own rules**

- R26. An agent reads what the Square's side of the panel shows: the limits and what is used, the account's published pieces each with an id and its address, the Square's address, where a publish stands, and in each build what is needed before a publish can start.
- R27. An agent takes a published piece down by its id. The tool is marked as not undoable and tells the agent to ask the person first.
- R28. No tool publishes. An agent can wait for a running publish to end and read the address back.
- R29. No tool answer holds an email address or picture data, and every refusal names the next step and whose it is.
- R30. Every new control carries info text, the Square's side of the panel is reachable from Find, and no key is added.

**Operations**

- R31. Published audio and covers are on the server's one storage volume. The change adds one table and changes no existing one, and needs no new setting on the server.
- R32. The feature has a document of its own, and the deploy notes say what a way back loses and how a piece is taken down from the server's console.

### Key Flows

- F1. Publish
  - **Trigger:** the person presses Publish on the Square's side of the Upload panel.
  - **Steps:** the page checks the account, its name, the count and the export's length; renders an MP3 or takes the picked one; stops on a clip until Publish anyway; announces the piece with its text and covers; sends the audio in slices; the server counts the last byte and publishes; the panel shows the address and the list.
  - **Covered by:** R1, R2, R4, R5, R7, R9 to R11, R13
- F2. Listen
  - **Trigger:** anyone opens `/square` or a piece's address.
  - **Steps:** the server renders the page; the visitor presses play on a wave; the audio is fetched in ranges; the bar at the foot follows; moving to another page of the Square leaves it playing; the next row plays at the end.
  - **Covered by:** R14 to R21, R23
- F3. Take down
  - **Trigger:** the account presses Take down on one of its pieces, or an agent calls the tool at the person's word.
  - **Steps:** the page asks once; the server removes the row, the audio and the covers; the list and the limits are read again; the piece's address answers 404, and a visitor who has it playing hears what the browser already holds and is then told it cannot be played.
  - **Covered by:** R6, R19, R27, R33

### Acceptance Examples

- AE1. **Covers R1, R4, R10.** Given an account named Ada with 3 published pieces, when Ada publishes a 6 minute piece, then the panel ends on its address, the list shows 4 of 20, and `/square` opened in a browser with no cookie shows the piece first with "Ada" beside it.
- AE2. **Covers R11.** Given an account with 20 published pieces, when it presses Publish, then nothing is rendered and the panel says the account holds 20 pieces and that taking one down frees room. Given an export set to 41 minutes, when it presses Publish, then nothing is rendered and the panel says the piece is about 94 MB, that a piece is 60 MB at most, and where the length is set.
- AE3. **Covers R13.** Given an account with one published piece and a publish that stopped halfway, when it publishes another piece, then the halfway one's bytes are gone from the server, the published piece's audio still plays, and the account's count went up by one.
- AE4. **Covers R19.** Given a published piece, when its audio is asked for with `Range: bytes=100-199`, then the answer is 206 with 100 bytes of `audio/mpeg`; and when the piece is taken down, the same request answers 404.
- AE5. **Covers R21, R22.** Given early access is on, when a browser with no cookie asks for `/square?x=1`, then it is redirected to `/square`, which answers 200 with no `Set-Cookie`; and with `AMBIENT_OWNER_ONLY` set it is sent to the early access page instead.
- AE6. **Covers R18.** Given a piece playing from the list, when the visitor follows its title to its page, then the sound does not stop and the bar still shows it.
- AE7. **Covers R7.** Given a signed-in account with no name, when the Square's side of the panel is open, then Publish is off and the panel says where the name is set; a request made past the panel is refused by the server in a sentence.
- AE8. **Covers R3.** Given a server with no SoundCloud credentials and a signed-in account, when the Upload panel opens, then the Square's side shows with its Publish button.
- AE9. **Covers R9.** Given a render that was refused because the account had no room, when the person takes a piece down and presses Publish again, then the same bytes are sent and nothing is rendered.

### Success Criteria

- A person who has never used the site can open the Square from the landing page and have a piece playing in two presses.
- A person with an account gets from a piece on the field to a public address without leaving the Upload panel.
- The landing page's own script and stylesheet are no larger than before, apart from the new link and its feature line.

### Scope Boundaries

Not built, and not planned here:

- Likes, comments, follows, play counts and listener numbers.
- Search, and filtering by tag or by maker. Tags are shown and lead nowhere.
- Embedding a piece's player on another site.
- Editing a published piece's text or cover. Taking it down and publishing again is the way, and gives a new address.
- A private or unlisted piece. Everything on the Square is public, and anyone can save the file.
- Browsing or playing other people's pieces inside the instrument. The Square is its own pages.
- Recording which saved session a piece was published from. Publishing the same piece twice makes two pieces.
- A control for the site's owner to take down another account's piece. Considered and not built: accounts are by invitation, and the server's console removes a piece in one line (R32). Strangers being able to make accounts would change the call.
- Reporting a piece. Considered and not built for the same reason.
- A deeper check of the audio than its first bytes and its size. Considered and not built: the file is only ever served as `audio/mpeg` with sniffing off, by an invited account, under a size limit, and a file that does not play says so to the listener (R33). Open sign-up would change the call.
- A cap on what the whole Square holds. Considered and not built: the per-account limits and R12 bound it.
- A line in the panel for an unfinished publish left by another tab. Considered and not built: the tab that gave way is told in a sentence, and R13 removes what is left.
- Refusing other hosts while development's auto-login is on, as the SoundCloud endpoints do. Considered and not built: it guards a real SoundCloud account there, and here only a development machine's own Square.

### Deferred to Follow-Up Work

- Publishing from the Mac app. Its shell cannot send a slice of raw bytes for the account yet; the same gap holds the SoundCloud upload there.
- Folding the three sliced-upload models (`SoundcloudUpload`, `DesktopBuild`, the new one) into one shared piece of code. Left out because the other two are in use on the live site and this pull request is held.
- A seek on the real host in Safari on a phone and in Chrome. No session reaches the live site; the owner does this once it is live. The range request through the shared proxy is the deploy rehearsal's, before the merge.

### Assumptions

Picks the owner has not confirmed. Each is in one place and cheap to change.

- The name, the Square, and its address `/square` (KTD9). The town game's first scene has the same name. The address is free to change until a first piece is published; after that, a change keeps the old path segment redirecting to the new one, so R16 holds.
- The limits: 20 pieces, 250 MB, 60 MB a piece (constants on the model, R10).
- Listening is open to anyone while early access is on (R14).
- Publishing is never an agent's (R28).
- Which side the Upload panel opens on before the person has chosen (R3).
- A piece is published under the account's current name: a changed name changes it on every piece (R15).
- Accounts stay by invitation, itself a pick the owner has not confirmed (the sharing plan names sign-up open to anyone with the site's code as the other way). The calls not to build an owner's take-down control, reporting, a deeper check of the audio and a cap on the whole Square rest on it.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **Audio arrives in slices at byte offsets and is kept as a plain file per piece.** The model follows `DesktopBuild`: a file named by the server alone under `storage/published/`, a slice taken only where the server's count stands, the count moved with one compare-and-set update. Takes and sound files go up whole in one request, which the proxy's buffering allows. Slices are chosen here because the server can refuse before any audio is sent (R11, R12), a cut-off publish carries on from the bytes held (R9), the panel has a byte count to show (R4), and the proxy that every site on the server shares holds 8 MB of a publish at a time and not 60. Each row removes its own files, after the delete has committed. Nothing is ever removed by folder: `SoundcloudUpload` clears an account's whole folder before each upload, and the same line here would delete every published piece of the account.
- KTD2. **One table, `published_pieces`, and a row is public only once `published_at` is set.** Every public query goes through one `published` scope. The last slice's count and `published_at` are written in the same update, so no row is ever whole and unpublished.
- KTD3. **The server checks what it can, early, and takes the page's word for the rest.** It checks on the first slice that the file begins as an MP3 does, an ID3 tag or a frame sync (a byte `FF`, then a byte whose top three bits are set), and removes the row if not. The byte count is its own. The length and the wave are the page's word, held to sane bounds: the server has no audio tools, both are only shown, and the player goes by the audio element's own length once it has it.
- KTD4. **Public files leave through the one public controller, under the same guards as its pages.** It uses `hand_to_the_server_in_front` so Thruster sends the file with its length and ranges. Where no Thruster stands in front, the controller answers ranges itself through `Rack::Files`, so seeking works in development and in the headless check. The type is the server's own, never the upload's. Audio and covers go out inline with `X-Content-Type-Options: nosniff` and without a public cache header, so no shared cache keeps a piece past its take-down.
- KTD5. **The Square is Inertia pages rendered on the server, with an entry, a stylesheet and a layout of their own.** The landing page's entry and stylesheet are not touched, so its weight stays. The server-side renderer in `app/frontend/ssr/ssr.tsx` resolves both lists of pages. The layout inlines the landing page's stylesheet for the shared look and adds the Square's own. Links between the landing page and the Square are plain links; links inside the Square are Inertia visits.
- KTD6. **The player is one audio element in a persistent layout.** The layout outlives a visit between the Square's pages, which is what keeps the sound going (R18). The playhead and the elapsed time are written to the page from the element's own clock by animation frame, outside React state.
- KTD7. **The wave is 120 whole numbers from 0 to 100, measured in the page from the rendered audio.** `runExport` measures it once from the audio it encodes and carries it on the export's result, so a picked file and a new render both have it without decoding anything again.
- KTD8. **The limits are constants on the model, the page reads them from the server, and announcing is one transaction.** The transaction removes the account's unfinished rows, counts the published ones with the new one, and inserts. With one unfinished row an account at most, nothing needs checking again at the end.
- KTD9. **The place's name and address are written once on each side.** Ruby: the route's path segment and a title constant on the public controller. TypeScript: one module that both the instrument and the Square's pages read. Once a piece is published, a change of the path segment keeps the old one redirecting (R16). Everything else is named for what it is: `PublishedPiece`, `published_pieces`, `PublicPiecesController`, `publish/`, `public-pieces/`, `get_published`, `unpublish_piece`.
- KTD10. **A piece's address is a slug made once: the title in plain letters, then six random characters.** It is checked free before the insert, never changes, and matches `[a-z0-9-]` only, so no suffix or stray character reaches the controller (R21).
- KTD11. **Older pieces are found by page number.** A removed piece shifts the pages by one and breaks nothing, where a cursor on a removed piece would.
- KTD12. **Publishing has its own hook beside `useSoundcloud`.** It reads the text, the cover's scene and the picked file from that hook and owns only what is the Square's: the limits, the list, the stage of a publish, the held render. Tools read it through the agent's host, as they read the SoundCloud hook.
- KTD13. **The agent's side is two tools and one person-only row.** `get_published` reads, `unpublish_piece` takes down, and publish is left off the host's type so no tool can reach it. The person-only cap in the matrix test goes from 12 to 13. The switch between destinations is a view: its row names the two reading tools. Text and cover rows keep naming `set_soundcloud`, and no new tool or row uses the words SoundCloud or share, which other tests pin to other tools.
- KTD14. **The Square's kept renderings last a day, and only real pages are rendered.** A rendering is keyed by the page's props, so a new piece or a take-down is a new key at once, and the day bounds what piles up in the cache that also holds the rate limits. An unknown slug or a page past the end answers the site's plain 404, never a rendered page, so made-up addresses keep nothing. Dates are formatted on the server, so the server's markup and the browser's agree whatever the visitor's time zone.
- KTD15. **A piece has two covers: the one the panel draws, and a small one for the list.** The page paints the same scene a second time at 320 pixels and sends both with the announcement. A list of 24 full covers would be tens of megabytes on a phone. The server could make the small one (libvips is in the image), but nothing on the server decodes an uploaded picture today, and the page already draws the scene at any size.

### High-Level Technical Design

A published piece's life on the server:

```mermaid
stateDiagram-v2
  [*] --> Receiving: announced (text, covers, size, wave)
  Receiving --> Receiving: slice at the server's count
  Receiving --> Published: last byte counted
  Receiving --> [*]: first bytes not an MP3's
  Receiving --> [*]: the account's next announcement
  Receiving --> [*]: silent for an hour
  Receiving --> [*]: the disk refuses a slice
  Receiving --> [*]: account removed
  Published --> [*]: taken down
  Published --> [*]: account removed
```

A publish between the page and the server:

```mermaid
sequenceDiagram
  participant P as Page (Upload panel)
  participant S as Server (account endpoints)
  participant D as Disk (storage/published)
  P->>S: read list and limits
  P->>P: check name, count, export length
  P->>P: render MP3, measure wave, draw both covers
  P->>S: announce (uid, text, tags, size, length, wave, covers)
  S->>S: sweep stale rows, then in one transaction replace the unfinished one, check name, limits, free disk, insert
  S-->>P: piece (receiving, 0 bytes)
  loop each slice of 8 MB or less
    P->>S: put bytes at offset
    S->>D: write at offset, count
    S-->>P: bytes received, or where to carry on
  end
  S-->>P: piece (published, address)
  P->>S: read list and limits
```

What a request to a public address passes:

```mermaid
flowchart TB
  A[GET /square...] --> B{Owner-only site?}
  B -->|yes| C[Early access and sign-in, as every page]
  B -->|no| D{Written the one way?}
  D -->|no| E[Redirect to the address as written the one way]
  D -->|yes| F{Page, audio or cover}
  F -->|list page| G{Page within the list?}
  G -->|no| I[Plain 404, nothing kept]
  G -->|yes| K[Props from published rows, rendered on the server]
  F -->|piece, audio or cover| H{Published piece with that slug, file there?}
  H -->|no| I
  H -->|piece| K
  H -->|audio or cover| J[File handed to Thruster, or ranges through Rack]
```

### Output Structure

```text
app/models/published_piece.rb
app/controllers/published_pieces_controller.rb      (the account's: list, announce, slice, take down)
app/controllers/public_pieces_controller.rb         (anyone's: list, piece, audio, covers)
app/views/layouts/public_pieces.html.erb
db/migrate/<timestamp>_create_published_pieces.rb
app/frontend/lib/place.ts                           (the name and the address, once)
app/frontend/audio/envelope.ts
app/frontend/entrypoints/public-pieces.tsx
app/frontend/entrypoints/public-pieces.css
app/frontend/pages/public-pieces/
  pages.ts  layout.tsx  index.tsx  show.tsx  player.tsx  wave.tsx
app/frontend/pages/live/publish/
  server.ts  use-publish.ts  publish-panel.tsx
app/frontend/agent/tools/publish.ts
docs/publishing.md
```

### System-Wide Impact

- **Who can reach the server's disk.** For the first time bytes an account sent are served to strangers. The path that is sent is built from row ids alone, the type is fixed, and only the `published` scope is read.
- **Storage.** Each account can now hold 250 MB on the volume that holds the databases. R12 keeps a floor under the disk, and R13 removes what was left half sent.
- **Early access.** A second group of pages stands in front of it. The front door's constraint and the landing page's controller are not changed.
- **The server-side renderer.** One Node process now renders two groups of pages. A failure in the Square's pages falls back to the browser rendering them, as the landing page does.
- **The cache.** The Square's kept renderings share Solid Cache with the rate limits. KTD14 bounds them.
- **Agent parity.** Two tools, new matrix rows, station routes for both tools, the person-only count, regenerated documents.
- **The Upload panel.** Its first control becomes a switch that sits above SoundCloud's own states, and its SoundCloud side behaves as before once chosen.
- **The export.** Its result gains the wave. Nothing else about a render changes.

### Risks

| Risk | What keeps it small |
|---|---|
| A public address serves a file it should not | One scope, a path made from ids, slug pattern in the route, tests for unfinished, taken-down and unknown pieces and for a missing file |
| Published audio is deleted by the code that clears an unfinished upload | KTD1: by row, never by folder, with AE3 as a test |
| Seeking fails in production because a layer strips ranges | The X-Sendfile path is the one the Mac app's download already uses; the headless check asks for a range through a real Thruster in front of the production build; the deploy rehearsal asks for a range through the real proxy before the merge (Definition of Done), and the owner seeks on the real host once it is live (Deferred) |
| The first-bytes check is wrong and refuses every publish | A test feeds it the first bytes of the page's own MP3 encoder |
| The landing page changes weight or behaviour | Separate entry, stylesheet and layout; its tests and its copy test run unchanged except for the new link and its feature line |
| The Square's pages break the renderer for the landing page | Unknown page names already throw only for that render; the two-second patience is unchanged |
| Two tabs publish at once | One unfinished publish per account; the tab that gave way is told in a sentence and keeps its render |
| The disk fills | Per-account limits, per-piece limit, free-disk floor, slices of 8 MB, the hourly sweep, a refused write answered as such |
| The name changes after the build | KTD9 |
| The person-only cap test and the SoundCloud count test fail | Both are changed with the reason, in the unit that adds the row |
| The Square is hidden where SoundCloud is not set up | R3 and AE8: the switch and the Square's side sit above SoundCloud's own states |

### Sources

- `app/models/desktop_build.rb` and `app/controllers/desktop_builds_controller.rb`: slices, the free-disk check, handing a file to Thruster, the brakeman note for a path built from a row.
- `app/models/soundcloud_upload.rb`, `app/controllers/soundcloud/uploads_controller.rb`, `app/frontend/pages/live/soundcloud/server.ts` and `use-soundcloud.ts`: the uid, the form with a cover, the slice loop that halves on failure, the stages. Not to be copied: `remove_staged_audio_of`, and the hook letting its held file go on a refusal.
- `app/controllers/welcomes_controller.rb`, `app/views/layouts/welcome.html.erb`, `app/helpers/welcome_helper.rb`, `app/frontend/entrypoints/welcome.tsx`, `app/frontend/ssr/ssr.tsx`: a page for strangers, its guards, its head and its rendering.
- `app/controllers/concerns/account_endpoint.rb`: refusals as JSON sentences, `hand_to_the_server_in_front`, `not_stored`.
- `app/controllers/concerns/piece_access.rb`: the rule that an account with no name is refused.
- `app/models/user.rb`: `NOT_PLAIN`, the rule for text other people are shown.
- `app/frontend/pages/live/export-settings.ts`: `exportLengthSec`, the length of an export before it is rendered.
- `app/frontend/pages/live/session-controls.tsx`: `SavedRow`, a row that asks before it deletes.
- `app/frontend/agent/tools/soundcloud.ts`, `app/frontend/agent/tools/sharing.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/agent/testing.ts`: tool shape, the public-upload pair of rows, `listedAfterChange`, routes, the stand-in host.
- `docs/soundcloud.md`, `docs/sharing.md`, `docs/player.md`, `docs/agent-native.md`, `docs/info-view.md`.

---

## Implementation Units

### U1. Published pieces on the server

- **Goal:** A model that takes a piece's text, covers and audio, holds the limits, and knows when a piece is public.
- **Requirements:** R1, R2, R6, R10 to R13, R15, R16, R19, R31
- **Dependencies:** none
- **Files:**
  - `db/migrate/<timestamp>_create_published_pieces.rb`, `db/schema.rb`
  - `app/models/published_piece.rb`
  - `app/models/user.rb`
  - `test/models/published_piece_test.rb`
- **Approach:**
  1. Table `published_pieces`: the account, the page's uid, the slug, title, description, tags, length in seconds, byte size, bytes received, the wave, `published_at`. Unique on the account with the uid, and on the slug. An index that serves the newest-first list in the total order of `published_at` then id.
  2. `User has_many :published_pieces, dependent: :destroy`.
  3. Text: title and tags are single plain lines by `User::NOT_PLAIN`, squished, with the title present; description keeps its line breaks, normalized as `SoundcloudUpload` does; all to the limits the Upload panel already holds its text to. Tags missing from the form are an empty list.
  4. Numbers: the uid's pattern as `SoundcloudUpload::UID`; size from 1 KB to the per-piece limit; length above zero and under two hours; the wave a list of at most 120 whole numbers from 0 to 100.
  5. Covers: two optional Active Storage attachments, each a JPEG by what Active Storage read of its bytes, the large one under the panel's limit and the small one under 200 KB (KTD15).
  6. The slug per KTD10, made before create.
  7. Announcing per KTD8, with the account's name, the limits and the free disk (R12) checked inside it and each refusal a sentence with its numbers. Before it, unfinished rows of any account that are an hour silent are destroyed (R13).
  8. `receive` and `holds?` per KTD1, the first-slice check per KTD3, the publishing update per KTD2. A slice is refused for a published row.
  9. The file's path is the storage root, the account's id and the row's id. The row unlinks it after the delete commits.
  10. A summary for the account (id, uid, status, title, length, size, bytes received, date, address) and one for the public (slug, title, the account's name or none, length, date as words, wave, tags, description, which covers it has). The public one has no id, no uid and nothing of the account but its name.
- **Patterns to follow:** `app/models/desktop_build.rb` for slices, the path, `mattr_accessor` roots for tests and the free-disk reading, which is copied here as six lines; `app/models/soundcloud_upload.rb` for the uid, the text limits and the cover's check.
- **Test scenarios:**
  - A piece announced with good values is saved, is not published, and has a slug that starts with the title in plain letters.
  - Two pieces with the same title get different slugs; a title with no plain letters gets a slug of random characters alone.
  - Slices sent in order publish the piece when the last byte is counted, and the file on disk is the bytes sent.
  - A slice at the wrong offset is refused and leaves the count; the same slice sent twice is counted once; a slice for a published piece is refused.
  - A first slice that begins with neither an ID3 tag nor a frame sync destroys the row and its file; one that begins with `ID3`, one that begins with `FF FB` and one that begins with `FF F3` (a half-rate MP3) are taken.
  - An account at 20 published pieces cannot announce another; one whose published bytes plus the new size pass 250 MB cannot; a piece over 60 MB or under 1 KB cannot. Each error names its numbers.
  - Covers AE3. Announcing a second piece removes the account's unfinished first one and its file, and leaves a published piece of the same account with its file.
  - Announcing the same uid again answers the same row with its bytes received.
  - An unfinished row an hour silent is destroyed by another account's announcement; one a minute silent is not.
  - With less free disk than the size plus the floor, announcing is refused; with the free space unreadable it is allowed.
  - An account with no name cannot announce.
  - A title with a line break or a direction mark is refused; a description keeps its line breaks; tags not given are an empty list.
  - A wave of 121 values, or with a value of 101, is refused.
  - A cover that is not a JPEG is refused; a piece with no covers is saved.
  - Destroying a piece removes its file and its covers; destroying the account removes its pieces and their files.
  - The public summary of a piece holds the account's name and nothing with an `@`; for an account whose name is nil it holds no name and does not raise.
- **Verification:** the model's tests pass, and `db/schema.rb` gains one table and loses nothing.

### U2. The account's endpoints

- **Goal:** The page lists, announces, sends and takes down over JSON as the signed-in account.
- **Requirements:** R1, R6, R7, R9 to R13, R26, R27
- **Dependencies:** U1
- **Files:**
  - `app/controllers/published_pieces_controller.rb`
  - `config/routes.rb`
  - `test/controllers/published_pieces_controller_test.rb`
- **Approach:**
  1. `include AccountEndpoint`, `wrap_parameters false`, a rate limit on announcing, a sign-in refusal in the feature's own words.
  2. `index`: the account's published pieces newest first, the limits and what is used in pieces and bytes, the Square's absolute address, and whether the account has a name. Every piece's address is absolute, so the panel's Open and Copy and the agent's answer are the same string.
  3. `create`: announce per U1 with the form's fields and the covers. Created answers 201, the same uid again answers 200, a refusal answers the model's sentence. A refusal for want of room carries the limits and what is used beside the sentence.
  4. `audio`: a slice of raw bytes at `offset`, with a length from 1 byte to the slice limit. It answers the piece, or the sentence for bytes that are not an MP3's, or a conflict that says where to carry on. A row that is gone answers 404 with a sentence that says another publish took its place or it was left too long. A write the disk refuses destroys the row and answers 507 as `not_stored` does.
  5. `destroy`: by uid within the account's own pieces. It answers the list as `index` does.
  6. Routes under `/published`, keyed by uid, with `audio` as a member.
- **Patterns to follow:** `app/controllers/soundcloud/uploads_controller.rb`, `app/controllers/desktop_builds_controller.rb`, `test/controllers/desktop_builds_controller_test.rb`.
- **Test scenarios:**
  - Signed out, every action answers 401 with a sentence; with early access on and no cookie it answers the gate's JSON refusal.
  - Covers AE1. A full publish over the endpoints (announce, two slices) ends published, and `index` then lists it with 1 of 20 used and an absolute address.
  - Announcing twice with one uid makes one row.
  - Covers AE2. At the limit, announcing answers 422 with the numbers in the sentence and the limits in the body.
  - Covers AE7. An account with no name is refused in a sentence that says where the name is set.
  - A slice at the wrong offset answers 409 with `bytes_received`; a slice longer than the limit or with no length answers 422.
  - Covers AE3. A second announcement removes the first unfinished piece, and a slice for the first then answers 404 with the sentence that it gave way.
  - A first slice that is not an MP3's answers 422 and the row is gone.
  - A slice the disk refuses answers 507 and the row is gone.
  - Another account's uid answers 404 for `audio` and `destroy`, and that account's piece is still there.
  - `destroy` removes the row and the file and answers the list as it now stands; `destroy` of a uid that is gone answers 404.
  - Announcing more than the rate limit in a minute answers 429 in a sentence.
- **Verification:** the controller's tests pass, and no route outside `/published` reaches these actions.

### U3. The Square's pages and files on the server

- **Goal:** Anyone gets the list, a piece's page, its audio and its covers, and nothing else.
- **Requirements:** R14 to R16, R19 to R24, R33
- **Dependencies:** U1
- **Files:**
  - `app/controllers/public_pieces_controller.rb`
  - `app/views/layouts/public_pieces.html.erb`
  - `app/helpers/welcome_helper.rb`
  - `app/frontend/entrypoints/public-pieces.tsx`, `app/frontend/entrypoints/public-pieces.css` (bare here, filled in U4)
  - `config/routes.rb`
  - `config/brakeman.ignore`
  - `test/controllers/public_pieces_controller_test.rb`
  - `test/integration/isolation_headers_test.rb`
- **Approach:**
  1. The controller is an `InertiaController` with the landing page's guards on every action, the files' included: in front of early access and sign-in unless the site is the owner's alone, any browser, no forgery token, one address (R21, R22). Server rendering is on with the kept rendering of KTD14.
  2. `index`: 24 published pieces of the asked page as public summaries, the page number, and whether older and newer pages exist. Page 1 written as `/square/page/1` redirects to `/square`. A page past the end answers the plain 404, except the first, which renders empty (R24).
  3. `show`: one published piece by slug, or the plain 404.
  4. `audio`, `cover` and the small cover: per KTD4. A missing row or a missing file answers 404. The path sent is the model's own. `config/brakeman.ignore` gets the note the Mac app's download has, with the fingerprint the scan prints.
  5. The layout: the landing page's head with the title, description, canonical address and preview tags taken from what the action set. A piece's description falls back to a sentence that names its maker. A piece with a cover names it as the preview's picture by its absolute address, and one without names the landing page's. It loads the Square's entry and inlines both stylesheets through a helper that takes the stylesheet's name, which `welcome_styles` now calls. The entry and the stylesheet are created here bare (an entry over an empty list of pages, an empty stylesheet), so the layout has something to load in this unit's tests; U4 fills them.
  6. Routes under one path segment (KTD9) with `format: false`, the slug's pattern, and the page number's pattern.
- **Patterns to follow:** `app/controllers/welcomes_controller.rb`, `app/controllers/towns_controller.rb`, `test/controllers/welcomes_controller_test.rb`, `test/controllers/towns_controller_test.rb`, the X-Sendfile test in `test/controllers/desktop_builds_controller_test.rb`, the missing-file rescue in `app/controllers/takes_controller.rb`.
- **Test scenarios:**
  - Covers AE5. With early access on and no cookie, `/square` answers 200 with no `Set-Cookie`; with `AMBIENT_OWNER_ONLY` it is sent to the early access page.
  - Covers AE5. `/square?x=1`, `/square/` and `//square` redirect to `/square`; `/square.json` and `/square/<slug>.mp3` answer 404.
  - The list's props hold published pieces newest first and no unfinished one; 25 pieces give 24 on the first page and 1 on `/square/page/2`; `/square/page/3` answers 404; `/square/page/1` redirects.
  - With no pieces `/square` answers 200 with an empty list.
  - No public page's props contain an `@`, a uid or a row id.
  - A piece's page answers 200 with its title and maker in the head and its cover's absolute address as the preview's picture; an unfinished or unknown slug answers 404 and renders no page.
  - A title with markup in it is escaped in the head.
  - Covers AE4. A published piece's audio answers 200 as `audio/mpeg`, inline, with `nosniff` and no public cache header; with a `Range` header and no server in front it answers 206 with the asked bytes; with the X-Sendfile mark it names the file and leaves the body to the server in front.
  - Covers AE4. A taken-down piece answers 404 at its page, audio and covers.
  - An unfinished piece answers 404 at its audio and covers though its file is on disk.
  - A published row whose file is missing answers 404 at its audio.
  - A piece with no cover answers 404 at both cover addresses and 200 at its page.
  - An old browser's user agent gets the pages, the audio and the covers, and none of them sets a cookie.
  - The isolation headers the site sends everywhere are on the Square's page and its audio.
- **Verification:** the controller's tests pass, brakeman reports nothing new, and the landing page's own tests pass unchanged.

### U4. The Square's pages in the browser

- **Goal:** The list, a piece's page and a player that keeps playing, rendered on the server and taken over in the browser.
- **Requirements:** R14 to R18, R20, R23, R24, R25, R33
- **Dependencies:** U3
- **Files:**
  - `app/frontend/lib/place.ts`
  - `app/frontend/entrypoints/public-pieces.tsx`, `app/frontend/entrypoints/public-pieces.css`
  - `app/frontend/pages/public-pieces/pages.ts`, `layout.tsx`, `index.tsx`, `show.tsx`, `player.tsx`, `wave.tsx`
  - `app/frontend/ssr/ssr.tsx`
  - `app/frontend/test/public-pieces.test.tsx`
- **Approach:**
  1. `place.ts` holds the name in its forms and the path (KTD9).
  2. The entry mirrors the landing page's: its own list of pages, and an answer naming any other page loads that address whole. `ssr.tsx` resolves from both lists, and writes every `<` in the page data it puts in the rendered body as `\u003c`: Inertia's server render escapes only the closing slash there, so a title of `<!--<script>` would otherwise swallow the rendered page into the data element for every visitor.
  3. The layout holds the bar at the top (the Square's name as an Inertia link to the list, on every page, and a plain link to `/` for Ambient Town), the page, and the player's bar at the foot. The foot bar appears with the first play and stays: play and pause, the playing piece's title as a link to its page, its maker, the elapsed and whole time, that piece's wave to seek on, and the sentence of R33 when it applies. The pages keep its height free at their end, so the last row is never under it. It is set as each page's persistent layout (KTD6). It answers a 404 from a visit inside the Square with the sentence of R33 in place and cancels the visit.
  4. The player owns one audio element with `preload="none"`, the piece that is loaded, the rows it was started from, and play, pause, seek and next. Its state that changes by the second stays out of React state (KTD6). Between a press and the element's `playing` the control shows that it is loading. An error from the element becomes the sentence of R33; when it came from "next", the row after is tried, once a row, to the end of the list. Where the browser has the Media Session API the piece's title, maker and cover are given to it.
  5. `wave.tsx` draws the values as one SVG shape with the played part over it, so the server's markup has the wave. A press or a drag on the wave of a piece that is not loaded loads it and plays from that point. Only the loaded piece's wave is a slider and a tab stop to assistive technology: arrow keys seek five seconds, Home and End go to the ends. The wave takes `touch-action: pan-y`, so a drag across it seeks and a drag down it scrolls.
  6. A row of the list: the small cover with fixed size and lazy loading, the title as a link to the piece's page and cut to one line, maker, length, date, wave, play. The piece's page: the large cover, the whole title, the description with its line breaks kept and long words wrapped, tags, Copy link. Text is rendered as text, never as markup or links. A piece with no cover shows a plain block in the theme's colour.
  7. The piece's page is rendered with the browser's own audio control, which the page hides once its script has mounted (R23). A control that was started before the mount is handed over first: the player loads that piece at the control's time, plays if the control was playing, and the control is paused, so one sound is left with one set of controls (R17). Older, newer and newest are plain numbered links that Inertia visits.
  8. Each page sets the document's title in an effect, since a visit inside the Square does not run the layout's head again.
  9. The empty state of R24.
  10. The look follows the landing page: its bar, its type, its grid classes and its theme variables, with only what is new in `public-pieces.css`. At 640 pixels and under a row is two lines (cover, title and maker with play; then the wave with length and date), controls are 40 pixels at least, and the foot bar keeps clear of the phone's own bar with `env(safe-area-inset-bottom)`.
- **Execution note:** build the player's logic against a stand-in audio element first, so play, seek, next and the error path are proven without a browser.
- **Patterns to follow:** `app/frontend/pages/welcome/show.tsx` for the bar and the classes, `app/frontend/pages/welcome/player.tsx` for a playhead moved outside React, `app/frontend/entrypoints/welcome.tsx`.
- **Test scenarios:**
  - The list renders each piece's title, maker, length as minutes and seconds, and date, and with no pieces renders the empty state.
  - Rendered to a string as the server does, the list's markup contains the titles as links and the waves, the piece's page contains an audio control with the audio's address, and neither throws without a window.
  - A list with a piece titled `<!--<script>`, and one whose maker's name is that, rendered through the server entry and parsed as HTML, still has the root element with the rows in it and page data that parses.
  - After mounting, the piece's page hides the browser's own audio control.
  - A piece started on the browser's own control before mounting carries on in the player from the same second, and the control is paused.
  - Pressing play on a row sets the audio element's source to that piece's audio address and plays; pressing it again pauses; pressing another row's play moves the source.
  - Pressing at three quarters of a wave seeks to three quarters of the length; before the element knows its length the server's length is used.
  - When the element ends, the next row of the list it was started from is loaded and played; at the end of the list it stops; on a piece's page opened alone it stops.
  - An error from the element shows the sentence of R33 and leaves the other rows playable; an error on a piece reached by "next" moves on to the row after.
  - The wave answers arrow keys, Home and End.
  - Covers AE6. A visit from the list to a piece's page keeps the same audio element and its source, and the document's title becomes the piece's. So does a visit by the Square's name in the top bar.
  - On a piece's page with another piece playing, the foot bar's play pauses and plays the playing piece, its wave seeks it, and its title leads to that piece's page.
  - A press at half of the wave of a row that is not loaded loads that piece and plays it from half its length; that wave is then the slider and the one before is not.
  - Between the press and the element's `playing` the control is marked as loading.
  - A visit inside the Square that comes back 404 shows the sentence and leaves the page and the source as they were.
  - A description with markup or an address in it is shown as text, with no link.
  - A piece with no name beside it renders no "by" line.
- **Verification:** the tests pass, the type check passes, and the landing page's built script and stylesheet are what they were but for the new link and its feature line.

### U5. The page's side of publishing

- **Goal:** The export carries the wave, and a hook publishes, lists and takes down.
- **Requirements:** R1, R2, R4, R5, R7 to R11, R13
- **Dependencies:** U2, U4 (for `place.ts`)
- **Files:**
  - `app/frontend/audio/envelope.ts`, `app/frontend/audio/envelope.test.ts`
  - `app/frontend/pages/live/export-job.ts`, `app/frontend/pages/live/export-file.ts`, `app/frontend/pages/live/use-export.ts`
  - `app/frontend/pages/live/soundcloud/use-soundcloud.ts`
  - `app/frontend/pages/live/publish/server.ts`, `app/frontend/pages/live/publish/use-publish.ts`
  - `app/frontend/pages/live/publish/server.test.ts`, `app/frontend/test/use-publish.test.tsx` (a component test under `pages/` fails `pages-hold-no-component-tests.test.ts`)
- **Approach:**
  1. `envelope.ts`: 120 values per KTD7 from the rendered channels, the loudest part at 100. Silence gives zeros.
  2. `runExport` measures it once and puts it on `ExportResult`; `RenderedFile` carries it; `renderForUpload` takes the format to render, so the SoundCloud side keeps its own and publishing asks for MP3.
  3. The cover's drawing to a JPEG takes a size, so the hook makes the small cover of KTD15 from the same scene. `useSoundcloud` exports what is needed for that and nothing of its behaviour changes.
  4. `server.ts`: the list with limits, announce as a form, a slice as raw bytes, take down. Refusals become `ServerError`, a wrong offset becomes `WrongOffset`, both from the existing modules. A room refusal carries the limits it came with.
  5. `use-publish.ts` per KTD12. Its stages are idle, rendering, clipped, sending, done and failed.
  6. Before rendering it checks the account, the name, the count, and the size the export's length gives at the MP3's bytes per second against the per-piece limit and the room last read (R7, R11). Sizes are worked out and shown in megabytes of 1,048,576 bytes (R10), not through the export panel's size formatter, which counts 1,000,000.
  7. It holds the render through a clip (R5) and through every refusal and failure (R9), and lets it go when the piece is published, the piece on the field changes or another file is picked. A picked MP3 is the held file; a picked WAV is not used (R2).
  8. It sends slices of 8 MB halved on failure, carries on from the server's count, and on a 404 for a slice says the sentence the server gave and announces again with the same uid on the next press.
  9. It reads the list when the Square's side is first shown, when the window comes back to the front, and after its own publish or take-down. A take-down answered 404 drops the row and reads the list.
  10. With no server it answers the note and the site of R8 and does nothing else. A refusal for want of a sign-in is passed to the page as the SoundCloud hook passes it.
  11. It reports whether it is running, for the page's one-transfer rule (R4).
- **Patterns to follow:** `app/frontend/pages/live/soundcloud/server.ts`, `use-soundcloud.ts` and their tests.
- **Test scenarios:**
  - The envelope of a ramp rises; of silence is all zeros; of a sound shorter than 120 samples is 120 values without a NaN.
  - An export's result and the file made from it carry 120 values.
  - The first bytes of what the page's MP3 encoder writes are an ID3 tag or a frame sync, by the same rule the server uses.
  - Covers AE1. Publishing a rendered piece announces once with both covers, sends every byte in order, ends on done with the address, and reads the list.
  - A picked MP3 is sent as it is and nothing is rendered; a picked WAV is not sent and an MP3 is rendered.
  - Covers AE2. With the count full nothing is rendered and the stage is failed with the number in the sentence; with an export too long for a piece nothing is rendered and the sentence gives the length, the size and the limit.
  - Covers AE9. A room refusal from the server keeps the render: after a take-down, Publish sends the same bytes and renders nothing.
  - A clipped render stops at clipped; Publish anyway sends the same bytes without rendering again.
  - A slice that fails is sent again at half the size; a wrong-offset answer carries on from the server's count.
  - A 404 for a slice ends on failed with the server's sentence and keeps the render; the next press announces with the same uid and sends from 0.
  - Changing the piece on the field lets the held render go, and the next press renders.
  - With no server, publish does nothing and the note names the site.
  - Take down removes the piece from the list the hook holds and updates what is used; a take-down answered 404 does the same.
  - A cover the browser cannot draw publishes the piece with no covers.
- **Verification:** the tests pass, and the SoundCloud hook's tests pass unchanged.

### U6. The Upload panel

- **Goal:** The person switches destination, publishes, sees the address and the list, and takes a piece down.
- **Requirements:** R3 to R8, R10, R25, R30
- **Dependencies:** U5
- **Files:**
  - `app/frontend/pages/live/publish/publish-panel.tsx`, `app/frontend/test/publish-panel.test.tsx`
  - `app/frontend/pages/live/soundcloud/soundcloud-panel.tsx`
  - `app/frontend/pages/live/index.tsx`
  - `app/frontend/pages/live/use-palette-commands.ts`
- **Approach:**
  1. The switch of R3 at the top of the panel, built from the cells the panel's Private and Public switch uses. It, the cover and the text sit above the part of the panel that returns early for SoundCloud's own states (not configured, not connected), so only "no server" and "signed out" are shared by both sides. The panel's first line names the chosen destination, and so does every word on the chosen side: the Upload cell that opens the panel names both, and on the Square's side the sign-in's lead and the controls shared with SoundCloud name the Square.
  2. The Square's side: both counts used and allowed, what will be sent with the line of R2, a line above the button that reads "Anyone can listen to this and save the file. It is shown as by <the account's name>.", Publish, the stage with its progress, Publish anyway on a clip, the address with Open and Copy when done, a link to the Square, and the list with Open and Take down (R6). Open is a new tab on the absolute address. Take down asks as `SavedRow` asks before a delete.
  3. The stage words are the Square's own: Rendering, Sending, Published. SoundCloud's stay as they are.
  4. The header's note for a running, finished or failed publish follows `SoundcloudNote`.
  5. The live page makes the publish server where it makes the SoundCloud one, calls the hook beside `useSoundcloud`, turns each side's button off while the other side runs (R4), and counts a running publish among what makes leaving the page ask.
  6. A Find command opens the panel on the Square's side.
  7. Every control gets `infoProps`. Publish's says that anyone can listen to and save what is published.
- **Patterns to follow:** `app/frontend/pages/live/soundcloud/soundcloud-panel.tsx` (`UploadControls`, `Service`, `SoundcloudNote`), `app/frontend/pages/live/session-controls.tsx` (`SavedRow`), `docs/info-view.md`.
- **Test scenarios:**
  - Covers AE8. With SoundCloud not configured and with no account connected, the panel opens on the Square and shows Publish.
  - With a SoundCloud account connected and no choice made, the panel opens on SoundCloud; choosing the Square shows its side and is remembered on the next mount.
  - With SoundCloud chosen the panel renders what it rendered before the switch existed.
  - The Square's side shows "3 of 20 pieces" and the megabytes from the hook's limits.
  - With a WAV picked the panel says an MP3 will be rendered.
  - Covers AE7. With no account name Publish is disabled and the sentence names Settings, Account.
  - Signed out, the Square's side shows the panel's sign-in; with no server it shows the note and a link to the Square on the site.
  - While sending, the progress shows and Publish is disabled; done shows the address and Copy puts it on the clipboard.
  - While a SoundCloud upload runs, Publish is disabled and its info text says why; while a publish runs, Upload is.
  - Take down asks, and only after the yes calls the hook; the row then leaves the list.
  - With the Square chosen, no text in the panel says SoundCloud but the switch, signed in and signed out.
  - The line above Publish names the account's name.
  - `undescribedControls` of the panel on either side is empty.
  - The Find command opens the panel with the Square chosen.
- **Verification:** the tests pass, and the panel's existing tests pass with SoundCloud chosen.

### U7. Agent tools, the matrix and the routes

- **Goal:** An agent reads the Square's side and takes a piece down, and the matrix says publishing is the person's.
- **Requirements:** R26 to R29
- **Dependencies:** U5, U6
- **Files:**
  - `app/frontend/agent/tools/publish.ts`, `app/frontend/agent/tools/publish.test.ts`
  - `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tools/session.ts`
  - `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`
  - `app/frontend/agent/coverage.ts`, `app/frontend/agent/coverage.test.ts`, `app/frontend/agent/station-routes.ts`
  - `app/frontend/agent/tools/soundcloud.test.ts`
  - `app/frontend/pages/live/index.tsx`
  - `docs/agent-native.md`
- **Approach:**
  1. Two tools in area `input` per KTD13. `get_published` takes `waitSec`, which waits only for a running publish to end. `unpublish_piece` takes the `pieceId` that `get_published` hands out, never a title, and its description carries the sentence the panel asks with.
  2. The host gets the publish hook with `publish` left off its type.
  3. Rows after the SoundCloud rows: reading the Square's side, the switch between destinations as a view, finding the Square's address and a published piece's address where the person presses Open or Copy, the person-only publish, Publish anyway as the person's, the list, take down. The rows for text and cover stay as they are.
  4. Both tools get a station route that runs here. The new Find command gets its route.
  5. `get_state` gains a short block for publishing and a hint only while a publish runs or has failed. A hint names keys, never a title.
  6. The cap in `coverage.test.ts` and the exact count in `tools/soundcloud.test.ts` go to 13, with a sentence for the thirteenth.
  7. The documents are regenerated, and `docs/agent-native.md` gets a short hand-written part on what an agent may do with the Square.
- **Patterns to follow:** `app/frontend/agent/tools/soundcloud.ts` and its test, the public-upload pair of rows in `coverage.ts`, `listedAfterChange` in `app/frontend/agent/tools/sharing.ts`.
- **Test scenarios:**
  - In the static build `get_published` answers the Square's address and what is needed, and no list.
  - Signed in, it answers the limits, what is used and each piece with `pieceId`, title, address, length and date, and nothing that looks like picture data or an email address.
  - With `waitSec` and a publish running on the stand-in, it returns when the publish ends, with the address; with nothing running it returns at once.
  - No tool publishes: the host handed to tools has no `publish`, and a person's publish on the stand-in shows in `get_published` and `get_state`.
  - `unpublish_piece` with an unknown id refuses and changes nothing; with a real id it returns the list after the change; a piece already gone is reported as taken down; it is marked consequential and its description says to ask the person first.
  - Signed out, with no account name, and on a station in control mode, the answers name the next step and whose it is.
  - The matrix has a person-only row for publishing whose note says whose press it is, and `coverageCounts().personOnly` is 13.
  - A search for "soundcloud" still answers the three SoundCloud tools alone, and the sharing searches still rank `share_session` first.
  - Every tool has a station route and every Find command a route.
- **Verification:** `npx vitest run app/frontend/agent` passes and `docs/agent-native.md` matches what the test generates.

### U8. Links, words, documents and the whole thing in a browser

- **Goal:** The landing page leads to the Square, the documents say how it works and what a way back costs, and the feature is seen working end to end.
- **Requirements:** R20, R25, R31, R32
- **Dependencies:** U3, U4, U6, U7
- **Files:**
  - `app/frontend/pages/welcome/show.tsx`, `app/frontend/pages/welcome/copy.ts`, `app/frontend/test/welcome-copy.test.ts`
  - `docs/publishing.md`, `docs/soundcloud.md`, `README.md`, `DEPLOYING.md`
- **Approach:**
  1. A plain link to the Square in the landing page's bar, as a second small cell in the bar's name row before the door and outside the "On this page" list, so it shows at 390 pixels, and a feature line marked Account and Untried in `copy.ts`, with the copy test told of it.
  2. `docs/publishing.md`: what a person does, the limits and where they are set, the addresses, what the server stores and where, what is checked and what is not, the agents' part, what is not built, what is left as it is (anyone can save the file, an open page of a gone piece stays until reloaded, an owner-only site's addresses open for the owner alone), and what was measured and never heard.
  3. `DEPLOYING.md`: the new table and the `storage/published` folder on the volume, that no setting is new, that an older build ignores the table and the files, that before the schema is stepped back `PublishedPiece.destroy_all` is run from the newer build's console (stepping back drops the rows and leaves each file and cover attachment behind, and a later step forward hands out the same ids again, so a new piece would inherit an old one's audio and covers), and the console line that takes a piece down beside the one that removes an account.
  4. The headless check of the Verification Contract.
- **Test scenarios:**
  - The landing page's copy test passes with the new line and its marks, and the page renders a link whose address is the Square's.
  - Test expectation for the documents: none, they are prose.
- **Verification:** the landing page's tests pass, and the headless check's results are written down for the pull request.

---

## Verification Contract

| Gate | Command or method | Proves |
|---|---|---|
| Rails tests | `bin/rails db:test:prepare` then `bin/rails test` | U1 to U3, and that nothing existing broke |
| Ruby style | `bin/rubocop` | house style |
| Security scan | `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | no new warning beyond the noted file send |
| Type check | `npm run check` | U4 to U7 |
| Unit tests | `npm test` | U4 to U8 |
| Agent rules | `npx vitest run app/frontend/agent` | the matrix, routes, finding, the guide's cap, every tool walked |
| Builds | `bin/rails assets:precompile` in production mode, which builds the page's bundles and the server-side bundle, and `npm run standalone` | the Square's entry and the renderer build, and the static build still builds |
| Headless browser, development server | Playwright with Chromium, signed in as the owner by auto-login | publish a short piece from the panel, read its address, open `/square` in a context with no cookies, play, seek, move to the piece's page with the sound going, take it down and see 404 |
| Headless browser, production build behind Thruster | the same context with no cookies | the page arrives rendered, the audio answers 206 to a range with its type and no compression, no cookie is set |
| Headless browser, a phone | a 390 pixel wide context with touch, on the development server | the landing page's link to the Square shows, a row is two lines with nothing cut or scrolling sideways, a tap plays, a drag on the wave seeks, the foot bar covers no row |
| Weight | compare the landing page's built script and stylesheet before and after | Success Criteria |

Cloud sessions run Ruby 3.3.6 where the repository pins 3.4.2, and say so with their results. Nothing is heard by a session: what plays is measured by the audio element's clock and the bytes fetched.

---

## Definition of Done

- Every requirement R1 to R33 is true on the branch, and each unit's tests and verification pass.
- Every gate of the Verification Contract was run on the final head and its result is in the pull request, with what was not checked said plainly.
- `db/schema.rb` differs by one new table only, and no server setting is new.
- The landing page's script and stylesheet weigh what they did, apart from the new link and its feature line.
- No code from an approach that was tried and dropped is left in the diff.
- `docs/publishing.md` exists, `docs/agent-native.md` is regenerated, and `DEPLOYING.md` says what a way back loses.
- The pull request is a draft, says it is held and why, lists the Assumptions for the owner, names what only the owner can try (listening, a first real publish, the name), and asks the deploy rehearsal for a range request on the audio through the real proxy.
- The pull request is not merged from this plan. It merges on the deploy rehearsal's word.
