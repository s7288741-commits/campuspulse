import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/validation/validators.dart';
import '../data/models.dart';
import 'qa_providers.dart';
import 'session_providers.dart';

/// Multi-step state changes shared by host and participant screens.
/// MOCK: these mutate local state. Each becomes a single backend call
/// at integration time (see docs/BACKEND_HANDOFF_FEATURE_EXPANSION.md).

/// Starts a poll in [roomId]. Only one poll runs at a time, so any live
/// poll is closed first and everyone's "voted" flag resets.
///
/// [durationSeconds] adds a voting timer that starts now; null means untimed.
///
/// Returns null, changing nothing, when the room is missing or has ended
/// (an ended room can never be reopened) or the content fails validation.
/// The backend must enforce the same rules; this is only the client check.
Poll? launchPoll(
  WidgetRef ref, {
  required String roomId,
  required String question,
  required List<String> options,
  int? durationSeconds,
}) {
  final room = ref.read(roomsProvider.notifier).byId(roomId);
  if (room == null || room.status == RoomStatus.ended) return null;
  if (Validators.pollQuestion(question) != null ||
      Validators.optionCount(options.length) != null ||
      Validators.pollOptionErrors(options).isNotEmpty ||
      Validators.pollDuration(durationSeconds) != null) {
    return null;
  }
  final polls = ref.read(pollsProvider.notifier);
  for (final p in ref.read(pollsProvider)) {
    if (p.roomId == roomId && p.status == PollStatus.live) {
      polls.setStatus(p.id, PollStatus.closed);
    }
  }
  ref.read(participantsProvider.notifier).resetVotesFor(roomId);
  final poll = polls.create(
    roomId: roomId,
    question: question,
    options: options,
    eligible: ref.read(participantsForRoomProvider(roomId)).length,
    timer: durationSeconds == null
        ? null
        : PollTimer.start(
            durationSeconds * 1000,
            ref.read(serverClockProvider).now(),
          ),
  );
  ref.read(roomsProvider.notifier).setStatus(roomId, RoomStatus.live);
  ref.read(currentPollIdProvider.notifier).set(poll.id);
  return poll;
}

enum VoteResult { accepted, closed, paused, alreadyVoted, invalidOption }

/// Records this device's vote. One vote per participant per poll, and only
/// while the poll is live and its timer (if any) is running.
/// The server repeats every one of these checks and has the final say.
VoteResult submitVote(
  WidgetRef ref, {
  required Poll poll,
  required String optionId,
  required String? participantId,
}) {
  // Read the freshest copy: the poll passed in may be a moment old.
  final current = ref.read(pollsProvider.notifier).byId(poll.id) ?? poll;
  final now = ref.read(serverClockProvider).now();
  final timer = current.timer;
  if (current.status != PollStatus.live || (timer?.isExpired(now) ?? false)) {
    closeExpiredPolls(ref);
    return VoteResult.closed;
  }
  if (timer?.isPaused ?? false) return VoteResult.paused;
  if (!current.options.any((o) => o.id == optionId)) {
    return VoteResult.invalidOption;
  }
  final votes = ref.read(submittedVotesProvider.notifier);
  if (votes.hasVoted(current.id)) return VoteResult.alreadyVoted;
  if (participantId != null &&
      !ref
          .read(ballotsProvider.notifier)
          .record(current.id, participantId, optionId)) {
    return VoteResult.alreadyVoted;
  }
  votes.submit(current.id, optionId);
  ref.read(pollsProvider.notifier).recordVote(current.id, optionId);
  if (participantId != null) {
    ref.read(participantsProvider.notifier).markVoted(participantId);
  }
  return VoteResult.accepted;
}

/// Reveals results to everyone. Works for a live poll or one whose voting
/// has already closed (timer expired or host ended it).
void revealResults(WidgetRef ref, String pollId) {
  final poll = ref.read(pollsProvider.notifier).byId(pollId);
  if (poll == null || poll.status == PollStatus.draft) return;
  ref.read(pollsProvider.notifier).setStatus(pollId, PollStatus.revealed);
}

/// Stops voting without revealing.
void endPoll(WidgetRef ref, String pollId) {
  final poll = ref.read(pollsProvider.notifier).byId(pollId);
  if (poll == null || poll.status != PollStatus.live) return;
  ref.read(pollsProvider.notifier).setStatus(pollId, PollStatus.closed);
}

