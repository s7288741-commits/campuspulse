# CampusPulse — Backend Engineering Evidence Record

Every entry lists what was built, how it was verified, and the actual result.
Nothing is recorded as passing unless the command was run and its output observed.

---

## Phase 0 — Project setup & architecture alignment ✅

**Date:** 2026-12-18

### What was built
- Serverpod **4.2.0** full-stack project generated with `serverpod create`:
  - `campuspulse_server/`: backend (Person 2)
  - `campuspulse_client/`: **generated** typed client (never hand-edited)
  - `campuspulse_flutter/`: Flutter app (Person 1)
- Options: PostgreSQL **on**; Redis **off** (single instance); auth module **off** (login is out of MVP scope; room tokens are used instead); server hosts the Flutter web build.

### Toolchain (verified versions)
| Tool | Version |
|---|---|
| Serverpod / serverpod_cli / serverpod_test | 4.2.0 |
| Flutter | 3.50.3 (Dart 3.14.3) |
| Project SDK constraint | `^3.12.2` |

### Generated vs hand-maintained files
| Generated (never edit) | Hand-maintained |
|---|---|
| `campuspulse_server/lib/src/generated/**` | `*.spy.yaml` model files |
| whole `campuspulse_client/` package | `*_endpoint.dart`, business logic |
| `test/integration/test_tools/serverpod_test_tools.dart` | `lib/server.dart`, `config/*.yaml` |
| `migrations/**` (except data-preserving edits to `migration.sql`) | tests under `test/` |

### Secret hygiene (verified)
| Check | Result |
|---|---|
| `config/passwords.yaml` gitignored | ✅ `git ls-files` → 0 matches |
| Template hardcoded DB passwords in `tests.yml`, `.vscode/tasks.json`, `docker-compose.yaml` | ✅ removed; scan of all 193 committed files → **0** hardcoded password values |
| Local dev/test DB passwords | ✅ rotated (they had appeared in a tool log) |

### Tests executed
| Command | Result |
|---|---|
| `dart test` (server, embedded PostgreSQL) | ✅ `+1: All tests passed!` (template greeting test) |

### Sandbox note (not part of the product)
The cloud dev container used to build this has **no IPv6** and runs as root.
To run tests *there only*: tests run as an unprivileged user (PostgreSQL refuses root), and a
gitignored `pubspec_overrides.yaml` points to a Serverpod copy that binds IPv4 instead of `::`.
Neither is committed. Normal laptops and Serverpod Cloud need neither.

### What to explain to judges
- Why Serverpod: one Dart codebase; models in YAML generate the DB schema, server classes **and** a typed Flutter client, so the contract can't drift.
- Generated vs hand-written code, and why generated code is never edited.
- Secrets never enter Git; Cloud secrets are set with `scloud`.

---

## Phase 1 — Room & Participant foundation ✅

**Date:** 2026-12-18 · **Decisions confirmed by owner:** participants see only the vote total before reveal;
reveal closes voting; tokens are passed as endpoint parameters.

### Source files
| File | Role |
|---|---|
| `lib/src/rooms/models/room.spy.yaml`, `participant.spy.yaml` | DB tables (`serverOnly`, never sent to clients) |
| `lib/src/rooms/models/room_info / participant_info / room_state / room_created / join_result .spy.yaml` | Public response models |
| `lib/src/common/models/campuspulse_exception.spy.yaml`, `campuspulse_error_code.spy.yaml` | Typed error contract |
| `lib/src/common/tokens.dart` | 256-bit tokens, SHA-256 hashing, constant-time compare |
| `lib/src/common/room_access.dart` | Authorization: member / host / participant **of this room** |
| `lib/src/common/validation.dart` | Server-side input validation |
| `lib/src/rooms/room_codes.dart` | Room-code generation (32-char alphabet, 6 chars) |
| `lib/src/rooms/room_service.dart` | Business logic |
| `lib/src/rooms/room_endpoint.dart` | `createRoom`, `joinRoom`, `getRoomState` |

### Database (migration `20261218142558677`, SQL reviewed before applying)
| Table | Constraint | Purpose |
|---|---|---|
| room | `room_code_unique_idx` UNIQUE(roomCode) | No two rooms share a code, even under races |
| participant | `participant_room_nickname_unique_idx` UNIQUE(roomId, nickname) | No duplicate nickname in a room |
| participant | `participant_token_hash_unique_idx` UNIQUE(tokenHash) | Fast, unambiguous token lookup |
| participant | `participant_fk_0` roomId → room.id ON DELETE CASCADE | Every participant belongs to a real room |

### Authorization rules
| Endpoint | Who may call | How it is enforced |
|---|---|---|
| createRoom | anyone | n/a; returns a new host token |
| joinRoom | anyone with the code | room must exist and not be `ended` |
| getRoomState | host or participant **of this room** | token hashed; must equal the room's host hash or match a participant row *with this roomId* |

### Tests executed (all run, output observed)
| Suite | Result |
|---|---|
| Unit: tokens, room codes, validation (14 tests) | ✅ pass |
| Integration: room endpoint against real PostgreSQL (21 tests) | ✅ pass |
| **Total `dart test`** | ✅ **36/36 passed** |

**Mutation checks (to prove the tests actually guard the rules):**
| Deliberate bug | Caught? |
|---|---|
| Removed "token must belong to this room" filter | ✅ cross-room test failed |
| Stored raw token instead of hash | ✅ 2 tests failed |
| Code restored | ✅ 36/36 pass again |

