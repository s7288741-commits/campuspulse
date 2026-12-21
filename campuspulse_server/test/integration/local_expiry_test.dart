import 'dart:async';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/polls/local_poll_expiry.dart';
import 'package:campuspulse_server/src/polls/poll_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// Hosts without future calls (Serverpod Cloud's Starter plan): the timer
/// end must still close the poll and reach every device on time.
/// Committed data, because the in-process timer closes the poll in its own
/// session, as it does on the real server.
void main() {
  withServerpod(
    'poll timers without future calls',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      final room = endpoints.room;
      final poll = endpoints.poll;
      final roomIds = <int>[];

      late String code;
      late String hostToken;
      late JoinResult ada;

      setUp(() async {
        LocalPollExpiry.simulateNoFutureCalls = true;
        final created = await room.createRoom(sessionBuilder, 'No futures');
        roomIds.add(created.state.room.roomId);
        code = created.state.room.roomCode;
        hostToken = created.hostToken;
        ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      });

      tearDown(() async {
        LocalPollExpiry.simulateNoFutureCalls = false;
        LocalPollExpiry.cancelAll();
        await Room.db.deleteWhere(
          sessionBuilder.build(),
          where: (t) => t.id.inSet(roomIds.toSet()),
        );
        roomIds.clear();
      });

      Future<PollInfo> launch(int seconds) => poll.launchPoll(
        sessionBuilder,
        code,
        hostToken,
        'Timed?',
        ['Yes', 'No'],
        durationSeconds: seconds,
      );

      test(
        'the poll closes at its end and every device gets pollClosed',
        () async {
          final events = <(DateTime, RoomEvent)>[];
          final sub = room
              .streamRoom(sessionBuilder, code, ada.participantToken)
              .listen((e) => events.add((DateTime.now().toUtc(), e)));
          addTearDown(sub.cancel);

          final p = await launch(10);
          expect(LocalPollExpiry.armedPollIds, contains(p.pollId));
          final endsAt = p.timer!.endsAt!;

          (DateTime, RoomEvent)? closed;
          for (var i = 0; i < 160 && closed == null; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
            closed = events
                .where((x) => x.$2.type == RoomEventType.pollClosed)
                .firstOrNull;
          }
          expect(closed, isNotNull, reason: 'no pollClosed within 16 s');
          final (arrived, event) = closed!;
          expect(event.pollId, p.pollId);
          expect(event.poll!.status, PollStatus.closed);
          expect(event.results, isNull, reason: 'closing never reveals');
          final lateBy = arrived.difference(endsAt);
          expect(
            lateBy.inMilliseconds,
            inInclusiveRange(0, 1500),
            reason: 'pollClosed should arrive right at the end, was $lateBy',
          );

          final row = await Poll.db.findById(sessionBuilder.build(), p.pollId);
          expect(row!.status, PollStatus.closed);
          expect(row.closedAt, row.timerEndsAt);
          expect(LocalPollExpiry.armedPollIds, isNot(contains(p.pollId)));
          expect(
            events.where((x) => x.$2.type == RoomEventType.pollClosed),
            hasLength(1),
            reason: 'one close, one event',
          );
        },
        timeout: const Timeout(Duration(seconds: 40)),
      );

      test(
        'pause, resume, end and a new launch keep the timer in step',
        () async {
          final p = await launch(60);
          expect(LocalPollExpiry.armedPollIds, {p.pollId});

          await poll.pauseTimer(sessionBuilder, code, hostToken, p.pollId);
          expect(LocalPollExpiry.armedPollIds, isEmpty, reason: 'paused');

          await poll.resumeTimer(sessionBuilder, code, hostToken, p.pollId);
          expect(LocalPollExpiry.armedPollIds, {p.pollId}, reason: 'resumed');

          await poll.endPoll(sessionBuilder, code, hostToken, p.pollId);
          expect(LocalPollExpiry.armedPollIds, isEmpty, reason: 'ended');

          final second = await launch(60);
          final third = await launch(60);
          expect(
            LocalPollExpiry.armedPollIds,
            {third.pollId},
            reason:
                'launching closes poll ${second.pollId} and drops its timer',
          );

          await poll.revealResults(
            sessionBuilder,
            code,
            hostToken,
            third.pollId,
          );
          expect(LocalPollExpiry.armedPollIds, isEmpty, reason: 'revealed');
        },
      );

      test(
        'a timer for a poll that is no longer running does nothing',
        () async {
          final p = await launch(60);
          await poll.pauseTimer(sessionBuilder, code, hostToken, p.pollId);
          final before = await Poll.db.findById(
            sessionBuilder.build(),
            p.pollId,
          );

          // A stale run (as after a pause that raced with the timer) fires now.
          final fired = Completer<void>();
          LocalPollExpiry.arm(
            sessionBuilder.build().serverpod,
            p.pollId,
            DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
            (session, id) async {
              await PollService.closeIfExpired(session, id);
              fired.complete();
            },
          );
          await fired.future.timeout(const Duration(seconds: 5));
          final after = await Poll.db.findById(
            sessionBuilder.build(),
            p.pollId,
          );
          expect(after!.status, before!.status);
          expect(after.timerPausedRemainingMs, before.timerPausedRemainingMs);
          expect(after.closedAt, isNull);
        },
      );

      test('where future calls work, no in-process timer is kept', () async {
        LocalPollExpiry.simulateNoFutureCalls = false;
        final p = await launch(60);
        expect(LocalPollExpiry.armedPollIds, isNot(contains(p.pollId)));
      });
    },
  );
}
