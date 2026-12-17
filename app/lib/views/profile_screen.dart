import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/risk_view_model.dart';

/// Profile tab: the user's account, risk level, retake test and sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final risk = context.watch<RiskViewModel>();
    final textTheme = Theme.of(context).textTheme;
    final quiet = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account details only exist once sign-in is set up.
          if (auth.isSignedIn) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: const Icon(Icons.person, color: AppColors.gold),
                title: Text(auth.displayName, style: textTheme.titleMedium),
                subtitle: auth.email == null
                    ? null
                    : Text(auth.email!, style: quiet),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Risk Level', style: quiet),
                  const SizedBox(height: 8),
                  Text(
                    risk.hasProfile
                        ? '${risk.profile!.riskScore} / 7'
                        : 'Not set',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: risk.startRetake,
                    child: const Text('Retake Risk Test'),
                  ),
                ],
              ),
            ),
          ),
          if (auth.isAvailable && auth.isSignedIn) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: auth.signOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Sign Out'),
            ),
          ],
        ],
      ),
    );
  }
}
