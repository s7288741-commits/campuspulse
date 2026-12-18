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
