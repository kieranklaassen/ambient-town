---
title: Share a Piece - Plan
type: feat
date: 2026-10-05
deepened: 2026-10-05
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Share a Piece - Plan

## Goal Capsule

- **Objective:** A second person can have an account on the site, and the owner of a piece can share it with them: they take a copy of it, or open the same piece and save it, one person at a time.
- **Means:** An invitation the site's owner makes by hand gives the second account (KTD1); a share row against an email address lets that account read and save the owner's row (KTD4); the existing revision count settles two people saving (KTD9).
- **Authority:** the owner's request, then the Key Decisions marked session-settled, then the Requirements, then the Key Technical Decisions, then the units. The Assumptions are picks the owner has not confirmed; a word from the owner outranks them.
- **Stop conditions:** stop and report if a member's save cannot be kept from renaming or deleting the owner's piece or deleting the owner's audio, if a shared piece can reach the `arrangements` key an older build reads, if any step needs the shared proxy's configuration changed, if an older build of the owner's would open another person's save by itself, or if another account would have to be let onto an account's station line.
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
- **An account comes from an invitation the site's owner makes for one email address.** No mail server exists, and open sign-up would hand the server's disk to strangers. An invitation never reaches an account that exists. Governs R1 to R4 and R8.
- **The server's agent key is the site owner's.** An invited account would otherwise spend a key it was never given. Governs R38.
- **Other people see a name, never the email address.** Governs R6, R10, R34.
- **Only a piece's owner shares it, renames it and deletes it.** Governs R9, R13.
- **A person a piece is shared with opens and saves it: one role.** Governs R12.
- **A shared piece's audio lives with the piece's owner.** Governs R19, R41.
- **A share that ended leaves the other person what their browser holds, and they can no longer open the piece.** The owner ends a share, and so does the person it is with. Governs R22 to R24 and R39.
- **A share is against an email address.** The answer to sharing is the same whether or not that address has an account, so sharing cannot be used to find out who has one. Governs R9, R10.
- **One copy, and the later save asks.** Nothing is merged and no earlier version is kept on the server. No build of the owner's, older or new, takes another person's save by itself. Governs R12, R15, R16, R28.

### Requirements

**Accounts**

- R1. The site's owner makes an invitation for one email address. Its address is shown once on the page, with Copy, and is good once and for a week. No mail is sent.
- R2. Opening an invitation's address shows a page that needs neither the site's code nor a sign-in. A live invitation shows the address it is for and asks for a name and a password; accepting makes the account, signs that browser in and lets it past early access. Every dead invitation (used, expired, cancelled, never made) shows the same sentence, which says to ask for another and where to sign in.
- R3. An address that already has an account gets no invitation, and the site's owner is told so. No request sets a password for an account that exists; a lost one is set again from the server's console.
- R4. The site's owner sees the invitations (address, and whether it waits, was accepted or expired) and cancels one that waits. Making another for the same address replaces the earlier one. Where invitations are made, the page says what an account costs the server.
- R5. A person with an account signs in on any browser without the site's code. The landing page and the early-access page link to the sign-in page, and a signed-in browser passes early access.
- R6. Each account has a name: one line of 1 to 40 characters, with no `@` and no control or text-direction characters. It is set at acceptance and changed in Settings, and need not be unique.
- R7. A password is 10 characters or more and at most 72 bytes. The accept page shows what is typed when asked to.
- R8. Where the site is the owner's alone (`AMBIENT_OWNER_ONLY`), only the site's owner signs in, the sign-in page stays behind the site's code, and no invitation is made or accepted.
- R38. The server's agent key answers the site's owner only. Another account's agent runs on a key of its own, kept under Agent key in Settings.

**Sharing**

- R9. A piece's owner shares it with an email address. The share is kept against the address and holds for whichever account has it, now or later. The answer never says whether an account exists. A piece is shared with at most 20 addresses, never with the owner's own.
- R10. The owner sees who a piece is shared with: of each, a hint of the address they typed, and the person's name once that person has opened the piece. The owner ends a share, and can share again afterwards. A person a piece is shared with sees none of this.
- R11. Pieces shared with a person are listed apart from their own, each with the owner's name. One not opened yet is announced in one line at sign-in and when the window comes back to the front.
- R12. A person a piece is shared with opens it with all its audio and saves it. The save replaces the one copy for everyone, keeps the name the owner gave the piece, and names the revision it started from.
- R13. Only the owner renames, deletes or shares a piece, or ends another person's share of it; a person it is shared with ends only their own (R39). The question before deleting a shared piece says how many people lose it.
- R14. An account with no name can neither share a piece nor open a shared one, and is told where to set it.
- R39. A person takes a piece that is shared with them off their own list, which ends that share.

**One copy, several people**

- R15. When someone else saved a shared piece since it was opened here, the panel names them, says there is one copy for everyone, and offers Open it, Keep mine and Save a copy.
- R16. A build with this change never opens another person's save by itself. It asks.
- R17. The name cell in the top bar marks a piece that is someone else's, or one's own and shared, and its title and info text say whose it is.
- R18. Before a piece is shared, the Share panel says that the other person can save over it and take recordings out of it, that no earlier version is kept, and that their save stores the piece's Library and Local sounds again as recordings in the owner's account, where one too long to store that way stops their save.

**Audio**

- R19. A shared piece's audio is stored in its owner's account wherever it was uploaded from. Whoever may open the piece can fetch the audio the piece names, and nothing else of the owner's.
- R20. The address of a Library sound written into a shared piece stays as it is.
- R41. A sound file uploaded through a shared piece by anyone but its owner is stored only under the name its own bytes give it.

**A copy**

- R21. A person a piece is shared with takes a copy of its last save as a piece of their own. No audio travels for it, audio the owner's account no longer has is left out and named, and the copy is an ordinary piece every build opens.

**When a share ends**

- R22. Once a share has ended, or the piece is gone, every request the former member makes for that piece is answered 403 with a field that says the share ended. It is never answered 404. Anyone who never had a share gets 404.
- R23. The page then keeps what is on the field, cuts its link to the piece, and says who no longer shares it and that Save keeps it in this person's own account. The next Save is a first save with the piece's name filled in. In the Mac app the piece's file stays linked.
- R24. The page never saves afresh by itself a piece that is someone else's.
- R25. Removing an account ends the shares against its address and the shares of its pieces.

**The piece on the field and the account**

- R26. The page remembers which account the piece on the field was opened or saved under. When another account is signed in, in this tab or another, or the link names no account, the piece is looked up in the signed-in account's lists. In neither list, the field stays as an unsaved piece and nothing about a share is said.
- R27. Accepting an invitation in a browser that is signed in as someone else ends that sign-in there, and the page says so before the form is sent.

**Older builds and the way back**

- R28. A build from before this change, in a tab or in the Mac app, behaves as today on its own pieces against the new server, never lists a shared piece, and never opens another person's save by itself: it stays on the owner's last save until its own Save is refused and its panel asks.
- R29. After the site's code is rolled back to a build from before this change, a shared piece that was on a member's field is an unsaved piece there: Save asks for a name and makes a copy the person chose. After the site goes forward again, a field that changed meanwhile is never saved over the owner's piece.
- R30. The earlier build runs on the new schema, so going back is a matter of code alone. Every migration is also reversible with data present, as a last resort whose losses `DEPLOYING.md` lists. A page with this change in front of a server without it shows no sharing controls, and with a shared piece on the field says that this server cannot save it.
- R31. The static build shows none of this. Nothing new is stored in a piece, the proxy's configuration is not changed, and no other account is let onto an account's station line.

**The Mac app**

- R32. A Mac build with this change does all of it except accepting an invitation, which is a page of the site. Its shell lets the page ask the new paths and no others, and the token never reaches the page.

**Agents and the rules of the app**

- R33. An agent does what the new controls do through `set_account_name`, `invite_person`, `share_session` and `copy_shared_session`, and through the existing session tools, each with a row in the coverage matrix whose words find it. None goes on `DIRECT_TOOLS`.
- R34. No tool answer, state, hint or station message carries another person's email address, or an invitation's address.
- R35. `get_state` says whose piece is on the field, who made a newer save, and that a share ended. Wherever its state holds words another account wrote, it says so. An agent refused because a share ended reads that nothing here was lost and that `save_session` with `copy` keeps it.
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
  - **Steps:** the page says the owner will be signed out here; the new account is made and signed in; the piece on the field is in neither of the new account's lists, so it is an unsaved piece; Save asks for a name. A second tab that still shows the owner's piece learns of the new account from the server's next answer and does the same.
  - **Covered by:** R26, R27
- F7. Back to the earlier build
  - **Trigger:** the site is rolled back while a friend has a shared piece on the field, and the friend reloads.
  - **Steps:** the earlier page finds no link it can read; the piece is unsaved; the friend works on. After the site goes forward the page finds the stored link beside a field that no longer matches it, drops the link and keeps the field as an unsaved piece; the friend opens the shared piece from the list, or saves the field as their own.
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
- AE15. **Covers R28.** Given the owner's piece at the owner's own save and a newer save of it by a member, when a build from before this change lists the owner's pieces at start, then it opens nothing, and its next Save is refused and asks.
- AE16. **Covers R26.** Given A's piece on the field in one tab, when B accepts an invitation in another tab and the first tab saves, then nothing is saved until a name is given.
- AE17. **Covers R10.** Given a signed-in person who follows a link to a shared piece's address from another site, when the owner looks at the share, then it still shows a hint and no name.
- AE18. **Covers R41.** Given a member who uploads a sound file through the piece under a name that is not its bytes' own, when the upload arrives, then it is refused and nothing is stored.
- AE19. **Covers R2.** Given a page of another site that posts a live invitation's token to the accept address in a signed-in person's browser, when the post arrives without the page's forgery token, then no account is made and that person stays signed in.
- AE20. **Covers R29.** Given a shared piece on B's field, the site rolled back, B's edits made without saving, a save by the owner, and the site gone forward, when B reloads, then the field is intact and unsaved and nothing was opened over it.
- AE21. **Covers R26.** Given a shared piece opened by B at revision 5 and saved since by B to revision 6 elsewhere, when its owner A signs in on B's browser and presses Save, then A is asked.

### Success Criteria

