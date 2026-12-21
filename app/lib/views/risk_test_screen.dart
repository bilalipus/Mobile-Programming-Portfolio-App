import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../models/risk_question.dart';
import '../viewmodels/risk_view_model.dart';

/// Shows the risk test one question at a time.
class RiskTestScreen extends StatelessWidget {
  const RiskTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: rebuild this screen every time the ViewModel changes.
    final vm = context.watch<RiskViewModel>();
    final l = context.l10n;
    // Same questions and points as the ViewModel's, in the chosen language.
    final question = buildRiskQuestions(l)[vm.currentIndex];
    final total = vm.questions.length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.riskAssessment),
        automaticallyImplyLeading: false,
        leading: vm.canGoBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: vm.previousQuestion,
              )
            // On the first question of a retake, let the user leave the test.
            : vm.isRetaking
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: vm.cancelRetake,
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.questionProgress(
                  '${vm.currentIndex + 1}',
                  '$total',
                  riskDimensionLabel(l, question.dimension),
                ),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (vm.currentIndex + 1) / total,
                  minHeight: 6,
                  color: AppColors.gold,
                  backgroundColor: AppColors.card,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                question.text,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (question.hint != null) ...[
                const SizedBox(height: 8),
                Text(
                  question.hint!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: question.options.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _OptionCard(
                    text: question.options[index].text,
                    selected: vm.selectedOption == index,
                    onTap: () => vm.selectOption(index),
                  ),
                ),
              ),
              FilledButton(
                // A null onPressed disables the button until an option is chosen.
                onPressed: vm.selectedOption == null
                    ? null
                    : (vm.isLastQuestion ? vm.finishTest : vm.nextQuestion),
                child: Text(vm.isLastQuestion ? l.seeMyResult : l.nextButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A large, easy-to-tap answer card.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.gold : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.gold : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