### Live server check (real HTTP calls, `dart bin/main.dart --apply-migrations`)
| Call | Observed |
|---|---|
| createRoom "CS Club Live" | room `LQ478N`, status `waiting`, 43-char host token |
| joinRoom (code typed lower-case) "Ada" | joined; state lists Ada |
| joinRoom "Ada" again | HTTP 400 `nicknameTaken` |
| joinRoom `ZZZZZZ` | HTTP 400 `roomNotFound` |
| getRoomState with host token | role `host`, participants `[Ada]` |
| getRoomState with forged token | HTTP 400 `unauthorized` |
| DB contents | only 64-char hex hashes stored; all 3 unique indexes + cascade FK present |
| Raw tokens in server log | **0 occurrences** |

### Known limitations (deliberate, documented)
- Nicknames are unique case-sensitively ("Ada" and "ada" can both join).
- If a room ends in the same millisecond someone joins, that person is registered but cannot vote
  (voting checks room status). Harmless; no locking added for it.
- The template `greeting` endpoint is still present because the Flutter template screen uses it.
  Remove it once Person 1 replaces that screen.

### What to explain to judges
- **Identity = token, never an id.** IDs in requests are only *what* you act on, never *who you are*.
- **Why hash tokens:** a database leak gives an attacker nothing usable; the server re-hashes whatever it receives.
- **Why `serverOnly` tables:** the generated Flutter client does not even contain the `Room`/`Participant`
  row classes, so a hash cannot be serialized to a phone by mistake.
- **Uniqueness is enforced by PostgreSQL**, and the app turns the constraint violation into a friendly error.

---

## Phase 2 — Poll management ✅

**Date:** 2026-12-18

### Source files
| File | Role |
|---|---|
| `lib/src/polls/models/poll.spy.yaml`, `poll_option.spy.yaml` | DB tables (`serverOnly`) |
| `lib/src/polls/models/poll_status.spy.yaml`, `poll_info.spy.yaml`, `poll_option_info.spy.yaml` | Public models |
| `lib/src/rooms/models/room_state.spy.yaml` | + `currentPoll`, `polls` (host only) |
| `lib/src/common/validation.dart` | + question / options validation |
| `lib/src/polls/poll_views.dart` | Loads polls + options in 2 queries; picks the current poll |
| `lib/src/polls/poll_service.dart` | Business logic with transactions and row locks |
| `lib/src/polls/poll_endpoint.dart` | `createPoll`, `startPoll` |

### Database (migration `20261218153756527`, only adds tables, nothing lost)
| Table | Constraint | Purpose |
|---|---|---|
| poll | `poll_fk_0` roomId → room ON DELETE CASCADE | Poll belongs to a real room |
| poll | `poll_room_status_idx` (roomId, status) | Fast "active poll in this room" lookup |
| poll_option | `poll_option_fk_0` pollId → poll ON DELETE CASCADE | Option belongs to a real poll |
| poll_option | `poll_option_poll_order_unique_idx` UNIQUE(pollId, displayOrder) | Order preserved and unambiguous |

### Rules and how they are enforced
| Rule | Enforcement |
|---|---|
| Host only | `Access.host`: token must be this room's host token |
| Poll + options saved atomically | single `session.db.transaction` |
| One active poll per room, even under double-taps | `SELECT … FOR UPDATE` on the room row inside the start transaction |
| No poll changes in an ended room | status checked on the **locked** row (`FOR SHARE` for create, `FOR UPDATE` for start) |
| Poll ids cannot be used across rooms | poll looked up with `id AND roomId`; foreign id is `pollNotFound` |
| Participants never see upcoming questions | `RoomState.polls` is null for participants; `currentPoll` is never a draft |

### Tests executed
| Suite | Result |
|---|---|
| Poll endpoint integration tests (16) + concurrency test (10 rounds) | ✅ pass |
| **Total `dart test`** | ✅ **53/53 passed**; `dart analyze`: no issues |

**Mutation checks:**
| Deliberate bug | Caught? |
|---|---|
| startPoll without the room row lock | ✅ concurrency test: **2 active polls** appeared in round 0 (expected 1) |
| Poll lookup without the roomId check | ✅ cross-room test failed |
| Drafts sent to participants | ✅ visibility test failed |
| Code restored | ✅ 53/53 pass |

### Live server check (real HTTP)
| Step | Observed |
|---|---|
| createPoll "Best demo snack?" [Pizza, Samosa, Fruit] | `draft`, options in order |
| Participant's view while draft | `currentPoll: null`, `polls: null` |
| Participant calls startPoll | `forbidden` |
| Host starts poll | `active`, `startedAt` set |
| Participant's view now | room `live`, sees question and 3 options |
| Start again | `invalidPollTransition` |
| Options "Yes"/"yes" | `invalidInput` with a clear message |
| Raw tokens in server log | 0 |

### What to explain to judges
- **Why a row lock:** without it, two "start" requests can both see "no active poll" and both
  succeed. The test reproduces exactly that (2 active polls) when the lock is removed.
- **Why transactions:** a poll without its options must never exist, even if the server crashes mid-write.
- **Why drafts are hidden:** participants could otherwise read upcoming questions from the API.

---

