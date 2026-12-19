import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_data.dart';
import '../core/validation/validators.dart';
import '../data/models.dart';

/// Frontend-only application state backed by mock data.
/// Each notifier is the seam where the Serverpod client plugs in later.

class RoleNotifier extends Notifier<UserRole> {
  @override
  UserRole build() => UserRole.none;
  void set(UserRole role) => state = role;
}

final roleProvider = NotifierProvider<RoleNotifier, UserRole>(RoleNotifier.new);

/// Code typed on the join screen, waiting for a nickname.
class PendingRoomCodeNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? code) => state = code;
}

final pendingRoomCodeProvider =
    NotifierProvider<PendingRoomCodeNotifier, String?>(
      PendingRoomCodeNotifier.new,
    );

class RoomsNotifier extends Notifier<List<Room>> {
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final _random = Random();

  @override
  List<Room> build() => MockData.rooms();

  Room? byId(String id) {
    for (final r in state) {
      if (r.id == id) return r;
    }
    return null;
  }

  Room? byCode(String code) {
    final c = code.trim().toUpperCase();
    for (final r in state) {
      if (r.code == c) return r;
    }
    return null;
  }

  String _newCode() {
    while (true) {
      final code = List.generate(
        6,
        (_) => _alphabet[_random.nextInt(_alphabet.length)],
      ).join();
      if (byCode(code) == null) return code;
    }
  }

  Room create({required String name, String description = ''}) {
    final room = Room(
      id: 'room-${DateTime.now().microsecondsSinceEpoch}',
      name: Validators.normalize(name),
      code: _newCode(),
      description: Validators.normalize(description),
      status: RoomStatus.waiting,
      createdAt: DateTime.now(),
    );
    state = [room, ...state];
    return room;
  }

  void setStatus(String id, RoomStatus status) {
    state = [
      for (final r in state) r.id == id ? r.copyWith(status: status) : r,
    ];
  }
}

final roomsProvider = NotifierProvider<RoomsNotifier, List<Room>>(
  RoomsNotifier.new,
);

class CurrentRoomIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final currentRoomIdProvider = NotifierProvider<CurrentRoomIdNotifier, String?>(
  CurrentRoomIdNotifier.new,
);

final currentRoomProvider = Provider<Room?>((ref) {
  final id = ref.watch(currentRoomIdProvider);
  final rooms = ref.watch(roomsProvider);
  for (final r in rooms) {
    if (r.id == id) return r;
  }
  return null;
});

class ParticipantsNotifier extends Notifier<List<Participant>> {
  @override
  List<Participant> build() => MockData.participants();

  Participant add(String roomId, String nickname) {
    final p = Participant(
      id: 'p-${DateTime.now().microsecondsSinceEpoch}',
      roomId: roomId,
      nickname: Validators.normalize(nickname),
      joinedAt: DateTime.now(),
    );
    state = [...state, p];
    return p;
  }

  void markVoted(String id) {
    state = [
      for (final p in state) p.id == id ? p.copyWith(hasVoted: true) : p,
    ];
  }

  void resetVotesFor(String roomId) {
    state = [
      for (final p in state)
        p.roomId == roomId ? p.copyWith(hasVoted: false) : p,
    ];
  }

  void remove(String id) {
    state = [
      for (final p in state)
        if (p.id != id) p,
    ];
  }
}

final participantsProvider =
    NotifierProvider<ParticipantsNotifier, List<Participant>>(
      ParticipantsNotifier.new,
    );

/// Participants of one room.
final participantsForRoomProvider = Provider.family<List<Participant>, String>(
  (ref, roomId) => [
    for (final p in ref.watch(participantsProvider))
      if (p.roomId == roomId) p,
  ],
);

/// Headcount: live rooms count joined people, ended rooms keep their total.
final roomParticipantCountProvider = Provider.family<int, String>((
  ref,
  roomId,
) {
  final room = ref.watch(
    roomsProvider.select((rooms) {
      for (final r in rooms) {
        if (r.id == roomId) return r;
      }
      return null;
    }),
  );
  if (room == null) return 0;
  final joined = ref.watch(participantsForRoomProvider(roomId)).length;
  return room.status == RoomStatus.ended && joined == 0
      ? room.participantCount
      : joined;
});

/// The participant using this device (participant journey only).
class NicknameNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? nickname) => state = nickname;
}

final nicknameProvider = NotifierProvider<NicknameNotifier, String?>(
  NicknameNotifier.new,
);

/// Id of the participant using this device.
class CurrentParticipantIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final currentParticipantIdProvider =
    NotifierProvider<CurrentParticipantIdNotifier, String?>(
      CurrentParticipantIdNotifier.new,
    );

class PollsNotifier extends Notifier<List<Poll>> {
  @override
  List<Poll> build() => MockData.polls();

