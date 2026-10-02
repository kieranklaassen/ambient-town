---
title: Upload to SoundCloud - Plan
type: feat
date: 2026-10-02
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Upload to SoundCloud - Plan

## Goal Capsule

- **Objective:** The owner can put the piece on the field onto their own SoundCloud account from inside Ambient Town, with a cover and text made from the piece, and gets the track's link back.
- **Means:** The Rails app holds the SoundCloud sign-in and relays the upload; the browser renders the audio, draws the cover and edits the text (KTD1, KTD2).
- **Authority:** the owner's request, then the Requirements below, then the Key Technical Decisions, then the units. The Assumptions are bets the owner has not confirmed; a correction from the owner outranks them.
- **Stop conditions:** stop and report if SoundCloud's API as specified in its OpenAPI file cannot do an upload this way, or if the work would need a change to the export render itself (owned by another branch).
- **Execution profile:** one pull request against `main`, checked with the repo's own commands run locally because GitHub Actions is not starting jobs on this repository.
- **Who finishes:** the pull request is merged on local checks under the owner's standing instruction. Registering a SoundCloud app, setting its two keys and the first real upload are the owner's.

---

## Product Contract

### Summary

A new Upload cell beside Export opens a SoundCloud panel. The owner connects their SoundCloud account once, sees a cover drawn from the piece and a title, description and tags drafted from it, edits what they like, and presses Upload. The app renders the same file Export makes, sends it, and shows the link to the track, which is private unless the owner switched it to public.

### Problem Frame

A piece made in Ambient Town leaves the app only as a WAV file in the downloads folder. Getting it heard means opening SoundCloud, choosing the file, inventing a title and a description, and finding or making a picture, every time. The owner asked for the app to do that itself and to make the picture and the words too.

SoundCloud's sign-in needs a client secret at the token exchange and hands out single-use refresh tokens, so something has to keep secrets between visits. The Rails app already has the owner's sign-in and a database; the static build, the desktop app and the hosted try-it page have neither.

### Requirements

**Connecting**

- R1. The signed-in owner connects a SoundCloud account from the panel, approves on SoundCloud's own page in a new tab, and the panel then shows which account is connected, with its profile link.
- R2. Connecting never navigates or reloads the app's page: what is playing carries on and nothing on the field is lost.
- R3. The owner can disconnect; the app then forgets its tokens for that account.
- R4. When the server has no SoundCloud client configured, the panel says which settings to add and which redirect address to register.
- R5. When SoundCloud no longer accepts the stored sign-in, the panel says so and offers Connect again; nothing else is lost.

**Text and cover**

- R6. The panel fills in a title, a description and tags written from facts about the piece: its key and chords, the instrument, the sounds on the field, its length and its seed.
- R7. With a model key on the server, Draft asks the model the agent already uses for better text from the same facts; without one, or when the model fails, the text written from the facts stays and the panel says which wrote it.
- R8. Every text field is the owner's to edit, and a draft never replaces text the owner typed unless they press Draft.
- R9. The panel shows a square cover drawn in code from the piece: its strokes where they sit in time and in the room, in the colours of the current theme. The same piece gives the same cover; Another draws a different one.
- R10. The cover and the text can be taken out without uploading: Download cover saves the image, and the text can be copied.

**Uploading**

- R11. Upload renders the piece exactly as Export does, with the same passes and held notes, and sends that file; there is no second way of rendering.
- R12. The track is private unless the owner switched the panel to public, and it is never offered for download on SoundCloud.
- R13. While it runs the panel shows where the upload is: rendering, sending with how much has gone, publishing on SoundCloud, then done with the track's link, or failed with the reason in words.
- R14. A render that clips stops before anything is sent, says by how much, and goes on only when the owner presses Upload anyway.
- R15. The upload carries on when the panel is closed, and a reloaded page or a second tab shows the latest upload's state and link.
- R16. One upload runs at a time per account, and pressing Upload again while one is running makes no second track.
- R17. A failed or cut-off upload can be sent again without rendering again, for a day; when the app cannot tell whether SoundCloud made the track, it says so and tells the owner to look before sending again.
- R18. When SoundCloud takes the audio but not the cover, the upload still succeeds and the panel says the cover was left off.

**Where it runs**

- R19. In the static build, the desktop app and the try-it page the panel still shows the cover and the text with Download cover and Copy, and says that uploading needs the signed-in hosted app.
- R20. Signed out on the Rails app, the panel asks for the sign-in in place, as Save does.

**Agents**

- R21. An agent can read the SoundCloud state, set the text, the sharing and the cover, ask for a draft, upload privately and read the link back.
- R22. Only the person can connect or disconnect the account, and only the person's own press on Upload publishes a public track.
- R23. No token, authorization code or verifier ever reaches the page, a tool result or a log line.

### Scope Boundaries

Not built, and why:

- Sending the file from the browser straight to SoundCloud. It would skip the server's disk and the second transfer, but whether SoundCloud answers a browser's cross-origin upload could not be checked from here, and it hands the access token to page script. A real account that shows it works would change this.
- Editing, replacing or deleting a track after it is up, and changing its sharing. The link opens the track on SoundCloud, where all of that already exists.
- A list of past uploads. The panel keeps the latest one; older tracks are on SoundCloud.
- A check of the account's remaining upload time before sending. SoundCloud's own refusal is shown in words; a wasted transfer on a full account is the cost.
- Telling the owner a piece was already uploaded. Uploading again is a plain second press and makes a second track.
- Cancelling an upload once it has started.
- Signing the app out at SoundCloud on disconnect. The app forgets its tokens; the owner can also remove the app in SoundCloud's settings.
- A cover from an image model. The cover is drawn in code from the piece.
- A genre control. Every track is sent as Ambient.
- A keyboard shortcut for the panel. The Upload cell is the way in.
- Uploading from the desktop app. It shows the static build, which has no server, so a piece made there, including every piece that uses a VST3 or Audio Unit plug-in, leaves as Export, Download cover and Copy, and goes up through SoundCloud's own page.
- Other services.

#### Deferred to Follow-Up Work

- Moving the Upload action into the reworked export panel, and sending MP3, once the export rework on its own branch has merged. The server takes WAV only until then.
- Info-view text for the new controls once the info view is on `main`; until then each control carries a `title`.

### Open Questions

None block the build. For the owner, with what was assumed:

