import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/responsive.dart';
import 'dusk_backdrop.dart';
import 'top_bar.dart';

/// Base structure for every screen: dusk backdrop, section-aware top bar and
/// a centred, width-limited content column.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.section = AppSection.public,
    this.roomId,
    this.maxWidth = 1200,
    this.scrollable = true,
    this.showBack = false,
    this.onBack,
    this.topBarTrailing,
    this.hideTopBar = false,
    this.horizon = 0.5,
  });

  final Widget child;
  final AppSection section;
  final String? roomId;
  final double maxWidth;
  final bool scrollable;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? topBarTrailing;
  final bool hideTopBar;
  final double horizon;

  @override
  Widget build(BuildContext context) {
    final gutter = context.pagePadding;
    Widget content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
      ),
    );
    if (scrollable) {
      content = SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 56),
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.night,
      body: Stack(
        children: [
          Positioned.fill(child: DuskBackdrop(horizon: horizon)),
          SafeArea(
            child: Column(
              children: [
                if (!hideTopBar)
                  CampusPulseTopBar(
                    section: section,
                    roomId: roomId,
                    showBack: showBack,
                    onBack: onBack,
                    trailing: topBarTrailing,
                  ),
                Expanded(child: content),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
