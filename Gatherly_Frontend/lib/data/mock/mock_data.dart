import '../models.dart';

/// Single source of sample data. Every screen reads from here (through the
/// providers) so host and participant views always agree.
///
/// MOCK ONLY: replaced by the Serverpod client at integration time.
abstract final class MockData {
  static const sampleRoomId = 'room-1';
  static const sampleRoomCode = 'GTH7K2';

  static List<Room> rooms() {
    final now = DateTime.now();
    return [
      Room(
        id: sampleRoomId,
        name: 'Programming Workshop',
        code: sampleRoomCode,
        description: 'Hands-on session for the coding club.',
        status: RoomStatus.live,
        createdAt: now.subtract(const Duration(minutes: 34)),
      ),
      Room(
        id: 'room-0',
        name: 'Intro to Flutter Meetup',
        code: 'FLT3M9',
        status: RoomStatus.ended,
        createdAt: now.subtract(const Duration(days: 6)),
        participantCount: 28,
      ),
      Room(
        id: 'room-00',
        name: 'Hack Night Kickoff',
        code: 'HCK5N1',
        status: RoomStatus.ended,
        createdAt: now.subtract(const Duration(days: 19)),
        participantCount: 41,
      ),
    ];
  }

  static const _names = [
    'Aarav',
    'Meera',
    'Kabir',
    'Isha',
    'Rohan',
    'Diya',
    'Vihaan',
    'Anaya',
    'Arjun',
    'Saanvi',
    'Dev',
    'Tara',
  ];

  /// Twelve participants in the sample room.
  static List<Participant> participants() {
    final now = DateTime.now();
    return [
      for (var i = 0; i < _names.length; i++)
        Participant(
          id: 'p-$i',
          roomId: sampleRoomId,
          nickname: _names[i],
          joinedAt: now.subtract(Duration(minutes: 40 - i)),
        ),
    ];
  }

  /// Two finished polls, newest first. Each one's votes sum to the headcount
  /// that voted, and [ballots] says who voted for what.
  static List<Poll> polls() {
    final now = DateTime.now();
    return [
      Poll(
        id: 'poll-0',
        roomId: sampleRoomId,
        question: 'What time works best for the next session?',
        status: PollStatus.closed,
        eligible: 12,
        createdAt: now.subtract(const Duration(minutes: 20)),
        options: const [
          PollOption(id: 'o-0', label: 'Morning', votes: 3),
          PollOption(id: 'o-1', label: 'Afternoon', votes: 4),
          PollOption(id: 'o-2', label: 'Evening', votes: 5),
        ],
      ),
      Poll(
        id: 'poll-m1',
        roomId: sampleRoomId,
        question: 'Which topic should we cover first?',
        status: PollStatus.revealed,
        eligible: 12,
        createdAt: now.subtract(const Duration(minutes: 28)),
        options: const [
          PollOption(id: 'm-0', label: 'Widgets', votes: 5),
          PollOption(id: 'm-1', label: 'State management', votes: 4),
          PollOption(id: 'm-2', label: 'Testing', votes: 1),
        ],
      ),
    ];
  }

  /// pollId -> participantId -> optionId, matching the seeded polls above.
  static Map<String, Map<String, String>> ballots() => {
    'poll-0': {
      for (var i = 0; i < 12; i++)
        'p-$i': i < 3
            ? 'o-0'
            : i < 7
            ? 'o-1'
            : 'o-2',
    },
    'poll-m1': {
      for (var i = 0; i < 10; i++)
        'p-$i': i < 5
            ? 'm-0'
            : i < 9
            ? 'm-1'
            : 'm-2',
    },
  };

  /// Sample audience questions for the demo room.
  static List<Question> questions() {
    final now = DateTime.now();
    Question q(
      String id,
      int author,
      String text,
      QuestionStatus status,
      int minutesAgo, {
      bool pinned = false,
      List<int> upvoters = const [],
    }) => Question(
      id: id,
      roomId: sampleRoomId,
      authorId: 'p-$author',
      authorNickname: _names[author],
      text: text,
      status: status,
      createdAt: now.subtract(Duration(minutes: minutesAgo)),
      pinned: pinned,
      upvoterIds: {for (final u in upvoters) 'p-$u'},
    );
    return [
      q(
        'q-1',
        1,
        'When should we use Riverpod instead of setState?',
        QuestionStatus.approved,
        16,
        pinned: true,
        upvoters: [0, 2, 3, 4, 6, 8],
      ),
      q(
        'q-2',
        4,
        'Can we get the slides after the session?',
        QuestionStatus.answered,
        22,
        upvoters: [1, 5, 7],
      ),
      q(
        'q-3',
        7,
        'How do we test widgets that use animations?',
        QuestionStatus.approved,
        9,
        upvoters: [0, 1, 9, 11],
      ),
      q(
        'q-4',
        2,
        'Is Flutter a good fit for a web-only product?',
        QuestionStatus.pending,
        5,
      ),
      q(
        'q-5',
        9,
        'What should I learn after the basics?',
        QuestionStatus.pending,
        3,
      ),
      q(
        'q-7',
        1,
        'What does a good testing strategy look like in Flutter?',
        QuestionStatus.approved,
        7,
        upvoters: [3, 5],
      ),
      q(
        'q-6',
        5,
        'This is a spam message, please ignore it',
        QuestionStatus.hidden,
        12,
      ),
    ];
  }

  /// Names used by the mock "people arriving" simulation.
  static const arrivals = [
    'Nisha',
    'Yash',
    'Pranav',
    'Kiara',
    'Samar',
    'Riya',
    'Neel',
    'Zoya',
    'Ira',
    'Veer',
  ];

  /// A second sample poll for "next poll" demos.
  static const nextQuestion = 'Which day works best for the next workshop?';
  static const nextOptions = ['Saturday', 'Sunday', 'Weekday evening'];

  /// Suggested content for the poll creator.
  static const templateQuestion =
      'Which programming language should we use for our next workshop?';
  static const templateOptions = ['Python', 'Dart', 'JavaScript', 'Rust'];
}
