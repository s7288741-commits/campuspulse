import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String? _nameError;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_loading) return;
    final error =
        Validators.roomName(_name.text) ??
        Validators.roomDescription(_description.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    setState(() {
      _nameError = null;
      _loading = true;
    });
    final Room room;
    if (AppConfig.isLive) {
      try {
        room = await ref
            .read(liveSessionProvider)
            .createRoom(_name.text, _description.text);
      } on LiveError catch (e) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _nameError = e.message;
        });
        return;
      }
      if (!mounted) return;
    } else {
      // Stand-in for the backend creating the room and its code.
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (!mounted) return;
      room = ref
          .read(roomsProvider.notifier)
          .create(name: _name.text, description: _description.text);
    }
    ref.read(currentRoomIdProvider.notifier).set(room.id);
    context.go(AppRoutes.hostShareRoom(room.id));
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      section: AppSection.host,
      showBack: true,
      onBack: () => context.go(AppRoutes.hostHome),
      maxWidth: 680,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Text(
                'NEW ROOM',
                style: AppText.label(color: AppColors.accent, spacing: 4),
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 80),
              child: Text('Create a room', style: AppText.headline(context)),
            ),
            const SizedBox(height: 14),
            FadeIn(
              delay: const Duration(milliseconds: 160),
              child: Text(
                'Name it, and you\u2019ll get a code and QR to share.',
                style: AppText.lead(context),
              ),
            ),
            const SizedBox(height: 36),
            FadeIn(
              delay: const Duration(milliseconds: 240),
              child: GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GTextField(
                      label: 'Room name',
                      hint: 'e.g. Programming Workshop',
                      controller: _name,
                      autofocus: true,
                      maxLength: 60,
                      errorText: _nameError,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    GTextField(
                      label: 'Description (optional)',
                      hint: 'What is this room for?',
                      controller: _description,
                      maxLength: 140,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      alignment: WrapAlignment.end,
                      children: [
                        GhostButton(
                          label: 'Cancel',
                          onPressed: _loading
                              ? null
                              : () => context.go(AppRoutes.hostHome),
                        ),
                        PrimaryButton(
                          label: 'Create room',
                          loading: _loading,
                          onPressed: _create,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
