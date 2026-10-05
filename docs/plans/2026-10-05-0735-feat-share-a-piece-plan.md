---
title: Share a Piece - Plan
type: feat
date: 2026-10-05
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Share a Piece - Plan

## Goal Capsule

- **Objective:** A second person can have an account on the site, and the owner of a piece can share it with them: they take a copy of it, or open the same piece and save it, one person at a time.
- **Means:** An invitation the site's owner makes by hand gives the second account (KTD1); a share row against an email address lets that account read and save the owner's row (KTD4); the existing revision count settles two people saving (KTD9).
- **Authority:** the owner's request, then the Key Decisions marked session-settled, then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are picks the owner has not confirmed; a word from the owner outranks them.
- **Stop conditions:** stop and report if a member's save cannot be kept from renaming or deleting the owner's piece, if a shared piece can reach the `arrangements` key an older build reads, if any step needs the shared proxy's configuration changed, or if another account would have to be let onto an account's station line.
- **Execution profile:** one pull request in `ambient-live` on top of the stations branch (draft #268), no change to `live-mix`, every check run locally because GitHub Actions starts no jobs on this repository.
- **Who finishes:** the pull request is opened as a draft and held. It merges only after the deploy rehearsal has run its head as an upgrade from the live build and back. Making the first invitation, and trying it with a second real person, are the owner's.

---

## Product Contract

### Summary

The site's owner makes an invitation for one email address and sends its address by their own means. The invited person opens it, sets a name and a password, and has an account. The owner of a piece shares it with an email address. The person with that address finds the piece under "Shared with you", and can take a copy of it or open it and save it. There is one copy: when two people save, the later one is asked which stays, by name. When the share ends, what the other person's browser holds stays theirs.

### Problem Frame

The site has one account. No row is readable by two accounts, no second account can be made without the server's console, and nothing but the email address names a person. The owner asked that a piece can be shared with other users, and that working in it together at the same time stays possible later.

The research (`ambient-live/sharing/` and `ambient-live/stations/sharing-research.md` in the project's shared files) found three traps in today's code. A save answered 404 is quietly saved again as a new private piece, so a share that ended must never look like a deleted piece. Every save sends a name and the server takes it, so a member's save would rename the owner's piece. The page's link to the account's piece names no account, so signing in as someone else re-aims it at another person's rows.

### Key Decisions

- **Sharing a piece with other users is built now.** (session-settled: user-directed — chosen over stopping at the research: the owner asked for the research and the build.) Governs R9 to R24.
- **The pull request is held for a deploy rehearsal before it merges.** (session-settled: user-directed — chosen over merging on local checks alone: it adds account creation and widens who may read and save a row on a server shared with other sites.) Governs R28 to R30 and the Definition of Done.
- **An account comes from an invitation the site's owner makes for one email address.** No mail server exists, and open sign-up would hand the server's disk to strangers. Governs R1 to R4.
- **Other people see a name, never the email address.** Governs R6, R10, R34.
- **Only a piece's owner shares it, renames it and deletes it.** Governs R9, R13.
- **A person a piece is shared with opens and saves it: one role.** Governs R12.
- **A shared piece's audio lives with the piece's owner.** Governs R19.
- **A share that ended leaves the other person what their browser holds, and they can no longer open the piece.** Governs R22 to R24.
- **A share is against an email address.** The answer to sharing is the same whether or not that address has an account, so sharing cannot be used to find out who has one. Governs R9, R10.
- **One copy, and the later save asks.** Nothing is merged and no earlier version is kept on the server. Governs R12, R15, R16.

### Requirements

**Accounts**

- R1. The site's owner makes an invitation for one email address. Its address is shown once on the page, with Copy, and is good once and for a week. No mail is sent.
- R2. Opening an invitation's address shows a page that needs neither the site's code nor a sign-in. A live invitation shows the address it is for and asks for a name and a password; accepting makes the account, signs that browser in and lets it past early access. Every dead invitation (used, expired, cancelled, never made) shows the same sentence, which says to ask for another and where to sign in.
- R3. An invitation for an address that already has an account sets a new password for that account instead, and signs its other browsers and devices out.
- R4. The site's owner sees the invitations (address, and whether it waits, was accepted or expired) and cancels one that waits. Making another for the same address replaces the earlier one. Where invitations are made, the page says what an account costs the server.
- R5. A person with an account signs in on any browser without the site's code. The landing page and the early-access page link to the sign-in page, and a signed-in browser passes early access.
- R6. Each account has a name: one line of 1 to 40 characters, with no `@` and no control or text-direction characters. It is set at acceptance and changed in Settings, and need not be unique.
- R7. A password is 10 characters or more and at most 72 bytes. The accept page shows what is typed when asked to.
- R8. Where the site is the owner's alone (`AMBIENT_OWNER_ONLY`), no invitation is made or accepted, and the page says so.

**Sharing**

- R9. A piece's owner shares it with an email address. The share is kept against the address and holds for whichever account has it, now or later. The answer never says whether an account exists. A piece is shared with at most 20 addresses, never with the owner's own.
- R10. The owner sees who a piece is shared with: of each, a hint of the address they typed, and the person's name once that person has opened the piece. The owner ends a share, and can share again afterwards. A person a piece is shared with sees none of this.
- R11. Pieces shared with a person are listed apart from their own, each with the owner's name. One not opened yet is announced in one line at sign-in and when the window comes back to the front.
- R12. A person a piece is shared with opens it with all its audio and saves it. The save replaces the one copy for everyone, keeps the name the owner gave the piece, and names the revision it started from.
- R13. Only the owner renames, deletes, shares or ends the shares of a piece. The question before deleting a shared piece says how many people lose it.
- R14. An account with no name can neither share a piece nor open a shared one, and is told where to set it.

**One copy, several people**

- R15. When someone else saved a shared piece since it was opened here, the panel names them, says there is one copy for everyone, and offers Open it, Keep mine and Save a copy.
- R16. A build with this change never opens another person's save by itself. It asks.
- R17. The name cell in the top bar says whose piece is on the field when it is someone else's, and that it is shared when it is one's own.
- R18. Before a piece is shared, the Share panel says that the other person can save over it and that the owner's older builds open such a save by themselves.

**Audio**

- R19. A shared piece's audio is stored in its owner's account wherever it was uploaded from. Whoever may open the piece can fetch the audio the piece names, and nothing else of the owner's.
- R20. The address of a Library sound written into a shared piece stays as it is.

**A copy**

- R21. A person a piece is shared with, or its owner, takes a copy of its last save as a piece of their own. No audio travels for it, audio the owner's account no longer has is left out and named, and the copy is an ordinary piece every build opens.

**When a share ends**

- R22. Once a share has ended, or the owner deleted the piece, every request the former member makes for that piece is answered 403 with a field that says the share ended. It is never answered 404. Anyone who never had a share gets 404.
- R23. The page then keeps what is on the field, cuts its link to the piece, and says who no longer shares it and that Save keeps it in this person's own account. The next Save is a first save with the piece's name filled in. In the Mac app the piece's file stays linked.
- R24. The page never saves afresh by itself a piece that is someone else's.
- R25. Removing an account ends the shares against its address and the shares of its pieces.

**The piece on the field and the account**

- R26. The page remembers which account the piece on the field was opened or saved under. When another account signs in, the piece is looked up in that account's lists; when it is in neither, the field stays as an unsaved piece and nothing about a share is said.
- R27. Accepting an invitation in a browser that is signed in as someone else ends that sign-in there, and the page says so before the form is sent.

**Older builds and the way back**

- R28. A build from before this change, in a tab or in the Mac app, behaves as today on its own pieces against the new server and never lists a shared piece.
- R29. After the site's code is rolled back to a build from before this change, a shared piece that was on a member's field is an unsaved piece there: Save asks for a name and makes a copy the person chose.
- R30. Every migration is reversible and the earlier build runs on the new schema. A page with this change in front of a server without it shows no sharing controls, and with a shared piece on the field says that this server cannot save it.
- R31. The static build shows none of this. Nothing new is stored in a piece, the proxy's configuration is not changed, and no other account is let onto an account's station line.

**The Mac app**

- R32. A Mac build with this change does all of it except accepting an invitation, which is a page of the site. Its shell lets the page ask the new paths and no others, and the token never reaches the page.

**Agents and the rules of the app**

- R33. An agent does what the new controls do through `set_account_name`, `invite_person`, `share_session` and `copy_shared_session`, and through the existing session tools, each with a row in the coverage matrix whose words find it. None goes on `DIRECT_TOOLS`.
- R34. No tool answer, state, hint or station message carries another person's email address, or an invitation's address.
- R35. `get_state` says whose piece is on the field, who made a newer save, and that a share ended. An agent refused because a share ended reads that nothing here was lost and that `save_session` with `copy` keeps it.
- R36. On a station in control mode the name and invitation tools run on that station, and the sharing and copy tools are refused in the sentence the session controls are refused in.
- R37. Every new control has an info-view entry, and no key is added.

### Key Flows

- F1. The first invitation
  - **Trigger:** the site's owner opens Settings and types a friend's address under Invitations.
  - **Steps:** the invitation's address appears once with Copy; the owner sends it; the friend opens it, sees their address, sets a name and a password; the browser is signed in and lands on the instrument.
  - **Covered by:** R1, R2, R4, R6, R7
- F2. Sharing
  - **Trigger:** the owner opens the Open panel and presses Share on a piece.
  - **Steps:** the panel says what sharing means; the owner types the address; the friend's page says a piece was shared with them; they open it from Shared with you; the owner's panel now shows the friend's name.
  - **Covered by:** R9, R10, R11, R12, R18
- F3. Two people save
  - **Trigger:** the friend saves the shared piece while the owner has it open with changes.
  - **Steps:** the owner presses Save; the server refuses it; the panel names the friend and offers Open it, Keep mine and Save a copy; the owner picks one.
  - **Covered by:** R12, R15, R16
- F4. The share ends
  - **Trigger:** the owner presses End beside the friend's name while the friend has unsaved changes.
  - **Steps:** the friend presses Save; the first request is refused as an ended share; the field stays; the line says who no longer shares it; the Save panel opens with the piece's name; the friend saves it as their own.
  - **Covered by:** R22, R23, R24
- F5. A copy
  - **Trigger:** the friend presses Copy on a row of Shared with you.
  - **Steps:** the server makes a piece of the friend's own from the last save without moving audio; it appears in their own list under the same name, counted if taken.
  - **Covered by:** R21
- F6. Another account in the same browser
  - **Trigger:** the owner opens an invitation's address in their own signed-in browser to try it, with a piece on the field.
  - **Steps:** the page says the owner will be signed out here; the new account is made and signed in; the piece on the field is in neither of the new account's lists, so it is an unsaved piece; Save asks for a name.
  - **Covered by:** R26, R27
- F7. Back to the earlier build
  - **Trigger:** the site is rolled back while a friend has a shared piece on the field, and the friend reloads.
  - **Steps:** the earlier page finds no link it can read; the piece is unsaved; Save asks for a name. After the site goes forward again the friend opens the shared piece from the list.
  - **Covered by:** R29

### Acceptance Examples

- AE1. **Covers R9, R10.** Given two addresses, one with an account and one without, when a signed-in account shares an empty piece with each, then both answers are the same sentence and both rows show a hint and no name.
- AE2. **Covers R12, R13.** Given a member whose page sends another name with its save, when the save goes in, then the piece keeps the owner's name and the answer carries that name.
- AE3. **Covers R12.** Given a member's save that names no revision, when it reaches the server, then it is refused and the piece is unchanged.
- AE4. **Covers R22.** Given a share that ended between a save's audio requests and its last request, when the save runs, then the first refused request ends it, nothing is saved anywhere, and the field is unchanged.
- AE5. **Covers R22.** Given the early-access pass taken from a member's browser, when the page saves, then the refusal is shown as the gate's sentence and the link to the shared piece stays.
- AE6. **Covers R23.** Given a list of Shared with you with a row whose share just ended, when that row is opened while another piece is on the field, then the row's refusal is shown and the piece on the field keeps its link.
- AE7. **Covers R26.** Given account A's own piece on the field, when A signs out and B signs in and presses Save, then nothing is saved until B gives a name, and A's piece in A's account is untouched.
- AE8. **Covers R26.** Given a shared piece opened by member B, when B signs out and its owner A signs in, then the piece is linked as A's own and no line about a share is shown.
- AE9. **Covers R16.** Given the owner's page with no changes of its own, when it starts and finds a newer save by a member, then it asks before opening it.
- AE10. **Covers R15.** Given both people pressed Keep mine in turn, when the earlier one's page looks again, then its panel names the other and does not say that opening loses nothing.
- AE11. **Covers R21.** Given a shared piece that names a take the owner's account no longer has, when a member takes a copy, then the copy is made without that take and the answer names it.
- AE12. **Covers R2.** Given a used invitation and one never made, when each address is opened, then both pages show the same sentence.
- AE13. **Covers R19.** Given a member of one piece, when they ask for a take that only another piece of the same owner names, then the answer is 404.
- AE14. **Covers R5.** Given the site's code changed while an invited person is signed in, when their page saves and reloads, then both work.

### Success Criteria

- A person who was never given the site's code goes from an invitation's address to a saved change in someone else's piece without anyone touching the server.
- In a run of every flow above with two accounts, no page, tool answer or state of one account contains the other's email address or an invitation's address.
- A copy of a piece with 50 MB of audio sends no audio through the proxy.
- The owner's pieces, opened by the build now in Applications and by a tab left open from before the deploy, are listed, opened and saved as today.

### Scope Boundaries

- Several people in one piece at the same time is not built. Nothing here stores, names or assumes "one at a time" in a way a later line per piece would have to undo.
- No mail is sent, and no account is made without an invitation.
- No view-only kind of share, and no sharing onward by a person a piece is shared with.
- No allowance per account for disk or uploads. The page says what an account can use; nothing limits it.
- No earlier version of a shared piece is kept on the server.
- An agent never accepts an invitation, sets or reads a password, reads an invitation's address, or lists the site's accounts.

### Deferred to Follow-Up Work

- A line per piece on which the server orders operations, so that several people edit at once. The typing of delivered station messages noted in #268's review belongs with it.
- A carried Library or Local sound staying a file when another account saves the piece. Today it goes back as a WAV take (R19's cost, in Risks).
- The Library behind the app's own controller, so that an ended share also ends reach of its files.
- A person taking themself off a piece that is shared with them.
- Changing an account's email address, and removing an account, from the page. Both stay console recipes in `DEPLOYING.md`.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **An invitation is a row that holds the SHA-256 digest of a random token, and the token travels after `#`.** The address is `/join#<token>`. The part after `#` reaches no server, log or link preview; the page reads it, removes it from the address bar, and sends it in POST bodies, where `token` is already filtered from the log. A digest column gives single use, expiry and cancelling without depending on `secret_key_base`, and a database dump holds nothing that opens an account. `GET /join` uses nothing up. Acceptance claims the row and makes the user in one transaction, with an update that matches only an unaccepted row.
- KTD2. **One model and one page serve a new account and a new password (R3).** Acceptance looks for a user with the invitation's address: none makes one with the name given; one sets its password, which `User` already follows by ending every session. The page hides the name field in the second case.
- KTD3. **A sign-in passes early access.** `/session/new`, `POST /session`, `GET /join` and its two POSTs are outside the gate, as `POST /device` already is. A request whose cookie names a live `Session` passes in `EarlyAccessGate`, in `EarlyAccess.stranger?` and in the cable connection, as a device token does. Sign-in and acceptance also grant the pass, only where `EarlyAccess.required?`, since `EarlyAccess.pass` raises without a site password.
- KTD4. **A share is a `PieceShare` row: an address, the piece's id with no foreign key, the piece owner's id, `ended_at`, `opened_at`.** A piece is reachable by its owner, or by a user whose address has a row with no `ended_at` whose owner id equals the piece's `user_id`. The row outlives the piece so that R22 can be answered after a delete. `Arrangement` ends its shares in `before_destroy`, so a console `destroy` and a user's `dependent: :destroy` end them too. Sharing again revives the one row the unique index allows, with `opened_at` cleared and the owner id set anew. The owner id check keeps a row from ever attaching to a different piece that was given the same id.
- KTD5. **One concern decides who may do what.** `PieceAccess` loads the piece for `params[:arrangement_id] || params[:id]`, sets the caller's role to owner or member, answers R22's 403 when the caller's address has an ended row for that id, and 404 otherwise. `ArrangementsController`, the shares controller, the copy and the nested audio controllers all use it; none scopes by `Current.user.arrangements` on its own. The 409's `current` is built from the loaded piece.
- KTD6. **Shared pieces answer under their own key.** `GET /arrangements` keeps `arrangements` as the caller's own rows, each gaining `shared_with` (a count), and gains `shared`. A shipped build reads `arrangements` and four fields of a row, so it never meets a shared piece (R28).
- KTD7. **A shared piece's audio is asked through the piece.** `GET` and `POST /arrangements/:id/takes`, `GET /arrangements/:id/takes/:uid`, and the same three for `sound_files`, act on the piece owner's account. The list answers the uids the piece names that the owner holds; a fetch serves only a uid the saved piece names. The owner's own page keeps today's paths, and pruning is unchanged.
- KTD8. **The copy is made on the server.** `POST /arrangements/:id/copy` makes a row of the caller's from the last save and, for each take and sound file it names, a row of the caller's attached to the same stored blob. Active Storage purges a blob only with its last attachment, and both tables are unique per user and uid, so the same uid in two accounts is sound.
- KTD9. **Who saved is one nullable column, answered as `{ name, you }`.** `arrangements.saved_by_id` is set on every save. List rows and the 409's `current` carry `saved_by` with the saver's name and whether it is the caller, decided on the server, since names are not unique and the Mac app's page knows no ids. The page treats a newer save as another person's only when `you` is false.
- KTD10. **A shared piece's link is stored where an earlier build reads none, and every link names its account.** The stored form of a link to a shared piece has `id: null`, `revision: null` and a member `shared: { id, revision, by }`. The reader shipped today returns no link for that in a browser and a file-only link in the Mac app (R29). Every link gains `account`, the opaque id of KTD12. A link without one, from before this change, belongs to the first account that looks.
- KTD11. **"Share ended" is raised in one place in the page.** `ask` in `saved-sessions.ts` throws a `ShareEnded` error for a 403 whose body says so, whatever the request. The hook catches it where it catches a sign-out, and acts only when the refused id is the one on the field (R23). A 403 without the field stays an ordinary refusal.
- KTD12. **`User#account` grows to `{ email, name, id, invites }`.** `id` is derived on the server from the row id with the app's secret, so it is stable, is not the address and needs no column. `invites` says whether this account may make invitations. The Mac shell passes all four through. Whether a server shares at all is read from the presence of `shared` in `GET /arrangements`, which also works behind the shell.
- KTD13. **Names.** "Invite" is taken by the landing page's list (`InviteRequest`, `/invites`), so the model is `AccountInvitation`, its paths `/invitations` and `/join`. The tools say "session" as the session tools do; what a person reads says "piece", except inside the session panels, which keep their word.
- KTD14. **Two new tables and two nullable columns, with no foreign key from any of them to `users` or `arrangements`.** On SQLite a foreign key with an action fires during a table rebuild, and adding a keyed reference to an existing table rebuilds it. A nullable column is one plain `ALTER`, and the earlier build runs on it. Removing a user nulls `saved_by_id` and the invitation's `user_id` in the model.
- KTD15. **The new tools live in `app/frontend/agent/tools/sharing.ts` and never carry an invitation's address.** `invite_person` makes the invitation through the host; the address goes to a page note that does not depend on the Settings menu being open, and the tool answers that it is on the screen.
- KTD16. **The Mac shell's list grows by exact patterns only.** Each new path is one anchored entry, the neighbours stay refused, and the shell's own status keeps the token to itself.

### High-Level Technical Design

Directional sketches. They show shape and order, not code to copy.

Accepting an invitation:

```mermaid
sequenceDiagram
  participant O as Site owner's page
  participant S as Server
  participant B as Invited browser
  O->>S: POST /invitations { email_address }
  S-->>O: { address } shown once
  Note over O,B: the owner sends the address by their own means
  B->>S: GET /join (no token on the wire)
  S-->>B: the accept page
  B->>S: POST /join/invitation { token }
  S-->>B: { email_address, existing } or the one sentence
  B->>S: POST /join { token, name, password }
  S->>S: claim the row and make the user, one transaction
  S-->>B: pass granted, signed in, redirect to /
```

Who may do what with a piece, decided by `PieceAccess` (KTD5):

| Request | Owner | Member | Former member, or piece deleted | Anyone else |
|---|---|---|---|---|
| `GET /arrangements/:id` | 200 | 200, sets `opened_at` | 403 share ended | 404 |
| `PATCH /arrangements/:id` | 200 or 409 | 200 or 409; name kept; revision required | 403 share ended | 404 |
| `DELETE /arrangements/:id` | 204 | 403 in a sentence | 403 share ended | 404 |
| shares: list, add, end | 200 | 403 in a sentence | 403 share ended | 404 |
| `POST /arrangements/:id/copy` | 201 | 201 | 403 share ended | 404 |
| nested audio: list, upload, fetch | 200 | 200 | 403 share ended | 404 |

What the link on the field becomes when the account changes or a request is refused (KTD10, KTD11):

```mermaid
flowchart TB
  A[Link on the field] --> B{Signed-in account equals link.account?}
  B -->|yes, or link has none| C[Use as stored]
  B -->|no| D{Piece id in the new account's own list?}
  D -->|yes| E[Own link under the new account]
  D -->|no| F{In its shared list?}
  F -->|yes| G[Shared link under the new account]
  F -->|no| H[Drop id, revision, behind. Keep file and field. Unsaved, no sentence]
  C --> I{A request answers share ended for this id?}
  I -->|yes| J[Cut the link, keep file and field, say who, fill the name in Save]
  I -->|no| K{Server lists no shared key at all?}
  K -->|yes| L[Keep the link, say this server cannot save it, offer Save a copy]
```

What each build does against each server:

| Build | New server | Server rolled back |
|---|---|---|
| Page with this change | everything | no sharing controls; a shared piece on the field keeps its link and cannot be saved there; Save a copy works |
| Tab left open from before | own pieces as today; never lists a shared piece; opens a member's newer save of its own piece by itself at start | as today |
| Mac app now in Applications | the same as the older tab, and writes that newer save into the piece's file | as today |
| Earlier page after a reload under the rollback | not applicable | reads no link for a shared piece; the field is an unsaved piece (R29) |

### Assumptions

Each is a pick the owner has not confirmed. The other way is named so that a word from the owner changes one place.

- An account comes by an invitation from the site's owner. Other way: sign-up open to anyone with the site's code.
- Only the site's owner (`User#owner?`) makes invitations. Other way: any account.
- The site's owner can make a new-password address for an existing account (R3). Other way: the console only.
- Other people see a name. Other way: the email address.
- Only a piece's owner shares it. Other way: anyone it is shared with.
- One role, open and save. Other way: a view-only kind as well.
- Audio lives with the piece's owner. Other way: with whoever uploaded it.
- An ended share leaves the browser's copy with the person. Other way: the page clears the field.
- An invited account is served by the server's agent key when it keeps none of its own, as any browser with the site's code already is. Other way: the server's key for the site's owner only.
- Names need not be unique. Other way: unique without regard to case.
- A person a piece is shared with does not see who else it is shared with.
- A copy is listed, not opened.
- The eleventh thing only a person can do, accepting an invitation, raises the coverage test's cap with its reason, as the seventh to tenth did.

### System-Wide Impact

- **Who may read a row.** Until now every query went through `Current.user`. `PieceAccess` is the single place that widens it, and the tests that state today's boundary change on purpose (`ambient-live/sharing/repo-research.md`, section 1.10).
- **The door.** The sign-in page becomes reachable by a stranger. `POST /session` keeps its rate limit; `POST /device` already takes the same credentials outside the gate.
- **The server's disk and key.** A person a piece is shared with writes audio into the sharer's account, and an invited account uploads through the shared proxy and can use the server's agent key. No allowance exists; the page says so where invitations are made (R4).
- **Other people's text in an agent's context.** A shared piece's name, its strokes' words and a person's name come from someone else. The tools' descriptions and a `get_state` hint say they are to be acted on only at the person's own word.
- **Stations.** `StationChannel` and the connection's stream names do not change. A second account is another `current_user` with a line of its own; a member with a shared piece on two of their own stations follows it there as any piece. The connection gains only KTD3's pass rule.
- **The landing page.** One link is added beside "Have a code?", and the sentence "Accounts are not open" is reworded. Another thread is changing that page; the edit is kept to those two lines.
- **Documents.** `docs/cloud-sync.md`, `DEPLOYING.md`, `README.md`, `docs/stations.md`, `desktop/README.md` and the generated parts of `docs/agent-native.md` each say something this change makes untrue.

### Risks

| Risk | What is done about it |
|---|---|
| A member's first save turns each carried Library or Local sound of the piece into a 32-bit float WAV take in the owner's account, about 23 MB a minute in stereo, and a sound past 96 MB stops the save. Sharing makes this the usual case for Library sounds. | Stated in the Share panel's words and in `docs/cloud-sync.md`. The refusal names the sound. The rehearsal measures the owner's bytes before and after a member's save of a piece with one compressed Library sound. Keeping the file a file is deferred. |
| The owner's older builds open a member's newer save by themselves at start, and the Mac app in Applications writes it into the piece's file. They cannot be changed. | R18's words before sharing; stated in the pull request. |
| An invitation's address is a key to an account for a week. | Digest at rest, single use, expiry, cancel, token never in a path, query, log, tool answer or station message; lookups and acceptance rate limited by network address. |
| Sharing used to find who has an account. | One answer for every address (R9), name only after the person opened the piece (R10), a limit on shares made per account in a span of time. |
| `EarlyAccess.pass` raises where no site password is set, which is every Rails test not run under `with_early_access`. | KTD3's guard, and a test without a site password. |
| Rate limits never fire in Rails tests (the test cache stores nothing). | The production-mode browser check sends past the limit once and reads the refusal. |
| A link stored by this build is read by an earlier one after a rollback. | KTD10's stored form, a test that feeds it to a frozen copy of the reader shipped today, and the walk of F7 in the rehearsal. |
| The pull request touches `session-controls.tsx`, `use-saved-sessions.ts`, `settings-menu.tsx` and `station-routes.ts`, which other open branches edit. | New panels and rows go in files of their own; edits to shared files are kept small; main is merged once before the head is named. |

### Alternative Approaches Considered

- **A signed token (`generates_token_for`) instead of a digest column.** Also single use and expiring, but tied to `secret_key_base`, longer, and not listable as "waiting" without the row anyway.
- **A share row per user instead of per address.** It cannot share with someone not yet invited, and it has to answer differently for an address with no account, which tells any account who is here.
- **Shared pieces inside `arrangements` with a flag.** A shipped build would list them with Delete and save over them under its own rules.
- **"Take a copy" through the page's own Save a copy.** It works with no server code and sends every sound through the proxy again as WAV.
- **404 with a mark on the page's link, and no row kept after a delete.** It leaves the build that cannot read the mark, and any caller without a link, saving afresh.

### Sources

- `ambient-live/sharing/repo-research.md` in the project's shared files: the code as it stands, with lines; section 0 lists what changes the plan.
- `ambient-live/sharing/framework-docs.md`: Rails 8.1.3.1, Active Storage, `rate_limit`, SQLite migrations and Inertia as read from the installed gems.
- `ambient-live/sharing/agent-native.md`: the tools, their titles and matrix rows as tried against the finder.
- `ambient-live/sharing/spec-flow.md`: 29 flows walked against the first design, and the gaps this plan closes.
- `ambient-live/stations/sharing-research.md`: the three levels of sharing and what each stores.
- `docs/cloud-sync.md`, `docs/stations.md`, `docs/agent-native.md`, `docs/info-view.md`, `DEPLOYING.md`.

---

## Implementation Units

| Unit | Title | Main files | Depends on |
|---|---|---|---|
| U1 | Accounts on the server: a name, an id, invitations | `app/models/user.rb`, `app/models/account_invitation.rb`, `app/controllers/account_invitations_controller.rb`, `app/controllers/accounts_controller.rb`, `db/migrate/` | none |
| U2 | The accept page and the door | `app/controllers/joins_controller.rb`, `app/frontend/pages/auth/join.tsx`, `app/controllers/concerns/early_access_gate.rb` | U1 |
| U3 | Shares and who may do what | `app/models/piece_share.rb`, `app/controllers/concerns/piece_access.rb`, `app/controllers/arrangements_controller.rb`, `app/controllers/piece_shares_controller.rb` | U1 |
| U4 | Audio through the piece, and the copy | `app/controllers/pieces/`, `app/models/arrangement.rb` | U3 |
| U5 | The page's requests and its link | `app/frontend/pages/live/saved-sessions.ts`, `session-account.ts` | U3, U4 |
| U6 | The hook: shared pieces, another account, a share that ends | `app/frontend/pages/live/use-saved-sessions.ts`, `saved-sessions-contract.ts` | U5 |
| U7 | The session panels | `app/frontend/pages/live/session-controls.tsx`, `share-panel.tsx` | U6 |
| U8 | Settings: your name and invitations | `app/frontend/pages/live/settings-menu.tsx`, `use-account-name.ts`, `use-invitations.ts` | U1, U5 |
| U9 | Agent tools, routes and rows | `app/frontend/agent/tools/sharing.ts`, `tools/session.ts`, `station-routes.ts`, `coverage.ts` | U6, U7, U8 |
| U10 | The Mac app's shell | `desktop/account.mjs`, `desktop/test/account.test.mjs` | U3, U4, U5 |
| U11 | Two accounts in two browsers, and the documents | shared-folder scripts, `docs/` | U1 to U10 |

### U1. Accounts on the server: a name, an id, invitations

- **Goal:** an account has a name and an opaque id, and the site's owner can make, list and cancel invitations.
- **Requirements:** R1, R3, R4, R6, R8, R25; KTD1, KTD2, KTD12, KTD13, KTD14
- **Dependencies:** none
- **Files:** `db/migrate/*_add_name_to_users.rb` (new), `db/migrate/*_create_account_invitations.rb` (new), `db/schema.rb`, `app/models/user.rb`, `app/models/account_invitation.rb` (new), `app/controllers/accounts_controller.rb` (new), `app/controllers/account_invitations_controller.rb` (new), `config/routes.rb`, `test/models/user_test.rb`, `test/models/account_invitation_test.rb` (new), `test/controllers/accounts_controller_test.rb` (new), `test/controllers/account_invitations_controller_test.rb` (new), `test/controllers/sessions_controller_test.rb`, `test/controllers/live_controller_test.rb`, `test/controllers/devices_controller_test.rb`, `test/fixtures/users.yml`
- **Approach:**
  1. `users.name` is a nullable string added by one plain `ALTER`. `User` validates it by R6 when present, normalizes it by squishing, and requires it only where the caller says so (acceptance).
  2. `User#account` answers the four keys of KTD12. `User#public_id` derives the id; its exact derivation is the implementer's, held by a test that it is stable, differs per user and contains no part of the address.
  3. `account_invitations` is created whole in `create_table`: `email_address`, `token_digest` with a unique index, `expires_at`, `accepted_at`, `user_id` as a plain integer. `AccountInvitation.make(email_address)` removes a waiting one for the same address, stores the digest and answers the row with its token in memory only. `AccountInvitation.live(token)` finds an unaccepted, unexpired row by digest.
  4. `AccountInvitation#accept(name:, password:)` runs KTD1's transaction and KTD2's fork, and answers the user or the errors.
  5. `resources :account_invitations, path: "invitations", only: %i[ index create destroy ]`, an `AccountEndpoint` for the site's owner only, refused in a sentence for anyone else and under `owner_only`. `create` answers the row's summary and `address`, built from the request's own base URL. `index` rows carry `id`, `email_address`, `state`, `expires_at` and, once accepted, the account's name.
  6. `resource :account, only: :update` takes `name` and answers `{ account }`, following `Agent::KeysController`.
  7. Removing a user nulls its `saved_by_id` marks and its invitation's `user_id`, and ends shares (the share half lands in U3).
- **Patterns to follow:** `app/controllers/agent/keys_controller.rb` and `app/models/agent/key.rb` for a field saved to the account with a sentence per refusal; `desktop_builds_controller.rb` for an owner-only refusal in words; `Authentication#credentials` for text-only params.
- **Test scenarios:**
  - A name of 41 characters, one with `@`, one with a line break, one with a right-to-left override character and a blank one are each refused in a sentence; 40 characters with surrounding spaces is kept squished.
  - `account` answers exactly `email`, `name`, `id` and `invites`; `invites` is true only for `User.owner`.
  - Making an invitation stores no token: no column of the row contains it, and `live` finds the row by it.
  - A second invitation for the same address leaves one waiting row, and the first token finds nothing.
  - An expired row, an accepted row and an unknown token each find nothing.
  - Accepting makes a user with the address and name, marks the row, and a second acceptance with the same token makes nothing.
  - Two acceptances run against one row end with one user.
  - Accepting for an address that has an account changes its password, keeps its name and destroys its sessions.
  - A password of 9 characters, one of 73 bytes, a number and one with a NUL are refused in a sentence and make no user.
  - An account that is not the site's owner is refused on all three invitation actions, and signed out is 401.
  - Under `with_owner_only`, making an invitation is refused in a sentence.
  - `PATCH /account` with a device token changes the name; with a stale forgery token it is refused as other account endpoints are.
- **Verification:** the new and changed Rails tests pass, and `bin/rails db:migrate` followed by `db:rollback` twice returns `db/schema.rb` to its committed form.

### U2. The accept page and the door

- **Goal:** an invited person gets from the invitation's address to a signed-in instrument, and anyone with an account can sign in on a browser that never had the site's code.
- **Requirements:** R2, R5, R7, R8, R27; KTD1, KTD3
- **Dependencies:** U1
- **Files:** `app/controllers/joins_controller.rb` (new), `app/frontend/pages/auth/join.tsx` (new), `app/controllers/sessions_controller.rb`, `app/controllers/concerns/early_access_gate.rb`, `app/models/early_access.rb`, `app/channels/application_cable/connection.rb`, `app/frontend/pages/auth/early-access.tsx`, `app/frontend/pages/welcome/show.tsx`, `app/frontend/pages/welcome/copy.ts`, `config/routes.rb`, `test/controllers/joins_controller_test.rb` (new), `test/controllers/sessions_controller_test.rb`, `test/controllers/early_accesses_controller_test.rb`, `test/channels/application_cable/connection_test.rb`, `app/frontend/test/join-page.test.tsx` (new), `app/frontend/test/welcome-page.test.tsx`
- **Approach:**
  1. `JoinsController`: `show` renders the Inertia page for any browser, outside the gate and the sign-in; `lookup` (`POST /join/invitation`) answers `{ email_address, existing, signed_in_as_other }` or the one sentence; `create` (`POST /join`) accepts, ends any other sign-in in this browser, starts the session, grants the pass under KTD3's guard and redirects to `/`. Both POSTs are rate limited by network address, each limit named.
  2. The page reads `location.hash`, replaces the address bar's entry without it, and looks the invitation up. It shows the address to sign in with, the name field unless `existing`, a password field with a Show switch, and R27's line when `signed_in_as_other`. With nothing after `#` it shows the same sentence as a dead invitation. It mounts no agent host.
  3. `SessionsController` allows `new` and `create` without early access, and grants the pass on success under the guard.
  4. The gate, `EarlyAccess.stranger?` and the cable connection let a live cookie session pass. `LOCKED` gains where to sign in.
  5. The landing page and the early-access page gain one link to `/session/new`; `copy.ts`'s sentence on accounts is reworded so it stays true.
- **Patterns to follow:** `early_accesses_controller.rb` and `app/frontend/pages/auth/early-access.tsx` for a signed-out card page and its errors through Inertia; `devices_controller.rb` for an action outside the gate.
- **Test scenarios:**
  - `GET /join` answers 200 under `with_early_access` with no pass and no sign-in, and for an old user agent.
  - A lookup with a live token answers the address; with a used, expired, cancelled or unknown token, and with none, it answers the same sentence and status.
  - Accepting signs the browser in, sets the pass cookie under `with_early_access`, and sets none and raises nothing without a site password.
  - Accepting while signed in as another user destroys that session and leaves the new user signed in.
  - Covers AE12. The page shows one sentence for a used and for a never-made invitation.
  - `GET /session/new` and a correct `POST /session` work under `with_early_access` with no pass; a wrong password is still refused and grants no pass.
  - Covers AE14. A browser with a live session cookie and a pass made from an earlier site password gets the instrument at `/`, a 200 from `GET /arrangements`, and a cable connection.
  - A browser with neither pass nor session still gets the landing page at `/` and `LOCKED` on a fetch.
  - The page removes the fragment from the address bar before it sends anything.
- **Verification:** the Rails and page tests pass, and the existing early-access tests that state "signing in is behind it too" are rewritten to state the new rule.

### U3. Shares and who may do what

- **Goal:** the owner of a piece can share it and end the share, a member can open and save it, and every other caller gets the answer the access table gives.
- **Requirements:** R9, R10, R11, R12, R13, R14, R22, R25, R28; KTD4, KTD5, KTD6, KTD9, KTD14
- **Dependencies:** U1
- **Files:** `db/migrate/*_create_piece_shares.rb` (new), `db/migrate/*_add_saved_by_to_arrangements.rb` (new), `db/schema.rb`, `app/models/piece_share.rb` (new), `app/models/arrangement.rb`, `app/models/user.rb`, `app/controllers/concerns/piece_access.rb` (new), `app/controllers/arrangements_controller.rb`, `app/controllers/piece_shares_controller.rb` (new), `config/routes.rb`, `test/models/piece_share_test.rb` (new), `test/models/arrangement_test.rb`, `test/controllers/arrangements_controller_test.rb`, `test/controllers/piece_shares_controller_test.rb` (new), `test/controllers/devices_controller_test.rb`, `test/integration/shared_piece_test.rb` (new)
- **Approach:**
  1. `piece_shares` as KTD4 describes, unique on piece and address, indexed by address. `PieceShare.share(piece, email_address)` makes or revives; `end!` sets `ended_at`.
  2. `Arrangement.reachable_by(user)` and `Arrangement.shared_with(user)` are the two scopes; `before_destroy` ends the piece's shares. `User` ends the shares against its address when it is destroyed.
  3. `PieceAccess` as KTD5 describes, with `require_owner` answering a member in a sentence.
  4. `index` answers both keys of KTD6. A shared row carries `id`, `name`, `updated_at`, `revision`, `by`, `saved_by` and `opened`.
  5. `show` by a member sets `opened_at` once. `update` by a member drops `name` from what was sent, requires an Integer `revision`, and sets `saved_by_id` for every caller. The 409's `current` comes from the loaded piece and carries `saved_by`.
  6. `PieceSharesController` (`/arrangements/:arrangement_id/shares`): `index`, `create`, `destroy`, the owner's only. A row answers `id`, `hint`, `since`, `opened` and, once opened, `name`. `create` answers the same sentence and status for every well-formed address and refuses the owner's own address, a twenty-first share and a sharer with no name. It is rate limited per account.
  7. R14: a member with no name is refused on `show`, `update` and `copy` in a sentence that names Settings, with a status the page does not read as an ended share.
- **Patterns to follow:** the comment voice and `summaries` scope of `app/models/arrangement.rb`; `AccountEndpoint#render_error`; `test/controllers/takes_controller_test.rb:135-146` for two accounts in one test.
- **Test scenarios:**
  - `index` for an account with one own piece and one shared with it lists each under its own key, and the own row's keys are today's four plus `shared_with`.
  - Covers AE1. Sharing with an address that has an account and with one that has none answers the same body and status, and both rows show a hint and no name.
  - After the member's first `show`, the owner's share row carries the member's name.
  - Covers AE2. A member's `PATCH` with another `name` saves the score, keeps the name and counts the revision.
  - Covers AE3. A member's `PATCH` with no `revision` is refused and changes nothing; the owner's still goes in as it always did.
  - A member's stale `PATCH` answers 409 with `current.saved_by` naming the owner and `you: false`; the owner's own stale save from a second browser answers `you: true`.
  - A member's `DELETE`, share list, share and end are refused 403 in a sentence without the ended field.
  - After the share ends, and after the owner deletes the piece, the former member's `show`, `PATCH` and `DELETE` answer 403 with the ended field; a third account gets 404 on each; the owner's own deleted piece is still 404 for the owner.
  - Sharing again after an end makes the piece reachable again through the same row, with `opened` false.
  - A live row whose owner id differs from the piece's `user_id` gives no access.
  - Destroying the owner ends the shares of their pieces; destroying a member ends the shares against that address, and a new user with the address reaches nothing.
  - The owner's own address, a twenty-first address, a malformed address and a sharer without a name are each refused in a sentence.
  - A device token reaches a shared piece as a cookie session does.
- **Verification:** the integration test runs the whole of F2 to F4 with `sign_in_as` twice, and the tests that stated the old boundary pass in their rewritten form.

### U4. Audio through the piece, and the copy

- **Goal:** a member's page can list, upload and fetch a shared piece's audio in the owner's account, and anyone who may open a piece can take a copy without audio moving.
- **Requirements:** R19, R20, R21, R22; KTD5, KTD7, KTD8
- **Dependencies:** U3
- **Files:** `app/controllers/pieces/takes_controller.rb` (new), `app/controllers/pieces/sound_files_controller.rb` (new), `app/controllers/pieces/copies_controller.rb` (new), `app/models/arrangement.rb`, `config/routes.rb`, `test/controllers/pieces/takes_controller_test.rb` (new), `test/controllers/pieces/sound_files_controller_test.rb` (new), `test/controllers/pieces/copies_controller_test.rb` (new)
- **Approach:**
  1. The three audio actions per kind, nested under the piece and loaded through `PieceAccess`, act on `@arrangement.user`'s rows. `index` answers the uids the saved piece names that the owner holds. `show` serves only a uid the saved piece names, through `send_audio`. `create` stores under the owner with the same limits and refusals as today's controllers; an upload of a uid the owner already holds answers as today's does.
  2. `Arrangement#copy_for(user)` builds the caller's row from `score`, `made`, `takes` and `files`, attaches each named audio row's blob to a row of the caller's unless the caller already holds that uid, drops entries whose audio the owner no longer holds, and picks the name: the piece's, then counted, cut to fit 80 characters, tried again on a taken name.
  3. `POST /arrangements/:id/copy` answers the new row's summary and `left_out`, the names of the sounds dropped.
- **Patterns to follow:** `app/controllers/takes_controller.rb` and `sound_files_controller.rb` line for line, so that the nested ones differ only in whose rows they act on.
- **Test scenarios:**
  - A member uploads a take through the piece: the row belongs to the owner, and the owner fetches it on today's path.
  - A member lists the piece's takes and gets only uids the piece names.
  - Covers AE13. A member's fetch of a uid that only another piece of the owner names is 404.
  - A member's save that names the take just uploaded passes the piece's validation.
  - Covers AE4. With the share ended, each of the six audio requests and the copy answer 403 with the ended field.
  - A copy by a member has the same score, lists and audio uids; no blob is added; destroying the owner's piece and pruning leaves the member's audio fetchable.
  - A copy by the owner of their own piece reuses the rows they hold.
  - Two copies in a row are named with the next two counts; a name of 80 characters still yields a valid counted name.
  - Covers AE11. A copy of a piece naming a take the owner no longer holds succeeds without it and lists it in `left_out`.
  - A 97 MB take through the piece is refused as today's upload is.
- **Verification:** the new controller tests pass and today's `takes` and `sound_files` tests pass unchanged.

### U5. The page's requests and its link

- **Goal:** the page can ask everything U1, U3 and U4 answer, tell an ended share from any other refusal, and store a link that names its account and is safe for an earlier build to read.
- **Requirements:** R22, R24, R26, R29, R30; KTD6, KTD10, KTD11, KTD12
- **Dependencies:** U3, U4
- **Files:** `app/frontend/pages/live/saved-sessions.ts`, `app/frontend/pages/live/session-account.ts`, `app/frontend/pages/live/saved-sessions.test.ts`, `app/frontend/pages/live/session-link.test.ts` (new), `app/frontend/agent/testing.ts`
- **Approach:**
  1. `Account` becomes the four keys of KTD12; both places that keep only the email keep all four, and an answer without the new keys reads as no name, no id and no invitations.
  2. `SavedSummary` gains optional `savedBy` and `sharedWith`. A new `SharedSummary` adds `by` and `opened`. `SessionServer.list()` answers `{ own, shared }`, with `shared` null when the server sent no such key.
  3. `ask` throws `ShareEnded`, carrying the server's sentence, for a 403 whose body says so, and `ServerError` for every other 403.
  4. `SessionServer` gains `forPiece(id)`: the same audio and save calls aimed at KTD7's nested paths, so `keepTakes`, `keepSoundFiles`, `fetchTakes` and `fetchSoundFiles` work unchanged on either. It also gains `shares`, `share`, `endShare` and `copy`.
  5. `SessionLink` gains `account: string | null` and `shared: { id, revision, by } | null`. `sessionLinkOf` reads KTD10's stored form, and `storeSessionLink` writes it. A link is valid with a file, an id or a `shared` member.
  6. The in-memory account of `agent/testing.ts` gains a second person: a piece of theirs, a share that can end between two calls, a save by them, and an address that has an account.
- **Execution note:** write the test that feeds the new stored form to a frozen copy of today's `sessionLinkOf` before changing the reader.
- **Patterns to follow:** `SessionConflict` for an error class the hook switches on; the null answer of `soundFiles()` for "a server from before this".
- **Test scenarios:**
  - A stored shared link read by the frozen earlier reader gives null without a file, and a file-only link with one.
  - A link stored before this change reads with `account` null and `shared` null, and is written back with both.
  - A 403 with the ended field throws `ShareEnded`; the gate's 403, the shell's own 403 and a member's refused delete throw `ServerError`.
  - `list()` against an answer without `shared` gives `shared: null`; with an empty list gives `[]`.
  - `forPiece(7).takes()` asks `/arrangements/7/takes`, and the plain server still asks `/takes`.
  - An account answer of `{ email }` alone reads with the three new keys empty.
- **Verification:** `npm run check` and the two test files pass; the existing saved-session tests pass with only their `list()` reads changed.

### U6. The hook: shared pieces, another account, a share that ends

- **Goal:** `useSavedSessions` opens, saves, looks at and settles a shared piece through the piece's own paths, re-aims the link when the account changes, and handles an ended share once.
- **Requirements:** R11, R12, R15, R16, R22, R23, R24, R26, R30; KTD9, KTD10, KTD11
- **Dependencies:** U5
- **Files:** `app/frontend/pages/live/use-saved-sessions.ts`, `app/frontend/pages/live/saved-sessions-contract.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/test/saved-sessions.test.tsx`, `app/frontend/test/shared-sessions.test.tsx` (new)
- **Approach:**
  1. The hook picks its server per piece: `forPiece(id)` when the link has `shared`, the plain one otherwise. `push`, `open`, `pull`, `settle` and `pushAfterFile` take it from one helper.
  2. `open` takes an own or a shared summary and links accordingly. `save` on a shared link sends the piece's name as it is and never falls back to a first save on a 404 (R24); `copy` saves to the caller's own account under the same name.
  3. `look` finds the piece in `own` or `shared` by the link's kind. A newer save whose `savedBy.you` is false is never opened by itself: it sets `newer` with the saver's name (R16). Missing from `shared` is handled as an ended share; `shared: null` sets a state that says this server cannot save the piece and leaves the link.
  4. One handler for `ShareEnded`, reached from `asking`: when the refused id is the link's, it drops `shared`, `revision` and `behind`, keeps `file`, `name` and the field, marks the piece edited, and sets `ended: { by, name }` for the panels. Otherwise the error is shown as any refusal.
  5. When the signed-in account's id differs from the link's, at start and on a sign-in, the link is resolved by the flowchart of the High-Level Technical Design before any pull or look runs.
  6. The contract gains `shared`, `ended`, `unopened` (shared pieces not opened yet), `whose` (null or the owner's name), `shares(id)`, `share`, `endShare` and `copyShared`.
  7. On a station in control mode everything new is behind `requireOwnPiece` as the rest is.
- **Patterns to follow:** how `asking` turns a 401 into a signed-out state; how `remove` cuts a link and keeps the file; `fakeServer()` in `app/frontend/test/saved-sessions.test.tsx`.
- **Test scenarios:**
  - Opening a shared piece fetches its takes and files through the piece's paths and links it as shared with the owner's name.
  - Saving it uploads a new take through the piece's path and sends the revision; the answer's name replaces the link's when the owner renamed it.
  - Covers AE4. A share ended during the take upload stops the save, leaves the field and its unsaved mark, and sets `ended`.
  - Covers AE5. A gate's 403 on a save leaves the shared link and shows the gate's sentence.
  - Covers AE6. Opening an ended row while another piece is on the field leaves that piece's link.
  - A 404 on a shared link's save is not saved afresh.
  - After an ended share the next save is a first save in the caller's own account, and in the Mac app the file link is still there and nothing is retried at focus.
  - Covers AE7. A's own piece on the field, B signs in: the link loses its id, the piece is unsaved, no sentence about a share is set.
  - Covers AE8. A shared link of B's, then its owner A signs in: the link becomes A's own.
  - Covers AE9. At start, a newer save by another person with nothing changed here sets `newer` and opens nothing; a newer save of the person's own still opens by itself.
  - Covers AE10. After the other person's save went over this one, `newer` names them and carries no "loses nothing" mark.
  - A server answering no `shared` key with a shared piece on the field keeps the link and reports that it cannot be saved there.
  - `unopened` lists a shared piece until it is opened once.
  - On a remote, `share`, `copyShared` and opening a shared piece throw the session sentence.
- **Verification:** both test files pass, and the existing saved-session tests' counts stay the same but for the rewritten `list()` reads.

### U7. The session panels

- **Goal:** a person can share a piece and end a share, see and open what was shared with them, take a copy, and read the right words when someone else saved or a share ended.
- **Requirements:** R10, R11, R13, R15, R17, R18, R21, R23, R37
- **Dependencies:** U6
- **Files:** `app/frontend/pages/live/session-controls.tsx`, `app/frontend/pages/live/share-panel.tsx` (new), `app/frontend/pages/live/shared-rows.tsx` (new), `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/station-words.ts`, `app/frontend/test/saved-sessions.test.tsx`, `app/frontend/test/share-panel.test.tsx` (new)
- **Approach:**
  1. Each own row of the Open panel gains Share, which opens `SharePanel` in the panel's place: R18's lines, an address field, the people it is shared with (hint, or name once opened), End beside each, and the server's one sentence after sharing.
  2. Below the own rows, "Shared with you": name, whose, when and by whom last saved, Open and Copy. No Delete, no rename. The list is absent when the server sent none.
  3. The Save panel on a shared link shows the name as text, offers Save and Save a copy, and allows the copy under the same name.
  4. `NewerPanel` takes the other person's words when `newer.savedBy` is someone else: who saved, that there is one copy for everyone, Open it, Keep mine, Save a copy.
  5. The name cell appends whose piece it is, or "shared" for one's own shared piece. The delete question of a shared piece gives the number of people.
  6. `ended` shows R23's sentence in the line under the top bar and opens the Save panel with the piece's name filled in. `unopened` shows R11's line once per piece.
  7. Every new control carries `infoProps`, with texts that follow its state.
- **Patterns to follow:** `SavedRow`, `OpenPanel` and `PanelActions` in `session-controls.tsx` for rows, questions and busy states; `account-key-field.tsx` for a one-row form; `docs/info-view.md` for the texts.
- **Test scenarios:**
  - Sharing with an address shows the server's sentence and a row with the hint; End removes the row after its question.
  - A row whose person has opened the piece shows their name and not the hint.
  - Shared with you shows Open and Copy and no Delete; the static build and a signed-out page show no list and no Share.
  - The Save panel on a shared piece has no editable name and no "Rename and save".
  - The newer panel for another person's save names them and offers three answers; for the person's own save it reads as today.
  - Deleting a piece shared with two people asks with "2 people".
  - `undescribedControls` is empty for the Share panel with and without people, for Shared with you, for the member's Save panel and for the other-person newer panel.
  - A page whose server sent no `shared` key shows no Share on any row.
- **Verification:** the component tests pass and the two-row top has gained no row at any width the existing layout tests cover.

### U8. Settings: your name and invitations

- **Goal:** every account sets its name in Settings, and the site's owner makes, sees and cancels invitations there, with the address shown once.
- **Requirements:** R1, R4, R6, R8, R34, R37
- **Dependencies:** U1, U5
- **Files:** `app/frontend/pages/live/use-account-name.ts` (new), `app/frontend/pages/live/use-invitations.ts` (new), `app/frontend/pages/live/account-name-field.tsx` (new), `app/frontend/pages/live/invitation-rows.tsx` (new), `app/frontend/pages/live/invitation-note.tsx` (new), `app/frontend/pages/live/settings-menu.tsx`, `app/frontend/pages/live/index.tsx`, `app/frontend/test/settings-menu.test.tsx`
- **Approach:**
  1. "Your name": one row following the Agent key's field, shown when signed in, saving to `PATCH /account` and refreshing the account.
  2. "Invitations", shown when `account.invites`: R4's line on what an account costs, an address field, and a row per invitation with its state and Cancel on one that waits.
  3. A made invitation's address is held in memory only and shown in `InvitationNote`, mounted beside the page's other notes, with Copy and a close button. It shows wherever the invitation was made from, and is gone on reload.
  4. Both hooks take a `send` like `railsAccountKeyServer` so the Mac app's shell request can stand in.
- **Patterns to follow:** `use-account-key.ts`, `account-key-field.tsx` and `AccountKeyRows` in `settings-menu.tsx`.
- **Test scenarios:**
  - The name field shows the account's name, saves a new one, and shows the server's sentence for a refused one.
  - Invitations is absent for an account without `invites` and for a signed-out page.
  - Making an invitation shows the note with the address and Copy, adds a waiting row, and the Settings rows never contain the address.
  - Cancel removes a waiting row; an accepted row shows the account's name and no Cancel.
  - Making one for an address with an account shows that it sets a new password.
  - `undescribedControls` is empty for Settings with both sections shown.
- **Verification:** the Settings tests pass, including the info-view assertion for the new states.

### U9. Agent tools, routes and rows

- **Goal:** an agent can do and read everything the new controls do and show, and is never handed an address or an invitation.
- **Requirements:** R33, R34, R35, R36; KTD13, KTD15
- **Dependencies:** U6, U7, U8
- **Files:** `app/frontend/agent/tools/sharing.ts` (new), `app/frontend/agent/tools/sharing.test.ts` (new), `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tools/session.ts`, `app/frontend/agent/tools/session.test.ts`, `app/frontend/agent/tools/finding.ts`, `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/pages/live/station-words.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/coverage.test.ts`, `app/frontend/agent/tools/soundcloud.test.ts`, `app/frontend/pages/live/index.tsx`, `docs/agent-native.md`
- **Approach:**
  1. Four tools in area `session`, with the titles tried in `ambient-live/sharing/agent-native.md`, section 7: `set_account_name`; `invite_person` (make, list, cancel; its answer says the address is on the screen); `share_session` (share, end with `shared: false`, list who); `copy_shared_session`. `share_session` and `invite_person` are `consequential` and say to ask the person first.
  2. `list_saved_sessions` answers a second list; `open_session` takes a shared piece; `save_session` refuses a `name` without `copy` on someone else's piece; `sync_session` and `settle_newer_save` name who saved; `delete_saved_session` refuses someone else's piece in a sentence.
  3. `get_state`'s session gains `accountName`, `whose`, `newerInAccount.savedBy`, `ended`, and a hint, present only with someone else's piece on the field, that its words are another person's.
  4. A share row reaches a tool as `{ shareId, name | null, hint, opened }`; the hint is the only part of an address any answer holds, and only the sharer's own tools see it.
  5. Routes: the two account tools `here`; the two piece tools `refuse('session')`, with "shared" added to that sentence in `station-routes.ts` and `station-words.ts`.
  6. Rows in `coverage.ts` as in the dossier's table, corrected to where U7 and U8 put each control. Accepting an invitation is a person-only row, and the cap and the pinned count move to eleven with its reason.
  7. `SAME_AS` in `finding.ts` gains "unshare" and "collaborate".
  8. The generated parts of `docs/agent-native.md` are rewritten, and a short hand-written section says what an agent may do with a shared piece.
- **Patterns to follow:** `app/frontend/agent/tools/stations.ts` for a tool file added beside the session tools; `requireAccount` and `asked` in `tools/session.ts`.
- **Test scenarios:**
  - A sets a name, shares a piece, and the answer holds no address; listing who holds a hint and no name until the other person opened it.
  - `invite_person` answers that the address is on the screen, and no answer, state or hint in the run contains the token.
  - B's `list_saved_sessions` holds the shared piece under its own list with the owner's name; `open_session` opens it; `get_state` says whose it is.
  - `save_session` with a `name` and no `copy` on someone else's piece is refused in a sentence; with `copy` it saves a piece of B's own.
  - After a save by A, B's `sync_session` names A, and `settle_newer_save` with `mine` asks first through its description and then saves.
  - After the share ends, B's `save_session` reads R35's sentence, the field is unchanged, and `get_state` says the share ended.
  - A gate's 403 is passed on as the gate's sentence, not as an ended share.
  - On a remote, `share_session` and `copy_shared_session` refuse in the session sentence with and without the main station; `set_account_name` runs.
  - The suite's own nets pass: every tool with the edges of its arguments, a route and a row for every tool, a tool found by every row, titles of at most 50 characters.
- **Verification:** `npx vitest run app/frontend/agent` passes after one run with `UPDATE_DOCS=1`, and the summary line of `docs/agent-native.md` matches the new counts.

### U10. The Mac app's shell

- **Goal:** a Mac build with this change shares, lists, opens, saves and copies shared pieces and sets names and invitations, and the build now in Applications is untouched.
- **Requirements:** R28, R32; KTD12, KTD16
- **Dependencies:** U3, U4, U5
- **Files:** `desktop/account.mjs`, `desktop/test/account.test.mjs`, `desktop/test/desktop.test.mjs`, `app/frontend/pages/live/session-account.ts`, `desktop/README.md`
- **Approach:**
  1. `ALLOWED` gains one anchored entry per new method and path: the shares of a piece, one share, the copy, the six nested audio paths, `PATCH /account`, and the three invitation actions. Ids are digits, uids keep today's pattern.
  2. The shell keeps and tells the account's four keys where it kept the email, reading them from `/device` answers; a stored `account.json` from before reads with the new keys empty until the next look.
  3. `desktopSessionServer` and the two Settings hooks use the shell's request, so no new IPC is added.
- **Patterns to follow:** the allow list's own test, "asks for nothing but the saved sessions, their takes and their audio files", extended in place.
- **Test scenarios:**
  - Each new method and path reaches the stand-in server with the token; each with a query string, a trailing segment or a non-digit id is refused by the shell and asks the server nothing.
  - `GET /invitations/1`, `POST /join`, `GET /session` and `PATCH /arrangements/1/shares/2` are refused.
  - The account told to the page has the four keys; the token is in none of them.
  - A 403 with the ended field from the server reaches the page with its body intact.
  - The real app against the stand-in opens a shared piece, saves it, and after the share ends keeps its file link and stops asking the account for it.
- **Verification:** `npm run standalone` then `npm run desktop:test` pass, with the Electron run under `xvfb-run`.

### U11. Two accounts in two browsers, and the documents

- **Goal:** every flow is run by two accounts in separate browser contexts against the app in production mode, the way back is walked, and the documents say what is true.
- **Requirements:** R28, R29, R30, R31, and the Success Criteria; every Acceptance Example a browser can show
- **Dependencies:** U1 to U10
- **Files:** `docs/sharing.md` (new), `docs/cloud-sync.md`, `docs/stations.md`, `DEPLOYING.md`, `README.md`, and, outside the repository, `ambient-live/sharing/rehearse-sharing.mjs` and `ambient-live/sharing/README.md` in the project's shared files
- **Approach:**
  1. One script, built on `ambient-live/stations/lib.mjs` and `local-server.mjs`, with two browser contexts and a production-mode server under an early-access password. It runs F1 to F6, collects every tool answer and `get_state` of both contexts, and searches them for the other account's address and the invitation's token.
  2. The same script: an unknown address answered like a known one; the site's password changed under a signed-in invited browser; both people pressing Keep mine; a share ended between the audio requests and the save; a copy of a piece whose take is gone; one request past each rate limit.
  3. It measures the owner's stored bytes before and after a member's first save of a piece with one compressed Library sound, and the bytes sent for a copy.
  4. The way back, F7: with a shared piece on B's field, the server is restarted on the stations branch's build over the same database, B reloads and saves, and the server goes forward again. The earlier build and an untouched tab of it are also run against the new server on their own pieces.
  5. `docs/sharing.md` is the reader's guide: what an account, an invitation and a share are, the access table, what a build does against each server, what was never tried. `DEPLOYING.md` gains what a second account costs, the console recipes for removing an account and changing its address, and what `db:rollback:primary` drops.
- **Test expectation:** none in the repository's own suites. The script's counts and numbers go in the pull request.
- **Verification:** the script passes whole on the head named for the rehearsal, and the focus-mode, saved-session and stations headless checks in the shared folder pass with their counts unchanged.

---

## Verification Contract

| What | How | Applies to |
|---|---|---|
| Types | `npm run check` | U5 to U10 |
| Page and tools | `npx vitest run`, and after U9 one run of `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts`, then a plain run | U2, U5 to U9 |
| Rails | `npx vite build` once, then `RAILS_ENV=test bin/rails db:test:prepare test` on Ruby 3.3.6 | U1 to U4 |
| Migrations | `bin/rails db:migrate`, then `db:rollback` once for each new migration, then `db:migrate`: `db/schema.rb` unchanged at the end | U1, U3 |
| Ruby style and security | `bin/rubocop`, `bin/brakeman --no-pager -q` | U1 to U4 |
| Mac app | `npm run standalone`, then `xvfb-run -a npm test` in `desktop/` | U10 |
| Static build | `npm run standalone` builds, and its page shows no Share, no Shared with you, no name and no invitations | U7, U8 |
| Two accounts | `ambient-live/sharing/rehearse-sharing.mjs` against a production-mode server | U11 |
| Older checks | the stations, focus-mode and saved-session headless checks in the shared folder, counts unchanged | U6, U7 |
| Rehearsal | the head named in the thread, run by the deploy rehearsal as an upgrade from the live build and back, with U11's script and its walk of F7 | before merge |

GitHub Actions starts no jobs on this repository, so every row is run locally and its result is written in the pull request.

---

## Definition of Done

- Every requirement R1 to R37 is met, or is listed in the pull request as not met with the reason.
- Every row of the Verification Contract has been run on the head named for the rehearsal, and U11's measured numbers are in the pull request.
- The pull request says what an older build in a tab and the Mac app in Applications do against the new server, what the way back does with the new tables, columns and a piece a member saved meanwhile, what a second account costs the server, and what was never tried with two real people or on a real phone.
- Each Assumption is listed in the pull request with its other way, for the owner to confirm or change.
- The pull request is a draft, based on the stations branch until #268 has merged and on `main` after, and stays unmerged until the rehearsal has reported on its named head.
- No code from an approach that was tried and dropped remains in the diff.
- `docs/sharing.md` exists, and `docs/agent-native.md` is regenerated.
