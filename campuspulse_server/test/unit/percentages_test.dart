import 'dart:math';

import 'package:campuspulse_server/src/results/percentages.dart';
import 'package:test/test.dart';

void main() {
  group('Percentages.compute', () {
    test('no votes: every option is 0.0 (no division by zero)', () {
      expect(Percentages.compute([0, 0, 0]), [0.0, 0.0, 0.0]);
    });

    test('three equal thirds sum to exactly 100.0', () {
      expect(Percentages.compute([1, 1, 1]), [33.4, 33.3, 33.3]);
    });

    test('2:1:0 gives 66.7 / 33.3 / 0.0', () {
      expect(Percentages.compute([2, 1, 0]), [66.7, 33.3, 0.0]);
    });

    test('one option with every vote is 100.0', () {
      expect(Percentages.compute([0, 5]), [0.0, 100.0]);
    });

    test('exact values are not changed', () {
      expect(Percentages.compute([1, 3]), [25.0, 75.0]);
    });

    test('random vote counts: always one decimal place, sum exactly 100.0', () {
      final random = Random(42);
      for (var round = 0; round < 2000; round++) {
        final votes = List.generate(
          2 + random.nextInt(5),
          (_) => random.nextInt(50),
        );
        final total = votes.fold<int>(0, (a, b) => a + b);
        final result = Percentages.compute(votes);
        final tenths = [for (final p in result) (p * 10).round()];

        for (var i = 0; i < result.length; i++) {
          // Exactly one decimal place.
          expect((result[i] * 10 - tenths[i]).abs() < 1e-9, isTrue);
          // Never more than 0.1 away from the true share.
          if (total > 0) {
            expect((result[i] - votes[i] * 100 / total).abs() <= 0.1, isTrue);
          }
        }
        expect(
          tenths.fold<int>(0, (a, b) => a + b),
          total == 0 ? 0 : 1000,
          reason: 'votes $votes -> $result',
        );
      }
    });
  });
}