- Whether the upload should work without the Rails app at all. Assumed no; see Assumptions. The cost of that bet: a piece made in the desktop app cannot be uploaded by this work, and the desktop app is the only place plug-ins play, so no piece that uses a VST3 or Audio Unit can be uploaded. If those are the pieces meant for SoundCloud, the sign-in has to live somewhere the desktop app can reach, which is a different build.
- Whether the owner's SoundCloud account can register an app at all (the registration tool mentions Artist Pro), and which plan it is on. Without a client id nothing uploads and only the cover and text deliver anything; on a free plan SoundCloud's example quota is three hours of audio in total, and a full account refuses an upload only after the whole file has been sent.
- What "similar to what we already did" referred to for the image and text. Assumed the server-side model work behind the agent window.
- Five things only a real SoundCloud account can show: whether a free account may set a cover through the API, whether a track is still private and not downloadable after its cover was set, whether a token refresh needs the redirect address, SoundCloud's real limits for file size and text lengths, and what the link of a private track looks like.

---

## Planning Contract

### Assumptions

These are unconfirmed bets made without the owner.

- The feature is tied to the Rails app and its owner sign-in.
- "Text similar to what we already did" means text drafted by the model through RubyLLM, as the agent window's turns are.
- "Programmatic image creation" means a cover drawn in code from the piece, not a generated picture.
- Tracks default to private.
- The panel opening with only cover and text where there is no server is wanted.
- An agent may upload privately on its own.
- Limits used until a real account says otherwise: 500 MB per file, a title of 100 characters, a description of 4,000, twelve tags of 30 characters each, a cover JPEG under 2 MB at 1400 by 1400.

### Key Technical Decisions

- KTD1. **Rails relays the upload.** The browser sends the file to Rails and a job posts it to SoundCloud. The client secret and the tokens stay on the server (R23), and the server-to-server call does not depend on SoundCloud's browser policy.
- KTD2. **The browser makes everything that comes from the piece.** The render, the cover and the text written from facts are made in the page, where the piece lives. The server never reads the score.
- KTD3. **Consent opens in a new tab from a form post.** Every page is served with `Cross-Origin-Opener-Policy: same-origin`, which cuts a popup off from its opener, and the app page must not navigate (R2). The callback page tells the app tab over a `BroadcastChannel`; the app tab also re-reads the status when it regains focus.
- KTD4. **The file goes up in parts.** The browser creates the upload with a small form, then puts the audio in slices of about 8 MB at a byte offset, each its own request. Thruster's read timeout is 30 seconds for a whole request and Kamal's proxy gives a response 30 seconds, so one request carrying 100 MB from a home connection would be cut. Parts also give the progress R13 asks for and a retry of one slice. A slice that fails is sent again from the same offset at half the size, down to 1 MB, and the smaller size is kept for the rest of that upload, so a slow line gets through with more requests.
- KTD5. **Staged audio is a plain file, not an Active Storage blob.** It lives under `storage/soundcloud/` only until SoundCloud has it or a day has passed, and the job streams it from its path. The cover is small and kept as an attachment.
- KTD6. **The job never posts a track twice by itself.** It claims the upload by moving it from `queued` to `sending` in one update. A job that finds it already `sending` marks it `interrupted`. Nothing is retried automatically: creating a track cannot be repeated safely, and Solid Queue hands a running job back to the queue on a deploy.
- KTD7. **The cover is set in a second request.** The job creates the track without artwork, then updates the track with the cover. SoundCloud's specification marks artwork "only for PRO users" and does not say whether other accounts are refused or ignored; a refused cover then costs only the cover (R18). The cover request repeats the track's sharing and `downloadable=false`, because the specification gives the update form the defaults `public` and `true` and does not say that an omitted field is left alone (R12).
- KTD8. **Tokens are refreshed without a transaction around the HTTP call.** Rails opens SQLite transactions with `BEGIN IMMEDIATE`, so a lock held across a call to SoundCloud would block every other write. The refresh reads the pair, calls SoundCloud with the redirect address kept on the connection (the specification requires it on a refresh, and a job has no request to take it from), and writes the new pair at once with a guard on the old refresh token. A refused refresh marks the connection as needing a reconnect and keeps the row (R5).
- KTD9. **Token columns use Active Record encryption with keys derived from `secret_key_base`.** No new secret is needed to deploy; credentials may still set their own keys.
- KTD10. **One redirect address.** SoundCloud allows one app per person with one registered redirect address. `SOUNDCLOUD_REDIRECT_URI` names it; unset, it is this request's own `/soundcloud/callback`. The address used at connect time is stored on the connection. A connect started from another origin than the configured address is refused with a sentence, since its state cookie would not come back.
- KTD11. **Net::HTTP, no new gem.** Multipart with a file stream is in the standard library. Faraday is only in the bundle through RubyLLM.
- KTD12. **A stand-in SoundCloud behind two base URLs.** `SOUNDCLOUD_API_BASE` and `SOUNDCLOUD_AUTH_BASE` point the client at `test/support/fake_soundcloud.rb`, the way `ANTHROPIC_API_BASE` points the agent at `test/support/fake_anthropic.rb`. Tests and the browser check run against it; no real upload happens in this work.
- KTD13. **The public gate is in the agent tool.** `upload_to_soundcloud` refuses while the panel is set to public and says that publishing publicly is the person's press. A person's press and a tool end in the same request, so the server cannot tell them apart; this matches the trust model in `docs/outside-agent.md`. The gate binds what is sent, not what the panel shows later: an upload takes its text, sharing and cover as a snapshot when it starts, and the tool passes `private` itself.
- KTD14. **The text written from facts is TypeScript.** It has to work where there is no server (R19). The draft endpoint only adds the model.

### High-Level Technical Design

Connecting and uploading, across the page, Rails, the job and SoundCloud:

