import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('poll.getPollResults (read-only results of one poll)', (
    sessionBuilder,
    endpoints,
  ) {
    final room = endpoints.room;
    final poll = endpoints.poll;

    late String code;
    late String hostToken;
    late JoinResult ada;
    late JoinResult bob;
    late PollInfo first;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'History room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      first = await poll.launchPoll(sessionBuilder, code, hostToken, 'Tea?', [
        'Yes',
        'No',
      ]);
      await poll.submitVote(
        sessionBuilder,
        code,
        ada.participantToken,
        first.pollId,
        first.options[0].optionId,
      );
      await poll.submitVote(
        sessionBuilder,
        code,
        bob.participantToken,
        first.pollId,
        first.options[0].optionId,
      );
    });

    Future<PollResults> read(String token, int pollId) =>
        poll.getPollResults(sessionBuilder, code, token, pollId);

    test('host reads live counts of an active poll', () async {
      final r = await read(hostToken, first.pollId);
      expect(r.totalVotes, 2);
      expect([for (final o in r.options) o.votes], [2, 0]);
      expect([for (final o in r.options) o.percentage], [100.0, 0.0]);
    });

    test('host reads an earlier, closed poll after a new one starts', () async {
      // Starting the second poll closes the first without revealing it.
      await poll.launchPoll(sessionBuilder, code, hostToken, 'Coffee?', [
        'Yes',
        'No',
      ]);
      final r = await read(hostToken, first.pollId);
      expect(r.pollId, first.pollId);
      expect([for (final o in r.options) o.votes], [2, 0]);
    });

    test('participants get forbidden until the poll is revealed', () async {
      await expectLater(
        read(ada.participantToken, first.pollId),
        throwsCp(CampusPulseErrorCode.forbidden),
      );
      await poll.endPoll(sessionBuilder, code, hostToken, first.pollId);
      await expectLater(
        read(bob.participantToken, first.pollId),
        throwsCp(CampusPulseErrorCode.forbidden),
      );
      await poll.revealResults(sessionBuilder, code, hostToken, first.pollId);
      final r = await read(bob.participantToken, first.pollId);
      expect(r.totalVotes, 2);
      expect([for (final o in r.options) o.votes], [2, 0]);
    });

    test('still readable after the room ended', () async {
      await room.endRoom(sessionBuilder, code, hostToken);
      final host = await read(hostToken, first.pollId);
      // endRoom reveals the active poll, so participants may read it too.
      final p = await read(ada.participantToken, first.pollId);
      expect(host.totalVotes, 2);
      expect(p.totalVotes, 2);
    });

    test('a poll of another room is not found, even for its host', () async {
      final other = await room.createRoom(sessionBuilder, 'Other room');
      final foreign = await poll.launchPoll(
        sessionBuilder,
        other.state.room.roomCode,
        other.hostToken,
        'Elsewhere?',
        ['A', 'B'],
      );
      await expectLater(
        read(hostToken, foreign.pollId),
        throwsCp(CampusPulseErrorCode.pollNotFound),
      );
      // The other room's host token is not valid in this room.
      await expectLater(
        read(other.hostToken, first.pollId),
        throwsCp(CampusPulseErrorCode.unauthorized),
      );
    });

    test('bad token or code', () async {
      await expectLater(
        read('x' * 43, first.pollId),
        throwsCp(CampusPulseErrorCode.unauthorized),
      );
      await expectLater(
        poll.getPollResults(sessionBuilder, 'ZZZZZZ', hostToken, first.pollId),
        throwsCp(CampusPulseErrorCode.roomNotFound),
      );
    });
  });
}
