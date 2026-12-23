/// Central route definitions. Screens link through these, never raw strings.
abstract final class AppRoutes {
  // Public
  static const landing = '/';
  static const hostEntry = '/host';
  static const join = '/join';
  static const joinScan = '/join/scan';
  static const joinIdentity = '/join/identity';

  // Host
  static const hostHome = '/host/home';
  static const hostCreateRoom = '/host/create-room';

  static const hostRoomPattern = '/host/room/:roomId';
  static const hostShareRoomPattern = '/host/room/:roomId/share';
  static const hostParticipantsPattern = '/host/room/:roomId/participants';
  static const hostPollCreatePattern = '/host/room/:roomId/poll/create';
  static const hostPollPattern = '/host/room/:roomId/poll/:pollId';
  static const hostPollResultsPattern =
      '/host/room/:roomId/poll/:pollId/results';
  static const hostHistoryPattern = '/host/room/:roomId/history';
  static const hostPollsPattern = '/host/room/:roomId/polls';
  static const hostQaPattern = '/host/room/:roomId/qa';
  static const hostLeaderboardPattern = '/host/room/:roomId/leaderboard';
  static const hostAnalyticsPattern = '/host/room/:roomId/analytics';

  static String hostRoom(String roomId) => '/host/room/$roomId';
  static String hostShareRoom(String roomId) => '/host/room/$roomId/share';
  static String hostParticipants(String roomId) =>
      '/host/room/$roomId/participants';
  static String hostPollCreate(String roomId) =>
      '/host/room/$roomId/poll/create';
  static String hostPoll(String roomId, String pollId) =>
      '/host/room/$roomId/poll/$pollId';
  static String hostPollResults(String roomId, String pollId) =>
      '/host/room/$roomId/poll/$pollId/results';
  static String hostHistory(String roomId) => '/host/room/$roomId/history';
  static String hostPolls(String roomId) => '/host/room/$roomId/polls';
  static String hostQa(String roomId) => '/host/room/$roomId/qa';
  static String hostLeaderboard(String roomId) =>
      '/host/room/$roomId/leaderboard';
  static String hostAnalytics(String roomId) => '/host/room/$roomId/analytics';

  // Participant
  static const participantWaitingPattern = '/participant/waiting/:roomId';
  static const participantPollPattern = '/participant/poll/:pollId';
  static const participantSubmittedPattern =
      '/participant/poll/:pollId/submitted';
  static const participantResultsPattern = '/participant/poll/:pollId/results';
  static const participantCompletedPattern = '/participant/completed/:roomId';
  static const participantQaPattern = '/participant/qa/:roomId';
  static const participantLeaderboardPattern =
      '/participant/leaderboard/:roomId';

  static String participantWaiting(String roomId) =>
      '/participant/waiting/$roomId';
  static String participantPoll(String pollId) => '/participant/poll/$pollId';
  static String participantSubmitted(String pollId) =>
      '/participant/poll/$pollId/submitted';
  static String participantResults(String pollId) =>
      '/participant/poll/$pollId/results';
  static String participantCompleted(String roomId) =>
      '/participant/completed/$roomId';
  static String participantQa(String roomId) => '/participant/qa/$roomId';
  static String participantLeaderboard(String roomId) =>
      '/participant/leaderboard/$roomId';

  /// After a reload of [path]: signs this tab back in, then shows it.
  static const resume = '/resume';
  static String resumeAt(String path) =>
      Uri(path: resume, queryParameters: {'to': path}).toString();

  static String hostPollEdit(String roomId, String pollId) =>
      '${hostPollCreate(roomId)}?edit=$pollId';

  // Development only
  static const foundation = '/foundation';
}