```mermaid
sequenceDiagram
  participant P as Page
  participant T as New tab
  participant R as Rails
  participant J as Job
  participant S as SoundCloud

  P->>T: form post, target _blank
  T->>R: POST /soundcloud/connection
  R-->>T: redirect to authorize (state, code_challenge)
  T->>S: owner approves
  S-->>T: redirect /soundcloud/callback?code&state
  T->>R: GET callback
  R->>S: POST oauth/token (code, verifier, secret)
  R->>S: GET /me
  R-->>T: "Connected" page
  T-->>P: BroadcastChannel: connected
  P->>R: GET /soundcloud/connection

  P->>P: bounce(), cover, text
  P->>R: POST /soundcloud/uploads (text, sharing, size, cover)
  loop each 8 MB
    P->>R: PUT uploads/:uid/audio?offset=n
  end
  R->>J: enqueue when all bytes are in
  J->>S: POST /tracks (audio, text, sharing, not downloadable)
  J->>S: PUT /tracks/:urn (cover, sharing again, not downloadable)
  loop until done or failed
    P->>R: GET uploads/:uid
  end
```

An upload's states. `rendering` exists only in the page; the rest are the record's `status`:

```mermaid
stateDiagram-v2
  [*] --> rendering: Upload pressed
  rendering --> receiving: record created
  rendering --> [*]: render failed or clips and not confirmed
  receiving --> queued: all bytes in
  receiving --> failed: no slice for 2 minutes
  queued --> sending: job claims it
  sending --> done: SoundCloud made the track
  sending --> failed: SoundCloud refused, the sign-in is gone, or unreachable before any byte left
  sending --> interrupted: cut off after bytes left, or claimed twice
  failed --> queued: Send again
  interrupted --> queued: Send again
  done --> [*]
```

The record's stored status is read through one method on the model, and `create`, `retry`, `show` and the connection status all use it:

- A `receiving` upload that has had no slice for 2 minutes reads as `failed` with "The transfer stopped before the server had the whole piece. Press Upload to send it again." Nothing reached SoundCloud, so it stops counting as active at once. The bytes lived only in the page that was sending them.
- A `queued` or `sending` upload untouched for 30 minutes reads as `interrupted`. While the job streams the file it touches the record at most every 30 seconds, so the rule measures silence and not how long a large file takes.
- `receiving`, `queued` and `sending`, read this way, count as active for R16.

What the panel says for each: the page's own `rendering` shows "Rendering"; `receiving` shows "Sending" with the bytes gone; `queued` and `sending` show "Publishing on SoundCloud"; `done`, `failed` and `interrupted` show their own words.

### Output Structure

```text
app/controllers/soundcloud/
  connections_controller.rb   show (JSON status), create (start), destroy
  callbacks_controller.rb     show (HTML result page)
  drafts_controller.rb        create
  uploads_controller.rb       create, show, audio, retry
app/models/
  soundcloud.rb               settings, errors
  soundcloud/client.rb        HTTP to SoundCloud
  soundcloud/draft.rb         text from the model
  soundcloud_connection.rb
  soundcloud_upload.rb
app/jobs/soundcloud_upload_job.rb
app/views/soundcloud/callbacks/show.html.erb
app/frontend/pages/live/soundcloud/
  cover-art.ts                scene from the piece, painter, JPEG
  track-text.ts               facts, text from facts, limits
  server.ts                   fetch client
  use-soundcloud.ts           page-level state
  soundcloud-panel.tsx        the panel and the header cell
app/frontend/agent/tools/soundcloud.ts
test/support/fake_soundcloud.rb
docs/soundcloud.md
```

### System-Wide Impact

- **The server stops being stateless about the outside world.** `docs/agent-native.md` says the server is one endpoint that stores nothing for the agent; it gains stored tokens, upload records and a second use of the model. That text is corrected in U8.
- **Disk.** Staged audio sits on the one volume that also holds the SQLite databases. At most one staged file exists per account, up to 500 MB, for a day: a new upload removes every earlier one's file, and Send again refuses and removes a file older than a day.
- **Jobs.** This is the app's first job. Production runs Solid Queue inside Puma; development uses Rails' in-process adapter, which loses a queued job on restart, hence the 30-minute rule above.
- **Person-only rows.** The parity matrix allows six rows only a person can do and has five. Connect and disconnect takes the sixth.
- **The agent guide** is capped at 20,000 characters and had 8 free when measured (19,992 at `4e365f1`); measure again before building. Three tools cost about 140 characters with the person-only mention, so trimming the guide's prose is part of U8, not a fallback. The three tools go in the existing "Input, MIDI and export" area and behaviour goes in tool descriptions.
- **Development with auto-login.** Auto-login signs every visitor in as the owner, tunnel visitors included. While auto-login is on, the SoundCloud endpoints answer only when the request's host is `localhost`: a tunnel's requests arrive from 127.0.0.1 too, and only the host tells them apart.

### Risks and Dependencies

| Risk | What happens | Response |
|---|---|---|
| The owner's account cannot register an app (the registration tool mentions Artist Pro) | No client id, uploading unusable; the cover and the text still work in every panel state | Outside this work; `docs/soundcloud.md` says how to register and what the refusal means |
| Free accounts may not set artwork | Cover refused | KTD7; the panel offers Download cover |
| Setting the cover resets the track to public | A private track becomes public | KTD7 repeats sharing and `downloadable` on the cover request; `docs/soundcloud.md` says to look on the first real upload |
| Real limits differ from the assumed ones | SoundCloud refuses | Its message is shown; limits are named constants |
| The export rework changes `bounce()`'s result | Merge conflict in the page | The upload reads only the file bytes, length and peak through one function in the page (U6) |
| Nothing here was sent to the real SoundCloud | A wrong field name or header shows only on first use | The client follows SoundCloud's OpenAPI file; `docs/soundcloud.md` lists what was not checked |

### Sources and Research

- SoundCloud's OpenAPI file and agent guidance, read from `github.com/soundcloud/api` (`openapi/api.yaml`, `Agents.md`, `.cursor/skills/soundcloud-api-auth/SKILL.md`): authorize at `https://secure.soundcloud.com/authorize`, token at `https://secure.soundcloud.com/oauth/token`, PKCE required, access tokens last about an hour, refresh tokens are single-use, requests carry `Authorization: OAuth <token>`, `POST /tracks` takes multipart `track[title]`, `track[asset_data]`, `track[description]`, `track[tag_list]`, `track[genre]`, `track[sharing]`, `track[downloadable]`, answers 201 with `urn` and `permalink_url`, and `PUT /tracks/{track_urn}` takes `track[artwork_data]`. Errors are JSON with `code` and `message`. `developers.soundcloud.com` itself was not reachable from the build machine.
- Patterns in this repo: `app/controllers/takes_controller.rb` and `app/models/take.rb` (client-made uid, idempotent create, validation on the model), `app/controllers/concerns/account_endpoint.rb` (JSON refusals), `app/controllers/agent/turns_controller.rb` (rate limit, its own sign-in sentence), `app/models/agent.rb` (availability and the "set X and restart" wording), `test/support/fake_anthropic.rb`, `app/frontend/pages/live/saved-sessions.ts` (`railsSessionServer`, `ServerError`), `app/frontend/pages/live/use-saved-sessions.ts`, `app/frontend/pages/live/session-controls.tsx` and `header-panel.tsx` (panels), `app/frontend/pages/live/export-file.ts`, `app/frontend/agent/tools/io.ts` (`export_wav`), `app/frontend/agent/coverage.ts`.
- `config/initializers/cross_origin_isolation.rb` (the opener policy behind KTD3) and `config/initializers/active_storage.rb` (direct uploads are switched off on purpose, so KTD4 uses its own endpoint).

