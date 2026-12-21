import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../models/portfolio_risk.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/risk_math.dart';
import '../viewmodels/risk_view_model.dart';
import 'risk_comparison_screen.dart';

/// One-line risk summary on Home; tapping it opens the full comparison.
class RiskCheckCard extends StatelessWidget {
  const RiskCheckCard({super.key});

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

    final Widget summary;
    if (assets.isCalculatingRisk && risk == null) {
      summary = Text(l.measuringRisk, style: quiet);
    } else if (risk == null || profile == null) {
      summary = Text(
        assets.riskErrorIn(l) ?? l.riskNotAvailable,
        style: quiet,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      final fit = compareRisk(
        profile: profile.riskScore,
        portfolio: risk.riskClass,
      );
      summary = Row(
        children: [
          Text(
            l.riskSummary('${profile.riskScore}', '${risk.riskClass}'),
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Expanded(child: RiskFitLabel(fit: fit, short: true)),
        ],
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      child: InkWell(
        onTap: risk == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RiskComparisonScreen()),
              ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, size: 20, color: AppColors.gold),
              const SizedBox(width: 10),
              Text(l.riskShort, style: quiet),
              const SizedBox(width: 12),
              Expanded(child: summary),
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
  const RiskFitLabel({super.key, required this.fit, this.short = false});

  final RiskFit fit;

  /// Shorter wording for the one-line card on Home.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, text, color) = switch (fit) {
      RiskFit.fits => (
        Icons.check_circle_outline,
        short ? l.fitsShort : l.fitsLong,
        AppColors.textPrimary,
      ),
      RiskFit.riskier => (
        Icons.warning_amber_rounded,
        short ? l.riskierShort : l.riskierLong,
        AppColors.gold,
      ),
      RiskFit.safer => (
        Icons.info_outline,
        short ? l.saferShort : l.saferLong,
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
