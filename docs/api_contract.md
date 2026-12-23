# CampusPulse API contract (for the Flutter app)

Generated client: `campuspulse_client`. Call as `client.<endpoint>.<method>(...)`.
Status: **every endpoint below is built and tested** (Phases 1–5c). The Flutter app in `CampusPulse_Frontend` uses them in live mode.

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
| `nicknameTaken` | Nickname used in this room (compared without case: `ada` is taken once `Ada` joined) |
| `unauthorized` | Token missing, wrong, or for another room |
| `forbidden` | Valid token, wrong role (e.g. participant calling a host action) |
| `pollNotFound`, `pollNotActive` (draft), `invalidPollTransition`, `invalidOption`, `alreadyVoted` | Poll/vote errors |
| `votingClosed` | The poll stopped taking votes (host closed it, timer ran out, or revealed) |
| `votingPaused` | The poll's timer is paused; try again after resume |
| `questionNotFound`, `duplicateQuestion`, `tooManyPending`, `alreadyUpvoted`, `ownQuestion`, `pinLimitReached`, `invalidModeration` | Q&A errors (see the qa endpoint) |
| `roomLocked` | The host locked the room: no new participants |
| `participantRemoved` | The host removed this participant (their calls and stream stop) |
| `participantNotFound` | No participant with that id in this room |
| `noNextPoll` | "Next poll" asked for, but no saved poll is left |
| `rateLimited` | Too many calls in a short time; `message` says how many seconds to wait |

Text input everywhere (room names, nicknames, questions, options) refuses control characters,
zero-width characters and text-direction overrides (`invalidInput`).

## Credentials: store them on the device
- `createRoom` returns `hostToken`; `joinRoom` returns `participantToken`.
- They are returned **once**. Save them (e.g. `shared_preferences`) together with the room code.
- On app start or reconnect: if a saved `(roomCode, token)` exists, call `getRoomState(roomCode, token)`.
  An `unauthorized` error means the saved token is stale: clear it and show the join screen.

## room endpoint

### `createRoom(String roomName, {String? description}) → RoomCreated` ✅
| | |
|---|---|
| Auth | none |
| Input | `roomName`: 1–60 characters after trimming; optional `description`: up to 140 characters (blank → none) |
| Returns | `hostToken`, `state: RoomState` (`viewerRole = host`) |
| Errors | `invalidInput` |
| DB | inserts `room` (status `waiting`) |
| QR | encode `state.room.roomCode` (6 chars, A–Z/2–9, no 0/O/1/I) |

### `previewRoom(String roomCode) → RoomInfo` ✅
| | |
|---|---|
| Auth | none (the room code is the invitation) |
| Purpose | show the room's name before the participant picks a nickname; does not join |
| Returns | `RoomInfo` only: no tokens, no participants, no polls, no questions |
| Errors | `invalidInput`, `roomNotFound` (an ended room is returned with `status = ended`) |

### `joinRoom(String roomCode, String nickname) → JoinResult` ✅
| | |
|---|---|
| Auth | none (the room code is the invitation) |
| Input | `roomCode`: case-insensitive, spaces ignored; `nickname`: 1–24 characters |
| Returns | `participantToken`, `participantId`, `state: RoomState` (`viewerRole = participant`) |
| Errors | `invalidInput`, `roomNotFound`, `roomEnded`, `nicknameTaken` |
| DB | inserts `participant` |
| Stream | everyone gets `participantJoined { participant, participantCount }` |

### `getRoomState(String roomCode, String token) → RoomState` ✅
| | |
|---|---|
| Auth | host token **or** participant token *of this room* |
| Returns | `RoomState` read from PostgreSQL, including `currentPoll` (and `polls` for the host) |
| Errors | `invalidInput`, `roomNotFound`, `unauthorized` |
| Use | app start, reconnect, late join, after any missed stream event |

### `endRoom(String roomCode, String hostToken) → RoomState` ✅
| | |
|---|---|
| Auth | host of this room |
| Returns | final `RoomState` (host view) |
| Effect | an active poll is closed and revealed (a poll the host had already closed stays closed); room → `ended`; after that, join / createPoll / startPoll / submitVote / revealResults all give `roomEnded`. Members can still read the room |
| Repeat | calling it again is harmless: same state, original `endedAt`, no second event |
| Errors | `roomNotFound`, `unauthorized`, `forbidden` |
| Stream | everyone gets `roomEnded { room }`, then every stream of the room closes |

