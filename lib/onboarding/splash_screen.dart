import 'dart:developer';

import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/utils/routes.dart';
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

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 1500), () {
      _checkLoginStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          child: Image.asset(
            'assets/images/transparentapplogo.png',
            alignment: Alignment.center,
          ),
        ),
      ),
    );
  }
}
