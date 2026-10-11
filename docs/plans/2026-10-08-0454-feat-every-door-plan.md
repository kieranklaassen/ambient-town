---
title: An Every Account at the Door - Plan
type: feat
date: 2026-10-08
topic: every-door
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-brainstorm
execution: code
---

# An Every Account at the Door - Plan

## Goal Capsule

- **Objective:** A stranger who comes to ambient.town to play gets in by having an Every account, and one who has none gets one in a single step on the landing page. Every counts the accounts Ambient Town brought it, and the site's owner can read who came in.
- **Means:** An email field on the landing page makes a free Every account through Every's products API, tagged as coming from ambient.town (KTD1, KTD10). "Sign in with Every", Every's OAuth sign-in, lets in a person Every already knows (KTD5).
- **Authority:** the owner's request, then the Key Decisions and Key Technical Decisions marked session-settled, then the Requirements. The Assumptions are picks the owner has not confirmed, and a word from the owner outranks them.
- **Execution profile:** built and checked against a stand-in for Every (KTD3). Nothing in the work calls Every, reads a real key or changes Every's repo.
- **Stop conditions:** stop if the door cannot be off by default, if a check would need the real Every, or if a step would let a browser reach an Ambient Town account through Every (R9).
- **Who ships:** the work ends as a draft pull request held for the deploy rehearsal. The owner sets Every's key and client on the server, which is what switches the door on.
- **Open blockers:** none for the build. Going live waits on Every for three things the owner asks for: a product key, an OAuth client for Ambient Town, and Every's agreement that a site outside Every's own products uses that API.

---

## Product Contract

### Summary

Where the landing page asks for an invite today, it offers one email field and a "Sign in with Every" button. A new address gets a free Every account, made by the site with ambient.town's tags on it, and that browser plays at once. An address Every already knows comes in through "Sign in with Every". Either way the browser gets what the site's code gives today and nothing more, and the site keeps a list for its owner of each address, when it came and whether it was new.

Product Contract preservation: changed: R12 — Every's login page does not forward a member who is already signed in, so a tagged link to it would make every such member sign in again (KTD5). Changed: R19 — a ceiling on accounts made in a day, because the limit for one network address does not stop a script (KTD13). Clarified without a change of meaning: R25 names the Radio, which now stands in front of early access too; the second success criterion counts by the campaign `door`, because the landing page's own link to Every carries the same source.

### Problem Frame

Ambient Town is in early access. A stranger who wants to play needs a code from the owner, or leaves an address on the invite list, which sends nothing and opens nothing. The landing page links to Every with campaign tags on the link, and that link is the only thing on the site that Every can count.

The owner sees sites like this one as the top of Every's funnel: people come for the instrument, and each of them could be a person Every knows. Today none of them becomes one here. Every already has what the idea needs: free accounts, an OAuth sign-in for other apps, a products API that makes an account from an address and stores campaign tags on it, and an admin list of sign-ups by `utm_source`. Every's own sign-up is long for a new person who arrives from another site: an email, a plan page, a survey and a consent screen.

Two facts on the site meet the idea. Accounts on Ambient Town are made by invitation, because an account keeps pieces and audio on a server with one disk. And the landing page says what it keeps: an address left for an invite is kept "to send you an invite, and for nothing else."

### Key Decisions

- **An Every account opens the door and nothing more.** (session-settled: user-directed — chosen over a full Ambient Town account for everyone with an Every account, and over playing with no sign-in and asking for Every only to save: the owner wants every player to be an Every sign-up, and no stranger's files on the server.) Governs R7 to R10.
- **A new person signs up on the landing page itself, through Every's products API.** (session-settled: user-directed — chosen over sending new people through Every's own sign-up pages, and over that plus a pull request in Every's repo for a shorter step: the owner wants the shortest path, knowing the API is meant for Every's own products and does not prove that an address belongs to whoever typed it.) Governs R2 to R4, R17, R19.
- **A person Every already knows comes in through "Sign in with Every".** The owner named Every's OAuth sign-in as the official login. Governs R4 to R6.
- **The number that matters is Every sign-ups that carry ambient.town's tags.** The owner's words: "UTM sign ups, top end funnel for every". Governs R11, R12.
- **The site keeps the list of who came in.** (session-settled: user-directed — chosen over keeping a count only, and over keeping nothing: the owner wants to read who came in, and accepts that the landing page has to say the address is kept.) Governs R13 to R17.
- **Coming in through Every never reaches an Ambient Town account.** A typed address is not proven, so an address is never taken as proof of who holds an account. Governs R9.

<!-- ce-section: work-relationships -->
### How This Work Fits Together

This plan covers Ambient Town's door. The breakdown below is the current understanding, not a committed roadmap.

- The wine game's door. Can proceed independently of this plan: the owner runs its brainstorm in that game's own project. Shares the asks to Every, since each site needs a product key and an OAuth client of its own. Still to decide there: the game is static files with no server, and a product key cannot be kept in a page.
- A shorter sign-up at Every for people who arrive from an app. Can proceed independently of this plan, as a change in Every's repo for Every's team. It would shorten the second path of R6; this plan does not depend on it.
- Accounts for the people on the list. Depends on this plan's list (R13). Still to decide: whether and how the owner invites them.

### Actors

- A1. A visitor: a stranger at ambient.town with no code and no account.
- A2. An Every member: a visitor whose address already has an Every account, free or paid.
- A3. The site's owner.
- A4. Every's service: its products API and its OAuth sign-in.
- A5. Every's team, which issues the product key and the OAuth client.

### Requirements

**The door**

- R1. Where early access stands in front of the site and the site has been given Every's key and client, the landing page offers one email field with one button, and a "Sign in with Every" button, in the place of "Ask for an invite". The page that asks for the site's code offers the same two ways in.
- R2. A visitor types an address and presses the button, and the site learns from Every whether the address has an account.
- R3. For an address Every does not know, the site makes a free Every account for it, lets that browser in and opens the instrument. Nothing is mailed to confirm the address and nothing else is asked.
- R4. For an address Every already knows, the site makes nothing and lets nobody in on the address alone. The page says the address has an Every account and offers "Sign in with Every" in one press.
- R5. "Sign in with Every" sends the visitor to Every's sign-in and back. Any Every account, free or paid, is let in on return.
- R6. A visitor who declines at Every, or whose return fails, is back on the landing page with one sentence saying so, and is not let in. A visitor with no Every account who presses "Sign in with Every" makes one on Every's own pages and is let in on return like any member.

**What coming in gives**

- R7. A browser let in through Every has exactly what the site's code gives: the instrument, with pieces kept in the browser and in files. It has no account, saves nothing on the server, and the features that need an account stay closed to it.
- R8. The browser stays let in for as long as one let in by the site's code does.
- R9. Coming in through Every never signs a browser in to an Ambient Town account and never makes one, also when the address is the same as an account's. Accounts stay by invitation, and the owner's and every invited person's sign-in is unchanged.
- R10. Nothing asks whether the Every account pays.

**Counted at Every**

- R11. Every account the site makes carries campaign tags that name ambient.town as its source, the same source the landing page's link to Every names, so that Every's admin lists all of them under one `utm_source`.
- R12. "Sign in with Every" sends the visitor to Every's own sign-in address and adds no tags to it. An account made on Every's pages after that press is not listed under the `utm_source` of R11.

**The list**

- R13. The site keeps one entry for each address that came in through Every: the address, when it first came in, and whether the site made its Every account or it came as a member.
- R14. An address that comes in again, from any browser, gets no second entry and keeps its first date and kind.
- R15. Only the site's owner reads the list. It shows the entries and how many there are of each kind.
- R16. The site mails nothing to an address on the list.

