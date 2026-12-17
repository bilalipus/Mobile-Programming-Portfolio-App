import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../viewmodels/asset_view_model.dart';
import 'allocation_card.dart';
import 'formatters.dart';
import 'risk_check_card.dart';

/// Home tab: total balance and the list of the user's assets.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssetViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: vm.isLoading && vm.assets.isEmpty
          ? const Center(child: CircularProgressIndicator())
          // Pull down to load fresh prices.
          : RefreshIndicator(
              color: AppColors.gold,
              onRefresh: vm.refreshPrices,
              child: ListView(
                // Lets the pull work even when the list is shorter than the screen.
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _BalanceCard(vm: vm),
                  if (vm.usingSamplePrices && vm.assets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Live prices unavailable, showing sample prices.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (vm.assets.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const RiskCheckCard(),
                    const SizedBox(height: 16),
                    AllocationCard(vm: vm),
                  ],
                  const SizedBox(height: 24),
                  Text('Your Assets', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (vm.assets.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'No assets yet.\nAdd your first one from the Add Asset tab.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (final asset in vm.assets)
                      _AssetTile(
                        asset: asset,
                        value: vm.valueOf(asset),
                        profit: vm.profitOf(asset),
                      ),
                ],
              ),
            ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.vm});

  final AssetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isUp = vm.totalProfitTry >= 0;
    final color = isUp ? AppColors.profit : AppColors.loss;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Balance',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatTry(vm.totalValueTry),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Arrow + sign + color, so the meaning never depends on color alone.
            Row(
              children: [
                Icon(
                  isUp ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: 4),
                Text(
                  '${formatSignedTry(vm.totalProfitTry)} '
                  '(${formatPercent(vm.totalProfitPercent)})',
                  style: textTheme.bodyMedium?.copyWith(color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AssetTile extends StatelessWidget {
  const _AssetTile({
    required this.asset,
    required this.value,
    required this.profit,
  });

  final Asset asset;
  final double value;
  final double profit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = profit >= 0 ? AppColors.profit : AppColors.loss;

    // Swipe the card to the left to delete the asset.
    return Dismissible(
      key: ValueKey(asset.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.loss,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.textPrimary),
      ),
      // Ask first; returning false puts the card back in place.
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => context.read<AssetViewModel>().deleteAsset(asset.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          title: Text(asset.displayName, style: textTheme.titleMedium),
          subtitle: Text(
            '${formatQuantity(asset.quantity)} ${asset.quantityUnit} · '
            '${asset.type.label}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatTry(value), style: textTheme.titleSmall),
              Text(
                formatSignedTry(profit),
                style: textTheme.bodySmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete asset?'),
        content: Text(
          '${asset.displayName} will be removed from your portfolio.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.loss),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // Tapping outside the dialog returns null: treat it as Cancel.
    return confirmed ?? false;
  }
}
