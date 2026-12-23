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
import 'package:campuspulse_server/src/generated/polls/models/poll_info.dart'
    as _iiirsmi1;
import 'package:campuspulse_server/src/generated/qa/models/question_info.dart'
    as _id9xo6ft;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'common/models/campuspulse_error_code.dart' as _isxfh98o;
import 'common/models/campuspulse_exception.dart' as _ixk2ka0r;
import 'future_calls_generated_models/poll_expiry_call_close_if_expired_model.dart'
    as _iz91kxxh;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'polls/models/poll.dart' as _ic18ofem;
import 'polls/models/poll_info.dart' as _idv3xllk;
import 'polls/models/poll_kind.dart' as _ikv584ju;
import 'polls/models/poll_option.dart' as _itz0qray;
import 'polls/models/poll_option_info.dart' as _ii6w7w6h;
import 'polls/models/poll_status.dart' as _ib1a8t1s;
import 'polls/models/poll_timer_info.dart' as _i2vlwxoj;
import 'qa/models/question.dart' as _id6inxo8;
import 'qa/models/question_action.dart' as _imyjt3pw;
import 'qa/models/question_info.dart' as _izsft40v;
import 'qa/models/question_status.dart' as _ic4ij0aj;
import 'qa/models/question_upvote.dart' as _ixemj18p;
import 'quiz/models/leaderboard.dart' as _it6cg1d8;
import 'quiz/models/leaderboard_entry.dart' as _i5nwnvmn;
import 'realtime/models/room_broadcast.dart' as _iidrd8yd;
import 'realtime/models/room_event.dart' as _ig9ar6jm;
import 'realtime/models/room_event_type.dart' as _imce465r;
import 'report/models/csv_file.dart' as _iu7ur6h6;
import 'report/models/poll_analytics.dart' as _i9yts89q;
import 'report/models/room_analytics.dart' as _ibjum7i7;
import 'results/models/option_result.dart' as _inkfvp70;
import 'results/models/poll_results.dart' as _i1ddx0f0;
import 'results/models/word_count.dart' as _ie9g8hav;
import 'rooms/models/join_result.dart' as _irq2lrgj;
import 'rooms/models/participant.dart' as _iqtacuzz;
import 'rooms/models/participant_info.dart' as _i5lw23rb;
import 'rooms/models/room.dart' as _irw2u4xy;
import 'rooms/models/room_created.dart' as _ii8cq0yt;
import 'rooms/models/room_info.dart' as _izwsg8d2;
import 'rooms/models/room_state.dart' as _iyfqziu9;
import 'rooms/models/room_status.dart' as _ii5ebtlh;
import 'rooms/models/viewer_role.dart' as _iylsx59v;
import 'votes/models/vote.dart' as _izdgxazm;
import 'votes/models/vote_choice.dart' as _igrk4bhn;
import 'votes/models/vote_receipt.dart' as _i6vc5j5w;
export 'common/models/campuspulse_error_code.dart';
export 'common/models/campuspulse_exception.dart';
export 'greetings/greeting.dart';
export 'polls/models/poll.dart';
export 'polls/models/poll_info.dart';
export 'polls/models/poll_kind.dart';
export 'polls/models/poll_option.dart';
export 'polls/models/poll_option_info.dart';
export 'polls/models/poll_status.dart';
export 'polls/models/poll_timer_info.dart';
export 'qa/models/question.dart';
export 'qa/models/question_action.dart';
export 'qa/models/question_info.dart';
export 'qa/models/question_status.dart';
export 'qa/models/question_upvote.dart';
export 'quiz/models/leaderboard.dart';
export 'quiz/models/leaderboard_entry.dart';
export 'realtime/models/room_broadcast.dart';
export 'realtime/models/room_event.dart';
export 'realtime/models/room_event_type.dart';
export 'report/models/csv_file.dart';
export 'report/models/poll_analytics.dart';
export 'report/models/room_analytics.dart';
export 'results/models/option_result.dart';
export 'results/models/poll_results.dart';
export 'results/models/word_count.dart';
export 'rooms/models/join_result.dart';
export 'rooms/models/participant.dart';
export 'rooms/models/participant_info.dart';
export 'rooms/models/room.dart';
export 'rooms/models/room_created.dart';
export 'rooms/models/room_info.dart';
export 'rooms/models/room_state.dart';
export 'rooms/models/room_status.dart';
export 'rooms/models/viewer_role.dart';
export 'votes/models/vote.dart';
export 'votes/models/vote_choice.dart';
export 'votes/models/vote_receipt.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_isxfh98o.CampusPulseErrorCode>,
          _is.getType<_ixk2ka0r.CampusPulseException>,
          _is.getType<_iz91kxxh.PollExpiryCallCloseIfExpiredModel>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ic18ofem.Poll>,
          _is.getType<_idv3xllk.PollInfo>,
          _is.getType<_ikv584ju.PollKind>,
          _is.getType<_itz0qray.PollOption>,
          _is.getType<_ii6w7w6h.PollOptionInfo>,
          _is.getType<_ib1a8t1s.PollStatus>,
          _is.getType<_i2vlwxoj.PollTimerInfo>,
          _is.getType<_id6inxo8.Question>,
          _is.getType<_imyjt3pw.QuestionAction>,
          _is.getType<_izsft40v.QuestionInfo>,
          _is.getType<_ic4ij0aj.QuestionStatus>,
          _is.getType<_ixemj18p.QuestionUpvote>,
          _is.getType<_it6cg1d8.Leaderboard>,
          _is.getType<_i5nwnvmn.LeaderboardEntry>,
          _is.getType<_iidrd8yd.RoomBroadcast>,
          _is.getType<_ig9ar6jm.RoomEvent>,
          _is.getType<_imce465r.RoomEventType>,
          _is.getType<_iu7ur6h6.CsvFile>,
          _is.getType<_i9yts89q.PollAnalytics>,
          _is.getType<_ibjum7i7.RoomAnalytics>,
          _is.getType<_inkfvp70.OptionResult>,
          _is.getType<_i1ddx0f0.PollResults>,
          _is.getType<_ie9g8hav.WordCount>,
          _is.getType<_irq2lrgj.JoinResult>,
          _is.getType<_iqtacuzz.Participant>,
          _is.getType<_i5lw23rb.ParticipantInfo>,
          _is.getType<_irw2u4xy.Room>,
          _is.getType<_ii8cq0yt.RoomCreated>,
          _is.getType<_izwsg8d2.RoomInfo>,
          _is.getType<_iyfqziu9.RoomState>,
          _is.getType<_ii5ebtlh.RoomStatus>,
          _is.getType<_iylsx59v.ViewerRole>,
          _is.getType<_izdgxazm.Vote>,
          _is.getType<_igrk4bhn.VoteChoice>,
          _is.getType<_i6vc5j5w.VoteReceipt>,
          _is.getType<_isxfh98o.CampusPulseErrorCode?>,
          _is.getType<_ixk2ka0r.CampusPulseException?>,
          _is.getType<_iz91kxxh.PollExpiryCallCloseIfExpiredModel?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ic18ofem.Poll?>,
          _is.getType<_idv3xllk.PollInfo?>,
          _is.getType<_ikv584ju.PollKind?>,
          _is.getType<_itz0qray.PollOption?>,
          _is.getType<_ii6w7w6h.PollOptionInfo?>,
          _is.getType<_ib1a8t1s.PollStatus?>,
          _is.getType<_i2vlwxoj.PollTimerInfo?>,
          _is.getType<_id6inxo8.Question?>,
          _is.getType<_imyjt3pw.QuestionAction?>,
          _is.getType<_izsft40v.QuestionInfo?>,
          _is.getType<_ic4ij0aj.QuestionStatus?>,
          _is.getType<_ixemj18p.QuestionUpvote?>,
          _is.getType<_it6cg1d8.Leaderboard?>,
          _is.getType<_i5nwnvmn.LeaderboardEntry?>,
          _is.getType<_iidrd8yd.RoomBroadcast?>,
          _is.getType<_ig9ar6jm.RoomEvent?>,
          _is.getType<_imce465r.RoomEventType?>,
          _is.getType<_iu7ur6h6.CsvFile?>,
          _is.getType<_i9yts89q.PollAnalytics?>,
          _is.getType<_ibjum7i7.RoomAnalytics?>,
          _is.getType<_inkfvp70.OptionResult?>,
          _is.getType<_i1ddx0f0.PollResults?>,
          _is.getType<_ie9g8hav.WordCount?>,
          _is.getType<_irq2lrgj.JoinResult?>,
          _is.getType<_iqtacuzz.Participant?>,
          _is.getType<_i5lw23rb.ParticipantInfo?>,
          _is.getType<_irw2u4xy.Room?>,
          _is.getType<_ii8cq0yt.RoomCreated?>,
          _is.getType<_izwsg8d2.RoomInfo?>,
          _is.getType<_iyfqziu9.RoomState?>,
          _is.getType<_ii5ebtlh.RoomStatus?>,
          _is.getType<_iylsx59v.ViewerRole?>,
          _is.getType<_izdgxazm.Vote?>,
          _is.getType<_igrk4bhn.VoteChoice?>,
          _is.getType<_i6vc5j5w.VoteReceipt?>,
          _is.getType<List<_ii6w7w6h.PollOptionInfo>>,
          _is.getType<List<_i5nwnvmn.LeaderboardEntry>>,
          _is.getType<List<_i9yts89q.PollAnalytics>>,
          _is.getType<List<int>>,
          _is.getType<List<_inkfvp70.OptionResult>>,
          _is.getType<List<_ie9g8hav.WordCount>>,
          _is.getType<List<_ie9g8hav.WordCount>?>,
          _is.getType<List<_i5lw23rb.ParticipantInfo>>,
          _is.getType<List<_idv3xllk.PollInfo>>,
          _is.getType<List<_idv3xllk.PollInfo>?>,
          _is.getType<List<int>?>,
          _is.getType<List<_izsft40v.QuestionInfo>>,
          _is.getType<List<String>>,
          _is.getType<List<_iiirsmi1.PollInfo>>,
          _is.getType<List<int>>,
          _is.getType<List<_id9xo6ft.QuestionInfo>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'CampusPulseErrorCode',
          'CampusPulseException',
          'PollExpiryCallCloseIfExpiredModel',
          'Greeting',
          'Poll',
          'PollInfo',
          'PollKind',
          'PollOption',
          'PollOptionInfo',
          'PollStatus',
          'PollTimerInfo',
          'Question',
          'QuestionAction',
          'QuestionInfo',
          'QuestionStatus',
          'QuestionUpvote',
          'Leaderboard',
          'LeaderboardEntry',
          'RoomBroadcast',
          'RoomEvent',
          'RoomEventType',
          'CsvFile',
          'PollAnalytics',
          'RoomAnalytics',
          'OptionResult',
          'PollResults',
          'WordCount',
          'JoinResult',
          'Participant',
          'ParticipantInfo',
          'Room',
          'RoomCreated',
          'RoomInfo',
          'RoomState',
          'RoomStatus',
          'ViewerRole',
          'Vote',
          'VoteChoice',
          'VoteReceipt',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'participant',
      dartName: 'Participant',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'nickname',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'nicknameKey',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'tokenHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'removedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'participant_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'participant_token_hash_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tokenHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'participant_room_nickname_key_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'nicknameKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'poll',
      dartName: 'Poll',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'question',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PollKind',
          columnDefault: '\'choice\'',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PollStatus',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'closedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'revealedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'eligibleCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'queuePosition',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'timerDurationMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'timerEndsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'timerPausedRemainingMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'poll_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'poll_room_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'poll_option',
      dartName: 'PollOption',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'pollId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'optionText',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'displayOrder',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'isCorrect',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'poll_option_fk_0',
          columns: ['pollId'],
          referenceTable: 'poll',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'poll_option_poll_order_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'pollId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'displayOrder',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'question',
      dartName: 'Question',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authorParticipantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'textKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:QuestionStatus',
        ),
        _isp.ColumnDefinition(
          name: 'pinned',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'moderatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'question_fk_0',
          columns: ['roomId'],
          referenceTable: 'room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'question_fk_1',
          columns: ['authorParticipantId'],
          referenceTable: 'participant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'question_room_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'question_room_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'textKey',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'question_upvote',
      dartName: 'QuestionUpvote',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'questionId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'participantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'question_upvote_fk_0',
          columns: ['questionId'],
          referenceTable: 'question',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'question_upvote_fk_1',
          columns: ['participantId'],
          referenceTable: 'participant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'question_upvote_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'questionId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'participantId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'room',
      dartName: 'Room',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'roomName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'hostTokenHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RoomStatus',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'locked',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'room_code_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'vote',
      dartName: 'Vote',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'pollId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'participantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'optionId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'points',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_fk_0',
          columns: ['pollId'],
          referenceTable: 'poll',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_fk_1',
          columns: ['participantId'],
          referenceTable: 'participant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_fk_2',
          columns: ['optionId'],
          referenceTable: 'poll_option',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'vote_poll_participant_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'pollId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'participantId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'vote_poll_option_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'pollId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'optionId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'vote_choice',
      dartName: 'VoteChoice',
      schema: 'public',
      module: 'campuspulse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'voteId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'pollId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'optionId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_choice_fk_0',
          columns: ['voteId'],
          referenceTable: 'vote',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_choice_fk_1',
          columns: ['pollId'],
          referenceTable: 'poll',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'vote_choice_fk_2',
          columns: ['optionId'],
          referenceTable: 'poll_option',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'vote_choice_vote_option_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'voteId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'optionId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'vote_choice_poll_option_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'pollId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'optionId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _iz91kxxh.PollExpiryCallCloseIfExpiredModel) {
      return _iz91kxxh.PollExpiryCallCloseIfExpiredModel.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ic18ofem.Poll) {
      return _ic18ofem.Poll.fromJson(data) as T;
    }
    if (t == _idv3xllk.PollInfo) {
      return _idv3xllk.PollInfo.fromJson(data) as T;
    }
    if (t == _ikv584ju.PollKind) {
      return _ikv584ju.PollKind.fromJson(data) as T;
    }
    if (t == _itz0qray.PollOption) {
      return _itz0qray.PollOption.fromJson(data) as T;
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
    if (t == _id6inxo8.Question) {
      return _id6inxo8.Question.fromJson(data) as T;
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
    if (t == _ixemj18p.QuestionUpvote) {
      return _ixemj18p.QuestionUpvote.fromJson(data) as T;
    }
    if (t == _it6cg1d8.Leaderboard) {
      return _it6cg1d8.Leaderboard.fromJson(data) as T;
    }
    if (t == _i5nwnvmn.LeaderboardEntry) {
      return _i5nwnvmn.LeaderboardEntry.fromJson(data) as T;
    }
    if (t == _iidrd8yd.RoomBroadcast) {
      return _iidrd8yd.RoomBroadcast.fromJson(data) as T;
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
    if (t == _iqtacuzz.Participant) {
      return _iqtacuzz.Participant.fromJson(data) as T;
    }
    if (t == _i5lw23rb.ParticipantInfo) {
      return _i5lw23rb.ParticipantInfo.fromJson(data) as T;
    }
    if (t == _irw2u4xy.Room) {
      return _irw2u4xy.Room.fromJson(data) as T;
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
    if (t == _izdgxazm.Vote) {
      return _izdgxazm.Vote.fromJson(data) as T;
    }
    if (t == _igrk4bhn.VoteChoice) {
      return _igrk4bhn.VoteChoice.fromJson(data) as T;
    }
    if (t == _i6vc5j5w.VoteReceipt) {
      return _i6vc5j5w.VoteReceipt.fromJson(data) as T;
    }
    if (t == _is.getType<_isxfh98o.CampusPulseErrorCode?>()) {
      return (data != null
              ? _isxfh98o.CampusPulseErrorCode.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ixk2ka0r.CampusPulseException?>()) {
      return (data != null
              ? _ixk2ka0r.CampusPulseException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iz91kxxh.PollExpiryCallCloseIfExpiredModel?>()) {
      return (data != null
              ? _iz91kxxh.PollExpiryCallCloseIfExpiredModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic18ofem.Poll?>()) {
      return (data != null ? _ic18ofem.Poll.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_idv3xllk.PollInfo?>()) {
      return (data != null ? _idv3xllk.PollInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikv584ju.PollKind?>()) {
      return (data != null ? _ikv584ju.PollKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itz0qray.PollOption?>()) {
      return (data != null ? _itz0qray.PollOption.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii6w7w6h.PollOptionInfo?>()) {
      return (data != null ? _ii6w7w6h.PollOptionInfo.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ib1a8t1s.PollStatus?>()) {
      return (data != null ? _ib1a8t1s.PollStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2vlwxoj.PollTimerInfo?>()) {
      return (data != null ? _i2vlwxoj.PollTimerInfo.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_id6inxo8.Question?>()) {
      return (data != null ? _id6inxo8.Question.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imyjt3pw.QuestionAction?>()) {
      return (data != null ? _imyjt3pw.QuestionAction.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izsft40v.QuestionInfo?>()) {
      return (data != null ? _izsft40v.QuestionInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic4ij0aj.QuestionStatus?>()) {
      return (data != null ? _ic4ij0aj.QuestionStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixemj18p.QuestionUpvote?>()) {
      return (data != null ? _ixemj18p.QuestionUpvote.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_it6cg1d8.Leaderboard?>()) {
      return (data != null ? _it6cg1d8.Leaderboard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5nwnvmn.LeaderboardEntry?>()) {
      return (data != null ? _i5nwnvmn.LeaderboardEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iidrd8yd.RoomBroadcast?>()) {
      return (data != null ? _iidrd8yd.RoomBroadcast.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ig9ar6jm.RoomEvent?>()) {
      return (data != null ? _ig9ar6jm.RoomEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imce465r.RoomEventType?>()) {
      return (data != null ? _imce465r.RoomEventType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iu7ur6h6.CsvFile?>()) {
      return (data != null ? _iu7ur6h6.CsvFile.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i9yts89q.PollAnalytics?>()) {
      return (data != null ? _i9yts89q.PollAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ibjum7i7.RoomAnalytics?>()) {
      return (data != null ? _ibjum7i7.RoomAnalytics.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inkfvp70.OptionResult?>()) {
      return (data != null ? _inkfvp70.OptionResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1ddx0f0.PollResults?>()) {
      return (data != null ? _i1ddx0f0.PollResults.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ie9g8hav.WordCount?>()) {
      return (data != null ? _ie9g8hav.WordCount.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irq2lrgj.JoinResult?>()) {
      return (data != null ? _irq2lrgj.JoinResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iqtacuzz.Participant?>()) {
      return (data != null ? _iqtacuzz.Participant.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5lw23rb.ParticipantInfo?>()) {
      return (data != null ? _i5lw23rb.ParticipantInfo.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irw2u4xy.Room?>()) {
      return (data != null ? _irw2u4xy.Room.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii8cq0yt.RoomCreated?>()) {
      return (data != null ? _ii8cq0yt.RoomCreated.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izwsg8d2.RoomInfo?>()) {
      return (data != null ? _izwsg8d2.RoomInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iyfqziu9.RoomState?>()) {
      return (data != null ? _iyfqziu9.RoomState.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii5ebtlh.RoomStatus?>()) {
      return (data != null ? _ii5ebtlh.RoomStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iylsx59v.ViewerRole?>()) {
      return (data != null ? _iylsx59v.ViewerRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izdgxazm.Vote?>()) {
      return (data != null ? _izdgxazm.Vote.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igrk4bhn.VoteChoice?>()) {
      return (data != null ? _igrk4bhn.VoteChoice.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i6vc5j5w.VoteReceipt?>()) {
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
    if (t == _is.getType<List<_ie9g8hav.WordCount>?>()) {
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
    if (t == _is.getType<List<_idv3xllk.PollInfo>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_idv3xllk.PollInfo>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _is.getType<List<int>?>()) {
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
    if (t == List<_iiirsmi1.PollInfo>) {
      return (data as List)
              .map((e) => deserialize<_iiirsmi1.PollInfo>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_id9xo6ft.QuestionInfo>) {
      return (data as List)
              .map((e) => deserialize<_id9xo6ft.QuestionInfo>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _isxfh98o.CampusPulseErrorCode => 'CampusPulseErrorCode',
      _ixk2ka0r.CampusPulseException => 'CampusPulseException',
      _iz91kxxh.PollExpiryCallCloseIfExpiredModel =>
        'PollExpiryCallCloseIfExpiredModel',
      _izw8z7ou.Greeting => 'Greeting',
      _ic18ofem.Poll => 'Poll',
      _idv3xllk.PollInfo => 'PollInfo',
      _ikv584ju.PollKind => 'PollKind',
      _itz0qray.PollOption => 'PollOption',
      _ii6w7w6h.PollOptionInfo => 'PollOptionInfo',
      _ib1a8t1s.PollStatus => 'PollStatus',
      _i2vlwxoj.PollTimerInfo => 'PollTimerInfo',
      _id6inxo8.Question => 'Question',
      _imyjt3pw.QuestionAction => 'QuestionAction',
      _izsft40v.QuestionInfo => 'QuestionInfo',
      _ic4ij0aj.QuestionStatus => 'QuestionStatus',
      _ixemj18p.QuestionUpvote => 'QuestionUpvote',
      _it6cg1d8.Leaderboard => 'Leaderboard',
      _i5nwnvmn.LeaderboardEntry => 'LeaderboardEntry',
      _iidrd8yd.RoomBroadcast => 'RoomBroadcast',
      _ig9ar6jm.RoomEvent => 'RoomEvent',
      _imce465r.RoomEventType => 'RoomEventType',
      _iu7ur6h6.CsvFile => 'CsvFile',
      _i9yts89q.PollAnalytics => 'PollAnalytics',
      _ibjum7i7.RoomAnalytics => 'RoomAnalytics',
      _inkfvp70.OptionResult => 'OptionResult',
      _i1ddx0f0.PollResults => 'PollResults',
      _ie9g8hav.WordCount => 'WordCount',
      _irq2lrgj.JoinResult => 'JoinResult',
      _iqtacuzz.Participant => 'Participant',
      _i5lw23rb.ParticipantInfo => 'ParticipantInfo',
      _irw2u4xy.Room => 'Room',
      _ii8cq0yt.RoomCreated => 'RoomCreated',
      _izwsg8d2.RoomInfo => 'RoomInfo',
      _iyfqziu9.RoomState => 'RoomState',
      _ii5ebtlh.RoomStatus => 'RoomStatus',
      _iylsx59v.ViewerRole => 'ViewerRole',
      _izdgxazm.Vote => 'Vote',
      _igrk4bhn.VoteChoice => 'VoteChoice',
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
      case _iz91kxxh.PollExpiryCallCloseIfExpiredModel():
        return 'PollExpiryCallCloseIfExpiredModel';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ic18ofem.Poll():
        return 'Poll';
      case _idv3xllk.PollInfo():
        return 'PollInfo';
      case _ikv584ju.PollKind():
        return 'PollKind';
      case _itz0qray.PollOption():
        return 'PollOption';
      case _ii6w7w6h.PollOptionInfo():
        return 'PollOptionInfo';
      case _ib1a8t1s.PollStatus():
        return 'PollStatus';
      case _i2vlwxoj.PollTimerInfo():
        return 'PollTimerInfo';
      case _id6inxo8.Question():
        return 'Question';
      case _imyjt3pw.QuestionAction():
        return 'QuestionAction';
      case _izsft40v.QuestionInfo():
        return 'QuestionInfo';
      case _ic4ij0aj.QuestionStatus():
        return 'QuestionStatus';
      case _ixemj18p.QuestionUpvote():
        return 'QuestionUpvote';
      case _it6cg1d8.Leaderboard():
        return 'Leaderboard';
      case _i5nwnvmn.LeaderboardEntry():
        return 'LeaderboardEntry';
      case _iidrd8yd.RoomBroadcast():
        return 'RoomBroadcast';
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
      case _iqtacuzz.Participant():
        return 'Participant';
      case _i5lw23rb.ParticipantInfo():
        return 'ParticipantInfo';
      case _irw2u4xy.Room():
        return 'Room';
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
      case _izdgxazm.Vote():
        return 'Vote';
      case _igrk4bhn.VoteChoice():
        return 'VoteChoice';
      case _i6vc5j5w.VoteReceipt():
        return 'VoteReceipt';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'PollExpiryCallCloseIfExpiredModel') {
      return deserialize<_iz91kxxh.PollExpiryCallCloseIfExpiredModel>(
        data['data'],
      );
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Poll') {
      return deserialize<_ic18ofem.Poll>(data['data']);
    }
    if (dataClassName == 'PollInfo') {
      return deserialize<_idv3xllk.PollInfo>(data['data']);
    }
    if (dataClassName == 'PollKind') {
      return deserialize<_ikv584ju.PollKind>(data['data']);
    }
    if (dataClassName == 'PollOption') {
      return deserialize<_itz0qray.PollOption>(data['data']);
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
    if (dataClassName == 'Question') {
      return deserialize<_id6inxo8.Question>(data['data']);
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
    if (dataClassName == 'QuestionUpvote') {
      return deserialize<_ixemj18p.QuestionUpvote>(data['data']);
    }
    if (dataClassName == 'Leaderboard') {
      return deserialize<_it6cg1d8.Leaderboard>(data['data']);
    }
    if (dataClassName == 'LeaderboardEntry') {
      return deserialize<_i5nwnvmn.LeaderboardEntry>(data['data']);
    }
    if (dataClassName == 'RoomBroadcast') {
      return deserialize<_iidrd8yd.RoomBroadcast>(data['data']);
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
    if (dataClassName == 'Participant') {
      return deserialize<_iqtacuzz.Participant>(data['data']);
    }
    if (dataClassName == 'ParticipantInfo') {
      return deserialize<_i5lw23rb.ParticipantInfo>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_irw2u4xy.Room>(data['data']);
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
    if (dataClassName == 'Vote') {
      return deserialize<_izdgxazm.Vote>(data['data']);
    }
    if (dataClassName == 'VoteChoice') {
      return deserialize<_igrk4bhn.VoteChoice>(data['data']);
    }
    if (dataClassName == 'VoteReceipt') {
      return deserialize<_i6vc5j5w.VoteReceipt>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ic18ofem.Poll:
        return _ic18ofem.Poll.t;
      case _itz0qray.PollOption:
        return _itz0qray.PollOption.t;
      case _id6inxo8.Question:
        return _id6inxo8.Question.t;
      case _ixemj18p.QuestionUpvote:
        return _ixemj18p.QuestionUpvote.t;
      case _iqtacuzz.Participant:
        return _iqtacuzz.Participant.t;
      case _irw2u4xy.Room:
        return _irw2u4xy.Room.t;
      case _izdgxazm.Vote:
        return _izdgxazm.Vote.t;
      case _igrk4bhn.VoteChoice:
        return _igrk4bhn.VoteChoice.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
