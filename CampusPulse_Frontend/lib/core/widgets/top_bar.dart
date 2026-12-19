import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/session_providers.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import 'buttons.dart';
import 'logo_mark.dart';

/// Which journey a page belongs to. Drives navigation, never mixed.
enum AppSection { public, host, participant }

const _exitValue = '__exit_host';

class NavLink {
  const NavLink(this.label, this.path);
  final String label;
  final String path;
}

/// Responsive top navigation. Desktop shows inline links; mobile collapses
/// links into a menu.
class CampusPulseTopBar extends ConsumerWidget {
  const CampusPulseTopBar({
    super.key,
    required this.section,
    this.roomId,
    this.showBack = false,
    this.onBack,
    this.trailing,
  });

  final AppSection section;

  /// Adds room-level links (dashboard, participants, history) for hosts.
  final String? roomId;
  final bool showBack;
  final VoidCallback? onBack;

  /// Replaces the default actions for the section.
  final Widget? trailing;

  List<NavLink> _links() {
    if (section != AppSection.host) return const [];
    return [
      const NavLink('Home', AppRoutes.hostHome),
      const NavLink('New room', AppRoutes.hostCreateRoom),
      // Room-level pages live in the tab bar under the room header.
      if (roomId != null) NavLink('Room', AppRoutes.hostRoom(roomId!)),
    ];
  }

  void _back(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.landing);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = context.isMobile;
    final links = _links();
    final current = GoRouterState.of(context).uri.path;

    final Widget actions =
        trailing ??
        switch (section) {
          AppSection.public => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!mobile) ...[
                SecondaryButton(
                  label: 'Join a room',
                  compact: true,
                  onPressed: () => context.go(AppRoutes.join),
                ),
                const SizedBox(width: 12),
              ],
              PrimaryButton(
                label: mobile ? 'Join' : 'Create a room',
                compact: true,
                onPressed: () =>
                    context.go(mobile ? AppRoutes.join : AppRoutes.hostEntry),
              ),
            ],
          ),
          AppSection.host when mobile => const SizedBox.shrink(),
          AppSection.host => GhostButton(
            label: 'Exit host',
            compact: true,
            icon: Icons.logout_rounded,
            onPressed: () {
              ref.read(roleProvider.notifier).set(UserRole.none);
              context.go(AppRoutes.landing);
            },
          ),
          AppSection.participant => const SizedBox.shrink(),
        };

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: mobile ? 12 : 18,
      ),
      child: Row(
        children: [
          if (showBack) ...[
            IconButton(
              tooltip: 'Back',
              onPressed: () => _back(context),
              icon: const Icon(Icons.arrow_back_rounded),
              color: AppColors.text,
            ),
            const SizedBox(width: 4),
          ],
          const LogoMark(),
          const Spacer(),
          if (context.isDesktop && links.isNotEmpty) ...[
            for (final l in links)
              _NavItem(
                link: l,
                active: current == l.path,
                onTap: () => context.go(l.path),
              ),
            const SizedBox(width: 20),
          ],
          actions,
          if (!context.isDesktop && links.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu_rounded, color: AppColors.text),
              onSelected: (path) {
                if (path == _exitValue) {
                  ref.read(roleProvider.notifier).set(UserRole.none);
                  context.go(AppRoutes.landing);
                } else {
                  context.go(path);
                }
              },
              itemBuilder: (_) => [
                for (final l in links)
                  PopupMenuItem(
                    value: l.path,
                    child: Text(
                      l.label,
                      style: AppText.sans(
                        14,
                        weight: FontWeight.w500,
                        color: current == l.path
                            ? AppColors.accent
                            : AppColors.text,
                      ),
                    ),
                  ),
                if (section == AppSection.host) ...[
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _exitValue,
                    child: Text(
                      'Exit host',
                      style: AppText.sans(
                        14,
                        weight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.link,
    required this.active,
    required this.onTap,
  });

  final NavLink link;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final lit = widget.active || _hover;
    return InkWell(
      onTap: widget.onTap,
      onHover: (v) => setState(() => _hover = v),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.link.label,
              style: AppText.sans(
                14,
                weight: FontWeight.w500,
                color: lit ? AppColors.accentLight : AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 1,
              width: widget.active ? 22 : 0,
              color: AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}
