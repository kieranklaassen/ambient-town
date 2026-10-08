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
- **Means:** An email field on the landing page makes a free Every account through Every's products API, tagged as coming from ambient.town. "Sign in with Every", Every's OAuth sign-in, lets in a person Every already knows.
- **Authority:** the owner's request, then the Key Decisions marked session-settled, then the Requirements. The Assumptions are picks the owner has not confirmed, and a word from the owner outranks them.
- **Open blockers:** none for planning. Going live waits on Every for three things the owner asks for: a product key, an OAuth client for Ambient Town, and Every's agreement that a site outside Every's own products uses that API.

---

## Product Contract

### Summary

Where the landing page asks for an invite today, it offers one email field and a "Sign in with Every" button. A new address gets a free Every account, made by the site with ambient.town's tags on it, and that browser plays at once. An address Every already knows comes in through "Sign in with Every". Either way the browser gets what the site's code gives today and nothing more, and the site keeps a list for its owner of each address, when it came and whether it was new.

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
- R12. The link behind "Sign in with Every" carries the same tags in the form Every's site records, so that an account made on Every's own pages after that press is counted too.

**The list**

- R13. The site keeps one entry for each address that came in through Every: the address, when it first came in, and whether the site made its Every account or it came as a member.
- R14. An address that comes in again, from any browser, gets no second entry and keeps its first date and kind.
- R15. Only the site's owner reads the list. It shows the entries and how many there are of each kind.
- R16. The site mails nothing to an address on the list.

**What the page says**

- R17. Before the button is pressed, the page says in plain words that the address gets a free Every account, that Every will send it its newsletters, and that Ambient Town keeps the address.
- R18. Every sentence on the landing page stays true once the door is there. The sentences that say an address is kept for an invite and nothing else, that accounts are not open, and that a visitor plays by invitation are rewritten for what now happens. The sentence that says the page has no tracker is read again against R11 and R12, and is changed if it no longer holds.

**Limits and refusals**

- R19. One visitor's tries at the field are limited as the invite form's are today. A try over the limit gets one sentence, and nothing is sent to Every.
- R20. Text that is not an email address gets one sentence, and nothing is sent to Every.
- R21. When Every refuses an address or cannot be reached, the visitor is not let in and nothing goes on the list. One sentence says so, and that the site's code still works.
- R22. Every's key and the client's secret stay on the server, and the site keeps nothing Every gives it beyond what R13 names.

**Where the door is not**

- R23. Where the site has not been given Every's key and client, the landing page and the page that asks for the code are as they are today, the invite form included.
- R24. Where the site is its owner's alone (`AMBIENT_OWNER_ONLY`), there is no landing page and no way in through Every.
- R25. The site's code keeps working for whoever holds it. The pages that stand in front of early access today (the walk-through town, its player and the Square) stay open to everyone, and the invite list the owner already has stays readable.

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
- The entries on the site's list marked as made by the site are as many as the Every accounts the site made. Every's own count under that source can be higher, by the accounts made on Every's pages after a press on "Sign in with Every" (R12), which return as members.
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

### Dependencies / Assumptions

**Dependencies**

- From Every's team, asked for by the owner: a product entry for Ambient Town with an API key; an OAuth client for Ambient Town with its return address; agreement that a site outside Every's own products makes accounts through the products API; and word on whether Every's terms and privacy notice must be linked where an account is made.
- The owner sets the key, the client's id and its secret on the server, as the other secrets of a deploy are set. A deploy without them leaves the door off (R23).
- The change is held for the deploy rehearsal before it goes live, because it changes the landing page's door and adds a table. No cloud session reaches Every, so every check runs against a stand-in for Every, as the SoundCloud upload's checks run against a stand-in for SoundCloud.

**Assumptions**

These are picks the owner has not confirmed.

- The email field and the button take the invite form's place. The invite form does not stay beside them.
- The page that asks for the site's code offers the door too.
- A try is limited as the invite form is, and nothing else guards against a typed address that is someone else's.
- When Every cannot be reached, nobody is let in.
- Every's site records campaign tags that stand on its login page's address, and only for a visitor who has allowed analytics there. This is read from Every's code at `4b468f5` and was not tried.
- Every's products API and OAuth sign-in behave as their code reads at `4b468f5`. None of it has been called.
- An account the site makes has the standing at Every of one made on every.to: it follows Every's two default newsletters from the start and is added to Every's mailing list as a free reader.
- Every's admin lists sign-ups by a `utm_source` that contains a given text, so the source this site sends has to be one no other source contains.

### Outstanding Questions

**Resolve Before Planning**

None.

**Deferred to Planning**

- How the site tells a known address from a new one. Every's lookup answers "not found" or the person's standing; in the code it links a product to the account only for four of Every's own products. Asking Every to make an account for a known address is answered with a server error and "Email has already been taken". One case is answered as if the address were new: an address that only one of Every's product apps made is taken over, a session is returned, and no tags are written. Planning decides which call R2 uses and how R13 marks that case.
- The campaign name and medium that go with the source (R11).
- Where the owner's list lives and how it looks, beside the invite list.
- How the round trip to Every keeps its state. The landing page is rendered once and kept, sends no cookie and has no forgery token.
- Whether the check against bots that Every's API accepts (a recaptcha token) is used.
- The sentences of R4, R6, R17 and R19 to R21, and the rewritten ones of R18, each held by the landing page's copy test.
- What the deploy rehearsal runs for this change.
- How the "Sign in with Every" button is drawn. Every's mark needs a file from the owner.

### Sources / Research

- What Every's code offers, with file and line: `ambient-live/every-sign-in/every-side.md` in the project's shared files, read from EveryInc/every at `4b468f5`. The parts this plan leans on: `apps/api/app/controllers/api/v1/users_controller.rb` (making an account with a product's `X-API-Key`, and the lookup), `apps/api/app/models/concerns/signup_attribution.rb` (the tags kept on a new account), `apps/api/config/initializers/doorkeeper.rb` and `apps/api/app/controllers/oauth/user_info_controller.rb` (the OAuth sign-in and what it says of a person), `apps/api/app/controllers/api/v1/admin/oauth_clients_controller.rb` (how a client is made), `apps/web/app/oauth/authorize/page.tsx` and `apps/web/lib/attribution.ts` (the login hop and how tags are recorded), `apps/api/plans/api/oauth_sso.md` (Every's guide for a client).
- What Ambient Town has today, with file and line: `ambient-live/every-sign-in/ambient-town-today.md` in the project's shared files.
- The landing page and its door: `app/frontend/pages/welcome/copy.ts`, `app/frontend/pages/welcome/show.tsx`, `app/controllers/welcomes_controller.rb`, `app/controllers/invite_requests_controller.rb`, and the copy test `app/frontend/test/welcome-copy.test.ts`.
- Early access: `app/models/early_access.rb`, `app/controllers/concerns/early_access_gate.rb`, `app/controllers/early_accesses_controller.rb`.
- The one OAuth flow the site has, and its stand-in: `app/models/soundcloud/client.rb`, `app/controllers/soundcloud/`, `test/support/fake_soundcloud.rb`.
- Why accounts are by invitation: `docs/plans/2026-10-05-0735-feat-share-a-piece-plan.md` and `DEPLOYING.md` ("What another account costs").
- The Square, which stands in front of early access and has a link on the landing page: `docs/plans/2026-10-07-0040-feat-public-place-for-pieces-plan.md`, `app/controllers/public_pieces_controller.rb`.
