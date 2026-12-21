import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../models/return_period.dart';
import '../viewmodels/asset_view_model.dart';
import 'formatters.dart';

/// Top of Home: a ring chart of the holdings with the total balance in its
/// middle, the gain for the chosen period (1D · 1W · All) and the legend.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({super.key, required this.vm});

  final AssetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final slices = vm.allocation;
    final total = vm.totalValueTry;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: slices.length > 1 ? 2 : 0,
                      centerSpaceRadius: 80, // room for the total
                      startDegreeOffset: -90, // first slice starts at the top
                      sections: slices.isEmpty
                          ? [
                              PieChartSectionData(
                                value: 1,
                                color: AppColors.background,
                                radius: 24,
                                showTitle: false,
                              ),
                            ]
                          : [
                              for (var i = 0; i < slices.length; i++)
                                PieChartSectionData(
                                  value: slices[i].valueTry,
                                  color: _colorAt(i, slices[i].label),
                                  radius: 24,
                                  showTitle: false,
                                ),
                            ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.totalBalance,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        child: Text(
                          formatTry(total),
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _PeriodGain(vm: vm),
            if (slices.isNotEmpty) ...[
              const SizedBox(height: 20),
              // The legend: color, name and share, so the chart can be read
              // without telling colors apart.
              Wrap(
                spacing: 16,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < slices.length; i++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _colorAt(i, slices[i].label),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_nameOf(l, slices[i])} '
                          '${formatShareOf(slices[i].valueTry / total * 100)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The slice's holding in the user's language, or "Other".
  static String _nameOf(AppLocalizations l, AllocationSlice slice) =>
      slice.asset == null ? l.otherSlice : assetName(l, slice.asset!);

  static Color _colorAt(int index, String label) => label == 'Other'
      ? AppColors.chartColors.last
      : AppColors.chartColors[index % (AppColors.chartColors.length - 1)];
}

/// 1D · 1W · All selector with the portfolio's gain for that period.
class _PeriodGain extends StatelessWidget {
  const _PeriodGain({required this.vm});

  final AssetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final gain = vm.totalProfitTry;
    final isUp = gain >= 0;
    final color = isUp ? AppColors.profit : AppColors.loss;
    final waiting =
        vm.period != ReturnPeriod.all &&
        vm.assets.isNotEmpty &&
        vm.assets.every((asset) => vm.profitOf(asset) == null);

    return Column(
      children: [
        SegmentedButton<ReturnPeriod>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            for (final period in ReturnPeriod.values)
              ButtonSegment(
                value: period,
                label: Text(returnPeriodLabel(l, period)),
              ),
          ],
          selected: {vm.period},
          onSelectionChanged: (selection) => vm.selectPeriod(selection.first),
        ),
        const SizedBox(height: 12),
        if (vm.assets.isEmpty)
          const SizedBox.shrink()
        else if (waiting)
          Text(
            l.loadingHistory,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          // Arrow + sign + color, so the meaning never depends on color alone.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isUp ? Icons.arrow_upward : Icons.arrow_downward,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                '${formatSignedTry(gain)} '
                '(${formatPercent(vm.totalProfitPercent)})',
                style: textTheme.titleSmall?.copyWith(color: color),
              ),
              const SizedBox(width: 6),
              Text(
                switch (vm.period) {
                  ReturnPeriod.day => l.gainToday,
                  ReturnPeriod.week => l.gainThisWeek,
                  ReturnPeriod.all => l.gainAllTime,
                },
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
