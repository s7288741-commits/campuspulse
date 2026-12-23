# CampusPulse: completion, verification and polish report

Live app: https://campuspulse-live.serverpod.space/ (API: https://campuspulse-live.api.serverpod.space/)
Code: https://github.com/s7288741-commits/campuspulse (branch `main`; Serverpod Cloud deploys from `deploy`)

Every result below was produced by a command or browser run during this pass. A result marked
**PASS** was executed and passed; **FAIL** ran and failed; **NOT RUN** was not executed (the reason
is given); **BLOCKED** cannot be done without something outside the code (named exactly).

---

## 1. Initial audit (state at the start of this pass)

| Area | What the audit found |
|---|---|
| Leaderboard | Computed on the device from local state. In live mode the server never shares who voted for what, so the ranking was incomplete. |
| Analytics | Same: computed from this device's own ballots and labelled "demo data". |
| CSV export | Built on the device from the same local figures; no export from stored data. |
| Remove participant / room lock | Not available. |
| Next poll | Hosts had to build each poll again; no queue of saved polls. |
| Poll types | Single choice only. No multi-select, rating, word cloud or quiz. |
| Quiz scoring | None. |
| Counts | Plurals wrong in places ("1 votes"). |
| Duplicate nicknames | Refused by the server, compared without case (already in place). |
| Rate limiting | None. |
| Connection loss | No visible state while the live connection was down; an expired session left the screen silent. |
| Host authentication | Hosts are identified by a server-issued 256-bit room key (only its hash is stored). No accounts, no Google or email sign-in. |
| QR | Drawn on the share screen. Not yet checked what it encodes (see section 4: it was wrong). |

## 2. Implemented features

| Feature | Commit | How it works |
|---|---|---|
| Room lock and host removal of participants | `46d66c9` | Server-side checks on every join and every participant call; a removed participant's stream closes and their screen says so. Removing someone who had not answered the live poll lowers that poll's eligible count. |
| Correct plurals | `0b5860b` | "1 vote", "2 votes", "1 person", ... everywhere. |
| Next poll | `e8f16f9` | Hosts save polls for later; "Next poll" starts the next saved one. Safe against double taps (idempotent on the poll it follows). |
| Poll types: multi-select, rating, word cloud, quiz | `1f86b9c`, `9ac88bb` | Validated on the server (2-6 options; rating scale 0-10; words up to 3 words / 30 characters). Quiz answers stay hidden from participants until the host reveals. |
| Real quiz scoring and leaderboard | `1f86b9c`, `9ac88bb` | Points written by the server at reveal (1 right, 0 wrong); leaderboard with competition ranking (1, 1, 3) computed from stored points. |
| Server analytics | `24fcfe8` | Host-only `report.getAnalytics`: joined, removed, answered at least one, answers per person, per-poll answered/eligible, all from stored rows. |
| Server CSV export | `24fcfe8` | Host-only `report.exportAnswersCsv`: one row per answer with room id and code, poll id and number, poll type, question, nickname, status (in room / removed), response, quiz points, poll start and answer times (UTC, ISO 8601). RFC 4180 quoting and a spreadsheet-formula guard (`=`, `+`, `-`, `@`, tab, CR). |
| Rate limiting | `f186b08`, `b11989f`, `eed11cc`, `a3acfa2` | Sliding window in server memory. Per network address: room creation 10 per 10 min; previews and joins 1200 per min (two calls per person: about 600 people a minute through one campus address); every call 3000 per min. Per credential (only its hash is kept): answers 30, questions and upvotes 20, host actions 240, reads 240, reports 120 per min. Refusals return `rateLimited` with the wait in seconds. |
| Caller address behind Serverpod Cloud | `eed11cc`, `a3acfa2` | X-Forwarded-For is read from the right past private hops, Google front ends and the Google load balancer's own address; entries a caller writes are never used. Confirmed on Cloud (section 3.4). |
| Reconnecting banner | `f186b08` | After 2 s without the live connection, a strip on every screen: "Connection lost. Reconnecting... Anything you already sent is saved." Clears on reconnect. |
| Expired-session screens | `f186b08` | When the server stops accepting this device's key, participants see "Your session for this room has ended" with "Join again"; hosts see "This device can no longer host this room". |
| Errors never show internals | (earlier) + this pass | Failing widgets show a calm message instead of an error; server messages are fixed text; network failures show "Can't reach the CampusPulse server". |
| QR codes that phone cameras can open | `8c1d3bb` | The QR and invite text now carry this site's link `.../#/join?code=CODE`; opening it fills the code in and looks the room up. |
| Load test tool | `b11989f` | `campuspulse_client/tool/load_test.dart <url> [n]`: one host and n participants, each with its own client and live connection. |

