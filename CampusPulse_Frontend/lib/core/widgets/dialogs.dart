import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// Shows a CampusPulse confirmation dialog. Resolves to true only when the
/// user confirms; dismissing counts as cancel.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
  IconData icon = Icons.help_outline_rounded,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.64),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      icon: icon,
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? false;
}

/// The four confirmations the product needs.
abstract final class ConfirmDialogs {
  static Future<bool> endRoom(BuildContext context) => showConfirmDialog(
    context,
    title: 'End this room?',
    message:
        'Everyone will be told the session is over and no more polls can run. '
        'You can still review results afterwards.',
    confirmLabel: 'End room',
    destructive: true,
    icon: Icons.power_settings_new_rounded,
  );

  static Future<bool> endPoll(BuildContext context) => showConfirmDialog(
    context,
    title: 'End this poll?',
    message:
        'Participants will no longer be able to vote. Votes already received '
        'are kept.',
    confirmLabel: 'End poll',
    destructive: true,
    icon: Icons.stop_circle_outlined,
  );

  static Future<bool> replaceLivePoll(BuildContext context) =>
      showConfirmDialog(
        context,
        title: 'Start this poll now?',
        message:
            'The poll that is live will close first. Its votes are kept, and '
            'you can still reveal them.',
        confirmLabel: 'Start poll',
        icon: Icons.skip_next_rounded,
      );

  static Future<bool> removeParticipant(BuildContext context, String name) =>
      showConfirmDialog(
        context,
        title: 'Remove $name?',
        message:
            '$name will leave the room at once and can no longer vote or ask '
            'questions. Votes they already cast stay in the results. '
            'People join without an account, so they could come back under '
            'another name: lock the room to stop anyone new joining.',
        confirmLabel: 'Remove',
        destructive: true,
        icon: Icons.person_remove_outlined,
      );

  static Future<bool> deleteSavedPoll(BuildContext context, String question) =>
      showConfirmDialog(
        context,
        title: 'Delete this saved poll?',
        message: '\u201c$question\u201d will be removed from the list.',
        confirmLabel: 'Delete',
        destructive: true,
        icon: Icons.delete_outline_rounded,
      );

  static Future<bool> leaveRoom(BuildContext context) => showConfirmDialog(
    context,
    title: 'Leave this room?',
    message:
        'You will stop receiving polls. You can rejoin later with the same '
        'room code.',
    confirmLabel: 'Leave room',
    destructive: true,
    icon: Icons.logout_rounded,
  );

  static Future<bool> cancelPoll(BuildContext context) => showConfirmDialog(
    context,
    title: 'Discard this poll?',
    message: 'What you have written so far will be lost.',
    confirmLabel: 'Discard',
    cancelLabel: 'Keep editing',
    destructive: true,
    icon: Icons.delete_outline_rounded,
  );
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    required this.icon,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tone = destructive ? AppColors.danger : AppColors.accent;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Material(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tone.withValues(alpha: 0.14),
                        ),
                        child: Icon(icon, color: tone, size: 24),
                      ),
                      const SizedBox(height: 20),
                      Text(title, style: AppText.serif(32)),
                      const SizedBox(height: 10),
                      Text(message, style: AppText.body()),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.end,
                        children: [
                          SecondaryButton(
                            label: cancelLabel,
                            compact: true,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                          PrimaryButton(
                            label: confirmLabel,
                            compact: true,
                            danger: destructive,
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