---

## Implementation Units

### U1. SoundCloud client, settings and stand-in

- **Goal:** Ruby can talk to SoundCloud, or to a stand-in, and knows whether it is configured.
- **Requirements:** R4, R23.
- **Dependencies:** none.
- **Files:** `app/models/soundcloud.rb`, `app/models/soundcloud/client.rb`, `config/initializers/soundcloud.rb`, `config/initializers/filter_parameter_logging.rb`, `test/support/fake_soundcloud.rb`, `test/models/soundcloud/client_test.rb`, `test/test_helper.rb`.
- **Approach:**
  1. Settings come from the environment first, then Rails credentials under `soundcloud:`: client id, client secret, redirect address (KTD10), and the two base URLs (KTD12).
  2. `Soundcloud.configured?` and a sentence naming whichever setting is missing, in the wording `Agent` uses.
  3. The client covers: the authorize URL, exchanging a code, refreshing with the redirect address (KTD8), `/me`, creating a track from a file path with `track[genre]=Ambient`, setting a track's cover with its sharing and `downloadable=false` repeated (KTD7). It sets open, write and read timeouts, and takes a block it calls as the file's bytes go out, for the job's touch (see the upload states).
  4. Errors are three kinds the callers act on differently: refused with SoundCloud's message, unauthorized, and unreachable or cut off. A message is a status and a short parsed sentence, never a response body.
  5. Add `code`, `state` and `verifier` to the filtered parameters.
  6. The stand-in serves authorize (redirects straight back with a code), token (single-use refresh tokens), `/me`, `POST /tracks` and `PUT /tracks/:urn`, records what it was sent, and can be told to answer 401, 422, 429, 500 or hang up. Run by hand it serves until interrupted.
- **Patterns to follow:** `app/models/agent.rb`, `config/initializers/ruby_llm.rb`, `test/support/fake_anthropic.rb`.
- **Test scenarios:**
  - With no client id or secret, `configured?` is false and the sentence names the missing setting; with only the id, it names the secret.
  - The authorize URL carries the client id, the redirect address, `response_type=code`, an S256 challenge of the given verifier and the state.
  - Exchanging a code posts the code, verifier, client id, secret and redirect address, and returns the token pair with its expiry.
  - Creating a track sends multipart with the file's bytes, `track[sharing]=private`, `track[downloadable]=false`, `track[genre]=Ambient` and an `Authorization: OAuth` header, and returns the urn and link.
  - Setting a cover sends the image with the track's sharing and `track[downloadable]=false` in the same request.
  - A refresh posts the refresh token, client id, secret and the redirect address it was given.
  - Tags `["drone", "tape loop"]` are sent as `drone "tape loop"`; a quote inside a tag is dropped.
  - A 422 from the stand-in raises the refused error with its message; a 401 raises unauthorized; a hang-up raises the cut-off error.
  - A refresh with a spent refresh token raises unauthorized.
- **Verification:** the client tests pass against the stand-in with no network.

### U2. Connecting an account

- **Goal:** The owner connects, sees who is connected, and disconnects.
- **Requirements:** R1, R2, R3, R4, R5, R20, R23.
- **Dependencies:** U1.
- **Files:** `db/migrate/*_create_soundcloud_connections.rb`, `db/schema.rb`, `app/models/soundcloud_connection.rb`, `app/models/user.rb`, `config/initializers/active_record_encryption.rb`, `app/controllers/soundcloud/connections_controller.rb`, `app/controllers/soundcloud/callbacks_controller.rb`, `app/views/soundcloud/callbacks/show.html.erb`, `config/routes.rb`, `test/models/soundcloud_connection_test.rb`, `test/controllers/soundcloud/connections_controller_test.rb`, `test/controllers/soundcloud/callbacks_controller_test.rb`.
- **Approach:**
  1. One connection per user: encrypted access and refresh tokens (KTD9), expiry, the account's urn, username and profile link, the redirect address used to connect (KTD10), and whether it needs a reconnect.
  2. `create` is an HTML endpoint reached by a form post in a new tab (KTD3). It keeps the default redirect to the login page, puts a fresh state and verifier in the session, and redirects to SoundCloud. Unconfigured, or started from another origin than the redirect address, it renders a sentence instead.
  3. The callback removes the state from the session before anything else, then exchanges the code, reads `/me`, and stores the connection. It then renders a small page that posts the outcome to the `BroadcastChannel` and says the tab can be closed.
  4. Callback outcomes that store nothing and say why: the owner declined, the state is missing or wrong, the exchange was refused. If the exchange worked and `/me` failed, the tokens are still stored.
  5. `show` is JSON: configured or what to set, the redirect address, the connection as username, link and state. It never calls SoundCloud. (U3 adds the latest upload to it.)
  6. `destroy` deletes the connection. While an upload is active it answers 409 with "An upload is running; disconnect when it ends." (U3 adds this check with the upload record.)
  7. `fresh_access_token` implements KTD8, and treats a token that cannot be decrypted as needing a reconnect.
  8. All SoundCloud controllers share one concern: JSON refusals with their own sign-in sentence, and, while auto-login is on, only requests whose host is `localhost`.
