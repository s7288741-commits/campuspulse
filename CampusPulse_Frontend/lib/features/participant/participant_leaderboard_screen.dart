import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../domain/engagement.dart';
import '../../state/insight_providers.dart';
import '../../state/qa_providers.dart';
import '../shared/quiz_leaderboard_panel.dart';
import 'participant_scope.dart';
import '../../core/utils/plural.dart';

/// Participant view: my standing, the top of the room, how points work.
class ParticipantLeaderboardScreen extends ConsumerWidget {
  const ParticipantLeaderboardScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ParticipantScope(
      roomId: roomId,
      redirectIfEnded: false,
      builder: (context, room, me) => _Board(room: room, me: me!),
    );
  }
}

class _Board extends ConsumerStatefulWidget {
  const _Board({required this.room, required this.me});
  final Room room;
  final Participant me;

  @override
  ConsumerState<_Board> createState() => _BoardState();
}

class _BoardState extends ConsumerState<_Board> {
  bool _perPoll = false;

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final me = widget.me;
    if (AppConfig.isLive) {
      return ParticipantFrame(
        room: room,
        me: me,
        child: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (room.status != RoomStatus.ended) ...[
                ParticipantTabs(roomId: room.id, current: 'leaderboard'),
                LivePollNotice(roomId: room.id),
              ],
              const SizedBox(height: 24),
              Text('Leaderboard', style: AppText.headlineSm(context)),
              const SizedBox(height: 20),
              QuizLeaderboardPanel(roomId: room.id, meId: me.id),
            ],
          ),
        ),
      );
    }
    final off = ref.watch(leaderboardOffProvider).contains(room.id);
    final focus = ref.watch(focusPollProvider(room.id));
    final perPoll = _perPoll && focus != null;
    final entries = ref.watch(
      leaderboardProvider((roomId: room.id, pollId: perPoll ? focus.id : null)),
    );
    final mine = entries.where((e) => e.participantId == me.id).firstOrNull;
    final ended = room.status == RoomStatus.ended;

    return ParticipantFrame(
      room: room,
      me: me,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!ended) ...[
              ParticipantTabs(roomId: room.id, current: 'leaderboard'),
              LivePollNotice(roomId: room.id),
            ],
            const LocalOnlyNotice(feature: 'the leaderboard'),
            const SizedBox(height: 24),
            Text('Leaderboard', style: AppText.headlineSm(context)),
            const SizedBox(height: 8),
            Text(
              'Points for taking part. Only nicknames and scores are shown.',
              style: AppText.body(),
            ),
            const SizedBox(height: 22),
            if (off)
              const StatusPanel(
                icon: Icons.visibility_off_outlined,
                title: 'Leaderboard is off',
                message:
                    'The host has turned the leaderboard off for this room.',
              )
            else ...[
              ScopeToggle(
                perPoll: perPoll,
                pollEnabled: focus != null,
                onChanged: (v) => setState(() => _perPoll = v),
              ),
              const SizedBox(height: 22),
              if (mine != null) _Standing(entry: mine, entries: entries),
              const SizedBox(height: 28),
              if (!entries.any((e) => e.points > 0))
                const EmptyState(
                  icon: Icons.emoji_events_outlined,
                  title: 'No points yet',
                  message: 'Answer a poll to get on the board.',
                  compact: true,
                )
              else ...[
                Podium(entries: entries, youId: me.id),
                const SizedBox(height: 24),
                ..._rows(entries, me.id, perPoll),
              ],
              const SizedBox(height: 24),
              const PointsGuide(),
            ],
            if (ended) ...[
              const SizedBox(height: 24),
              GhostButton(
                label: 'Back to summary',
                onPressed: () =>
                    context.go(AppRoutes.participantCompleted(room.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Ranks 4 to 10, then your own row if you are further down.
  List<Widget> _rows(
    List<LeaderboardEntry> entries,
    String meId,
    bool perPoll,
  ) {
    final shown = <Widget>[];
    Widget row(LeaderboardEntry e) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LeaderboardRow(
        entry: e,
        isYou: e.participantId == meId,
        showMovement: !perPoll,
      ),
    );
    for (var i = 3; i < entries.length && i < 10; i++) {
      shown.add(row(entries[i]));
    }
    final myIndex = entries.indexWhere((e) => e.participantId == meId);
    if (myIndex >= 10) {
      shown.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(
            child: Text('\u00b7  \u00b7  \u00b7', style: AppText.caption()),
          ),
        ),
      );
      shown.add(row(entries[myIndex]));
    }
    return shown;
  }
}

class _Standing extends StatelessWidget {
  const _Standing({required this.entry, required this.entries});
  final LeaderboardEntry entry;
  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final average = entries.isEmpty
        ? 0.0
        : entries.fold<int>(0, (s, o) => s + o.points) / entries.length;
    final beaten = entries.where((o) => o.points < e.points).length;
    final share = entries.length > 1 ? beaten / (entries.length - 1) : 0.0;

    return GlassCard(
      highlight: true,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR RANK',
                    style: AppText.label(
                      color: AppColors.textMuted,
                      size: 11,
                      spacing: 2.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '#${e.rank}',
                    style: AppText.code(
                      44,
                      color: rankColor(e.rank),
                      weight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${e.points}',
                    style: AppText.code(
                      30,
                      color: AppColors.text,
                      weight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    'POINTS',
                    style: AppText.label(
                      color: AppColors.textMuted,
                      size: 10,
                      spacing: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              MovementBadge(e.movement),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Polls answered',
                  style: AppText.caption(color: AppColors.text),
                ),
              ),
              Text(
                '${e.pollsAnswered} of ${e.pollsEligible}',
                style: AppText.code(13, color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: e.participationRate),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 22,
            runSpacing: 8,
            children: [
              if (e.streak >= 2)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: AppColors.ember,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${plural(e.streak, 'poll')} in a row',
                      style: AppText.caption(color: AppColors.ember),
                    ),
                  ],
                ),
              Text(
                'Room average ${average.toStringAsFixed(0)} pts',
                style: AppText.caption(),
              ),
              if (entries.length > 1)
                Text(
                  'Ahead of ${(share * 100).round()}% of the room',
                  style: AppText.caption(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
