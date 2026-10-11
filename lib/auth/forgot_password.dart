import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:aquatrack/widgets/brand.dart';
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
    final scheme = Theme.of(context).colorScheme;
    return AuthShell(
      title: 'Reset your password',
      subtitle: 'We\'ll email you a link to choose a new one.',
      showBack: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_sent)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.mark_email_read_outlined,
                        color: scheme.tertiary, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'If an account exists for ${_emailController.text.trim()}, '
                        'a reset link is on its way. Check your inbox and spam folder.',
                        style: text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )
            else
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
                onFieldSubmitted: (_) => _send(),
              ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: _sent ? 'Back to log in' : 'Send reset link',
              loading: _sending,
              onPressed: _sent ? () => Navigator.pop(context) : _send,
            ),
          ],
        ),
      ),
    );
  }
}