## 3. Testing report

### 3.1 Automated suites (final state, `df7885b`)

| Suite | Result |
|---|---|
| Server (`campuspulse_server`, `dart test`, real PostgreSQL) | **PASS** 284 of 284 |
| Frontend (`flutter test`) | **PASS** 79 passed, 7 skipped (the live tests, which need a server) |
| Frontend live tests against a running server (`flutter test test/live --dart-define=CAMPUSPULSE_SERVER=...`) | **PASS** 7 of 7 |
| Analyzers: server, client (`--fatal-infos`), frontend, template | **PASS** no issues |
| Formatting (`dart format --set-exit-if-changed`) | **PASS** |
| GitHub Actions on every push (Format, Analyze, Tests) | **PASS** on every commit of this pass (65 of 65 finished runs). Separately, 2 runs of the manual diagnostic workflow "Cloud address shape" failed on a wrong `scloud` subcommand of mine, fixed in the next commit |

Mutation checks (a deliberate bug is put in, the tests must fail, the code is restored):

| Area | Result |
|---|---|
| Report service and CSV writer | 7 of 8 caught. Not caught: removing only the SQL room filter, because a second, code-level check still keeps other rooms out; removing both was caught. |
| Rate limiter | 6 of 6 caught (one only after the test was strengthened: "a refused call is not counted"). |
| Caller address logic | 6 of 6 caught (one only after a test was added: no extra skip without a Google front end). |
| Reconnecting banner | 3 of 3 caught. |
| Quiz headline card (word cloud crash) | Caught. |

### 3.2 Browser walkthroughs (Playwright, Chromium)

| Walkthrough | Local server | Deployed (Cloud) |
|---|---|---|
| 13 steps: room, join, quiz (hidden answer, reveal, leaderboard), word cloud and rating saved for later, polls list, Next poll, no poll left, lock, remove | **PASS** 13/13 (final run, after the rate limits and banner) | **FAIL** 1 of 3 runs passed 13/13; 2 of 3 stopped at "Next poll" in accessibility mode (see 5.1) |
| Same host flow without the accessibility layer (normal mouse use): launch, reveal, 2 saves, Next poll, 3 rounds | **PASS** 3/3 rounds | **PASS** 2 runs, 6/6 rounds, 12/12 saves stored on the server, Next poll 6/6 |
| Analytics and CSV: 3 joined, 2 answered; screen says counted by the server; export sheet; download; participant cannot open analytics | **PASS** 5/5, 0 console errors | On `8c1d3bb`, 7 runs: 5 **PASS** 5/5 with 0 console errors; 1 failed on the test's own timing (it read the figures while they were loading; fixed in the test); 1 **FAIL**: one participant page did not show the live poll within 15 s (see 5.9) |
| Downloaded CSV checked | Header + 2 rows, UTF-8 BOM for Excel, quoted commas, no row for the person who did not answer | Same |
| Server stopped mid-session, then restarted | **PASS** 5/5: banner after 3.3 s for participant and host; cleared 7.1 s after restart; a new poll and vote went through | **NOT RUN** (the deployed server cannot be stopped from here) |
| Expired key (changed in the dev database) | **PASS** 6/6: "session has ended", "Join again" works, no retry loop, host unaffected | **NOT RUN** (needs database access to the deployed server) |
| QR: decode the share screen's QR, open it, join | **PASS** (after the fix in `8c1d3bb`) | **PASS** (3.5) |
| QR scanned by a real phone camera | **NOT RUN**: no camera in this environment |

