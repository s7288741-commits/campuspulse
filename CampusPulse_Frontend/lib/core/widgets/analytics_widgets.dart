import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/analytics.dart';
import '../theme/responsive.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'motion.dart';
import 'results_widgets.dart';
import '../utils/plural.dart';

FlTitlesData _titles({
  required Widget Function(double, TitleMeta) bottom,
  Widget Function(double, TitleMeta)? left,
  double leftSize = 32,
  double? leftInterval,
}) => FlTitlesData(
  topTitles: const AxisTitles(),
  rightTitles: const AxisTitles(),
  leftTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: left != null,
      reservedSize: leftSize,
      interval: leftInterval,
      getTitlesWidget: left ?? (_, _) => const SizedBox.shrink(),
    ),
  ),
  bottomTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 30,
      getTitlesWidget: bottom,
    ),
  ),
);

FlGridData get _grid => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) =>
      FlLine(color: AppColors.line, strokeWidth: 1),
);

Widget _axisText(String t) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(t, style: AppText.code(11, color: AppColors.textMuted)),
);

/// Card wrapper with a title and one line of explanation.
class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.caption,
    required this.child,
  });

  final String title;
  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppText.label(
              color: AppColors.textMuted,
              size: 11,
              spacing: 2.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(caption, style: AppText.caption()),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }
}

