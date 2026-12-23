import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../l10n/l10n.dart';
import '../viewmodels/auth_forms.dart';
import '../viewmodels/auth_view_model.dart';

/// First screen for a signed-out user: sign in or create an account with
/// e-mail and password, or continue with Google.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  /// Creating a new account instead of signing in to one.
  bool _creating = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode() {
    setState(() => _creating = !_creating);
    _formKey.currentState?.reset();
    context.read<AuthViewModel>().clearMessages();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<AuthViewModel>();
    if (_creating) {
      await vm.createAccount(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await vm.signInWithEmail(
        _emailController.text,
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final l = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final quiet = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );
    const gap = SizedBox(height: 12);

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              children: [
                const Icon(Icons.show_chart, size: 56, color: AppColors.gold),
                const SizedBox(height: 12),
                Text(
                  'Riskfolio',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _creating ? l.createYourAccount : l.tagline,
                  textAlign: TextAlign.center,
                  style: quiet,
                ),
                const SizedBox(height: 32),
                if (_creating) ...[
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(labelText: l.nameLabel),
                    validator: (value) => validateName(value, l),
                  ),
                  gap,
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(labelText: l.emailLabel),
                  validator: (value) => validateEmail(value, l),
                ),
                gap,
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  textInputAction: _creating
                      ? TextInputAction.next
                      : TextInputAction.done,
                  autofillHints: [
                    _creating
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  decoration: InputDecoration(
                    labelText: l.passwordLabel,
                    helperText: _creating
                        ? l.atLeastCharacters('$minPasswordLength')
                        : null,
                    suffixIcon: IconButton(
                      tooltip: _showPassword ? l.hidePassword : l.showPassword,
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  validator: (value) => validatePassword(value, l),
                  onFieldSubmitted: (_) {
                    if (!_creating) _submit();
                  },
                ),
                if (_creating) ...[
                  gap,
                  TextFormField(
                    controller: _confirmController,
                    obscureText: !_showPassword,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(labelText: l.repeatPassword),
                    validator: (value) => value != _passwordController.text
                        ? l.passwordsDoNotMatch
                        : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
                if (!_creating)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: vm.isBusy
                          ? null
                          : () => vm.sendPasswordReset(_emailController.text),
                      child: Text(l.forgotPassword),
                    ),
                  )
                else
                  gap,
                if (vm.hasError) ...[
                  Text(
                    vm.errorIn(l)!,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.loss,
                    ),
                  ),
                  gap,
                ],
                if (vm.hasNotice) ...[
                  Text(vm.noticeIn(l)!, textAlign: TextAlign.center, style: quiet),
                  gap,
                ],
                FilledButton(
                  onPressed: vm.isBusy ? null : _submit,
                  child: vm.isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_creating ? l.createAccountButton : l.signInButton),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: vm.isBusy ? null : _switchMode,
                  child: Text(
                    _creating ? l.haveAccount : l.newHere,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l.orDivider, style: quiet),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: vm.isBusy ? null : vm.signInWithGoogle,
                  icon: const Icon(Icons.login),
                  label: Text(l.continueWithGoogle),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: vm.isBusy ? null : vm.continueAsGuest,
                  icon: const Icon(Icons.person_outline),
                  label: Text(l.continueAsGuest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
