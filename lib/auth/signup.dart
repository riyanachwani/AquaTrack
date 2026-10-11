import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:developer';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  bool _isPasswordVisible = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showAlertDialog(String message) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Couldn't sign up"),
              content: Text(
                message,
                style: TextStyle(fontSize: 16),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context), child: Text("OK"))
              ],
            ));
  }

  void moveToPersonalInfo(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _authService.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, MyRoutes.profileSetupRoute);
    } on AuthFailure catch (e) {
      _showAlertDialog(e.message);
    } catch (e) {
      log("Sign up failed: $e");
      _showAlertDialog("Couldn't create your account. Please try again.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) return; // Picker closed
      final complete = await _authService.isProfileComplete(user.uid);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context,
          complete ? MyRoutes.dashboardRoute : MyRoutes.profileSetupRoute);
    } on AuthFailure catch (e) {
      _showAlertDialog(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AuthShell(
      title: 'Create your account',
      subtitle: 'Two minutes of setup and you get a goal made for you.',
      showBack: Navigator.canPop(context),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              validator: Validators.name,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              validator: Validators.newPassword,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => moveToPersonalInfo(context),
              decoration: InputDecoration(
                labelText: 'Password',
                helperText: 'At least 8 characters, with a letter and a number',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _isPasswordVisible ? 'Hide password' : 'Show password',
                  icon: Icon(_isPasswordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Create account',
              accent: true,
              loading: _loading,
              onPressed: () => moveToPersonalInfo(context),
            ),
            const SizedBox(height: 24),
            const LabeledDivider('or'),
            const SizedBox(height: 24),
            GoogleButton(
              label: 'Sign up with Google',
              onPressed: _loading ? null : _signInWithGoogle,
            ),
            const SizedBox(height: 28),
            Center(
              child: Text.rich(
                TextSpan(
                  text: 'Already have an account? ',
                  style: text.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                  children: [
                    TextSpan(
                      text: 'Log in',
                      style:
                          text.labelLarge?.copyWith(color: scheme.primary),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Navigator.pushReplacementNamed(
                            context, MyRoutes.loginRoute),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
