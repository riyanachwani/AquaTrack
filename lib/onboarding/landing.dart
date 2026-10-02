import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/material.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: BubbleBackdrop(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(40)),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppLogo(size: 40, onDark: true),
                      const Spacer(),
                      const Center(child: _HeroRing()),
                      const Spacer(),
                      Text('Discover the power of hydration',
                          style: text.displaySmall
                              ?.copyWith(color: Colors.white, fontSize: 34)),
                      const SizedBox(height: 12),
                      Text(
                        'A daily goal built from your body and routine, '
                        'one-tap logging and a week of progress at a glance.',
                        style: text.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'Get started',
                    icon: Icons.arrow_forward_rounded,
                    accent: true,
                    onPressed: () =>
                        Navigator.pushNamed(context, MyRoutes.signupRoute),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, MyRoutes.loginRoute),
                    child: Text.rich(TextSpan(
                      text: 'I already have an account  ',
                      style: text.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                      children: [
                        TextSpan(
                            text: 'Log in',
                            style: text.labelLarge
                                ?.copyWith(color: scheme.primary)),
                      ],
                    )),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sample progress ring that previews what the home screen tracks.
class _HeroRing extends StatelessWidget {
  const _HeroRing();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: 0.68,
              strokeWidth: 16,
              strokeCap: StrokeCap.round,
              color: AppColors.coral,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.water_drop_rounded,
                    color: Colors.white, size: 36),
                Text('68%',
                    style:
                        text.displaySmall?.copyWith(color: Colors.white)),
                Text('of today\'s goal',
                    style: text.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