**What the page says**

- R17. Before the button is pressed, the page says in plain words that the address gets a free Every account, that Every will send it its newsletters, and that Ambient Town keeps the address.
- R18. Every sentence on the landing page stays true once the door is there. The sentences that say an address is kept for an invite and nothing else, that accounts are not open, and that a visitor plays by invitation are rewritten for what now happens. The sentence that says the page has no tracker is read again against R11 and R12, and is changed if it no longer holds.

**Limits and refusals**

- R19. One visitor's tries at the field are limited as the invite form's are today. A try over the limit gets one sentence, and nothing is sent to Every. The site also makes no more than a set number of Every accounts in a day. Over that number a new address gets one sentence that names the other ways in, and no account is made.
- R20. Text that is not an email address gets one sentence, and nothing is sent to Every.
- R21. When Every refuses an address or cannot be reached, the visitor is not let in and nothing goes on the list. One sentence says so, and that the site's code still works.
- R22. Every's key and the client's secret stay on the server, and the site keeps nothing Every gives it beyond what R13 names.

**Where the door is not**

- R23. Where the site has not been given Every's key and client, the landing page and the page that asks for the code are as they are today, the invite form included.
- R24. Where the site is its owner's alone (`AMBIENT_OWNER_ONLY`), there is no landing page and no way in through Every.
- R25. The site's code keeps working for whoever holds it. The pages that stand in front of early access today (the walk-through town, its player, the Square and the Radio) stay open to everyone, and the invite list the owner already has stays readable.

### Key Flows

- F1. A new address
  - **Trigger:** A1 types an address Every does not know and presses the button.
  - **Actors:** A1, A4
  - **Steps:** The site learns from Every that the address is new. The site makes the account with the tags. The browser is let in, the entry is written as made by the site, and the instrument opens.
  - **Outcome:** One Every account under ambient.town's source, one entry, one browser playing.
  - **Covered by:** R2, R3, R7, R11, R13
- F2. An Every member
  - **Trigger:** A2 presses "Sign in with Every", or types an address Every knows and is offered it.
  - **Actors:** A2, A4
  - **Steps:** Every signs the member in and asks them to allow Ambient Town. The member returns, and the site reads the address from Every. The browser is let in, and the entry is written as a member unless the address has one.
  - **Outcome:** The browser plays. No Every account is made.
  - **Covered by:** R4, R5, R12, R13, R14
- F3. The same person in another browser
  - **Trigger:** A person whose account the site made types the same address in a browser that was never let in.
  - **Actors:** A2, A4
  - **Steps:** Every now knows the address, so the page offers "Sign in with Every". Every mails that address a login link, the person opens it, allows Ambient Town and returns. The browser is let in.
  - **Outcome:** The second browser plays, and the list still says the site made that account. This is the first time the address is proven to be the person's.
  - **Covered by:** R4, R5, R14
- F4. Every cannot be reached
  - **Trigger:** A1 presses the button while Every does not answer.
  - **Actors:** A1, A4
  - **Steps:** The site gets no answer. The page says so and names the code as the way that still works.
  - **Outcome:** Nobody is let in, and nothing is written.
  - **Covered by:** R21, R25

### Acceptance Examples

- AE1. **Covers R3, R11, R13.** Given a visitor who has not been let in and an address Every does not know, when they press the button, then an Every account exists for the address with ambient.town as its source, the browser opens the instrument, and the list has one entry for the address, marked as made by the site.
- AE2. **Covers R4.** Given an address with an Every account, when a visitor types it and presses the button, then no account is made, the browser is not let in, and the page offers "Sign in with Every".
- AE3. **Covers R5, R13.** Given an Every member, when they return from Every's sign-in having allowed Ambient Town, then the browser is let in and the list has an entry for the address Every gave, marked as a member.
- AE4. **Covers R9.** Given an address that has an Ambient Town account with saved pieces, when that address comes in through Every, then the browser is let in with no account signed in, and none of the account's pieces is listed or readable.
- AE5. **Covers R14.** Given an address the site made an account for a week ago, when the same person signs in with Every from another browser, then the list still has one entry for it, with the date of a week ago, marked as made by the site.
- AE6. **Covers R21.** Given Every does not answer, when a visitor presses the button, then the browser is not let in, the list is unchanged, and the page says Every could not be reached and that a code still works.
- AE7. **Covers R23.** Given a site with no key and client from Every, when a stranger opens the landing page, then it shows the invite form as today and no "Sign in with Every" button.
- AE8. **Covers R19.** Given a visitor at the limit of tries, when they press the button again, then the page says to wait and Every receives nothing.
- AE9. **Covers R6.** Given a visitor at Every's consent screen, when they decline, then they are back on the landing page with a sentence saying so, not let in, and no entry is written.
- AE10. **Covers R7.** Given a browser let in through Every, when it asks the server to save a piece or to list an account's library, then it is answered as a browser let in by the site's code is today.

### Success Criteria

- A sign-up made at the door shows in Every's admin list of sign-ups under the `utm_source` of ambient.town.
- The entries on the site's list marked as made by the site are as many as the Every accounts listed under that source with the campaign `door` (KTD10). An account from a visit through the landing page's own link to Every carries the same source with the campaign `landing_page` and is not among them. An account made on Every's own pages after a press on "Sign in with Every" is in neither count: it returns as a member (R12).
- A new person goes from the landing page to the instrument with one field and one press.

### Scope Boundaries

- No Ambient Town account for the people who come in. Inviting them is a later step that would use the list.
- No change in Every's repo, and no pull request there.
- No mail from the site: no confirmation of an address and no welcome.
- No proof that a typed address belongs to the visitor, beyond the limit of R19.
- A visitor's own campaign tags, on a link that brought them to ambient.town, are not passed on to Every.
- The wine game's door.
- Taking the site's code away as a way in.
- Removing or exporting entries of the list from a page. The server's console does that.
- The Mac app, which does not stand behind early access, and the instrument, in which nothing changes.

Considered and not built:

- Tags on the way to Every's sign-in (the first wording of R12). Every records tags only at the top of a public page's address, and its login page keeps a signed-in member waiting for a login link. What would change the call: Every's login page forwarding a member who is already signed in, or a trial on the real site that shows tags on the authorize address are recorded.
- A pause in asking Every after several failures in a row. The waits of KTD9 and the limits bound what one network address can hold. What would change the call: the log showing the door's posts holding the site's threads while Every is slow.
- A setting that names one return address for a site reached under several names. Each name is registered with Every instead, which `DEPLOYING.md` says. What would change the call: Every allowing a client one return address only.
- Letting a browser in when the list cannot be written, or when Every says "taken" a moment after saying "not found". The visitor comes in as a member on the next try. What would change the call: the count of entries marked made falling short of Every's count under the campaign `door`.
- The bot check Every's API accepts (a recaptcha token). It needs a third party's script on a page that says it has none. What would change the call: Every requiring it for an outside site.
- Every's mark on the "Sign in with Every" button. The button is words. What would change the call: the owner supplying the file.
- A page inside the instrument for the list. The owner reads it as text at an address, as the invite list is read. What would change the call: the owner wanting to act on entries, which would bring the instrument's rules for a control with it.
- A limit on presses of "Sign in with Every". The press asks nothing of Every. The return is limited instead (KTD9).
- A door with "Sign in with Every" alone. One switch turns both ways in on (KTD2), so a site with the client and no product key has no door. A new person would then sign up on Every's own pages, which the owner chose against. What would change the call: Every's team issuing the client and declining the products API, or withdrawing the key later.
- The bar's cell reading "Come in" with the door on. It still reads "Enter code" and leads to the code's field, which stands just under the email field. What would change the call: the owner wanting the bar to name the door.

