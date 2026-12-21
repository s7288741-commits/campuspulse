import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // If a widget fails to build, show a calm message. Release builds never
  // show error text, stack traces or file paths to the person using the app.
  ErrorWidget.builder = (details) => const _SafeError();
  // A deployed build (`CAMPUSPULSE_SERVER=auto`) asks its own server for
  // the API address first; every other build returns at once.
  await AppConfig.resolveServerUrl();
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
