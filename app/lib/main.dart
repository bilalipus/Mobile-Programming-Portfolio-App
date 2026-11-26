import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'services/mock_price_service.dart';
import 'services/storage_service.dart';
import 'viewmodels/asset_view_model.dart';
import 'viewmodels/risk_view_model.dart';
import 'views/main_shell.dart';
import 'views/risk_result_screen.dart';
import 'views/risk_test_screen.dart';

void main() {
  final storage = StorageService();

  runApp(
    // Provides the ViewModels to every screen below them.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RiskViewModel(storage)..load()),
        ChangeNotifierProvider(
          // MockPriceService will be replaced by the real price service.
          create: (_) => AssetViewModel(storage, MockPriceService())..load(),
        ),
      ],
      child: const RiskfolioApp(),
    ),
  );
}

class RiskfolioApp extends StatelessWidget {
  const RiskfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riskfolio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const _StartGate(),
    );
  }
}

/// Decides which screen to show when the app opens:
/// no saved score yet -> risk test, otherwise -> main app.
class _StartGate extends StatelessWidget {
  const _StartGate();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RiskViewModel>();

    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vm.showingResult) return const RiskResultScreen();
    if (!vm.hasProfile) return const RiskTestScreen();
    return const MainShell();
  }
}