#### Deferred to Follow-Up Work

- A trial against the real Every, once Every's team has issued the key and the client. Until then every claim about Every's behaviour is read from its code at `4b468f5`.
- Rewording the landing page's sentences in the owner's own words. The ones written here are plain defaults (KTD11).

### Dependencies / Assumptions

**Dependencies**

- From Every's team, asked for by the owner:
  - a product entry for Ambient Town with an API key;
  - an OAuth client for Ambient Town with its return address;
  - agreement that a site outside Every's own products makes accounts through the products API, and asks the lookup about addresses of people who are not yet members;
  - word on whether Every's terms and privacy notice must be linked where an account is made.
- The owner sets the key, the client's id and its secret on the server, as the other secrets of a deploy are set. A deploy without them leaves the door off (R23).
- The owner registers one return address with Every for the client: the site's own address followed by `/every/callback`. A site reached under two names needs both registered.
- The change is held for the deploy rehearsal before it goes live, because it changes the landing page's door and adds a table. No cloud session reaches Every, so every check runs against a stand-in for Every, as the SoundCloud upload's checks run against a stand-in for SoundCloud.

**Assumptions**

These are picks the owner has not confirmed.

- The email field and the button take the invite form's place. The invite form does not stay beside them.
- The page that asks for the site's code offers the door too.
- A try is limited as the invite form is, and nothing else guards against a typed address that is someone else's.
- When Every cannot be reached, nobody is let in.
- While the door is on, a browser that is already let in sees no form on the landing page, only the link into the instrument. The invite form shows only where the door is off.
- Every's terms and its privacy notice are linked beside the sentence of R17.
- An address that only one of Every's product apps made counts as known: it comes in through "Sign in with Every" and is listed as a member.
- Every's login page does not forward a visitor who is already signed in there, and Every records campaign tags only from the top of a public page's address. R12 rests on both. They are read from Every's code at `4b468f5` and were not tried.
- Every's site notes the page a new visitor arrived from when they allow analytics there, so an account made after a press on "Sign in with Every" can still be traced to ambient.town in Every's analytics.
- Every's products API and OAuth sign-in behave as their code reads at `4b468f5`. None of it has been called.
- An account the site makes has the standing at Every of one made on every.to: it follows Every's two default newsletters from the start and is added to Every's mailing list as a free reader.
- Every's admin lists sign-ups by a `utm_source` that contains a given text, so the source this site sends has to be one no other source contains.

### Outstanding Questions

None of these blocks the build. Each is for the owner to put to Every's team before the door is switched on.

- The door tells a visitor whether an address has an Every account (R4). Every's own login page does not say this in production. Whether Every accepts that from an outside site is Every's call.
- A script can make Every accounts for addresses that are not its own: five tries a minute and, since the code review of the build, 20 accounts a day from one network address (R19), and 500 a day across the site (KTD13). Each such address is then sent Every's newsletters. The decision to make accounts from a typed address accepts this within those bounds. Every's team should know it before issuing the key, and should say how it would find and remove accounts made in a burst under this source.
- The product key opens more at Every than the two calls the door makes. Read from Every's code at `4b468f5`, any product key also makes Every mail an existing account a login link to an address the caller names (`POST /api/v1/sessions`), and the lookup answers with a member's name, tier and subscription dates. Every's team should know that this key is kept on a server outside Every's own before issuing it.
- The ceiling of 500 a day is a guess, and so is one network address's share of it, 20 a day (`Every::ACCOUNTS_A_DAY_FROM_ONE_NETWORK_ADDRESS`, added after the code review of the build: without it one address could spend the whole ceiling). On a day when more real people than that arrive, the later ones are sent to "Sign in with Every". The owner picks both numbers.

### Sources / Research