- **Patterns to follow:** `app/controllers/concerns/account_endpoint.rb`, `app/controllers/agent/turns_controller.rb`, `test/controllers/takes_controller_test.rb`.
- **Test scenarios:**
  - Signed out, `show` answers 401 as JSON with the SoundCloud sign-in sentence; `create` redirects to the login page.
  - Unconfigured, `show` says what to set and `create` renders the same sentence with no redirect.
  - `create` redirects to the stand-in's authorize URL with a state and challenge, and the session holds the state and verifier.
  - A callback with the right state stores a connection with the stand-in's username; the stored token columns do not contain the token in clear.
  - A callback with a wrong state, with no state in the session, or with `error=access_denied` stores nothing and renders the matching sentence.
  - Reloading a used callback URL does not exchange a second time.
  - `show` after connecting returns the username and link and no key named like a token.
  - `destroy` removes the connection; `show` then reports not connected.
  - `fresh_access_token` returns the stored token while it is fresh, and after expiry calls refresh once and stores the new pair.
  - A refused refresh marks the connection as needing a reconnect and keeps the row; if the stored pair changed meanwhile, the newer token is used.
  - With auto-login on, a request arriving from 127.0.0.1 with a `trycloudflare.com` host is refused, and the same request with the host `localhost` is served.
  - The stored connection holds the redirect address the connect used, and a refresh sends it.
- **Verification:** the controller and model tests pass; `db/schema.rb` matches the migration.

### U3. Uploads on the server

- **Goal:** Rails receives a piece in parts, posts it to SoundCloud once, and reports where it stands.
- **Requirements:** R12, R13, R15, R16, R17, R18, R23.
- **Dependencies:** U1, U2.
- **Files:** `db/migrate/*_create_soundcloud_uploads.rb`, `db/schema.rb`, `app/models/soundcloud_upload.rb`, `app/jobs/soundcloud_upload_job.rb`, `app/controllers/soundcloud/uploads_controller.rb`, `config/routes.rb`, `app/controllers/soundcloud/connections_controller.rb`, `test/models/soundcloud_upload_test.rb`, `test/jobs/soundcloud_upload_job_test.rb`, `test/controllers/soundcloud/uploads_controller_test.rb`, `test/controllers/soundcloud/connections_controller_test.rb`.
- **Approach:**
  1. The record: a client-made uid unique per user, title, description, tags, sharing, declared byte size and content type, length in seconds, status, bytes received, when sending started, the track's urn and link, whether the cover was attached, skipped or absent, the error sentence, and the SoundCloud username it went to. The cover is an attachment. One method reads the status as the upload states describe (the 2-minute and 30-minute rules), and everything below uses it.
  2. `create` takes a small multipart form. It validates the text limits, the size cap and the content type (`audio/wav` kinds), requires a working connection, and refuses with 409 while another upload is active. The same uid again returns the existing record. A new record first removes the staged file of every earlier upload of that user, so one account never holds more than one.
  3. `audio` takes raw bytes at `offset` (KTD4, KTD5). An offset equal to the bytes received appends; a slice already held answers as if written; anything else answers 409 with the bytes received so the page resumes. A slice for an upload that is no longer the user's latest is refused. When the last byte is in, the status becomes `queued` and the job is enqueued.
  4. The job claims the upload (KTD6), gets a fresh token, creates the track as private or public and never downloadable, stores urn and link, then sets the cover (KTD7) and records `attached` or `skipped`. It touches the record as the bytes go out. On `done` it deletes the staged file.
  5. Failure mapping: refused by SoundCloud is `failed` with its message; unauthorized is `failed` with "connect again" and marks the connection; unreachable before any byte left is `failed`; cut off after sending started, or any other exception, is `interrupted` with the sentence telling the owner to look on SoundCloud first.
  6. `show` returns the record as the page needs it, with the status as read by the model and `can_retry`, which is true only when the upload reads `failed` or `interrupted` and its staged file is complete and under a day old.
  7. `retry` takes the panel's current title, description, tags and sharing, validated as `create` validates them, stores them, and puts an upload with `can_retry` back to `queued` and enqueues it. The staged audio and the stored cover stay. A staged file older than a day is removed and the retry refused with a sentence saying to upload again.
  8. The connection status (U2 step 5) gains the user's latest upload in the shape `show` returns, and the connection's `destroy` refuses with 409 while an upload is active.
  9. Rate-limit `create` as the agent's endpoint is.
- **Execution note:** start with the job test against the stand-in, since every other piece exists to feed it.
- **Patterns to follow:** `app/models/take.rb`, `app/controllers/takes_controller.rb`.
- **Test scenarios:**
  - `create` with valid fields and a cover answers 201 with status `receiving`; without a connection it is refused with the connect sentence; signed out it answers 401.
  - `create` with a title of 101 characters, 13 tags, a byte size over the cap or a content type of `text/plain` is refused naming the field.
  - `create` while another upload is `receiving`, `queued` or `sending` answers 409; the same uid twice returns one record.
  - A `receiving` upload with no slice for 2 minutes reads `failed` with the transfer sentence and `can_retry` false, and a new `create` then succeeds and removes its partial file.
  - A `sending` upload untouched for 31 minutes no longer blocks `create`, and `retry` re-queues it when its file is complete.
  - `create` with no sharing given stores `private`.
  - Two slices at offsets 0 and N produce a staged file equal to the original bytes; repeating the first slice changes nothing; a slice at a wrong offset answers 409 with the bytes received.
  - The final slice sets `queued` and enqueues exactly one job; a slice running past the declared size is refused.
  - The job on a `queued` upload sends the staged bytes, text and `private`, ends `done` with urn and link, and removes the staged file.
  - Tags reach the stand-in as SoundCloud's `tag_list` format.
  - With a cover, the stand-in receives a second request with the image, the upload's sharing and `downloadable=false`, and the record says `attached`; when that request is refused the upload is still `done` and says `skipped`.
  - A 422 on the track ends `failed` with the stand-in's message and keeps the staged file.
  - A 401 ends `failed`, marks the connection as needing a reconnect, and keeps the staged file.
  - A hang-up during the track post ends `interrupted`.
  - Performing the job on an upload already `sending` posts nothing and ends `interrupted`.
  - `retry` on a `failed` upload with its file re-queues it and the second run ends `done`; `retry` on `done`, or with the staged file gone, is refused.
  - A retry after a 422 that carries an edited title posts the edited title; a retry with a title over the limit is refused naming the field.
  - `retry` on an upload whose staged file is two days old is refused and the file is removed.
  - A new `create` removes an earlier failed upload's staged file, and `retry` on that earlier upload is then refused.
  - The connection status includes the latest upload; `destroy` on the connection answers 409 while an upload is `queued`.
  - An upload left `sending` for 31 minutes reads as `interrupted` through `show`.
  - No response body contains a key named like a token.