/// How many people answered 0, 1, 2 ... polls.
class EngagementHistogram extends StatelessWidget {
  const EngagementHistogram({super.key, required this.analytics});
  final SessionAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final counts = analytics.answersPerParticipant;
    final max = counts.fold<int>(0, (a, b) => a > b ? a : b);
    final top = (max < 4 ? 4 : max + 1).toDouble();
    return SizedBox(
      height: 210,
      child: BarChart(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: top,
          gridData: _grid,
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.navy,
              getTooltipItem: (g, _, rod, _) => BarTooltipItem(
                '${plural(rod.toY.toInt(), 'person', 'people')} answered ${plural(g.x, 'poll')}',
                AppText.sans(12, color: AppColors.text),
              ),
            ),
          ),
          titlesData: _titles(
            leftInterval: top <= 8 ? 1 : null,
            left: (v, m) => v == m.max || v != v.roundToDouble()
                ? const SizedBox.shrink()
                : Text(
                    v.toInt().toString(),
                    style: AppText.code(11, color: AppColors.textMuted),
                  ),
            bottom: (v, _) => _axisText('${v.toInt()}'),
          ),
          barGroups: [
            for (var i = 0; i < counts.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: counts[i].toDouble(),
                    width: counts.length > 6 ? 18 : 30,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    color: i == 0
                        ? AppColors.mauve.withValues(alpha: 0.8)
                        : AppColors.accent,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Response rate per poll, as a percentage.
class ResponseRateChart extends StatelessWidget {
  const ResponseRateChart({super.key, required this.stats});
  final List<PollStat> stats;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: BarChart(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: 100,
          gridData: _grid,
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.navy,
              getTooltipItem: (g, _, rod, _) {
                final s = stats[g.x];
                return BarTooltipItem(
                  'Poll ${s.number}\n${s.votes} of ${s.eligible} \u00b7 ${percentLabel(s.responseRate)}',
                  AppText.sans(12, color: AppColors.text),
                );
              },
            ),
          ),
          titlesData: _titles(
            leftSize: 40,
            leftInterval: 25,
            left: (v, m) => Text(
              '${v.toInt()}%',
              style: AppText.code(11, color: AppColors.textMuted),
            ),
            bottom: (v, _) => _axisText('P${v.toInt() + 1}'),
          ),
          barGroups: [
            for (var i = 0; i < stats.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: stats[i].responseRate * 100,
                    width: stats.length > 6 ? 18 : 30,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    color: AppColors.accent,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Answered vs not answered, stacked, for every poll.
class PollComparisonChart extends StatelessWidget {
  const PollComparisonChart({super.key, required this.stats});
  final List<PollStat> stats;

  @override
  Widget build(BuildContext context) {
    final maxEligible = stats.fold<int>(
      0,
      (a, s) => s.eligible > a ? s.eligible : a,
    );
    final top = (maxEligible < 4 ? 4 : maxEligible + 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 18,
          children: [
            _Key(color: AppColors.accent, label: 'Answered'),
            _Key(
              color: Colors.white.withValues(alpha: 0.18),
              label: 'Did not answer',
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 210,
          child: BarChart(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            BarChartData(
              maxY: top,
              gridData: _grid,
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.navy,
                  getTooltipItem: (g, _, rod, _) {
                    final s = stats[g.x];
                    return BarTooltipItem(
                      'Poll ${s.number}\n${s.votes} answered, ${s.unanswered} did not',
                      AppText.sans(12, color: AppColors.text),
                    );
                  },
                ),
              ),
              titlesData: _titles(
                leftInterval: top <= 8 ? 1 : null,
                left: (v, m) => v == m.max || v != v.roundToDouble()
                    ? const SizedBox.shrink()
                    : Text(
                        v.toInt().toString(),
                        style: AppText.code(11, color: AppColors.textMuted),
                      ),
                bottom: (v, _) => _axisText('P${v.toInt() + 1}'),
              ),
              barGroups: [
                for (var i = 0; i < stats.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: stats[i].eligible.toDouble(),
                        width: stats.length > 6 ? 18 : 30,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        color: Colors.white.withValues(alpha: 0.14),
                        rodStackItems: [
                          BarChartRodStackItem(
                            0,
                            stats[i].votes.toDouble(),
                            AppColors.accent,
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 8),
      Text(label, style: AppText.caption()),
    ],
  );
}

/// Response rate across polls, in launch order.
class ParticipationTrend extends StatelessWidget {
  const ParticipationTrend({super.key, required this.stats});
  final List<PollStat> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.length < 2) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'The trend appears once two polls have run.',
            style: AppText.caption(),
          ),
        ),
      );
    }
    return SizedBox(
      height: 210,
      child: LineChart(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        LineChartData(
          minY: 0,
          maxY: 100,
          minX: 0,
          maxX: (stats.length - 1).toDouble(),
          gridData: _grid,
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.navy,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    'Poll ${s.x.toInt() + 1}: ${s.y.round()}%',
                    AppText.sans(12, color: AppColors.text),
                  ),
              ],
            ),
          ),
          titlesData: _titles(
            leftSize: 40,
            leftInterval: 25,
            left: (v, m) => Text(
              '${v.toInt()}%',
              style: AppText.code(11, color: AppColors.textMuted),
            ),
            bottom: (v, _) => v != v.roundToDouble()
                ? const SizedBox.shrink()
                : _axisText('P${v.toInt() + 1}'),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              curveSmoothness: 0.25,
              color: AppColors.accent,
              barWidth: 3,
              spots: [
                for (var i = 0; i < stats.length; i++)
                  FlSpot(i.toDouble(), stats[i].responseRate * 100),
              ],
              dotData: FlDotData(
                getDotPainter: (a, b, c, d) => FlDotCirclePainter(
                  radius: 4.5,
                  color: AppColors.night,
                  strokeColor: AppColors.accent,
                  strokeWidth: 2.5,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.22),
                    AppColors.accent.withValues(alpha: 0),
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

/// A headline number with a short label.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.value,
    required this.label,
    this.hint,
  });

  final String value;
  final String label;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final narrow = context.isMobile;
    return GlassCard(
      padding: EdgeInsets.all(narrow ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUpText(
              value,
              style: AppText.code(
                narrow ? 28 : 34,
                color: AppColors.text,
                weight: FontWeight.w300,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: AppText.label(
              color: AppColors.textMuted,
              size: narrow ? 9.5 : 10.5,
              spacing: narrow ? 1.2 : 2.2,
            ),
          ),
          if (hint != null && !narrow) ...[
            const SizedBox(height: 6),
            Text(hint!, style: AppText.caption()),
          ],
        ],
      ),
    );
  }
}