### `streamRoom(String roomCode, String token) → Stream<RoomEvent>` ✅
| | |
|---|---|
| Auth | host token **or** participant token *of this room*; checked before any event is sent |
| Errors | delivered as a stream error before any event: `invalidInput`, `roomNotFound`, `unauthorized` |
| First event | always `snapshot { state: RoomState }`, the same data as `getRoomState` |
| Then | live events (table below), already filtered for the caller's role |
| End | closes after `roomEnded`; a stream opened on an ended room sends the snapshot and closes |
| Reconnect | just call `streamRoom` again: the new snapshot replaces anything missed |

| Event (`RoomEvent.type`) | Who receives it | Fields set |
|---|---|---|
| `snapshot` | the caller | `state` |
| `participantJoined` | everyone | `participant`, `participantCount` |
| `pollCreated` | **host only** | `poll`, `pollId` (also sent when a saved draft is edited or moved) |
| `pollDeleted` | **host only** | `pollId` (a saved draft was deleted) |
| `pollStarted` | everyone | `poll`, `pollId`, `totalVotes` (0) |
| `pollClosed` | everyone | `poll` (status `closed`), `pollId`; never results |
| `pollTimerChanged` | everyone | `poll` (with the new `timer`), `pollId` |
| `questionSubmitted` | host **and the author** only | `question` (pending) |
| `questionChanged` | whoever may see the question (public → everyone; otherwise host + author) | `question` (status, pin, upvote count; `viewerUpvoted` is null) |
| `questionRemoved` | other participants, when a public question is hidden | `questionId` only |
| `voteCountChanged` | everyone | `pollId`, `totalVotes`; **host only** also `results` |
| `resultsRevealed` | everyone | `poll`, `pollId`, `totalVotes`, `results` |
| `roomEnded` | everyone | `room` |

Every event also has `roomId`. Events never contain tokens or who voted for what.

**Client rule for `voteCountChanged`:** during a burst of votes two events can arrive out of order
(e.g. 5 then 4). Votes are never removed, so keep the event with the **highest `totalVotes`** for that
poll and ignore lower ones. `resultsRevealed`, `snapshot` and `getRoomState` are always exact.

## poll endpoint

Lifecycle (one way): `draft → active → closed → revealed`, or `active → revealed` directly.
At most **one active poll per room**: starting a poll closes the running one (`pollClosed` is sent first).

| Status | Votes | Participants see counts |
|---|---|---|
| `draft` | `pollNotActive` | poll not shown at all |
| `active` | accepted (`votingPaused` while the timer is paused) | total only |
| `closed` | `votingClosed` | total only |
| `revealed` | `votingClosed` | yes, final results |

**Timers.** A poll may have a timer (10–3600 s). `PollInfo.timer` is
`PollTimerInfo { durationMs, endsAt?, pausedRemainingMs?, serverNow }`: running → `endsAt` set; paused →
`endsAt` null and `pausedRemainingMs` set. To show the countdown, correct for the device clock:
`offset = serverNow − deviceNowWhenReceived`, `remaining = endsAt − (deviceNow + offset)`.
The server owns expiry: a vote after `endsAt` is refused on the spot, and the server closes the poll and sends
`pollClosed` (observed ~1 s after the end locally; 0.19–0.38 s at the device on Serverpod Cloud). Where the host runs no future calls (Cloud Starter plan) an in-process timer sends it. An active poll whose time is up is already shown as `closed`.

### `createPoll(String roomCode, String hostToken, String question, List<String> options) → PollInfo` ✅
| | |
|---|---|
| Auth | host of this room |
| Input | `question`: 1–200 chars; `options`: 2–6 items, each 1–80 chars, no duplicates (ignoring case); order kept |
| Returns | `PollInfo` with `status = draft` |
| Errors | `invalidInput`, `roomNotFound`, `roomEnded`, `unauthorized`, `forbidden` |
| DB | inserts `poll` + its `poll_option` rows in one transaction |
| Visibility | drafts are shown to the host only (`RoomState.polls`) |
| Stream | host only: `pollCreated { poll }` |

