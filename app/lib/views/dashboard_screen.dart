import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/greeting.dart';
import '../viewmodels/settings_view_model.dart';
import 'formatters.dart';
import 'insights_card.dart';
import 'portfolio_summary_card.dart';
import 'risk_check_card.dart';

/// Home tab: total balance and the list of the user's assets.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssetViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      // "Good morning, Bilal": from the device's clock, worked out on every
      // rebuild (prices refresh often, so it keeps up with the time).
      appBar: AppBar(
        title: Text(
          greetingFor(
            DateTime.now(),
            context.watch<SettingsViewModel>().name ??
                context.watch<AuthViewModel>().name,
          ),
        ),
      ),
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
                  PortfolioSummaryCard(vm: vm),
                  if (vm.assets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _PriceStatus(vm: vm),
                  ],
                  if (vm.assets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const RiskCheckCard(),
                    const SizedBox(height: 8),
                    const TopInsightCard(),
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
                      _AssetTile(asset: asset, vm: vm),
                ],
              ),
            ),
    );
  }
}

/// One line under the summary: live or sample prices, and when they
/// were loaded. Pull down to refresh.
class _PriceStatus extends StatelessWidget {
  const _PriceStatus({required this.vm});

  final AssetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final time = vm.lastUpdated == null ? '' : formatClock(vm.lastUpdated!);
    final sample = vm.usingSamplePrices;
    final text = sample
        ? 'Live prices unavailable, showing sample prices. $time'
        : 'Live prices · updated $time';

    return Row(
      children: [
        Icon(
          sample ? Icons.info_outline : Icons.schedule,
          size: 16,
          color: sample ? AppColors.gold : AppColors.textSecondary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text.trim(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _AssetTile extends StatelessWidget {
  const _AssetTile({required this.asset, required this.vm});

  final Asset asset;
  final AssetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // US stocks show dollars; their lira value is in the subtitle.
    final value = vm.valueInCurrency(asset);
    final profit = vm.profitOf(asset);
    final percent = vm.profitPercentOf(asset);
    final color = (profit ?? 0) >= 0 ? AppColors.profit : AppColors.loss;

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
            '${asset.type.label}'
            '${asset.isUsd ? ' · ≈ ${formatTry(vm.valueOf(asset))}' : ''}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(value, asset.currency),
                style: textTheme.titleSmall,
              ),
              Text(
                profit == null
                    ? '—'
                    : '${formatSignedMoney(profit, asset.currency)}'
                          '${percent == null ? '' : ' (${formatPercent(percent)})'}',
                style: textTheme.bodySmall?.copyWith(
                  color: profit == null ? AppColors.textSecondary : color,
                ),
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
