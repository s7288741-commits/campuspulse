import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../state/session_providers.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  @override
  void initState() {
    super.initState();
    // Landing is the neutral starting point: drop any previous journey.
    Future.microtask(() {
      if (!mounted) return;
      ref.read(roleProvider.notifier).set(UserRole.none);
      ref.read(pendingRoomCodeProvider.notifier).set(null);
      ref.read(nicknameProvider.notifier).set(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gap = context.responsive(mobile: 88.0, desktop: 150.0);
    return PageFrame(
      maxWidth: 1240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Hero(onCreate: _create, onJoin: _join),
          SizedBox(height: gap),
          const _SeeItLive(),
          SizedBox(height: gap),
          const _HowItWorks(),
          SizedBox(height: gap),
          const _Principles(),
          SizedBox(height: gap),
          _ClosingCta(onCreate: _create, onJoin: _join),
          const SizedBox(height: 80),
          const _Footer(),
        ],
      ),
    );
  }

  void _create() => context.go(AppRoutes.hostEntry);
  void _join() => context.go(AppRoutes.join);
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onCreate, required this.onJoin});

  final VoidCallback onCreate;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final desktop = context.isDesktop;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeIn(
          child: Text(
            'Live rooms for campus life',
            style: AppText.sans(
              14,
              color: AppColors.accent,
              weight: FontWeight.w500,
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(height: 22),
        FadeIn(
          delay: const Duration(milliseconds: 120),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Every voice,\n'),
                TextSpan(
                  text: 'in the room.',
                  style: AppText.italic(AppText.hero(context)),
                ),
              ],
            ),
            style: AppText.hero(context),
          ),
        ),
        const SizedBox(height: 36),
        FadeIn(
          delay: const Duration(milliseconds: 260),
          child: Wrap(
            spacing: 28,
            runSpacing: 24,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PrimaryButton(
                label: 'Create a room',
                expand: context.isMobile,
                onPressed: onCreate,
              ),
              SecondaryButton(
                label: 'Join with a code',
                expand: context.isMobile,
                onPressed: onJoin,
              ),
            ],
          ),
        ),
        const SizedBox(height: 56),
        FadeIn(
          delay: const Duration(milliseconds: 380),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'Open a room, share a code, and let everyone take part live '
              'from their own phone. No sign-up needed.',
              style: AppText.lead(context),
            ),
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(
        top: context.responsive(mobile: 36.0, desktop: 72.0),
      ),
      child: desktop
          ? SizedBox(
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -40,
                    top: -60,
                    bottom: -40,
                    width: 600,
                    child: const IgnorePointer(
                      child: FadeIn(
                        delay: Duration(milliseconds: 500),
                        child: DemoConstellation(height: 620),
                      ),
                    ),
                  ),
                  text,
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text,
                const SizedBox(height: 24),
                const FadeIn(
                  delay: Duration(milliseconds: 500),
                  child: DemoConstellation(height: 260),
                ),
              ],
            ),
    );
  }
}

/// A looping mock of a live poll, so the idea is clear at a glance.
class _LivePreview extends StatefulWidget {
  const _LivePreview();

  @override
  State<_LivePreview> createState() => _LivePreviewState();
}

