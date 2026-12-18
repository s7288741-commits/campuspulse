# CampusPulse — Backend Audit & Implementation Plan (Phase 0)

Date: 2026-12-18 · Owner: Person 2 (Backend) · Status: **Phase 0 done (project scaffolded, verified). Phase 1 awaiting design decisions.**

> Update 2026-12-18: there was no existing repo; the project was created fresh with Serverpod 4.2.0. Sections A/B below describe the state *before* scaffolding. Current state: see `docs/backend_evidence.md`.

Status legend:
`VERIFIED` = implemented and checked · `UNVERIFIED` = implemented, not checked · `PARTIAL` = partly implemented ·
`MISSING` = not implemented · `BLOCKED` = blocked or needs your answer

---

## A. Repository structure & technology audit

### What I actually inspected

| Check | Result | How it was checked |
|---|---|---|
| Session working directory `/home/user` | **Empty**: no files, not a git repo | `ls -la` |
| Any `pubspec.yaml` on the machine | **None found** | `find / -name pubspec.yaml` |
| GitHub repos this session can reach | 7 repos; **none is CampusPulse** (python-practice, weather-app, aitutor_backend, homesense, java-practice, HelloLegend.java, forage-midas) | `list_repos` |
| Uploaded `CampusPulse_Team_Build_Plan.docx` | Read in full (494 lines) | extracted text |
| Google Drive link | **Could not be read**: drive.google.com is blocked by this session's network | fetch failed |

**Conclusion: there is no CampusPulse code for me to audit.** Every code-level item below is `MISSING` or `BLOCKED`.
Nothing is marked complete.

### Verified toolchain facts (from pub.dev, checked today)

| Package | Latest version | Note |
|---|---|---|
| `serverpod` | **4.2.0** (published 2026-12-05) | requires Dart SDK `^3.12.2` |
| `serverpod_cli` | 4.2.0 | code generation + migrations |
| `serverpod_test` | 4.2.0 | integration-test framework (`withServerpod`) |
| `serverpod_cloud_cli` | 1.7.0 | the `scloud` deploy tool |
| Dart stable SDK | 3.14.4 | satisfies `^3.12.2` |

⚠ App Studio may pin an older 4.x. The **real** version must be read from the project's `pubspec.lock`.
Version-sensitive APIs (streaming, transactions, test tools) will be checked against that exact version.

### Verified container capabilities (for running tests here)

| Capability | Status |
|---|---|
| PostgreSQL 16 server binaries (`initdb`, `pg_ctlcluster`) | ✅ present |
| Dart SDK download host reachable | ✅ yes |
| Docker daemon | ❌ not running (binary present; not needed if local Postgres is used) |
| Dart / Flutter / Serverpod CLI installed | ❌ not installed |

So automated backend tests **can** run in this container once the repo is here.

---

## B. Existing backend implementation status

| Item | Status |
|---|---|
| Serverpod server package | `BLOCKED` (repo not available) |
| Client package / generated code | `BLOCKED` |
| Protocol models (`.spy.yaml`) | `MISSING` |
| Endpoints | `MISSING` |
| Migrations | `MISSING` |
| Tests | `MISSING` |
| Cloud deployment | `MISSING` |
| Git branches (`main`, `backend`, `frontend`) | `BLOCKED` |

---

## C. Backend responsibility checklist

| # | Responsibility | Status |
|---|---|---|
| 1 | 5 entities (Room, Participant, Poll, PollOption, Vote) | `MISSING` |
| 2 | Room-code generation with collision handling | `MISSING` |
| 3 | Host & participant credentials (server-issued) | `MISSING` |
| 4 | 9 endpoint contracts | `MISSING` |
| 5 | Vote validation + DB unique constraint | `MISSING` |
| 6 | Concurrency-safe voting | `MISSING` |
| 7 | Server-side aggregation (counts, total, %) | `MISSING` |
| 8 | Room-scoped streaming with authorization | `MISSING` |
| 9 | Reconnect / late-join via `getRoomState` | `MISSING` |
| 10 | Typed error model for Flutter | `MISSING` |
| 11 | Migrations created, inspected, applied | `MISSING` |
| 12 | Client regenerated + contract doc for Person 1 | `MISSING` |
| 13 | Automated tests | `MISSING` |
| 14 | Serverpod Cloud deploy + multi-device test | `MISSING` (needs your Cloud login) |
| 15 | No secrets in Git | `BLOCKED` (repo not available) |
| 16 | Evidence record + demo checklist + viva notes | `MISSING` |