### 3.3 Load test (50 simulated participants)

`dart run tool/load_test.dart https://campuspulse-live.api.serverpod.space/ 50`, run twice against the
deployed server (Starter plan) from one machine. Every participant has its own client and live
connection. All 50 act at the same instant (a worst case; real classes spread over seconds).

| Check (each run) | Run 1 (`eed11cc`) | Run 2 (`a3acfa2`) |
|---|---|---|
| 50 of 50 joined at once | PASS, median 5.5 s | PASS, median 5.9 s |
| 50 of 50 live connections | PASS | PASS |
| Poll reached all 50 phones (3 polls) | PASS, max 0.78 s | PASS, max 1.0 s |
| 50 of 50 answers accepted at once (3 polls) | PASS, max 6.2 s | PASS, max 12.9 s |
| Stored counts equal what was sent (single choice 17/17/16, quiz 25/25, words pizza 25 / tacos 25) | PASS | PASS |
| Results reached all 50 phones, each showing exactly the server's counts | PASS, max 1.0 s | PASS, max 0.95 s |
| Leaderboard 50 people, 25 with a point; analytics 50/50/150; CSV 150 rows | PASS | PASS |
| Overall | **ALL PASSED** in 32.7 s | **ALL PASSED** in 47.5 s |

Locally, 200 participants: **ALL PASSED** (answers burst: median 2.2-2.8 s; delivery under 50 ms).

### 3.4 Rate limits on the deployed server

| Check | Result |
|---|---|
| Header shape as the deployed server sees it (a read-only workflow prints only entry kinds, never addresses) | `[caller, own-front, google-lb, private]`; with a forged header `[forged, caller, own-front, google-lb, private]`, and the server picks the caller (entry 2) |
| Instances serving | One (same instance id on every line) |
| From one fixed address (GitHub runner, workflow "Cloud rate-limit check"): 12 room creations, calls 7-12 with a forged X-Forwarded-For | **PASS** calls 1-10 created, 11 and 12 refused: "Try again in 596 seconds" |
| From this sandbox | No refusal in 12 calls: its outgoing address changes between requests (the log showed "same caller as last: no"), so each call is a different caller, as it should be |

### 3.5 Deployed QR

| Check (deployed `8c1d3bb`) | Result |
|---|---|
| The share screen's QR, decoded from a screenshot | **PASS** `https://campuspulse-live.serverpod.space/#/join?code=77HNZM`, the room's own code |
| Opening that link on a second device: room shown by name, name entered, joined | **PASS**; the host saw "1 joined"; 0 console errors |
| Before the fix (`a3acfa2`) the same QR decoded to `campuspulse://join/FCGW9B` | **FAIL** (fixed in `8c1d3bb`) |

### 3.6 Manual test report of the live site (deployed as `df7885b`)

A tester's report listed 12 bugs and 6 missing items. Each was fixed and then replayed in Chromium
(one host, two phones) with the script checking the text on screen: 16 steps, **PASS** 16/16 locally
and **PASS** 16/16 on the deployed site, 0 console errors.

