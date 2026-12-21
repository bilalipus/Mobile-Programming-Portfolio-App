import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/risk_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'settings_screen.dart';

/// Profile tab: who the user is, their risk level (retake the test),
/// Settings and sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final risk = context.watch<RiskViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final name = settings.name ?? (auth.isSignedIn ? auth.displayName : null);
    final details = [
      if (settings.age != null) 'Age ${settings.age}',
      if (auth.email != null) auth.email!,
    ].join(' · ');
    final textTheme = Theme.of(context).textTheme;
    final quiet = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Who the user is: from Settings, or from the account.
          if (name != null || details.isNotEmpty) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: const Icon(Icons.person, color: AppColors.gold),
                title: Text(name ?? 'Investor', style: textTheme.titleMedium),
                subtitle: details.isEmpty ? null : Text(details, style: quiet),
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
                    onPressed: () => risk.startRetake(age: settings.age),
                    child: const Text('Retake Risk Test'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              subtitle: Text('Name and age', style: quiet),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ),
          if (auth.isAvailable && auth.isSignedIn) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () async {
                await settings.clear(); // next user starts fresh
                await auth.signOut();
              },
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