---

## D. Database relationship design (proposed)

```
Room 1───* Participant
Room 1───* Poll 1───* PollOption
Poll 1───* Vote *───1 Participant
             Vote *───1 PollOption
```

| Table | Fields (proposed) | Constraints / indexes | Why |
|---|---|---|---|
| `room` | id, roomCode, roomName, hostTokenHash, status (`waiting/live/ended`), createdAt, endedAt? | **unique**(roomCode) | Join lookup; collision safety |
| `participant` | id, roomId→room, nickname, tokenHash, joinedAt, lastSeenAt? | FK roomId (cascade); **unique**(tokenHash); **unique**(roomId, nickname) | Identity + no duplicate nicknames in a room |
| `poll` | id, roomId→room, question, status (`draft/active/revealed`), createdAt, startedAt?, revealedAt? | FK roomId; index(roomId, status) | Fast "active poll" lookup |
| `poll_option` | id, pollId→poll, optionText, displayOrder | FK pollId; **unique**(pollId, displayOrder) | Order preserved |
| `vote` | id, pollId→poll, participantId→participant, optionId→poll_option, createdAt | FKs; **unique**(pollId, participantId) | **One vote per poll, enforced by PostgreSQL** |

**Design notes:**
- `hostId` from the blueprint becomes **`hostTokenHash`**. There are no user accounts (login is out of scope), so the host *is* "whoever holds the host token".
- **Tokens are stored only as SHA-256 hashes.** A database leak cannot be replayed as credentials.
- "Option belongs to this poll" can't be a composite FK in Serverpod's ORM, so it is checked **inside the vote transaction**.
- No extra tables are needed. That's 5 tables, as the blueprint specifies.

---

## E. Endpoint-by-endpoint status & proposed contract

All 9 are `MISSING`. Proposed signatures (to be checked against the installed Serverpod version):

| Endpoint | Inputs | Returns | Auth | DB change | Stream event |
|---|---|---|---|---|---|
| `room.createRoom` | roomName | RoomCreated {roomId, roomCode, hostToken} | none | insert room | — |
| `room.joinRoom` | roomCode, nickname | JoinResult {participantId, participantToken, RoomState} | none (code = invite) | insert participant | `participantJoined` |
| `room.getRoomState` | roomCode, token | RoomState | host **or** participant of this room | read only | — |
| `room.streamRoom` | roomCode, token | `Stream<RoomEvent>` | host **or** participant of this room | none | — |
| `room.endRoom` | roomCode, hostToken | RoomState | host only | room → ended; active poll → revealed | `roomEnded` |
| `poll.createPoll` | roomCode, hostToken, question, options[] | Poll + options | host only | insert poll + options (1 transaction) | `pollCreated` (host only) |
| `poll.startPoll` | roomCode, hostToken, pollId | Poll | host only | poll → active; room → live | `pollStarted` |
| `poll.submitVote` | roomCode, participantToken, pollId, optionId | VoteAck | participant of this room only | insert vote (transaction) | `voteCountChanged` |
| `poll.revealResults` | roomCode, hostToken, pollId | PollResults | host only | poll → revealed | `resultsRevealed` |

### `submitVote`: the 12 checks, in order
1. Hash the token, look up the participant. Not found → `unauthorized`.
2. Participant's room ≠ the room for `roomCode` → `forbidden`.
3. Room status ≠ `live` → `roomNotActive`.
4. Poll's roomId ≠ the participant's roomId → `forbidden` (blocks ID tampering).
5. Poll status ≠ `active` → `pollNotActive`.
6. Option's pollId ≠ pollId → `invalidOption`.
7. Existing vote? → `alreadyVoted` (friendly fast path).
8. Insert inside a transaction.
9. A unique-constraint violation (concurrent double-tap) → caught → `alreadyVoted`.
10. **Publish only after commit.**
11. Return `VoteAck`.

---

## F. Security & authorization plan

