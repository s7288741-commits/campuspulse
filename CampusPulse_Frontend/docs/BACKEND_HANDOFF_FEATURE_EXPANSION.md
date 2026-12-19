# Backend handoff: Q&A, Leaderboard, Session Timer, Analytics & Export

Frontend status: all four features are built against **local, in-memory mock state**. Nothing here talks to a server. This document is the contract the Serverpod backend should meet so the mock providers can be swapped for real endpoints and streams without changing the screens.

Anything labelled **mock-only** exists to demo the UI and must not be ported.

## 0. Ground rules

- **The client is never the authority.** Every rule the frontend applies (one vote, one upvote, timer expiry, points, pin limit, moderation) is a UX convenience. The server must enforce all of them.
- **Role and membership come from the authenticated session**, never from a request field. The frontend route guards are navigation only.
- All timestamps are **UTC, server-generated**. Never trust a client clock.
- Participants may only ever receive: nickname, own id, counts, and the entries listed below. No participant ever receives another participant's ballot, or the host's moderation notes.

### Mock-only pieces (do not port)
`MockSimulation` (fake joins/votes, 400 ms expiry timer), `DemoControls` (gated by `GATHERLY_DEMO_CONTROLS`), in-memory notifiers (`PollsNotifier`, `BallotsNotifier`, `QuestionsNotifier`, `LeaderboardOffNotifier`), `ServerClock` offset fixed at zero, `MockData` seeds.

## 1. Shared models (Dart, Serverpod `.spy.yaml` shape)

```yaml
# PollTimer (embedded in Poll, nullable)
class: PollTimer
fields:
  durationMs: int          # total length, 10_000..3_600_000
  endsAtUtc: DateTime?     # null while paused
  pausedRemainingMs: int?  # set only while paused
```
```yaml
class: Question
table: question
fields:
  roomId: int, relation(parent=room, onDelete=Cascade)
  authorParticipantId: int, relation(parent=participant, onDelete=Cascade)
  text: String             # 8..200 chars after normalising
  textKey: String          # normalised dedupe key (see 3.3)
  status: QuestionStatus   # pending|approved|answered|rejected|hidden
  pinned: bool
  createdAt: DateTime
  moderatedAt: DateTime?
  moderatedByUserId: int?
indexes:
  question_room_status_idx: roomId, status
  question_room_key_unq: roomId, textKey   # partial: status not in (rejected, hidden)
```
```yaml
class: QuestionUpvote
table: question_upvote
fields:
  questionId: int, relation(parent=question, onDelete=Cascade)
  participantId: int, relation(parent=participant, onDelete=Cascade)
  createdAt: DateTime
indexes:
  question_upvote_unq: questionId, participantId, unique=true
```
```yaml
class: Ballot          # one row per participant per poll
table: ballot
fields:
  pollId: int, relation(parent=poll, onDelete=Cascade)
  participantId: int, relation(parent=participant, onDelete=Cascade)
  optionId: int, relation(parent=poll_option)
  castAt: DateTime       # server time
indexes:
  ballot_unq: pollId, participantId, unique=true
```
```yaml
class: RoomSettings   # one row per room (or columns on Room)
fields:
  roomId: int, unique
  leaderboardEnabled: bool   # default true
```
Poll gains `PollTimer? timer` and `eligibleCount: int` (participants present when the poll launched; needed so response rate is stable even if people leave).

### Enums
`QuestionStatus { pending, approved, answered, rejected, hidden }`  
`QuestionSubmitResult { accepted, invalid, duplicate, tooManyPending }`  
`VoteResult { accepted, closed, paused, alreadyVoted, invalidOption }`

## 2. Live Session Timer

### Contract
Every poll payload that carries a timer also carries `serverNowUtc`. The client computes `offset = serverNowUtc - deviceNowAtReceipt` (`ServerClock.sync`) and derives remaining time as `endsAtUtc - (deviceNow + offset)`. There is no local countdown state, so refresh, reconnect and extra devices all converge from the same payload.

While paused, `endsAtUtc` is null and `pausedRemainingMs` holds the remainder. Resume sets `endsAtUtc = serverNow + pausedRemainingMs`.