  Poll? byId(String id) {
    for (final p in state) {
      if (p.id == id) return p;
    }
    return null;
  }

  Poll create({
    required String roomId,
    required String question,
    required List<String> options,
    int eligible = 0,
    PollTimer? timer,
  }) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final poll = Poll(
      id: 'poll-$stamp',
      roomId: roomId,
      question: Validators.normalize(question),
      status: PollStatus.live,
      createdAt: DateTime.now(),
      eligible: eligible,
      timer: timer,
      options: [
        for (var i = 0; i < options.length; i++)
          PollOption(
            id: 'o-$stamp-$i',
            label: Validators.normalize(options[i]),
          ),
      ],
    );
    state = [poll, ...state];
    return poll;
  }

  void setStatus(String id, PollStatus status) {
    state = [
      for (final p in state) p.id == id ? p.copyWith(status: status) : p,
    ];
  }

  void setTimer(String id, PollTimer? timer) {
    state = [
      for (final p in state)
        p.id == id
            ? (timer == null
                  ? p.copyWith(clearTimer: true)
                  : p.copyWith(timer: timer))
            : p,
    ];
  }

  void recordVote(String pollId, String optionId) {
    state = [
      for (final p in state)
        if (p.id == pollId)
          p.copyWith(
            options: [
              for (final o in p.options)
                o.id == optionId ? o.copyWith(votes: o.votes + 1) : o,
            ],
          )
        else
          p,
    ];
  }
}

final pollsProvider = NotifierProvider<PollsNotifier, List<Poll>>(
  PollsNotifier.new,
);

class CurrentPollIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final currentPollIdProvider = NotifierProvider<CurrentPollIdNotifier, String?>(
  CurrentPollIdNotifier.new,
);

final currentPollProvider = Provider<Poll?>((ref) {
  final id = ref.watch(currentPollIdProvider);
  final polls = ref.watch(pollsProvider);
  for (final p in polls) {
    if (p.id == id) return p;
  }
  return null;
});

/// The poll currently accepting votes in the active room, if any.
final livePollProvider = Provider<Poll?>((ref) {
  final roomId = ref.watch(currentRoomIdProvider);
  for (final p in ref.watch(pollsProvider)) {
    if (p.roomId == roomId && p.status == PollStatus.live) return p;
  }
  return null;
});

/// Option the participant has highlighted but not yet submitted.
class SelectedOptionNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? optionId) => state = optionId;
}

final selectedOptionProvider =
    NotifierProvider<SelectedOptionNotifier, String?>(
      SelectedOptionNotifier.new,
    );

/// pollId -> optionId already submitted from this device.
class SubmittedVotesNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  bool hasVoted(String pollId) => state.containsKey(pollId);

  void submit(String pollId, String optionId) {
    if (state.containsKey(pollId)) return; // one vote per poll
    state = {...state, pollId: optionId};
  }
}

final submittedVotesProvider =
    NotifierProvider<SubmittedVotesNotifier, Map<String, String>>(
      SubmittedVotesNotifier.new,
    );

/// Who answered each poll: pollId -> participantId -> optionId.
/// One entry per participant per poll; later attempts are ignored.
/// MOCK: the server owns this and enforces uniqueness with a constraint.
class BallotsNotifier extends Notifier<Map<String, Map<String, String>>> {
  @override
  Map<String, Map<String, String>> build() => MockData.ballots();

  bool hasVoted(String pollId, String participantId) =>
      state[pollId]?.containsKey(participantId) ?? false;

  /// Returns false if this participant already answered the poll.
  bool record(String pollId, String participantId, String optionId) {
    if (hasVoted(pollId, participantId)) return false;
    state = {
      ...state,
      pollId: {...?state[pollId], participantId: optionId},
    };
    return true;
  }
}

final ballotsProvider =
    NotifierProvider<BallotsNotifier, Map<String, Map<String, String>>>(
      BallotsNotifier.new,
    );

/// Offset between the server clock and this device. Every countdown reads
/// "now" through this, so a skewed device clock cannot change the timer.
/// MOCK: the offset is zero. The backend sends a server timestamp with each
/// timer update and [sync] stores the difference.
class ServerClock {
  const ServerClock([this.offset = Duration.zero]);
  final Duration offset;

  DateTime now() => DateTime.now().add(offset);

  /// A clock aligned to [serverNow], received at [receivedAt] (device time).
  factory ServerClock.sync(DateTime serverNow, DateTime receivedAt) =>
      ServerClock(serverNow.difference(receivedAt));
}

class ServerClockNotifier extends Notifier<ServerClock> {
  @override
  ServerClock build() => const ServerClock();

  void sync(DateTime serverNow) =>
      state = ServerClock.sync(serverNow, DateTime.now());
}

final serverClockProvider = NotifierProvider<ServerClockNotifier, ServerClock>(
  ServerClockNotifier.new,
);
