import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/settings_view_model.dart';

/// The user's own details: name (for the greeting) and age (for the risk
/// test). Opened from Profile.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsViewModel>();
    final auth = context.read<AuthViewModel>();
    // Start from what is saved, or the account's name.
    _nameController = TextEditingController(
      text: settings.name ?? auth.name ?? '',
    );
    _ageController = TextEditingController(
      text: settings.age?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();

    await context.read<SettingsViewModel>().save(
      name: name,
      age: ageText.isEmpty ? null : int.parse(ageText),
    );
    if (!mounted) return;
    // Keep the account's name the same as the one used in the app.
    await context.read<AuthViewModel>().updateName(name);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Settings saved')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final quiet = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  helperText: 'Used in the greeting on Home',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  helperText: 'Fills in the age question when you retake '
                      'the risk test',
                ),
                validator: validateAge,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 12),
              Text(
                'Saved on this phone only. Leave a field empty to remove it.',
                style: quiet,
              ),
              const SizedBox(height: 32),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
