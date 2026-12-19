import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';

/// Development-only page for exercising the foundation: components, role
/// guards and the route map. Not part of the product.
class FoundationGallery extends ConsumerStatefulWidget {
  const FoundationGallery({super.key});

  @override
  ConsumerState<FoundationGallery> createState() => _FoundationGalleryState();
}

class _FoundationGalleryState extends ConsumerState<FoundationGallery> {
  final _code = TextEditingController();
  String? _codeError;
  String? _dialogResult;
  bool _loadingButton = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _ask(
    Future<bool> Function(BuildContext) dialog,
    String name,
  ) async {
    final ok = await dialog(context);
    if (!mounted) return;
    setState(() => _dialogResult = '$name: ${ok ? 'confirmed' : 'cancelled'}');
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    final routes = <(String, String)>[
      ('Landing', AppRoutes.landing),
      ('Host entry', AppRoutes.hostEntry),
      ('Join', AppRoutes.join),
      ('Scan', AppRoutes.joinScan),
      ('Nickname', AppRoutes.joinIdentity),
      ('Host home', AppRoutes.hostHome),
      ('Create room', AppRoutes.hostCreateRoom),
      ('Room dashboard', AppRoutes.hostRoom(MockData.sampleRoomId)),
      ('Share room', AppRoutes.hostShareRoom(MockData.sampleRoomId)),
      ('Participants', AppRoutes.hostParticipants(MockData.sampleRoomId)),
      ('Create poll', AppRoutes.hostPollCreate(MockData.sampleRoomId)),
      ('Live poll', AppRoutes.hostPoll(MockData.sampleRoomId, 'poll-0')),
      (
        'Host results',
        AppRoutes.hostPollResults(MockData.sampleRoomId, 'poll-0'),
      ),
      ('History', AppRoutes.hostHistory(MockData.sampleRoomId)),
      ('Waiting', AppRoutes.participantWaiting(MockData.sampleRoomId)),
      ('Vote', AppRoutes.participantPoll('poll-0')),
      ('Submitted', AppRoutes.participantSubmitted('poll-0')),
      ('Results', AppRoutes.participantResults('poll-0')),
      ('Completed', AppRoutes.participantCompleted(MockData.sampleRoomId)),
    ];

    return PageFrame(
      showBack: true,
      onBack: () => context.go(AppRoutes.landing),
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FOUNDATION \u00b7 DEV ONLY',
              style: AppText.label(color: AppColors.accent),
            ),
            const SizedBox(height: 12),
            Text('Component gallery', style: AppText.headline(context)),
            const SizedBox(height: 8),
            Text(
              'Width ${context.screenWidth.round()}px \u00b7 '
              '${context.isMobile
                  ? 'mobile'
                  : context.isTablet
                  ? 'tablet'
                  : 'desktop'}',
              style: AppText.caption(),
            ),
            const _Section('Buttons'),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                PrimaryButton(label: 'Create a room', onPressed: () {}),
                PrimaryButton(
                  label: 'With icon',
                  icon: Icons.add_rounded,
                  onPressed: () {},
                ),
                PrimaryButton(
                  label: _loadingButton ? 'Working' : 'Tap for loading',
                  loading: _loadingButton,
                  onPressed: () async {
                    setState(() => _loadingButton = true);
                    await Future<void>.delayed(const Duration(seconds: 2));
                    if (mounted) setState(() => _loadingButton = false);
                  },
                ),
                SecondaryButton(label: 'Join a room', onPressed: () {}),
                const GhostButton(label: 'Cancel', onPressed: null),
                GhostButton(label: 'Back', onPressed: () {}),
                const PrimaryButton(label: 'Disabled', onPressed: null),
                PrimaryButton(
                  label: 'End room',
                  danger: true,
                  onPressed: () {},
                ),
              ],
            ),
            const _Section('Input'),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GTextField(
                label: 'Room code',
                hint: 'ABC123',
                large: true,
                controller: _code,
                inputFormatters: GInputFormatters.roomCode,
                errorText: _codeError,
                helperText: 'Try an empty or partial code.',
                onChanged: (v) => setState(
                  () => _codeError = v.isEmpty ? null : Validators.roomCode(v),
                ),
                onSubmitted: (v) =>
                    setState(() => _codeError = Validators.roomCode(v)),
              ),
            ),
            const _Section('Status'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                StatusPill.room(RoomStatus.live),
                StatusPill.room(RoomStatus.waiting),
                StatusPill.room(RoomStatus.ended),
                StatusPill.poll(PollStatus.draft),
                StatusPill.poll(PollStatus.revealed),
              ],
            ),
            const _Section('Dialogs'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SecondaryButton(
                  label: 'End room',
                  compact: true,
                  onPressed: () => _ask(ConfirmDialogs.endRoom, 'End room'),
                ),
                SecondaryButton(
                  label: 'End poll',
                  compact: true,
                  onPressed: () => _ask(ConfirmDialogs.endPoll, 'End poll'),
                ),
                SecondaryButton(
                  label: 'Leave room',
                  compact: true,
                  onPressed: () => _ask(ConfirmDialogs.leaveRoom, 'Leave room'),
                ),
                SecondaryButton(
                  label: 'Cancel poll',
                  compact: true,
                  onPressed: () =>
                      _ask(ConfirmDialogs.cancelPoll, 'Cancel poll'),
                ),
              ],
            ),
            if (_dialogResult != null) ...[
              const SizedBox(height: 14),
              InlineBanner(message: _dialogResult!, tone: FeedbackTone.success),
            ],
            const _Section('Banners and loading'),
            const InlineBanner(
              message: 'Room code copied to your clipboard.',
              tone: FeedbackTone.success,
            ),
            const SizedBox(height: 10),
            const InlineBanner(
              message: 'Could not reach the room. Check your connection.',
              tone: FeedbackTone.error,
            ),
            const SizedBox(height: 10),
            const InlineBanner(
              message: 'Results appear when the host reveals them.',
            ),
            const LoadingView(label: 'Finding your room'),
            const _Section('Feedback states'),
            GlassCard(
              child: Column(
                children: [
                  for (final c in FeedbackCase.values) ...[
                    FeedbackPanel(c, compact: true),
                    if (c != FeedbackCase.values.last)
                      Divider(color: AppColors.line),
                  ],
                  Divider(color: AppColors.line),
                  const ErrorState(compact: true, onRetry: _noop),
                ],
              ),
            ),
            const _Section('Access rules'),
            Text(
              'Switch role, then open a route. Host screens need the host '
              'role; participant screens need a joined participant; '
              'otherwise you are redirected.',
              style: AppText.body(),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final r in UserRole.values)
                  ChoiceChip(
                    label: Text(r.name),
                    selected: role == r,
                    onSelected: (_) => ref.read(roleProvider.notifier).set(r),
                  ),
              ],
            ),
            const _Section('Route directory'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (label, path) in routes)
                  ActionChip(
                    label: Text(label),
                    tooltip: path,
                    onPressed: () => context.go(path),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 44, bottom: 18),
    child: Text(
      title.toUpperCase(),
      style: AppText.label(color: AppColors.textMuted),
    ),
  );
}