- A person who was never given the site's code goes from an invitation's address to a saved change in someone else's piece without anyone touching the server.
- In a run of every flow above with two accounts, no page, tool answer or state of one account contains the other's email address or an invitation's address.
- A copy of a piece with 50 MB of audio sends no audio through the proxy.
- The owner's pieces, opened by the build now in Applications and by a tab left open from before the deploy, are listed, opened and saved as today, and neither takes a friend's save without being asked.

### Scope Boundaries

- Several people in one piece at the same time is not built. Nothing here stores, names or assumes "one at a time" in a way a later line per piece would have to undo.
- No mail is sent, and no account is made without an invitation.
- No view-only kind of share, and no sharing onward by a person a piece is shared with.
- No allowance per account for disk, and the page says so.
- Considered and not built: a limit per account and hour on shares, copies and uploads through a piece. An account's own uploads and saves have none today, so one here bounds nothing. A measured cost of one account on the shared server would change this.
- Considered and not built: keeping in the owner's account the audio another person's save takes out of a piece. Without the earlier version of the piece nothing on the page reaches such audio, and the one page that still holds that version holds its audio too and uploads it again on Keep mine. Keeping the owner's last own save whole is the mechanism that would be worth it (Assumptions).
- No earlier version of a shared piece is kept on the server.
- An agent never accepts an invitation, sets or reads a password, reads an invitation's address, or lists the site's accounts.

### Deferred to Follow-Up Work

