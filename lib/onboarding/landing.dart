import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';

/// The first screen a new user sees: the whole page is a measuring glass
/// a little over half full, with the pitch above the water and the two
/// ways in floating on it.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const _level = 0.4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.foam : AppColors.ink;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          WaterScene(
            level: _level,
            amplitude: 12,
            builder: (context, wet) {
              final color = wet ? AppColors.foam : ink;
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(52, 18, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wordmark(size: 20, color: color),
                      const Spacer(flex: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text('EVERY\nMILLILITRE\nCOUNTS.',
                            style: text.displayLarge?.copyWith(
                                fontSize: 84, height: 0.9, color: color)),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'A daily goal worked out from your body and your '
                        'routine. Tap a glass, a bottle or a jug to log it, '
                        'and watch the level rise.',
                        style: text.bodyLarge
                            ?.copyWith(color: color.withValues(alpha: 0.8)),
                      ),
                      const Spacer(flex: 5),
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 40,
            child: SafeArea(
              child: GraduationScale(
                topMl: 3000,
                majorMl: 1000,
                minorMl: 250,
                drawGoal: false,
                color: ink.withValues(alpha: 0.45),
                label: (ml) => '${(ml / 1000).round()}L',
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Theme(
                      data: Theme.of(context).copyWith(
                        filledButtonTheme: FilledButtonThemeData(
                          style: Theme.of(context)
                              .filledButtonTheme
                              .style
                              ?.copyWith(
                                backgroundColor: const WidgetStatePropertyAll(
                                    AppColors.foam),
                                foregroundColor:
                                    const WidgetStatePropertyAll(AppColors.ink),
                              ),
                        ),
                      ),
                      child: PrimaryButton(
                        label: 'Get started',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () =>
                            Navigator.pushNamed(context, MyRoutes.signupRoute),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.foam,
                        side:
                            const BorderSide(color: AppColors.foam, width: 1.5),
                      ),
                      onPressed: () =>
                          Navigator.pushNamed(context, MyRoutes.loginRoute),
                      child: const Text('I already have an account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
