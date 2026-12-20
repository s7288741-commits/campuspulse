/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Voting window of a poll. Remaining time on a device:
///   offset = serverNow - deviceNowWhenReceived
///   remaining = endsAt - (deviceNow + offset)
/// so every device shows the same countdown whatever its clock says.
abstract class PollTimerInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PollTimerInfo._({
    required this.durationMs,
    this.endsAt,
    this.pausedRemainingMs,
    required this.serverNow,
  });

  factory PollTimerInfo({
    required int durationMs,
    DateTime? endsAt,
    int? pausedRemainingMs,
    required DateTime serverNow,
  }) = _PollTimerInfoImpl;

  factory PollTimerInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PollTimerInfo(
      durationMs: jsonSerialization['durationMs'] as int,
      endsAt: jsonSerialization['endsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endsAt']),
      pausedRemainingMs: jsonSerialization['pausedRemainingMs'] as int?,
      serverNow: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverNow'],
      ),
    );
  }

  int durationMs;

  /// Null while paused.
  DateTime? endsAt;

  /// Set only while paused.
  int? pausedRemainingMs;

  /// Server clock when this payload was built.
  DateTime serverNow;

  /// Returns a shallow copy of this [PollTimerInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PollTimerInfo copyWith({
    int? durationMs,
    DateTime? endsAt = const _isc.$UndefinedDateTime(),
    int? pausedRemainingMs,
    DateTime? serverNow,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PollTimerInfo',
      'durationMs': durationMs,
      if (endsAt != null) 'endsAt': endsAt?.toJson(),
      if (pausedRemainingMs != null) 'pausedRemainingMs': pausedRemainingMs,
      'serverNow': serverNow.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PollTimerInfo',
      'durationMs': durationMs,
      if (endsAt != null) 'endsAt': endsAt?.toJson(),
      if (pausedRemainingMs != null) 'pausedRemainingMs': pausedRemainingMs,
      'serverNow': serverNow.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PollTimerInfoImpl extends PollTimerInfo {
  _PollTimerInfoImpl({
    required int durationMs,
    DateTime? endsAt,
    int? pausedRemainingMs,
    required DateTime serverNow,
  }) : super._(
         durationMs: durationMs,
         endsAt: endsAt,
         pausedRemainingMs: pausedRemainingMs,
         serverNow: serverNow,
       );

  /// Returns a shallow copy of this [PollTimerInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PollTimerInfo copyWith({
    int? durationMs,
    DateTime? endsAt = const _isc.$UndefinedDateTime(),
    Object? pausedRemainingMs = _Undefined,
    DateTime? serverNow,
  }) {
    return PollTimerInfo(
      durationMs: durationMs ?? this.durationMs,
      endsAt: endsAt is _isc.UndefinedSentinel ? this.endsAt : endsAt,
      pausedRemainingMs: pausedRemainingMs is int?
          ? pausedRemainingMs
          : this.pausedRemainingMs,
      serverNow: serverNow ?? this.serverNow,
    );
  }
}
