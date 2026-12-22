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
import 'host_room_scope.dart';

/// Host view of the session leaderboard.
class HostLeaderboardScreen extends ConsumerStatefulWidget {
  const HostLeaderboardScreen({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<HostLeaderboardScreen> createState() => _State();
}

class _State extends ConsumerState<HostLeaderboardScreen> {
  bool _perPoll = false;

  @override
  Widget build(BuildContext context) {
    return HostRoomScope(
      roomId: widget.roomId,
      builder: (context, room) {
        if (AppConfig.isLive) {
          return PageFrame(
            section: AppSection.host,
            roomId: room.id,
            showBack: true,
            onBack: () => context.go(AppRoutes.hostRoom(room.id)),
            maxWidth: 900,
            child: Padding(
              padding: const EdgeInsets.only(top: 28, bottom: 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'QUIZ',
                    style: AppText.label(color: AppColors.accent, spacing: 4),
                  ),
                  const SizedBox(height: 14),
                  Text('Leaderboard', style: AppText.headline(context)),
                  const SizedBox(height: 8),
                  Text(
                    'Everyone in the room sees this board. It shows points, '
                    'never anyone\u2019s answers.',
                    style: AppText.lead(context),
                  ),
                  const SizedBox(height: 22),
                  HostRoomTabs(roomId: room.id, current: 'leaderboard'),
                  const SizedBox(height: 24),
                  QuizLeaderboardPanel(roomId: room.id),
                ],
              ),
            ),
          );
        }
        final focus = ref.watch(focusPollProvider(room.id));
        final perPoll = _perPoll && focus != null;
        final entries = ref.watch(
          leaderboardProvider((
            roomId: room.id,
            pollId: perPoll ? focus.id : null,
          )),
        );
        final enabled = !ref.watch(leaderboardOffProvider).contains(room.id);
        final active = entries.any((e) => e.points > 0);

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 900,
          child: Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ENGAGEMENT',
                  style: AppText.label(color: AppColors.accent, spacing: 4),
                ),
                const SizedBox(height: 14),
                Text('Leaderboard', style: AppText.headline(context)),
                const SizedBox(height: 8),
                Text(
                  'Points for taking part, for this session only.',
                  style: AppText.lead(context),
                ),
                const SizedBox(height: 22),
                HostRoomTabs(roomId: room.id, current: 'leaderboard'),
                const LocalOnlyNotice(feature: 'the leaderboard'),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 20,
                  runSpacing: 14,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ScopeToggle(
                      perPoll: perPoll,
                      pollEnabled: focus != null,
                      onChanged: (v) => setState(() => _perPoll = v),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          enabled
                              ? 'Shown to participants'
                              : 'Hidden from participants',
                          style: AppText.caption(),
                        ),
                        const SizedBox(width: 10),
                        Switch(
                          value: enabled,
                          activeThumbColor: AppColors.accent,
                          onChanged: room.status == RoomStatus.ended
                              ? null
                              : (v) => ref
                                    .read(leaderboardOffProvider.notifier)
                                    .setEnabled(room.id, v),
                        ),
                      ],
                    ),
                  ],
                ),
                if (perPoll) ...[
                  const SizedBox(height: 14),
                  Text(
                    focus.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.serif(20, color: AppColors.text),
                  ),
                ],
                const SizedBox(height: 28),
                if (entries.isEmpty)
                  const EmptyState(
                    icon: Icons.emoji_events_outlined,
                    title: 'No one to rank yet',
                    message: 'Participants appear here once they join and answer a poll.',
                  )
                else if (!active)
                  EmptyState(
                    icon: Icons.emoji_events_outlined,
                    title: 'No points yet',
                    message: perPoll
                        ? 'Nobody has answered this poll yet.'
                        : 'Points start as soon as participants answer a poll.',
                    actionLabel: room.status == RoomStatus.ended
                        ? null
                        : 'Create a poll',
                    onAction: room.status == RoomStatus.ended
                        ? null
                        : () => context.go(AppRoutes.hostPollCreate(room.id)),
                  )
                else ...[
                  FadeIn(child: Podium(entries: entries)),
                  const SizedBox(height: 28),
                  for (var i = 3; i < entries.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LeaderboardRow(
                        entry: entries[i],
                        showMovement: !perPoll,
                        onTap: () => _details(entries[i]),
                      ),
                    ),
                  if (entries.length <= 3)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: GhostButton(
                          label:
                              'View ${entries.first.nickname}\u2019s details',
                          compact: true,
                          onPressed: () => _details(entries.first),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    'Tap a row for the points breakdown.',
                    textAlign: TextAlign.center,
                    style: AppText.caption(),
                  ),
                ],
                const SizedBox(height: 28),
                const PointsGuide(),
              ],
            ),
          ),
        );
      },
    );
  }

  void _details(LeaderboardEntry e) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.deep,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => EntryDetails(entry: e),
    );
  }
}

/// Points breakdown for one participant. Nickname and counts only.
class EntryDetails extends StatelessWidget {
  const EntryDetails({super.key, required this.entry});
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.body(
                color: strong ? AppColors.text : AppColors.textMuted,
              ),
            ),
          ),
          Text(
            value,
            style: AppText.code(
              strong ? 18 : 15,
              color: AppColors.text,
              weight: strong ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AvatarBadge(name: e.nickname, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.nickname, style: AppText.serif(26)),
                      Text('Rank ${e.rank}', style: AppText.caption()),
                    ],
                  ),
                ),
                MovementBadge(e.movement),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(color: Color(0x24FFFFFF), height: 1),
            line('Polls answered', '${e.pollsAnswered} of ${e.pollsEligible}'),
            line('Answered with the room', '${e.majorityHits}'),
            line('Current streak', '${e.streak}'),
            const Divider(color: Color(0x24FFFFFF), height: 1),
            line('Participation', '+${e.participationPoints}'),
            line('Top answer', '+${e.majorityPoints}'),
            line('Streak bonus', '+${e.streakPoints}'),
            line('Approved questions', '+${e.questionPoints}'),
            const Divider(color: Color(0x24FFFFFF), height: 1),
            line('Total points', '${e.points}', strong: true),
          ],
        ),
      ),
    );
  }
}