### Endpoints (`PollEndpoint`, host only unless stated)
| Method | Input | Behaviour |
|---|---|---|
| `launchPoll(roomId, question, options[], durationSeconds?)` | | Rejects ended room, invalid content, `durationSeconds` outside 10..3600. Closes any live poll in the room. Sets `endsAtUtc = now + duration`. |
| `pauseTimer(pollId)` | | Only `live` + running. `pausedRemainingMs = max(0, endsAt - now)`; `endsAt = null`. |
| `resumeTimer(pollId)` | | Only paused. |
| `startTimer(pollId, seconds)` | | Adds a timer to an untimed live poll. |
| `endPoll(pollId)` | | live → closed. |
| `revealResults(pollId)` | | live or closed → revealed. |
| `submitVote(pollId, optionId)` (participant) | | See below. |

### `submitVote` server rules (in this order)
1. Caller is a member of the poll's room → else `unauthorized`.
2. Poll status is `live`; if the timer has expired (`now >= endsAt`) transition to `closed` and return `closed`.
3. Timer paused → `paused`.
4. Option belongs to the poll → else `invalidOption`.
5. Insert into `ballot` inside a transaction; unique violation → `alreadyVoted`.
6. Update counts; publish `PollUpdated`.

### Expiry
The server owns expiry: a scheduled future call (Serverpod `FutureCall`) per timer, plus the lazy check in step 2 as a safety net. Closing emits `PollClosed`. Results stay hidden from participants until `revealed`.

### Stream events
`PollLaunched`, `PollTimerChanged(pollId, timer, serverNowUtc)`, `PollClosed`, `PollRevealed`. Send the current poll + `serverNowUtc` as the first message on (re)connect.

## 3. Live Feedback & Q&A

### 3.1 Endpoints (`QaEndpoint`)
| Method | Role | Notes |
|---|---|---|
| `submitQuestion(roomId, text)` | participant | Returns `QuestionSubmitResult`. |
| `listQuestions(roomId)` | both | Participant: public (approved/answered) from everyone plus own questions in any status. Host: all. |
| `upvote(questionId)` | participant | Returns bool/error. |
| `moderate(questionId, action)` | host | `approve, reject, hide, answer, pin, unpin`. |

### 3.2 Visibility
Participants see approved and answered questions from the room, with nickname, text, upvote count, `pinned`, and whether they upvoted. They additionally see **their own** questions with status. `rejected` and `hidden` are never sent to other participants.

### 3.3 Validation
- `text`: trim, collapse whitespace, reject control / zero-width / bidi characters (`Validators.hasUnsafeChars`), length 8..200.
- Duplicate key: lowercase, collapse whitespace, strip trailing `?!.`. Reject if an active (not rejected/hidden) question in the room has the same key.
- At most **3 pending questions per participant**.
- Closed (ended) rooms reject submit, upvote and moderation.

### 3.4 Upvote rules
Unique `(questionId, participantId)`. No self-upvote. Only on public questions. Add-only (no un-vote). Return `alreadyUpvoted` / `ownQuestion` / `notVisible` as typed errors.

### 3.5 Moderation rules
`approve` from pending/rejected; `reject` only from pending; `answer` from approved; `hide` from approved/answered (clears `pinned`); restore hidden → approved. Max **3 pinned** per room, only public questions can be pinned.

### 3.6 Stream events
`QuestionSubmitted` (host only), `QuestionChanged(question)` (status, pin, upvote count), delivered per role as in 3.2.

## 4. Engagement Leaderboard

Points are computed **on the server**, deterministically, from persisted ballots and questions. The client implementation (`computeLeaderboard`, `EngagementRules`) is the reference; the server must produce identical numbers.

| Rule | Points |
|---|---|
| Answering a poll | +10 (one per poll, ever) |
| Choosing the top answer on a poll that is no longer live (ties: every tied top option counts) | +5 |
| Streak bonus: consecutive polls answered, `(run-1)*2`, cap 6, overall scope only | up to +6 |
| Approved or answered question, cap 3 questions | +5 each |

A participant is "eligible" for a poll if they joined before it launched or have a ballot for it.

Ranking: points desc, polls answered desc, nickname asc. Equal points share a rank (competition ranking). `movement` = previous rank − current rank, where previous rank is computed before the latest poll that has ballots.

### Endpoints / events
- `getLeaderboard(roomId, pollId?)` → `List<LeaderboardEntry>` (`participantId, nickname, rank, points, pollsAnswered, pollsEligible, majorityHits, streak, participationPoints, majorityPoints, streakPoints, questionPoints, movement`). Participants get the same list; ids are opaque per-room ids. Do not include join times, devices or ballots.
- `setLeaderboardEnabled(roomId, bool)` (host). When disabled, participant calls return `leaderboardDisabled`.
- Stream: `LeaderboardChanged(roomId)` (clients refetch) or push the full list. Recompute on ballot insert, question status change and poll close.

