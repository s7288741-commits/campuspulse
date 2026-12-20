import 'package:campuspulse_server/src/common/validation.dart';
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/qa/question_rules.dart';
import 'package:test/test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 20);
  Question q(QuestionStatus s, {bool pinned = false, int author = 7}) =>
      Question(
        id: 1,
        roomId: 1,
        authorParticipantId: author,
        text: 'What time is lunch?',
        textKey: 'what time is lunch',
        status: s,
        pinned: pinned,
        createdAt: t0,
      );
  Matcher fails(CampusPulseErrorCode code) => throwsA(
    isA<CampusPulseException>().having((e) => e.code, 'code', code),
  );

  group('duplicate key', () {
    test('case, spacing and trailing ?!. do not matter', () {
      final k = QuestionRules.key('What time is lunch?');
      expect(QuestionRules.key('what  TIME is lunch'), k);
      expect(QuestionRules.key('What time is lunch?!...'), k);
      expect(QuestionRules.key('  What time is lunch ? '), k);
    });
    test('different words are different questions', () {
      expect(
        QuestionRules.key('What time is lunch?'),
        isNot(QuestionRules.key('What time is dinner?')),
      );
    });
  });

  group('question text', () {
    test('surrounding spaces are trimmed, inner runs collapsed', () {
      expect(Validate.questionText('  Why  is it so?  '), 'Why is it so?');
    });
    test('too short is invalidInput', () {
      expect(
        () => Validate.questionText('Why?'),
        fails(CampusPulseErrorCode.invalidInput),
      );
      expect(
        () => Validate.questionText('Why so?'),
        fails(CampusPulseErrorCode.invalidInput),
      );
    });
    test('8 and 200 characters are accepted; 201 is not', () {
      expect(Validate.questionText('Why so?!'), 'Why so?!');
      expect(Validate.questionText('a' * 200).length, 200);
      expect(
        () => Validate.questionText('a' * 201),
        fails(CampusPulseErrorCode.invalidInput),
      );
    });
    test('hidden characters are refused', () {
      expect(
        () => Validate.questionText('Is this \u202Eallowed?'),
        fails(CampusPulseErrorCode.invalidInput),
      );
    });
  });

  group('visibility', () {
    test('host sees everything', () {
      for (final s in QuestionStatus.values) {
        expect(QuestionRules.visibleTo(q(s), ViewerRole.host, null), isTrue);
      }
    });
    test('others see only approved and answered', () {
      final seen = [
        for (final s in QuestionStatus.values)
          if (QuestionRules.visibleTo(q(s), ViewerRole.participant, 99)) s,
      ];
      expect(seen, [QuestionStatus.approved, QuestionStatus.answered]);
    });
    test('the author sees their own in every status', () {
      for (final s in QuestionStatus.values) {
        expect(
          QuestionRules.visibleTo(q(s), ViewerRole.participant, 7),
          isTrue,
        );
      }
    });
  });

  group('moderation state machine', () {
    // Every (status, action) pair: allowed ones give the expected status,
    // all others are invalidModeration.
    const allowed = {
      (QuestionStatus.pending, QuestionAction.approve): QuestionStatus.approved,
      (QuestionStatus.rejected, QuestionAction.approve):
          QuestionStatus.approved,
      (QuestionStatus.hidden, QuestionAction.approve): QuestionStatus.approved,
      (QuestionStatus.pending, QuestionAction.reject): QuestionStatus.rejected,
      (QuestionStatus.approved, QuestionAction.answer): QuestionStatus.answered,
      (QuestionStatus.approved, QuestionAction.hideQuestion):
          QuestionStatus.hidden,
      (QuestionStatus.answered, QuestionAction.hideQuestion):
          QuestionStatus.hidden,
      (QuestionStatus.approved, QuestionAction.pin): QuestionStatus.approved,
      (QuestionStatus.answered, QuestionAction.pin): QuestionStatus.answered,
    };
    for (final s in QuestionStatus.values) {
      for (final a in QuestionAction.values) {
        if (a == QuestionAction.unpin) continue; // depends on pinned, below
        final expected = allowed[(s, a)];
        test('${s.name} + ${a.name} -> ${expected?.name ?? 'refused'}', () {
          if (expected == null) {
            expect(
              () => QuestionRules.apply(q(s), a, t0),
              fails(CampusPulseErrorCode.invalidModeration),
            );
          } else {
            final r = QuestionRules.apply(q(s), a, t0);
            expect(r.status, expected);
            expect(r.moderatedAt, t0);
          }
        });
      }
    }

    test('pin sets pinned; a 4th pin is pinLimitReached', () {
      expect(
        QuestionRules.apply(
          q(QuestionStatus.approved),
          QuestionAction.pin,
          t0,
          pinnedInRoom: 2,
        ).pinned,
        isTrue,
      );
      expect(
        () => QuestionRules.apply(
          q(QuestionStatus.approved),
          QuestionAction.pin,
          t0,
          pinnedInRoom: 3,
        ),
        fails(CampusPulseErrorCode.pinLimitReached),
      );
    });
    test('pinning twice is refused; unpin only when pinned', () {
      expect(
        () => QuestionRules.apply(
          q(QuestionStatus.approved, pinned: true),
          QuestionAction.pin,
          t0,
        ),
        fails(CampusPulseErrorCode.invalidModeration),
      );
      expect(
        QuestionRules.apply(
          q(QuestionStatus.approved, pinned: true),
          QuestionAction.unpin,
          t0,
        ).pinned,
        isFalse,
      );
      expect(
        () => QuestionRules.apply(
          q(QuestionStatus.approved),
          QuestionAction.unpin,
          t0,
        ),
        fails(CampusPulseErrorCode.invalidModeration),
      );
    });
    test('hiding a pinned question unpins it', () {
      final r = QuestionRules.apply(
        q(QuestionStatus.answered, pinned: true),
        QuestionAction.hideQuestion,
        t0,
      );
      expect(r.status, QuestionStatus.hidden);
      expect(r.pinned, isFalse);
    });
  });
}
