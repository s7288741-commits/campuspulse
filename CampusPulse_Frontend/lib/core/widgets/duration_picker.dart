import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../validation/validators.dart';
import 'countdown.dart';
import 'inputs.dart';

/// Preset voting durations plus a custom length. Reports the chosen seconds
/// (null = no timer) and an error when a custom value is out of range.
class DurationPicker extends StatefulWidget {
  const DurationPicker({
    super.key,
    required this.onChanged,
    this.initialSeconds,
  });

  final void Function(int? seconds, String? error) onChanged;
  final int? initialSeconds;

  static const presets = [30, 60, 120, 300];

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  int? _seconds;
  bool _custom = false;
  String? _error;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSeconds;
    _seconds = initial;
    if (initial != null && !DurationPicker.presets.contains(initial)) {
      _custom = true;
      _controller.text = '$initial';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(int? seconds) {
    setState(() {
      _custom = false;
      _seconds = seconds;
      _error = null;
    });
    widget.onChanged(seconds, null);
  }

  void _customChanged(String text) {
    final value = int.tryParse(text.trim());
    final error = text.trim().isEmpty
        ? 'Enter a length in seconds.'
        : value == null
        ? 'Use whole seconds, like 90.'
        : Validators.pollDuration(value);
    setState(() {
      _seconds = error == null ? value : null;
      _error = error;
    });
    widget.onChanged(error == null ? value : null, error);
  }

  String _label(int s) => s < 60 ? '$s sec' : '${s ~/ 60} min';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Choice(
              label: 'No timer',
              selected: !_custom && _seconds == null,
              onTap: () => _pick(null),
            ),
            for (final s in DurationPicker.presets)
              _Choice(
                label: _label(s),
                selected: !_custom && _seconds == s,
                onTap: () => _pick(s),
              ),
            _Choice(
              label: 'Custom',
              selected: _custom,
              onTap: () {
                setState(() {
                  _custom = true;
                  _seconds = null;
                  _error = null;
                });
                _customChanged(_controller.text);
              },
            ),
          ],
        ),
        if (_custom) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: 240,
            child: GTextField(
              controller: _controller,
              hint: 'Seconds, 10 to 3600',
              prefixIcon: Icons.timer_outlined,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              errorText: _error,
              onChanged: _customChanged,
            ),
          ),
        ],
        if (_seconds != null) ...[
          const SizedBox(height: 12),
          Text(
            'Voting closes ${formatClock(_seconds! * 1000)} after you launch.',
            style: AppText.caption(),
          ),
        ],
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.line,
            ),
            color: selected
                ? AppColors.accent.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.04),
          ),
          child: Text(
            label,
            style: AppText.sans(
              13.5,
              color: selected ? AppColors.accentLight : AppColors.textMuted,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