- What Every's code offers, with file and line: `ambient-live/every-sign-in/every-side.md` in the project's shared files, read from EveryInc/every at `4b468f5`. The parts this plan leans on: `apps/api/app/controllers/api/v1/users_controller.rb` (making an account with a product's `X-API-Key`, and the lookup), `apps/api/app/models/concerns/signup_attribution.rb` (the tags kept on a new account), `apps/api/config/initializers/doorkeeper.rb` and `apps/api/app/controllers/oauth/user_info_controller.rb` (the OAuth sign-in and what it says of a person), `apps/api/app/controllers/api/v1/admin/oauth_clients_controller.rb` (how a client is made), `apps/web/app/oauth/authorize/page.tsx` and `apps/web/lib/attribution.ts` (the login hop and how tags are recorded), `apps/api/plans/api/oauth_sso.md` (Every's guide for a client).
- What Ambient Town has today, with file and line: `ambient-live/every-sign-in/ambient-town-today.md` in the project's shared files.
- The landing page and its door: `app/frontend/pages/welcome/copy.ts`, `app/frontend/pages/welcome/show.tsx`, `app/controllers/welcomes_controller.rb`, `app/controllers/invite_requests_controller.rb`. The door's words are held by `app/frontend/test/welcome-page.test.tsx` and by the controller tests. `app/frontend/test/welcome-copy.test.ts` holds numbers and lists of names only.
- Early access: `app/models/early_access.rb`, `app/controllers/concerns/early_access_gate.rb`, `app/controllers/early_accesses_controller.rb`.
- The one OAuth flow the site has, and its stand-in: `app/models/soundcloud.rb`, `app/models/soundcloud/client.rb`, `config/initializers/soundcloud.rb`, `app/controllers/soundcloud/`, `test/support/fake_soundcloud.rb`, `test/test_helpers/soundcloud_test_helper.rb`.
- A setting that ships switched off: `app/models/object_store.rb`, `config/initializers/object_store.rb`, and the conditional block in `config/deploy.yml`.
- Every's sign-in pages, read for KTD5: `apps/web/app/login/page.tsx`, `apps/web/app/login/LoginClient.tsx` and `apps/web/proxy.ts` in EveryInc/every at `4b468f5`.
- Why accounts are by invitation: `docs/plans/2026-10-05-0735-feat-share-a-piece-plan.md` and `DEPLOYING.md` ("What another account costs").
- The Square, which stands in front of early access and has a link on the landing page: `docs/plans/2026-10-07-0040-feat-public-place-for-pieces-plan.md`, `app/controllers/public_pieces_controller.rb`.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The site asks Every's lookup first, and makes an account only for an address the lookup does not know.** (session-settled: user-directed — chosen over sending new people through Every's own sign-up pages: the owner wants the shortest path, through the products API.) Serves R2 to R4. `POST /api/v1/users/verify_user` answers 404 for an unknown address and 200 for any address Every holds, one that only a product app made included. `POST /api/v1/users` runs only after a 404. If it answers "Email has already been taken", the address is treated as known. The site never sends `verify_email`, which would mail a login link, and never reads the session token that call returns (R22).
- KTD2. **One predicate decides whether the door is on: `Every.door?`.** Serves R1, R23, R24. It is true where the three settings of KTD3 are present, early access is required and the site is not its owner's alone. The landing page and the code page are told through a prop named `door`, because the landing page's kept rendering is found by its props. Where it is false, every address under `/every` answers 404 but the owner's list, which answers the owner whatever the door's state. All three settings without a site code leave the door off, and the log says so at boot.
- KTD3. **Every check runs against a stand-in for Every, and the door ships switched off.** (session-settled: user-directed — chosen over writing the implementation plan only, and over a requirements review first: the owner picked "Build it" on the handoff card.) The settings are `EVERY_API_KEY`, `EVERY_CLIENT_ID` and `EVERY_CLIENT_SECRET`, read from the environment and then from the Rails credentials, as SoundCloud's are. `EVERY_API_BASE` and `EVERY_SITE_BASE` point the client at another host and default to `https://api.every.to` and `https://every.to`. `config/deploy.yml` asks for the key and the secret only where `EVERY_CLIENT_ID` is set, as it does for the object store. With only some of the three set, the server names the missing ones in its log at boot and the door stays off.
- KTD4. **The post that makes an account needs no forgery token, comes only from this site's own pages, and has its origin checked before a try is counted.** Serves R19. The landing page sends no cookie and has no token, and the code's post already works this way in `EarlyAccessesController`. The limit is the invite form's: five a minute from one network address, answered with a sentence.
- KTD5. **"Sign in with Every" is a plain form post answered with a redirect to Every's authorize address.** Serves R5, R6, R12. A plain form leaves the page whole, so it works on a page Inertia drives and before the script arrives. The state and a PKCE verifier are kept in the Rails session, and the return address is `/every/callback` on the host the press came from, because the session's cookie comes back only there. The authorize address carries the client's id, the return address, `response_type=code`, `scope=basic_profile`, the state and the challenge, and no tags.
- KTD6. **Every sentence the server says at the door is a constant, rides in the session and is said once.** Serves R4, R6, R19 to R21. The landing page keeps a rendering for each distinct page object, errors and flash included, with no expiry. So nothing about one visitor may enter them, and the typed address is never sent back. The landing page also drops any query, so the return from Every cannot say how it went in the address. A sentence about the typed address rides under the error key `email_address` and shows by the field. A sentence that sends the visitor to "Sign in with Every", the known-address one included, rides under `every` and shows by that button.
- KTD7. **The list is one table with a unique address, and the owner reads it as plain text at `/every/arrivals`.** (session-settled: user-directed — chosen over keeping a count only, and over keeping nothing: the owner wants to read who came in.) Serves R13 to R15. The model is `EveryArrival`, with a `kind` of `made` or `member`. An entry is created or found by the address alone, with the kind set only on a new entry, so the first one stands (R14). An address is normalized before it is looked up, whichever way it came. The text opens with the count of each kind and the number made in the last day, and then has one line an entry, oldest first. Anyone but the owner gets 404, as at `/invites`.
- KTD8. **Coming in sets the early-access cookie through the gate's own `grant_early_access`, and does nothing else.** (session-settled: user-directed — chosen over a full Ambient Town account for everyone with an Every account: no stranger's files on the server.) Serves R7 to R10. No session row is made, no user is looked up, and the address is not compared with any account's. To the gate, the cable and the front door's route the browser is then the same as one the code let in.
- KTD9. **A call to Every waits two seconds to connect and four for an answer, and is not sent twice.** Serves R21. The calls run inside a visitor's request on one of three Puma threads. The return from Every makes two calls, so it is limited to ten in three minutes from one network address. Each call that fails is logged at error level with Every's status and never its body, so a wrong or withdrawn key is found in the log.
- KTD10. **The tags are `utm_source=ambient.town`, `utm_medium=referral` and `utm_campaign=door`.** Serves R11. Source and medium are the ones on the landing page's link to Every. The campaign tells a sign-up at the door from a visit through that link, which says `landing_page`.
- KTD11. **The door's words are a `DOOR` block in the landing page's copy, with a door-on wording for each sentence R18 names.** Serves R17, R18, R23. Where the door is off the page renders today's text unchanged. The two sentences that say the page has no tracker stay as they are: the page still loads none, and the sentence of R17 says what is sent to Every.
- KTD12. **The "Sign in with Every" button is words.** Serves R1. No image of Every's mark is added.
- KTD13. **The site makes at most 500 Every accounts in any 24 hours.** Serves R3, R19. The origin check stops another site's form, not a script, and the limit of R19 is for one network address. Without a ceiling a script could make accounts for thousands of strangers' addresses in a day, each sent Every's newsletters, and nobody would see it. The count is read from the list. Over it, the post makes no account at Every once the lookup has said the address is new (U3), says one sentence that names "Sign in with Every" and the code, and logs at error level. The number is a constant the owner can change.
- KTD14. **A browser that is already let in is sent to the instrument by all three of the door's actions.** Serves R7. Nothing is asked of Every and nothing is written. The back button, a second tab and a return opened twice all reach the door from inside.

### High-Level Technical Design

A new address, from the press to the instrument (F1):

```mermaid
sequenceDiagram
  participant B as Browser
  participant S as Ambient Town
  participant A as Every products API
  B->>S: POST /every/arrivals with the address
  S->>S: origin, limit, shape of the address
  S->>A: verify_user
  A-->>S: 404, not found
  S->>A: create the user, with the tags
  A-->>S: 200
  S->>S: write the entry as made, set the cookie
  S-->>B: redirect to the instrument
```

"Sign in with Every", from the press to the instrument (F2, F3):

```mermaid
sequenceDiagram
  participant B as Browser
  participant S as Ambient Town
  participant E as Every
  B->>S: POST /every/sign-in
  S->>S: state and verifier into the session
  S-->>B: 303 to the authorize address
  B->>E: sign in, allow Ambient Town
  E-->>B: redirect to /every/callback with code and state
  B->>S: GET /every/callback
  S->>S: take state and verifier out, compare the state
  S->>E: token call with code, verifier and secret
  E-->>S: access token
  S->>E: userinfo
  E-->>S: the address
  S->>S: write the entry as member unless one stands, set the cookie
  S-->>B: redirect to the instrument
```

What the email field's post answers:

```mermaid
flowchart TB
  P[POST /every/arrivals] --> D{door on?}
  D -->|no| N[404]
  D -->|yes| I{already let in?}
  I -->|yes| R[redirect to the instrument]
  I -->|no| O{sent from this site?}
  O -->|no| F[403]
  O -->|yes| L{under the limit?}
  L -->|no| S1[sentence: wait]
  L -->|yes| V{shaped like an address?}
  V -->|no| S2[sentence: not an address]
  V -->|yes| K{does Every know it?}
  K -->|yes| S3[sentence: sign in with Every]
  K -->|refused or no answer| S4[sentence: Every refused or was not reached]
  K -->|no| C{under the day's ceiling?}
  C -->|no| S5[sentence: no more new accounts today]
  C -->|yes| M{account made?}
  M -->|already taken| S3
  M -->|refused or no answer| S4
  M -->|yes| IN[entry, cookie, instrument]
```

What each page shows:

| Site | Browser | Landing page | Code page |
|---|---|---|---|
| Door off | any | as today, invite form included | as today |
| Door on | not let in | email field, "Sign in with Every", the code's field | the code's field, email field, "Sign in with Every" |
| Door on | let in | a link into the instrument and no form | redirects to the instrument, as today |
| Owner's alone | any | none | the code only |

The door's words. These are plain defaults for the owner to rewrite; the keys and where each is said are what the units build.

