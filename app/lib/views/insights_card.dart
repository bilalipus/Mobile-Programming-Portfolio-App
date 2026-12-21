import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/insights.dart';
import '../viewmodels/risk_view_model.dart';
import 'risk_comparison_screen.dart';

/// Suggestions for the current portfolio and risk profile.
List<Insight> currentInsights(BuildContext context) {
  final assets = context.watch<AssetViewModel>();
  final profile = context.watch<RiskViewModel>().profile;
  return buildInsights(
    profileLevel: profile?.riskScore,
    risk: assets.portfolioRisk,
    valueByType: assets.valueByType,
    holdings: assets.allocation,
    strings: context.l10n,
  );
}

(IconData, Color) insightStyle(InsightLevel level) => switch (level) {
  InsightLevel.warning => (Icons.warning_amber_rounded, AppColors.gold),
  InsightLevel.tip => (Icons.lightbulb_outline, AppColors.textPrimary),
  InsightLevel.good => (Icons.check_circle_outline, AppColors.profit),
};

/// One line on Home with the most important suggestion; tapping it opens
/// the risk screen with all of them.
class TopInsightCard extends StatelessWidget {
  const TopInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    final insights = currentInsights(context);
    if (insights.isEmpty) return const SizedBox.shrink();
    final top = insights.first;
    final (icon, color) = insightStyle(top.level);
    final more = insights.length - 1;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RiskComparisonScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  top.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (more > 0)
                Text(
                  '+$more',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// All suggestions, for the risk screen.
class InsightsCard extends StatelessWidget {
  const InsightsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final insights = currentInsights(context);
    if (insights.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final quiet = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.suggestionsTitle, style: textTheme.titleSmall),
            for (final insight in insights) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    insightStyle(insight.level).$1,
                    size: 20,
                    color: insightStyle(insight.level).$2,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insight.title,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(insight.body, style: quiet),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l.insightsDisclaimer,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
