import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/live_session.dart';

/// Runs a live-mode server call from a button and shows its failure, if
/// any, as a short message. Returns true when the call succeeded.
Future<bool> runLive(
  BuildContext context,
  Future<void> Function(LiveSession live) action, {
  required WidgetRef ref,
}) async {
  try {
    await action(ref.read(liveSessionProvider));
    return true;
  } on LiveError catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(e.message)));
    }
    return false;
  }
}