| # | Reported | Now |
|---|---|---|
| 1 | Participants stay on the results page when the next poll starts | Both phones moved by themselves (1.3 s on Cloud). On Q&A and the leaderboard a notice is shown instead, so typing is not interrupted |
| 2 | Refresh throws people out; "Recent rooms" misses the live room | Host and participant return to the same page, answers kept; open rooms are listed first |
| 3 | Quiz result contradicts itself | "The right answer: New Delhi. Not this time: you answered Mumbai. 0 points." |
| 4 | "You didn't vote" shown to people who did | Says what was answered, for every poll type |
| 5 | Blank page while loading | Loading screen from the first moment. **Partly fixed**: see 5.10 |
| 6 | Removed person rejoins but still sees "removed" | Screen updates at once. **They can still rejoin under a new name**: without accounts there is no reliable identity to block. The dialog says so and suggests locking the room |
| 7 | Saved polls lose their timer | Timer is stored and used |
| 8 | PDF leaves out word clouds | Included |
| 9 | Rating bars labelled A-E | Labelled with the numbers |
| 10 | "Copy" does nothing when blocked | Text is shown to copy by hand |
| 11 | "Polls run" counts saved polls | Only polls that ran |
| 12 | Enter does not send a word answer | It does |
| - | Missing items | Loading screen; right/wrong with points; edit, delete, reorder for saved polls; Hindi and Marathi in the PDF; notice about nicknames in exports; link preview |

Also found and fixed while replaying: someone who had not answered when results were revealed saw
"This poll isn't open" instead of the results; the main buttons and answer cards offered no action to
screen readers (now covered by `test/screen_reader_test.dart`, which fails without the fix);
the PDF and poll history named only one answer of a tie.

## 4. Defects found and fixed during verification

| Defect | Found by | Fix |
|---|---|---|
| Host results page crashed ("Bad state: No element") for a word cloud | Browser console in the walkthrough | `9ac88bb` |
| Lock switch: a click did not lock the room (nested semantics) | Walkthrough: a participant could still join | `9ac88bb` |
| Join limit let only about 150 people a minute in through one address | 200-participant local load test | `b11989f` |
| Behind Cloud, the rate limiter would have used the load balancer's address for everyone | Cloud log of the header's shape | `a3acfa2` |
| QR encoded `campuspulse://join/CODE`, which no phone can open for a web app | Decoding the QR on the deployed site | `8c1d3bb` |

## 5. Remaining issues

1. **Screen-reader (accessibility) mode, host flow after revealing results.** With Flutter's
   accessibility layer on, the host's "Next poll" (and, after several rounds, "Save for later" and
   "Launch poll") can stop responding until the page is reloaded. Locally 8 of 26 walkthrough runs
   hit it at "Next poll"; on Cloud 2 of 3. With normal mouse and keyboard use it did not happen in
   any run (local 3/3 rounds; Cloud 6/6 rounds, 12/12 saves). Root cause not proven. `df7885b` gave these
   buttons a real screen-reader action, which they lacked; since then "Next poll" worked in 12 of 12
   runs (9 local, 3 Cloud; pressed twice in each). Because it was intermittent, treat it as **very
   likely fixed**, not proven. Not tested with an actual screen reader.
2. **Host authentication: BLOCKED** (section 6).
3. **QR scanning with a phone camera: NOT RUN** (no camera here). The QR content and the link it
   opens are verified (3.5).
4. **Burst latency on the Starter plan.** 50 answers sent at the same instant were all accepted, but
   the last took 6-13 s; joins of 50 at once took about 6 s. Delivery to phones stayed at or under
   about 1 s.
5. **Rate limits live in server memory.** Cloud ran one instance during testing; with several
   instances each keeps its own count, so a caller can reach limit x instances. A restart clears
   the counts.
6. **The live connection is not rate-limited on opening** (it needs a valid room key, checked on
   every open).
7. The PDF report prints Latin and Devanagari (Hindi, Marathi). Other scripts still show as "?".
8. Commit `f186b08`'s message says "7 mutations caught"; the correct figures are in 3.1.
9. **One unexplained delivery miss on Cloud.** In 1 of 7 analytics walkthrough runs on the deployed
   app, one participant's page did not show a newly launched poll within 15 s (the other two
   participants did). Not reproduced in the next 6 runs, nor in the two 50-participant load tests
   (300 of 300 poll deliveries and 300 of 300 results deliveries). Cause not identified; this environment's outgoing
   connections pass through a proxy, which may be involved, but that is not proven.

10. **First visit after a quiet period is slow.** Measured once on Cloud: 10.5 s for the first page
   request, then 0.4-0.5 s. That is the hosting plan waking the server, which code cannot remove. With the server
   awake the app was ready 3.3-3.6 s after opening (3 runs). Opening the site a minute before a demo avoids it.

