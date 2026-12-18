import 'package:material_ui/material_ui.dart';

import '../theme/responsive.dart';

/// Equal-width grid that reflows by breakpoint without fixed heights.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobile = 1,
    this.tablet = 2,
    this.desktop = 3,
    this.gap = 20,
  });

  final List<Widget> children;
  final int mobile;
  final int tablet;
  final int desktop;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final cols = context.responsive(
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
    // Rows of equal-height cards, whatever each one holds.
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final slice = children.sublist(
        i,
        i + cols > children.length ? children.length : i + cols,
      );
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0) SizedBox(width: gap),
                Expanded(
                  child: j < slice.length ? slice[j] : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          rows[i],
        ],
      ],
    );
  }
}