## Phase 3 — Voting system ✅

**Date:** 2026-12-18

### Source files
| File | Role |
|---|---|
| `lib/src/votes/models/vote.spy.yaml` | DB table (`serverOnly`) |
| `lib/src/votes/models/vote_receipt.spy.yaml` | Public response (total only) |
| `lib/src/votes/vote_service.dart` | The 7-step validated, transactional vote |
| `lib/src/polls/poll_endpoint.dart` | + `submitVote` (blueprint name `poll.submitVote`) |
| `lib/src/rooms/models/room_state.spy.yaml` | + `currentPollTotalVotes`, `viewerVoteOptionId` |

### Database (migration `20261218154650428`, only adds a table)
| Constraint | Purpose |
|---|---|
| `vote_poll_participant_unique_idx` UNIQUE(pollId, participantId) | **One vote per participant per poll, enforced by PostgreSQL** |
| `vote_fk_0/1/2` → poll, participant, poll_option (CASCADE) | Every vote references real rows |
| `vote_poll_option_idx` (pollId, optionId) | Fast per-option counting for results |

"Option belongs to this poll" cannot be a composite foreign key in Serverpod's ORM; it is checked
inside the vote transaction, and options are never edited after creation.

### submitVote: checks in order (one transaction, room row `FOR SHARE`)
1. Token → participant **of this room** (`unauthorized`; host gets `forbidden`)
2. Room not ended, read from the locked row (`roomEnded`)
3. Poll belongs to this room (`pollNotFound`)
4. Poll is active (`pollNotActive`)
5. Option belongs to this poll (`invalidOption`)
6. Early duplicate check (`alreadyVoted`)
7. Insert; a racing duplicate hits the unique index → `alreadyVoted`, transaction rolled back

### Tests executed
| Suite | Result |
|---|---|
| Vote tests (15), including 2 real-concurrency tests | ✅ pass, **5 consecutive runs** |
| **Total `dart test`** | ✅ **68/68 passed**; `dart analyze`: no issues |

**Concurrency results:**
| Scenario | Result |
|---|---|
| Same participant, 2 votes at the same instant, 10 rounds | exactly 1 saved, the other `alreadyVoted`, every round |
| 25 participants voting at the same instant | 25 saved; per-option counts 9/8/8 exactly |
| Duplicate row inserted directly, bypassing the endpoint | PostgreSQL raises `vote_poll_participant_unique_idx` violation |

**Mutation checks:**
| Deliberate bug | Result |
|---|---|
| Option not checked against poll | ✅ caught |
| Poll status not checked | ✅ caught (2 tests) |
| Poll not checked against room | ✅ caught |
| **App's early duplicate check removed** | **all tests still pass: the database constraint alone prevents duplicates** |
| Early check **and** unique-violation handling removed | ✅ caught (2 tests) |

### A test bug found and fixed (honest record)
The first version of the 25-voter test expected some receipt to show `totalVotes = 25`. It failed once
(max was 23) and passed once by luck: it was **flaky**. Cause: each receipt counts votes inside its own
transaction and cannot see votes committing at the same instant, so a receipt's total is a lower bound.
The test now checks every receipt is within 1–25 and that the **database total afterwards is exactly 25**.
Verified stable over 5 consecutive runs. No product data was ever lost.

### Live server check (real HTTP)
| Step | Observed |
|---|---|
| Vote before poll started | `pollNotActive` |
| Ada votes Yes | saved, total 1 |
| Ada votes again | `alreadyVoted` |
| Bob votes No | total 2; receipt keys only `optionId, pollId, totalVotes, votedAt` |
| Host tries to vote | `forbidden` |
| Bogus option id | `invalidOption` |
| Ada reconnects (getRoomState) | sees her vote (Yes) and total 2 |
| PostgreSQL rows | exactly Ada→Yes, Bob→No |
| Raw tokens in server log | 0 |

### What to explain to judges
- **Two layers against duplicate votes:** an app check for a friendly message, and a PostgreSQL unique
  index as the real guarantee. Mutation M4 proves the database alone is enough.
- **Why `FOR SHARE` on the room:** votes don't block each other, but reveal and end-room will lock
  `FOR UPDATE`, so no vote can slip in "during" a reveal.
- **Why IDs can't be abused:** poll and option ids are checked against the room the *token* belongs to.

---

## Phase 4 — Results, real-time streaming, end room ✅

### Source files
| File | Purpose |
|---|---|
| `lib/src/results/percentages.dart` | percentages with one decimal that always add up to exactly 100.0 (largest-remainder method, integer maths) |
| `lib/src/results/results_service.dart` | per-option counts from **one grouped SQL query** on `vote` (a single consistent snapshot) |
| `lib/src/realtime/room_events.dart` | one channel per room (`room:<id>`, chosen by the server); publish after commit; publishing can never fail a saved request |
| `lib/src/polls/poll_service.dart` | `reveal` (room `FOR UPDATE`), events for create (host only) and start |
| `lib/src/votes/vote_service.dart` | after commit: total for participants, total + per-option counts for the host |
| `lib/src/rooms/room_service.dart` | `end` (idempotent, reveals the active poll), `stream`, results visibility in `RoomState` |
| `lib/src/realtime/models/*` | `RoomEvent`, `RoomEventType`, `RoomBroadcast` (**server only**: holds the host and participant versions of an event) |

