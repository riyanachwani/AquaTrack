import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:flutter/material.dart';

/// Lets a user request a password reset email.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _authService = AuthService();
  bool _sending = false;
  bool _sent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The login screen passes along whatever email was already typed.
    final email = ModalRoute.of(context)?.settings.arguments;
    if (email is String && _emailController.text.isEmpty) {
      _emailController.text = email;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await _authService.sendPasswordReset(_emailController.text);
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Forgot your password?', style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  _sent
                      ? 'If an account exists for ${_emailController.text.trim()}, '
                          'a reset link is on its way. Check your inbox and spam folder.'
                      : 'Enter the email you signed up with and we\'ll send you a link to choose a new password.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 24),
                if (!_sent)
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    onFieldSubmitted: (_) => _send(),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _sending
                      ? null
                      : _sent
                          ? () => Navigator.pop(context)
                          : _send,
                  child: Text(_sending
                      ? 'Sending...'
                      : _sent
                          ? 'Back to log in'
                          : 'Send reset link'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