| Said | Where | Words |
|---|---|---|
| Before the press (R17) | under the field | "This makes a free Every account for your address. Every will send it its newsletters, and Ambient Town keeps the address on a list of who came in." Then links to Every's terms and privacy notice. |
| The field's button | landing page and code page | "Come in" |
| The other way in | beside the button | "Have an Every account?" and the button "Sign in with Every" |
| Not an address (R20) | under the field | "That does not look like an email address." |
| Over the limit (R19) | under the field | "Too many tries. Try again in a minute." |
| A known address (R4) | by "Sign in with Every" | "That address has an Every account. Sign in with Every to come in." |
| Over the day's ceiling (KTD13) | under the field | "No more new Every accounts are made here today. Sign in with Every, or a code, still lets you in." |
| Every refused (R21) | under the field | "Every did not take that address. A code still lets you in." |
| Every not reached (R21) | under the field | "Every could not be reached. A code still lets you in." |
| Declined at Every (R6) | by "Sign in with Every" | "You declined at Every, so you were not let in." |
| The return is not this browser's (R6) | by "Sign in with Every" | "The sign-in with Every did not finish in this browser. Press Sign in with Every again." |
| Every failed on the return (R6) | by "Sign in with Every" | "Every could not complete the sign-in, so you were not let in. Try again, or use a code." |
| Too many returns (KTD9) | by "Sign in with Every" | "Too many tries. Try again in a few minutes." |

Sentences of the landing page with a door-on wording (R18):

| Today | With the door on |
|---|---|
| "Needs an account, and accounts are not open yet." | "Needs an Ambient Town account, and those are not open yet." |
| "Accounts are few, and each is made by hand for one person. With an invite you play without one: your piece stays in your browser and in the files you save." | "Ambient Town's own accounts are few, and each is made by hand for one person. You play without one: an Every account or a code lets you in, and your piece stays in your browser and in the files you save." |
| "That is what the invites are for. People who will play it, and say what is wrong." | "That is what the door is for. People who will play it, and say what is wrong." |
| "Ask for an invite." as the closing heading | "Come in and play." |
| "Have an account? Sign in." | "Have an Ambient Town account? Sign in." On the code page too. |

### System-Wide Impact

- **Who gets the early-access cookie.** Two new controllers set it. They call the gate's own method, guarded as `SessionsController` guards it, so the cookie's shape and life are unchanged (R8).
- **Sessions for strangers.** A press on either button starts a Rails session for a browser that had none, as a wrong code does today. Reading the landing page still sets no cookie.
- **The kept renderings.** The landing page's cache gains one rendering for each sentence of KTD6 and each of its twenty pieces, at most.
- **Logs.** `config/initializers/filter_parameter_logging.rb` already filters `email`, `code`, `state`, `secret` and `token`, which covers every parameter the door takes.
- **The Radio's address.** `/every` is not on the Radio's allow-list, so a request there is sent to the site's own host, where the session's cookie lives.
- **What does not change.** The instrument, its agent tools, its info view and its shortcuts: nothing in `app/frontend/pages/live` is touched. The static build and the Mac app carry neither the landing page nor the code page.

### Assumptions

These are bets made while planning, with no one to confirm them. A word from the owner outranks each.

- The owner reads the list at an address he types, with no link to it, as he reads the invite list.
- The door's two posts and the return answer only the browsers the instrument answers. A browser too old for the instrument is told so before any account is made.
- Two seconds to connect and four for an answer are long enough for Every's API on an ordinary day.
- The entry is written after Every has made the account. If that write fails, the visitor sees an error, and comes in as a member on the next try.
- The Rails tests run on Ruby 3.3.6 where the work is built, since 3.4.2 cannot be installed there. The image's 3.4.2 is exercised by the deploy rehearsal.
- The campaign name `door` is free at Every. Every's admin finds sign-ups by a `utm_source` that contains a text, and the source is unchanged from the landing page's link.

### Risks

- **Every's behaviour is read, not tried.** The stand-in is written from Every's code at `4b468f5`. A difference on the real service shows as the sentence of R21 or of R6, never as a browser let in wrongly, because both paths let in only on a yes they could read. The trial is listed under Deferred to Follow-Up Work.
- **Every's API is its own to change.** It is internal to Every's products. If it changes, the door answers with the sentence of R21 and the code still works.
- **A slow Every holds a thread.** One post can hold a Puma thread for up to twelve seconds: two calls, each up to two seconds to connect and four to answer. The limits of R19 and KTD9 bound how often one network address can do that.
- **Switching on is a setting, not a deploy.** The rehearsal sees the door off. The way back from a door that misbehaves is to unset `EVERY_CLIENT_ID` and restart, which `DEPLOYING.md` says.
- **A new code asks everyone again.** The cookie is made from the site's code, so a new code sends each browser the door let in back through "Sign in with Every". The list is unchanged (R14).
- **A new table.** It becomes the newest migration, and `DEPLOYING.md` counts its ways back from the newest one.
- **An Every account made with nobody let in.** Every can answer after the site's wait has run out, the list write can fail, and a second press without script can discard the first answer. The visitor then comes in through "Sign in with Every" as a member, and the list's count of made falls one short of Every's count under the campaign `door`.
- **A mailed link opened in another browser.** Every signs a member in by a mailed link. Opened in a mail app's browser, the return has no session and is refused with the sentence that says to press again there, where the member is by then signed in at Every.

### Sequencing

U1 and U2 stand alone. U3 and U4 need both. U5 and U6 need the addresses U3 and U4 answer at. U7 needs the names U1 and U2 settle.

---

## Implementation Units

### U1. Every's settings, client and stand-in

- **Goal:** The server can ask Every whether an address is known, make an account with the tags, build the authorize address and turn a returned code into an address, and all of it is exercised against a stand-in.
- **Requirements:** R2, R3, R5, R11, R21, R22, R23; KTD1, KTD2, KTD3, KTD9, KTD10.
- **Dependencies:** none.
- **Files:** `app/models/every.rb`, `app/models/every/client.rb`, `config/initializers/every.rb`, `test/support/fake_every.rb`, `test/test_helpers/every_test_helper.rb`, `test/test_helper.rb`, `test/models/every_test.rb`, `test/models/every/client_test.rb`.
- **Approach:**
  1. `Every` holds the settings, `configured?`, `door?`, a sentence for a half-set configuration, and the errors: `Every::Error`, `Every::Refused` and `Every::Unreachable`. An error's message is one sentence and never carries a body, the key or the secret.
  2. `Every::Client` speaks `Net::HTTP`. The two products-API calls send JSON with the `X-API-Key` header. The lookup sends the address as `email`. The account-making call sends it as `user[email]` and the three tags of KTD10 as `attribution[utm_source]`, `attribution[utm_medium]` and `attribution[utm_campaign]`: Every keeps tags only from that object and ignores them anywhere else. The token call is form-encoded with the client's id and secret. The userinfo call sends the access token as a bearer.
  3. The client answers in the site's terms: whether an address is known, whether an account was made or the address turned out to be taken, the authorize address, and the address behind a code.
  4. The initializer reads the settings and logs the half-set sentence after boot.
  5. `FakeEvery` is a `TCPServer` that answers the lookup, the account-making call, the authorize address, the token call and userinfo. It records each request, can be told to refuse or hang up on the next call to an endpoint, can be given addresses it already knows, can approve or decline at the authorize address, and runs by hand on a port.
  6. The stand-in refuses what Every's code refuses: a wrong key (401), an address outside `user[email]`, a return address that is not registered with it, a token call without the secret or the verifier. It remembers what it made, so an address it made is known afterwards. It records as an account's tags only what arrives under `attribution`, as Every does.
  7. The helper empties Every's settings when it loads and offers `with_fake_every` and `with_every`. `test/test_helper.rb` requires it by name.
