# Sharing a piece with another person

The site's owner makes an invitation for one email address and sends its address on by their own means. The invited person opens it, sets a name and a password, and has an account. The owner of a piece shares it with an email address. The person with that address finds the piece under **Shared with you**, and can take a copy of it or open it and save it.

There is **one copy**. Nothing is merged and no earlier version is kept: when two people save, the later one is asked which stays, and is told who saved. When a share ends, what the other person's browser holds stays theirs, and they can no longer open the piece.

Several people in one piece at the same moment is not built. Nothing here stores or assumes "one at a time" in a way a later line per piece would have to undo (see [Later](#later)).

## The words

| Word | What it is |
|---|---|
| **account** | One person's sign-in: an email address, a password, a name, and the pieces and audio saved under it. |
| **the site's owner** | The account named by `OWNER_EMAIL`. It alone makes invitations, and the server's agent key is its alone. |
| **invitation** | A row for one email address, and an address (`/join#…`) that makes that account once, within a week. |
| **name** | What other people are shown of an account: one line of 1 to 40 characters. Never the email address. |
| **owner** (of a piece) | The account the piece is saved in. Only the owner shares, renames and deletes it. |
| **share** | A row that says a piece is shared with an email address. |
| **a person a piece is shared with** | Whichever account has that address. In the code, a **member**. |
| **Shared with you** | The list of other people's pieces an account may open, apart from its own. |

"Invite" was taken by the landing page's list of addresses (`InviteRequest`, `/invites`), so the model is `AccountInvitation` and its paths are `/invitations` and `/join`. The session panels and the agent's tools say "session", as they did; everything else a person reads says "piece".

## What a person sees

**In Settings.** Signed in, there is **Your name**, with Save. The site's owner also has **Invitations**: an address and Invite. The invitation's own address then shows once, in a note in the top bar with Copy, and nowhere after that; the list under the field says who each invitation is for and whether it waits (until when), was accepted (by what name) or expired, with Cancel on one that waits. A line there says what an account costs the server.

**The accept page** (`/join#…`) says who invited and for which address, asks for a name and a password, and opens the app signed in. A used, cancelled, expired or never-made invitation is told so in a sentence, and nothing else is said of it.

**Open** lists the account's own pieces as before, each now with a **Share** cell. Share opens a panel in the list's place:

- what sharing gives away, always, before anything is shared: the other person can open the piece, save over it and take recordings out of it; there is one copy and no earlier version is kept; their save stores its Library and Local sounds again as recordings in the sharer's account, and a sound too long to store that way stops their save;
- a field for an email address, and what the server answered, which is one sentence for every address;
- who it is shared with: a hint of the address until that person has opened it, then their name and since when, each with End, which asks first.

Deleting a piece that is shared asks with the number of people who lose it.

Under the account's own pieces stands **Shared with you**: each piece with who shares it, when it was saved and by whom, and whether it was opened yet, with **Open**, **Copy** (a piece of one's own, named in a line under the row, with any sounds that were left out) and **Remove** (which asks first, and ends that share). No Delete. A piece someone shared that has not been opened is said once in the top bar's notes ("Morgan shared “Dusk” with you"), with Show. The note waits while the session's own line is up beside it, a refusal or a share that ended, since the top bar has room for one of the two.

**With someone else's piece on the field** a mark stands beside its name, as it does beside an own piece that is shared. Save replaces the one copy for everyone and says so; the Save panel shows the name as text, which only the owner changes, and offers **Save a copy**. New says the piece stays saved as theirs.

**When someone else saved it since it was opened here**, a save is refused and a panel names them, says there is one copy for everyone and that theirs went over the one this started from, and offers **Open it**, **Keep mine** and **Save a copy**. The panel is where it is said: no line in the top bar repeats it.

**When the share has ended**, a line under the top bar says who no longer shares which piece, the field stays as it is, and Save opens with the name ready to keep it in the account's own.

**A save that a sound stops** names the sound: "“Long sound” could not be stored. It comes to 121 MB as a recording, and the account takes none over 96 MB." A recording past the server's limit is refused on the page and not sent.

On a remote (`docs/stations.md`) the session controls are off, so none of this shows there: pieces are shared and opened on the main station.

## Who may do what

One concern decides, `PieceAccess` (`app/controllers/concerns/piece_access.rb`). Every controller that names a piece in its path uses it, and none looks a piece up in `Current.user.arrangements` by itself.

| Request | Owner | A person it is shared with | After the share ended, or the piece is gone | Anyone else |
|---|---|---|---|---|
| `GET /arrangements/:id` | 200 | 200, and marks the share opened when the page or a device token sent it | 403, share ended | 404 |
| `PATCH /arrangements/:id` | 200 or 409 | 200 or 409; the name sent is ignored; a revision is required; marks the share opened, as `GET` does | 403, share ended | 404 |
| `DELETE /arrangements/:id` | 204 | 403 in a sentence | 403, share ended | 404 |
| shares: list, add, end one | 200 | 403 in a sentence | 403, share ended | 404 |
| `DELETE /arrangements/:id/shares/mine` | 404 | 204 | 403, share ended | 404 |
| `POST /arrangements/:id/copy` | 201 | 201 | 403, share ended | 404 |
| audio through the piece: list, upload, fetch | 200 | 200; an uploaded audio file is checked by its hash, and an uploaded take is stored only under a UUID (422 otherwise) | 403, share ended | 404 |

- **403 with `share: "ended"`, never 404.** A page that is answered 404 for the piece on its field saves it again as a new piece of its own: right for a piece one deleted oneself on another machine, wrong for someone else's. So a share row outlives its piece, and every request a former member makes for that piece is told the share ended. That holds for a share that was ended, made again and ended again before the person opened it again: the row stays with the account that opened it while that account has the address. A share no account ever opened leaves no row, and the account with its address is answered 404. The page then keeps the field, cuts its link, and says who no longer shares the piece. A 404 also says which account answered (`account`), and the page saves afresh only when that is the account its link was made under.
- **A share is against an address, and the answer is the same for every address**, with or without an account, so sharing cannot be used to find out who has one. The owner sees a hint of the address they typed (`r…@example.com`) and, once that person has opened or saved the piece from the app, their name. A link to a shared piece followed from another site does not count as opening it.
- **A row gives access only while it stands**: it has not ended, its owner is still the piece's owner, it was made after the piece was, and the caller is the account that first opened it or, while nobody has, has its address. So a row never comes to mean a later piece that was given the same id, or a later account that was given the same address. A share that ended and is made again counts as not opened: the person is told of the piece again, and the owner sees the hint until they open or save it. It stays with the account that opened it before while that account still has the address; otherwise it is for whichever account has the address.
- **An account with no name** can neither share a piece nor open a shared one, and is told where to set it (Your name, in Settings).
- **20 addresses a piece at most**, never the owner's own.

## One copy, several people

- Every save writes who made it (`saved_by_id`, `saved_by_revision`) and, when it is the owner's, which save it was (`own_revision`). The server answers who saved as `{ name, you }`: names are not unique and the Mac app's page knows no ids, so the server says whether it was the account that asks. A save whose account has since been removed is answered `{ name: null, you: false }`, so the owner's page asks about it as about anyone else's. `saved_by` is null only for a save that did not say who made it, which is an earlier build's and so the owner's.
- **A build with this change never opens another person's save by itself.** Where one's own save from another machine is opened unasked when nothing here would be lost, another person's is asked about: the panel names them, says there is one copy for everyone, and offers **Open it**, **Keep mine** and **Save a copy**.
- **A build from before this change** decides from the list alone whether to open a newer save, and cannot be changed. So in the list of one's own pieces `revision` is the owner's own last save, and the true count is `latest`. An older tab, and the Mac app in Applications, stay on the owner's last save until their own Save is refused (409) and their panel asks. That panel goes again the next time the window comes to the front: the build reads the list, finds no revision above the one it holds, and takes the clash as settled. The piece stays marked as changed, the panel comes back at the next Save, and nothing is lost meanwhile; in the Mac app with the piece on a file, each such look sends the piece once more and is refused once more. Holding the panel would take the server remembering the refusal, which is not built.
- **A save from a build that does not know a word of a stroke's paint** (its chords, the pass it stays on, the way it is played: `docs/stroke-ways.md`) plays the stroke as written and writes the piece without that word, for everyone the piece is shared with: there is one copy.
- A person a piece is shared with **cannot rename it**: the name their page sends is ignored and the answer carries the owner's. Their save **must say which save it started from**, so a page that lost count is asked instead of trusted.

## Audio

A shared piece's audio lives in its owner's account, wherever it was uploaded from. A person the piece is shared with asks for it through the piece: `GET` and `POST /arrangements/:id/takes`, `GET /arrangements/:id/takes/:uid`, and the same three under `sound_files`. The owner's own page keeps `/takes` and `/sound_files`.

- A fetch serves only audio the saved piece names. A take that only another piece of the same owner names is a 404.
- An audio file sent by anyone but the owner is stored only under the hash of its own bytes; any other name for it is refused.
- A take sent by anyone but the owner is stored only under a UUID. A sound that came with a piece as an audio file is kept in the browser as a take under that file's id; before such a take goes up through someone else's piece the page gives it a UUID, saves the piece with that, and knows the take by it from then on. Where the piece already lists the take under the file's id, its owner put it there, and nothing is sent.
- **A copy sends no audio.** `POST /arrangements/:id/copy` makes a piece of the caller's own from the last save and gives the caller's account a row of its own on each file the owner's account keeps. A file stays for as long as either row does. Audio the owner's account no longer has is left out and named in the answer.
- **What a save by another person costs the owner.** A Library or Local sound travels with a piece as the file it was. Opened in another account and saved from there, it goes back as a recording under an id of its own: 32-bit float WAV, about 23 MB a minute in stereo, in the owner's account. One past 96 MB (a little over four minutes in stereo) stops that save: the page refuses it before it is sent, in a sentence that names the sound and says how large it comes to. The Share panel says so before a piece is shared. Keeping the file a file is in [Later](#later).
- The address of a Library sound written into a piece stays as it is. The Library's files are served by address to anyone who has one, so a share that ends does not end reach of those.

## Accounts and the door

- `POST /invitations` (the site's owner only) answers the invitation's address once. The token after the `#` is 32 random bytes; the server keeps its SHA-256 digest, so nothing in the database opens an account. The part after `#` reaches no server, log or link preview: the accept page reads it, takes it out of the address bar, and posts it.
- An invitation only ever makes an account. An address that has one gets none, and no request sets a password for an account that exists: a lost one is set from the server's console (`DEPLOYING.md`).
- The accept page (`/join`) and the sign-in page are outside the early-access gate. A signed-in browser passes it, so an invited person never needs the site's password, and a change of that password does not lock them out. Accepting, and signing in, also give the browser the gate's own pass, which is what lets it through a build from before this change (see the way back in `DEPLOYING.md`). Both of the accept page's requests keep the forgery check, and each is limited to 10 in 3 minutes from one network address.
- Accepting an invitation in a browser that is signed in as someone else ends that sign-in there, and the page says so first.
- With `AMBIENT_OWNER_ONLY=true` only the site's owner signs in, the sign-in page stays behind the site's password, and no invitation is made or accepted. The Mac app's sign-in at `/device` is refused for any other account (403, with the sentence). A Mac app that was signed in to another account before is answered 403, not 401, so it keeps its sign-in for when the site is opened again.
- **The server's agent key answers the site's owner only.** An invited account's agent runs on a key of its own, kept under Agent key in Settings, or not at all.
- **Nothing limits what an account stores.** An invited account can fill the server's disk, and a person a piece is shared with writes audio into the sharer's account. Settings says so where invitations are made. Removing the account is the remedy (`DEPLOYING.md`).

## The piece on the field and the account

The page's link to the piece on its field now says which account it was opened or saved under (an id made from the row's id under a key of the server's, not the address). When another account is signed in, in this tab or another, the piece is looked up in that account's lists: found among its own it is linked as its own, found under Shared with you as shared, and found in neither it stays on the field as an unsaved piece, with nothing said of a share.

A link to someone else's piece is stored in a form a build from before this change reads as no link, and is tied to the stored piece by a mark. After a rollback the earlier page finds an unsaved piece. After the site goes forward again, a field the earlier page wrote no longer carries the mark, so the link is dropped and the field is never saved over the owner's piece. The other way round holds too: a link to a piece of the account's own beside a stored piece that carries a mark is dropped at the next start, because that piece is someone else's, and the stored piece is written again at once whenever the link gives up its mark.

## What each build does against each server

| Build | Server with this change | Server rolled back to before it |
|---|---|---|
| Page with this change | everything | no sharing controls; a shared piece on the field keeps its link and cannot be saved there; Save a copy works |
| Tab left open from before | its own pieces as before; never lists a shared piece; stays on the owner's last save of a shared piece until its Save is refused and its panel asks | as before |
| Mac app from before | the same as the older tab; a piece's file changes only by a save or an answer of the owner's | as before |
| Earlier page, loaded under the rollback | not applicable | reads no link for a shared piece, so the field is an unsaved piece; opens by itself a member's save of an own piece made before the rollback; an invited account stays signed in where its browser holds the gate's pass, signs in afresh only past the site's password, and its agent runs on the server's key |
| Page with this change, after the site went forward again | a shared link whose field was written under the rollback is dropped, and the field kept | not applicable |

One thing a shipped page cannot be taught: a tab from before this change, in a browser where another account then signs in, saves its field into that account as a new piece. It happens only in one person's own browser.

The static build has no server and shows none of this. Nothing new is stored in a piece, the proxy's configuration is unchanged, and no other account is let onto an account's station line (`docs/stations.md`): a second account is another line of its own.

## In the Mac app

A Mac build with this change does all of it except accepting an invitation, which is a page of the site. Its shell lets the page ask the new paths and no others (`desktop/account.mjs`, one anchored entry each), tells the page the account's four keys (`email`, `name`, `id`, `invites`) and never an answer whole, and the token never reaches the page. When a share ends the piece's file stays linked. `desktop/README.md` has the list.

## An agent

An agent does what the controls do, with four tools of its own and the session tools it had. `docs/agent-native.md` has the rows and a section of its own, "A shared piece: what an agent may do".

| Tool | What it does |
|---|---|
| `set_account_name` | Reads the name other people are shown, and gives the account another. |
| `invite_person` | Lists, makes and cancels invitations, for the site's owner alone. It asks the person first. The screen holds one invitation's address at a time: while its note is up, it makes none for another address, until the person has copied the address or put the note away. |
| `share_session` | Lists who a session is shared with, shares it with an address, ends a share; on someone else's piece it takes the piece off the account's own list. It asks the person first. |
| `copy_shared_session` | Makes a session of the account's own from one that is shared with it, as it was last saved. |

- `list_saved_sessions` has the pieces shared with the account under `sharedWithYou`, apart from its own. `open_session` and `save_session` take one as they take the account's own; a save keeps the name its owner gave it, so a name without `copy` is refused, and `delete_saved_session` refuses someone else's piece.
- `get_state` says whose piece is on the field (`session.whose`), who saved it since (`session.newerInAccount.savedBy`) and that a share of it ended (`session.ended`). For a session of the account's own on the field that is shared it says with how many (`session.saved.sharedWithCount`), and a hint says a save replaces the copy the others open. The hints point at these keys and never repeat a person's or a piece's name. An account that has only its own pieces, none shared, has none of these keys.
- **No answer, state or hint holds another person's address.** A person is a hint, the first character and the domain (`p…@example.com`), and a name once they have opened the piece. An invitation's address ends in the token that opens it, so it goes to the note on the screen and to no tool: the agent says the note is there, and copying and sending it are the person's.
- A shared piece's name, what is in it and another person's name are someone else's words. A hint in `get_state` says so while any of it is in the state, and the descriptions say to act on them only at the person's own word.
- When a share ends, `save_session` is refused in a sentence that says nothing was lost, and with `copy` and a name it keeps the piece as a session of the person's own.
- On a station in control mode `share_session` and `copy_shared_session` are refused in the sentence the other session tools are refused in (`station-routes.ts`); the name and the invitations are the account's, and run there.

None of the four is in the short list every model is handed (`DIRECT_TOOLS`): `find_tools` finds them by the words a person has for it: "share this piece with", "stop sharing", "unshare", "collaborate", "invite a friend", "change my name". No key was added.

## What is trusted, and what is exposed

- **A person a piece is shared with can save over it and take recordings out of it.** No earlier version is kept on the server. A page or a file of the owner's that still holds the piece puts it back with Keep mine, which uploads the audio again.
- **A person a piece is shared with is trusted with the piece's audio ids.** Their save may name any take or audio file the owner's account holds, and the piece's paths then serve it. A recorded take's id is random and never leaves the pieces that name it, and a file's id is the hash of bytes one would already need to have, so nothing more is checked.
- **Audio is trusted by its id.** A page keeps audio it fetched for a piece under the id the piece gives it. An audio file sent by a non-owner is checked against its hash. A take cannot be checked against what it was made from, so one sent by a non-owner is stored only under a random id (a UUID): under the id of an audio file, which anyone who has the file can tell and which the owner's pages take for that file's audio in every piece that carries it, it is refused (422), the same whether or not the owner's account has a take there. The page gives a take it kept from a carried file a random id before it sends it through someone else's piece. Audio the owner's account already has cannot be changed, and a take put there under a random id plays only in the pieces that name it.
- **Whoever opens someone else's piece trusts its owner the same way, and that is not closed.** An owner's own uploads go by every form of id, so their account can hold any audio under an audio file's id. A person who opens a piece that names it keeps that audio in their browser under that id, where a piece of their own that carries the file as a Local sound or from a session file then finds it; a copy puts the owner's row into the copier's account under the same id. A Library sound the page lists stays the Library's. This was read from the code and has no test. Closing it would take keeping what came through someone else's piece apart from the browser's own audio.
- **Other people's text reaches an agent.** A shared piece's name and a person's name come from someone else. The tools' descriptions and a hint in `get_state` say to act on them only at the person's own word. A confirmation on the page before an agent's share goes out is not built.
- **An invitation's address is a key to a new account for a week.** Digest at rest, single use, expiry, cancel, never in a path, query, log, tool answer or station message; it can never reach an account that exists.

## On the server

- Two tables, `account_invitations` and `piece_shares`, and four nullable columns: `users.name`, and `saved_by_id`, `saved_by_revision` and `own_revision` on `arrangements`. No foreign key leads from any of them to `users` or `arrangements`, so a build from before this change runs on the schema as it stands.
- Removing a user ends the shares against its address and the shares of its pieces, and takes its mark off the pieces it saved last without counting their revisions up.
- Pruning of audio no piece names any more reads what is named inside the transaction it deletes in, since one person's save now runs beside another's.
- The two ways back, their order and what each loses, are in `DEPLOYING.md` under "Sharing: other accounts, and the way back".

## Where the code is

| What | Where |
|---|---|
| Invitations and the accept page | `app/models/account_invitation.rb`, `app/controllers/account_invitations_controller.rb`, `app/controllers/joins_controller.rb`, `app/frontend/pages/auth/join.tsx` |
| The name, the account's id | `app/models/user.rb`, `app/controllers/accounts_controller.rb` |
| Shares and who may do what | `app/models/piece_share.rb`, `app/controllers/concerns/piece_access.rb`, `app/controllers/piece_shares_controller.rb`, `app/controllers/arrangements_controller.rb` |
| Audio through the piece, the copy | `app/controllers/pieces/`, `Arrangement#copy_for` |
| The page's requests and its link | `app/frontend/pages/live/saved-sessions.ts`, `session-link.ts`, `arrangement-storage.ts` |
| The hook | `app/frontend/pages/live/use-saved-sessions.ts`, `use-piece-shares.ts`, `saved-sessions-contract.ts` |
| The panels | `share-panel.tsx`, `shared-rows.tsx`, `shared-note.tsx`, `saved-by-other-panel.tsx`, `share-ended.tsx`, `session-panel-parts.tsx`, `session-controls.tsx` |
| Settings: Your name, Invitations | `use-account-name.ts`, `use-invitations.ts`, `account-name-field.tsx`, `invitation-rows.tsx`, `invitation-note.tsx` |
| The agent's tools | `app/frontend/agent/tools/sharing.ts`, `tools/session.ts`, `station-routes.ts`, `coverage.ts` |
| The Mac shell | `desktop/account.mjs` |

## Later

- **A line per piece** on which the server orders operations, so that several people edit at once. `StationChannel` passes messages between the pages of one account and orders nothing; a piece's line would be a channel of its own, and the page already tells "following a piece" from "having no engine".
- A carried Library or Local sound staying the file it was when another account saves the piece.
- The server keeping the owner's last own save, score and audio, when another person's save goes over it.
- The Library behind the app's own controller, so that an ended share also ends reach of its files.
- A new password for an account that lost it, asked from the page.
- Changing an account's address, and removing an account, from the page.

## What has been checked, and what has not

Checked, all on one machine, in headless Chromium, against the app run locally in production mode (a TLS end, Thruster, Puma). The scripts are kept with the project's files under `sharing/`, not in the repository; its `README.md` says how to run them.

- **Two accounts in two browsers** (`rehearse-sharing.mjs`, 169 checks, all passing), pressing the controls a person presses:
  - **An account by invitation:** the address shown once, the token after the `#` in no request, the accept page with no site password, a short password refused, a used and a never-made invitation told the same sentence, an address that has an account given none, and one request too many on each of the accept page's two limits.
  - **Sharing:** the same sentence for an address with an account and one without, hints and no address in the panel or in anything the other person is sent, the note in the top bar (which adds no row), the piece under Shared with you with Open, Copy and Remove and no Delete, a followed link not counting as opening, the name shown once the piece was opened.
  - **Saving in turn:** the other person's save lands on the one copy under the owner's name for it; a name sent is ignored; a save with no count is refused; the owner's page starts under the newer save and asks; the panel names who saved and offers Open it, Keep mine and Save a copy; each keeps theirs in turn.
  - **Audio:** a 20 second stereo sound of 0.30 MB compressed cost the owner's account 7.06 MB as a recording after the other person's first save (23 times the file), kept there under an id of its own that the saved piece names, and their next save sent no audio; a 330 second stereo sound (4.90 MB compressed) stopped the save on the page, with nothing sent and the field unchanged; a take only another piece names is a 404 by every road; an audio file under a name that is not its hash is refused; a take sent under an audio file's id is refused the same whether or not the owner has that file, and nothing is stored.
  - **A copy:** one request with no body, no file stored again, a row of the copier's own on each file, the next free name, a sound the owner's account no longer has left out and named.
  - **A share that ends:** under unsaved changes (nothing saved, the field kept, the line that says who, Save ready with the name), between a save's audio requests and its last, by the other person leaving, and by the owner deleting the piece; every later request answered 403 with the ended mark and never 404.
  - **One browser, two accounts:** an invitation accepted where the owner is signed in says so first; a tab of the owner's left open there is refused every save until it is loaded again, and then is the new account's page with an unsaved piece.
  - **The way back by code and forward again**, over the same database and files with every browser keeping its storage and its sign-in: what the build before does with a shared piece on a field, with the lists, with the other person's save of an own piece, with the sign-in page and the site's password, and with the server's agent key; and after going forward, that every share stands, that a field written under the earlier build is never saved over the owner's piece, and that a tab and a freshly started page of the build before open nothing by themselves over the owner's own save.
  - **The agent's tools**, called in the two pages: the name read and changed, an invitation made (its address on the screen and in no answer) and cancelled, a piece shared, listed apart, copied, opened, saved over, its rename and its delete refused, the share ended under unsaved changes with the sentence that says nothing was lost, the piece kept with a copy, and a piece taken off one's own list.
  - **The site's password changed** under a signed-in invited browser: it still saves and loads.
  - **The console's three recipes** on the invited account: an address changed, a lost password set, the account removed.
  - **Leaks:** every tool answer, state and page text kept during the run (about 300 answers and states, and 29 pages) holds no other person's address and no invitation's token, and the server's log holds no token.
- **The way back by schema** (`script/check-sharing-migrations.rb`, 86 checks): whatever came after the four migrations stepped back first, then the four rolled back one at a time and forward again over a database filled through the app's own models, with nothing else moved and no id handed out twice.
- **The Mac app** (`desktop/test/desktop.test.mjs`, six tests in the real Electron app against a stand-in server, passing with the rest of the Mac app's tests, one of which is skipped as on main): a shared piece listed under Open from account and opened with its recording, saved over from the revision it was opened at with its owner's name kept, put on a file with Save As and then written to file and piece by one Save, a share that ends at a save (the file written, the piece untouched, the link keeping the file and losing the account's piece), and after a restart the piece on its file alone with nothing asked of the shared piece. The shell's list of allowed paths is tested apart (`desktop/test/account.test.mjs`): every new path is passed on, five paths beside them are refused, and a server's answer that a share ended arrives as it was sent. Not driven in the window: audio files and uploads into a shared piece, a copy, Remove, sharing and ending a share of an own piece, the other person's newer save, Your name, Invitations and the note.

Not checked:

- Nothing was listened to, and no two real people were involved: every person is a browser context on one machine.
- No real phone or tablet. The panels were pressed at one window size (1,440 by 900) and looked at in pictures there and at 1,100, 820 and 390 wide, in one theme; focus mode and the other theme were not looked at with them. At 1,440 wide the note that a piece was shared has room for a few letters of its sentence beside Show and ×, as the top bar's notes do; the whole sentence is its title and in the info view.
- The Mac app in Applications against a server with this change was not run: the script stands in for it with a page of the build before, started afresh against the newer server.
- No turn of the agent was asked of a model: the tools were called in the page as an agent's call arrives, and whose key a turn would run on was read.
- The proxy the live site shares was not in the chain: Thruster and Puma were. A recording of up to 96 MB through it is as large as an upload could already be.
- A sign-in at the sign-in page as another account, in a browser with a tab left open, is covered by the hook's tests and not by the script, which made its second account by invitation.
- Mail: none is sent, so nothing of an address being reachable is known.
