import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/main.dart' as app;
import 'package:riskfolio/models/risk_question.dart';
import 'package:riskfolio/views/add_asset_screen.dart';
import 'package:riskfolio/views/dashboard_screen.dart';
import 'package:riskfolio/views/profile_screen.dart';
import 'package:riskfolio/views/risk_check_card.dart';
import 'package:riskfolio/views/risk_comparison_screen.dart';
import 'package:riskfolio/views/settings_screen.dart';

/// Walks through the whole app on a real device or simulator:
/// risk test -> add assets -> Home -> risk check -> Profile.
///
/// Run with screenshots:
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/app_flow_test.dart
/// Add --dart-define=DEMO=true to slow it down for a screen recording.
const demo = bool.fromEnvironment('DEMO');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (demo) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  }

  testWidgets('full app flow', (tester) async {
    // Start like a first-time user.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    var shot = 0;
    Future<void> screenshot(String name) async {
      await tester.pump();
      shot++;
      await binding.takeScreenshot('${shot.toString().padLeft(2, '0')}_$name');
    }

    /// Pumps frames for [time] of real time (spinners never "settle").
    Future<void> wait(Duration time) async {
      final end = DateTime.now().add(time);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    /// A short pause between steps, longer in demo mode.
    Future<void> beat() =>
        wait(Duration(milliseconds: demo ? 1200 : 400));

    Future<void> waitFor(Finder finder, {int seconds = 30}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) {
          throw TestFailure('Timed out waiting for $finder');
        }
        await wait(const Duration(milliseconds: 300));
      }
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await beat();
    }

    app.main();
    await waitFor(find.text('Risk Assessment'));
    await beat();

    // 1. Risk test: a balanced investor (option index per question).
    const answers = [1, 4, 2, 2, 2, 3, 3, 2, 2, 3];
    for (var i = 0; i < answers.length; i++) {
      await tap(find.text(riskQuestions[i].options[answers[i]].text));
      if (i == 0) await screenshot('risk_question');
      await tap(find.text(i == answers.length - 1 ? 'See My Result' : 'Next'));
    }
    await waitFor(find.text('Your Risk Level'));
    await screenshot('risk_result');
    await tap(find.text('Continue'));

    // 2. Home before any assets.
    await waitFor(find.byType(DashboardScreen));
    await screenshot('home_empty');

    // 3. Add three assets of different types.
    final navBar = find.byType(NavigationBar);
    await tap(find.descendant(of: navBar, matching: find.text('Add Asset')));
    final form = find.byType(AddAssetScreen);
    Finder inForm(Finder f) => find.descendant(of: form, matching: f);
    Finder field(String label) =>
        inForm(find.widgetWithText(TextFormField, label));

    Future<void> type(String label, String text) async {
      await tester.ensureVisible(field(label));
      await tester.enterText(field(label), text);
      await beat();
    }

    Future<void> submit() async {
      await tap(inForm(find.widgetWithText(FilledButton, 'Add Asset')));
      await waitFor(find.byType(SnackBar));
      await wait(const Duration(seconds: 2));
    }

    /// Types a few letters in the Symbol field and taps the suggestion.
    Future<void> pickSymbol(String typed, String symbol) async {
      await type('Symbol', typed);
      final suggestion = inForm(
        find.descendant(of: find.byType(ListTile), matching: find.text(symbol)),
      );
      await waitFor(suggestion, seconds: 15);
      await screenshot('search_$symbol');
      await tap(suggestion);
    }

    // BIST: 50 THYAO at ₺280
    await pickSymbol('THY', 'THYAO');
    await type('Quantity (shares)', '50');
    await type('Purchase price per share (₺)', '280');
    await screenshot('add_asset_keyboard');
    await submit();

    // Gold: 20 grams at ₺3,500
    await tap(inForm(find.text('Gold')));
    await type('Quantity (grams)', '20');
    await type('Purchase price per gram (₺)', '3500');
    await submit();

    // US stock: 5 Apple shares at $200
    await tap(inForm(find.text('US Stock')));
    await pickSymbol('AAP', 'AAPL');
    await type('Quantity (shares)', '5');
    await type('Purchase price per share (\$)', '200');
    await screenshot('add_asset_us');
    await submit();

    // Crypto: 0.05 BTC at $80,000
    await tap(inForm(find.text('Crypto')));
    await pickSymbol('BTC', 'BTC');
    await type('Quantity (coins)', '0.05');
    await type('Purchase price per coin (\$)', '80000');
    await submit();

    // Deposit: ₺100,000 at 45% a year, from today
    await tap(inForm(find.text('Deposit')));
    await type('Amount deposited (₺)', '100000');
    await type('Yearly interest rate (%)', '45');
    await screenshot('add_asset_deposit');
    await submit();

    // Forex: 1,000 GBP at ₺40
    await tap(inForm(find.text('Forex')));
    await tap(inForm(find.text('GBP')));
    await type('Amount (GBP)', '1000');
    await type('Purchase rate (₺ per 1 GBP)', '40');
    await screenshot('add_asset_forex');
    await submit();

    // 4. Home with prices, allocation chart and risk check.
    await tap(find.descendant(of: navBar, matching: find.text('Home')));
    final riskCard = find.byType(RiskCheckCard);
    await waitFor(riskCard);
    await waitFor(
      find.descendant(of: riskCard, matching: find.textContaining('Portfolio ')),
      seconds: 60, // one year of prices for every asset
    );
    await screenshot('home_top');
    await tap(find.text('1D'));
    await screenshot('home_1d');
    await tap(find.text('1W'));
    await screenshot('home_1w');
    await tap(find.text('All'));
    final homeList = find
        .descendant(of: find.byType(DashboardScreen), matching: find.byType(ListView))
        .first;
    await tester.drag(homeList, const Offset(0, -500));
    await beat();
    await screenshot('home_assets');
    await tester.drag(homeList, const Offset(0, 500));
    await beat();

    // 5. Risk comparison.
    await tap(riskCard);
    await waitFor(find.byType(RiskComparisonScreen));
    await screenshot('risk_comparison');
    await tap(find.byTooltip('Back'));

    // 6. Profile and retake.
    await tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await waitFor(find.byType(ProfileScreen));
    await screenshot('profile');

    // 7. Settings: name and age.
    await tap(find.text('Settings'));
    await waitFor(find.byType(SettingsScreen));
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bilal');
    await tester.enterText(find.widgetWithText(TextFormField, 'Age'), '27');
    await beat();
    await screenshot('settings');
    await tap(find.text('Save'));
    await waitFor(find.byType(ProfileScreen));
    expect(find.text('Bilal'), findsOneWidget);
    expect(find.textContaining('Age 27'), findsOneWidget);

    // The greeting on Home uses the name.
    await tap(find.descendant(of: navBar, matching: find.text('Home')));
    await waitFor(find.textContaining(', Bilal'));
    await screenshot('home_greeting');
    await tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await waitFor(find.byType(ProfileScreen));

    // 8. Retake: the age answer (27 -> "Under 30") is already chosen.
    await tap(find.text('Retake Risk Test'));
    await waitFor(find.textContaining('Question 1 of'));
    await screenshot('retake');
    await tap(find.byIcon(Icons.close));
    await waitFor(find.byType(ProfileScreen));
    await beat();
  });
}
