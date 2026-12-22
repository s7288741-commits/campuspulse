/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: no_leading_underscores_for_local_identifiers

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:io' as _idi;
import 'package:campuspulse_server/src/generated/future_calls.dart'
    as _iz14xp6v;
import 'package:campuspulse_server/src/generated/future_calls_generated_models/poll_expiry_call_close_if_expired_model.dart'
    as _i6ygqqxi;
import 'package:campuspulse_server/src/generated/greetings/greeting.dart'
    as _i7yspddz;
import 'package:campuspulse_server/src/generated/polls/models/poll_info.dart'
    as _iiirsmi1;
import 'package:campuspulse_server/src/generated/polls/models/poll_kind.dart'
    as _irrep8uu;
import 'package:campuspulse_server/src/generated/qa/models/question_action.dart'
    as _it4wn006;
import 'package:campuspulse_server/src/generated/qa/models/question_info.dart'
    as _id9xo6ft;
import 'package:campuspulse_server/src/generated/quiz/models/leaderboard.dart'
    as _igf3td0h;
import 'package:campuspulse_server/src/generated/realtime/models/room_event.dart'
    as _ivjyplr2;
import 'package:campuspulse_server/src/generated/report/models/csv_file.dart'
    as _ivtwm1wb;
import 'package:campuspulse_server/src/generated/report/models/room_analytics.dart'
    as _itq500m3;
import 'package:campuspulse_server/src/generated/results/models/poll_results.dart'
    as _ie93xqhi;
import 'package:campuspulse_server/src/generated/rooms/models/join_result.dart'
    as _i69jek9o;
import 'package:campuspulse_server/src/generated/rooms/models/room_created.dart'
    as _id22aiya;
import 'package:campuspulse_server/src/generated/rooms/models/room_info.dart'
    as _i83mg0zb;
import 'package:campuspulse_server/src/generated/rooms/models/room_state.dart'
    as _iotfzeuf;
import 'package:campuspulse_server/src/generated/votes/models/vote_receipt.dart'
    as _i3ff4r0j;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_test/serverpod_test.dart' as _ist;
import 'package:campuspulse_server/src/generated/protocol.dart';
import 'package:campuspulse_server/src/generated/endpoints.dart';
export 'package:serverpod_test/serverpod_test_public_exports.dart';

