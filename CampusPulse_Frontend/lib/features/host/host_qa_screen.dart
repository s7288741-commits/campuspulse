import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../domain/qa.dart';
import '../../state/actions.dart';
import '../../state/qa_providers.dart';
import 'host_room_scope.dart';
import '../../core/utils/plural.dart';

enum _Filter { all, pending, approved, answered, setAside }

/// Host moderation view of audience questions.
class HostQaScreen extends ConsumerStatefulWidget {
  const HostQaScreen({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<HostQaScreen> createState() => _HostQaScreenState();
}

class _HostQaScreenState extends ConsumerState<HostQaScreen> {
  _Filter _filter = _Filter.pending;
  QuestionSort _sort = QuestionSort.newest;
  bool _chosen = false;

  bool _matches(Question q) => switch (_filter) {
    _Filter.all => true,
    _Filter.pending => q.status == QuestionStatus.pending,
    _Filter.approved => q.status == QuestionStatus.approved,
    _Filter.answered => q.status == QuestionStatus.answered,
    _Filter.setAside =>
      q.status == QuestionStatus.hidden || q.status == QuestionStatus.rejected,
  };

  void _act(Question q, ModerationAction a) {
    if (AppConfig.isLive) {
      // The server checks the pin limit and the room; its message is shown.
      runLive(context, (live) => live.moderateQuestion(q, a), ref: ref);
      return;
    }
    final ok = moderateQuestion(ref, q, a);
    if (!ok) {
      final msg = a == ModerationAction.pin
          ? 'You can pin up to ${plural(QuestionsNotifier.maxPinned, 'question')}. Unpin one first.'
          : 'This room has ended, so questions can no longer change.';
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return HostRoomScope(
      roomId: widget.roomId,
      builder: (context, room) {
        final all = ref.watch(roomQuestionsProvider(room.id));
        final ended = room.status == RoomStatus.ended;

        // First visit: open on Pending if something is waiting, else All.
        if (!_chosen) {
          _chosen = true;
          final hasPending = all.any((q) => q.status == QuestionStatus.pending);
          _filter = hasPending ? _Filter.pending : _Filter.all;
        }

        int count(bool Function(Question) f) => all.where(f).length;
        final counts = {
          _Filter.all: all.length,
          _Filter.pending: count((q) => q.status == QuestionStatus.pending),
          _Filter.approved: count((q) => q.status == QuestionStatus.approved),
          _Filter.answered: count((q) => q.status == QuestionStatus.answered),
          _Filter.setAside: count(
            (q) =>
                q.status == QuestionStatus.hidden ||
                q.status == QuestionStatus.rejected,
          ),
        };
        final shown = sortQuestions([...all.where(_matches)], _sort);
        final pinned = shown.where((q) => q.pinned).toList();
        final rest = shown.where((q) => !q.pinned).toList();

        Widget card(Question q) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: FadeIn(
            offset: 8,
            duration: const Duration(milliseconds: 350),
            child: QuestionCard(
              question: q,
              actions: ended ? const [] : _actionsFor(q),
              upvote: q.isPublic ? _Votes(count: q.upvotes) : null,
            ),
          ),
        );

        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          showBack: true,
          onBack: () => context.go(AppRoutes.hostRoom(room.id)),
          maxWidth: 980,
          child: Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'LIVE Q&A',
                  style: AppText.label(color: AppColors.accent, spacing: 4),
                ),
                const SizedBox(height: 14),
                Text('Questions', style: AppText.headline(context)),
                const SizedBox(height: 8),
                Text(
                  'Participants ask, you decide what the room sees.',
                  style: AppText.lead(context),
                ),
                const SizedBox(height: 22),
                HostRoomTabs(roomId: room.id, current: 'qa'),
                const SizedBox(height: 24),
                if (ended)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: InlineBanner(
                      message: 'This room has ended. Questions are read-only.',
                    ),
                  ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final f in _Filter.values)
                      _FilterPill(
                        label: switch (f) {
                          _Filter.all => 'All',
                          _Filter.pending => 'Pending',
                          _Filter.approved => 'Approved',
                          _Filter.answered => 'Answered',
                          _Filter.setAside => 'Hidden / rejected',
                        },
                        count: counts[f]!,
                        selected: _filter == f,
                        urgent: f == _Filter.pending && counts[f]! > 0,
                        onTap: () => setState(() => _filter = f),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'SORT',
                      style: AppText.label(
                        color: AppColors.textMuted,
                        size: 11,
                        spacing: 2.4,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _SortToggle(
                      value: _sort,
                      onChanged: (s) => setState(() => _sort = s),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (all.isEmpty)
                  EmptyState(
                    icon: Icons.forum_outlined,
                    title: 'No questions yet',
                    message: 'Participants can ask from the Q&A tab on their phones. New questions wait here for your review.',
                  )
                else if (shown.isEmpty)
                  EmptyState(
                    icon: Icons.inbox_outlined,
                    title: _filter == _Filter.pending
                        ? 'All caught up'
                        : 'Nothing here',
                    message: _filter == _Filter.pending
                        ? 'No questions are waiting for review.'
                        : 'No questions match this filter.',
                    compact: true,
                  )
                else ...[
                  if (pinned.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'PINNED \u00b7 ${pinned.length}',
                        style: AppText.label(
                          color: AppColors.accent,
                          size: 11,
                          spacing: 2.6,
                        ),
                      ),
                    ),
                    for (final q in pinned) card(q),
                    if (rest.isNotEmpty) const SizedBox(height: 10),
                  ],
                  for (final q in rest) card(q),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _actionsFor(Question q) {
    Widget b(
      String label,
      IconData icon,
      ModerationAction a, {
      bool primary = false,
      bool ghost = false,
    }) {
      void tap() => _act(q, a);
      if (primary) {
        return PrimaryButton(
          label: label,
          icon: icon,
          compact: true,
          onPressed: tap,
        );
      }
      return ghost
          ? GhostButton(label: label, icon: icon, compact: true, onPressed: tap)
          : SecondaryButton(
              label: label,
              icon: icon,
              compact: true,
              onPressed: tap,
            );
    }

    switch (q.status) {
      case QuestionStatus.pending:
        return [
          b(
            'Approve',
            Icons.check_rounded,
            ModerationAction.approve,
            primary: true,
          ),
          b(
            'Reject',
            Icons.close_rounded,
            ModerationAction.reject,
            ghost: true,
          ),
        ];
      case QuestionStatus.approved:
        return [
          b(
            'Mark answered',
            Icons.task_alt_rounded,
            ModerationAction.answer,
            primary: true,
          ),
          b(
            q.pinned ? 'Unpin' : 'Pin',
            Icons.push_pin_outlined,
            ModerationAction.pin,
          ),
          b(
            'Hide',
            Icons.visibility_off_outlined,
            ModerationAction.hide,
            ghost: true,
          ),
        ];
      case QuestionStatus.answered:
        return [
          b(
            q.pinned ? 'Unpin' : 'Pin',
            Icons.push_pin_outlined,
            ModerationAction.pin,
          ),
          b(
            'Hide',
            Icons.visibility_off_outlined,
            ModerationAction.hide,
            ghost: true,
          ),
        ];
      case QuestionStatus.hidden:
        return [b('Restore', Icons.undo_rounded, ModerationAction.approve)];
      case QuestionStatus.rejected:
        return [
          b('Approve anyway', Icons.check_rounded, ModerationAction.approve),
        ];
    }
  }
}

class _Votes extends StatelessWidget {
  const _Votes({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: plural(count, 'upvote'),
      child: Container(
        width: 52,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
          color: Colors.white.withValues(alpha: 0.04),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.keyboard_arrow_up_rounded,
              color: AppColors.textMuted,
            ),
            Text(
              '$count',
              style: AppText.code(
                15,
                color: AppColors.text,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.urgent = false,
  });

  final String label;
  final int count;
  final bool selected;
  final bool urgent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = urgent ? AppColors.ember : AppColors.accent;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count',
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? accent : AppColors.line),
            color: selected
                ? accent.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.04),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.sans(
                  13.5,
                  color: selected ? AppColors.text : AppColors.textMuted,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: AppText.code(
                  12.5,
                  color: urgent ? AppColors.ember : AppColors.textMuted,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortToggle extends StatelessWidget {
  const _SortToggle({required this.value, required this.onChanged});
  final QuestionSort value;
  final ValueChanged<QuestionSort> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, QuestionSort s) {
      final on = value == s;
      return InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => onChanged(s),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: on ? AppColors.accent.withValues(alpha: 0.18) : null,
          ),
          child: Text(
            label,
            style: AppText.sans(
              13,
              color: on ? AppColors.accentLight : AppColors.textMuted,
              weight: on ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg('Newest', QuestionSort.newest),
          seg('Most upvoted', QuestionSort.mostUpvoted),
        ],
      ),
    );
  }
}
