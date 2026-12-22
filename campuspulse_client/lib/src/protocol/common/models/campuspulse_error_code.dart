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

/// Machine-readable error codes. The Flutter app switches on these to show
/// the right message; the `message` text is only a human-readable hint.
enum CampusPulseErrorCode implements _isc.SerializableModel {
  /// Input failed validation (empty/too long name, bad room-code format...).
  invalidInput,

  /// No room exists with that room code.
  roomNotFound,

  /// The room has ended; it accepts no new participants, polls or votes.
  roomEnded,

  /// Another participant in this room already uses that nickname.
  nicknameTaken,

  /// The credential (token) is missing, wrong, or not valid for this room.
  unauthorized,

  /// The caller is authenticated but not allowed to do this (e.g. a
  /// participant calling a host-only operation).
  forbidden,

  /// No poll with that id exists in this room.
  pollNotFound,

  /// The poll is not accepting votes.
  pollNotActive,

  /// The requested poll state change is not allowed (e.g. starting twice).
  invalidPollTransition,

  /// The option does not belong to this poll.
  invalidOption,

  /// This participant has already voted in this poll.
  alreadyVoted,

  /// Voting for this poll has stopped (closed, timer ran out, or revealed).
  votingClosed,

  /// The poll's timer is paused; votes are accepted again after resume.
  votingPaused,

  /// No such question in this room, or the caller may not see it.
  questionNotFound,

  /// An active question in this room already says the same thing.
  duplicateQuestion,

  /// This participant already has 3 questions waiting for the host.
  tooManyPending,
  alreadyUpvoted,

  /// Participants cannot upvote their own question.
  ownQuestion,

  /// At most 3 questions can be pinned in a room.
  pinLimitReached,

  /// That moderation action is not allowed from the question's status.
  invalidModeration,

  /// The room is locked by the host: it accepts no new participants.
  roomLocked,

  /// The host removed this participant from the room.
  participantRemoved,

  /// No participant with that id in this room.
  participantNotFound,

  /// "Next poll" was asked for, but the host has no saved draft left.
  noNextPoll,

  /// Too many requests from this device or connection in a short time.
  /// The message says how many seconds to wait.
  rateLimited;

  static CampusPulseErrorCode fromJson(String name) {
    switch (name) {
      case 'invalidInput':
        return CampusPulseErrorCode.invalidInput;
      case 'roomNotFound':
        return CampusPulseErrorCode.roomNotFound;
      case 'roomEnded':
        return CampusPulseErrorCode.roomEnded;
      case 'nicknameTaken':
        return CampusPulseErrorCode.nicknameTaken;
      case 'unauthorized':
        return CampusPulseErrorCode.unauthorized;
      case 'forbidden':
        return CampusPulseErrorCode.forbidden;
      case 'pollNotFound':
        return CampusPulseErrorCode.pollNotFound;
      case 'pollNotActive':
        return CampusPulseErrorCode.pollNotActive;
      case 'invalidPollTransition':
        return CampusPulseErrorCode.invalidPollTransition;
      case 'invalidOption':
        return CampusPulseErrorCode.invalidOption;
      case 'alreadyVoted':
        return CampusPulseErrorCode.alreadyVoted;
      case 'votingClosed':
        return CampusPulseErrorCode.votingClosed;
      case 'votingPaused':
        return CampusPulseErrorCode.votingPaused;
      case 'questionNotFound':
        return CampusPulseErrorCode.questionNotFound;
      case 'duplicateQuestion':
        return CampusPulseErrorCode.duplicateQuestion;
      case 'tooManyPending':
        return CampusPulseErrorCode.tooManyPending;
      case 'alreadyUpvoted':
        return CampusPulseErrorCode.alreadyUpvoted;
      case 'ownQuestion':
        return CampusPulseErrorCode.ownQuestion;
      case 'pinLimitReached':
        return CampusPulseErrorCode.pinLimitReached;
      case 'invalidModeration':
        return CampusPulseErrorCode.invalidModeration;
      case 'roomLocked':
        return CampusPulseErrorCode.roomLocked;
      case 'participantRemoved':
        return CampusPulseErrorCode.participantRemoved;
      case 'participantNotFound':
        return CampusPulseErrorCode.participantNotFound;
      case 'noNextPoll':
        return CampusPulseErrorCode.noNextPoll;
      case 'rateLimited':
        return CampusPulseErrorCode.rateLimited;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "CampusPulseErrorCode"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
