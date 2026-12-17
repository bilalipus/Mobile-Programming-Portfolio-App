import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/portfolio_risk.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/risk_math.dart';
import '../viewmodels/risk_view_model.dart';
import 'risk_comparison_screen.dart';

/// Short risk summary on Home; tapping it opens the full comparison.
class RiskCheckCard extends StatelessWidget {
  const RiskCheckCard({super.key});

  @override
  Widget build(BuildContext context) {
    final assets = context.watch<AssetViewModel>();
    final profile = context.watch<RiskViewModel>().profile;
    final risk = assets.portfolioRisk;
    final textTheme = Theme.of(context).textTheme;

    final Widget summary;
    if (assets.isCalculatingRisk && risk == null) {
      summary = Text(
        'Measuring your portfolio risk…',
        style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
      );
    } else if (risk == null || profile == null) {
      summary = Text(
        assets.riskError ?? 'Portfolio risk is not available yet.',
        style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
      );
    } else {
      final fit = compareRisk(
        profile: profile.riskScore,
        portfolio: risk.riskClass,
      );
      summary = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You ${profile.riskScore}/7 · Portfolio ${risk.riskClass}/7',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          RiskFitLabel(fit: fit),
        ],
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      child: InkWell(
        onTap: risk == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RiskComparisonScreen()),
              ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Risk Check',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    summary,
                  ],
                ),
              ),
              if (risk != null)
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line saying whether the portfolio fits the profile.
/// Gold marks a mismatch; green and red stay reserved for profit and loss.
class RiskFitLabel extends StatelessWidget {
  const RiskFitLabel({super.key, required this.fit});

  final RiskFit fit;

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) = switch (fit) {
      RiskFit.fits => (
        Icons.check_circle_outline,
        'Fits your profile',
        AppColors.textPrimary,
      ),
      RiskFit.riskier => (
        Icons.warning_amber_rounded,
        'Riskier than your profile',
        AppColors.gold,
      ),
      RiskFit.safer => (
        Icons.info_outline,
        'More cautious than your profile',
        AppColors.gold,
      ),
    };

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
