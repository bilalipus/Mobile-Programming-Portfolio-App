import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/user_profile.dart';
import '../viewmodels/risk_view_model.dart';

/// Shows the user's risk level (1–7) after the test.
class RiskResultScreen extends StatelessWidget {
  const RiskResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RiskViewModel>();
    final profile = vm.profile!;
    final score = profile.riskScore;
    final quiet = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                'Your Risk Level',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$score',
                textAlign: TextAlign.center,
                style: textTheme.displayLarge?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'out of 7',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              _RiskScale(score: score),
              const SizedBox(height: 24),
              Text(
                'Portfolios at this level typically swing '
                '${riskLevelSwings[score - 1]} a year.',
                textAlign: TextAlign.center,
                style: quiet,
              ),
              if (profile.capacity != null && profile.tolerance != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _PartRow('Ability to take risk', profile.capacity!),
                        const SizedBox(height: 8),
                        _PartRow('Willingness to take risk', profile.tolerance!),
                        const SizedBox(height: 10),
                        Text(
                          'Your level is the lower of the two.',
                          style: quiet,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: vm.closeResult,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seven bars; the ones up to the user's level are filled in gold.
class _RiskScale extends StatelessWidget {
  const _RiskScale({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.textSecondary);

    return Column(
      children: [
        Row(
          children: [
            for (var level = 1; level <= 7; level++)
              Expanded(
                child: Container(
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: level <= score ? AppColors.gold : AppColors.card,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('1', style: labelStyle),
            Text('7', style: labelStyle),
          ],
        ),
      ],
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow(this.label, this.level);

  final String label;
  final int level;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        Text(
          '$level / 7',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
