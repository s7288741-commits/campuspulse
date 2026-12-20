import 'package:campuspulse_server/src/common/validation.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/polls/poll_timing.dart';
import 'package:test/test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 20, 12);
  Poll running({int seconds = 60}) => PollTiming.start(
    Poll(
      roomId: 1,
      question: 'Q?',
      status: PollStatus.active,
      createdAt: t0,
      startedAt: t0,
    ),
    seconds * 1000,
    t0,
  );

  group('PollTiming.durationMs', () {
    test(
      'null means untimed',
      () => expect(PollTiming.durationMs(null), isNull),
    );
    test('accepts 10 and 3600 seconds', () {
      expect(PollTiming.durationMs(10), 10000);
      expect(PollTiming.durationMs(3600), 3600000);
    });
    for (final bad in [-5, 0, 9, 3601]) {
      test('rejects $bad seconds', () {
        expect(
          () => PollTiming.durationMs(bad),
          throwsA(
            isA<CampusPulseException>().having(
              (e) => e.code,
              'code',
              CampusPulseErrorCode.invalidInput,
            ),
          ),
        );
      });
    }
  });

  group('expiry', () {
    test('running until the end time, closed from it on (inclusive)', () {
      final p = running();
      final end = t0.add(const Duration(seconds: 60));
      final justBefore = end.subtract(const Duration(milliseconds: 1));
      expect(PollTiming.isExpired(p, justBefore), isFalse);
      expect(PollTiming.isExpired(p, end), isTrue);
      expect(PollTiming.effectiveStatus(p, justBefore), PollStatus.active);
      expect(PollTiming.effectiveStatus(p, end), PollStatus.closed);
    });

    test('an untimed poll never expires', () {
      final p = Poll(
        roomId: 1,
        question: 'Q?',
        status: PollStatus.active,
        createdAt: t0,
      );
      expect(PollTiming.isExpired(p, t0.add(const Duration(days: 1))), isFalse);
    });

    test('a paused timer never expires', () {
      final paused = PollTiming.pause(running(), t0);
      expect(
        PollTiming.isExpired(paused, t0.add(const Duration(hours: 2))),
        isFalse,
      );
    });

    test('closeExpired records the timer end as closedAt', () {
      final closed = PollTiming.closeExpired(running());
      expect(closed.status, PollStatus.closed);
      expect(closed.closedAt, t0.add(const Duration(seconds: 60)));
    });
  });

  group('pause and resume', () {
    test('pause keeps the remaining time; resume continues from it', () {
      final paused = PollTiming.pause(
        running(),
        t0.add(const Duration(seconds: 15)),
      );
      expect(paused.timerEndsAt, isNull);
      expect(paused.timerPausedRemainingMs, 45000);

      final resumeAt = t0.add(const Duration(minutes: 10));
      final resumed = PollTiming.resume(paused, resumeAt);
      expect(resumed.timerPausedRemainingMs, isNull);
      expect(resumed.timerEndsAt, resumeAt.add(const Duration(seconds: 45)));
    });

    test('remaining time is clamped to 0..duration', () {
      final late = PollTiming.pause(
        running(),
        t0.add(const Duration(hours: 1)),
      );
      expect(late.timerPausedRemainingMs, 0);
      final early = PollTiming.pause(
        running(),
        t0.subtract(const Duration(hours: 1)),
      );
      expect(early.timerPausedRemainingMs, 60000);
    });

    test('info carries the server clock for devices to sync to', () {
      final now = t0.add(const Duration(seconds: 3));
      final info = PollTiming.info(running(), now)!;
      expect(info.serverNow, now);
      expect(info.durationMs, 60000);
      expect(info.endsAt, t0.add(const Duration(seconds: 60)));
    });
  });

  group('unsafe characters are refused in all text input', () {
    final cases = {
      'right-to-left override': 'Ada\u202Eevil',
      'zero-width space': 'A\u200Bda',
      'zero-width joiner': 'Ad\u200Da',
      'word joiner': 'Ada\u2060',
      'C1 control': 'Ada\u0085x',
      'bidi isolate': '\u2066Ada',
    };
    cases.forEach((name, value) {
      test(name, () {
        expect(
          () => Validate.nickname(value),
          throwsA(isA<CampusPulseException>()),
        );
        expect(
          () => Validate.roomName('Room $value'),
          throwsA(isA<CampusPulseException>()),
        );
      });
    });

    test('ordinary accents and emoji are still fine', () {
      expect(Validate.nickname('Zoë 🎉'), 'Zoë 🎉');
      expect(Validate.nickname('José'), 'José');
    });
  });
}
