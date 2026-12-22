/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:campuspulse_client/src/protocol/polls/models/poll_info.dart'
    as _ie79a0zp;
import 'package:campuspulse_client/src/protocol/qa/models/question_info.dart'
    as _ihqgtx5l;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'common/models/campuspulse_error_code.dart' as _isxfh98o;
import 'common/models/campuspulse_exception.dart' as _ixk2ka0r;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'polls/models/poll_info.dart' as _idv3xllk;
import 'polls/models/poll_kind.dart' as _ikv584ju;
import 'polls/models/poll_option_info.dart' as _ii6w7w6h;
import 'polls/models/poll_status.dart' as _ib1a8t1s;
import 'polls/models/poll_timer_info.dart' as _i2vlwxoj;
import 'qa/models/question_action.dart' as _imyjt3pw;
import 'qa/models/question_info.dart' as _izsft40v;
import 'qa/models/question_status.dart' as _ic4ij0aj;
import 'quiz/models/leaderboard.dart' as _it6cg1d8;
import 'quiz/models/leaderboard_entry.dart' as _i5nwnvmn;
import 'realtime/models/room_event.dart' as _ig9ar6jm;
import 'realtime/models/room_event_type.dart' as _imce465r;
import 'report/models/csv_file.dart' as _iu7ur6h6;
import 'report/models/poll_analytics.dart' as _i9yts89q;
import 'report/models/room_analytics.dart' as _ibjum7i7;
import 'results/models/option_result.dart' as _inkfvp70;
import 'results/models/poll_results.dart' as _i1ddx0f0;
import 'results/models/word_count.dart' as _ie9g8hav;
import 'rooms/models/join_result.dart' as _irq2lrgj;
import 'rooms/models/participant_info.dart' as _i5lw23rb;
import 'rooms/models/room_created.dart' as _ii8cq0yt;
import 'rooms/models/room_info.dart' as _izwsg8d2;
import 'rooms/models/room_state.dart' as _iyfqziu9;
import 'rooms/models/room_status.dart' as _ii5ebtlh;
import 'rooms/models/viewer_role.dart' as _iylsx59v;
import 'votes/models/vote_receipt.dart' as _i6vc5j5w;
export 'common/models/campuspulse_error_code.dart';
export 'common/models/campuspulse_exception.dart';
export 'greetings/greeting.dart';
export 'polls/models/poll_info.dart';
export 'polls/models/poll_kind.dart';
export 'polls/models/poll_option_info.dart';
export 'polls/models/poll_status.dart';
export 'polls/models/poll_timer_info.dart';
export 'qa/models/question_action.dart';
export 'qa/models/question_info.dart';
export 'qa/models/question_status.dart';
export 'quiz/models/leaderboard.dart';
export 'quiz/models/leaderboard_entry.dart';
export 'realtime/models/room_event.dart';
export 'realtime/models/room_event_type.dart';
export 'report/models/csv_file.dart';
export 'report/models/poll_analytics.dart';
export 'report/models/room_analytics.dart';
export 'results/models/option_result.dart';
export 'results/models/poll_results.dart';
export 'results/models/word_count.dart';
export 'rooms/models/join_result.dart';
export 'rooms/models/participant_info.dart';
export 'rooms/models/room_created.dart';
export 'rooms/models/room_info.dart';
export 'rooms/models/room_state.dart';
export 'rooms/models/room_status.dart';
export 'rooms/models/viewer_role.dart';
export 'votes/models/vote_receipt.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_isxfh98o.CampusPulseErrorCode>,
          _isc.getType<_ixk2ka0r.CampusPulseException>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_idv3xllk.PollInfo>,
          _isc.getType<_ikv584ju.PollKind>,
          _isc.getType<_ii6w7w6h.PollOptionInfo>,
          _isc.getType<_ib1a8t1s.PollStatus>,
          _isc.getType<_i2vlwxoj.PollTimerInfo>,
          _isc.getType<_imyjt3pw.QuestionAction>,
          _isc.getType<_izsft40v.QuestionInfo>,
          _isc.getType<_ic4ij0aj.QuestionStatus>,
          _isc.getType<_it6cg1d8.Leaderboard>,
          _isc.getType<_i5nwnvmn.LeaderboardEntry>,
          _isc.getType<_ig9ar6jm.RoomEvent>,
          _isc.getType<_imce465r.RoomEventType>,
          _isc.getType<_iu7ur6h6.CsvFile>,
          _isc.getType<_i9yts89q.PollAnalytics>,
          _isc.getType<_ibjum7i7.RoomAnalytics>,
          _isc.getType<_inkfvp70.OptionResult>,
          _isc.getType<_i1ddx0f0.PollResults>,
          _isc.getType<_ie9g8hav.WordCount>,
          _isc.getType<_irq2lrgj.JoinResult>,
          _isc.getType<_i5lw23rb.ParticipantInfo>,
          _isc.getType<_ii8cq0yt.RoomCreated>,
          _isc.getType<_izwsg8d2.RoomInfo>,
          _isc.getType<_iyfqziu9.RoomState>,
          _isc.getType<_ii5ebtlh.RoomStatus>,
          _isc.getType<_iylsx59v.ViewerRole>,
          _isc.getType<_i6vc5j5w.VoteReceipt>,
          _isc.getType<_isxfh98o.CampusPulseErrorCode?>,
          _isc.getType<_ixk2ka0r.CampusPulseException?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_idv3xllk.PollInfo?>,
          _isc.getType<_ikv584ju.PollKind?>,
          _isc.getType<_ii6w7w6h.PollOptionInfo?>,
          _isc.getType<_ib1a8t1s.PollStatus?>,
          _isc.getType<_i2vlwxoj.PollTimerInfo?>,
          _isc.getType<_imyjt3pw.QuestionAction?>,
          _isc.getType<_izsft40v.QuestionInfo?>,
          _isc.getType<_ic4ij0aj.QuestionStatus?>,
          _isc.getType<_it6cg1d8.Leaderboard?>,
          _isc.getType<_i5nwnvmn.LeaderboardEntry?>,
          _isc.getType<_ig9ar6jm.RoomEvent?>,
          _isc.getType<_imce465r.RoomEventType?>,
          _isc.getType<_iu7ur6h6.CsvFile?>,
          _isc.getType<_i9yts89q.PollAnalytics?>,
          _isc.getType<_ibjum7i7.RoomAnalytics?>,
          _isc.getType<_inkfvp70.OptionResult?>,
          _isc.getType<_i1ddx0f0.PollResults?>,
          _isc.getType<_ie9g8hav.WordCount?>,
          _isc.getType<_irq2lrgj.JoinResult?>,
          _isc.getType<_i5lw23rb.ParticipantInfo?>,
          _isc.getType<_ii8cq0yt.RoomCreated?>,
          _isc.getType<_izwsg8d2.RoomInfo?>,
          _isc.getType<_iyfqziu9.RoomState?>,
          _isc.getType<_ii5ebtlh.RoomStatus?>,
          _isc.getType<_iylsx59v.ViewerRole?>,
          _isc.getType<_i6vc5j5w.VoteReceipt?>,
          _isc.getType<List<_ii6w7w6h.PollOptionInfo>>,
          _isc.getType<List<_i5nwnvmn.LeaderboardEntry>>,
          _isc.getType<List<_i9yts89q.PollAnalytics>>,
          _isc.getType<List<int>>,
          _isc.getType<List<_inkfvp70.OptionResult>>,
          _isc.getType<List<_ie9g8hav.WordCount>>,
          _isc.getType<List<_ie9g8hav.WordCount>?>,
          _isc.getType<List<_i5lw23rb.ParticipantInfo>>,
          _isc.getType<List<_idv3xllk.PollInfo>>,
          _isc.getType<List<_idv3xllk.PollInfo>?>,
          _isc.getType<List<int>?>,
          _isc.getType<List<_izsft40v.QuestionInfo>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ie79a0zp.PollInfo>>,
          _isc.getType<List<int>>,
          _isc.getType<List<_ihqgtx5l.QuestionInfo>>,
        ],
        modules: const [],
        classNames: const [
          'CampusPulseErrorCode',
          'CampusPulseException',
          'Greeting',
          'PollInfo',
          'PollKind',
          'PollOptionInfo',
          'PollStatus',
          'PollTimerInfo',
          'QuestionAction',
          'QuestionInfo',
          'QuestionStatus',
          'Leaderboard',
          'LeaderboardEntry',
          'RoomEvent',
          'RoomEventType',
          'CsvFile',
          'PollAnalytics',
          'RoomAnalytics',
          'OptionResult',
          'PollResults',
          'WordCount',
          'JoinResult',
          'ParticipantInfo',
          'RoomCreated',
          'RoomInfo',
          'RoomState',
          'RoomStatus',
          'ViewerRole',
          'VoteReceipt',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _isxfh98o.CampusPulseErrorCode) {
      return _isxfh98o.CampusPulseErrorCode.fromJson(data) as T;
    }
    if (t == _ixk2ka0r.CampusPulseException) {
      return _ixk2ka0r.CampusPulseException.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _idv3xllk.PollInfo) {
      return _idv3xllk.PollInfo.fromJson(data) as T;
    }
    if (t == _ikv584ju.PollKind) {
      return _ikv584ju.PollKind.fromJson(data) as T;
    }
    if (t == _ii6w7w6h.PollOptionInfo) {
      return _ii6w7w6h.PollOptionInfo.fromJson(data) as T;
    }
    if (t == _ib1a8t1s.PollStatus) {
      return _ib1a8t1s.PollStatus.fromJson(data) as T;
    }
    if (t == _i2vlwxoj.PollTimerInfo) {
      return _i2vlwxoj.PollTimerInfo.fromJson(data) as T;
    }
    if (t == _imyjt3pw.QuestionAction) {
      return _imyjt3pw.QuestionAction.fromJson(data) as T;
    }
    if (t == _izsft40v.QuestionInfo) {
      return _izsft40v.QuestionInfo.fromJson(data) as T;
    }
    if (t == _ic4ij0aj.QuestionStatus) {
      return _ic4ij0aj.QuestionStatus.fromJson(data) as T;
    }
    if (t == _it6cg1d8.Leaderboard) {
      return _it6cg1d8.Leaderboard.fromJson(data) as T;
    }
    if (t == _i5nwnvmn.LeaderboardEntry) {
      return _i5nwnvmn.LeaderboardEntry.fromJson(data) as T;
    }
    if (t == _ig9ar6jm.RoomEvent) {
      return _ig9ar6jm.RoomEvent.fromJson(data) as T;
    }
    if (t == _imce465r.RoomEventType) {
      return _imce465r.RoomEventType.fromJson(data) as T;
    }
    if (t == _iu7ur6h6.CsvFile) {
      return _iu7ur6h6.CsvFile.fromJson(data) as T;
    }
    if (t == _i9yts89q.PollAnalytics) {
      return _i9yts89q.PollAnalytics.fromJson(data) as T;
    }
    if (t == _ibjum7i7.RoomAnalytics) {
      return _ibjum7i7.RoomAnalytics.fromJson(data) as T;
    }
    if (t == _inkfvp70.OptionResult) {
      return _inkfvp70.OptionResult.fromJson(data) as T;
    }
    if (t == _i1ddx0f0.PollResults) {
      return _i1ddx0f0.PollResults.fromJson(data) as T;
    }
    if (t == _ie9g8hav.WordCount) {
      return _ie9g8hav.WordCount.fromJson(data) as T;
    }
    if (t == _irq2lrgj.JoinResult) {
      return _irq2lrgj.JoinResult.fromJson(data) as T;
    }
    if (t == _i5lw23rb.ParticipantInfo) {
      return _i5lw23rb.ParticipantInfo.fromJson(data) as T;
    }
    if (t == _ii8cq0yt.RoomCreated) {
      return _ii8cq0yt.RoomCreated.fromJson(data) as T;
    }
    if (t == _izwsg8d2.RoomInfo) {
      return _izwsg8d2.RoomInfo.fromJson(data) as T;
    }
    if (t == _iyfqziu9.RoomState) {
      return _iyfqziu9.RoomState.fromJson(data) as T;
    }
    if (t == _ii5ebtlh.RoomStatus) {
      return _ii5ebtlh.RoomStatus.fromJson(data) as T;
    }
    if (t == _iylsx59v.ViewerRole) {
      return _iylsx59v.ViewerRole.fromJson(data) as T;
    }
    if (t == _i6vc5j5w.VoteReceipt) {
      return _i6vc5j5w.VoteReceipt.fromJson(data) as T;
    }
    if (t == _isc.getType<_isxfh98o.CampusPulseErrorCode?>()) {
      return (data != null
              ? _isxfh98o.CampusPulseErrorCode.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixk2ka0r.CampusPulseException?>()) {
      return (data != null
              ? _ixk2ka0r.CampusPulseException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idv3xllk.PollInfo?>()) {
      return (data != null ? _idv3xllk.PollInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikv584ju.PollKind?>()) {
      return (data != null ? _ikv584ju.PollKind.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii6w7w6h.PollOptionInfo?>()) {
      return (data != null ? _ii6w7w6h.PollOptionInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ib1a8t1s.PollStatus?>()) {
      return (data != null ? _ib1a8t1s.PollStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i2vlwxoj.PollTimerInfo?>()) {
      return (data != null ? _i2vlwxoj.PollTimerInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imyjt3pw.QuestionAction?>()) {
      return (data != null ? _imyjt3pw.QuestionAction.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izsft40v.QuestionInfo?>()) {
      return (data != null ? _izsft40v.QuestionInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic4ij0aj.QuestionStatus?>()) {
      return (data != null ? _ic4ij0aj.QuestionStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_it6cg1d8.Leaderboard?>()) {
      return (data != null ? _it6cg1d8.Leaderboard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5nwnvmn.LeaderboardEntry?>()) {
      return (data != null ? _i5nwnvmn.LeaderboardEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ig9ar6jm.RoomEvent?>()) {
      return (data != null ? _ig9ar6jm.RoomEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imce465r.RoomEventType?>()) {
      return (data != null ? _imce465r.RoomEventType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu7ur6h6.CsvFile?>()) {
      return (data != null ? _iu7ur6h6.CsvFile.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9yts89q.PollAnalytics?>()) {
      return (data != null ? _i9yts89q.PollAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ibjum7i7.RoomAnalytics?>()) {
      return (data != null ? _ibjum7i7.RoomAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_inkfvp70.OptionResult?>()) {
      return (data != null ? _inkfvp70.OptionResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1ddx0f0.PollResults?>()) {
      return (data != null ? _i1ddx0f0.PollResults.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ie9g8hav.WordCount?>()) {
      return (data != null ? _ie9g8hav.WordCount.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irq2lrgj.JoinResult?>()) {
      return (data != null ? _irq2lrgj.JoinResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5lw23rb.ParticipantInfo?>()) {
      return (data != null ? _i5lw23rb.ParticipantInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ii8cq0yt.RoomCreated?>()) {
      return (data != null ? _ii8cq0yt.RoomCreated.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izwsg8d2.RoomInfo?>()) {
      return (data != null ? _izwsg8d2.RoomInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyfqziu9.RoomState?>()) {
      return (data != null ? _iyfqziu9.RoomState.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii5ebtlh.RoomStatus?>()) {
      return (data != null ? _ii5ebtlh.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iylsx59v.ViewerRole?>()) {
      return (data != null ? _iylsx59v.ViewerRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6vc5j5w.VoteReceipt?>()) {
      return (data != null ? _i6vc5j5w.VoteReceipt.fromJson(data) : null) as T;
    }
    if (t == List<_ii6w7w6h.PollOptionInfo>) {
      return (data as List)
              .map((e) => deserialize<_ii6w7w6h.PollOptionInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i5nwnvmn.LeaderboardEntry>) {
      return (data as List)
              .map((e) => deserialize<_i5nwnvmn.LeaderboardEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i9yts89q.PollAnalytics>) {
      return (data as List)
              .map((e) => deserialize<_i9yts89q.PollAnalytics>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_inkfvp70.OptionResult>) {
      return (data as List)
              .map((e) => deserialize<_inkfvp70.OptionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_ie9g8hav.WordCount>) {
      return (data as List)
              .map((e) => deserialize<_ie9g8hav.WordCount>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ie9g8hav.WordCount>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ie9g8hav.WordCount>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i5lw23rb.ParticipantInfo>) {
      return (data as List)
              .map((e) => deserialize<_i5lw23rb.ParticipantInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_idv3xllk.PollInfo>) {
      return (data as List)
              .map((e) => deserialize<_idv3xllk.PollInfo>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_idv3xllk.PollInfo>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_idv3xllk.PollInfo>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_izsft40v.QuestionInfo>) {
      return (data as List)
              .map((e) => deserialize<_izsft40v.QuestionInfo>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ie79a0zp.PollInfo>) {
      return (data as List)
              .map((e) => deserialize<_ie79a0zp.PollInfo>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_ihqgtx5l.QuestionInfo>) {
      return (data as List)
              .map((e) => deserialize<_ihqgtx5l.QuestionInfo>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _isxfh98o.CampusPulseErrorCode => 'CampusPulseErrorCode',
      _ixk2ka0r.CampusPulseException => 'CampusPulseException',
      _izw8z7ou.Greeting => 'Greeting',
      _idv3xllk.PollInfo => 'PollInfo',
      _ikv584ju.PollKind => 'PollKind',
      _ii6w7w6h.PollOptionInfo => 'PollOptionInfo',
      _ib1a8t1s.PollStatus => 'PollStatus',
      _i2vlwxoj.PollTimerInfo => 'PollTimerInfo',
      _imyjt3pw.QuestionAction => 'QuestionAction',
      _izsft40v.QuestionInfo => 'QuestionInfo',
      _ic4ij0aj.QuestionStatus => 'QuestionStatus',
      _it6cg1d8.Leaderboard => 'Leaderboard',
      _i5nwnvmn.LeaderboardEntry => 'LeaderboardEntry',
      _ig9ar6jm.RoomEvent => 'RoomEvent',
      _imce465r.RoomEventType => 'RoomEventType',
      _iu7ur6h6.CsvFile => 'CsvFile',
      _i9yts89q.PollAnalytics => 'PollAnalytics',
      _ibjum7i7.RoomAnalytics => 'RoomAnalytics',
      _inkfvp70.OptionResult => 'OptionResult',
      _i1ddx0f0.PollResults => 'PollResults',
      _ie9g8hav.WordCount => 'WordCount',
      _irq2lrgj.JoinResult => 'JoinResult',
      _i5lw23rb.ParticipantInfo => 'ParticipantInfo',
      _ii8cq0yt.RoomCreated => 'RoomCreated',
      _izwsg8d2.RoomInfo => 'RoomInfo',
      _iyfqziu9.RoomState => 'RoomState',
      _ii5ebtlh.RoomStatus => 'RoomStatus',
      _iylsx59v.ViewerRole => 'ViewerRole',
      _i6vc5j5w.VoteReceipt => 'VoteReceipt',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('campuspulse.', '');
    }

    switch (data) {
      case _isxfh98o.CampusPulseErrorCode():
        return 'CampusPulseErrorCode';
      case _ixk2ka0r.CampusPulseException():
        return 'CampusPulseException';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _idv3xllk.PollInfo():
        return 'PollInfo';
      case _ikv584ju.PollKind():
        return 'PollKind';
      case _ii6w7w6h.PollOptionInfo():
        return 'PollOptionInfo';
      case _ib1a8t1s.PollStatus():
        return 'PollStatus';
      case _i2vlwxoj.PollTimerInfo():
        return 'PollTimerInfo';
      case _imyjt3pw.QuestionAction():
        return 'QuestionAction';
      case _izsft40v.QuestionInfo():
        return 'QuestionInfo';
      case _ic4ij0aj.QuestionStatus():
        return 'QuestionStatus';
      case _it6cg1d8.Leaderboard():
        return 'Leaderboard';
      case _i5nwnvmn.LeaderboardEntry():
        return 'LeaderboardEntry';
      case _ig9ar6jm.RoomEvent():
        return 'RoomEvent';
      case _imce465r.RoomEventType():
        return 'RoomEventType';
      case _iu7ur6h6.CsvFile():
        return 'CsvFile';
      case _i9yts89q.PollAnalytics():
        return 'PollAnalytics';
      case _ibjum7i7.RoomAnalytics():
        return 'RoomAnalytics';
      case _inkfvp70.OptionResult():
        return 'OptionResult';
      case _i1ddx0f0.PollResults():
        return 'PollResults';
      case _ie9g8hav.WordCount():
        return 'WordCount';
      case _irq2lrgj.JoinResult():
        return 'JoinResult';
      case _i5lw23rb.ParticipantInfo():
        return 'ParticipantInfo';
      case _ii8cq0yt.RoomCreated():
        return 'RoomCreated';
      case _izwsg8d2.RoomInfo():
        return 'RoomInfo';
      case _iyfqziu9.RoomState():
        return 'RoomState';
      case _ii5ebtlh.RoomStatus():
        return 'RoomStatus';
      case _iylsx59v.ViewerRole():
        return 'ViewerRole';
      case _i6vc5j5w.VoteReceipt():
        return 'VoteReceipt';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'CampusPulseErrorCode') {
      return deserialize<_isxfh98o.CampusPulseErrorCode>(data['data']);
    }
    if (dataClassName == 'CampusPulseException') {
      return deserialize<_ixk2ka0r.CampusPulseException>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'PollInfo') {
      return deserialize<_idv3xllk.PollInfo>(data['data']);
    }
    if (dataClassName == 'PollKind') {
      return deserialize<_ikv584ju.PollKind>(data['data']);
    }
    if (dataClassName == 'PollOptionInfo') {
      return deserialize<_ii6w7w6h.PollOptionInfo>(data['data']);
    }
    if (dataClassName == 'PollStatus') {
      return deserialize<_ib1a8t1s.PollStatus>(data['data']);
    }
    if (dataClassName == 'PollTimerInfo') {
      return deserialize<_i2vlwxoj.PollTimerInfo>(data['data']);
    }
    if (dataClassName == 'QuestionAction') {
      return deserialize<_imyjt3pw.QuestionAction>(data['data']);
    }
    if (dataClassName == 'QuestionInfo') {
      return deserialize<_izsft40v.QuestionInfo>(data['data']);
    }
    if (dataClassName == 'QuestionStatus') {
      return deserialize<_ic4ij0aj.QuestionStatus>(data['data']);
    }
    if (dataClassName == 'Leaderboard') {
      return deserialize<_it6cg1d8.Leaderboard>(data['data']);
    }
    if (dataClassName == 'LeaderboardEntry') {
      return deserialize<_i5nwnvmn.LeaderboardEntry>(data['data']);
    }
    if (dataClassName == 'RoomEvent') {
      return deserialize<_ig9ar6jm.RoomEvent>(data['data']);
    }
    if (dataClassName == 'RoomEventType') {
      return deserialize<_imce465r.RoomEventType>(data['data']);
    }
    if (dataClassName == 'CsvFile') {
      return deserialize<_iu7ur6h6.CsvFile>(data['data']);
    }
    if (dataClassName == 'PollAnalytics') {
      return deserialize<_i9yts89q.PollAnalytics>(data['data']);
    }
    if (dataClassName == 'RoomAnalytics') {
      return deserialize<_ibjum7i7.RoomAnalytics>(data['data']);
    }
    if (dataClassName == 'OptionResult') {
      return deserialize<_inkfvp70.OptionResult>(data['data']);
    }
    if (dataClassName == 'PollResults') {
      return deserialize<_i1ddx0f0.PollResults>(data['data']);
    }
    if (dataClassName == 'WordCount') {
      return deserialize<_ie9g8hav.WordCount>(data['data']);
    }
    if (dataClassName == 'JoinResult') {
      return deserialize<_irq2lrgj.JoinResult>(data['data']);
    }
    if (dataClassName == 'ParticipantInfo') {
      return deserialize<_i5lw23rb.ParticipantInfo>(data['data']);
    }
    if (dataClassName == 'RoomCreated') {
      return deserialize<_ii8cq0yt.RoomCreated>(data['data']);
    }
    if (dataClassName == 'RoomInfo') {
      return deserialize<_izwsg8d2.RoomInfo>(data['data']);
    }
    if (dataClassName == 'RoomState') {
      return deserialize<_iyfqziu9.RoomState>(data['data']);
    }
    if (dataClassName == 'RoomStatus') {
      return deserialize<_ii5ebtlh.RoomStatus>(data['data']);
    }
    if (dataClassName == 'ViewerRole') {
      return deserialize<_iylsx59v.ViewerRole>(data['data']);
    }
    if (dataClassName == 'VoteReceipt') {
      return deserialize<_i6vc5j5w.VoteReceipt>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'campuspulse';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
