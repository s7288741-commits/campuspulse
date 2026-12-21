import 'dart:io';

import 'package:campuspulse_frontend/core/utils/plural.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one, many and zero read naturally', () {
    expect(plural(1, 'vote'), '1 vote');
    expect(plural(2, 'vote'), '2 votes');
    expect(plural(0, 'vote'), '0 votes');
    expect(plural(1, 'person', 'people'), '1 person');
    expect(plural(5, 'person', 'people'), '5 people');
    expect(pluralWord(1, 'poll'), 'poll');
    expect(pluralWord(3, 'poll'), 'polls');
  });

  test('no screen builds a count with a fixed plural word', () {
    // Catches '$n votes' / '${x.y} people' written without the helper.
    final fixedPlural = RegExp(
      r"\$\{?[A-Za-z_][A-Za-z0-9_.()]*\}? "
      r'(votes|people|participants|questions|upvotes|polls|seconds|answers|responses)\b',
    );
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (fixedPlural.hasMatch(lines[i])) {
          offenders.add('${f.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
