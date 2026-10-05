import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordVisible = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showAlertDialog(String message) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Couldn't log in"),
              content: Text(message, style: TextStyle(fontSize: 16)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK"))
              ],
            ));
  }

  void moveToPersonalInfo(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await _authService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final complete = await _authService.isProfileComplete(user.uid);
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context,
          complete ? MyRoutes.dashboardRoute : MyRoutes.profileSetupRoute);
    } on AuthFailure catch (e) {
      _showAlertDialog(e.message);
    } catch (e) {
      _showAlertDialog("Couldn't sign in. Please try again.");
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
      title: 'Welcome back',
      subtitle: 'Log in to pick up your streak where you left it.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              validator: Validators.loginPassword,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => moveToPersonalInfo(context),
              decoration: InputDecoration(
                labelText: 'Password',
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  MyRoutes.forgotPasswordRoute,
                  arguments: _emailController.text.trim(),
                ),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Log in',
              loading: _loading,
              onPressed: () => moveToPersonalInfo(context),
            ),
            const SizedBox(height: 24),
            const LabeledDivider('or'),
            const SizedBox(height: 24),
            GoogleButton(onPressed: _loading ? null : _signInWithGoogle),
            const SizedBox(height: 28),
            Center(
              child: Text.rich(
                TextSpan(
                  text: "New to AquaTrack? ",
                  style: text.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                  children: [
                    TextSpan(
                      text: 'Create an account',
                      style:
                          text.labelLarge?.copyWith(color: scheme.primary),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Navigator.pushReplacementNamed(
                            context, MyRoutes.signupRoute),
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