/// Pauses a running timer. Voting is paused with it.
void pauseTimer(WidgetRef ref, String pollId) {
  final poll = ref.read(pollsProvider.notifier).byId(pollId);
  final timer = poll?.timer;
  if (poll == null || timer == null || poll.status != PollStatus.live) return;
  ref
      .read(pollsProvider.notifier)
      .setTimer(pollId, timer.pause(ref.read(serverClockProvider).now()));
}

void resumeTimer(WidgetRef ref, String pollId) {
  final poll = ref.read(pollsProvider.notifier).byId(pollId);
  final timer = poll?.timer;
  if (poll == null || timer == null || poll.status != PollStatus.live) return;
  ref
      .read(pollsProvider.notifier)
      .setTimer(pollId, timer.resume(ref.read(serverClockProvider).now()));
}

/// Adds a timer to a live poll that was launched without one.
bool startTimer(WidgetRef ref, String pollId, int seconds) {
  final poll = ref.read(pollsProvider.notifier).byId(pollId);
  if (poll == null ||
      poll.status != PollStatus.live ||
      poll.timer != null ||
      Validators.pollDuration(seconds) != null) {
    return false;
  }
  ref
      .read(pollsProvider.notifier)
      .setTimer(
        pollId,
        PollTimer.start(seconds * 1000, ref.read(serverClockProvider).now()),
      );
  return true;
}

/// Closes every live poll whose timer has run out.
/// MOCK: the server does this itself and pushes the change to everyone.
void closeExpiredPolls(WidgetRef ref) => _closeExpired(
  ref.read(pollsProvider),
  ref.read(pollsProvider.notifier),
  ref.read(serverClockProvider).now(),
);

void _closeExpired(List<Poll> polls, PollsNotifier notifier, DateTime now) {
  for (final p in polls) {
    if (p.status == PollStatus.live && (p.timer?.isExpired(now) ?? false)) {
      notifier.setStatus(p.id, PollStatus.closed);
    }
  }
}

/// Ends the room and closes anything still live in it.
void endRoom(WidgetRef ref, String roomId) {
  final polls = ref.read(pollsProvider.notifier);
  for (final p in ref.read(pollsProvider)) {
    if (p.roomId == roomId && p.status == PollStatus.live) {
      polls.setStatus(p.id, PollStatus.closed);
    }
  }
  ref.read(roomsProvider.notifier).setStatus(roomId, RoomStatus.ended);
}

// ---------------------------------------------------------------- Q&A ----

bool _roomOpen(WidgetRef ref, String roomId) {
  final room = ref.read(roomsProvider.notifier).byId(roomId);
  return room != null && room.status != RoomStatus.ended;
}

/// A participant asks a question. It starts as pending until the host acts.
QuestionSubmitResult? submitQuestion(
  WidgetRef ref, {
  required String roomId,
  required Participant? me,
  required String text,
}) {
  if (me == null || me.roomId != roomId || !_roomOpen(ref, roomId)) return null;
  return ref
      .read(questionsProvider.notifier)
      .submit(
        roomId: roomId,
        authorId: me.id,
        nickname: me.nickname,
        text: text,
      );
}

bool upvoteQuestion(WidgetRef ref, Question q, Participant? me) {
  if (me == null || me.roomId != q.roomId || !_roomOpen(ref, q.roomId)) {
    return false;
  }
  return ref.read(questionsProvider.notifier).upvote(q.id, me.id);
}

enum ModerationAction { approve, reject, hide, answer, pin }

/// Host moderation. Returns false if the room has ended or the change is not
/// allowed (for example pinning a fourth question).
bool moderateQuestion(WidgetRef ref, Question q, ModerationAction action) {
  if (!_roomOpen(ref, q.roomId)) return false;
  final n = ref.read(questionsProvider.notifier);
  switch (action) {
    case ModerationAction.approve:
      n.approve(q.id);
    case ModerationAction.reject:
      n.reject(q.id);
    case ModerationAction.hide:
      n.hide(q.id);
    case ModerationAction.answer:
      n.markAnswered(q.id);
    case ModerationAction.pin:
      return n.togglePin(q.id);
  }
  return true;
}