- **Patterns to follow:** `app/models/soundcloud.rb`, `app/models/soundcloud/client.rb`, `config/initializers/soundcloud.rb`, `config/initializers/object_store.rb` for the log line, `test/support/fake_soundcloud.rb`, `test/test_helpers/soundcloud_test_helper.rb`.
- **Test scenarios:**
  - With no setting, `configured?` and `door?` are false.
  - With all three settings and a site code, `door?` is true. It is false with no site code, and false on a site that is its owner's alone.
  - With two of three settings, `door?` is false and the half-set sentence names the missing variable.
  - The lookup of an address the stand-in does not know answers "not known", and the stand-in received the key in `X-API-Key` and the address as JSON.
  - The lookup of an address the stand-in knows answers "known".
  - A lookup answered 401, 422 or 500 raises `Every::Refused` and never reads as "not known". One the stand-in hangs up on raises `Every::Unreachable`.
  - A refused or unanswered call writes one error line to the log with the status, and neither the key nor the body.
  - Making an account sends the address under `user` and the three tags of KTD10 under `attribution`, and sends neither `verify_email` nor a recaptcha token. The account the stand-in then holds has the three tags.
  - Making an account for an address taken in the meantime (500, "Email has already been taken") answers "taken" and does not raise.
  - Making an account answered 500 with "Email is invalid", or with another field "already been taken", raises `Every::Refused` and does not read as "taken".
  - Making an account the stand-in refuses with 403 raises `Every::Refused`, and the message carries neither the key nor the body.
  - With a wrong key the stand-in answers 401 to both calls.
  - The authorize address has the client's id, the return address, `response_type=code`, `scope=basic_profile`, the state and an S256 challenge of the verifier, and no `utm_` parameter.
  - A code the stand-in issued, with the right verifier, yields the address in lower case. The token call carried the secret.
  - A wrong code, a wrong verifier, a code used twice, a userinfo answer with no address and an answer that is not JSON each raise `Every::Error`.
  - The stand-in's authorize address answers an unregistered return address with an error and no redirect.
- **Verification:** The client's tests pass with no network. The stand-in starts by hand and answers each of its five addresses.

### U2. The list

- **Goal:** The site keeps one entry for each address that came in through Every.
- **Requirements:** R13, R14, R16; KTD7.
- **Dependencies:** none.
- **Files:** `db/migrate/20261011040000_create_every_arrivals.rb`, `db/schema.rb`, `app/models/every_arrival.rb`, `test/models/every_arrival_test.rb`.
- **Approach:** A table `every_arrivals` with `email_address` (not null, unique index), `kind` (not null) and timestamps. The model normalizes the address as `InviteRequest` does, validates its shape and the kind, and gives the owner's text: a line for an entry, the counts by kind and the number made in the last 24 hours, which KTD13 reads too. An entry is created or found as KTD7 says: finding by address and kind together would miss an entry of the other kind and raise. It has no mailer, and nothing reads it but the owner's list and the ceiling (R16).
- **Patterns to follow:** `app/models/invite_request.rb`, `db/migrate/20261005000000_create_invite_requests.rb`, `KINDS` in `app/models/published_piece.rb`.
- **Test scenarios:**
  - An arrival of a new address as `made` writes one entry with that kind.
  - Covers AE5. An address entered as `made` a week ago that arrives again as `member`, written with capital letters, still has one entry, with its first date and the kind `made`, and nothing is raised.
  - An address entered as `member` that arrives again as `made` stays `member`.
  - Two plus-addresses of one mailbox are two entries.
  - The number made in the last 24 hours counts entries of kind `made` only, and none older than a day.
  - The address is kept trimmed and in lower case, so two spellings of one address are one entry.
  - Text that is not an address, and a kind outside the list, write nothing.
  - An entry's line has its date, its kind and its address. The counts give the number of each kind.
- **Verification:** The migration runs up and down on an empty and on a filled table, and `db/schema.rb` carries the new table and version.

### U3. The email field's post and the owner's list

- **Goal:** A post of an address makes an Every account for a new person and lets the browser in, answers every other case with a sentence, and the owner can read the list.
- **Requirements:** R2, R3, R4, R7, R8, R9, R10, R11, R13, R15, R19, R20, R21, R23, R24; KTD1, KTD2, KTD4, KTD6, KTD7, KTD8, KTD13, KTD14.
- **Dependencies:** U1, U2.
- **Files:** `app/controllers/concerns/every_door.rb`, `app/controllers/every/arrivals_controller.rb`, `config/routes.rb`, `test/controllers/every/arrivals_controller_test.rb`.
- **Approach:**
  1. The concern holds what both ways in share: the 404 where the door is off, sending on a browser that is already let in (KTD14), the check that a post came from this site, letting a browser in and sending it on, and sending a sentence back to the page it was typed on.
  2. A post names its page in a hidden `from` field, as the code's does. A sentence returns to the landing page for `welcome` and to the code page otherwise. On the landing page it returns to the fragment `door`, the hero's door (U5), as the code's refusal returns to `#code`: a full page load would otherwise show the top of the page with the sentence out of view.
  3. `create` stands in front of early access and of the sign-in, except on a site that is its owner's alone. `index` is behind both, answers the owner only, and does not ask whether the door is on.
  4. The ceiling of KTD13 is asked after the lookup has said the address is new and before the account is made.
  5. After a yes from Every the order is: write the entry, set the cookie, redirect to the page the gate remembered or to the front door.
  6. The routes sit in a `namespace :every`, beside SoundCloud's.
- **Execution note:** Write the controller's tests first, against the stand-in, with forged requests refused as in production.
- **Patterns to follow:** `app/controllers/early_accesses_controller.rb` for the token, the origin check, the order of the limit and the return to the page; `app/controllers/invite_requests_controller.rb` for the owner's text and its 404; `with_attempts_counted` in `test/controllers/joins_controller_test.rb` for counting a limit.
- **Test scenarios:**
  - Covers AE1. A new address posted from the landing page: the stand-in holds an account for it with the tags of KTD10, the list has one entry of kind `made`, the early-access cookie is set, and the answer redirects to the front door.
  - Covers AE2. A known address: no account-making call reaches the stand-in, no entry is written, no cookie is set, and the landing page then holds the known-address sentence under `every`, once.
  - Covers AE4. An address that belongs to an Ambient Town account with a saved piece, posted as new: the browser is let in, no session is made, and the account's pieces are answered with 401.
  - Covers AE6. The stand-in hangs up on the lookup: no cookie, no entry, and the not-reached sentence. The same when it hangs up on the account-making call.
  - Covers AE8. A sixth post within a minute gets the wait sentence and the stand-in receives nothing for it.
  - Covers AE10. A browser let in this way asks to save a piece and to list a library, and is answered as one let in by the code is.
  - Text that is not an address gets its sentence and the stand-in receives nothing.
  - The stand-in refuses the address with 403, or answers the account-making call with "Email is invalid": the refused sentence, no cookie, no entry.
  - The lookup is answered 401: the refused sentence, and no account-making call.
  - With 500 entries of kind `made` in the last day, a new address gets the ceiling's sentence, the stand-in receives no account-making call, and an error line is logged. A known address is still told to sign in.
  - A browser already let in, by the code and separately by an account's sign-in, is redirected to the front door and the stand-in receives nothing.
  - The address typed with capital letters and spaces around it makes one account and one normalized entry.
  - No mail is sent by any of the door's actions.
  - At the Radio's address the post is sent on to the site's host, and the stand-in receives nothing.
  - The address is taken between the lookup and the making: the known-address sentence, no entry.
  - A post with another site's `Origin` is answered 403 before it is counted against the limit.
  - A post with no forgery token is accepted where forged requests are refused, as the code's is.
  - A post from the code page (`from` is not `welcome`) returns its sentence to the code page.
  - A refused post from the landing page redirects to the front door with the fragment `door`.
  - A post that follows a visit to a gated page redirects to that page once let in.
  - With no settings, with no site code, and on a site that is its owner's alone, the post answers 404 and the stand-in receives nothing.
  - A browser too old for the instrument is answered 406 and the stand-in receives nothing.
  - The address is not in the redirect, the flash, the errors or the log line of the request.
  - The list: the owner gets plain text that opens with the counts and has one line an entry, oldest first. A signed-in account that is not the owner gets 404. A signed-out browser is sent to the sign-in. The owner gets the list with the door off too.