Anti-abuse: one ballot per participant per poll (DB unique), question points capped, pending/rejected/hidden questions earn nothing. Scores are scoped to the room and discarded with it.

## 5. Session Analytics & Export

### 5.1 Computation
Computed from persisted rows only; never cached values from the client.

- `totalParticipants`: participants who joined the room.
- `activeParticipants`: with ≥ 1 ballot.
- `totalPolls`, `totalVotes` (= ballot count).
- Per poll: `votes`, `eligible` (stored at launch), `responseRate = votes / eligible` (0 when eligible is 0), `unanswered = max(0, eligible - votes)`, per-option counts and shares.
- `avgResponseRate`: mean of per-poll response rates. `engagementRate = active / total`.
- `answersPerParticipant`: histogram, index = polls answered.
- Trend: per-poll response rate in launch order.

Unanswered is a **count only**. Never return names of non-responders.

### 5.2 Endpoints (host only)
- `getSessionAnalytics(roomId)` → `SessionAnalytics`
- `getPollAnalytics(pollId)` → `PollStat`
- `exportCsv(roomId, kind, pollId?)` → `{fileName, content, rows}` where `kind ∈ sessionAnalytics | sessionSummary | pollResults`.

The client currently builds CSV locally (`CsvExport`); for production prefer server-generated files so the export uses authorized, persisted data. If kept client-side, the same rules apply:
- Header row always present; empty datasets produce a header only and the UI disables download.
- Cells are quoted per RFC 4180, rows joined with `\r\n`.
- **CSV injection**: cells beginning with `= + - @ TAB CR` get a leading `'`.
- File name: `campuspulse_{room-slug}_{CODE}_{kind}_{yyyymmdd}.csv`. UTF-8, with BOM for Excel.

The client also builds a PDF session report (`PdfReport`, `pdf` package) with the same figures. It is a demo convenience: for production, generate PDFs server-side from persisted data, with a font that covers the audience's scripts (the client uses built-in Latin-1 fonts and shows other characters as `?`).

## 6. Permissions summary

| Action | Host (room owner) | Participant (in room) | Anonymous |
|---|---|---|---|
| Launch / pause / resume / end / reveal poll | ✔ | ✘ | ✘ |
| Vote | ✘ | ✔ once | ✘ |
| Submit question, upvote | ✘ | ✔ | ✘ |
| Moderate questions | ✔ | ✘ | ✘ |
| See all questions | ✔ | public + own | ✘ |
| View leaderboard | ✔ | ✔ unless disabled | ✘ |
| Toggle leaderboard | ✔ | ✘ | ✘ |
| Analytics and export | ✔ | ✘ | ✘ |

Streams are subscribed per room; the server must check membership and role on subscribe and filter each event per role (see 3.2).

## 7. Error responses
Use typed Serverpod exceptions with stable codes: `unauthorized`, `roomEnded`, `roomNotFound`, `pollNotFound`, `invalidInput(field, message)`, `duplicateQuestion`, `tooManyPending`, `pinLimitReached`, `alreadyVoted`, `votingClosed`, `votingPaused`, `alreadyUpvoted`, `ownQuestion`, `leaderboardDisabled`. Never return stack traces or internal ids in messages; the client shows its own friendly copy per code.

## 8. Integration checklist for the frontend swap
1. Replace the notifiers in `lib/state/*` with providers backed by the generated client; keep the provider names so screens do not change.
2. Call `serverClockProvider.notifier.sync(serverNowUtc)` on every poll payload.
3. Remove `MockSimulation` and the `closeExpiredPolls` timer; rely on `PollClosed`.
4. Turn off `GATHERLY_DEMO_CONTROLS` and remove the "Demo data" banner in `AnalyticsScreen` once figures come from the server.
5. Keep the client-side validators for fast feedback, but treat server validation as authoritative.

## 9. Known gaps
- PDF report downloads on web only, uses built-in Latin-1 fonts, and draws simple bars rather than the fl_chart visuals. CSV downloads on web and copies to the clipboard elsewhere.
- No persistence: reloading the page resets the mock session.
- Multi-device behaviour is only *derivable* from the server-clock design; it was not exercised here because there is no backend.
