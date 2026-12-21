import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../viewmodels/asset_view_model.dart';
import 'formatters.dart';

/// Line chart of what today's holdings were worth over the last year.
class ValueHistoryCard extends StatelessWidget {
  const ValueHistoryCard({super.key, required this.points});

  final List<ValuePoint> points;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final quiet = textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final first = points.first.valueTry;
    final last = points.last.valueTry;
    final change = first <= 0 ? 0.0 : (last - first) / first * 100;
    final values = points.map((point) => point.valueTry);
    final low = values.reduce(min);
    final high = values.reduce(max);
    // A little room above and below the line, so it does not touch the edges.
    final pad = max((high - low) * 0.1, high * 0.01);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.pastYear,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  formatPercent(change),
                  style: textTheme.titleSmall?.copyWith(
                    color: change >= 0 ? AppColors.profit : AppColors.loss,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: LineChart(
                LineChartData(
                  minY: low - pad,
                  maxY: high + pad,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppColors.background,
                      getTooltipItems: (spots) => [
                        for (final spot in spots)
                          LineTooltipItem(
                            '${_formatDay(points[spot.x.toInt()].day)}\n'
                            '${formatTry(spot.y)}',
                            const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), points[i].valueTry),
                      ],
                      color: AppColors.gold,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.gold.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(_formatDay(points.first.day), style: quiet)),
                Text(l.today, style: quiet),
              ],
            ),
            const SizedBox(height: 8),
            // The chart assumes the holdings did not change during the year.
            Text(l.valueHistoryNote, style: quiet),
          ],
        ),
      ),
    );
  }

  static String _formatDay(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}.'
      '${day.month.toString().padLeft(2, '0')}.${day.year}';
}
