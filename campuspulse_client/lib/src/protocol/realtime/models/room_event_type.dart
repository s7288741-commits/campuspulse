/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// What happened in the room.
enum RoomEventType implements _isc.SerializableModel {
  /// First event of every stream: the full current state from PostgreSQL.
  snapshot,
  participantJoined,

  /// Host only: a draft poll was created, edited or moved in the queue.
  pollCreated,

  /// Host only: a draft was deleted. Carries pollId only.
  pollDeleted,
  pollStarted,

  /// Voting stopped without a reveal (host ended it, the timer ran out,
  /// or a new poll was started).
  pollClosed,

  /// A timer was added, paused or resumed. `poll.timer` has the new state.
  pollTimerChanged,

  /// A question was asked. Host and its author only.
  questionSubmitted,

  /// A question's status, pin or upvote count changed. Sent to whoever
  /// may see the question.
  questionChanged,

  /// A public question was hidden: other participants should drop it.
  /// Carries questionId only.
  questionRemoved,

  /// A vote was saved. Participants get the total; the host also gets
  /// live per-option results.
  voteCountChanged,
  resultsRevealed,

  /// Last event; the stream closes after it.
  roomEnded,
  participantRemoved,
  roomUpdated;

  static RoomEventType fromJson(String name) {
    switch (name) {
      case 'snapshot':
        return RoomEventType.snapshot;
      case 'participantJoined':
        return RoomEventType.participantJoined;
      case 'pollCreated':
        return RoomEventType.pollCreated;
      case 'pollDeleted':
        return RoomEventType.pollDeleted;
      case 'pollStarted':
        return RoomEventType.pollStarted;
      case 'pollClosed':
        return RoomEventType.pollClosed;
      case 'pollTimerChanged':
        return RoomEventType.pollTimerChanged;
      case 'questionSubmitted':
        return RoomEventType.questionSubmitted;
      case 'questionChanged':
        return RoomEventType.questionChanged;
      case 'questionRemoved':
        return RoomEventType.questionRemoved;
      case 'voteCountChanged':
        return RoomEventType.voteCountChanged;
      case 'resultsRevealed':
        return RoomEventType.resultsRevealed;
      case 'roomEnded':
        return RoomEventType.roomEnded;
      case 'participantRemoved':
        return RoomEventType.participantRemoved;
      case 'roomUpdated':
        return RoomEventType.roomUpdated;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "RoomEventType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
