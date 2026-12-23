import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

enum _Kind { primary, secondary, ghost }

/// Accent, filled. The one main action on a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;

  /// Red variant for destructive confirmations.
  final bool danger;

  @override
  Widget build(BuildContext context) => _PillButton(
    kind: _Kind.primary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    loading: loading,
    expand: expand,
    compact: compact,
    danger: danger,
  );
}

/// Outlined. Supporting actions.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) => _PillButton(
    kind: _Kind.secondary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    loading: loading,
    expand: expand,
    compact: compact,
  );
}

/// Text only. Back, cancel, tertiary links.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => _PillButton(
    kind: _Kind.ghost,
    label: label,
    onPressed: onPressed,
    icon: icon,
    compact: compact,
  );
}

class _PillButton extends StatefulWidget {
  const _PillButton({
    required this.kind,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
    this.danger = false,
  });

  final _Kind kind;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;
  final bool danger;

  @override
  State<_PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<_PillButton> {
  bool _hover = false;
  bool _focus = false;

  static final _radius = BorderRadius.circular(99);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final enabled = w.onPressed != null && !w.loading;
    final active = enabled && (_hover || _focus);
    final height = w.compact ? 38.0 : 50.0;

    final Color fg;
    final BoxDecoration decoration;
    switch (w.kind) {
      case _Kind.primary:
        final base = w.danger ? AppColors.danger : AppColors.accent;
        fg = w.danger ? AppColors.text : AppColors.night;
        decoration = BoxDecoration(
          borderRadius: _radius,
          color: active ? Color.lerp(base, Colors.white, 0.14) : base,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: base.withValues(alpha: 0.35),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                ]
              : const [],
        );
      case _Kind.secondary:
        fg = AppColors.text;
        decoration = BoxDecoration(
          borderRadius: _radius,
          color: active ? AppColors.dusk : Colors.transparent,
          border: Border.all(
            color: active
                ? AppColors.accent.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.16),
          ),
        );
      case _Kind.ghost:
        fg = active ? AppColors.accentLight : AppColors.textMuted;
        decoration = BoxDecoration(borderRadius: _radius);
    }

    final style =
        AppText.sans(
          w.compact ? 13.5 : 15,
          weight: FontWeight.w600,
          color: fg,
          height: 1,
        ).copyWith(
          decoration: w.kind == _Kind.ghost && active
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: fg,
        );

    final Widget content = w.loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (w.icon != null) ...[
                Icon(w.icon, size: 18, color: fg),
                const SizedBox(width: 10),
              ],
              Text(w.label, style: style),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: w.label,
      // The child is hidden from assistive technology, so the action has to
      // be offered here: without it a screen reader could not press this.
      onTap: enabled ? w.onPressed : null,
      excludeSemantics: true,
      child: Pressable(
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: AnimatedOpacity(
            opacity: enabled || w.loading ? 1 : 0.42,
            duration: const Duration(milliseconds: 200),
            child: SizedBox(
              width: w.expand ? double.infinity : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: height,
                decoration: decoration,
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: enabled ? w.onPressed : null,
                    onHover: (v) => setState(() => _hover = v),
                    onFocusChange: (v) => setState(() => _focus = v),
                    customBorder: RoundedRectangleBorder(borderRadius: _radius),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w.compact ? 16 : 26,
                      ),
                      child: Center(widthFactor: 1, child: content),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
