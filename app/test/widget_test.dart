import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/services/mock_price_service.dart';
import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/asset_view_model.dart';
import 'package:riskfolio/viewmodels/auth_view_model.dart';
import 'package:riskfolio/viewmodels/risk_view_model.dart';
import 'package:riskfolio/viewmodels/settings_view_model.dart';
import 'package:riskfolio/views/main_shell.dart';

void main() {
  testWidgets('Bottom navigation switches between the three tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();

    // MainShell is tested without AppTheme, because Google Fonts
    // cannot download Inter inside a test.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthViewModel(null)),
          ChangeNotifierProvider(
            create: (_) => SettingsViewModel(storage)..load(),
          ),
          ChangeNotifierProvider(create: (_) => RiskViewModel(storage)..load()),
          ChangeNotifierProvider(
            create: (_) => AssetViewModel(storage, MockPriceService())..load(),
          ),
        ],
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.textContaining(RegExp(r'^Good (morning|afternoon|evening)')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
    expect(find.text('Retake Risk Test'), findsOneWidget);
  });
}