- **Verification:** the model, job and controller tests pass against the stand-in.

### U4. Text from the model

- **Goal:** Draft returns a better title, description and tags when the server has a model key.
- **Requirements:** R7, R23.
- **Dependencies:** U1, U2 (U2 builds the shared controller concern).
- **Files:** `app/models/soundcloud/draft.rb`, `app/controllers/soundcloud/drafts_controller.rb`, `config/routes.rb`, `test/models/soundcloud/draft_test.rb`, `test/controllers/soundcloud/drafts_controller_test.rb`.
- **Approach:**
  1. The page posts the facts and the text written from them. The model is asked through `Agent.chat` for JSON with `title`, `description` and `tags`, told what the piece is, that the listener is on SoundCloud, to keep to the facts and to the limits.
  2. The answer is parsed strictly, trimmed to the limits, and returned; an answer that is not the expected JSON is a failure.
  3. No key: 503 with `Agent`'s own sentence. A failed call: 502 with a redacted sentence. The page keeps its text in both cases.
  4. The facts are capped in size and the endpoint is rate-limited.
- **Patterns to follow:** `app/models/agent/turn.rb`, `test/test_helpers/agent_test_helper.rb`.
- **Test scenarios:**
  - With the stand-in model answering valid JSON, the endpoint returns those three fields.
  - The request the model received contains the facts and no sound file names beyond the ones in the facts.
  - A title of 300 characters from the model comes back cut to 100; twenty tags come back as twelve.
  - A model answer that is prose, not JSON, answers 502.
  - With no key the endpoint answers 503 and the sentence names the setting.
  - Signed out it answers 401.
  - A facts body over the size cap is refused.
- **Verification:** the tests pass with the stand-in model and no network.

### U5. Cover and text from the piece

- **Goal:** Pure functions turn the piece into a cover and into words.
- **Requirements:** R6, R9, R10.
- **Dependencies:** none.
- **Files:** `app/frontend/pages/live/soundcloud/cover-art.ts`, `app/frontend/pages/live/soundcloud/cover-art.test.ts`, `app/frontend/pages/live/soundcloud/track-text.ts`, `app/frontend/pages/live/soundcloud/track-text.test.ts`.
- **Approach:**
  1. `pieceFacts` gathers what the text needs from page state: session name, key and scale, chord names, instrument and preset, the sounds on the field with their stroke counts, loop length and passes, seed, and the date.
  2. `textFromFacts` writes a title, a description and tags from the facts with no randomness, and names the limits the server shares.
  3. `coverScene` returns a description of the picture: a square, a background, one band per stroke placed by its start, length, row and height, coloured by its brush and weighted by its level, plus the title line. The title is an argument, the panel's current Title, cut to two lines; "the same piece gives the same cover" (R9) means the same piece with the same title. A seeded generator fed by the seed and a variation number decides texture and offsets. A piece with no strokes gets bands from its chords.
  4. `paintCover` draws a scene on a 2D canvas context; `coverJpeg` returns a JPEG under the size limit by lowering quality in steps.
  5. Colours come in as a palette argument; the caller reads the theme's CSS variables.
- **Technical design (directional):** scene first, pixels second. The scene is plain data so it can be tested in jsdom, which has no canvas; only `paintCover` and `coverJpeg` touch a context.
- **Test scenarios:**
  - The same strokes, title, seed, variation and palette give deeply equal scenes; another variation gives a different scene; another seed gives a different scene.
  - A stroke at the start of the loop on the top row lands at the top-left of the square; one at the end on the bottom row lands bottom-right; a stroke overhanging the loop is clipped to the square.
  - A louder stroke has a higher weight than a quieter one of the same sound.
  - With no strokes and four chords, the scene still has bands; with nothing at all it has a background and the title only.
  - `paintCover` on a recording stub context issues one fill per band and draws the title.
  - `textFromFacts` for a piece in D dorian with two sounds names the key and both sounds; the same facts give the same text.
  - Tags are lower case, without duplicates, at most twelve, each at most 30 characters; the title is at most 100 characters even with a long session name.
  - A piece with no saved name gets a title from its key and date, not an empty string.
- **Verification:** the two test files pass under vitest.

### U6. The page's SoundCloud state

- **Goal:** One page-level hook owns the connection, the text, the cover and the upload, so the panel and the agent tools read and change the same thing.
- **Requirements:** R1, R2, R5, R7, R8, R11, R13, R14, R15, R16, R17, R19, R20.
- **Dependencies:** U2, U3, U4, U5.
- **Files:** `app/frontend/pages/live/soundcloud/server.ts`, `app/frontend/pages/live/soundcloud/server.test.ts`, `app/frontend/pages/live/soundcloud/use-soundcloud.ts`, `app/frontend/test/use-soundcloud.test.tsx`, `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/export-file.ts`, `standalone/inertia-stub.tsx`.
- **Approach:**
  1. `server.ts` is the fetch client for U2 to U4, built like `railsSessionServer`: status, draft, create, send a slice, read, retry, disconnect. The static build passes none, and the hook reports "no server".
  2. The page's export handler is split so one function renders and returns the file's bytes, name, type, length and peak. Export saves that; upload sends it. This is the only seam with the export code (R11).
  3. The hook holds: availability and its sentence, the connection, the text with who wrote each field and, per field, whether the owner has typed in it (R8), whether a draft is running, the cover variation, and the upload with its page-side stage. A draft's answer fills only the fields the owner has not typed in since Draft was pressed.
  4. Uploading: take the title, description, tags, sharing and cover as a snapshot at the call (KTD13); render; stop on clipping until confirmed (R14); create with a fresh uid and the snapshot, whatever the panel shows by then; send slices in order, resuming from the server's count on a 409 and sending a failed slice again at half the size (KTD4); then poll until a final state. `upload` takes an optional sharing that overrides the panel's, which the agent tool uses. Once an upload is created the panel's sharing goes back to private, so each public upload is a fresh choice. `retry` sends the panel's current text and sharing. The rendered bytes are kept until Rails has them all, so a failed transfer can resume.
  5. The status is re-read when the account signs in, when the tab regains focus, and on a `BroadcastChannel` message (KTD3). A latest upload still active on load is polled (R15).
  6. A 401 from any call flips the page to signed out, as saved sessions do.
  7. A `beforeunload` warning is set only while rendering or sending slices.
