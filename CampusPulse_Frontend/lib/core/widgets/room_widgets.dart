import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../config/app_config.dart';
import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'motion.dart';
import '../utils/time_format.dart';
import 'glass_card.dart';
import 'status_pill.dart';

/// Six boxed characters. The room code is the star of the share screen.
class RoomCodeDisplay extends StatelessWidget {
  const RoomCodeDisplay({super.key, required this.code, this.compact = false});

  final String code;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final box = compact ? 40.0 : 64.0;
    return Semantics(
      label: 'Room code ${code.split('').join(' ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: compact ? 6 : 10,
        runSpacing: 8,
        children: [
          for (final ch in code.split(''))
            Container(
              width: box,
              height: compact ? 52 : 82,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(compact ? 12 : 16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.1),
                    Colors.white.withValues(alpha: 0.04),
                  ],
                ),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.4),
                ),
              ),
              child: Text(ch, style: AppText.code(compact ? 24 : 38)),
            ),
        ],
      ),
    );
  }
}

/// QR code on a light panel so every camera can read it.
class QrPanel extends StatelessWidget {
  const QrPanel({super.key, required this.data, this.size = 220});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.text,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.ember.withValues(alpha: 0.25),
            blurRadius: 40,
            spreadRadius: -8,
          ),
        ],
      ),
      child: QrImageView(
        data: data,
        size: size,
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.text,
        semanticsLabel: 'QR code to join the room',
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: AppColors.deep,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: AppColors.deep,
        ),
      ),
    );
  }
}

const _avatarColors = [
  AppColors.accent,
  AppColors.ember,
  AppColors.info,
  AppColors.success,
  Color(0xFFB8A99A),
  Color(0xFFA6CBA9),
];

/// Initial in a tinted circle; colour is stable per name.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _avatarColors[name.hashCode.abs() % _avatarColors.length];
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        initial,
        style: AppText.serif(
          size * 0.5,
          weight: FontWeight.w700,
          color: color,
          height: 1,
        ),
      ),
    );
  }
}

class ParticipantTile extends StatelessWidget {
  const ParticipantTile({
    super.key,
    required this.participant,
    this.showVoteState = false,
    this.isYou = false,
    this.trailing,
  });

  final Participant participant;
  final bool showVoteState;
  final bool isYou;

  /// Optional action after the status (e.g. the host's remove button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          AvatarBadge(name: participant.nickname),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isYou
                      ? '${participant.nickname} (you)'
                      : participant.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sans(
                    15.5,
                    weight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Joined ${timeAgo(participant.joinedAt)}',
                  style: AppText.caption(),
                ),
              ],
            ),
          ),
          // Live mode: the server never says who voted, only how many.
          if (showVoteState && !AppConfig.isLive)
            StatusPill(
              kind: participant.hasVoted ? PillKind.live : PillKind.draft,
              label: participant.hasVoted ? 'Voted' : 'Waiting',
            )
          else
            const StatusPill(kind: PillKind.live, label: 'Joined'),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Room summary used on host home.
class RoomCard extends StatelessWidget {
  const RoomCard({
    super.key,
    required this.room,
    required this.participantCount,
    required this.onTap,
    this.highlight = false,
  });

  final Room room;
  final int participantCount;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      highlight: highlight,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill.room(room.status),
              const Spacer(),
              Text(timeAgo(room.createdAt), style: AppText.caption()),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            room.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.serif(28, height: 1.1),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(room.code, style: AppText.code(14, spacing: 4)),
              const Spacer(),
              const Icon(
                Icons.group_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                '$participantCount',
                style: AppText.sans(14, color: AppColors.text),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Big number with a small caption.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CountUpText(value, style: AppText.code(40, weight: FontWeight.w300)),
        const SizedBox(height: 8),
        Text(
          label.toUpperCase(),
          style: AppText.label(
            size: 11,
            color: AppColors.textMuted,
            spacing: 2.4,
          ),
        ),
      ],
    );
  }
}

/// Label + optional trailing widget above a section.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppText.label(color: AppColors.textMuted),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Copies [text]. If the browser does not allow it, shows the text ready to
/// be copied by hand instead of failing silently. True when it was copied.
Future<bool> copyOrShow(BuildContext context, String text) async {
  try {
    // A browser may also never answer (a permission prompt left open).
    await Clipboard.setData(ClipboardData(text: text))
        .timeout(const Duration(seconds: 3));
    return true;
  } catch (_) {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.navy,
        title: Text('Copy it by hand', style: AppText.serif(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your browser did not let the app copy. Select the text below '
              'and copy it.',
              style: AppText.body(),
            ),
            const SizedBox(height: 16),
            SelectableText(
              text,
              style: AppText.sans(16, color: AppColors.accentLight),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    return false;
  }
}
