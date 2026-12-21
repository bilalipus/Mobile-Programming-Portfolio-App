import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:riskfolio/app_theme.dart';
import 'package:riskfolio/viewmodels/auth_forms.dart';
import 'package:riskfolio/viewmodels/auth_view_model.dart';
import 'package:riskfolio/views/login_screen.dart';

void main() {
  group('form checks', () {
    test('e-mail', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('bilal'), isNotNull);
      expect(validateEmail('bilal@mail'), isNotNull);
      expect(validateEmail(' bilal@mail.com '), isNull);
    });

    test('password needs 6 characters', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword('12345'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });

    test('Firebase error codes get readable messages', () {
      expect(authErrorMessage('invalid-credential'), contains('incorrect'));
      expect(authErrorMessage('wrong-password'), contains('incorrect'));
      expect(authErrorMessage('email-already-in-use'), contains('Sign in'));
      expect(authErrorMessage('something-new'), contains('try again'));
    });
  });

  group('login screen', () {
    Future<void> pumpLogin(WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(null),
          child: MaterialApp(theme: AppTheme.dark, home: const LoginScreen()),
        ),
      );
    }

    testWidgets('empty sign-in shows what is missing', (tester) async {
      await pumpLogin(tester);
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      expect(find.text('Enter your e-mail'), findsOneWidget);
      expect(find.text('Enter a password'), findsOneWidget);
    });

    testWidgets('create account asks for a name and the password twice', (
      tester,
    ) async {
      await pumpLogin(tester);
      await tester.tap(find.text('New here? Create an account'));
      await tester.pump();

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bilal');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-mail'),
        'bilal@mail.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Repeat password'),
        'secret2',
      );
      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);

      await tester.ensureVisible(find.text('Already have an account? Sign in'));
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pump();
      expect(find.widgetWithText(TextFormField, 'Name'), findsNothing);
    });
  });
}