- **Patterns to follow:** `app/frontend/pages/live/saved-sessions.ts`, `app/frontend/pages/live/use-saved-sessions.ts`, `app/frontend/test/saved-sessions.test.tsx`.
- **Test scenarios:**
  - With no server the hook reports unavailable with the hosted-app sentence, and text and cover still work.
  - Signed in and connected, the hook exposes the username; a `BroadcastChannel` message makes it re-read the status.
  - Text starts from the facts; after `draft` succeeds it holds the model's text marked as the model's; after the owner types, a change of facts does not replace it.
  - `draft` answering 503 keeps the text and exposes the server's sentence.
  - An upload of 20 MB sends three slices at offsets 0, 8 MB and 16 MB and then polls; progress rises with each slice.
  - A 409 with a byte count mid-transfer resumes from that count; a slice that fails is sent again from the same offset at half the size, and the smaller size is kept.
  - Changing the sharing or the title while the render runs does not change what `create` sends.
  - After a public upload is created the hook's sharing reads private again.
  - A draft that is running reports so; a field typed in while it runs keeps the owner's text when the answer arrives, and the other fields take the model's.
  - After the owner types in Title only, a change of facts rewrites Description and Tags and leaves Title.
  - A render with a peak above 1 stops before `create` with the clip figure; confirming sends the same bytes without rendering again.
  - A second `upload` call while one runs does nothing and makes no second `create`.
  - Polling stops on `done`, `failed` and `interrupted`; `done` exposes the link and the cover outcome.
  - `retry` on a failed upload calls the retry endpoint with the current text and sharing and polls again without rendering.
  - On load with a latest upload in `sending`, the hook polls it to its end; on load with one that reads `failed` from a stopped transfer, it shows the transfer sentence and Upload, not Send again.
  - A 401 during upload reports signed out and keeps the rendered bytes.
- **Verification:** vitest passes; in the Rails app the export still downloads the same file as before.

### U7. The panel and the header cell

- **Goal:** The owner can do all of it from the header.
- **Requirements:** R1, R3, R4, R5, R6, R8, R9, R10, R12, R13, R14, R17, R18, R19, R20.
- **Dependencies:** U6.
- **Files:** `app/frontend/pages/live/soundcloud/soundcloud-panel.tsx`, `app/frontend/test/soundcloud-panel.test.tsx`, `app/frontend/pages/live/index.tsx`, `app/frontend/entrypoints/application.css`.
- **Approach:**
  1. An Upload cell beside Export opens a `HeaderPanel`. While an upload runs with the panel closed, the header's note line shows its stage, as the export note does, and it stays after the end: "Uploaded: open Upload for the link", the failure sentence in the danger tone, or "Cut off: check SoundCloud before sending again". It clears when the panel is opened or another upload starts.
  2. The cover with Another and Download cover, the Title, Description and Tags fields and Copy show in every state of the panel (R10): the owner may never get a SoundCloud app registered, and the cover and the words need none. The state decides only what stands where Upload would: the hosted-app sentence, the sign-in form, the settings to add, Connect, Connect again, or the upload controls. Draft shows wherever there is a server and a sign-in. Connect is a form with `target="_blank"` and the CSRF token.
  3. The panel, on the 20 px grid with the existing cell and field classes, 300 px wide: the cover as a 140 px square beside Another and Download cover; Title, Description, Tags; who wrote the text, with Draft and Copy; then, connected, the account with Disconnect, Private or Public, Upload, the status with progress, and the latest upload's link. All of it fits a 1280 by 720 window without scrolling, since the header panel does not scroll.
  4. Draft reads "Drafting" and is disabled while a draft runs. The line saying who wrote the text names the model only when all three fields hold its text, and otherwise says the owner edited it.
  5. With Public selected, Upload reads "Upload publicly" and a line says the track cannot be made private again from here. When Upload is disabled a note under it says why: sound is off, nothing on the field to render, or an upload is running. Disconnect is disabled while an upload is active, with the sentence the server gives. Send again shows only when the server says the upload can be retried.
  6. Focus on opening goes to Title, or to the sign-in field in the sign-in state (`data-autofocus`, as the save panel does), never to Disconnect. The stage line is a `role="status"` and the progress is a labelled `progress` element.
  7. The cover is painted on a canvas from the scene at the panel's size and again at full size for the file, so the upload sends what was shown.
  8. Every control has a `title`; if the info view is on `main` when this is built, each also carries its info text.
  9. The cell must fit the header at 1280 px wide alongside what is there.
- **Patterns to follow:** `app/frontend/pages/live/session-controls.tsx`, `app/frontend/pages/live/header-panel.tsx`, `app/frontend/pages/live/export-button.tsx`, `app/frontend/test/saved-sessions.test.tsx`.
- **Test scenarios:**
  - With no server the panel shows the hosted-app sentence, the cover, the text, Download cover and Copy, and no Upload button.
  - Signed out it shows the sign-in form with the SoundCloud lead; unconfigured it shows the settings to add and the redirect address; not connected it shows Connect as a form posting to the connection path in a new tab; needing a reconnect it shows Connect again and the account's name. Each of the four also shows the cover, the text, Download cover and Copy.
  - Connected, it shows the username, the three fields filled from the facts, Private selected, and Upload enabled only when Export would be.
  - Typing in Title and pressing Another leaves the title as typed.
  - Pressing Upload on a clipped render shows the clip sentence and Upload anyway.
  - Each stage shows its words; `done` shows a link to the track; a skipped cover shows its sentence; `failed` and `interrupted` show Send again.
  - With the panel closed, the header note reads the stage while an upload runs and keeps the `done`, `failed` and `interrupted` words afterwards; opening the panel clears it.
  - While a draft runs Draft is disabled and reads "Drafting"; after editing one field the line says the owner edited the text.
  - With Public selected the button reads "Upload publicly"; with nothing audible Upload is disabled and the note says why.
  - With an upload active Disconnect is disabled; Send again is absent when the upload cannot be retried.
  - On opening, focus is in Title when connected and in the sign-in field when signed out.
  - Every button and field in the panel has a non-empty `title`.