- **Verification:** Every scenario passes against the stand-in, and the existing tests of the invite form and the code pass unchanged.

### U4. Sign in with Every

- **Goal:** A press sends the visitor to Every and back, and a return with a yes lets the browser in as a member.
- **Requirements:** R5, R6, R7, R8, R9, R10, R12, R13, R14, R22, R23; KTD5, KTD6, KTD8, KTD9, KTD14.
- **Dependencies:** U1, U2, U3 for the concern.
- **Files:** `app/controllers/every/sign_ins_controller.rb`, `app/controllers/every/callbacks_controller.rb`, `config/routes.rb`, `test/controllers/every/sign_ins_controller_test.rb`, `test/controllers/every/callbacks_controller_test.rb`.
- **Approach:**
  1. The press is `POST /every/sign-in`. It keeps the state, the verifier and the page it came from in the session and answers 303 to the authorize address.
  2. The return is `GET /every/callback`. It takes the three out of the session before anything else, so a return is answered once.
  3. A return with `error` gets the declined sentence. A missing or different state gets the sentence that says to press again in this browser. Any `Every::Error`, an answer with no address included, gets the sentence that Every could not complete the sign-in. Each goes to the page the press came from, or to the landing page when the session names none, and on the landing page to the fragment `door` as in U3.
  4. A return with a yes writes the entry as `member`, sets the cookie and redirects as U3 does. The access token is used for the one userinfo call and is not kept.
- **Patterns to follow:** `app/controllers/soundcloud/connections_controller.rb` and `app/controllers/soundcloud/callbacks_controller.rb` for the state, the verifier and the order of checks; `test/controllers/soundcloud/callbacks_controller_test.rb` for playing the browser's hop in a test.
- **Test scenarios:**
  - A press redirects with 303 to the stand-in's authorize address, which carries what KTD5 lists and no `utm_` parameter, with the return address on the host of the press.
  - Covers AE3. The stand-in approves and the browser follows the return: the cookie is set, the list has an entry of kind `member` for the address the stand-in gave, and the answer redirects to the front door.
  - Covers AE5. The address already has an entry of kind `made` from a week ago: after the return there is still one entry, with that date and kind.
  - Covers AE9. The stand-in declines: the browser is on the landing page with the declined sentence, said once, with no cookie and no entry.
  - Covers AE4. The address the stand-in gives belongs to an Ambient Town account: the browser is let in with no session, and the account's pieces are answered with 401.
  - A return whose state differs from the session's, and a return with no session at all (a mailed link opened in another browser), get the press-again sentence and make no call to the stand-in. A press from that browser then succeeds.
  - A return opened a second time in a browser it let in is redirected to the front door and writes no second entry.
  - Two presses from two tabs: the second state replaces the first, so the first tab's return is refused with the press-again sentence.
  - The stand-in refuses the token call, hangs up on userinfo, or answers userinfo with no address: the could-not-complete sentence, no cookie, no entry.
  - The address the stand-in gives has capital letters: the entry is found or written in lower case.
  - A press from a browser already let in is redirected to the front door.
  - A press from the code page that is declined returns to the code page with the sentence, and the page the gate remembered is kept.
  - A press that follows a visit to a gated page ends on that page.
  - An eleventh return within three minutes gets the wait sentence and makes no call to the stand-in.
  - A press with another site's `Origin` is answered 403. A press with no token is accepted where forged requests are refused.
  - A refused return that began on the landing page, or that has no page named in the session, redirects to the front door with the fragment `door`.
  - With the door off, the press and the return answer 404.
  - Nothing the stand-in handed over is stored: no column, session key or cookie holds the access token after the return.
- **Verification:** The round trip passes against the stand-in from a press to the instrument's address, and each refusal ends on the page it began on with one sentence.

### U5. The landing page

- **Goal:** With the door on, the landing page offers the email field and "Sign in with Every" where the invite form stands, says what R17 asks, and every sentence on it is true. With the door off it is today's page.
- **Requirements:** R1, R4, R6, R17, R18, R19, R20, R21, R23; KTD2, KTD5, KTD6, KTD11, KTD12.
- **Dependencies:** U3, U4.
- **Files:** `app/controllers/welcomes_controller.rb`, `app/frontend/pages/welcome/show.tsx`, `app/frontend/pages/welcome/copy.ts`, `app/frontend/entrypoints/welcome.css`, `app/frontend/test/welcome-page.test.tsx`, `test/controllers/welcomes_controller_test.rb`.
- **Approach:**
  1. The controller adds the prop `door`. Its header comments are rewritten for a page with two more forms.
  2. A new component stands in both places the invite form stands, when the door is on and the browser is not let in. It holds the email form, the sentence of R17 with the links to Every's terms and privacy notice, the plain form for "Sign in with Every", and the notes about a code and an account that the invite form has. The one in the hero has the id `door`; the closing one has none. Each email field names the sentence of R17 in `aria-describedby`, with its error sentence beside it when there is one, as the join page's address field names its note, so the notice is heard before the press.
  3. The email form posts through Inertia when the script is there and as a plain form before it, takes up what was typed early, and reads its sentence from the page's errors under `email_address`. The sign-in form has no script path, and its sentence is read under `every`.
  4. With the door on and the browser let in, both places show the link into the instrument and no form.
  5. The copy gains the `DOOR` block and the door-on wordings in the tables above, the line that names whose account the other sign-in is for among them. The page picks a wording by the prop.
  6. The styles reuse the invite form's rules. The class name `every` is taken by the maker's link.
- **Patterns to follow:** `InviteForm`, `CodeForm` and `useTypedBefore` in `app/frontend/pages/welcome/show.tsx`; the form in `app/frontend/pages/live/soundcloud/soundcloud-panel.tsx` for a plain post that leaves the page.
- **Test scenarios:**
  - Covers AE7. With `door` false the page has the invite form in both places, no "Sign in with Every" button, and today's sentences. The existing tests of the invite form pass unchanged.
  - With `door` true and the browser not let in, each of the two places has one email field that posts to `/every/arrivals` with `from` as `welcome`, the sentence of R17, links to Every's terms and privacy notice, and a "Sign in with Every" button in a form that posts to `/every/sign-in`. No invite form is on the page.
  - With `door` true the code's field is still in the hero, and the links to a code and to the account sign-in are still there.
  - Submitting the email form with the script posts the address through Inertia. The "Sign in with Every" form has no submit handler.
  - A sentence under `email_address` shows by both email fields as an alert. A sentence under `every` shows by both sign-in buttons.
  - Each "Sign in with Every" form stands outside the email form.
  - Exactly one element has the id `door`, and it holds the hero's email field and "Sign in with Every" form.
  - Each email field's accessible description holds the sentence of R17, and still holds it when a sentence under `email_address` is shown.
  - With `door` true the link to the account sign-in reads "Have an Ambient Town account?".
  - With `door` true the page shows the door-on wordings and none of the three sentences they replace. The two sentences about no tracker are unchanged.
  - With `door` true and the browser let in, both places show the link into the instrument and no form.
  - The page still has exactly two links named for the maker's company, so the new links and button are not counted among them.
  - Rendered on the server with `door` true, the markup is taken over without complaint and an address typed early is kept.
  - The controller sends `door` true only where `Every.door?` holds, the props are `inside`, `door` and `piece` and nothing else, and reading the page still sets no cookie.
  - After a refused post, the page hands the sentence over once and the next read has none.
