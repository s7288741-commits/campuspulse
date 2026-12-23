import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

abstract final class GInputFormatters {
  /// Six upper-case letters/numbers.
  static final roomCode = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
    _UpperCaseFormatter(),
    LengthLimitingTextInputFormatter(6),
  ];
}

/// Labelled text field. Validation is owned by the caller: pass [errorText]
/// from `Validators` so the same rules serve every screen.
class GTextField extends StatelessWidget {
  const GTextField({
    super.key,
    this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.maxLines = 1,
    this.prefixIcon,
    this.autofocus = false,
    this.large = false,
    this.focusNode,
  });

  final String? label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int maxLines;
  final IconData? prefixIcon;
  final bool autofocus;

  /// Big centred serif entry, used for the room code.
  final bool large;
  final FocusNode? focusNode;

  OutlineInputBorder _border(Color c, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(large ? 20 : 16),
    borderSide: BorderSide(color: c, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final textStyle = large
        ? AppText.code(34, color: AppColors.text, spacing: 9)
        : AppText.sans(16, color: AppColors.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppText.sans(
              13.5,
              weight: FontWeight.w500,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          maxLines: maxLines,
          textAlign: large ? TextAlign.center : TextAlign.start,
          style: textStyle,
          cursorColor: AppColors.accent,
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: large
                ? textStyle.copyWith(
                    color: Colors.white.withValues(alpha: 0.18),
                  )
                : AppText.sans(16, color: Colors.white.withValues(alpha: 0.3)),
            helperText: helperText,
            helperMaxLines: 3,
            helperStyle: AppText.caption(),
            errorText: errorText,
            errorStyle: AppText.sans(12.5, color: AppColors.dangerSoft),
            errorMaxLines: 2,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, color: AppColors.textMuted, size: 20),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: large ? 22 : 18,
            ),
            border: _border(AppColors.line),
            enabledBorder: _border(AppColors.line),
            focusedBorder: _border(AppColors.accent, 1.4),
            errorBorder: _border(AppColors.danger.withValues(alpha: 0.8)),
            focusedErrorBorder: _border(AppColors.danger, 1.4),
          ),
        ),
      ],
    );
  }
}