### `startPoll(String roomCode, String hostToken, int pollId, {int? durationSeconds}) → PollInfo` ✅
| | |
|---|---|
| Auth | host of this room |
| Input | `durationSeconds`: optional, 10–3600; adds a timer starting now |
| Returns | `PollInfo` with `status = active`, `eligibleCount` (participants in the room now), `timer` |
| Errors | `invalidInput` (duration), `pollNotFound` (not in this room), `invalidPollTransition` (not a draft), `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden` |
| DB | a running poll → `closed`; this poll → `active`; room `waiting → live` |
| Stream | `pollClosed` for the previous poll (if any), then `pollStarted { poll, totalVotes: 0 }` |

### `launchPoll(String roomCode, String hostToken, String question, List<String> options, {int? durationSeconds}) → PollInfo` ✅
`createPoll` + `startPoll` in **one transaction**: either the poll exists and runs, or nothing was saved.
Same inputs, errors and events as those two (no `pollCreated`: the poll is never a draft anyone sees).
The frontend's "launch" button should use this.

### `endPoll(String roomCode, String hostToken, int pollId) → PollInfo` ✅
| | |
|---|---|
| Auth | host of this room |
| Effect | `active → closed`: voting stops, results stay hidden from participants until `revealResults` |
| Repeat | on a closed poll (or one whose timer just ran out) it returns the poll, no error |
| Errors | `invalidPollTransition` (draft or revealed), `pollNotFound`, `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden` |
| Stream | everyone gets `pollClosed` |

### `pauseTimer` / `resumeTimer(String roomCode, String hostToken, int pollId) → PollInfo` ✅
Pause keeps the time left (`pausedRemainingMs`); votes get `votingPaused`. Resume continues from it.
Errors: `invalidPollTransition` (poll not running, no timer, already paused / not paused), plus room and credential
errors. Stream: everyone gets `pollTimerChanged`.

### `startTimer(String roomCode, String hostToken, int pollId, int durationSeconds) → PollInfo` ✅
Adds a timer (10–3600 s, starting now) to a running poll that has none. Errors: `invalidInput`,
`invalidPollTransition` (not running or already timed), plus the usual ones. Stream: `pollTimerChanged`.

### `submitVote(String roomCode, String participantToken, int pollId, int optionId) → VoteReceipt` ✅
| | |
|---|---|
| Auth | participant of this room (the host cannot vote: `forbidden`) |
| Returns | `VoteReceipt { pollId, optionId, totalVotes, votedAt }`: total only, no per-option counts |
| Errors | `unauthorized`, `forbidden`, `roomNotFound`, `roomEnded`, `pollNotFound` (not in this room), `pollNotActive` (draft), `votingClosed` (closed, time up, or revealed), `votingPaused`, `invalidOption` (option of another poll), `alreadyVoted` |
| DB | inserts one `vote`; PostgreSQL enforces one vote per participant per poll |
| Note | `totalVotes` is a snapshot at the moment of voting; use `RoomState.currentPollTotalVotes` or the stream for the live number |
| Stream | `voteCountChanged`: participants get `{ pollId, totalVotes }`; the host also gets `results` (live per-option counts). A rejected vote emits nothing |
| UI tip | on `alreadyVoted`, call `getRoomState` and show the vote from `viewerVoteOptionId` |

### `revealResults(String roomCode, String hostToken, int pollId) → PollResults` ✅
| | |
|---|---|
| Auth | host of this room |
| Returns | final `PollResults`, counted from the `vote` table |
| Effect | poll `active` or `closed` → `revealed`; **voting ends**: votes already in progress are counted, later ones get `votingClosed` |
| Errors | `pollNotFound` (not in this room), `invalidPollTransition` (draft or already revealed), `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden` |
| Stream | everyone gets `resultsRevealed` with the same results |
| After | the host can start the next poll |

### `getPollResults(String roomCode, String token, int pollId) → PollResults` ✅
| | |
|---|---|
| Auth | host token **or** participant token *of this room* |
| Host | any poll of the room, live counts included (rebuilds poll history after a reload) |
| Participant | only a `revealed` poll; otherwise `forbidden` (same rule as the stream) |
| Effect | none: read-only, counted from the `vote` table; works in an ended room |
| Errors | `invalidInput`, `roomNotFound`, `pollNotFound` (also for a poll of another room), `unauthorized`, `forbidden` |