/// Creates a new test group that takes a callback that can be used to write tests.
/// The callback has two parameters: `sessionBuilder` and `endpoints`.
/// `sessionBuilder` is used to build a `Session` object that represents the server state during an endpoint call and is used to set up scenarios.
/// `endpoints` contains all your Serverpod endpoints and lets you call them:
/// ```dart
/// withServerpod('Given Example endpoint', (sessionBuilder, endpoints) {
///   test('when calling `hello` then should return greeting', () async {
///     final greeting = await endpoints.example.hello(sessionBuilder, 'Michael');
///     expect(greeting, 'Hello Michael');
///   });
/// });
/// ```
///
/// **Configuration options**
///
/// [applyMigrations] Whether pending migrations should be applied when starting Serverpod. Defaults to `true`
///
/// [enableSessionLogging] Whether session logging should be enabled. Defaults to `false`
///
/// [ephemeralDatabase] Whether this group gets its own empty database, created when the group starts and dropped when it finishes. Defaults to `true`.
/// Set this to `false` to use the database configured for [runMode], including a previously seeded database. [configOverride] can still replace that database. The configured database is not created or dropped, so groups that share it cannot run in parallel. [rollbackDatabase] still controls whether writes inside the group are rolled back.
///
/// [rollbackDatabase] Options for when to rollback the database during the test lifecycle.
/// By default `withServerpod` does all database operations inside a transaction that is rolled back after each `test` case.
/// Just like the following enum describes, the behavior of the automatic rollbacks can be configured:
/// ```dart
/// /// Options for when to rollback the database during the test lifecycle.
/// enum RollbackDatabase {
///   /// After each test. This is the default.
///   afterEach,
///
///   /// After all tests.
///   afterAll,
///
///   /// Disable rolling back the database.
///   disabled,
/// }
/// ```
///
/// [runMode] The run mode that Serverpod should be running in. Defaults to `test`.
///
/// [serverpodLoggingMode] The logging mode used when creating Serverpod. Defaults to `ServerpodLoggingMode.normal`
///
/// [serverpodStartTimeout] The timeout to use when starting Serverpod, which connects to the database among other things. Defaults to `Duration(seconds: 120)`.
///
/// [testServerOutputMode] Options for controlling test server output during test execution. Defaults to `TestServerOutputMode.normal`.
/// ```dart
/// /// Options for controlling test server output during test execution.
/// enum TestServerOutputMode {
///   /// Default mode - only stderr is printed (stdout suppressed).
///   /// This hides normal startup/shutdown logs while preserving error messages.
///   normal,
///
///   /// All logging - both stdout and stderr are printed.
///   /// Useful for debugging when you need to see all server output.
///   verbose,
///
///   /// No logging - both stdout and stderr are suppressed.
///   /// Completely silent mode, useful when you don't want any server output.
///   silent,
/// }
/// ```
///
/// [configOverride] A function to override the server configuration. This function is called with
/// the default server configuration after it is loaded from the config/ directory
/// and before it is used to start the server. Use this to override particular
/// settings in the server configuration.
///
/// [databaseInterceptor] Optional interceptor that replaces the default database for each session.
/// See [Serverpod.databaseInterceptor] for more information.
///
/// [testGroupTagsOverride] By default Serverpod test tools tags the `withServerpod` test group with `"integration"`.
/// This is to provide a simple way to only run unit or integration tests.
/// This property allows this tag to be overridden to something else. Defaults to `['integration']`.
///
/// [experimentalFeatures] Optionally specify experimental features. See [Serverpod] for more information.
///
/// [serverDirectory] The server package directory `config/<runMode>.yaml`, `config/passwords.yaml`,
/// and `migrations/<module>/...` are resolved against. Defaults to
/// [Directory.current] at the time the test boots. Pass this when the test
/// isolate's cwd is not the server package root (e.g. running tests from a
/// workspace parent directory) so config and migrations are still loaded
/// from the right place.
@_ist.isTestGroup
void withServerpod(
  String testGroupName,
  _ist.TestClosure<TestEndpoints> testClosure, {
  bool? applyMigrations,
  _is.ServerpodConfig Function(_is.ServerpodConfig)? configOverride,
  _is.DatabaseInterceptor? databaseInterceptor,
  bool? enableSessionLogging,
  bool? ephemeralDatabase,
  _is.ExperimentalFeatures? experimentalFeatures,
  _ist.RollbackDatabase? rollbackDatabase,
  String? runMode,
  _is.RuntimeParametersListBuilder? runtimeParametersBuilder,
  _idi.Directory? serverDirectory,
  _is.ServerpodLoggingMode? serverpodLoggingMode,
  Duration? serverpodStartTimeout,
  List<String>? testGroupTagsOverride,
  _ist.TestServerOutputMode? testServerOutputMode,
}) {
  _ist.buildWithServerpod<_InternalTestEndpoints>(
    testGroupName,
    _ist.TestServerpod(
      testEndpoints: _InternalTestEndpoints(),
      endpoints: Endpoints(),
      serializationManager: Protocol(),
      runMode: runMode,
      applyMigrations: applyMigrations,
      ephemeralDatabase: ephemeralDatabase,
      isDatabaseEnabled: true,
      serverpodLoggingMode: serverpodLoggingMode,
      testServerOutputMode: testServerOutputMode,
      serverDirectory: serverDirectory,
      experimentalFeatures: experimentalFeatures,
      configOverride: configOverride,
      runtimeParametersBuilder: runtimeParametersBuilder,
      databaseInterceptor: databaseInterceptor,
    ),
    maybeRollbackDatabase: rollbackDatabase,
    maybeEnableSessionLogging: enableSessionLogging,
    maybeTestGroupTagsOverride: testGroupTagsOverride,
    maybeServerpodStartTimeout: serverpodStartTimeout,
    maybeTestServerOutputMode: testServerOutputMode,
  )(testClosure);
}

class TestEndpoints {
  late final futureCalls = _FutureCalls();

  late final _GreetingEndpoint greeting;

  late final _PollEndpoint poll;

  late final _QaEndpoint qa;

  late final _QuizEndpoint quiz;

  late final _ReportEndpoint report;

  late final _RoomEndpoint room;
}

class _InternalTestEndpoints extends TestEndpoints
    implements _ist.InternalTestEndpoints {
  @override
  void initialize(
    _is.SerializationManager serializationManager,
    _is.EndpointDispatch endpoints,
  ) {
    greeting = _GreetingEndpoint(
      endpoints,
      serializationManager,
    );
    poll = _PollEndpoint(
      endpoints,
      serializationManager,
    );
    qa = _QaEndpoint(
      endpoints,
      serializationManager,
    );
    quiz = _QuizEndpoint(
      endpoints,
      serializationManager,
    );
    report = _ReportEndpoint(
      endpoints,
      serializationManager,
    );
    room = _RoomEndpoint(
      endpoints,
      serializationManager,
    );
  }
}

