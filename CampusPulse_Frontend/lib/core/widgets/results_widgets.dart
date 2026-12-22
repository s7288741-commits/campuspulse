import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'poll_widgets.dart';
import '../utils/plural.dart';

String percentLabel(double v) => '${(v * 100).round()}%';

/// Options drawn in gold: the right answer of a revealed quiz, otherwise
/// the options with the most votes.
Set<String> highlightedOptions(Poll poll) {
  final correct = poll.correctOption;
  if (correct != null) return {correct.id};
  return poll.leaders.map((o) => o.id).toSet();
}

/// What this device stored as its answer, as option ids (a multiChoice
/// answer is several ids joined by commas; a word answer has none).
Set<String> answerIds(Poll poll, String? stored) {
  if (stored == null || !poll.kind.hasOptions) return const {};
  return stored.split(',').toSet();
}

/// A line under the results that explains how to read them, or null.
String? resultsNote(Poll poll) => switch (poll.kind) {
  PollKind.multiChoice =>
    'People could pick more than one answer, so the shares can add up to '
        'more than 100%.',
  PollKind.quiz when poll.correctOption == null =>
    'The right answer is shown when the host reveals the results.',
  _ => null,
};

/// Vertical bar chart of vote counts per option (fl_chart). Leaders are gold.
class ResultsBarChart extends StatelessWidget {
  const ResultsBarChart({super.key, required this.poll, this.height = 240});
  final Poll poll;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (poll.kind == PollKind.wordCloud) return WordCloudView(poll: poll);
    final leaders = highlightedOptions(poll);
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
                    // A scale is read by its numbers, not by letters.
                    poll.kind == PollKind.rating
                        ? poll.options[v.toInt()].label
                        : optionLetter(v.toInt()),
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

  /// This device's stored answer (see [answerIds]).
  final String? myOptionId;

  @override
  Widget build(BuildContext context) {
    if (poll.kind == PollKind.wordCloud) {
      return WordCloudView(poll: poll, mine: myOptionId);
    }
    final leaders = highlightedOptions(poll);
    final mine = answerIds(poll, myOptionId);
    // A scale reads in its own order; other polls are ranked.
    final ranked = poll.kind == PollKind.rating
        ? poll.options
        : ([...poll.options]..sort((a, b) => b.votes - a.votes));
    final note = resultsNote(poll);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (poll.kind == PollKind.rating && poll.average != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(
              'Average ${poll.average!.toStringAsFixed(1)} on a scale of '
              '${poll.options.first.label} to ${poll.options.last.label}',
              style: AppText.serif(22, color: AppColors.accentLight),
            ),
          ),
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
                    if (o.isCorrect ?? false) ...[
                      const SizedBox(width: 8),
                      Text(
                        'RIGHT ANSWER',
                        style: AppText.label(color: AppColors.accent, size: 10),
                      ),
                    ],
                    if (mine.contains(o.id)) ...[
                      const SizedBox(width: 8),
                      Text(
                        mine.length > 1 ? 'YOUR PICK' : 'YOUR VOTE',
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
        if (note != null) Text(note, style: AppText.caption()),
      ],
    );
  }
}

/// Word-cloud answers as words sized by how many people gave them.
class WordCloudView extends StatelessWidget {
  const WordCloudView({super.key, required this.poll, this.mine});
  final Poll poll;

  /// This device's own answer, marked if it is among the words.
  final String? mine;

  @override
  Widget build(BuildContext context) {
    final words = poll.words;
    if (words.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          poll.totalVotes == 0
              ? 'No answers yet.'
              : 'Answers appear here when the host reveals them.',
          style: AppText.body(color: AppColors.textMuted),
        ),
      );
    }
    final top = words.first.count;
    final own = mine?.toLowerCase().trim();
    return Wrap(
      spacing: 14,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final w in words)
          Semantics(
            label: '${w.word}, ${plural(w.count, 'person', 'people')}',
            child: ExcludeSemantics(
              child: Text(
                w.word,
                style: AppText.serif(
                  16 + 22 * (w.count / top),
                  color: w.count == top
                      ? AppColors.accentLight
                      : w.word == own
                      ? AppColors.accent
                      : AppColors.text,
                ),
              ),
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

/// Small label above a revealed result, saying what the headline is.
String resultEyebrow(Poll poll) => switch (poll.kind) {
  PollKind.quiz when poll.correctOption != null => 'THE RIGHT ANSWER',
  _ when poll.totalVotes == 0 => 'RESULT',
  PollKind.rating => 'THE ROOM\u2019S RATING',
  PollKind.wordCloud => 'TOP ANSWER',
  _ when poll.leaders.length > 1 => 'IT\u2019S A TIE',
  PollKind.multiChoice => 'MOST PICKED',
  _ => 'THE ROOM CHOSE',
};

/// Points for a right quiz answer. The server gives them (see its
/// ResultsService); this only words the result.
const quizPoints = 1;

/// What this device's participant answered, next to a revealed result.
/// [stored] is the answer kept for the poll (see [Poll.answerLabel]).
String myResultLine(Poll poll, String? stored) {
  if (stored == null) return 'You didn\u2019t answer this one.';
  final answer = poll.answerLabel(stored);
  switch (poll.kind) {
    case PollKind.quiz:
      final right = poll.correctOption;
      if (right == null) return 'You answered $answer.';
      return answerIds(poll, stored).contains(right.id)
          ? 'Correct! You get $quizPoints point.'
          : 'Not this time: you answered $answer. 0 points.';
    case PollKind.multiChoice:
      return 'You picked $answer.';
    case PollKind.rating:
      return 'You gave it $answer.';
    case PollKind.wordCloud:
      return 'You answered $answer.';
    case PollKind.choice:
      final withRoom = poll.leaders.any((o) => o.id == stored);
      return !withRoom
          ? 'You voted $answer.'
          : poll.leaders.length > 1
          ? 'You voted $answer, one of the top answers.'
          : 'You voted $answer, with the room.';
  }
}

/// Plain-language headline for the result: winner, tie, or no votes.
String resultHeadline(Poll poll) {
  if (poll.totalVotes == 0) return 'No votes were cast';
  switch (poll.kind) {
    case PollKind.rating when poll.average != null:
      return 'Average ${poll.average!.toStringAsFixed(1)} '
          'of ${poll.options.last.label}';
    case PollKind.wordCloud:
      return poll.words.isEmpty ? 'Answers are in' : poll.words.first.word;
    case PollKind.quiz when poll.correctOption != null:
      return 'Answer: ${poll.correctOption!.label}';
    default:
      break;
  }
  final l = poll.leaders;
  if (l.isEmpty) return 'No votes were cast';
  if (l.length > 1) return 'A tie: ${l.map((o) => o.label).join(' & ')}';
  return l.first.label;
}
