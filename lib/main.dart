import 'package:aquatrack/auth/forgot_password.dart';
import 'package:aquatrack/auth/login.dart';
import 'package:aquatrack/auth/signup.dart';
import 'package:aquatrack/dashboard/dashboard.dart';
import 'package:aquatrack/dashboard/settings/pages/feedback.dart';
import 'package:aquatrack/dashboard/settings/pages/notifications.dart';
import 'package:aquatrack/dashboard/settings/pages/privacy_policy.dart';
import 'package:aquatrack/firebase_options.dart';
import 'package:aquatrack/onboarding/landing.dart';
import 'package:aquatrack/onboarding/splash_screen.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/user_info/profile_setup.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/widgets/themes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class ThemeModel extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;

  ThemeModel() {
    _loadTheme();
  }

  static const _key = 'themeMode';

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _mode = ThemeMode.values
          .firstWhere((m) => m.name == saved, orElse: () => ThemeMode.light);
    } else {
      // Older versions only stored whether dark mode was on.
      final isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _mode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    }
    notifyListeners();
  }

  /// Light, dark, or [ThemeMode.system] to follow the phone.
  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  void toggleTheme() =>
      setMode(_mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeModel()),
          Provider<HydrationRepository>(
              create: (_) => FirestoreHydrationRepository()),
        ],
        child: Consumer<ThemeModel>(builder: (context, themeModel, child) {
          return MaterialApp(
            theme: MyTheme.lightTheme(context), // Use custom light theme
            darkTheme: MyTheme.darkTheme(context), // Use custom dark theme

            themeMode: Provider.of<ThemeModel>(context).mode,
            debugShowCheckedModeBanner: false,
            initialRoute: MyRoutes.splashRoute,
            routes: {
              MyRoutes.splashRoute: (context) => const SplashScreen(),
              MyRoutes.landingRoute: (context) => const LandingPage(),
              MyRoutes.signupRoute: (context) => const SignupPage(),
              MyRoutes.loginRoute: (context) => const LoginPage(),
              MyRoutes.dashboardRoute: (context) => const DashboardPage(),
              MyRoutes.profileSetupRoute: (context) => const ProfileSetupPage(),
              MyRoutes.forgotPasswordRoute: (context) =>
                  const ForgotPasswordPage(),
              MyRoutes.notificationRoute: (context) => const NotificationPage(),
              MyRoutes.feedbackRoute: (context) => const FeedbackPage(),
              MyRoutes.privacypolicyRoute: (context) =>
                  const PrivacyPolicyPage(),
            },
          );
        }));
  }
}
