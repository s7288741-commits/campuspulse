import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:test/test.dart';

/// Expects a [CampusPulseException] carrying exactly [code].
Matcher throwsCp(CampusPulseErrorCode code) => throwsA(
  isA<CampusPulseException>().having((e) => e.code, 'code', code),
);
