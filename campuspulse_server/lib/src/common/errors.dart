import '../generated/protocol.dart';

/// Builds the one exception type CampusPulse endpoints throw on purpose.
///
/// Usage: `throw cpError(CampusPulseErrorCode.roomNotFound, '...')`.
/// The [message] is sent to the client, so it must never contain secrets or
/// database internals.
CampusPulseException cpError(CampusPulseErrorCode code, String message) =>
    CampusPulseException(code: code, message: message);
