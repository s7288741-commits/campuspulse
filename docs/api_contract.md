# CampusPulse API contract (for the Flutter app)

Generated client: `campuspulse_client`. Call as `client.<endpoint>.<method>(...)`.
Status: **Phases 1–3 endpoints are live and tested.** Later phases are marked *planned*.

## Errors (all endpoints)
Every expected failure throws `CampusPulseException` with a `code`:

```dart
try {
  final joined = await client.room.joinRoom(code, nickname);
} on CampusPulseException catch (e) {
  switch (e.code) {
    case CampusPulseErrorCode.nicknameTaken: /* ask for another name */
    case CampusPulseErrorCode.roomNotFound:  /* "check the code" */
    case CampusPulseErrorCode.roomEnded:     /* "this event is over" */
    default: /* show e.message */
  }
}
```
Anything else (network down, server bug) arrives as a generic client exception: show a
"something went wrong, retry" state.

| Code | Meaning |
|---|---|
| `invalidInput` | Input failed validation (`message` says which) |
| `roomNotFound` | No room with that code |
| `roomEnded` | Room is over |
| `nicknameTaken` | Nickname used in this room |
| `unauthorized` | Token missing, wrong, or for another room |
| `forbidden` | Valid token, wrong role (e.g. participant calling a host action) |
| `pollNotFound`, `pollNotActive`, `invalidPollTransition`, `invalidOption`, `alreadyVoted` | Poll/vote errors (Phases 2–3) |

## Credentials: store them on the device
- `createRoom` returns `hostToken`; `joinRoom` returns `participantToken`.
- They are returned **once**. Save them (e.g. `shared_preferences`) together with the room code.
- On app start or reconnect: if a saved `(roomCode, token)` exists, call `getRoomState(roomCode, token)`.
  An `unauthorized` error means the saved token is stale: clear it and show the join screen.

## room endpoint

### `createRoom(String roomName) → RoomCreated` ✅
| | |
|---|---|
| Auth | none |
| Input | `roomName`: 1–60 characters after trimming |
| Returns | `hostToken`, `state: RoomState` (`viewerRole = host`) |
| Errors | `invalidInput` |
| DB | inserts `room` (status `waiting`) |
| QR | encode `state.room.roomCode` (6 chars, A–Z/2–9, no 0/O/1/I) |

### `joinRoom(String roomCode, String nickname) → JoinResult` ✅
| | |
|---|---|
| Auth | none (the room code is the invitation) |
| Input | `roomCode`: case-insensitive, spaces ignored; `nickname`: 1–24 characters |
| Returns | `participantToken`, `participantId`, `state: RoomState` (`viewerRole = participant`) |
| Errors | `invalidInput`, `roomNotFound`, `roomEnded`, `nicknameTaken` |
| DB | inserts `participant` |
| Stream | will emit `participantJoined` (Phase 4) |

### `getRoomState(String roomCode, String token) → RoomState` ✅
| | |
|---|---|
| Auth | host token **or** participant token *of this room* |
| Returns | `RoomState` read from PostgreSQL, including `currentPoll` (and `polls` for the host) |
| Errors | `invalidInput`, `roomNotFound`, `unauthorized` |
| Use | app start, reconnect, late join, after any missed stream event |

### `streamRoom`, `endRoom`: *planned, Phase 4*

## poll endpoint

Lifecycle: `draft → active → revealed` (one way). At most **one active poll per room**.

### `createPoll(String roomCode, String hostToken, String question, List<String> options) → PollInfo` ✅
| | |
|---|---|
| Auth | host of this room |
| Input | `question`: 1–200 chars; `options`: 2–6 items, each 1–80 chars, no duplicates (ignoring case); order kept |
| Returns | `PollInfo` with `status = draft` |
| Errors | `invalidInput`, `roomNotFound`, `roomEnded`, `unauthorized`, `forbidden` |
| DB | inserts `poll` + its `poll_option` rows in one transaction |
| Visibility | drafts are shown to the host only (`RoomState.polls`) |

### `startPoll(String roomCode, String hostToken, int pollId) → PollInfo` ✅
| | |
|---|---|
| Auth | host of this room |
| Returns | `PollInfo` with `status = active` |
| Errors | `pollNotFound` (not in this room), `invalidPollTransition` (not a draft / another poll active), `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden` |
| DB | poll → `active`; room `waiting → live` |
| Stream | will emit `pollStarted` (Phase 4) |

### `submitVote(String roomCode, String participantToken, int pollId, int optionId) → VoteReceipt` ✅
| | |
|---|---|
| Auth | participant of this room (the host cannot vote: `forbidden`) |
| Returns | `VoteReceipt { pollId, optionId, totalVotes, votedAt }`: total only, no per-option counts |
| Errors | `unauthorized`, `forbidden`, `roomNotFound`, `roomEnded`, `pollNotFound` (not in this room), `pollNotActive` (draft or revealed), `invalidOption` (option of another poll), `alreadyVoted` |
| DB | inserts one `vote`; PostgreSQL enforces one vote per participant per poll |
| Note | `totalVotes` is a snapshot at the moment of voting; use `RoomState.currentPollTotalVotes` or the stream for the live number |
| Stream | will emit a vote-count update (Phase 4) |
| UI tip | on `alreadyVoted`, call `getRoomState` and show the vote from `viewerVoteOptionId` |

### `revealResults`: *planned, Phase 4*
Agreed rules: before reveal, participants see only the total vote count; reveal closes voting.


## Models
- `RoomState { room, viewerRole, viewerParticipantId?, participants, currentPoll?, polls?, currentPollTotalVotes?, viewerVoteOptionId? }`
  - `currentPoll`: the active poll, else the most recently revealed one, else null. Never a draft.
  - `polls`: host only (null for participants): every poll, oldest first, drafts included.
  - `currentPollTotalVotes`: votes in `currentPoll` (null if no current poll).
  - `viewerVoteOptionId`: the caller's own vote in `currentPoll`; null if not voted, or for the host.
- `PollInfo { pollId, question, status: PollStatus(draft|active|revealed), options: List<PollOptionInfo>, createdAt, startedAt?, revealedAt? }`
- `PollOptionInfo { optionId, optionText, displayOrder }` (sorted by `displayOrder`)
- `RoomInfo { roomId, roomCode, roomName, status: RoomStatus(waiting|live|ended), createdAt, endedAt? }`
- `ParticipantInfo { participantId, nickname, joinedAt }` (ordered by join time)
