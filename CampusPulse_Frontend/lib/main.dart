import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() {
  // If a widget fails to build, show a calm message. Release builds never
  // show error text, stack traces or file paths to the person using the app.
  ErrorWidget.builder = (details) => const _SafeError();
  runApp(const ProviderScope(child: CampusPulseApp()));
}

class _SafeError extends StatelessWidget {
  const _SafeError();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: AppColors.night,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Text(
          'Something went wrong here. Go back and try again.',
          textAlign: TextAlign.center,
          style: AppText.sans(14, color: AppColors.textMuted),
        ),
      ),
    );
  }
}