class _FutureCalls {
  late final pollExpiryCall = _PollExpiryCallFutureCall();
}

class _GreetingEndpoint {
  _GreetingEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_i7yspddz.Greeting> hello(
    _ist.TestSessionBuilder sessionBuilder,
    String name,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'greeting',
            method: 'hello',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'greeting',
          methodName: 'hello',
          parameters: _ist.testObjectToJson({'name': name}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i7yspddz.Greeting>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _PollEndpoint {
  _PollEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_iiirsmi1.PollInfo> createPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    _irrep8uu.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'createPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'createPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'question': question,
            'options': options,
            'kind': kind,
            'correctOption': correctOption,
            'ratingMin': ratingMin,
            'ratingMax': ratingMax,
            'durationSeconds': durationSeconds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> updateDraftPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
    String question,
    List<String> options, {
    _irrep8uu.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
    int? durationSeconds,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'updateDraftPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'updateDraftPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
            'question': question,
            'options': options,
            'kind': kind,
            'correctOption': correctOption,
            'ratingMin': ratingMin,
            'ratingMax': ratingMax,
            'durationSeconds': durationSeconds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<void> deleteDraftPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'deleteDraftPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'deleteDraftPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<void>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<List<_iiirsmi1.PollInfo>> reorderDraftPolls(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    List<int> pollIds,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'reorderDraftPolls',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'reorderDraftPolls',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollIds': pollIds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<List<_iiirsmi1.PollInfo>>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> startPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId, {
    int? durationSeconds,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'startPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'startPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
            'durationSeconds': durationSeconds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> startNextPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int afterPollId, {
    int? durationSeconds,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'startNextPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'startNextPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'afterPollId': afterPollId,
            'durationSeconds': durationSeconds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> launchPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    String question,
    List<String> options, {
    int? durationSeconds,
    _irrep8uu.PollKind? kind,
    int? correctOption,
    int? ratingMin,
    int? ratingMax,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'launchPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'launchPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'question': question,
            'options': options,
            'durationSeconds': durationSeconds,
            'kind': kind,
            'correctOption': correctOption,
            'ratingMin': ratingMin,
            'ratingMax': ratingMax,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> endPoll(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'endPoll',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'endPoll',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> pauseTimer(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'pauseTimer',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'pauseTimer',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> resumeTimer(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'resumeTimer',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'resumeTimer',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iiirsmi1.PollInfo> startTimer(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
    int durationSeconds,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'startTimer',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'startTimer',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
            'durationSeconds': durationSeconds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iiirsmi1.PollInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i3ff4r0j.VoteReceipt> submitVote(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String participantToken,
    int pollId,
    int optionId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'submitVote',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'submitVote',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'participantToken': participantToken,
            'pollId': pollId,
            'optionId': optionId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i3ff4r0j.VoteReceipt>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i3ff4r0j.VoteReceipt> submitChoices(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String participantToken,
    int pollId,
    List<int> optionIds,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'submitChoices',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'submitChoices',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'participantToken': participantToken,
            'pollId': pollId,
            'optionIds': optionIds,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i3ff4r0j.VoteReceipt>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i3ff4r0j.VoteReceipt> submitText(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String participantToken,
    int pollId,
    String text,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'submitText',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'submitText',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'participantToken': participantToken,
            'pollId': pollId,
            'text': text,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i3ff4r0j.VoteReceipt>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ie93xqhi.PollResults> revealResults(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'revealResults',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'revealResults',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_ie93xqhi.PollResults>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ie93xqhi.PollResults> getPollResults(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String token,
    int pollId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'poll',
            method: 'getPollResults',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'poll',
          methodName: 'getPollResults',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'token': token,
            'pollId': pollId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_ie93xqhi.PollResults>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _QaEndpoint {
  _QaEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_id9xo6ft.QuestionInfo> submitQuestion(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String participantToken,
    String text,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'qa',
            method: 'submitQuestion',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'qa',
          methodName: 'submitQuestion',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'participantToken': participantToken,
            'text': text,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_id9xo6ft.QuestionInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<List<_id9xo6ft.QuestionInfo>> listQuestions(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String token,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'qa',
            method: 'listQuestions',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'qa',
          methodName: 'listQuestions',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'token': token,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<List<_id9xo6ft.QuestionInfo>>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_id9xo6ft.QuestionInfo> upvoteQuestion(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String participantToken,
    int questionId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'qa',
            method: 'upvoteQuestion',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'qa',
          methodName: 'upvoteQuestion',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'participantToken': participantToken,
            'questionId': questionId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_id9xo6ft.QuestionInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_id9xo6ft.QuestionInfo> moderateQuestion(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int questionId,
    _it4wn006.QuestionAction action,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'qa',
            method: 'moderateQuestion',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'qa',
          methodName: 'moderateQuestion',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'questionId': questionId,
            'action': action,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_id9xo6ft.QuestionInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _QuizEndpoint {
  _QuizEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_igf3td0h.Leaderboard> getLeaderboard(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String token,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'quiz',
            method: 'getLeaderboard',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'quiz',
          methodName: 'getLeaderboard',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'token': token,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_igf3td0h.Leaderboard>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _ReportEndpoint {
  _ReportEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_itq500m3.RoomAnalytics> getAnalytics(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'report',
            method: 'getAnalytics',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'report',
          methodName: 'getAnalytics',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_itq500m3.RoomAnalytics>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ivtwm1wb.CsvFile> exportAnswersCsv(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'report',
            method: 'exportAnswersCsv',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'report',
          methodName: 'exportAnswersCsv',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_ivtwm1wb.CsvFile>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _RoomEndpoint {
  _RoomEndpoint(
    this._endpointDispatch,
    this._serializationManager,
  );

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_id22aiya.RoomCreated> createRoom(
    _ist.TestSessionBuilder sessionBuilder,
    String roomName, {
    String? description,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'createRoom',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'createRoom',
          parameters: _ist.testObjectToJson({
            'roomName': roomName,
            'description': description,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_id22aiya.RoomCreated>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i83mg0zb.RoomInfo> previewRoom(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'previewRoom',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'previewRoom',
          parameters: _ist.testObjectToJson({'roomCode': roomCode}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i83mg0zb.RoomInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i69jek9o.JoinResult> joinRoom(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String nickname,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'joinRoom',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'joinRoom',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'nickname': nickname,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i69jek9o.JoinResult>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iotfzeuf.RoomState> getRoomState(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String token,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'getRoomState',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'getRoomState',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'token': token,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iotfzeuf.RoomState>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iotfzeuf.RoomState> endRoom(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'endRoom',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'endRoom',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iotfzeuf.RoomState>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i83mg0zb.RoomInfo> setRoomLock(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    bool locked,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'setRoomLock',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'setRoomLock',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'locked': locked,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_i83mg0zb.RoomInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iotfzeuf.RoomState> removeParticipant(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String hostToken,
    int participantId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession =
          (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
            endpoint: 'room',
            method: 'removeParticipant',
          );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'room',
          methodName: 'removeParticipant',
          parameters: _ist.testObjectToJson({
            'roomCode': roomCode,
            'hostToken': hostToken,
            'participantId': participantId,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue =
            await (_localCallContext.method.call(
                  _localUniqueSession,
                  _localCallContext.arguments,
                )
                as _ida.Future<_iotfzeuf.RoomState>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Stream<_ivjyplr2.RoomEvent> streamRoom(
    _ist.TestSessionBuilder sessionBuilder,
    String roomCode,
    String token,
  ) {
    var _localTestStreamManager = _ist.TestStreamManager<_ivjyplr2.RoomEvent>();
    _ist.callStreamFunctionAndHandleExceptions(
      () async {
        var _localUniqueSession =
            (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
              endpoint: 'room',
              method: 'streamRoom',
            );
        var _localCallContext = await _endpointDispatch
            .getMethodStreamCallContext(
              createSessionCallback: (_) => _localUniqueSession,
              endpointPath: 'room',
              methodName: 'streamRoom',
              arguments: {
                'roomCode': roomCode,
                'token': token,
              },
              requestedInputStreams: [],
              serializationManager: _serializationManager,
            );
        await _localTestStreamManager.callStreamMethod(
          _localCallContext,
          _localUniqueSession,
          {},
        );
      },
      _localTestStreamManager.outputStreamController,
    );
    return _localTestStreamManager.outputStreamController.stream;
  }
}

class _PollExpiryCallFutureCall {
  Future<void> closeIfExpired(
    _ist.TestSessionBuilder sessionBuilder,
    int pollId,
  ) async {
    var object = _i6ygqqxi.PollExpiryCallCloseIfExpiredModel(pollId: pollId);
    var _localUniqueSession =
        (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild();
    try {
      await _iz14xp6v.PollExpiryCallCloseIfExpiredFutureCall().invoke(
        _localUniqueSession,
        object,
      );
    } finally {
      await _localUniqueSession.close();
    }
  }
}
