import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'poll_widgets.dart';
import '../utils/plural.dart';

String percentLabel(double v) => '${(v * 100).round()}%';

/// Vertical bar chart of vote counts per option (fl_chart). Leaders are gold.
class ResultsBarChart extends StatelessWidget {
  const ResultsBarChart({super.key, required this.poll, this.height = 240});
  final Poll poll;
  final double height;

  @override
  Widget build(BuildContext context) {
    final leaders = poll.leaders.map((o) => o.id).toSet();
    final maxVotes = poll.options
        .map((o) => o.votes)
        .fold<int>(0, (a, b) => a > b ? a : b);
    final top = (maxVotes < 4 ? 4 : maxVotes + (maxVotes ~/ 5) + 1).toDouble();

    return SizedBox(
      height: height,
      child: BarChart(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        BarChartData(
          maxY: top,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: top <= 8 ? 1 : (top / 4).ceilToDouble(),
            getDrawingHorizontalLine: (_) =>
                FlLine(color: AppColors.line, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.navy,
              getTooltipItem: (group, _, rod, _) {
                final o = poll.options[group.x];
                return BarTooltipItem(
                  '${o.label}\n${plural(o.votes, 'vote')} · ${percentLabel(poll.share(o))}',
                  AppText.sans(12, color: AppColors.text),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: top <= 8 ? 1 : (top / 4).ceilToDouble(),
                getTitlesWidget: (v, meta) => v == meta.max
                    ? const SizedBox.shrink()
                    : Text(
                        v.toInt().toString(),
                        style: AppText.code(11, color: AppColors.textMuted),
                      ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    optionLetter(v.toInt()),
                    style: AppText.label(
                      color: AppColors.textMuted,
                      spacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < poll.options.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: poll.options[i].votes.toDouble(),
                    width: poll.options.length > 5 ? 22 : 34,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    color: leaders.contains(poll.options[i].id)
                        ? AppColors.accent
                        : AppColors.mauve.withValues(alpha: 0.75),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Ranked list: label, animated share bar, count and percentage.
class ResultsRows extends StatelessWidget {
  const ResultsRows({super.key, required this.poll, this.myOptionId});
  final Poll poll;
  final String? myOptionId;

  @override
  Widget build(BuildContext context) {
    final leaders = poll.leaders.map((o) => o.id).toSet();
    final ranked = [...poll.options]..sort((a, b) => b.votes - a.votes);
    return Column(
      children: [
        for (final o in ranked)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.serif(
                          20,
                          color: leaders.contains(o.id)
                              ? AppColors.accentLight
                              : AppColors.text,
                        ),
                      ),
                    ),
                    if (o.id == myOptionId) ...[
                      const SizedBox(width: 8),
                      Text(
                        'YOUR VOTE',
                        style: AppText.label(color: AppColors.accent, size: 10),
                      ),
                    ],
                    const SizedBox(width: 12),
                    Text(
                      '${o.votes} · ${percentLabel(poll.share(o))}',
                      style: AppText.code(13, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: poll.share(o)),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.07),
                      color: leaders.contains(o.id)
                          ? AppColors.accent
                          : AppColors.mauve,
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

/// Donut showing how much of the room voted.
class ParticipationDonut extends StatelessWidget {
  const ParticipationDonut({super.key, required this.poll, this.size = 120});
  final Poll poll;
  final double size;

  @override
  Widget build(BuildContext context) {
    final v = poll.participation.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            duration: const Duration(milliseconds: 700),
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: 0,
              centerSpaceRadius: size * 0.36,
              sections: [
                PieChartSectionData(
                  value: v == 0 ? 0.0001 : v,
                  color: AppColors.accent,
                  radius: size * 0.1,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: 1 - v == 0 ? 0.0001 : 1 - v,
                  color: Colors.white.withValues(alpha: 0.08),
                  radius: size * 0.1,
                  showTitle: false,
                ),
              ],
            ),
          ),
          Text(
            percentLabel(v),
            style: AppText.code(size * 0.2, weight: FontWeight.w300),
          ),
        ],
      ),
    );
  }
}

/// Plain-language headline for the result: winner, tie, or no votes.
String resultHeadline(Poll poll) {
  final l = poll.leaders;
  if (l.isEmpty) return 'No votes were cast';
  if (l.length > 1) return 'A tie: ${l.map((o) => o.label).join(' & ')}';
  return l.first.label;
}
