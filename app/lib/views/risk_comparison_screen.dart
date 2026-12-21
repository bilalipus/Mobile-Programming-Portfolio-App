import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../models/portfolio_risk.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/risk_math.dart';
import '../viewmodels/risk_view_model.dart';
import 'formatters.dart';
import 'insights_card.dart';
import 'risk_check_card.dart';

/// Puts the user's risk profile and the portfolio's measured risk
/// side by side on the same 1–7 scale.
class RiskComparisonScreen extends StatelessWidget {
  const RiskComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assets = context.watch<AssetViewModel>();
    final profile = context.watch<RiskViewModel>().profile;
    final risk = assets.portfolioRisk;
    final textTheme = Theme.of(context).textTheme;
    final l = context.l10n;
    final quiet = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.riskCheck)),
      body: risk == null || profile == null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    assets.riskErrorIn(l) ?? l.riskNotAvailable,
                    textAlign: TextAlign.center,
                    style: quiet,
                  ),
                ),
                const InsightsCard(),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LevelRow(
                          label: l.yourRiskProfile,
                          level: profile.riskScore,
                          color: AppColors.gold,
                        ),
                        const SizedBox(height: 24),
                        _LevelRow(
                          label: l.yourPortfolio,
                          level: risk.riskClass,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(height: 24),
                        _FitMessage(
                          fit: compareRisk(
                            profile: profile.riskScore,
                            portfolio: risk.riskClass,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.howMeasured, style: textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Text(
                          l.annualVolatility(
                            formatShareOf(risk.annualVolatility * 100),
                          ),
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.howMeasuredBody('${risk.days}'),
                          style: quiet,
                        ),
                        if (assets.usingSamplePrices) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.sampleHistoryNote,
                            style: quiet,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const InsightsCard(),
              ],
            ),
    );
  }
}

/// A label, its level, and seven bars with that level highlighted.
class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.label,
    required this.level,
    required this.color,
  });

  final String label;
  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '$level / 7',
              style: textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var step = 1; step <= 7; step++)
              Expanded(
                child: Container(
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: step <= level ? color : AppColors.background,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FitMessage extends StatelessWidget {
  const _FitMessage({required this.fit});

  final RiskFit fit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final explanation = switch (fit) {
      RiskFit.fits => l.fitExplainFits('$riskMismatchThreshold'),
      RiskFit.riskier => l.fitExplainRiskier,
      RiskFit.safer => l.fitExplainSafer,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RiskFitLabel(fit: fit),
        const SizedBox(height: 6),
        Text(
          explanation,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
