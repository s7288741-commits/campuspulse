import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';

class HostEntryScreen extends ConsumerWidget {
  const HostEntryScreen({super.key});

  void _enter(WidgetRef ref, BuildContext context, String path) {
    ref.read(roleProvider.notifier).set(UserRole.host);
    context.go(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hosted = ref.watch(hostedRoomIdsProvider);
    final rooms =
        ref
            .watch(roomsProvider)
            .where((r) => !AppConfig.isLive || hosted.contains(r.id))
            .toList()
          // Rooms still open come first: that is where a host wants to return.
          ..sort((a, b) {
            final open = (a.status == RoomStatus.ended ? 1 : 0).compareTo(
              b.status == RoomStatus.ended ? 1 : 0,
            );
            return open != 0 ? open : b.createdAt.compareTo(a.createdAt);
          });
    final recent = rooms.take(3).toList();

    const abilities = [
      (
        Icons.qr_code_2_rounded,
        'Share a code and QR',
        'Everyone joins from their own phone in seconds.',
      ),
      (
        Icons.how_to_vote_outlined,
        'Launch live polls',
        'Ask a question and watch answers arrive.',
      ),
      (
        Icons.visibility_outlined,
        'Reveal on your terms',
        'Show results to the whole room when you\u2019re ready.',
      ),
    ];

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeIn(
          child: Text(
            'HOST',
            style: AppText.label(color: AppColors.accent, spacing: 4),
          ),
        ),
        const SizedBox(height: 20),
        FadeIn(
          delay: const Duration(milliseconds: 100),
          child: Text(
            'Host a room.\nLead the conversation.',
            style: AppText.headline(context),
          ),
        ),
        const SizedBox(height: 20),
        FadeIn(
          delay: const Duration(milliseconds: 200),
          child: Text(
            'You set the question. Your room answers in real time.',
            style: AppText.lead(context),
          ),
        ),
        const SizedBox(height: 32),
        for (final a in abilities)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(a.$1, color: AppColors.accentLight, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.$2,
                        style: AppText.sans(
                          15.5,
                          weight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(a.$3, style: AppText.body()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            PrimaryButton(
              label: 'Create a new room',
              icon: Icons.add_rounded,
              onPressed: () => _enter(ref, context, AppRoutes.hostCreateRoom),
            ),
            SecondaryButton(
              label: 'My dashboard',
              onPressed: () => _enter(ref, context, AppRoutes.hostHome),
            ),
          ],
        ),
      ],
    );

    final recentPanel = recent.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader('Recent rooms'),
              for (final r in recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RoomCard(
                    room: r,
                    participantCount: ref.watch(
                      roomParticipantCountProvider(r.id),
                    ),
                    onTap: () => _enter(ref, context, AppRoutes.hostRoom(r.id)),
                  ),
                ),
            ],
          );

    return PageFrame(
      showBack: true,
      onBack: () => context.go(AppRoutes.landing),
      maxWidth: 1100,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: context.isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: intro),
                  const SizedBox(width: 64),
                  Expanded(
                    flex: 4,
                    child: FadeIn(
                      delay: const Duration(milliseconds: 350),
                      child: recentPanel,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [intro, const SizedBox(height: 48), recentPanel],
              ),
      ),
    );
  }
}