- **Verification:** Both shapes of the page render in the browser at phone and desktop widths with nothing overlapping, and the page's own test file passes with the new and the old cases.

### U6. The code page

- **Goal:** The page that asks for the site's code offers the same two ways in when the door is on.
- **Requirements:** R1, R4, R6, R23; KTD2, KTD5, KTD6.
- **Dependencies:** U3, U4.
- **Files:** `app/controllers/early_accesses_controller.rb`, `app/frontend/pages/auth/early-access.tsx`, `app/frontend/test/early-access-page.test.tsx`, `test/controllers/early_accesses_controller_test.rb`.
- **Approach:** `new` passes the prop `door`. Under the code's form the page shows the email form, the sentence of R17 and the "Sign in with Every" form, in the page's own Tailwind styles. The email form posts through Inertia with `from` naming this page, and the sign-in form is a plain post. Sentences are read under the same two keys as on the landing page, from the page's own errors: a sentence from the return arrives on a full page load, where the form's errors are empty. The email field names the sentence of R17 in `aria-describedby`, as on the landing page.
- **Patterns to follow:** the existing form in `app/frontend/pages/auth/early-access.tsx`.
- **Test scenarios:**
  - With `door` false the page is today's: the code's field, "Unlock" and the link to the account sign-in, and nothing of the door.
  - With `door` true the page also has an email field whose accessible description holds the sentence of R17, and a "Sign in with Every" button in a form that posts to `/every/sign-in` with `from` naming the code page.
  - Submitting the email form posts the address and `from` to `/every/arrivals`.
  - A sentence under `email_address` or under `every` in the page's errors is shown as an alert on a first load.
  - With `door` true the link to the account sign-in reads "Have an Ambient Town account?".
  - The controller passes `door` true only where `Every.door?` holds. On a site that is its owner's alone the page has the code only.
- **Verification:** A browser sent to the code page from a gated address comes in through each of the two ways and ends on that address.

### U7. Deploy settings and documents

- **Goal:** A deploy without Every's settings needs nothing new, a deploy with them is written down step by step, and the migration has a way back.
- **Requirements:** R22, R23; KTD3, KTD7.
- **Dependencies:** U1, U2.
- **Files:** `config/deploy.yml`, `.kamal/secrets.example`, `.kamal/deploy.env.example`, `DEPLOYING.md`, `README.md`, `docs/every-door.md`.
- **Approach:**
  1. `config/deploy.yml` gains a block, conditional on `EVERY_CLIENT_ID`, that asks for `EVERY_API_KEY` and `EVERY_CLIENT_SECRET` as secrets and passes `EVERY_CLIENT_ID` in the clear.
  2. The two example files gain their lines, with the comment that they are needed only where the client's id is set.
  3. `DEPLOYING.md` gains a part for the door, with:
     - the three settings and what Every's team must issue;
     - the return address to register, once for each name the site answers at;
     - how to switch the door on and off;
     - the list's address, beside the invite list's;
     - the two limits, and that one network address is shared by everyone behind it;
     - the day's ceiling of KTD13, the sentence a visitor gets over it, and the constant that holds its number;
     - that Every's key opens more at Every than the door uses, and that Every's team is asked for a new key and a new client secret if the server or `.kamal/secrets` is ever exposed;
     - that a new site code sends everyone the door let in back through "Sign in with Every";
     - the way back for the new migration, with the step counts of the older ways back moved by one.
  4. `DEPLOYING.md` also gains a check for the day the door is switched on, since the first real call is made in production: come in with a fresh address, see the instrument, the entry in the list and the sign-up in Every's admin under `ambient.town` with the campaign `door` (Every's admin filters by the source alone, and the landing page's own link shares that source, so the campaign column is the one to read); then sign in with Every from a second browser and see one entry, still marked made; then once on a phone whose mail app opens Every's login link in its own browser, to see what the press-again sentence asks of a member there.
  5. `README.md` names the door in its hosting lines and its table of variables.
  6. `docs/every-door.md` says what the door does, how to run the stand-in by hand, that a plus-address counts as another address, and that nothing in the work was ever sent to the real Every.
- **Patterns to follow:** the object store's block in `config/deploy.yml`, its lines in the two example files, "The way back" texts in `DEPLOYING.md`, `docs/soundcloud.md`.
- **Test scenarios:** Test expectation: none -- configuration templates and documents. The tests that read `config/deploy.yml` (`test/integration/radio_address_test.rb`, `test/integration/cable_one_process_test.rb`) still pass.
- **Verification:** `config/deploy.yml` renders as valid YAML with `EVERY_CLIENT_ID` unset and set. With it unset the rendering is the same as before this work.

---

## Verification Contract

| Check | Command or means | Proves |
|---|---|---|
| Rails tests | `bin/rails db:test:prepare test` | U1 to U4, U6's controller, and that nothing else moved |
| Front-end tests | `npm test` | U5 and U6's pages, and the rendering on the server |
| Types | `npm run check` | the new props and components |
| Ruby style | `bin/rubocop` | the new Ruby files |
| Security scan | `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | no new warning from the redirect to another host or the skipped token |
| Build | `bin/vite build` and the renderer's build as `Dockerfile` runs them | the landing page's entry and the renderer still build |
| The migration | `bin/rails db:migrate` then `bin/rails db:rollback` on a copy of a filled database | U2's way back |
| A walk in a browser | the server started with the stand-in by hand (`ruby test/support/fake_every.rb`), driven in headless Chromium | F1 to F4 on the real pages, at phone and desktop widths |
| Door off | the same server with no Every setting | R23: today's pages, and 404 under `/every` but the owner's list (KTD2) |
| The deploy rehearsal | run by the Deploy thread on the pull request's head, outside this repository | the head as an upgrade from the live build and back, with the door off, on the image's Ruby 3.4.2 |

No check calls the real Every. GitHub Actions starts no job on this repository, so the commands above are run by hand and their results are written in the pull request.

---

## Definition of Done

**Global**

- Every requirement R1 to R25 is met, with R12 as reworded, and every acceptance example AE1 to AE10 has a passing test that names it.
- With no Every setting, the landing page and the code page render as they did before this work, and every address under `/every` answers 404 but the owner's list (KTD2).
- Every check in the Verification Contract that this repository can run has run on the final head, and its result is in the pull request. Anything not run is named there with the reason.
- The pull request is a draft, says it is held for the deploy rehearsal, and lists the Outstanding Questions, the Assumptions and the trial against the real Every as things for the owner.
- No file holds a key, a secret or a real address, and nothing in the work called Every.
- Code from an approach that was tried and dropped is not in the diff.

**Per unit**

| Unit | Done when |
|---|---|
| U1 | The client's and the settings' tests pass with no network, and the stand-in runs by hand. |
| U2 | The model's tests pass, and the migration runs both ways. |
| U3 | Its scenarios pass against the stand-in, the AE-linked ones among them, and the tests of the invite form and the code pass unchanged. |
| U4 | The round trip and each refusal pass against the stand-in. |
| U5 | The page's tests pass for both shapes, the controller's test passes, and both shapes were looked at in a browser. |
| U6 | The page's and the controller's tests pass for both shapes. |
| U7 | `config/deploy.yml` renders both ways, and `DEPLOYING.md` has the settings, the return address and the way back. |