## qa endpoint (`client.qa`)

Statuses: `pending` (host + author see it) → `approved` / `answered` (public) · `rejected` / `hidden` (host + author).
Participants see public questions plus their own; the host sees all. `RoomState.questions` and every stream
event follow the same rule.

### `submitQuestion(String roomCode, String participantToken, String text) → QuestionInfo` ✅
| | |
|---|---|
| Auth | participant of this room (host: `forbidden`) |
| Input | 8–200 characters after trimming; no hidden characters |
| Rules | refused as `duplicateQuestion` if an active (not rejected/hidden) question in the room has the same text, ignoring case, spacing and trailing `?!.`; at most **3 pending** per participant (`tooManyPending`) |
| Errors | `invalidInput`, `duplicateQuestion`, `tooManyPending`, `roomEnded`, `roomNotFound`, `unauthorized`, `forbidden` |
| Stream | host and author: `questionSubmitted` |

### `listQuestions(String roomCode, String token) → List<QuestionInfo>` ✅
Host or participant. Pinned first, then most upvoted, then oldest. `viewerUpvoted` set for participants.
Works in an ended room. Errors: `roomNotFound`, `unauthorized`.

### `upvoteQuestion(String roomCode, String participantToken, int questionId) → QuestionInfo` ✅
| | |
|---|---|
| Rules | once per participant (PostgreSQL unique index); not your own; only public questions |
| Errors | `questionNotFound` (also for a question you may not see), `ownQuestion`, `alreadyUpvoted`, `roomEnded`, `unauthorized`, `forbidden` (host) |
| Stream | everyone: `questionChanged` with the new count |

### `moderateQuestion(String roomCode, String hostToken, int questionId, QuestionAction action) → QuestionInfo` ✅
| Action | Allowed from | Result |
|---|---|---|
| `approve` | pending, rejected, hidden | approved |
| `reject` | pending | rejected |
| `answer` | approved | answered |
| `hideQuestion` | approved, answered | hidden, unpinned (named so because `hide` is reserved in Dart) |
| `pin` / `unpin` | approved, answered | pinned / not; at most **3 pinned** per room (`pinLimitReached`) |

Anything else: `invalidModeration`. Other errors: `questionNotFound`, `roomEnded`, `unauthorized`, `forbidden`.
Stream: host and author get `questionChanged`; others get `questionChanged` if the question is public, or
`questionRemoved` if it was public and no longer is.

## Added in the completion pass

### room
- `setRoomLock(String roomCode, String hostToken, bool locked) → RoomInfo` ✅ host only.
  Errors: `roomNotFound`, `roomEnded`, `unauthorized`, `forbidden`.
- `removeParticipant(String roomCode, String hostToken, int participantId) → RoomState` ✅ host only.
  If the person had not answered the live poll, that poll's eligible count drops by one.
  Errors: `participantNotFound`, `unauthorized`, `forbidden`.

### poll
- `createPoll` / `launchPoll` take `{PollKind? kind, int? correctOption, int? ratingMin, int? ratingMax}` ✅
  `choice` (default) and `multiChoice`: 2-6 options. `quiz`: 2-6 options and `correctOption`
  (index), hidden from participants until reveal. `rating`: no options; scale `ratingMin`
  (default 1) to `ratingMax` (default 5) within 0-10. `wordCloud`: no options.
  `createPoll` also takes `int? durationSeconds` (10-3600): kept with the draft, used when it starts.
- `updateDraftPoll(String roomCode, String hostToken, int pollId, String question, List<String> options, {kind, correctOption, ratingMin, ratingMax, durationSeconds}) → PollInfo` ✅
  Rewrites a saved draft in place; no `durationSeconds` makes it untimed. Errors as `createPoll`,
  plus `pollNotFound`, `invalidPollTransition` (already started). A quiz must be sent with
  `correctOption` again: the server never returns the right answer before reveal, not even to the host.
