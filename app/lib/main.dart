import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/fallback_price_service.dart';
import 'services/mock_price_service.dart';
import 'services/storage_service.dart';
import 'services/yahoo_price_service.dart';
import 'viewmodels/asset_view_model.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/risk_view_model.dart';
import 'views/login_screen.dart';
import 'views/main_shell.dart';
import 'views/risk_result_screen.dart';
import 'views/risk_test_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final auth = await _startFirebase();

  runApp(
    // Provides the ViewModels to every screen below them.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(auth)),
        ChangeNotifierProvider(create: (_) => RiskViewModel(storage)..load()),
        ChangeNotifierProvider(
          // Live Yahoo prices; sample prices if Yahoo is unreachable.
          create: (_) => AssetViewModel(
            storage,
            FallbackPriceService(YahooPriceService(), MockPriceService()),
          )..load(),
        ),
      ],
      child: const RiskfolioApp(),
    ),
  );
}

/// Starts Firebase. If it is not configured on this machine, the app
/// still runs, just without sign-in.
Future<AuthService?> _startFirebase() async {
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: options);
    return AuthService(iosClientId: options.iosClientId);
  } catch (e) {
    debugPrint('Firebase not available, running without sign-in: $e');
    return null;
  }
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
/// signed out -> login, no saved score yet -> risk test, otherwise -> main app.
class _StartGate extends StatelessWidget {
  const _StartGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final vm = context.watch<RiskViewModel>();

    if (auth.isAvailable && !auth.isSignedIn) return const LoginScreen();
    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vm.showingResult) return const RiskResultScreen();
    if (!vm.hasProfile || vm.isRetaking) return const RiskTestScreen();
    return const MainShell();
  }
}