class _LivePreviewState extends State<_LivePreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..repeat(reverse: true);

  static const _rows = [
    ('Python', 0.42),
    ('Dart', 0.33),
    ('JavaScript', 0.17),
    ('Rust', 0.08),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.all(context.responsive(mobile: 22.0, desktop: 36.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill.room(RoomStatus.live),
              const Spacer(),
              Text('GTH7K2', style: AppText.code(12, spacing: 3.4)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Which language should we use for our next workshop?',
            style: AppText.serif(context.isMobile ? 26 : 32, height: 1.1),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_c.value);
              return Column(
                children: [
                  for (var i = 0; i < _rows.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == _rows.length - 1 ? 0 : 12,
                      ),
                      child: _PreviewBar(
                        label: _rows[i].$1,
                        value: _rows[i].$2,
                        progress: 0.55 + 0.45 * t,
                        leading: i == 0,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.group_outlined,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text('12 of 12 voted', style: AppText.caption()),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewBar extends StatelessWidget {
  const _PreviewBar({
    required this.label,
    required this.value,
    required this.progress,
    required this.leading,
  });

  final String label;
  final double value;
  final double progress;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppText.sans(
                14,
                color: AppColors.text,
                weight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '${(value * 100).round()}%',
              style: AppText.sans(
                13,
                color: leading ? AppColors.accentLight : AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: Stack(
            children: [
              Container(height: 8, color: Colors.white.withValues(alpha: 0.08)),
              FractionallySizedBox(
                widthFactor: (value * progress).clamp(0.02, 1),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: leading
                          ? const [AppColors.accentLight, AppColors.accent]
                          : [
                              AppColors.textMuted.withValues(alpha: 0.55),
                              AppColors.textMuted.withValues(alpha: 0.3),
                            ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppText.sans(
      14,
      color: AppColors.accent,
      weight: FontWeight.w500,
      letterSpacing: 0.4,
    ),
  );
}

/// A poll, shown plainly: the idea in one glance.
class _SeeItLive extends StatelessWidget {
  const _SeeItLive();

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('See it live'),
        const SizedBox(height: 18),
        Text(
          'Ask the room.\nWatch it answer.',
          style: AppText.headline(context),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            'Polls reach every phone at once. Answers arrive as they happen, '
            'and you decide when the room sees the result.',
            style: AppText.lead(context),
          ),
        ),
      ],
    );
    return context.isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: copy),
              const SizedBox(width: 96),
              const Expanded(flex: 6, child: _LivePreview()),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [copy, const SizedBox(height: 36), const _LivePreview()],
          );
  }
}

/// Numbered, hairline-ruled rows. No cards.
class _RuledRow extends StatelessWidget {
  const _RuledRow({
    required this.index,
    required this.title,
    required this.body,
  });
  final String index;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final wide = !context.isMobile;
    final titleW = Text(title, style: AppText.title(context));
    final bodyW = Text(body, style: AppText.body());
    return Container(
      padding: EdgeInsets.symmetric(vertical: wide ? 40 : 28),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    index,
                    style: AppText.sans(14, color: AppColors.textMuted),
                  ),
                ),
                Expanded(flex: 5, child: titleW),
                const SizedBox(width: 40),
                Expanded(flex: 5, child: bodyW),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  index,
                  style: AppText.sans(13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 10),
                titleW,
                const SizedBox(height: 10),
                bodyW,
              ],
            ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (
        '01',
        'Open a room',
        'Hosts start a room in seconds and share a code or QR. Everyone else joins with a nickname.',
      ),
      (
        '02',
        'Take part, live',
        'Polls and questions reach every device at once. Pick an answer and send it with a tap.',
      ),
      (
        '03',
        'See it together',
        'The host reveals the outcome and the whole room watches it appear.',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('How it works'),
        const SizedBox(height: 18),
        Text(
          'Three steps from\nhello to answers.',
          style: AppText.headline(context),
        ),
        const SizedBox(height: 56),
        for (final s in steps) _RuledRow(index: s.$1, title: s.$2, body: s.$3),
        Container(height: 1, color: AppColors.line),
      ],
    );
  }
}

class _Principles extends StatelessWidget {
  const _Principles();

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        'Join in seconds',
        'A six-character code or a QR scan. No accounts, no installs.',
      ),
      ('Live by design', 'Everyone sees the same room at the same moment.'),
      (
        'You control the reveal',
        'Collect answers quietly. Show results when you choose.',
      ),
      (
        'Built for every screen',
        'A focused workspace for hosts. A thumb-friendly view for phones.',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('Why CampusPulse'),
        const SizedBox(height: 18),
        Text(
          'Simple for students.\nConfident for hosts.',
          style: AppText.headline(context),
        ),
        const SizedBox(height: 56),
        ResponsiveGrid(
          desktop: 2,
          gap: 0,
          children: [
            for (final f in items)
              Container(
                padding: const EdgeInsets.fromLTRB(0, 32, 40, 40),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.$1, style: AppText.title(context)),
                    const SizedBox(height: 10),
                    Text(f.$2, style: AppText.body()),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ClosingCta extends StatelessWidget {
  const _ClosingCta({required this.onCreate, required this.onJoin});
  final VoidCallback onCreate;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Ready when\nyour room is.',
          textAlign: TextAlign.center,
          style: AppText.hero(context),
        ),
        const SizedBox(height: 40),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 16,
          children: [
            PrimaryButton(label: 'Create a room', onPressed: onCreate),
            SecondaryButton(label: 'Join with a code', onPressed: onJoin),
          ],
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final note = Text(
      'Built for the LightHouse \u00d7 Serverpod Hackathon \u00b7 Here, Together',
      style: AppText.caption(),
    );
    return Container(
      padding: const EdgeInsets.only(top: 28),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: context.isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [const LogoMark(), const SizedBox(height: 14), note],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const LogoMark(), note],
            ),
    );
  }
}
