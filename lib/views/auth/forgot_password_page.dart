import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_scaffold.dart';

/// Offline reset: pick a new password for an account stored on this device.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthProvider>().clearError();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await auth.resetPassword(_email.text, _password.text);
    if (ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Password updated. You can log in now.')),
      );
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AuthScaffold(
      title: 'Reset password',
      subtitle: 'Enter your account email and choose a new password',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration('Email address'),
                validator: (v) =>
                    isValidEmail(v ?? '') ? null : 'Enter a valid email address',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: inputDecoration('New password'),
                validator: passwordRule,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                decoration: inputDecoration('Confirm new password'),
                validator: (v) => v == _password.text ? null : 'Passwords do not match',
              ),
              const SizedBox(height: 20),
              if (auth.error != null) ...[
                Text(auth.error!, style: const TextStyle(color: AppColors.danger)),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: auth.busy ? null : _submit,
                child: const Text('Update password'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
