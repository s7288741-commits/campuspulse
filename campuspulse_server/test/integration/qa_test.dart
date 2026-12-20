import 'dart:async';
import 'dart:convert';

import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Q&A', (sessionBuilder, endpoints) {
    final room = endpoints.room;
    final qa = endpoints.qa;

    late String code;
    late String hostToken;
    late JoinResult ada;
    late JoinResult bob;
    late JoinResult cy;

    setUp(() async {
      final created = await room.createRoom(sessionBuilder, 'Q&A room');
      code = created.state.room.roomCode;
      hostToken = created.hostToken;
      ada = await room.joinRoom(sessionBuilder, code, 'Ada');
      bob = await room.joinRoom(sessionBuilder, code, 'Bob');
      cy = await room.joinRoom(sessionBuilder, code, 'Cy');
    });

    Future<QuestionInfo> ask(JoinResult who, String text) =>
        qa.submitQuestion(sessionBuilder, code, who.participantToken, text);
    Future<QuestionInfo> mod(QuestionInfo q, QuestionAction a) =>
        qa.moderateQuestion(sessionBuilder, code, hostToken, q.questionId, a);
    Future<QuestionInfo> up(JoinResult who, QuestionInfo q) =>
        qa.upvoteQuestion(
          sessionBuilder,
          code,
          who.participantToken,
          q.questionId,
        );
    Future<List<int>> idsSeenBy(String token) async => [
      for (final q in await qa.listQuestions(sessionBuilder, code, token))
        q.questionId,
    ];

    group('submitQuestion and visibility', () {
      test(
        'a new question is pending: host and author see it, others not',
        () async {
          final q = await ask(ada, 'When does the keynote start?');
          expect(q.status, QuestionStatus.pending);
          expect(q.authorNickname, 'Ada');
          expect(q.authorParticipantId, ada.participantId);
          expect(q.upvotes, 0);

          expect(await idsSeenBy(hostToken), [q.questionId]);
          expect(await idsSeenBy(ada.participantToken), [q.questionId]);
          expect(await idsSeenBy(bob.participantToken), isEmpty);

          // Same rules in RoomState (snapshot / reconnect).
          final bobState = await room.getRoomState(
            sessionBuilder,
            code,
            bob.participantToken,
          );
          expect(bobState.questions, isEmpty);
        },
      );

      test('approved: everyone sees it', () async {
        final q = await ask(ada, 'When does the keynote start?');
        await mod(q, QuestionAction.approve);
        for (final t in [
          hostToken,
          bob.participantToken,
          cy.participantToken,
        ]) {
          expect(await idsSeenBy(t), [q.questionId]);
        }
      });

      test('duplicates of an active question are refused', () async {
        final q = await ask(ada, 'When does the keynote start?');
        await expectLater(
          ask(bob, 'when does the KEYNOTE start'),
          throwsCp(CampusPulseErrorCode.duplicateQuestion),
        );
        // A rejected question no longer blocks it.
        await mod(q, QuestionAction.reject);
        final again = await ask(bob, 'when does the KEYNOTE start');
        expect(again.status, QuestionStatus.pending);
      });

      test('at most 3 pending per participant', () async {
        final first = await ask(ada, 'Question number one?');
        await ask(ada, 'Question number two?');
        await ask(ada, 'Question number three?');
        await expectLater(
          ask(ada, 'Question number four?'),
          throwsCp(CampusPulseErrorCode.tooManyPending),
        );
        // Others are not affected; once one is handled Ada can ask again.
        await ask(bob, 'Bob has a question too?');
        await mod(first, QuestionAction.approve);
        expect(
          (await ask(ada, 'Question number four?')).status,
          QuestionStatus.pending,
        );
      });

      test('input and role checks', () async {
        await expectLater(
          ask(ada, 'Short?'),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        await expectLater(
          ask(ada, 'Hidden \u200B characters here?'),
          throwsCp(CampusPulseErrorCode.invalidInput),
        );
        await expectLater(
          qa.submitQuestion(sessionBuilder, code, hostToken, 'Host asks this?'),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        await expectLater(
          qa.submitQuestion(sessionBuilder, code, 'x' * 43, 'Who is this?'),
          throwsCp(CampusPulseErrorCode.unauthorized),
        );
      });

      test(
        "another room's token cannot read or write this room's Q&A",
        () async {
          await ask(ada, 'A question in room A?');
          final other = await room.createRoom(sessionBuilder, 'Room B');
          final eve = await room.joinRoom(
            sessionBuilder,
            other.state.room.roomCode,
            'Eve',
          );
          await expectLater(
            qa.listQuestions(sessionBuilder, code, eve.participantToken),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
          await expectLater(
            qa.listQuestions(sessionBuilder, code, other.hostToken),
            throwsCp(CampusPulseErrorCode.unauthorized),
          );
        },
      );
    });

    group('upvotes', () {
      late QuestionInfo pub;
      setUp(() async {
        pub = await mod(
          await ask(ada, 'Can we get the slides afterwards?'),
          QuestionAction.approve,
        );
      });

      test('once per participant; counted; own flag per viewer', () async {
        final after = await up(bob, pub);
        expect(after.upvotes, 1);
        expect(after.viewerUpvoted, isTrue);
        await expectLater(
          up(bob, pub),
          throwsCp(CampusPulseErrorCode.alreadyUpvoted),
        );
        expect((await up(cy, pub)).upvotes, 2);

        final bobView = await qa.listQuestions(
          sessionBuilder,
          code,
          bob.participantToken,
        );
        expect(bobView.single.viewerUpvoted, isTrue);
        expect(bobView.single.upvotes, 2);
        final hostView = await qa.listQuestions(
          sessionBuilder,
          code,
          hostToken,
        );
        expect(hostView.single.viewerUpvoted, isNull);
      });

      test('own question, hidden question, host: refused', () async {
        await expectLater(
          up(ada, pub),
          throwsCp(CampusPulseErrorCode.ownQuestion),
        );
        final pending = await ask(bob, 'Is there a recording later?');
        await expectLater(
          up(cy, pending),
          throwsCp(CampusPulseErrorCode.questionNotFound),
          reason: 'cannot upvote what you cannot see',
        );
        await expectLater(
          qa.upvoteQuestion(sessionBuilder, code, hostToken, pub.questionId),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
        await mod(pub, QuestionAction.hideQuestion);
        await expectLater(
          up(cy, pub),
          throwsCp(CampusPulseErrorCode.questionNotFound),
        );
      });
    });

    group('moderation', () {
      test('participants cannot moderate', () async {
        final q = await ask(ada, 'Can participants moderate?');
        await expectLater(
          qa.moderateQuestion(
            sessionBuilder,
            code,
            bob.participantToken,
            q.questionId,
            QuestionAction.approve,
          ),
          throwsCp(CampusPulseErrorCode.forbidden),
        );
      });

      test("another room's question id is questionNotFound", () async {
        final q = await ask(ada, 'Which room am I in?');
        final other = await room.createRoom(sessionBuilder, 'Room B');
        await expectLater(
          qa.moderateQuestion(
            sessionBuilder,
            other.state.room.roomCode,
            other.hostToken,
            q.questionId,
            QuestionAction.approve,
          ),
          throwsCp(CampusPulseErrorCode.questionNotFound),
        );
      });

      test('pin at most 3; order is pinned, upvotes, oldest', () async {
        final qs = <QuestionInfo>[];
        for (final (who, text) in [
          (ada, 'First public question?'),
          (bob, 'Second public question?'),
          (cy, 'Third public question?'),
          (ada, 'Fourth public question?'),
        ]) {
          qs.add(await mod(await ask(who, text), QuestionAction.approve));
        }
        await up(ada, qs[1]); // second gets 1 upvote
        await mod(qs[3], QuestionAction.pin);
        expect(await idsSeenBy(cy.participantToken), [
          qs[3].questionId, // pinned
          qs[1].questionId, // 1 upvote
          qs[0].questionId, // oldest
          qs[2].questionId,
        ]);

        await mod(qs[0], QuestionAction.pin);
        await mod(qs[1], QuestionAction.pin);
        await expectLater(
          mod(qs[2], QuestionAction.pin),
          throwsCp(CampusPulseErrorCode.pinLimitReached),
        );
        // Hiding a pinned one frees a slot.
        await mod(qs[0], QuestionAction.hideQuestion);
        expect((await mod(qs[2], QuestionAction.pin)).pinned, isTrue);
      });

      test('an ended room refuses Q&A changes but can still be read', () async {
        final q = await mod(
          await ask(ada, 'Will this survive the end?'),
          QuestionAction.approve,
        );
        await room.endRoom(sessionBuilder, code, hostToken);
        await expectLater(
          ask(bob, 'Can I still ask now?'),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        await expectLater(up(bob, q), throwsCp(CampusPulseErrorCode.roomEnded));
        await expectLater(
          mod(q, QuestionAction.answer),
          throwsCp(CampusPulseErrorCode.roomEnded),
        );
        expect(await idsSeenBy(bob.participantToken), [q.questionId]);
      });
    });

    group('stream events per viewer', () {
      final subs = <StreamSubscription<RoomEvent>>[];
      tearDown(() async {
        for (final s in subs) {
          await s.cancel();
        }
        subs.clear();
      });

      Future<List<RoomEvent>> connect(String token) async {
        final events = <RoomEvent>[];
        subs.add(
          room.streamRoom(sessionBuilder, code, token).listen(events.add),
        );
        await waitFor(events, RoomEventType.snapshot);
        return events;
      }

      var barriers = 0;
      Future<void> barrier(List<List<RoomEvent>> all) async {
        final name = 'Barrier${barriers++}';
        await room.joinRoom(sessionBuilder, code, name);
        for (final events in all) {
          await waitFor(
            events,
            RoomEventType.participantJoined,
            (e) => e.participant!.nickname == name,
          );
        }
      }

      test(
        'pending reaches host and author only; approve reaches all',
        () async {
          final host = await connect(hostToken);
          final author = await connect(ada.participantToken);
          final other = await connect(bob.participantToken);

          final q = await ask(ada, 'Secret pending question?');
          await waitFor(host, RoomEventType.questionSubmitted);
          final mine = await waitFor(author, RoomEventType.questionSubmitted);
          expect(mine.question!.status, QuestionStatus.pending);
          await barrier([other]);
          expect(
            jsonEncode([for (final e in other) e.toJson()]),
            isNot(contains('Secret pending question')),
          );

          await mod(q, QuestionAction.approve);
          for (final events in [host, author, other]) {
            final e = await waitFor(events, RoomEventType.questionChanged);
            expect(e.question!.status, QuestionStatus.approved);
            expect(e.question!.viewerUpvoted, isNull);
          }
        },
      );

      test(
        'hiding: others get questionRemoved (id only); author the status',
        () async {
          final q = await mod(
            await ask(ada, 'Soon to be hidden question?'),
            QuestionAction.approve,
          );
          final author = await connect(ada.participantToken);
          final other = await connect(bob.participantToken);
          await mod(q, QuestionAction.hideQuestion);

          final removed = await waitFor(other, RoomEventType.questionRemoved);
          expect(removed.questionId, q.questionId);
          expect(removed.question, isNull, reason: 'no text is re-sent');
          final changed = await waitFor(author, RoomEventType.questionChanged);
          expect(changed.question!.status, QuestionStatus.hidden);
        },
      );

      test(
        'rejecting a pending question tells nobody but host and author',
        () async {
          final q = await ask(ada, 'Will be rejected soon?');
          final other = await connect(bob.participantToken);
          final author = await connect(ada.participantToken);
          await mod(q, QuestionAction.reject);
          final e = await waitFor(author, RoomEventType.questionChanged);
          expect(e.question!.status, QuestionStatus.rejected);
          await barrier([other]);
          expect(
            [for (final e in other) e.type],
            isNot(
              anyOf(
                contains(RoomEventType.questionChanged),
                contains(RoomEventType.questionRemoved),
              ),
            ),
          );
        },
      );

      test(
        'upvotes update the count for everyone; refusals send nothing',
        () async {
          final q = await mod(
            await ask(ada, 'Upvote this one please?'),
            QuestionAction.approve,
          );
          final watcher = await connect(cy.participantToken);
          await up(bob, q);
          final e = await waitFor(watcher, RoomEventType.questionChanged);
          expect(e.question!.upvotes, 1);

          final countBefore = watcher
              .where((e) => e.type == RoomEventType.questionChanged)
              .length;
          await expectLater(
            up(bob, q),
            throwsCp(CampusPulseErrorCode.alreadyUpvoted),
          );
          await barrier([watcher]);
          expect(
            watcher
                .where((e) => e.type == RoomEventType.questionChanged)
                .length,
            countBefore,
          );
        },
      );
    });
  });

  // Real concurrency: each call in its own transaction, like separate phones.
  withServerpod(
    'Q&A concurrency',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      final roomIds = <int>[];
      tearDown(() async {
        await Room.db.deleteWhere(
          sessionBuilder.build(),
          where: (t) => t.id.inSet(roomIds.toSet()),
        );
        roomIds.clear();
      });

      Future<(String, String, List<JoinResult>)> setUpRoom(
        String name,
        int people,
      ) async {
        final created = await endpoints.room.createRoom(sessionBuilder, name);
        roomIds.add(created.state.room.roomId);
        final code = created.state.room.roomCode;
        return (
          code,
          created.hostToken,
          [
            for (var i = 0; i < people; i++)
              await endpoints.room.joinRoom(sessionBuilder, code, 'P$i'),
          ],
        );
      }

      Future<Object> attempt(Future<Object?> f) =>
          f.then<Object>((v) => v ?? 'ok', onError: (Object e) => e);
      List<CampusPulseErrorCode> codes(List<Object> outcomes) => [
        for (final o in outcomes.whereType<CampusPulseException>()) o.code,
      ];

      test('6 people joining as "Sam" in different cases at once: one joins '
          '(10 rounds)', () async {
        for (var round = 0; round < 10; round++) {
          final (code, _, _) = await setUpRoom('Names $round', 0);
          final outcomes = await Future.wait([
            for (final name in ['Sam', 'sam', 'SAM', 'sAm', 'SaM', 'saM'])
              attempt(endpoints.room.joinRoom(sessionBuilder, code, name)),
          ]);
          expect(
            outcomes.whereType<JoinResult>().length,
            1,
            reason: 'round $round',
          );
          expect(
            codes(outcomes),
            List.filled(5, CampusPulseErrorCode.nicknameTaken),
          );
        }
      });

      test('the same question asked by 6 people at once is saved once '
          '(10 rounds)', () async {
        for (var round = 0; round < 10; round++) {
          final (code, _, people) = await setUpRoom('Dup $round', 6);
          final outcomes = await Future.wait([
            for (final p in people)
              attempt(
                endpoints.qa.submitQuestion(
                  sessionBuilder,
                  code,
                  p.participantToken,
                  'Is the exam open book?',
                ),
              ),
          ]);
          expect(
            outcomes.whereType<QuestionInfo>().length,
            1,
            reason: 'round $round',
          );
          expect(
            codes(outcomes),
            List.filled(5, CampusPulseErrorCode.duplicateQuestion),
          );
        }
      });

      test('6 different questions from one person at once: exactly 3 saved '
          '(10 rounds)', () async {
        for (var round = 0; round < 10; round++) {
          final (code, _, people) = await setUpRoom('Pending $round', 1);
          final outcomes = await Future.wait([
            for (var i = 0; i < 6; i++)
              attempt(
                endpoints.qa.submitQuestion(
                  sessionBuilder,
                  code,
                  people.single.participantToken,
                  'Question number $i please?',
                ),
              ),
          ]);
          expect(
            outcomes.whereType<QuestionInfo>().length,
            3,
            reason: 'round $round',
          );
          expect(
            codes(outcomes),
            List.filled(3, CampusPulseErrorCode.tooManyPending),
          );
        }
      });

      test('double-tap upvote: one upvote (10 rounds)', () async {
        for (var round = 0; round < 10; round++) {
          final (code, host, people) = await setUpRoom('Upvote $round', 2);
          final q = await endpoints.qa.submitQuestion(
            sessionBuilder,
            code,
            people[0].participantToken,
            'Upvote me twice maybe?',
          );
          await endpoints.qa.moderateQuestion(
            sessionBuilder,
            code,
            host,
            q.questionId,
            QuestionAction.approve,
          );
          final outcomes = await Future.wait([
            for (var i = 0; i < 2; i++)
              attempt(
                endpoints.qa.upvoteQuestion(
                  sessionBuilder,
                  code,
                  people[1].participantToken,
                  q.questionId,
                ),
              ),
          ]);
          expect(codes(outcomes), [
            CampusPulseErrorCode.alreadyUpvoted,
          ], reason: 'round $round');
          final rows = await QuestionUpvote.db.count(
            sessionBuilder.build(),
            where: (t) => t.questionId.equals(q.questionId),
          );
          expect(rows, 1, reason: 'round $round');
        }
      });

      test(
        'pinning 5 questions at once: exactly 3 pinned (10 rounds)',
        () async {
          for (var round = 0; round < 10; round++) {
            final (code, host, people) = await setUpRoom('Pin $round', 5);
            final qs = <QuestionInfo>[];
            for (var i = 0; i < 5; i++) {
              final q = await endpoints.qa.submitQuestion(
                sessionBuilder,
                code,
                people[i].participantToken,
                'Pin candidate number $i?',
              );
              qs.add(
                await endpoints.qa.moderateQuestion(
                  sessionBuilder,
                  code,
                  host,
                  q.questionId,
                  QuestionAction.approve,
                ),
              );
            }
            final outcomes = await Future.wait([
              for (final q in qs)
                attempt(
                  endpoints.qa.moderateQuestion(
                    sessionBuilder,
                    code,
                    host,
                    q.questionId,
                    QuestionAction.pin,
                  ),
                ),
            ]);
            expect(
              codes(outcomes),
              List.filled(2, CampusPulseErrorCode.pinLimitReached),
              reason: 'round $round',
            );
            final pinned = await Question.db.count(
              sessionBuilder.build(),
              where: (t) =>
                  t.id.inSet({for (final q in qs) q.questionId}) &
                  t.pinned.equals(true),
            );
            expect(pinned, 3, reason: 'round $round');
          }
        },
      );
    },
  );
}

/// Waits (max 5 s) for an event of [type] (matching [test]) in [events].
Future<RoomEvent> waitFor(
  List<RoomEvent> events,
  RoomEventType type, [
  bool Function(RoomEvent)? test,
]) async {
  for (var i = 0; i < 500; i++) {
    for (final e in events) {
      if (e.type == type && (test == null || test(e))) return e;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for $type (got ${[for (final e in events) e.type]})');
}
