import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';

/// Shown for any address the app does not recognise.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      section: AppSection.public,
      maxWidth: 560,
      child: Padding(
        padding: const EdgeInsets.only(top: 56),
        child: StatusPanel(
          icon: Icons.explore_off_outlined,
          title: 'Page not found',
          message: 'That address does not lead anywhere in CampusPulse.',
          actions: [
            PrimaryButton(
              label: 'Go home',
              onPressed: () => context.go(AppRoutes.landing),
            ),
          ],
        ),
      ),
    );
  }
}