- `deleteDraftPoll(String roomCode, String hostToken, int pollId)` ✅ drafts only; same errors.
- `reorderDraftPolls(String roomCode, String hostToken, List<int> pollIds) → List<PollInfo>` ✅
  Every draft exactly once, in the new order; otherwise `invalidInput`.
- `startNextPoll(String roomCode, String hostToken, int afterPollId, {int? durationSeconds}) → PollInfo` ✅
  Starts the first saved draft in queue order (`PollInfo.queuePosition`), with its saved timer unless
  `durationSeconds` is given. Calling it twice for the same `afterPollId` starts one poll.
  Errors: `noNextPoll`, `invalidPollTransition`, `roomEnded`.
- `submitChoices(String roomCode, String participantToken, int pollId, List<int> optionIds) → VoteReceipt` ✅
  multiChoice only. Errors as `submitVote`, plus `invalidInput` (empty or repeated ids).
- `submitText(String roomCode, String participantToken, int pollId, String text) → VoteReceipt` ✅
  wordCloud only: up to 3 words, 30 characters; compared without case. Errors as `submitVote`.

### quiz (`client.quiz`)
- `getLeaderboard(String roomCode, String token) → Leaderboard` ✅ host or participant.
  Points from revealed quizzes only (1 right, 0 wrong), competition ranking (1, 1, 3).

### report (`client.report`), host only
- `getAnalytics(String roomCode, String hostToken) → RoomAnalytics` ✅ joined, removed, answered at
  least one, total answers, answers per person (index = polls answered), and per started poll:
  number, question, kind, status, eligible, answered, start time.
- `exportAnswersCsv(String roomCode, String hostToken) → CsvFile` ✅ `fileName`, `content`, `rows`.
  Columns: `room_id, room_code, poll_id, poll_number, poll_type, question, participant_nickname,
  participant_status, response, quiz_points, poll_started_at, answered_at` (UTC, ISO 8601).
  RFC 4180 quoting; text a spreadsheet would run as a formula is prefixed with `'`.

### Rate limits (all endpoints)
Per network address: `createRoom` 10 per 10 minutes; `previewRoom` + `joinRoom` 1200 per minute;
all calls 3000 per minute. Per credential: answers 30, questions and upvotes 20, host actions 240,
reads 240, reports 120 per minute. Over the limit: `rateLimited`.

## Models
- `RoomState { room, viewerRole, viewerParticipantId?, participants, currentPoll?, polls?, currentPollTotalVotes?, viewerVoteOptionId?, currentPollResults?, questions }`
  - `currentPoll`: the active poll, else the most recently started one (closed or revealed), else null. Never a draft.
  - `polls`: host only (null for participants): every poll, oldest first, drafts included.
  - `currentPollTotalVotes`: votes in `currentPoll` (null if no current poll).
  - `viewerVoteOptionId`: the caller's own vote in `currentPoll`; null if not voted, or for the host.
  - `currentPollResults`: host: always (live counts); participants: only once `currentPoll` is revealed, otherwise null.
  - `questions`: the questions the caller may see, in display order.
- `PollResults { pollId, totalVotes, options: List<OptionResult> }`
- `OptionResult { optionId, optionText, displayOrder, votes, percentage }` (display order; `percentage` has one decimal and
  the options always add up to exactly 100.0 when there is at least one vote, all 0.0 when there are none)
- `RoomEvent { type: RoomEventType, roomId, state?, participant?, participantCount?, poll?, pollId?, totalVotes?, results?, room?, question?, questionId? }`
- `PollInfo { pollId, question, status: PollStatus(draft|active|closed|revealed), options: List<PollOptionInfo>, createdAt, startedAt?, closedAt?, revealedAt?, eligibleCount, timer: PollTimerInfo? }`
- `PollTimerInfo { durationMs, endsAt?, pausedRemainingMs?, serverNow }`
- `QuestionInfo { questionId, authorParticipantId, authorNickname, text, status: QuestionStatus, pinned, upvotes, createdAt, viewerUpvoted? }`
- `PollOptionInfo { optionId, optionText, displayOrder }` (sorted by `displayOrder`)
- `RoomInfo { roomId, roomCode, roomName, description?, status: RoomStatus(waiting|live|ended), createdAt, endedAt? }`
- `ParticipantInfo { participantId, nickname, joinedAt }` (ordered by join time)