| Threat | Defence |
|---|---|
| Forged hostId / participantId | IDs are never accepted as identity. Only tokens are (256-bit random, base64url). |
| Token theft from the DB | Store SHA-256(token) only. Compare hashes. |
| Cross-room voting | The room is derived **from the token**, then every poll/option is checked against that room. |
| Duplicate votes / races | DB unique (pollId, participantId) + catch the violation. |
| Snooping on other rooms' streams | `streamRoom` authenticates first; the channel name is derived server-side from the authenticated roomId. |
| Results leak before reveal | Before reveal, participants get **only the total vote count**; per-option counts are sent on reveal (see question 3). |
| Bad input | Server-side validation: nickname 1–24 characters (trimmed), question 1–200, 2–6 options each 1–80, no duplicate options. |
| Leaking internals | One serializable `CampusPulseException {code, message}`. Raw DB errors are logged server-side, never returned. Tokens are never logged. |
| Secrets in Git | `config/passwords.yaml` is gitignored and checked before every commit; Cloud secrets go through `scloud`. |

**Credential transport, two options:**
- **(Recommended) Token as an explicit endpoint parameter.** It's simple, visible in every signature, easy to test and easy to explain to judges.
- Serverpod `authenticationHandler` + client `authKeyProvider` (header-based). It's cleaner HTTP, but there's more plumbing, and Person 1 must configure the client.

---

## G. Streaming & synchronization plan

- **Mechanism:** `streamRoom` is a Serverpod streaming method. Mutating endpoints call `session.messages.postMessage('room:<id>', event)` **after** the transaction commits. The exact v4 API will be checked against the installed version.
- **Event shape:** a `RoomEvent {type, roomId, seq, payload}` with a small, typed payload.
- **Source of truth:** PostgreSQL. Events are hints. On connect, reconnect or any gap, the client calls `getRoomState`.
- **Late join and reconnect:** `getRoomState` returns everything needed to rebuild the screen: room, participants, active poll + options, the caller's own vote, and results if revealed.
- **Disconnects:** the stream ends and the client re-subscribes, then re-fetches. No server state depends on a client being connected.
- **Multi-instance caveat:** cross-server messages need Redis (`global: true`). For one Cloud instance, local messages are enough. This will be confirmed for Serverpod Cloud.

---

## H. Testing strategy

**Automated** (`serverpod_test` + real PostgreSQL, run here and in CI):

| Area | Cases |
|---|---|
| Room | create, unique codes (bulk), join valid, bad code, ended room, bad nickname, duplicate nickname, getRoomState |
| Poll | create, non-host create, start, invalid transitions (start twice, start revealed), bad question/options |
| Vote | success, duplicate, inactive poll, other room's poll, foreign option, forged token, **concurrent double-submit (only 1 row)**, persistence re-read |
| Auth | forged host token, participant calling host ops, cross-room getRoomState/stream |
| Results | counts, totals, % summing correctly, zero votes, hidden before reveal, visible after |
| Stream | subscriber receives events; another room's subscriber receives nothing; bad token is rejected; a failed vote emits nothing |

**Manual** (multi-device, after deploy): 2+ phones/browsers on different networks, the full demo script, and reconnecting by toggling airplane mode.

The rule: no test is reported as passing unless it was run and its output is shown.

---

## I. Cloud deployment plan

1. `scloud` login: **your action** (your account and hackathon credits).
2. Create the project and the managed Postgres.
3. Set secrets with `scloud password set` (never in Git).
4. Deploy, then confirm migrations applied from the logs.
5. Smoke-test the deployed API: create → join ×2 → poll → vote → reveal → end.
6. Person 1 points Flutter at the Cloud URL; full test from a second device on a different network.
7. Record the project ID + URL for submission.

---

## J. Prioritized roadmap

| Phase | Work | Depends on |
|---|---|---|
| 0 | Get the repo here; confirm version; agree contracts (this doc) | **your answers** |
| 1 | Room + Participant models, tokens, createRoom / joinRoom / getRoomState, error model, tests | 0 |
| 2 | Poll + PollOption, createPoll / startPoll, tests | 1 |
| 3 | Vote, submitVote transaction + unique constraint + concurrency test | 2 |
| 4 | Aggregation, revealResults, endRoom, streamRoom, stream tests | 3 |
| 5 | Regenerate client, contract doc for Person 1, integration | 4 |
| 6 | Cloud deploy + multi-device verification | 5 + your Cloud login |

---

## Open questions (need your answers)

1. **Repository:** does the App Studio project exist on GitHub? It isn't among the 7 repos this session can reach.
2. **Drive link:** what is it? It can't be fetched from here. Please upload the file directly.
3. **Results visibility:** before reveal, should participants see only "N votes in" (recommended), and should the host see live per-option counts?
4. **Reveal = close voting?** Recommended: yes. Reveal ends voting for that poll.
5. **Credential transport:** token as a parameter (recommended) or a header-based auth handler?
