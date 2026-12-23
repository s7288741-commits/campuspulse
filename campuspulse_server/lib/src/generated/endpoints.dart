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
import 'package:campuspulse_server/src/generated/future_calls.dart'
    as _iz14xp6v;
import 'package:campuspulse_server/src/generated/polls/models/poll_kind.dart'
    as _irrep8uu;
import 'package:campuspulse_server/src/generated/qa/models/question_action.dart'
    as _it4wn006;
import 'package:serverpod/serverpod.dart' as _is;
import '../greetings/greeting_endpoint.dart' as _il624ik7;
import '../polls/poll_endpoint.dart' as _ia14f6eo;
import '../qa/qa_endpoint.dart' as _i0qgkg07;
import '../quiz/quiz_endpoint.dart' as _iskif4sw;
import '../report/report_endpoint.dart' as _i935t4yz;
import '../rooms/room_endpoint.dart' as _idkvzxf4;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
      'poll': _ia14f6eo.PollEndpoint()
        ..initialize(
          server,
          'poll',
          null,
        ),
      'qa': _i0qgkg07.QaEndpoint()
        ..initialize(
          server,
          'qa',
          null,
        ),
      'quiz': _iskif4sw.QuizEndpoint()
        ..initialize(
          server,
          'quiz',
          null,
        ),
      'report': _i935t4yz.ReportEndpoint()
        ..initialize(
          server,
          'report',
          null,
        ),
      'room': _idkvzxf4.RoomEndpoint()
        ..initialize(
          server,
          'room',
          null,
        ),
    };
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
    connectors['poll'] = _is.EndpointConnector(
      name: 'poll',
      endpoint: endpoints['poll']!,
      methodConnectors: {
        'createPoll': _is.MethodConnector(
          name: 'createPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'options': _is.ParameterDescription(
              name: 'options',
              type: _is.getType<List<String>>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_irrep8uu.PollKind?>(),
              nullable: true,
            ),
            'correctOption': _is.ParameterDescription(
              name: 'correctOption',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMin': _is.ParameterDescription(
              name: 'ratingMin',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMax': _is.ParameterDescription(
              name: 'ratingMax',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).createPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['question'],
                    params['options'],
                    kind: params['kind'],
                    correctOption: params['correctOption'],
                    ratingMin: params['ratingMin'],
                    ratingMax: params['ratingMax'],
                    durationSeconds: params['durationSeconds'],
                  ),
        ),
        'updateDraftPoll': _is.MethodConnector(
          name: 'updateDraftPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'options': _is.ParameterDescription(
              name: 'options',
              type: _is.getType<List<String>>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_irrep8uu.PollKind?>(),
              nullable: true,
            ),
            'correctOption': _is.ParameterDescription(
              name: 'correctOption',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMin': _is.ParameterDescription(
              name: 'ratingMin',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMax': _is.ParameterDescription(
              name: 'ratingMax',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).updateDraftPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                    params['question'],
                    params['options'],
                    kind: params['kind'],
                    correctOption: params['correctOption'],
                    ratingMin: params['ratingMin'],
                    ratingMax: params['ratingMax'],
                    durationSeconds: params['durationSeconds'],
                  ),
        ),
        'deleteDraftPoll': _is.MethodConnector(
          name: 'deleteDraftPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).deleteDraftPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                  ),
        ),
        'reorderDraftPolls': _is.MethodConnector(
          name: 'reorderDraftPolls',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollIds': _is.ParameterDescription(
              name: 'pollIds',
              type: _is.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['poll'] as _ia14f6eo.PollEndpoint)
                  .reorderDraftPolls(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollIds'],
                  ),
        ),
        'startPoll': _is.MethodConnector(
          name: 'startPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).startPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                    durationSeconds: params['durationSeconds'],
                  ),
        ),
        'startNextPoll': _is.MethodConnector(
          name: 'startNextPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'afterPollId': _is.ParameterDescription(
              name: 'afterPollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).startNextPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['afterPollId'],
                    durationSeconds: params['durationSeconds'],
                  ),
        ),
        'launchPoll': _is.MethodConnector(
          name: 'launchPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'options': _is.ParameterDescription(
              name: 'options',
              type: _is.getType<List<String>>(),
              nullable: false,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_irrep8uu.PollKind?>(),
              nullable: true,
            ),
            'correctOption': _is.ParameterDescription(
              name: 'correctOption',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMin': _is.ParameterDescription(
              name: 'ratingMin',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'ratingMax': _is.ParameterDescription(
              name: 'ratingMax',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).launchPoll(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['question'],
                    params['options'],
                    durationSeconds: params['durationSeconds'],
                    kind: params['kind'],
                    correctOption: params['correctOption'],
                    ratingMin: params['ratingMin'],
                    ratingMax: params['ratingMax'],
                  ),
        ),
        'endPoll': _is.MethodConnector(
          name: 'endPoll',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['poll'] as _ia14f6eo.PollEndpoint).endPoll(
                session,
                params['roomCode'],
                params['hostToken'],
                params['pollId'],
              ),
        ),
        'pauseTimer': _is.MethodConnector(
          name: 'pauseTimer',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).pauseTimer(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                  ),
        ),
        'resumeTimer': _is.MethodConnector(
          name: 'resumeTimer',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).resumeTimer(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                  ),
        ),
        'startTimer': _is.MethodConnector(
          name: 'startTimer',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'durationSeconds': _is.ParameterDescription(
              name: 'durationSeconds',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).startTimer(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                    params['durationSeconds'],
                  ),
        ),
        'submitVote': _is.MethodConnector(
          name: 'submitVote',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantToken': _is.ParameterDescription(
              name: 'participantToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'optionId': _is.ParameterDescription(
              name: 'optionId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).submitVote(
                    session,
                    params['roomCode'],
                    params['participantToken'],
                    params['pollId'],
                    params['optionId'],
                  ),
        ),
        'submitChoices': _is.MethodConnector(
          name: 'submitChoices',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantToken': _is.ParameterDescription(
              name: 'participantToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'optionIds': _is.ParameterDescription(
              name: 'optionIds',
              type: _is.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).submitChoices(
                    session,
                    params['roomCode'],
                    params['participantToken'],
                    params['pollId'],
                    params['optionIds'],
                  ),
        ),
        'submitText': _is.MethodConnector(
          name: 'submitText',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantToken': _is.ParameterDescription(
              name: 'participantToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).submitText(
                    session,
                    params['roomCode'],
                    params['participantToken'],
                    params['pollId'],
                    params['text'],
                  ),
        ),
        'revealResults': _is.MethodConnector(
          name: 'revealResults',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).revealResults(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['pollId'],
                  ),
        ),
        'getPollResults': _is.MethodConnector(
          name: 'getPollResults',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'pollId': _is.ParameterDescription(
              name: 'pollId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['poll'] as _ia14f6eo.PollEndpoint).getPollResults(
                    session,
                    params['roomCode'],
                    params['token'],
                    params['pollId'],
                  ),
        ),
      },
    );
    connectors['qa'] = _is.EndpointConnector(
      name: 'qa',
      endpoint: endpoints['qa']!,
      methodConnectors: {
        'submitQuestion': _is.MethodConnector(
          name: 'submitQuestion',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantToken': _is.ParameterDescription(
              name: 'participantToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['qa'] as _i0qgkg07.QaEndpoint).submitQuestion(
                    session,
                    params['roomCode'],
                    params['participantToken'],
                    params['text'],
                  ),
        ),
        'listQuestions': _is.MethodConnector(
          name: 'listQuestions',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['qa'] as _i0qgkg07.QaEndpoint).listQuestions(
                    session,
                    params['roomCode'],
                    params['token'],
                  ),
        ),
        'upvoteQuestion': _is.MethodConnector(
          name: 'upvoteQuestion',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantToken': _is.ParameterDescription(
              name: 'participantToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'questionId': _is.ParameterDescription(
              name: 'questionId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['qa'] as _i0qgkg07.QaEndpoint).upvoteQuestion(
                    session,
                    params['roomCode'],
                    params['participantToken'],
                    params['questionId'],
                  ),
        ),
        'moderateQuestion': _is.MethodConnector(
          name: 'moderateQuestion',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'questionId': _is.ParameterDescription(
              name: 'questionId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'action': _is.ParameterDescription(
              name: 'action',
              type: _is.getType<_it4wn006.QuestionAction>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['qa'] as _i0qgkg07.QaEndpoint).moderateQuestion(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['questionId'],
                    params['action'],
                  ),
        ),
      },
    );
    connectors['quiz'] = _is.EndpointConnector(
      name: 'quiz',
      endpoint: endpoints['quiz']!,
      methodConnectors: {
        'getLeaderboard': _is.MethodConnector(
          name: 'getLeaderboard',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _iskif4sw.QuizEndpoint).getLeaderboard(
                    session,
                    params['roomCode'],
                    params['token'],
                  ),
        ),
      },
    );
    connectors['report'] = _is.EndpointConnector(
      name: 'report',
      endpoint: endpoints['report']!,
      methodConnectors: {
        'getAnalytics': _is.MethodConnector(
          name: 'getAnalytics',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['report'] as _i935t4yz.ReportEndpoint)
                  .getAnalytics(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                  ),
        ),
        'exportAnswersCsv': _is.MethodConnector(
          name: 'exportAnswersCsv',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['report'] as _i935t4yz.ReportEndpoint)
                  .exportAnswersCsv(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                  ),
        ),
      },
    );
    connectors['room'] = _is.EndpointConnector(
      name: 'room',
      endpoint: endpoints['room']!,
      methodConnectors: {
        'createRoom': _is.MethodConnector(
          name: 'createRoom',
          params: {
            'roomName': _is.ParameterDescription(
              name: 'roomName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _idkvzxf4.RoomEndpoint).createRoom(
                    session,
                    params['roomName'],
                    description: params['description'],
                  ),
        ),
        'previewRoom': _is.MethodConnector(
          name: 'previewRoom',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _idkvzxf4.RoomEndpoint).previewRoom(
                    session,
                    params['roomCode'],
                  ),
        ),
        'joinRoom': _is.MethodConnector(
          name: 'joinRoom',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'nickname': _is.ParameterDescription(
              name: 'nickname',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _idkvzxf4.RoomEndpoint).joinRoom(
                session,
                params['roomCode'],
                params['nickname'],
              ),
        ),
        'getRoomState': _is.MethodConnector(
          name: 'getRoomState',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _idkvzxf4.RoomEndpoint).getRoomState(
                    session,
                    params['roomCode'],
                    params['token'],
                  ),
        ),
        'endRoom': _is.MethodConnector(
          name: 'endRoom',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _idkvzxf4.RoomEndpoint).endRoom(
                session,
                params['roomCode'],
                params['hostToken'],
              ),
        ),
        'setRoomLock': _is.MethodConnector(
          name: 'setRoomLock',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'locked': _is.ParameterDescription(
              name: 'locked',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _idkvzxf4.RoomEndpoint).setRoomLock(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['locked'],
                  ),
        ),
        'removeParticipant': _is.MethodConnector(
          name: 'removeParticipant',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'participantId': _is.ParameterDescription(
              name: 'participantId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _idkvzxf4.RoomEndpoint)
                  .removeParticipant(
                    session,
                    params['roomCode'],
                    params['hostToken'],
                    params['participantId'],
                  ),
        ),
        'streamRoom': _is.MethodStreamConnector(
          name: 'streamRoom',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['room'] as _idkvzxf4.RoomEndpoint).streamRoom(
                session,
                params['roomCode'],
                params['token'],
              ),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _iz14xp6v.FutureCalls();
  }
}
