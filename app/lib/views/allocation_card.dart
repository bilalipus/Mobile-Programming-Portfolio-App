import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../viewmodels/asset_view_model.dart';

/// Pie chart of how the portfolio's value is split between asset types.
class AllocationCard extends StatelessWidget {
  const AllocationCard({super.key, required this.vm});

  final AssetViewModel vm;

  static const _colors = {
    AssetType.bist: AppColors.chartBist,
    AssetType.gold: AppColors.chartGold,
    AssetType.forex: AppColors.chartForex,
    AssetType.spy: AppColors.chartSpy,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = vm.totalValueTry;
    // Only the types the user owns, largest first.
    final parts =
        vm.valueByType.entries.where((entry) => entry.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asset Allocation',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2, // thin gap between slices
                      centerSpaceRadius: 32, // a ring, not a full pie
                      sections: [
                        for (final part in parts)
                          PieChartSectionData(
                            value: part.value,
                            color: _colors[part.key],
                            radius: 26,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // The legend: color, name and share, so the chart can be
                // read without telling colors apart.
                Expanded(
                  child: Column(
                    children: [
                      for (final part in parts)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _colors[part.key],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  part.key.label,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                '${(part.value / total * 100).toStringAsFixed(1)}%',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