## 6. Host authentication (Google / email): BLOCKED

No login was added and none is simulated. Today a host is whoever holds the room's host key: 256
random bits issued by the server at room creation, stored only as a SHA-256 hash, checked on every
host call. It survives reloads on that device.

To add real Google and email sign-in for hosts, the project needs:

| Needed | Who provides it |
|---|---|
| A Google Cloud OAuth client (type Web) with `https://campuspulse-live.serverpod.space` as an authorised JavaScript origin and redirect, and a configured consent screen | Project owner, in Google Cloud Console |
| The OAuth client secret stored as a Serverpod Cloud password (`scloud password set ...`), never in Git | Project owner |
| An email sending service (SMTP or an API such as SendGrid) with credentials, for sign-in and verification codes, also stored as a Cloud password | Project owner |
| Code: Serverpod's auth module on server and app, a migration linking rooms to host accounts, ownership checks moved from room keys to accounts (room keys kept for participants) | Development, once the items above exist |

## 7. Setup

Prerequisites: Flutter 3.50.3 (Dart 3.14.3), Serverpod CLI 4.2.0. PostgreSQL runs embedded (Serverpod
starts it).

```bash
cd campuspulse_server
serverpod start        # API :8080, web app :8082; config/passwords.yaml is generated locally, never committed
```

```bash
cd CampusPulse_Frontend
flutter build web --release --base-href / --no-web-resources-cdn \
  --dart-define=CAMPUSPULSE_SERVER=auto --output ../campuspulse_server/web/app
```

```bash
cd campuspulse_server && dart test                        # server tests
cd CampusPulse_Frontend && flutter test                   # frontend tests
cd CampusPulse_Frontend && flutter test test/live --dart-define=CAMPUSPULSE_SERVER=http://localhost:8080/
cd campuspulse_client && dart run tool/load_test.dart http://localhost:8080/ 50
```

Deploy: push `main` to the `deploy` branch; GitHub Actions deploys with the `SERVERPOD_CLOUD_TOKEN`
repository secret.

## 8. Final assessment

| Item | Status | Evidence |
|---|---|---|
| Leaderboard | ✅ Done (server) | Points stored at reveal; walkthrough: Ada 1st with 1 point; load test: 50 people, 25 with a point |
| Analytics | ✅ Done (server, live mode) | Server tests; live test; browser on Cloud |
| Duplicate nicknames | ✅ Done | Refused without case ("Name taken, try another."); server tests |
| Remove participant | ✅ Done | Walkthrough on Cloud (1 full run) and locally |
| Next poll | ✅ Done, accessibility mode very likely fixed | Normal use: Cloud 6/6; accessibility mode 12/12 since `df7885b` (5.1) |
| Multiple choice (multi-select) | ✅ Done | Server and live tests; walkthrough |
| Rating scale | ✅ Done | Server tests; walkthrough |
| Word cloud | ✅ Done | Server tests; load test (50 answers, exact counts) |
| Quiz mode | ✅ Done | Answer hidden until reveal; walkthrough on Cloud |
| Real scoring | ✅ Done | Server-written points; load test |
| Room lock | ✅ Done | Walkthrough: locked room refuses a new person |
| CSV export | ✅ Done (server) | Download checked on Cloud; independent parser in tests |
| Host authentication | ⛔ BLOCKED | Section 6 |
| Server-side security | ✅ Done | Every check on the server; rate limits proven on Cloud (3.4) |
| Network error screens | ✅ Done | Banner verified locally (server stopped and restarted) |
| Unauthorized screens | ✅ Done | Expired key verified locally; participant blocked from host analytics on Cloud |
| QR scanning | ✅ QR content and link verified; camera scan NOT RUN | 3.5 |
| Multiple polls per room | ✅ Done | Load test: 3 polls in one room; walkthrough: a quiz, then 2 saved polls started with Next poll |
