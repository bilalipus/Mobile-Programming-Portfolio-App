import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/fallback_price_service.dart';
import 'services/mock_price_service.dart';
import 'services/storage_service.dart';
import 'services/symbol_search_service.dart';
import 'services/yahoo_price_service.dart';
import 'viewmodels/asset_view_model.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/risk_view_model.dart';
import 'viewmodels/settings_view_model.dart';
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
        Provider(create: (_) => SymbolSearchService()),
        ChangeNotifierProvider(create: (_) => AuthViewModel(auth)),
        ChangeNotifierProvider(create: (_) => RiskViewModel(storage)..load()),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(storage)..load(),
        ),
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

/// Web client ID of the Firebase project (google-services.json,
/// oauth_client with client_type 3). Like the API keys in
/// firebase_options.dart, this is a public ID, not a secret.
const _googleWebClientId =
    '12199724446-i2ebljdi8nfd76to90mv83rd618i8fv6.apps.googleusercontent.com';

/// For automated tests only (`--dart-define=SKIP_SIGN_IN=true`): Google
/// sign-in cannot be clicked through by a test, so it is skipped.
const _skipSignIn = bool.fromEnvironment('SKIP_SIGN_IN');

/// Starts Firebase. If it is not configured on this machine, the app
/// still runs, just without sign-in.
Future<AuthService?> _startFirebase() async {
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: options);
    return AuthService(
      iosClientId: options.iosClientId,
      serverClientId: _googleWebClientId,
    );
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

    if (auth.isAvailable && !auth.isSignedIn && !_skipSignIn) {
      return const LoginScreen();
    }
    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!vm.hasProfile) {
      return vm.showingResult
          ? const RiskResultScreen()
          : const RiskTestScreen();
    }
    // MainShell stays underneath a retake, so the user comes back to the
    // tab they left (Profile) instead of starting over on Home.
    return Stack(
      fit: StackFit.expand,
      children: [
        const MainShell(),
        if (vm.isRetaking) const RiskTestScreen(),
        if (vm.showingResult) const RiskResultScreen(),
      ],
    );
  }
}
