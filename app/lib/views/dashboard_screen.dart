import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/greeting.dart';
import '../viewmodels/settings_view_model.dart';
import 'formatters.dart';
import 'insights_card.dart';
import 'portfolio_summary_card.dart';
import 'risk_check_card.dart';
import 'value_history_card.dart';

/// Home tab: total balance and the list of the user's assets.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssetViewModel>();
    final l = context.l10n;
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
            l,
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
                  if (vm.valueHistory.length >= 2) ...[
                    const SizedBox(height: 12),
                    ValueHistoryCard(points: vm.valueHistory),
                  ],
                  if (vm.assets.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const RiskCheckCard(),
                    const SizedBox(height: 8),
                    const TopInsightCard(),
                  ],
                  const SizedBox(height: 24),
                  Text(l.yourAssets, style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (vm.assets.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Text(
                            l.noAssets,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: vm.addSamplePortfolio,
                            icon: const Icon(Icons.auto_awesome),
                            label: Text(l.trySamplePortfolio),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.gold,
                              side: const BorderSide(color: AppColors.gold),
                            ),
                          ),
                        ],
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
    final l = context.l10n;
    final time = vm.lastUpdated == null ? '' : formatClock(vm.lastUpdated!);
    final sample = vm.usingSamplePrices;
    final text = sample ? l.pricesSample(time) : l.pricesLive(time);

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
    final l = context.l10n;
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
          title: Text(assetName(l, asset), style: textTheme.titleMedium),
          subtitle: Text(
            '${formatQuantity(asset.quantity)} ${quantityUnitLabel(l, asset)} · '
            '${assetTypeLabel(l, asset.type)}'
            '${asset.isUsd ? ' · ≈ ${formatTry(vm.valueOf(asset))}' : ''}\n'
            // What was paid against today's price, per share/coin/gram.
            // A deposit has no price, so it shows what was put in.
            '${asset.type == AssetType.deposit ? l.depositedAmount(formatMoney(asset.cost, asset.currency)) : l.boughtAtNow(formatMoney(asset.purchasePrice, asset.currency), formatMoney(vm.currentPriceOf(asset), asset.currency))}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          isThreeLine: true,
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
    final l = context.l10nOnce;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(l.deleteAssetTitle),
        content: Text(l.deleteAssetBody(assetName(l, asset))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.loss),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    // Tapping outside the dialog returns null: treat it as Cancel.
    return confirmed ?? false;
  }
}