- A line per piece on which the server orders operations, so that several people edit at once. The typing of delivered station messages noted in #268's review belongs with it.
- A carried Library or Local sound staying a file when another account saves the piece. Today it goes back as a WAV take (R19's cost, in Risks).
- The Library behind the app's own controller, so that an ended share also ends reach of its files.
- A new password for an account that lost it, asked from the page. It needs the site owner's own password in the same request, so that a sign-in alone cannot take an account over.
- A confirmation on the page before an agent's share goes out.
- Changing an account's email address, and removing an account, from the page. Both stay console recipes in `DEPLOYING.md`.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **An invitation is a row that holds the SHA-256 digest of a random token, and the token travels after `#`.** The address is `/join#<token>`, the token 32 random bytes. The part after `#` reaches no server, log or link preview; the page reads it, removes it from the address bar, and sends it in POST bodies, where `token` is already filtered from the log. A digest column gives single use, expiry and cancelling without depending on `secret_key_base`, and a database dump holds nothing that opens an account. `GET /join` uses nothing up. A unique index over the address of unaccepted rows keeps one waiting invitation per address, and making one deletes the unaccepted rows for that address in the same transaction. Acceptance runs in this order:
  1. Outside any transaction: find the live row, build the user, assign the password (bcrypt is slow and the database has one write lock), validate.
  2. In one transaction: claim the row by an update that matches its id, no `accepted_at` and a future `expires_at`, and must change one row; look for a user with the address again and roll back if there is one; insert the user; set the row's `user_id`.
  3. After the commit only: end any other sign-in in this browser, reset the Rails session, start the new session, set the cookie, grant the pass.
  A refused name or password leaves the token live.
- KTD2. **An invitation only ever makes an account (R3).** No path through it changes a password, so a site owner's sign-in or device token cannot be turned into another account's password, or into the owner's own.
- KTD3. **A sign-in passes early access.** `/session/new`, `POST /session`, `GET /join` and its two POSTs are outside the gate, as `POST /device` already is. Neither join POST skips the forgery check; the page sends the token as the early-access form and `ask` do. A request whose cookie names a live `Session` passes in `EarlyAccessGate`, in `EarlyAccess.stranger?` and in the cable connection, as a device token does. Sign-in and acceptance also grant the pass, only where `EarlyAccess.required?`, since `EarlyAccess.pass` raises without a site password. Under `owner_only` none of this applies: the gate stays in front of the sign-in page and only the site owner's sessions resume (R8).
- KTD4. **A share is a `PieceShare` row.** It holds the address, normalized by `User`'s rule; the piece's id with no foreign key; the piece owner's id; `shared_at`; `ended_at`; `opened_at`; and `member_id`, the account that first opened it. A row gives access when it has no `ended_at`, its owner id equals the piece's `user_id`, its `shared_at` is not earlier than the piece's `created_at`, and the caller is its `member_id` or, while it has none, has its address. So a row never comes to mean a later piece that was given the same id, or a later account that was given the same address. The row outlives the piece so that R22 can be answered after a delete. `Arrangement` ends its shares in `before_destroy`, inside the destroy's transaction. Sharing is one transaction that reads the piece again, counts its live rows, and makes or revives the one row the unique index allows, with `shared_at` set anew and `opened_at` and `member_id` cleared. Ending a row nobody opened deletes it, so a mistyped address is not kept.
- KTD5. **One concern decides who may do what.** `PieceAccess` takes the piece's id from the path's own parameters, loads the piece, and sets the caller's role to owner or member by KTD4's rule. When access is not given and a row for that id is the caller's (bound to them, or unbound for their address), it answers R22's 403; otherwise 404. `ArrangementsController`, the shares controller, the copy and the nested audio controllers all use it; none scopes by `Current.user.arrangements` on its own. The 409's `current` is built from the loaded piece. A piece is marked opened, and its row bound to the member, only by a request that carries the page's forgery token or a device token, which a link on another site cannot send.
- KTD6. **Shared pieces answer under their own key.** `GET /arrangements` keeps `arrangements` as the caller's own rows, each gaining `shared_with` (a count), `saved_by` (KTD9) and `latest` (KTD21), and gains `shared`. A shipped build reads `arrangements` and four fields of a row, so it never meets a shared piece (R28).
- KTD7. **A shared piece's audio is asked through the piece.** `GET` and `POST /arrangements/:id/takes`, `GET /arrangements/:id/takes/:uid`, and the same three for `sound_files`, act on the piece owner's account. The list answers the uids the piece names that the owner holds; a fetch serves only a uid the saved piece names. An upload answers the same status whether or not the owner already held that uid, and changes nothing when they did. A sound file's uid is the hash of its bytes, so the server hashes what a non-owner sent and refuses any other uid, and refuses the `crc-` form there (R41). A take cannot be checked that way: one recorded has a random uid, and one made from a carried file bears that file's uid (`Take::UID`). A non-owner's take under a file's uid is taken only when the saved piece carries that file; any other take of theirs needs the random form. The owner's own page keeps today's paths.
- KTD8. **The copy is made on the server, in one transaction.** `POST /arrangements/:id/copy` reads the piece and the owner's audio rows again inside the transaction, then makes a row of the caller's from the last save and, for each take and sound file it names, a row of the caller's attached to the same stored blob. Active Storage purges a blob only with its last attachment, and both tables are unique per user and uid, so the same uid in two accounts is sound. A taken name runs the whole transaction again.
- KTD9. **Who saved is two nullable columns, answered as `{ name, you }`.** Every save writes `saved_by_id` and `saved_by_revision`, the revision that save made. `saved_by` is answered only while that revision is the piece's own, so a save by a build that does not write the columns reads as "saver unknown" and never as the earlier saver. Names are not unique and the Mac app's page knows no ids, so the server decides `you`. On a shared piece the page treats an unknown saver as another person.
- KTD10. **A link names its account, and a shared piece's link is stored where an earlier build reads none and is tied to the stored piece.** In storage a link to a shared piece has `id: null`, `revision: null` and a member `shared: { id, revision, by }`; the reader shipped today returns no link for that in a browser and a file-only link in the Mac app (R29). In memory a shared link keeps `id` and `revision` where today's code reads them, with a mark that it is shared; the null form exists in storage only, and the piece a remote station puts aside is stored with its link in the same form. Every stored link gains `account`, the opaque id of KTD12. A shared link also carries `mark`, a random value it is given each time a shared piece's content takes the field. The page writes that value into the wrapper of the stored piece (beside `savedAt`) at every write while the link is shared, and writes the piece at once when the link gets its mark. An earlier build's write of the stored piece leaves the value out. At start a shared link is kept only when the stored piece carries its mark; otherwise the link is dropped and the field stays as an unsaved piece. Own links are not checked: an earlier build reads and keeps them itself. A link with no account is resolved through the lists like a link of another account, and stamped when found. A link re-aimed from shared to own, or back, keeps its stored revision and edited mark, never the list's; with no stored revision it is read as changed elsewhere, so Save asks.
- KTD11. **"Share ended" is raised in one place in the page.** `ask` in `saved-sessions.ts` throws a `ShareEnded` error for a 403 whose body says so, whatever the request. The hook catches it where it catches a sign-out, and acts only when the refused id is the one on the field (R23). A 403 without the field stays an ordinary refusal.
- KTD12. **`User#account` grows to `{ email, name, id, invites }`, and the server says which account answered.** `id` is a keyed digest of a fixed label and the row id under a key derived from the app's secret, cut short: stable, not the address, no column, and not a signed id, which would carry the row id in clear. `invites` says whether this account may make invitations. `GET /arrangements` and the 404 of a piece carry the same `id` as `account`. The page saves afresh on a 404 only when that equals its link's account, and otherwise runs KTD10's lookup (R26). The Mac shell passes the four keys through, each by name. Whether a server shares at all is read from the presence of `shared` in `GET /arrangements`.
- KTD13. **Names.** "Invite" is taken by the landing page's list (`InviteRequest`, `/invites`), so the model is `AccountInvitation`, its paths `/invitations` and `/join`. The tools say "session" as the session tools do; what a person reads says "piece", except inside the session panels, which keep their word. A share's address travels as `email_address`, which the log filter already catches.
- KTD14. **Two new tables and four nullable columns, with no foreign key from any of them to `users` or `arrangements`.** The columns are `users.name` and, on `arrangements`, `saved_by_id`, `saved_by_revision` and `own_revision`; each is one plain `ALTER`, and the earlier build runs on them. The column migrations take earlier versions than the table migrations, so a schema rollback drops both tables before it rebuilds anything. A rebuild lowers a table's id counter to the highest surviving id; each column migration's down step reads the counter in `main.sqlite_sequence` before the rebuild and writes it back after, in the same transaction, so an id is never handed out twice. Removing a user nulls its `saved_by_id` marks with an update that runs no callbacks.
- KTD15. **The new tools live in `app/frontend/agent/tools/sharing.ts` and never carry an invitation's address.** `invite_person` makes the invitation through the host; the address goes to a page note that does not depend on the Settings menu being open, and the tool answers that it is on the screen. Its list rows carry a hint of each address, as share rows do.
- KTD16. **The Mac shell's list grows by exact patterns only.** Each new path is one anchored entry, the neighbours stay refused, and the shell copies the account's four keys by name and never an answer whole.
- KTD18. **Pruning reads its claims inside the transaction it deletes in.** `Take.prune` and `SoundFile.prune` today read which uids are named and then destroy outside any lock; with two people saving, a save that commits in between can lose audio it just named. SQLite's write transactions are immediate, so one transaction around both closes it. What a save by another person takes out of a piece is pruned as after any save (Scope Boundaries).
- KTD19. **The server's agent key answers the site's owner only (R38).** `Agent::Access` counts the server's key as available when the account is the site's owner, and otherwise says to put in a key under Agent key in Settings. Today only the owner's account can reach the key, since a signed-out turn is 401; without this every invited account would spend it.
- KTD20. **A person takes themself off a piece through the shares of that piece (R39).** `DELETE /arrangements/:id/shares/mine` ends the caller's own row. It is the only request a member may make on a piece's shares.
- KTD21. **An own row's `revision` in the list is the owner's own last save (R28).** A shipped build decides from the list row alone whether to open a newer save by itself (`look` in `use-saved-sessions.ts`), so the server decides what it sees there. `arrangements.own_revision` is set to the new revision by every save of the owner's; a save by anyone else leaves it, and sets it to the revision it started from when it is still null. `GET /arrangements` answers an own row's `revision` as `own_revision` where there is one, and the piece's true revision as `latest`. `show`, a save's answer and the 409's `current` keep the true revision, so a shipped build that saves is refused, shows its panel, and settles with the true count. A build with this change reads `latest` and asks by KTD9.

### High-Level Technical Design

Directional sketches. They show shape and order, not code to copy.

Accepting an invitation (KTD1 to KTD3):

```mermaid
sequenceDiagram
  participant O as Site owner's page
  participant S as Server
  participant B as Invited browser
  O->>S: POST /invitations { email_address }
  S-->>O: { address } shown once, or "has an account already"
  Note over O,B: the owner sends the address by their own means
  B->>S: GET /join (no token on the wire)
  S-->>B: the accept page, with its forgery token
  B->>S: POST /join/invitation { token }
  S-->>B: { email_address, signed_in_as_other } or the one sentence
  B->>S: POST /join { token, name, password }
  S->>S: build and validate the user, hash the password
  S->>S: one transaction: claim the row, look for the address again, insert
  S->>S: after the commit: end the other sign-in, new session, pass
  S-->>B: signed in, redirect to /
```

Who may do what with a piece, decided by `PieceAccess` (KTD5):

| Request | Owner | Member | Former member, or piece deleted | Anyone else |
|---|---|---|---|---|
| `GET /arrangements/:id` | 200 | 200; marks the share opened when the page or a device token sent it | 403 share ended | 404 |
| `PATCH /arrangements/:id` | 200 or 409 | 200 or 409; name kept; revision required | 403 share ended | 404 |
| `DELETE /arrangements/:id` | 204 | 403 in a sentence | 403 share ended | 404 |
| shares: list, add, end one | 200 | 403 in a sentence | 403 share ended | 404 |
| `DELETE /arrangements/:id/shares/mine` | 404 | 204 | 403 share ended | 404 |
| `POST /arrangements/:id/copy` | 201 | 201 | 403 share ended | 404 |
| nested audio: list, upload, fetch | 200 | 200; an uploaded uid checked (KTD7) | 403 share ended | 404 |

What the link on the field becomes at start, when the account changes, and when a request is refused (KTD10 to KTD12):

```mermaid
flowchart TB
  S[Start: stored link and stored piece] --> M{Shared link?}
  M -->|no| B
  M -->|yes| MM{Stored piece carries the link's mark?}
  MM -->|yes| B
  MM -->|no| MD[Drop the link. Field stays, unsaved]
  B{Signed-in account equals link.account?}
  B -->|yes| C[Use as stored]
  B -->|no, or the link names none| D{Piece id in the signed-in account's own list?}
  D -->|yes| E[Own link, stamped]
  D -->|no| F{In its shared list?}
  F -->|yes| G[Shared link, stamped]
  F -->|no| H[Drop id, revision, behind. Keep file and field. Unsaved, no sentence]
  E --> R[Stored revision and edited mark kept. With none stored, Save asks]
  G --> R
  C --> I{A request answers share ended for this id?}
  I -->|yes| J[Cut the link, keep file and field, say who, fill the name in Save]
  I -->|no| K{A 404, or a list, names another account?}
  K -->|yes| D
  K -->|no| L{Server lists no shared key at all?}
  L -->|yes| N[Keep the link, say this server cannot save it, offer Save a copy]
```

What each build does against each server:

| Build | New server | Server rolled back |
|---|---|---|
| Page with this change | everything | no sharing controls; a shared piece on the field keeps its link and cannot be saved there; Save a copy works |
| Tab left open from before | own pieces as today; never lists a shared piece; stays on the owner's last save of a shared piece until its Save is refused and its panel asks (KTD21); after another account signs in in the same browser, its Save can put its field into that account as a new piece | as today |
| Mac app now in Applications | the same as the older tab; the piece's file changes only by a save or an answer of the owner's | as today |
| Earlier page after a reload under the rollback | not applicable | reads no link for a shared piece, and the field is an unsaved piece (R29); opens by itself a member's save of an own piece made before the rollback; an invited account stays signed in, and its agent runs on the server's key |
| Page with this change after the site went forward again | a shared link whose field was written under the rollback is dropped, the field kept (R29) | not applicable |

### Assumptions

Each is a pick the owner has not confirmed. The other way is named so that a word from the owner changes one place.

- An account comes by an invitation from the site's owner. Other way: sign-up open to anyone with the site's code.
- Only the site's owner (`User#owner?`) makes invitations. Other way: any account.
- A lost password is set again from the server's console (R3). Other way: a request from the page that also needs the site owner's own password.
- Other people see a name. Other way: the email address.
- Only a piece's owner shares it. Other way: anyone it is shared with.
- One role, open and save. Other way: a view-only kind as well.
- Audio lives with the piece's owner. Other way: with whoever uploaded it.
- An ended share leaves the browser's copy with the person. Other way: the page clears the field.
- The server's agent key answers the site's owner only (R38). Other way: every account that keeps no key of its own.
- Names need not be unique. Other way: unique without regard to case.
- A person a piece is shared with does not see who else it is shared with. They do see the name of whoever saved it last, who may be another such person.
- A person can take a shared piece off their own list (R39). Other way: only the owner ends a share.
- A copy is listed, not opened.
- No earlier version of a shared piece is kept on the server: after another person's save, the owner's version is only where a page or a file of the owner's still holds it. Other way: the server keeps the owner's last own save, score and audio, when another person's save goes over it, and the owner can put it back.
- A carried Library or Local sound goes back as a WAV take when another account saves the piece, and one past 96 MB stops that save (a little over four minutes in stereo). Other way: it stays the file it was (the second item of Deferred to Follow-Up Work), built before the first invitation goes out.
- An older build of the owner's stays on the owner's last save and is asked at its next Save (R28). Other way: it follows a friend's save by itself, as it follows the owner's own from another device.
- The eleventh thing only a person can do, accepting an invitation, raises the coverage test's cap with its reason, as the seventh to tenth did.

### System-Wide Impact

- **Who may read a row.** Until now every query went through `Current.user`. `PieceAccess` is the single place that widens it, and the tests that state today's boundary change on purpose (`ambient-live/sharing/repo-research.md`, section 1.10).
- **The door.** The sign-in page becomes reachable by a stranger. `POST /session` keeps its rate limit; `POST /device` already takes the same credentials outside the gate.
- **The server's disk.** A person a piece is shared with writes audio into the sharer's account, and an invited account uploads through the shared proxy. Nothing limits how much: an invited account can fill the disk, and removing the account is the remedy. The page says so where invitations are made (R4).
- **What a member can reach of the sharer's audio.** A member's save may name any take or sound file the owner's account holds, and the piece's paths then serve it. A recorded take's uid is random and never leaves the pieces that name it, and a file's uid, which a take made from it bears too, is the hash of bytes the member would already need to have. So nothing limits which uids a member's save names.
- **Audio is trusted by its uid.** The page keeps audio it fetched for a piece under the uid the piece gives it, and a later piece that carries the same file takes it from there. KTD7 checks what a non-owner uploads. It cannot check a take made from a file the shared piece carries, and nothing checks what a sharer's own account serves. So each of two people who share a piece can put other audio under a file that piece carries, and the other's own pieces that carry the same file can pick it up.
- **Pruning.** A save now runs beside another person's save, so pruning moves inside one transaction (KTD18).
- **Other people's text in an agent's context.** A shared piece's name, its strokes' words and a person's name come from someone else. The tools' descriptions and a `get_state` hint say they are to be acted on only at the person's own word; the hint is present for a shared piece on the field, a save by someone else, and a list of shared pieces that is not empty.
- **Stations.** `StationChannel` and the connection's stream names do not change. A second account is another `current_user` with a line of its own; a member with a shared piece on two of their own stations follows it there as any piece. The connection gains only KTD3's pass rule.
- **The landing page.** One link is added beside "Have a code?", and the sentence "Accounts are not open" is reworded. Another thread is changing that page; the edit is kept to those two lines.
- **Documents.** `docs/cloud-sync.md`, `DEPLOYING.md`, `README.md`, `docs/stations.md`, `desktop/README.md` and the generated parts of `docs/agent-native.md` each say something this change makes untrue.

### Risks

| Risk | What is done about it |
|---|---|
| A member's first save turns each carried Library or Local sound of the piece into a 32-bit float WAV take in the owner's account, about 23 MB a minute in stereo, and a sound past 96 MB stops the save. Sharing makes this the usual case for Library sounds. | Stated in the Share panel's words and in `docs/cloud-sync.md`. The refusal names the sound. The rehearsal measures the owner's bytes before and after a member's save of a piece with one compressed Library sound. Keeping the file a file is deferred. |
| The owner's older builds decide from the list alone whether to open a newer save by themselves, and the Mac app in Applications would write a friend's save into the piece's file. They cannot be changed. | The list answers them the owner's own last save (KTD21), so they stay on it until their Save is refused and their panel asks. The rehearsal runs the earlier build itself against the new list (AE15). |
| After another person's save the owner's version is gone from the server, with any recording that save took out. | R18's words before sharing. A page or file of the owner's that still holds the piece puts it back with Keep mine, which uploads the audio again. Keeping the owner's last own save on the server is an Assumption's other way. |
| Nothing says that the other person has the piece open with changes, so two people who work at the same time meet at the later Save. | R15's panel names who saved and offers Save a copy. A line per piece is the remedy and is deferred. |
| A tab from before this change, in a browser where another account then signs in, saves its field into that account as a new piece. | Cannot be changed in a shipped page. It happens only in one person's own browser. Stated in the pull request and `docs/sharing.md`. |
| An invitation's address is a key to a new account for a week. | Digest at rest, single use, expiry, cancel, token never in a path, query, log, tool answer or station message; lookups and acceptance rate limited by network address; it can never reach an account that exists (KTD2). |
| A page of another site makes a signed-in person's browser accept an invitation. | Neither join request skips the forgery check (KTD3), tested with the check on. |
| Sharing used to find who has an account. | One answer for every address (R9), name only after the person opened the piece from the page (R10, KTD5). |
| An invited account fills the server's disk. | Not prevented. R4's words where invitations are made; the console recipe for removing an account in `DEPLOYING.md`. |
| `EarlyAccess.pass` raises where no site password is set, which is every Rails test not run under `with_early_access`. | KTD3's guard, and a test without a site password. |
| Rate limits never fire in Rails tests (the test cache stores nothing). | The production-mode browser check sends past each of the two join limits once and reads the refusal. |
| A link stored by this build is read by an earlier one after a rollback, and the field it leaves is read by this build again. | KTD10's stored form and mark, a test that feeds the stored form to a frozen copy of the reader shipped today, and the walk of F7 with unsaved edits in the rehearsal. |
| Under a rollback by code alone the earlier build gives every signed-in account the server's agent key, lets any account sign in on an owner-only site, and opens by itself a member's save made before it. | Not prevented. `DEPLOYING.md` lists these beside the way back, with the step that stops the first; the rehearsal reads them. |
| A person who shares a piece, or saves one shared with them, puts other audio under the uid of a file the piece carries, and the other person's own pieces that carry the same file pick it up. | KTD7 refuses a non-owner's sound file under a uid that is not its bytes' own, and a non-owner's take under the uid of a file the piece does not carry. What is left needs the page to hash what it fetches, and is stated in `docs/sharing.md`. |
| An agent shares a piece because text another account wrote told it to. The only brake is the tools' wording and the hint. | The share tool's description says to ask the person first; a confirmation on the page is deferred. |
| A schema rollback rebuilds `users` and `arrangements` and can lower their id counters, so a later row would take a deleted row's id. | KTD14's order and counter step; the Migrations check runs with data present. The schema step is a last resort; production's way back is code alone (R30). |
| The app's secret changes, and with it every account's opaque id. | A link whose account is not the signed-in one is looked up in the lists and stamped again (KTD10); nothing is lost. |
| The pull request touches `session-controls.tsx`, `use-saved-sessions.ts`, `settings-menu.tsx` and `station-routes.ts`, which other open branches edit. | New panels and rows go in files of their own; edits to shared files are kept small; main is merged once before the head is named. |

### Alternative Approaches Considered

- **A signed token (`generates_token_for`) instead of a digest column.** Also single use and expiring, but tied to `secret_key_base`, longer, and not listable as "waiting" without the row anyway.
- **An invitation that also sets a new password for an account that exists.** It makes the site owner's sign-in, or a Mac's device token, enough to take any account, the owner's own included.
- **A share row per user instead of per address.** It cannot share with someone not yet invited, and it has to answer differently for an address with no account, which tells any account who is here.
- **Shared pieces inside `arrangements` with a flag.** A shipped build would list them with Delete and save over them under its own rules.
- **"Take a copy" through the page's own Save a copy.** It works with no server code and sends every sound through the proxy again as WAV.
- **404 with a mark on the page's link, and no row kept after a delete.** It leaves the build that cannot read the mark, and any caller without a link, saving afresh.
- **Limiting the uids a member's save may name to those the piece named or the member uploaded.** It needs a record of who uploaded what and protects only audio whose uid the member cannot know (System-Wide Impact).
- **A sweep at boot that ends share rows whose piece or owner is gone.** The access rule never trusts a row alone (KTD4), so a stale row gives nothing.
- **A sign-in rate limit per address as well as per network address.** Anyone could then lock a known address out.
- **`signed_id` for the account's opaque id.** It carries the row id in clear.

### Sources

- `ambient-live/sharing/repo-research.md` in the project's shared files: the code as it stands, with lines; section 0 lists what changes the plan.
- `ambient-live/sharing/framework-docs.md`: Rails 8.1.3.1, Active Storage, `rate_limit`, SQLite migrations and Inertia as read from the installed gems.
- `ambient-live/sharing/agent-native.md`: the tools, their titles and matrix rows as tried against the finder.
- `ambient-live/sharing/spec-flow.md`: 29 flows walked against the first design, and the gaps this plan closes.
- `ambient-live/sharing/plan-security-read.md` and `ambient-live/sharing/plan-data-read.md`: a security read and a data read of this plan against the code, and what each changed.
- `ambient-live/stations/sharing-research.md`: the three levels of sharing and what each stores.
- `docs/cloud-sync.md`, `docs/stations.md`, `docs/agent-native.md`, `docs/info-view.md`, `DEPLOYING.md`.

---

## Implementation Units

| Unit | Title | Main files | Depends on |
|---|---|---|---|
| U1 | Accounts on the server: a name, an id, invitations | `app/models/user.rb`, `app/models/account_invitation.rb`, `app/controllers/account_invitations_controller.rb`, `app/controllers/accounts_controller.rb`, `app/models/agent/access.rb`, `db/migrate/` | none |
| U2 | The accept page and the door | `app/controllers/joins_controller.rb`, `app/frontend/pages/auth/join.tsx`, `app/controllers/concerns/early_access_gate.rb` | U1 |
| U3 | Shares and who may do what | `app/models/piece_share.rb`, `app/controllers/concerns/piece_access.rb`, `app/controllers/arrangements_controller.rb`, `app/controllers/piece_shares_controller.rb` | U1 |
| U4 | Audio through the piece, and the copy | `app/controllers/pieces/`, `app/models/arrangement.rb`, `app/models/take.rb`, `app/models/sound_file.rb` | U3 |
| U5 | The page's requests and its link | `app/frontend/pages/live/saved-sessions.ts`, `session-account.ts` | U3, U4 |
| U6 | The hook: shared pieces, another account, a share that ends | `app/frontend/pages/live/use-saved-sessions.ts`, `saved-sessions-contract.ts` | U5 |
| U7 | The session panels | `app/frontend/pages/live/session-controls.tsx`, `share-panel.tsx` | U6 |
| U8 | Settings: your name and invitations | `app/frontend/pages/live/settings-menu.tsx`, `use-account-name.ts`, `use-invitations.ts` | U1, U5 |
| U9 | Agent tools, routes and rows | `app/frontend/agent/tools/sharing.ts`, `tools/session.ts`, `station-routes.ts`, `coverage.ts` | U6, U7, U8 |
| U10 | The Mac app's shell | `desktop/account.mjs`, `desktop/test/account.test.mjs` | U3 to U8 |
| U11 | Two accounts in two browsers, the way back, and the documents | shared-folder scripts, `docs/` | U1 to U10 |

### U1. Accounts on the server: a name, an id, invitations

- **Goal:** an account has a name and an opaque id, the site's owner can make, list and cancel invitations, and the server's agent key answers that owner only.
- **Requirements:** R1, R3, R4, R6, R8, R25, R38; KTD1, KTD2, KTD12, KTD13, KTD14, KTD19
- **Dependencies:** none
- **Files:** `db/migrate/*_add_name_to_users.rb` (new), `db/migrate/*_create_account_invitations.rb` (new), `db/schema.rb`, `app/models/user.rb`, `app/models/account_invitation.rb` (new), `app/models/agent/access.rb`, `app/controllers/accounts_controller.rb` (new), `app/controllers/account_invitations_controller.rb` (new), `config/routes.rb`, `test/models/user_test.rb`, `test/models/account_invitation_test.rb` (new), `test/models/agent/access_test.rb` (new), `test/controllers/accounts_controller_test.rb` (new), `test/controllers/account_invitations_controller_test.rb` (new), `test/controllers/agent/turns_controller_test.rb`, `test/controllers/sessions_controller_test.rb`, `test/controllers/live_controller_test.rb`, `test/controllers/devices_controller_test.rb`, `test/fixtures/users.yml`
- **Approach:**
  1. Migration versions follow KTD14: the two column migrations (this unit's `users.name`, U3's columns on `arrangements`) are numbered before the two table migrations (this unit's `account_invitations`, U3's `piece_shares`). The column migration's down step keeps the table's id counter.
  2. `users.name` is a nullable string. `User` validates it by R6 when present, normalizes it by squishing, and requires it only where the caller says so (acceptance).
  3. `User#account` answers the four keys of KTD12. `User#public_id` is the keyed digest KTD12 describes.
  4. `account_invitations` is created whole in `create_table`: `email_address`, `token_digest` with a unique index, `expires_at`, `accepted_at`, `user_id` as a plain integer, and a unique index on `email_address` where `accepted_at` is null. `AccountInvitation.make(email_address)` refuses an address that has an account (R3), and otherwise, in one transaction, deletes the unaccepted rows for that address and every expired unaccepted row, stores the digest and answers the row with its token in memory only. `AccountInvitation.live(token)` finds an unaccepted, unexpired row by digest.
  5. `AccountInvitation#accept(name:, password:)` runs KTD1's three steps up to the commit and answers the user or the errors. An address that got an account since the invitation was made is answered as a dead invitation.
  6. `resources :account_invitations, path: "invitations", only: %i[ index create destroy ]`, an `AccountEndpoint` for the site's owner only, refused in a sentence for anyone else and under `owner_only`. `create` answers the row's summary and `address`, built from the request's own base URL. `index` rows carry `id`, `email_address`, `state`, `expires_at` and, once accepted, the account's name.
  7. `resource :account, only: :update` takes `name` and answers `{ account }`, following `Agent::KeysController`.
  8. `Agent::Access` answers the server's key for the site's owner only (KTD19).
  9. Removing a user nulls its invitation's `user_id`. What else a removal clears lands in U3, with the columns it clears.
- **Patterns to follow:** `app/controllers/agent/keys_controller.rb` and `app/models/agent/key.rb` for a field saved to the account with a sentence per refusal; `desktop_builds_controller.rb` for an owner-only refusal in words; `Authentication#credentials` for text-only params.
- **Test scenarios:**
  - A name of 41 characters, one with `@`, one with a line break, one with a right-to-left override character and a blank one are each refused in a sentence; 40 characters with surrounding spaces is kept squished.
  - `account` answers exactly `email`, `name`, `id` and `invites`; `invites` is true only for `User.owner`.
  - `public_id` is the same on every call, differs between two users, and contains neither a part of the address nor the row id.
  - Making an invitation stores no token: no column of the row contains it, and `live` finds the row by it.
  - A second invitation for the same address leaves one waiting row, and the first token finds nothing. An expired unaccepted row for another address is gone afterwards.
  - Making an invitation for an address that has an account is refused in a sentence and makes no row.
  - An expired row, an accepted row and an unknown token each find nothing.
  - Accepting makes a user with the address and name, marks the row, and a second acceptance with the same token makes nothing.
  - Two acceptances run against one row end with one user.
  - Accepting an invitation whose address got an account meanwhile makes nothing, and that account's password and sessions are as before.
  - A refused name or password makes no user and leaves the token live: 9 characters, 73 bytes, a number, one with a NUL.
  - An account that is not the site's owner is refused on all three invitation actions, and signed out is 401.
  - Under `with_owner_only`, making an invitation is refused in a sentence.
  - `PATCH /account` with a device token changes the name; with a stale forgery token it is refused as other account endpoints are.
  - An account that is not the site's owner and keeps no key is told to put one in under Agent key; the site's owner is served by the server's key as today; an account with its own key is served by it.
- **Verification:** the new and changed Rails tests pass, and the Migrations row of the Verification Contract passes for this unit's two migrations.

### U2. The accept page and the door

- **Goal:** an invited person gets from the invitation's address to a signed-in instrument, and anyone with an account can sign in on a browser that never had the site's code.
- **Requirements:** R2, R5, R7, R8, R27; KTD1, KTD3
- **Dependencies:** U1
- **Files:** `app/controllers/joins_controller.rb` (new), `app/frontend/pages/auth/join.tsx` (new), `app/controllers/sessions_controller.rb`, `app/controllers/concerns/authentication.rb`, `app/controllers/concerns/early_access_gate.rb`, `app/models/early_access.rb`, `app/channels/application_cable/connection.rb`, `app/frontend/pages/auth/early-access.tsx`, `app/frontend/pages/welcome/show.tsx`, `app/frontend/pages/welcome/copy.ts`, `config/routes.rb`, `test/controllers/joins_controller_test.rb` (new), `test/controllers/sessions_controller_test.rb`, `test/controllers/early_accesses_controller_test.rb`, `test/channels/application_cable/connection_test.rb`, `app/frontend/test/join-page.test.tsx` (new), `app/frontend/test/welcome-page.test.tsx`
- **Approach:**
  1. `JoinsController`: `show` renders the Inertia page for any browser, outside the gate and the sign-in; `lookup` (`POST /join/invitation`) answers `{ email_address, signed_in_as_other }` or the one sentence; `create` (`POST /join`) accepts and then runs KTD1's third step, with the pass under KTD3's guard, and redirects to `/`. Both POSTs keep the forgery check and are rate limited by network address, each limit named. Under `owner_only` all three answer the dead-invitation sentence.
  2. The page reads `location.hash`, replaces the address bar's entry without it, and looks the invitation up, sending the forgery token as the early-access form does. It shows the address to sign in with, a name field, a password field with a Show switch, and R27's line when `signed_in_as_other`. With nothing after `#`, as after a reload, it asks nothing of the server and shows a sentence of its own: this address carries no invitation, open it again exactly as it was sent, and where to sign in. It mounts no agent host.
  3. `SessionsController` allows `new` and `create` without early access, and grants the pass on success under the guard. Under `owner_only` both stay behind the gate, and a session that is not the site owner's does not resume and reads a sentence (R8).
  4. The gate, `EarlyAccess.stranger?` and the cable connection let a live cookie session pass. `LOCKED` gains where to sign in.
  5. The landing page and the early-access page gain one link to `/session/new`; `copy.ts`'s sentence on accounts is reworded so it stays true.
- **Patterns to follow:** `early_accesses_controller.rb` and `app/frontend/pages/auth/early-access.tsx` for a signed-out card page, its forgery token and its errors through Inertia; the helper at `test/controllers/agent/keys_controller_test.rb:269-274` for a test with the forgery check on. `devices_controller.rb` is the pattern for an action outside the gate only: its skipped forgery check is not copied.
- **Test scenarios:**
  - `GET /join` answers 200 under `with_early_access` with no pass and no sign-in, and for an old user agent.
  - A lookup with a live token answers the address; with a used, expired, cancelled or unknown token, and with none, it answers the same sentence and status.
  - Accepting signs the browser in, sets the pass cookie under `with_early_access`, and sets none and raises nothing without a site password.
  - Accepting while signed in as another user destroys that session, and nothing of the earlier Rails session carries over.
  - Covers AE19. With the forgery check on, a lookup and an acceptance without the token are refused; the acceptance makes no user, leaves the invitation live and leaves a signed-in person signed in.
  - Covers AE12. The page shows one sentence for a used and for a never-made invitation.
  - `GET /session/new` and a correct `POST /session` work under `with_early_access` with no pass; a wrong password is still refused and grants no pass.
  - Covers AE14. A browser with a live session cookie and a pass made from an earlier site password gets the instrument at `/`, a 200 from `GET /arrangements`, and a cable connection.
  - A browser with neither pass nor session still gets the landing page at `/` and `LOCKED` on a fetch.
  - Under `with_owner_only`: the sign-in page is behind the gate, a session of another account reads the sentence on a fetch, the site owner's resumes, and `POST /join` makes no user.
  - The page removes the fragment from the address bar before it sends anything.
  - The page opened with nothing after `#` sends no request and shows the sentence that says to open the address again as it was sent.
- **Verification:** the Rails and page tests pass, and the existing early-access tests that state "signing in is behind it too" are rewritten to state the new rule.

### U3. Shares and who may do what

- **Goal:** the owner of a piece can share it and end the share, a member can open and save it and take it off their list, and every other caller gets the answer the access table gives.
- **Requirements:** R9, R10, R11, R12, R13, R14, R22, R25, R26, R28, R39; KTD4, KTD5, KTD6, KTD9, KTD12, KTD14, KTD20, KTD21
- **Dependencies:** U1
- **Files:** `db/migrate/*_add_saved_by_to_arrangements.rb` (new), `db/migrate/*_create_piece_shares.rb` (new), `db/schema.rb`, `app/models/piece_share.rb` (new), `app/models/arrangement.rb`, `app/models/user.rb`, `app/controllers/concerns/piece_access.rb` (new), `app/controllers/arrangements_controller.rb`, `app/controllers/piece_shares_controller.rb` (new), `config/routes.rb`, `test/models/piece_share_test.rb` (new), `test/models/arrangement_test.rb`, `test/models/user_test.rb`, `test/controllers/arrangements_controller_test.rb`, `test/controllers/piece_shares_controller_test.rb` (new), `test/controllers/devices_controller_test.rb`, `test/integration/shared_piece_test.rb` (new)
- **Approach:**
  1. `arrangements` gains `saved_by_id` (a plain integer by `add_column`, never `add_reference`), `saved_by_revision` and `own_revision`, in one column migration numbered as U1 says. `piece_shares` is created as KTD4 describes, unique on piece and address, indexed by address and by `member_id`.
  2. `PieceShare.share(piece, email_address)` is KTD4's transaction; where the unique index refuses a second writer, it reads the row that won. `end!` sets `ended_at`, or deletes a row nobody opened.
  3. `Arrangement.shared_with(user)` lists the pieces KTD4's rule gives that user; `before_destroy` ends the piece's shares. `User` ends, when destroyed, the shares bound to it and those against its address, and nulls its `saved_by_id` marks without callbacks; when its address changes, it ends the unopened shares against the old one.
  4. `PieceAccess` as KTD5 describes, with `require_owner` answering a member in a sentence.
  5. `index` answers both keys of KTD6 and `account` (KTD12). An own row is today's four keys, with `revision` by KTD21, plus `shared_with`, `saved_by` and `latest`. A shared row carries `id`, `name`, `updated_at`, `revision` (the true one), `by`, `saved_by` and `opened`. The 404 of a piece carries `account` beside its sentence.
  6. `show` by a member marks the share opened and binds it under KTD5's condition. `update` by a member drops `name` from what was sent and requires an Integer `revision`; every caller's save writes KTD9's two columns and keeps KTD21's. The 409's `current` comes from the loaded piece and carries `saved_by`. `destroy` that meets a save made since it loaded the piece reads the piece again and deletes it, instead of failing.
  7. `PieceSharesController` (`/arrangements/:arrangement_id/shares`): `index`, `create` and `destroy` are the owner's only, and `destroy` finds the share among the loaded piece's own. `mine` (`DELETE …/shares/mine`) is the member's (KTD20). A row answers `id`, `hint`, `since`, `opened` and, once opened, `name`. `create` answers the same sentence and status for every well-formed address and refuses the owner's own address, a twenty-first share and a sharer with no name.
  8. R14: a member with no name is refused on `show`, `update` and `copy` in a sentence that names Settings, with a status the page does not read as an ended share.
- **Patterns to follow:** the comment voice and `summaries` scope of `app/models/arrangement.rb`; `AccountEndpoint#render_error`; `test/controllers/takes_controller_test.rb:135-146` for two accounts in one test.
- **Test scenarios:**
  - `index` for an account with one own piece and one shared with it lists each under its own key, the own row's keys are today's four plus `shared_with`, `saved_by` and `latest`, and `account` is the caller's id.
  - After the owner's own save from a second browser the own row lists `saved_by` with `you: true`; after a member's save it lists the member's name.
  - Covers AE15. After a member's save the owner's own row answers `revision` as the owner's last save and `latest` as the piece's, and `show` and a refused save's `current` answer the piece's. After the owner's next save both are the same again. A piece never saved since the columns came answers its one revision as both, and a member's first save of it leaves `revision` where it was.
  - Destroying a member who made a piece's last save leaves that piece with no `saved_by` and its revision as it was.
  - Covers AE1. Sharing with an address that has an account and with one that has none answers the same body and status, and both rows show a hint and no name.
  - After the member's first `show` with the forgery token header, the owner's share row carries the member's name. Covers AE17. After a `show` without it and without a device token, the row still shows a hint and no name.
  - Once a member opened a share, a later account with the same address reaches nothing through it.
  - Covers AE2. A member's `PATCH` with another `name` saves the score, keeps the name and counts the revision.
  - Covers AE3. A member's `PATCH` with no `revision` is refused and changes nothing; the owner's still goes in as it always did.
  - A member's stale `PATCH` answers 409 with `current.saved_by` naming the owner and `you: false`; the owner's own stale save from a second browser answers `you: true`.
  - A save that writes no `saved_by_revision`, as an earlier build's would, leaves `saved_by` out of the next answer.
  - A member's `DELETE` of the piece, share list, share and end of another's share are refused 403 in a sentence without the ended field.
  - A member's `DELETE …/shares/mine` ends their share: the piece leaves their shared list and their next `show` is 403 with the ended field. The owner's is 404.
  - After the share ends, and after the owner deletes the piece, the former member's `show`, `PATCH` and `DELETE` answer 403 with the ended field; a third account gets 404 on each; the owner's own deleted piece is still 404 for the owner, with `account` in the body.
  - A piece later given a deleted piece's id is not reachable through the deleted piece's share row.
  - Sharing again after an end makes the piece reachable again through the same row, with `opened` false. Ending a share nobody opened leaves no row.
  - Two shares of one piece with one address at once leave one row and both answer the one sentence; a share made while the twentieth is being made is refused.
  - A live row whose owner id differs from the piece's `user_id` gives no access.
  - Destroying the owner ends the shares of their pieces; destroying a member ends the shares bound to them and against their address, and a new user with the address reaches nothing. Changing a user's address ends the unopened shares against the old one.
  - The owner's own address, a twenty-first address, a malformed address and a sharer without a name are each refused in a sentence.
  - A delete that loaded the piece before a member's save still deletes it.
  - A device token reaches a shared piece as a cookie session does.
- **Verification:** the integration test runs the whole of F2 to F4 with `sign_in_as` twice, the tests that stated the old boundary pass in their rewritten form, and the Migrations row passes for this unit's two migrations.

### U4. Audio through the piece, and the copy

- **Goal:** a member's page can list, upload and fetch a shared piece's audio in the owner's account, two people's saves never prune audio either just named, and anyone who may open a piece can take a copy without audio moving.
- **Requirements:** R19, R20, R21, R22, R41; KTD5, KTD7, KTD8, KTD18
- **Dependencies:** U3
- **Files:** `app/controllers/pieces/takes_controller.rb` (new), `app/controllers/pieces/sound_files_controller.rb` (new), `app/controllers/pieces/copies_controller.rb` (new), `app/models/arrangement.rb`, `app/models/take.rb`, `app/models/sound_file.rb`, `config/routes.rb`, `test/controllers/pieces/takes_controller_test.rb` (new), `test/controllers/pieces/sound_files_controller_test.rb` (new), `test/controllers/pieces/copies_controller_test.rb` (new), `test/models/arrangement_test.rb`, `test/models/take_test.rb`, `test/models/sound_file_test.rb`
- **Approach:**
  1. The three audio actions per kind, nested under the piece and loaded through `PieceAccess`, act on `@arrangement.user`'s rows. `index` answers the uids the saved piece names that the owner holds. `show` serves only a uid the saved piece names, through `send_audio`. `create` stores under the owner with the same limits and refusals as today's controllers, answers one status whether or not the owner held the uid, and for an upload from anyone but the owner applies KTD7's two checks.
  2. `Take.prune` and `SoundFile.prune` read and delete in one transaction (KTD18).
  3. `Arrangement#copy_for(user)` is KTD8's transaction: it builds the caller's row from `score`, `made`, `takes` and `files`, attaches each named audio row's blob to a row of the caller's unless the caller already holds that uid, drops entries whose audio the owner no longer holds or whose blob is gone by the time it is attached, and picks the name: the piece's, then counted, cut to fit 80 characters.
  4. `POST /arrangements/:id/copy` answers the new row's summary and `left_out`, the names of the sounds dropped.
- **Patterns to follow:** `app/controllers/takes_controller.rb` and `sound_files_controller.rb` line for line, so that the nested ones differ only in whose rows they act on and in KTD7's checks; `soundFileUid` in `app/frontend/pages/live/session-audio-files.ts` for the uid the server must derive.
- **Test scenarios:**
  - A member uploads a take through the piece: the row belongs to the owner, and the owner fetches it on today's path.
  - A member lists the piece's takes and gets only uids the piece names.
  - Covers AE13. A member's fetch of a uid that only another piece of the owner names is 404.
  - A member's save that names the take just uploaded passes the piece's validation.
  - Covers AE18. A member's sound file under a uid that is not its bytes' hash, and one under a `crc-` uid, are refused and store nothing; under its own hash it is stored. The owner's upload through today's path takes a `crc-` uid as it always did.
  - A member's upload of a uid the owner already holds, and of one they do not, answer the same status, and the first changes no stored byte.
  - Covers AE4. With the share ended, each of the six audio requests and the copy answer 403 with the ended field.
  - A member's take under a 32-digit uid or a `crc-` uid whose file the saved piece does not carry is refused and stores nothing; under the uid of a file the piece carries, with and without a count after it, and under a random uid, it is stored. The owner's upload on today's path takes every form as it always did.
  - A save that commits between a prune's read and its delete loses no audio it names.
  - A copy by a member has the same score, lists and audio uids; no blob is added; destroying the owner's piece and pruning leaves the member's audio fetchable.
  - A copy by the owner of their own piece reuses the rows they hold.
  - Two copies in a row are named with the next two counts; a name of 80 characters still yields a valid counted name.
  - Covers AE11. A copy of a piece naming a take the owner no longer holds succeeds without it and lists it in `left_out`.
  - A copy whose last insert fails leaves no new audio row in the caller's account.
  - A 97 MB take through the piece is refused as today's upload is.
- **Verification:** the new controller and model tests pass, and today's `takes` and `sound_files` controller tests pass unchanged.

### U5. The page's requests and its link

- **Goal:** the page can ask everything U1, U3 and U4 answer, tell an ended share from any other refusal, learn which account answered, and store a link that names its account and is safe for an earlier build to read.
- **Requirements:** R22, R24, R26, R29, R30, R39; KTD6, KTD10, KTD11, KTD12
- **Dependencies:** U3, U4
- **Files:** `app/frontend/pages/live/saved-sessions.ts`, `app/frontend/pages/live/session-account.ts`, `app/frontend/pages/live/arrangement-storage.ts`, `app/frontend/station/station.ts`, `app/frontend/pages/live/saved-sessions.test.ts`, `app/frontend/pages/live/session-link.test.ts` (new), `app/frontend/pages/live/arrangement-storage.test.ts`, `app/frontend/station/station.test.ts`, `app/frontend/agent/testing.ts`
- **Approach:**
  1. `Account` becomes the four keys of KTD12; both places that keep only the email keep all four, and an answer without the new keys reads as no name, no id and no invitations.
  2. `SavedSummary` gains optional `savedBy` and `sharedWith`, and its `revision` is read from the row's `latest` where the row has one (KTD21). A new `SharedSummary` adds `by` and `opened`. `SessionServer.list()` answers `{ own, shared, account }`, with `shared` null when the server sent no such key and `account` null when it sent none.
  3. `ask` throws `ShareEnded`, carrying the server's sentence, for a 403 whose body says so, and `ServerError` for every other 403. The error it throws for a 404 carries the body's `account`.
  4. `SessionServer` gains `forPiece(id)`: the same audio and save calls aimed at KTD7's nested paths, so `keepTakes`, `keepSoundFiles`, `fetchTakes` and `fetchSoundFiles` work unchanged on either. It also gains `shares`, `share`, `endShare`, `leave` and `copy`.
  5. `SessionLink` gains `account: string | null`, `shared: { by } | null` and `mark: string | null`. In memory a shared link keeps `id` and `revision` where today's code reads them. One serializer writes KTD10's stored form, moving `id` and `revision` into `shared` for a shared link; `storeSessionLink` and the put-aside piece of `station/station.ts` both write through it, and `sessionLinkOf` reads it back. A link is valid with a file, an id or a `shared` member.
  6. `storeArrangement` takes the link's mark and writes it into the wrapper beside `savedAt`; a reader beside `readStoredArrangement` answers the mark the stored piece carries.
  7. The in-memory account of `agent/testing.ts` gains a second person: a piece of theirs, a share that can end between two calls, a save by them, an address that has an account, and a switch of which account answers.
- **Execution note:** write the test that feeds the new stored form to a frozen copy of today's `sessionLinkOf` before changing the reader.
- **Patterns to follow:** `SessionConflict` for an error class the hook switches on; the null answer of `soundFiles()` for "a server from before this".
- **Test scenarios:**
  - A stored shared link read by the frozen earlier reader gives null without a file, and a file-only link with one. A put-aside piece's shared link read by it gives null.
  - A shared link written and read back has its `id` and `revision` where an own link's are, and the stored text has both null at the top.
  - A link stored before this change reads with `account`, `shared` and `mark` null, and is written back with them.
  - A piece stored with a mark reads back with it; the same piece stored by a frozen copy of today's `storeArrangement` carries none; today's `readStoredArrangement` reads a marked piece as it reads any.
  - An own row with `latest` reads its revision from it, and one without reads `revision`.
  - A 403 with the ended field throws `ShareEnded`; the gate's 403, the shell's own 403 and a member's refused delete throw `ServerError`.
  - A 404 whose body names an account throws an error that carries it; one without names none.
  - `list()` against an answer without `shared` gives `shared: null`; with an empty list gives `[]`.
  - `forPiece(7).takes()` asks `/arrangements/7/takes`, and the plain server still asks `/takes`.
  - An account answer of `{ email }` alone reads with the three new keys empty.
- **Verification:** `npm run check` and the four test files pass; the existing saved-session tests pass with only their `list()` reads changed.

### U6. The hook: shared pieces, another account, a share that ends

- **Goal:** `useSavedSessions` opens, saves, looks at and settles a shared piece through the piece's own paths, re-aims the link when the account changes in this tab or another, and handles an ended share once.
- **Requirements:** R11, R12, R15, R16, R22, R23, R24, R26, R29, R30, R39; KTD9, KTD10, KTD11, KTD12
- **Dependencies:** U5
- **Files:** `app/frontend/pages/live/use-saved-sessions.ts`, `app/frontend/pages/live/use-arrangement.ts`, `app/frontend/pages/live/saved-sessions-contract.ts`, `app/frontend/pages/live/index.tsx`, `app/frontend/test/saved-sessions.test.tsx`, `app/frontend/test/shared-sessions.test.tsx` (new)
- **Approach:**
  1. The hook picks its server per piece: `forPiece(id)` when the link has `shared`, the plain one otherwise. `push`, `open`, `pull`, `settle` and `pushAfterFile` take it from one helper.
  2. `open` takes an own or a shared summary and links accordingly. `save` on a shared link sends the piece's name as it is and never falls back to a first save on a 404 (R24). `copy` of a shared piece saves to the caller's own account under the piece's name where the account has none of that name, and under the next counted name where it has, by the rule of U4's `copy_for`; a name the server answers as taken is counted on once more.
  3. A link gets a new mark each time a shared piece's content takes the field (open, pull, re-aim), and `use-arrangement.ts` writes the stored piece at once then and with the mark at every later write (KTD10). At start, before any request, a shared link whose mark the stored piece does not carry is dropped, as the first branch of the flowchart shows.
  4. `look` finds the piece in `own` or `shared` by the link's kind. A newer save whose `savedBy.you` is not true is never opened by itself on a shared piece: it sets `newer` with the saver's name, or with none when the saver is unknown (R16). Missing from `shared` is handled as an ended share; `shared: null` sets a state that says this server cannot save the piece and leaves the link.
  5. One handler for `ShareEnded`, reached from `asking`: when the refused id is the link's, it drops `shared`, `id`, `revision` and `behind`, keeps `file`, `name` and the field, marks the piece edited, and sets `ended: { by, name }` for the panels. Otherwise the error is shown as any refusal.
  6. One resolver for the account: whenever the signed-in account's id, a `list()` answer's `account` or a 404's `account` differs from the link's, or the link names none, the link is resolved by the flowchart before any pull, look or save goes on. A 404 on an own link is saved afresh, as today, only when its `account` equals the link's.
  7. The contract gains `shared`, `ended`, `unopened` (shared pieces not opened yet), `whose` (null or the owner's name), `shares(id)`, `share`, `endShare`, `leaveShared` and `copyShared`. `leaveShared` of the piece on the field cuts the link as an ended share does, without the sentence about who ended it.
  8. On a station in control mode everything new is behind `requireOwnPiece` as the rest is.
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
  - Covers AE16. A's own piece on the field, and the next `list()` or a 404 names B's account: nothing is saved afresh, the link is resolved in B's lists, and Save asks for a name.
  - Covers AE21. A shared link of B's stored at revision 5, re-aimed as A's own while the piece is at 6: Save sends 5, is refused and asks, and the list's revision is never taken. A re-aimed link with no stored revision asks too.
  - A link with no account, as stored before this change, is found in the signed-in account's own list, stamped, and keeps its stored revision and edited mark.
  - Covers AE20. At start, a shared link beside a stored piece that carries no mark, or another, is dropped: the field is intact and unsaved, and no request for the shared piece is made.
  - A shared link is still that shared link after a restart straight after an open, after one of the app's own amendments was stored, and with unsaved edits, which read as edited.
  - The owner's Save a copy from the panel about a member's save, and a member's Save a copy with a piece of that name already in their account, each make a piece under the next counted name.
  - Covers AE9. At start, a newer save by another person with nothing changed here sets `newer` and opens nothing, read from the own row's `latest` and `saved_by`; so does one whose saver is unknown on a shared piece; a newer save of the person's own still opens by itself.
  - Covers AE10. After the other person's save went over this one, `newer` names them and carries no "loses nothing" mark.
  - A server answering no `shared` key with a shared piece on the field keeps the link and reports that it cannot be saved there.
  - `unopened` lists a shared piece until it is opened once.
  - `leaveShared` takes a row off the list, and for the piece on the field leaves the field as an unsaved piece.
  - On a remote, `share`, `copyShared`, `leaveShared` and opening a shared piece throw the session sentence.
- **Verification:** both test files pass, and the existing saved-session tests' counts stay the same but for the rewritten `list()` reads.

### U7. The session panels

- **Goal:** a person can share a piece and end a share, see and open what was shared with them, take a copy, take a piece off their list, and read the right words when someone else saved or a share ended.
- **Requirements:** R10, R11, R13, R15, R17, R18, R21, R23, R37, R39
- **Dependencies:** U6
- **Files:** `app/frontend/pages/live/session-controls.tsx`, `app/frontend/pages/live/share-panel.tsx` (new), `app/frontend/pages/live/shared-rows.tsx` (new), `app/frontend/pages/live/shared-note.tsx` (new), `app/frontend/pages/live/index.tsx`, `app/frontend/pages/live/station-words.ts`, `app/frontend/test/saved-sessions.test.tsx`, `app/frontend/test/share-panel.test.tsx` (new)
- **Approach:**
  1. Each own row of the Open panel gains Share, which opens `SharePanel` in the panel's place: R18's lines, an address field, the people it is shared with (hint, or name once opened), End beside each, and the server's one sentence after sharing. While the account has no name, R14's sentence, naming Your name in Settings, stands in the address field's place.
  2. Below the own rows, "Shared with you": name, whose, when and by whom last saved, Open, Copy and Remove. Remove asks first and says the piece stays with its owner. After Copy the panel notes the name the copy was given and the sounds left out of it. No Delete, no rename. The list is absent when the server sent none.
  3. The Save panel on a shared link shows the name as text and offers Save and Save a copy; the copy needs no typed name (U6 step 2).
  4. `NewerPanel` takes the other person's words when `newer.savedBy` is not the person themself: who saved, or "someone else" when unknown, that there is one copy for everyone, Open it, Keep mine, Save a copy.
  5. The name cell's label stays the piece's name. A shared piece adds a mark that does not shrink, beside the edited dot, and the cell's title and info text say whose piece it is, or that one's own is shared (R17). The delete question of a shared piece gives the number of people.
  6. With a shared link, every sentence of `session-controls.tsx` that says where the piece on the field is saved (`place`, `stateTitle`, `stateInfo`, `saveInfo`, the New panel's and the Save panel's) names the owner's piece in place of "your account", and the Save cell's info text says that the save replaces the one copy for everyone.
  7. `ended` shows R23's sentence in the line under the top bar and opens the Save panel with the piece's name filled in.
  8. R11's line is one of the top bar's notes, built as `LinkOfferNote` is: it says who shared which piece, or how many pieces, has a Show cell that opens the Open panel and a close cell, and stays until one of them is pressed or the piece is opened. A piece it was shown for is not announced again in that page.
  9. Every new control carries `infoProps`, with texts that follow its state.
- **Patterns to follow:** `SavedRow`, `OpenPanel` and `PanelActions` in `session-controls.tsx` for rows, questions and busy states; `account-key-field.tsx` for a one-row form; `docs/info-view.md` for the texts.
- **Test scenarios:**
  - Sharing with an address shows the server's sentence and a row with the hint; End removes the row after its question.
  - A row whose person has opened the piece shows their name and not the hint.
  - Shared with you shows Open, Copy and Remove and no Delete; Remove takes the row off after its question; the static build and a signed-out page show no list and no Share.
  - The Save panel on a shared piece has no editable name and no "Rename and save".
  - The newer panel for another person's save names them and offers three answers; for an unknown saver it says "someone else"; for the person's own save it reads as today.
  - Deleting a piece shared with two people asks with "2 people".
  - With a shared piece on the field, the Save cell's and the name cell's info texts name the owner and never say "your account"; with a name longer than the cell holds the mark is still shown.
  - The shared note names one piece and its owner, counts two, opens the Open panel on Show and goes on close, and is not shown again for the same piece.
  - The Share panel of an account without a name shows where to set it and no address field.
  - Copy of a piece with one sound left out notes the copy's name and that sound.
  - `undescribedControls` is empty for the Share panel with and without people, for Shared with you, for the member's Save panel, for the other-person newer panel and for the shared note.
  - A page whose server sent no `shared` key shows no Share on any row.
- **Verification:** the component tests pass and the two-row top has gained no row at any width the existing layout tests cover.

### U8. Settings: your name and invitations

- **Goal:** every account sets its name in Settings, and the site's owner makes, sees and cancels invitations there, with the address shown once.
- **Requirements:** R1, R3, R4, R6, R8, R34, R37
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
  - Making one for an address that has an account shows the server's sentence, no note and no new row.
  - `undescribedControls` is empty for Settings with both sections shown.
- **Verification:** the Settings tests pass, including the info-view assertion for the new states.

### U9. Agent tools, routes and rows

- **Goal:** an agent can do and read everything the new controls do and show, and is never handed an address or an invitation.
- **Requirements:** R33, R34, R35, R36, R39; KTD13, KTD15
- **Dependencies:** U6, U7, U8
- **Files:** `app/frontend/agent/tools/sharing.ts` (new), `app/frontend/agent/tools/sharing.test.ts` (new), `app/frontend/agent/tools/index.ts`, `app/frontend/agent/tools/session.ts`, `app/frontend/agent/tools/session.test.ts`, `app/frontend/agent/tools/finding.ts`, `app/frontend/agent/host.ts`, `app/frontend/agent/testing.ts`, `app/frontend/agent/station-routes.ts`, `app/frontend/pages/live/station-words.ts`, `app/frontend/agent/coverage.ts`, `app/frontend/agent/coverage.test.ts`, `app/frontend/agent/tools/soundcloud.test.ts`, `app/frontend/pages/live/index.tsx`, `docs/agent-native.md`
- **Approach:**
  1. Four tools in area `session`, with the titles tried in `ambient-live/sharing/agent-native.md`, section 7: `set_account_name`; `invite_person` (make, list, cancel; its answer says the address is on the screen); `share_session` (share, end with `shared: false`, list who; on a piece shared with the caller, `shared: false` takes it off their list); `copy_shared_session`. `share_session` and `invite_person` are `consequential` and say to ask the person first.
  2. `list_saved_sessions` answers a second list; `open_session` takes a shared piece; `save_session` refuses a `name` without `copy` on someone else's piece; `sync_session` and `settle_newer_save` name who saved; `delete_saved_session` refuses someone else's piece in a sentence that names `share_session`.
  3. `get_state`'s session gains `accountName`, `whose`, `newerInAccount.savedBy`, `ended`, and the hint System-Wide Impact describes.
  4. A share row reaches a tool as `{ shareId, name | null, hint, opened }`, and an invitation row as `{ invitationId, hint, state }`. The hint is the only part of an address any answer holds, and only the sharer's and the site owner's own tools see it.
  5. Routes: the two account tools `here`; the two piece tools `refuse('session')`, with "shared" added to that sentence in `station-routes.ts` and `station-words.ts`.
  6. Rows in `coverage.ts` as in the dossier's table, corrected to where U7 and U8 put each control, with one more row each for Remove on Shared with you and for the shared note's Show. Accepting an invitation is a person-only row, and the cap and the pinned count move to eleven with its reason.
  7. `SAME_AS` in `finding.ts` gains "unshare" and "collaborate".
  8. The generated parts of `docs/agent-native.md` are rewritten, and a short hand-written section says what an agent may do with a shared piece.
- **Patterns to follow:** `app/frontend/agent/tools/stations.ts` for a tool file added beside the session tools; `requireAccount` and `asked` in `tools/session.ts`.
- **Test scenarios:**
  - A sets a name, shares a piece, and the answer holds no address; listing who holds a hint and no name until the other person opened it.
  - `invite_person` answers that the address is on the screen, its list holds hints and no address, and no answer, state or hint in the run contains the token.
  - B's `list_saved_sessions` holds the shared piece under its own list with the owner's name; `open_session` opens it; `get_state` says whose it is.
  - `get_state` carries the hint with a shared piece on the field, with a newer save by someone else, and with a shared list that is not empty, and carries none for an account that has only its own pieces.
  - `save_session` with a `name` and no `copy` on someone else's piece is refused in a sentence; with `copy` it saves a piece of B's own.
  - After a save by A, B's `sync_session` names A, and `settle_newer_save` with `mine` asks first through its description and then saves.
  - After the share ends, B's `save_session` reads R35's sentence, the field is unchanged, and `get_state` says the share ended.
  - B's `share_session` with `shared: false` on a piece shared with B takes it off B's list; with an address it is refused as the owner's alone.
  - A gate's 403 is passed on as the gate's sentence, not as an ended share.
  - On a remote, `share_session` and `copy_shared_session` refuse in the session sentence with and without the main station; `set_account_name` runs.
  - The suite's own nets pass: every tool with the edges of its arguments, a route and a row for every tool, a tool found by every row, titles of at most 50 characters.
- **Verification:** `npx vitest run app/frontend/agent` passes after one run with `UPDATE_DOCS=1`, and the summary line of `docs/agent-native.md` matches the new counts.

### U10. The Mac app's shell

- **Goal:** a Mac build with this change shares, lists, opens, saves and copies shared pieces and sets names and invitations, and the build now in Applications is untouched.
- **Requirements:** R28, R32, R39; KTD12, KTD16
- **Dependencies:** U3, U4, U5, U6, U7, U8
- **Files:** `desktop/account.mjs`, `desktop/test/account.test.mjs`, `desktop/test/desktop.test.mjs`, `app/frontend/pages/live/session-account.ts`, `desktop/README.md`
- **Approach:**
  1. `ALLOWED` gains one anchored entry per new method and path: the shares of a piece, one share, `shares/mine`, the copy, the six nested audio paths, `PATCH /account`, and the three invitation actions. Ids are digits, uids keep today's pattern.
  2. The shell keeps and tells the account's four keys where it kept the email, copying each by name from `/device` answers; a stored `account.json` from before reads with the new keys empty until the next look.
  3. `desktopSessionServer` and the two Settings hooks use the shell's request, so no new IPC is added.
- **Patterns to follow:** the allow list's own test, "asks for nothing but the saved sessions, their takes and their audio files", extended in place.
- **Test scenarios:**
  - Each new method and path reaches the stand-in server with the token; each with a query string, a trailing segment or a non-digit id is refused by the shell and asks the server nothing.
  - `GET /invitations/1`, `POST /join`, `GET /session`, `PATCH /arrangements/1/shares/2` and `DELETE /arrangements/1/shares/yours` are refused.
  - The account told to the page has the four keys and no other, with a `/device` answer that carries a fifth; the token is in none of them.
  - A 403 with the ended field from the server reaches the page with its body intact.
  - The real app against the stand-in opens a shared piece, saves it, and after the share ends keeps its file link and stops asking the account for it.
- **Verification:** `npm run standalone` then `npm run desktop:test` pass, with the Electron run under `xvfb-run`.

### U11. Two accounts in two browsers, the way back, and the documents

- **Goal:** every flow is run by two accounts in separate browser contexts against the app in production mode, both ways back are walked with data present, and the documents say what is true.
- **Requirements:** R28, R29, R30, R31, and the Success Criteria; every Acceptance Example a browser can show
- **Dependencies:** U1 to U10
- **Files:** `docs/sharing.md` (new), `docs/cloud-sync.md`, `docs/stations.md`, `DEPLOYING.md`, `README.md`, and, outside the repository, `ambient-live/sharing/rehearse-sharing.mjs`, `ambient-live/sharing/check-migrations.rb` and `ambient-live/sharing/README.md` in the project's shared files
- **Approach:**
  1. One script, built on `ambient-live/stations/lib.mjs` and `local-server.mjs`, with two browser contexts and a production-mode server under an early-access password. It runs F1 to F6, collects every tool answer and `get_state` of both contexts, and searches them for the other account's address and the invitation's token.
  2. The same script: an unknown address answered like a known one; the site's password changed under a signed-in invited browser; both people pressing Keep mine; a share ended between the audio requests and the save; a copy of a piece whose take is gone; B accepting an invitation in a second tab of A's browser while the first holds A's piece (AE16); one request past each of the two join limits.
  3. It measures the owner's stored bytes before and after a member's first save of a piece with one compressed Library sound, and the bytes sent for a copy. It also has a member save a piece that carries a sound too long to store as a take, and reads the refusal and that the field is unchanged.
  4. The way back by code alone, F7: with a shared piece on B's field, the server is restarted over the same database on the build this branch is based on (the stations branch until #268 has merged, then `main`); B reloads, edits without saving, and the owner saves the piece from another context; the server goes forward and B reloads (AE20). Under the rolled-back build the script also signs in as the other account, deletes a piece, saves a piece of the owner's own, and reads, as the invited account, which key its agent would run on. The earlier build and an untouched tab of it are also run against the new server: on their own pieces, and on a piece of the owner's that a member saved meanwhile, where the tab opens nothing and its Save asks (AE15).
  5. The way back by code and schema: `check-migrations.rb` fills a scratch database through the app's own models with a deleted highest-id piece and user, a piece last saved by a member, a live and an ended share, a waiting and an accepted invitation, a copy that shares a blob, and an upload no piece names. It rolls the four migrations back and forward and reads, each way, row counts and highest ids, `PRAGMA foreign_key_check`, `PRAGMA integrity_check`, that no id counter went down, and that no attachment lacks its blob.
  6. `docs/sharing.md` is the reader's guide: what an account, an invitation and a share are, the access table, what a build does against each server, what was never tried. `DEPLOYING.md` gains what a second account costs; the console recipes for removing an account, changing its address and setting a lost password; and the two ways back. Code alone is production's; for as long as the earlier build runs, accounts made by invitation stay signed in, their agents run on the server's key unless that key is taken out of the server's environment, any account signs in on an owner-only site, and a member's save made before the rollback is opened by the owner's pages by themselves. Code and schema is a last resort, with its order (a backup of the database first, a quiet moment, the schema step run from the new image, the code step straight after) and its losses (every share, every waiting invitation, every name, who saved, and which save was the owner's own).
- **Test expectation:** none in the repository's own suites. The scripts' counts and numbers go in the pull request.
- **Verification:** both scripts pass whole on the head named for the rehearsal, and the focus-mode, saved-session and stations headless checks in the shared folder pass with their counts unchanged.

---

## Verification Contract

| What | How | Applies to |
|---|---|---|
| Types | `npm run check` | U5 to U10 |
| Page and tools | `npx vitest run`, and after U9 one run of `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts`, then a plain run | U2, U5 to U9 |
| Rails | `npx vite build` once, then `RAILS_ENV=test bin/rails db:test:prepare test` on Ruby 3.3.6 | U1 to U4 |
| Migrations | `bin/rails db:migrate`, then `db:rollback` once for each new migration, then `db:migrate`: `db/schema.rb` unchanged at the end. Then `ambient-live/sharing/check-migrations.rb`, which does the same with data present | U1, U3, U11 |
| Ruby style and security | `bin/rubocop`, `bin/brakeman --no-pager -q` | U1 to U4 |
| Mac app | `npm run standalone`, then `xvfb-run -a npm test` in `desktop/` | U10 |
| Static build | `npm run standalone` builds, and its page shows no Share, no Shared with you, no name and no invitations | U7, U8 |
| Two accounts | `ambient-live/sharing/rehearse-sharing.mjs` against a production-mode server | U11 |
| Older checks | the stations, focus-mode and saved-session headless checks in the shared folder, counts unchanged | U6, U7 |
| Rehearsal | the head named in the thread, run by the deploy rehearsal as an upgrade from the live build and back, with U11's two scripts. Its report says which way back was run, and for code and schema, in which order | before merge |

GitHub Actions starts no jobs on this repository, so every row is run locally and its result is written in the pull request.

---

## Definition of Done

- Every requirement from R1 to R41 is met, or is listed in the pull request as not met with the reason. (No R40: it was taken out in review.)
- Every row of the Verification Contract has been run on the head named for the rehearsal, and U11's measured numbers are in the pull request.
- The pull request says what an older build in a tab and the Mac app in Applications do against the new server, what each way back does with the new tables, columns, the accounts made by invitation and a piece a member saved meanwhile, what a second account costs the server, and what was never tried with two real people or on a real phone.
- Each Assumption is listed in the pull request with its other way, for the owner to confirm or change.
- The pull request is a draft, based on the stations branch until #268 has merged and on `main` after, and stays unmerged until the rehearsal has reported on its named head.
- No code from an approach that was tried and dropped remains in the diff.
- `docs/sharing.md` exists, and `docs/agent-native.md` is regenerated.
