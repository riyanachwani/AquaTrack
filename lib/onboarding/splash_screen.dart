import 'dart:developer';

import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _authService = AuthService();

  /// Firebase keeps the user signed in between launches, so the current
  /// Firebase user is the single source of truth for the session.
  Future<void> _checkLoginStatus() async {
    String route = MyRoutes.landingRoute;
    User? user;
    try {
      user = await FirebaseAuth.instance.authStateChanges().first;
      if (user != null) {
        final complete = await _authService.isProfileComplete(user.uid);
        log("Profile setup complete: $complete");
        route = complete ? MyRoutes.dashboardRoute : MyRoutes.profileSetupRoute;
      }
    } catch (e) {
      log("Couldn't check the session: $e");
      // Signed in but offline: the dashboard can still show cached data.
      if (user != null) route = MyRoutes.dashboardRoute;
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  // The water starts empty and rises while the session is checked.
  double _level = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _level = 0.46);
    });
    Future.delayed(const Duration(milliseconds: 1500), _checkLoginStatus);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.abyss,
      body: WaterScene(
        level: _level,
        colors: AppColors.waterDark,
        builder: (context, wet) {
          final color = wet ? AppColors.abyss : AppColors.foam;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wordmark(size: 34, color: color),
                const SizedBox(height: 14),
                Text('SIP BY SIP, EVERY DAY',
                    style: text.labelMedium
                        ?.copyWith(color: color.withValues(alpha: 0.75))),
              ],
            ),
          );
        },
      ),
    );
  }
}
