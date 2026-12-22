import 'package:campuspulse_frontend/data/models.dart';
import 'package:campuspulse_frontend/domain/analytics.dart';
import 'package:flutter_test/flutter_test.dart';

Poll _poll(String id) => Poll(
  id: id,
  roomId: 'r',
  question: 'Q$id?',
  options: const [PollOption(id: 'a', label: 'A')],
  status: PollStatus.revealed,
  createdAt: DateTime(2030),
);

void main() {
  test('live analytics take every count from the server', () {
    final a = analyticsFromServer(
      joined: 4,
      answeredAtLeastOne: 3,
      answersPerPerson: const [1, 2, 1],
      polls: [
        (poll: _poll('1'), answered: 3, eligible: 4),
        (poll: _poll('2'), answered: 2, eligible: 4),
      ],
    );
    expect(a.fromServer, isTrue);
    expect(a.totalParticipants, 4);
    expect(a.activeParticipants, 3);
    expect(a.engagementRate, 0.75);
    expect(a.totalPolls, 2);
    expect(a.totalVotes, 5);
    expect(a.pollStats.map((s) => s.number), [1, 2]);
    expect(a.pollStats.map((s) => s.responseRate), [0.75, 0.5]);
    expect(a.avgResponseRate, 0.625);
    expect(a.answersPerParticipant, [1, 2, 1]);
  });

  test('never fewer eligible than answered; an empty room is all zero', () {
    final a = analyticsFromServer(
      joined: 2,
      answeredAtLeastOne: 2,
      answersPerPerson: const [0, 2],
      polls: [(poll: _poll('1'), answered: 3, eligible: 2)],
    );
    expect(a.pollStats.single.eligible, 3);
    expect(a.pollStats.single.responseRate, 1.0);

    final none = analyticsFromServer(
      joined: 0,
      answeredAtLeastOne: 0,
      answersPerPerson: const [0],
      polls: const [],
    );
    expect(none.isEmpty, isTrue);
    expect(none.engagementRate, 0);
    expect(none.avgResponseRate, 0);
  });
}
