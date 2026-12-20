import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

enum FeedbackTone { neutral, error, success, info }

extension FeedbackToneColor on FeedbackTone {
  Color get color => switch (this) {
    FeedbackTone.neutral => AppColors.accent,
    FeedbackTone.error => AppColors.danger,
    FeedbackTone.success => AppColors.success,
    FeedbackTone.info => AppColors.info,
  };
}

/// Every named feedback state from the product spec, with its copy.
enum FeedbackCase {
  invalidRoomCode(
    Icons.qr_code_2_rounded,
    'That code doesn\u2019t look right',
    'Room codes are 6 letters or numbers. Check the code on the host\u2019s '
        'screen and try again.',
    FeedbackTone.error,
  ),
  roomNotFound(
    Icons.search_off_rounded,
    'We couldn\u2019t find that room',
    'No room matches this code. Ask the host to confirm it, or scan their '
        'QR code instead.',
    FeedbackTone.error,
  ),
  roomEnded(
    Icons.nightlight_round,
    'This room has ended',
    'The host has closed this session, so it\u2019s no longer accepting '
        'participants.',
    FeedbackTone.neutral,
  ),
  pollNotActive(
    Icons.pause_circle_outline_rounded,
    'This poll isn\u2019t open',
    'Voting has closed or hasn\u2019t started. Hang tight: the host will '
        'launch the next one.',
    FeedbackTone.neutral,
  ),
  voteAlreadySubmitted(
    Icons.check_circle_outline_rounded,
    'You\u2019ve already voted',
    'Your answer is in. Results appear here as soon as the host reveals them.',
    FeedbackTone.success,
  ),
  cameraDenied(
    Icons.no_photography_outlined,
    'Camera access is off',
    'Allow camera access in your browser or device settings to scan, or '
        'enter the room code by hand.',
    FeedbackTone.error,
  ),
  noParticipants(
    Icons.groups_outlined,
    'Nobody has joined yet',
    'Share the room code or QR code. People appear here the moment they '
        'join.',
    FeedbackTone.neutral,
  ),
  noPolls(
    Icons.bar_chart_rounded,
    'No polls yet',
    'Create your first poll to get everyone participating.',
    FeedbackTone.neutral,
  );

  const FeedbackCase(this.icon, this.title, this.message, this.tone);
  final IconData icon;
  final String title;
  final String message;
  final FeedbackTone tone;
}

/// Centred icon, headline, message and optional actions. The shared basis for
/// empty, error and feedback panels.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.tone = FeedbackTone.neutral,
    this.actions = const [],
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final FeedbackTone tone;
  final List<Widget> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 20 : 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 56 : 72,
                height: compact ? 56 : 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: color, size: compact ? 26 : 32),
              ),
              SizedBox(height: compact ? 16 : 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.serif(compact ? 26 : 32),
              ),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: AppText.body(),
                ),
              ],
              if (actions.isNotEmpty) ...[
                SizedBox(height: compact ? 18 : 28),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A list or area with nothing in it yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatusPanel(
    icon: icon,
    title: title,
    message: message,
    compact: compact,
    actions: [
      if (actionLabel != null)
        SecondaryButton(label: actionLabel!, onPressed: onAction),
    ],
  );
}

/// Something went wrong; offers a retry when one makes sense.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.message = 'Please try again in a moment.',
    this.onRetry,
    this.retryLabel = 'Try again',
    this.compact = false,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatusPanel(
    icon: Icons.error_outline_rounded,
    title: title,
    message: message,
    tone: FeedbackTone.error,
    compact: compact,
    actions: [
      if (onRetry != null)
        SecondaryButton(
          label: retryLabel,
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
    ],
  );
}

/// One of the named [FeedbackCase]s with the right words and tone.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel(
    this.feedback, {
    super.key,
    this.actions = const [],
    this.compact = false,
  });

  final FeedbackCase feedback;
  final List<Widget> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatusPanel(
    icon: feedback.icon,
    title: feedback.title,
    message: feedback.message,
    tone: feedback.tone,
    actions: actions,
    compact: compact,
  );
}

/// Quiet gold ring with an optional caption.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.size = 28, this.label});

  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? 'Loading',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent,
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 16),
            Text(
              label!.toUpperCase(),
              style: AppText.label(
                size: 11.5,
                color: AppColors.textMuted,
                spacing: 2.8,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-area loading state.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: LoadingIndicator(size: 34, label: label),
    ),
  );
}

/// Inline message under a form or card.
class InlineBanner extends StatelessWidget {
  const InlineBanner({
    super.key,
    required this.message,
    this.tone = FeedbackTone.info,
    this.icon,
  });

  final String message;
  final FeedbackTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    final defaultIcon = switch (tone) {
      FeedbackTone.error => Icons.error_outline_rounded,
      FeedbackTone.success => Icons.check_circle_outline_rounded,
      FeedbackTone.info => Icons.info_outline_rounded,
      FeedbackTone.neutral => Icons.info_outline_rounded,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppText.sans(14, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live mode only: marks a screen that still runs on this device's local
/// data. The leaderboard and the per-person analytics need to know who
/// voted for what, which the server deliberately never sends.
class LocalOnlyNotice extends StatelessWidget {
  const LocalOnlyNotice({super.key, required this.feature});

  final String feature;

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.isLive) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: InlineBanner(
        icon: Icons.science_outlined,
        message:
            'Demo feature: $feature is not connected to the live server yet. '
            'The server never shares who voted for what, so per-person '
            'numbers here are incomplete.',
      ),
    );
  }
}
