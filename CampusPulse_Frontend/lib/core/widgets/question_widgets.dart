import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';
import 'glass_card.dart';
import '../utils/plural.dart';

({String label, Color color, IconData icon}) questionStatusStyle(
  QuestionStatus s,
) => switch (s) {
  QuestionStatus.pending => (
    label: 'Pending',
    color: AppColors.ember,
    icon: Icons.hourglass_top_rounded,
  ),
  QuestionStatus.approved => (
    label: 'Approved',
    color: AppColors.success,
    icon: Icons.check_rounded,
  ),
  QuestionStatus.answered => (
    label: 'Answered',
    color: AppColors.info,
    icon: Icons.task_alt_rounded,
  ),
  QuestionStatus.rejected => (
    label: 'Not approved',
    color: AppColors.dangerSoft,
    icon: Icons.block_rounded,
  ),
  QuestionStatus.hidden => (
    label: 'Hidden',
    color: AppColors.textMuted,
    icon: Icons.visibility_off_outlined,
  ),
};

class QuestionStatusChip extends StatelessWidget {
  const QuestionStatusChip(this.status, {super.key, this.label});
  final QuestionStatus status;

  /// Overrides the default wording (for participant-facing phrasing).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final st = questionStatusStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: st.color.withValues(alpha: 0.13),
        border: Border.all(color: st.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(st.icon, size: 13, color: st.color),
          const SizedBox(width: 6),
          Text(
            (label ?? st.label).toUpperCase(),
            style: AppText.label(color: st.color, size: 10, spacing: 1.6),
          ),
        ],
      ),
    );
  }
}

/// One audience question. Text is always drawn as plain text.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    this.upvote,
    this.actions = const [],
    this.statusLabel,
    this.showStatus = true,
    this.byYou = false,
  });

  final Question question;

  /// Upvote control, shown on the left.
  final Widget? upvote;

  /// Moderation buttons, shown under the text.
  final List<Widget> actions;
  final String? statusLabel;
  final bool showStatus;
  final bool byYou;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final dim =
        q.status == QuestionStatus.hidden ||
        q.status == QuestionStatus.rejected;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: dim ? 0.72 : 1,
      child: GlassCard(
        highlight: q.pinned,
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (upvote != null) ...[upvote!, const SizedBox(width: 16)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (q.pinned)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'PINNED',
                              style: AppText.label(
                                color: AppColors.accent,
                                size: 10,
                                spacing: 1.8,
                              ),
                            ),
                          ],
                        ),
                      if (showStatus)
                        QuestionStatusChip(q.status, label: statusLabel),
                    ],
                  ),
                  if (q.pinned || showStatus) const SizedBox(height: 12),
                  Text(
                    q.text,
                    style: AppText.serif(
                      21,
                      height: 1.25,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${byYou ? 'You' : q.authorNickname} \u00b7 ${timeAgo(q.createdAt)}'
                    '${q.upvotes > 0 && upvote == null ? ' \u00b7 ${plural(q.upvotes, 'upvote')}' : ''}',
                    style: AppText.caption(),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(spacing: 10, runSpacing: 10, children: actions),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical upvote control: arrow over a count.
class UpvoteButton extends StatelessWidget {
  const UpvoteButton({
    super.key,
    required this.count,
    required this.upvoted,
    required this.onPressed,
  });

  final int count;
  final bool upvoted;

  /// Null disables it (already voted, or your own question).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = upvoted ? AppColors.accent : AppColors.textMuted;
    return Semantics(
      button: true,
      label: upvoted
          ? 'Upvoted, ${plural(count, 'upvote')}'
          : 'Upvote this question, ${plural(count, 'upvote')}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: upvoted ? AppColors.accent : AppColors.line,
            ),
            color: upvoted
                ? AppColors.accent.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.04),
          ),
          child: Column(
            children: [
              Icon(Icons.keyboard_arrow_up_rounded, color: color, size: 24),
              Text(
                '$count',
                style: AppText.code(15, color: color, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