No migration in this phase: results are computed from existing tables.

### How each rule is enforced
| Rule | Where |
|---|---|
| Participants never see per-option counts before reveal | `RoomState.currentPollResults` is null for them; vote events carry `results` only in the host version |
| Draft polls stay private to the host | `pollCreated` is posted as host-only (`publicEvent` is null) |
| Reveal is final | reveal locks the room `FOR UPDATE`; votes hold `FOR SHARE`, so in-progress votes finish first and later votes see `revealed` and get `pollNotActive` |
| Only the right room's events | the channel name comes from the room id behind the caller's token, never from the client |
| The stream is authenticated first | `Access.member` runs before subscribing; a bad token gets an error and zero events |
| Nothing missed between snapshot and live events | the stream subscribes to the channel **before** reading the snapshot |
| No event for something that did not happen | events are posted only after the transaction commits |

### A real bug found and fixed in this phase (honest record)
The stream test file took **1 min 41 s**. Timing each test showed ~6 s per stream that the test cancelled.
Investigation (temporary timing prints in the sandbox copy of Serverpod, removed afterwards and verified
identical to upstream):
- Serverpod cancels an endpoint stream, waits up to **6 s** for it to stop, then forces it (`_closeTimeout`).
- Our generator waited for live events with `await for`. A Dart `async*` generator only notices a cancel at a
  `yield`, so after a client disconnected it kept waiting for the room's next event. Called directly, the cancel
  took **29.7 s** (until the test timed out); through the endpoint, **6.0 s** (Serverpod's forced close).
- **Fix:** forward live events with `yield*`, which passes the cancel straight to the channel subscription.
  After the fix, cancel took **1 ms** directly and **2 ms** through the endpoint, and the stream file ran in **3 s**.
- Regression test added: "a client that disconnects is released at once". With the old code it fails
  (6.0 s against a 2 s limit, mutation S1 below).

A wrong claim in my own code comment was also corrected: under a burst of votes, two `voteCountChanged`
events can arrive out of order, so the last event is not guaranteed to be the highest. The API contract now
tells the app to keep the highest `totalVotes` per poll (votes are never removed); reveal, snapshot and
`getRoomState` are always exact.

### Tests executed (all run, output observed)
| Suite | Result |
|---|---|
| Percentages unit tests (6), including 2,000 random cases: one decimal, within 0.1 of the true share, sum exactly 100.0 | ✅ pass |
| Reveal / end room / visibility tests (16), including a real-concurrency race test | ✅ pass |
| Stream tests (15) | ✅ pass, file runs in 3 s |
| Race-sensitive files (results, vote, poll) | ✅ pass, **5 consecutive runs** |
| **Total `dart test`** | ✅ **105/105 passed**; `dart analyze`: no issues (server, client, Flutter app) |

**Concurrency: reveal racing with votes** (no shared test transaction, real separate transactions):
12 participants vote while the host reveals, 10 rounds. Every round: accepted + rejected = 12, the votes
saved in PostgreSQL = the votes accepted, and **the revealed total = the votes saved**.

### Mutation checks (each bug put back on purpose; script asserts the change applied exactly once and restores the file)
| Deliberate bug | Result |
|---|---|
| R1 reveal takes a shared lock instead of `FOR UPDATE` | ✅ caught, **3 of 3 runs** (9 votes saved, revealed total lower) |
| R2 participants receive the host version of every event | ✅ caught (2 tests) |
| R3 per-option results visible to participants before reveal | ✅ caught (results and stream tests) |
| R4 plain rounding instead of largest remainder | ✅ caught (thirds give 99.9) |
| R5 vote event sends per-option counts to participants | ✅ caught |
| R6 endRoom leaves the active poll open | ✅ caught |
| R7 an event posted before the vote is validated | ✅ caught |
| S1 `await for` instead of `yield*` in the stream | ✅ caught (cancel took 6.0 s) |

### Live check (real server, generated client, real HTTP + WebSocket)
Run with the same generated `campuspulse_client` package the Flutter app uses (temporary script, not committed).
11/11 checks passed:
| Step | Observed |
|---|---|
| Host and Ada open streams | both start with `snapshot` |
| Stream with a wrong token | `unauthorized`, zero events |
| Ada votes twice | second vote `alreadyVoted` |
| Ada's stream before reveal | no `pollCreated`, vote totals only, no per-option counts |
| Host's stream before reveal | live counts `2, 0, 0` |
| Reveal | Library 2 (100.0%), Cafe 0 (0.0%), Lab 0 (0.0%); Ada received identical results |
| End room | both streams got `roomEnded` and closed |
| Host stream order | snapshot > pollCreated > pollStarted > voteCountChanged ×2 > resultsRevealed > roomEnded |
| Ada stream order | snapshot > pollStarted > voteCountChanged ×2 > resultsRevealed > roomEnded |
| Tokens or token hashes in any streamed event | 0 |
| Tokens or hashes in the server log | 0 (the only error lines are the two deliberate rejections, showing code and message only) |

### Known limitations (deliberate, documented)
- Messages are delivered inside one server process. Running **several** server instances would need Redis
  so that events reach streams on other instances. To be decided for deployment (Phase 6).
- `voteCountChanged` is a fast hint, not the source of truth (see the ordering note above). PostgreSQL is.

### What to explain to judges
- **Snapshot first, then events:** subscribe, then read the database, so a reconnecting phone never misses
  anything and always starts from exact data.
- **One event, two versions:** the server builds the host version and the participant version together, and
  each stream forwards only its own. Participants never receive data they are not allowed to see.
- **Reveal is a hard line:** the row lock means a vote is either counted in the revealed results or rejected,
  never lost or added afterwards. The race test and mutation R1 prove it.
- **We measured instead of guessing:** the slow-test investigation found a real disconnect bug, fixed it,
  and locked it in with a regression test.

---

## Phase 5a — Poll timers, launchPoll, endPoll ✅

Built to meet the frontend handoff (`CampusPulse_Frontend/docs/BACKEND_HANDOFF_FEATURE_EXPANSION.md`) where it is
sound, inside our existing token model and status names.

### Source files
| File | Purpose |
|---|---|
| `lib/src/polls/poll_timing.dart` | pure timer rules: 10–3600 s, expiry (inclusive at the end time), pause/resume maths, `serverNow` |
| `lib/src/polls/poll_expiry_call.dart` | Serverpod future call, scheduled for the end time; stored in PostgreSQL so it survives restarts |
| `lib/src/polls/poll_service.dart` | `launch`, `end`, `pauseTimer`, `resumeTimer`, `startTimer`, `closeIfExpired`; start now closes the running poll |
| `lib/src/votes/vote_service.dart` | `votingClosed` when closed, revealed or **past the end time**; `votingPaused` |
| `lib/src/common/validation.dart` | now also refuses zero-width and text-direction override characters (same rule as the frontend) |
| `config/{development,staging,production}.yaml` | future calls checked every 1 s instead of 5 s |

### Database (migration `20261220130321385`, reviewed: only adds columns)
`poll` gains `closedAt`, `eligibleCount` (default 0), `timerDurationMs`, `timerEndsAt`, `timerPausedRemainingMs`.
The new `closed` status needs no schema change (statuses are stored by name).

### Design decisions
| Decision | Why |
|---|---|
| Timer stored as an absolute end time, plus `serverNow` in every timer payload | every device computes the same countdown whatever its own clock says; no counter to drift |
| Two layers for expiry: each vote checks the end time; a scheduled call closes the poll and notifies | votes are refused exactly on time even if the scheduled call is late or fails; the call only makes the change visible |
| The poll row decides, not the schedule | a stale scheduled call (after pause/resume or a manual close) re-reads the row under the room lock and does nothing |
| Every timer change locks the room `FOR UPDATE` (votes hold `FOR SHARE`) | a vote sees the state before or after a pause / close, never half of it |
| Starting a poll closes the running one | the frontend's rule ("one poll at a time"); previously the server refused |
| `launchPoll` = create + start in one transaction | the frontend's single "launch" button can never leave a half-created poll |
| `closed` shows no counts to participants | the agreed rule: per-option results only after reveal |

**Contract changes for existing callers** (tests updated deliberately): a vote in a revealed poll now gets
`votingClosed` (was `pollNotActive`, which now means "draft"); `startPoll` on a room with a running poll now closes it
(was `invalidPollTransition`).

### Tests executed (all run, output observed)
| Suite | Result |
|---|---|
| Timer rules unit tests (20), including expiry exactly at the end time and the new character rule | ✅ pass |
| Timer / launch / endPoll integration tests (19), including a real-concurrency race | ✅ pass |
| **Total `dart test`** | ✅ **144/144 passed**; `dart analyze`: no issues |

**Race: votes vs endPoll** (10 rounds, 12 voters, separate transactions): every vote was saved or refused with
`votingClosed`, and **no saved vote is timestamped after `closedAt`**. (The first version of this test only checked
"saved = accepted", which is true by construction; it was strengthened before the mutation checks, and mutation T4
shows why it matters.)

### Mutation checks
| Deliberate bug | Result |
|---|---|
| T1 vote ignores the timer end | ✅ caught |
| T2 vote ignores pause | ✅ caught |
| T3 a poll past its end time still shown as active | ✅ caught |
| T4 endPoll takes a shared lock instead of `FOR UPDATE` | ✅ caught by the race test: a vote saved 3 ms **after** the close |
| T5 the scheduled close ignores the row (a stale call closes a running poll) | ✅ caught |
| T6 launching a poll leaves the running one open | ✅ caught (2 tests) |
| T7 old character rule (direction overrides allowed) | ✅ caught |

### Live check (real server, generated client, real HTTP + WebSocket), 11/11 passed
| Step | Observed |
|---|---|
| Pause a 60 s timer | `endsAt` cleared, 59,951 ms kept |
| Vote while paused / after resume | `votingPaused` / accepted |
| Launch a second poll | first poll got `pollClosed` on the participant's stream |
| Vote 150 ms after a real 10 s timer ended | `votingClosed` |
| Server closes the poll on its own | `pollClosed` arrived **903 ms** after the end; `closedAt` = the exact end time |
| Participant after close | status `closed`, no per-option counts; host sees the 1 vote saved in time |
| Scheduled calls left in `serverpod_future_call` afterwards | **0** (pause cancelled, resume rescheduled, replaced poll cancelled, expired one ran) |
| Tokens / hashes in the server log | 0 (only the two deliberate rejections are logged, code and message only) |

### Known limitations
- Several server instances: future calls are claimed through the database, so each close runs once; the
  `pollClosed` event still needs Redis to reach streams on other instances (same as Phase 4).

---

## Phase 5b — Audience Q&A ✅

### Source files
| File | Purpose |
|---|---|
| `lib/src/qa/question_rules.dart` | pure rules: duplicate key, visibility, moderation state machine, limits |
| `lib/src/qa/qa_views.dart` | questions a viewer may see, with upvote counts and "did I upvote" (4 queries per list) |
| `lib/src/qa/qa_service.dart` | submit, list, upvote, moderate; events per viewer |
| `lib/src/qa/qa_endpoint.dart` | `client.qa.*` |
| `lib/src/realtime/room_events.dart` | broadcasts gained an **author version**: the one participant who asked gets it instead of the public version |
| `lib/src/rooms/room_service.dart` | `RoomState.questions`, filtered for the viewer |

### Database (migration `20261220131620746`, reviewed: only creates two tables)
`question` (room and author foreign keys, cascade on delete; indexes on `(roomId, status)` and `(roomId, textKey)`),
`question_upvote` (**unique** `(questionId, participantId)`).

### How each rule is enforced
| Rule | Where |
|---|---|
| Pending/rejected/hidden questions reach only the host and the author | `QuestionRules.visibleTo` for lists and snapshots; author/host versions of each event; others get nothing or `questionRemoved` (id only) |
| One upvote per person per question | app check for a friendly error + PostgreSQL unique index as the guarantee |
| No duplicates, max 3 pending, max 3 pinned — even under double-taps | every Q&A write takes a **per-room transaction lock** (`pg_advisory_xact_lock`), so Q&A writes in a room run one at a time; votes are not blocked by it |
| Nothing after the room ends | room row `FOR SHARE` in every Q&A write, as for votes |
| No guessing what is hidden | upvoting a question you may not see answers `questionNotFound`, same as a wrong id |

### Tests executed (all run, output observed)
| Suite | Result |
|---|---|
| Q&A rules unit tests (37): every status × action pair of the state machine, duplicate keys, text limits, visibility | ✅ pass |
| Q&A integration tests (20), including 4 real-concurrency races | ✅ pass |
| **Total `dart test`** | ✅ **201/201 passed**; `dart analyze`: no issues (server, client, Flutter template app) |

**Races (10 rounds each, separate transactions):** the same question from 6 people at once → saved once;
6 different questions from one person at once → exactly 3 saved; a double-tap upvote → one row;
pinning 5 at once → exactly 3 pinned.

### Mutation checks
| Deliberate bug | Result |
|---|---|
| Q1 per-room Q&A lock removed | ✅ caught by 3 races: **6 of 6** duplicates saved, **6** pending for one person, all 5 pinned |
| Q2 participants see every question | ✅ caught |
| Q3 author versions of events ignored | ✅ caught (2 tests) |
| Q4 a hidden question re-sent in full to others | ✅ caught |
| Q5 upvoting your own question allowed | ✅ caught |
| Q6 upvoting a question you may not see allowed | ✅ caught |
| Q7 a rejected question still blocks the same text | ✅ caught |
| **Q8 app's "already upvoted" check removed** | **all tests still pass: the unique index alone prevents double upvotes** |
| Q8b app check **and** unique-violation handling removed | ✅ caught (3 tests, including the double-tap race) |

### Live check (real server, generated client, real HTTP + WebSocket), 13/13 passed
Ada asks → pending, live to host and Ada only; Bob's list empty; Bob's near-duplicate (other case, no `?`) →
`duplicateQuestion`; approve → Bob gets `questionChanged`; Bob upvotes (1) and again (`alreadyUpvoted`); Ada upvotes
her own (`ownQuestion`); pin; hide → Bob gets `questionRemoved` with the id only, Ada still sees hers as hidden and
unpinned, Bob's list is empty. Bob's stream: `snapshot > questionChanged ×3 > questionRemoved` (never
`questionSubmitted`). No tokens in any event; no tokens, hashes or question text in the server log.

### Not built (deliberate)
Leaderboard and session analytics from the handoff: not built on the server (the brief excludes complex
analytics). The frontend keeps them as local, clearly labelled features.

## Phase 5c — the Flutter frontend talks to the real server ✅

### Server part 1: room preview and description

The frontend shows the room's name before a participant picks a nickname, and lets the host add a short
description. Two small server additions support that:

- `previewRoom(roomCode) → RoomInfo`: public room fields only. No token is needed and none is returned.
- `createRoom(roomName, {description})`: optional, up to 140 characters, blank → none, same unsafe-character rules.
- Migration `20261220132652753` adds one nullable column: `ALTER TABLE "room" ADD COLUMN "description" text;`.

| Check | Result |
|---|---|
| `room_preview_test.dart` (5): description optional/trimmed/returned; too long or unsafe refused; preview JSON has exactly `roomId, roomCode, roomName, description, status, createdAt`; unknown/malformed code; ended room shows `ended` | ✅ pass |
| **Total `dart test`** | ✅ **206/206 passed** (at that point); `dart format`: 0 changed; `dart analyze`: no issues |

### Server part 2: results of earlier polls, and nicknames without case
- `getPollResults(roomCode, token, pollId)`: read-only counts of one poll. The host may read any poll
  (so a reloaded host page can rebuild poll history); a participant only a revealed one (`forbidden`
  otherwise, the same rule as the stream). Works after the room ended.
- **Found by the live frontend test:** `joinRoom` accepted `ada` while `Ada` was already in the room (the
  unique index was on the exact nickname). Now a lower-case `nicknameKey` column carries the unique index,
  so the rule holds even when people join at the same instant. Migration `20261220134401897`:
  `DROP INDEX "participant_room_nickname_unique_idx"; ALTER TABLE "participant" ADD COLUMN "nicknameKey" text;
  CREATE UNIQUE INDEX "participant_room_nickname_key_unique_idx" ON "participant" ("roomId", "nicknameKey");`
  (rows from before have a NULL key; PostgreSQL never treats NULLs as duplicates, so the migration cannot fail
  on old data).

| Check | Result |
|---|---|
| `poll_results_read_test.dart` (6): host live counts; host reads an earlier closed poll; participant `forbidden` until revealed; readable after the end; another room's poll is `pollNotFound` and its host token `unauthorized`; bad token or code | ✅ pass |
| Nicknames: `ada`, `ADA`, ` aDa ` refused after `Ada`; the typed spelling is kept | ✅ pass |
| Race: 6 people join as `Sam`/`sam`/`SAM`/… at once, 10 rounds → exactly one joins, 5 × `nicknameTaken` | ✅ pass |
| **Total `dart test`** | ✅ **214/214 passed**; `dart format`: 0 changed; `dart analyze --fatal-infos`: no issues |

| Deliberate bug | Result |
|---|---|
| G1 participants may read unrevealed results | ✅ caught |
| N1 nickname key not lower-cased | ✅ caught (case test and the race) |
| N2 the new constraint not mapped to `nicknameTaken` | ✅ caught |

### Frontend part: `CampusPulse_Frontend` in live mode
Built with `--dart-define=CAMPUSPULSE_SERVER=<url>` the app runs against the server; without it, it runs on the
original sample data, unchanged (its 47 tests still pass). The frontend joined the Dart workspace so it uses the
generated `campuspulse_client`.

- `lib/state/live_session.dart` calls the endpoints and follows one room stream (the room on screen), with
  reconnect (1, 2, 4, 8, then every 10 s; the next snapshot replaces anything missed) and no reconnect after
  `roomEnded` or a rejected token. It mirrors server data into the providers the screens already read.
- `lib/data/backend/live_mappers.dart`: server types → app models. A newer message never wipes counts the
  viewer was allowed to see, and a lower vote total never replaces a higher one (out-of-order events).
- `lib/data/backend/credential_store.dart`: tokens stay on the device (shared_preferences); never logged or shown.
- Privacy: the host sees "N of M still to vote. Names stay private." The per-person "Voted / Waiting" pill
  is hidden in live mode because the server never says who voted.
- Leaderboard and analytics stay local demo features with an on-screen "Demo feature: not connected to the
  live server" label (agreed scope).
- Aligned with the server: at most 6 poll options (the frontend allowed 8); text is normalised before sending
  (a line break in a description becomes a space). The demo-room shortcut and the simulated audience are off
  in live mode.

| Check | Result |
|---|---|
| `flutter analyze` (frontend) | ✅ no issues |
| `flutter test` (sample-data mode) | ✅ 47/47 passed (the live test skips itself without a server) |
| `test/live/live_session_test.dart` against the real server: host + Ada + Bob in separate app states. Create (normalised text) → preview (unknown code refused) → join, `nicknameTaken` for `ada` → launch a 60 s poll (participants see it live, ~60 s left on the server clock) → votes, `alreadyVoted`, participants get only the total, host counts → pause (`votingPaused`, host keeps its counts) → resume → Q&A pending/duplicate/approve/upvote/`ownQuestion`/`alreadyUpvoted`/pin/hide → reveal → second poll → host page reload (rooms and earlier counts restored through `getPollResults`) → Ada reload (rejoins with her saved token, her vote known) → end room (no reconnect afterwards, `roomEnded` for later calls) | ✅ passed |
| Deliberate bugs in the live layer: L1 `questionRemoved` ignored; L2 earlier results not loaded after reload; L3 counts dropped on a timer change | ✅ all caught (L3 was missed at first; the test gained the check that catches it) |

**Browser walkthrough** (release web build in live mode, Chromium, three separate browser contexts, real server),
14/14 steps passed and 0 browser console errors: room created (0 joined, no fake arrivals) → Ada and Bob see
the room name, join, no demo-room shortcut → host sees "2 joined" live → timed poll launched, both phones move to
it → host "2 of 2 still to vote", then "1 of 2" after Ada's vote → Ada "2 of 2 have voted" → reveal; both see
"The room chose: Fruit", 2 people voted → Ada's question reaches the host as pending, not Bob → approve → Bob
sees it → Bob upvotes, Ada sees 1 upvote → leaderboard shows the demo label → end room; both see "This room has
ended" → after a full page reload the host's room is listed again.

**CI:** Flutter pinned to 3.50.3 (Dart 3.14.3, which the frontend needs); CI now also runs `flutter analyze`
and `flutter test` for `CampusPulse_Frontend`.


## Phase 6 — Serverpod Cloud deployment ✅

**Live:** web app https://campuspulse-live.serverpod.space/ · API https://campuspulse-live.api.serverpod.space/
(Cloud project `campuspulse-live`, Starter plan with free trial, managed PostgreSQL).

### How it deploys
- `.github/workflows/deploy.yml` runs on a push to `deploy`, with the token in the repository secret
  `SERVERPOD_CLOUD_TOKEN` (shown as `***` in the logs; never in the repository).
- `campuspulse_server/scloud.yaml` links the project and runs `serverpod generate` and
  `serverpod run flutter_build` before each deploy. That script builds `CampusPulse_Frontend` in release mode
  with `CAMPUSPULSE_SERVER=auto` and the Flutter engine files bundled (no CDN) into `web/app`.
- `.scloudignore` (the Cloud CLI's defaults): `passwords.yaml` and `config/*.yaml` are never uploaded. Cloud
  injects the database settings and password, and the public host names.
- `futureCall.scanInterval: 1000` lives in `production.yaml`, which Cloud does not read, so the workflow sets
  the Cloud variable `SERVERPOD_FUTURE_CALL_SCAN_INTERVAL=1000` instead (not a secret).
- **Upload guard:** the workflow first builds the exact upload package (`scloud deploy --wet-run --output`)
  and lists the zip. It stops if the zip holds `passwords.yaml`, `pubspec_overrides.yaml`, a
  `config/{production,staging,development,test}.yaml`, a `.env*` or a key file. It also stops if the web app,
  a migration or the generated protocol is missing. The guard was tested locally on 11 lists: 2 good lists
  (both path styles) pass, and 6 forbidden files and 3 missing parts are all refused.

### Found on the live server and fixed: timer ends on the Starter plan
A probe against the deployed API launched a 10 s poll and listened on the room stream. The stream stayed
connected (`roomEnded` arrived instantly later), but **no `pollClosed` came within 30 s**. The cause is in
Cloud's documentation: the Starter plan does not run future calls, so scheduling the timer end failed. Our
code logged that and did not fail the request, by design. Votes after the end were still refused, and views
showed the poll `closed`. But connected devices were never told.

Fix (`lib/src/polls/local_poll_expiry.dart`): when scheduling fails, the server keeps an **in-process timer**
for the end time. It runs the same idempotent `closeIfExpired` in a fresh session. Pause, end, reveal and a
new launch drop it. It lives in this process only, which fits Starter's single server copy. A stale run does
nothing, because the poll row, re-read under a lock, decides.

| Check | Result |
|---|---|
| `test/integration/local_expiry_test.dart` (4 tests, committed data): a real 10 s timer closes the poll, `pollClosed` reaches a participant within 1.5 s of the end, exactly once, with no results | ✅ passed |
| Same file: pause / resume / end / new launch / reveal keep the in-process timer in step; a stale run of the real close changes nothing; no timer kept where future calls work | ✅ passed |
| Deliberate bugs: E1 no fallback, E2 cancel keeps the timer, E3 fired timer not cleared, E4 fires late | ✅ all 4 caught |
| Full server suite | ✅ 218/218 passed; format and `dart analyze --fatal-infos` clean |
| Same probe on the redeployed server, 3 runs | ✅ `pollClosed` reached the device 380 ms, 187 ms and 328 ms after the end (clock offset corrected with `serverNow`) |

### Checks on the deployed app (run from outside, against the real URLs)
| Check | Result |
|---|---|
| Deploy run log | ✅ upload package check passed (210 files; from `config/` only `generator.yaml`), "Upload successful → Cloud build successful → Rollout successful" |
| `GET /` | ✅ 200, title "CampusPulse" (the built app, not the "not built" page) |
| `GET /assets/assets/config.json` | ✅ `{"apiUrl":"https://campuspulse-live.api.serverpod.space"}` |
| Engine files served by the server (`main.dart.js`, `canvaskit/canvaskit.wasm`) | ✅ 200 |
| CORS preflight to the API from the web origin | ✅ 200, `access-control-allow-origin: *` (tokens are parameters, not cookies) |
| Real endpoint, database-backed: `previewRoom("ZZZZZZ")` | ✅ `roomNotFound` |
| `/config/passwords.yaml`, `/config/production.yaml`, `/pubspec.yaml`, `/bin/main.dart` | ✅ each returns the app's own `index.html` byte for byte (Flutter route fallback); no server file is served, and none was uploaded |
| `test/live/live_session_test.dart` with `CAMPUSPULSE_SERVER=https://campuspulse-live.api.serverpod.space/` | ✅ passed (before and after the timer fix) |
| Browser walkthrough on https://campuspulse-live.serverpod.space/ (three Chromium contexts) | ✅ 14/14 steps, 0 console errors (before and after the timer fix) |
| Cold first visit: no requests for 7 minutes (past the ~5 min scale-to-zero), then open the site | ✅ page 200 after 7.3 s (server waking), `config.json` correct, then the walkthrough passed 14/14 |

### Known limits of this deployment
- Starter plan: the server **scales to zero** after about 5 minutes without requests. The first visit then waits
  a few seconds while it wakes. The app retries its room stream (1, 2, 4, 8, then every 10 s), so a slow wake
  heals on its own.
- In-process timer ends are lost if the server restarts mid-poll. Votes after the end are still refused, and
  views still show the poll closed. Only the instant "time's up" push would be missing. On the Growth plan,
  future calls are used again automatically.
- Room events are delivered in-process. That fits Starter's single server copy. Running several copies
  (Growth) would need Redis-backed messages.
