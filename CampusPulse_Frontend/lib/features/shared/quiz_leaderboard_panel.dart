import 'package:campuspulse_client/campuspulse_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/plural.dart';
import '../../core/widgets/widgets.dart';
import '../../data/backend/live_mappers.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

/// The room's quiz leaderboard from the server (live mode).
///
/// Points come only from quiz polls the host has revealed, 1 per right
/// answer; the server computes them, this widget only shows them. It loads
/// again whenever another quiz poll is revealed.
class QuizLeaderboardPanel extends ConsumerStatefulWidget {
  const QuizLeaderboardPanel({super.key, required this.roomId, this.meId});
  final String roomId;

  /// The viewer's participant id, highlighted as "You".
  final String? meId;

  @override
  ConsumerState<QuizLeaderboardPanel> createState() =>
      _QuizLeaderboardPanelState();
}

class _QuizLeaderboardPanelState extends ConsumerState<QuizLeaderboardPanel> {
  api.Leaderboard? _board;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final board = await ref
          .read(liveSessionProvider)
          .leaderboard(widget.roomId);
      if (!mounted) return;
      setState(() {
        _board = board;
        _loading = false;
      });
    } on LiveError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // A newly revealed quiz changes the scores: load them again.
    ref.listen(
      pollsProvider.select(
        (list) => list
            .where(
              (p) =>
                  p.roomId == widget.roomId &&
                  p.kind == PollKind.quiz &&
                  p.status == PollStatus.revealed,
            )
            .length,
      ),
      (previous, next) {
        if (previous != next) _load();
      },
    );

    final board = _board;
    if (_loading && board == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null && board == null) {
      return StatusPanel(
        icon: Icons.cloud_off_rounded,
        title: 'The leaderboard didn\u2019t load',
        message: _error,
        tone: FeedbackTone.error,
        actions: [SecondaryButton(label: 'Try again', onPressed: _load)],
      );
    }
    if (board == null || board.revealedQuizzes == 0) {
      return const EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'No quiz scores yet',
        message:
            'Points come from Quiz polls: one point for each right answer, '
            'counted when the host reveals the results.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'From ${plural(board.revealedQuizzes, 'revealed quiz', 'revealed '
              'quizzes')}. Equal points share a place.',
          style: AppText.caption(),
        ),
        const SizedBox(height: 14),
        if (board.entries.isEmpty)
          const EmptyState(
            icon: Icons.groups_outlined,
            title: 'Nobody is in the room',
          ),
        for (final e in board.entries)
          _Row(entry: e, isMe: LiveMappers.id(e.participantId) == widget.meId),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.isMe});
  final api.LeaderboardEntry entry;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final top = entry.rank == 1 && entry.points > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        label:
            'Place ${entry.rank}, ${isMe ? 'you' : entry.nickname}, '
            '${plural(entry.points, 'point')}',
        child: ExcludeSemantics(
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    '${entry.rank}',
                    style: AppText.serif(
                      22,
                      color: top ? AppColors.accentLight : AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    isMe ? '${entry.nickname} (you)' : entry.nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      color: isMe ? AppColors.accentLight : AppColors.text,
                    ),
                  ),
                ),
                Text(
                  '${plural(entry.answered, 'answer')} \u00b7 ',
                  style: AppText.caption(),
                ),
                Text(
                  plural(entry.points, 'point'),
                  style: AppText.code(14, color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