- **Verification:** vitest passes; in a browser at 1280 by 720 the header fits, the whole panel is on screen, and it reads correctly in graphite, paper and water.

### U8. Agent tools, the matrix and the guide

- **Goal:** An agent can do what the panel does, within R22.
- **Requirements:** R21, R22, R23.
- **Dependencies:** U6, U7.
- **Files:** `app/frontend/agent/tools/soundcloud.ts`, `app/frontend/agent/tools/soundcloud.test.ts`, `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tools/shared.ts`, `app/frontend/agent/tools/session.ts`, `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/guide.ts`, `app/frontend/pages/live/index.tsx`, `docs/agent-native.md`.
- **Approach:**
  1. `get_soundcloud` (read-only, optional wait up to 120 seconds for a connect or an upload to finish), `set_soundcloud` (title, description, tags, sharing, draft, cover variation; only what is given changes), `upload_to_soundcloud` (needs audio, consequential, optional wait). All three go in the existing "Input, MIDI and export" area.
  2. `upload_to_soundcloud` sends what the panel shows and takes no text of its own. It refuses with the next step named when: there is no server, signed out, not connected, nothing audible, an upload is running, or the panel is set to public (KTD13). After that check it passes `private` to the host's upload itself, so a later change to the panel cannot make the track public. On a render that clips it stops as the panel does and answers with the clip figure and two ways on: lower the master, or call again with `allow_clipping: true`, which sends the kept render. It answers with the state, the link, the sharing, the length and the clip figure.
  3. `get_state` gains a small SoundCloud block and a hint line while an upload runs or has failed.
  4. Matrix rows for each control, with connect and disconnect as the sixth person-only row. The docs tables are regenerated and the hand-written parts corrected, including what was not checked.
  5. The guide gains only what the test requires and a mention in the person-only sentence. It does not fit as it stands: give the tools short titles, remove the clauses the guide says twice ("Signing in is theirs to do." and "only they can do that, so ask them"), and tighten other prose for the rest, without removing a tool name or a device and without raising the cap.
- **Patterns to follow:** `app/frontend/agent/tools/io.ts` (`export_wav`), `app/frontend/agent/tools/session.ts` (account tools and their refusals), `app/frontend/agent/tools/proposals.ts` (bounded waits).
- **Test scenarios:**
  - `get_soundcloud` with no server answers unavailable with the sentence; connected, it returns the username, the text, the sharing, the cover variation and the latest upload.
  - No tool result and no `get_state` contains a key named like a token, secret, verifier or code.
  - `set_soundcloud` with a title changes only the title; a title over the limit is refused by the schema; `draft: true` asks the host for a draft and reports who wrote the result.
  - `set_soundcloud` with a cover variation changes the variation, and the result holds no image data.
  - `upload_to_soundcloud` signed out, not connected, with nothing audible, or with one running refuses, names the next step, and does not call the host's upload.
  - With the panel set to public it refuses and says publishing publicly is the person's press.
  - `set_soundcloud` with `sharing: public` after an agent's upload has started still creates a private upload.
  - On a clipped render it answers with the clip figure and sends nothing; called again with `allow_clipping: true` it sends the same bytes without a second render.
  - Set to private it calls the host's upload once and answers with the link, `private`, the length and the clip figure.
  - A wait that runs out answers with the current state and says to call `get_soundcloud`.
  - The parity test passes with exactly six person-only rows; the guide test passes under 20,000 characters.
- **Verification:** vitest passes, including `coverage.test.ts` and `guide.test.ts`; `docs/agent-native.md` is regenerated.

### U9. What the owner sets, and what was not checked

- **Goal:** The owner can register the app, set two keys and know what to expect.
- **Requirements:** R4.
- **Dependencies:** U1 to U8.
- **Files:** `docs/soundcloud.md`, `DEPLOYING.md`, `README.md`, `.kamal/secrets.example`, `config/deploy.yml`.
- **Approach:**
  1. `docs/soundcloud.md`: registering an app at SoundCloud (one per person, one redirect address, the Artist Pro note), the settings, how connecting and uploading work, the limits assumed, running against the stand-in, that a piece made in the desktop app cannot be uploaded from there, and a plain list of what was never run against the real SoundCloud with what to look at on the first real upload: that the track is still private and not downloadable after its cover was set, that an upload more than an hour after connecting still works (the refresh), what a free account's quota refuses, and the private track's link.
  2. `DEPLOYING.md` and the Kamal examples gain the two optional secrets in the way `ANTHROPIC_API_KEY` is handled, so a deploy without them still works.
- **Test expectation:** none -- documentation and example configuration.
- **Verification:** `script/test-container`'s expectations are unchanged; the deploy examples still parse.

---

## Verification Contract

| Check | Command | Proves |
|---|---|---|
| Rails tests | `bin/rails test` | U1 to U4 against the stand-ins |
| Ruby style | `bin/rubocop` | house style |
| Security scan | `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | no new warnings, notably around the redirect and the staged file path |
| Gem audit | `bin/bundler-audit` | unchanged, no gem added |
| Seeds | `env RAILS_ENV=test bin/rails db:seed:replant` | the schema loads |
| Types | `npm run check` | U5 to U8 |
| Frontend tests | `npm test` | U5 to U8, parity matrix, guide cap |
| Static build | `npm run standalone` | the panel compiles with no server |
| Browser | the Rails app in development at 1280 by 720 with auto-login off, `test/support/fake_soundcloud.rb` and `test/support/fake_anthropic.rb` running, driven in headless Chromium | connect in a new tab without the app page reloading, draft, another cover, upload of a painted piece to `done` with a link, a reload mid-upload, a refused cover, and the static build's panel |

The local Ruby is 3.3.6 where `.ruby-version` asks for 3.4.2; the commands run with `RBENV_VERSION=3.3.6` and a local bundle path, neither committed.

---

## Definition of Done

- Every requirement R1 to R23 holds, each shown by a test named in its unit or by the browser check.
- All commands in the Verification Contract pass locally, and their results are in the pull request.
- The browser check ran against the stand-ins and its screenshots are attached, including the cover in the three themes.
- `docs/soundcloud.md` states plainly that nothing was sent to the real SoundCloud and lists what the owner should look at on the first real upload.
- No token, code or verifier appears in any response, tool result or log line written during the browser check.
- No file from an abandoned approach remains in the diff, and `.bundle/config` is unchanged.
