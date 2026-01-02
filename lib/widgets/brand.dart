import 'dart:math' as math;

import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';

/// The AquaTrack mark: a water drop in a rounded iris tile, with the
/// wordmark beside it when [showName] is true.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 44,
    this.showName = true,
    this.onDark = false,
  });

  final double size;
  final bool showName;

  /// Use white text and a frosted tile when drawn on the iris gradient.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: onDark
            ? null
            : const LinearGradient(
                colors: AppColors.waterLight,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
        color: onDark ? Colors.white.withValues(alpha: 0.18) : null,
        border: onDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.35))
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.water_drop_rounded, color: Colors.white, size: size * 0.6),
          Positioned(
            right: size * 0.16,
            top: size * 0.16,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: const BoxDecoration(
                  color: AppColors.sun, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
    if (!showName) return tile;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        SizedBox(width: size * 0.28),
        Text(
          'AquaTrack',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: size * 0.56,
                color: onDark ? Colors.white : scheme.onSurface,
              ),
        ),
      ],
    );
  }
}

/// Iris gradient with soft floating bubbles, used behind the splash,
/// landing and auth headers.
class BubbleBackdrop extends StatelessWidget {
  const BubbleBackdrop({super.key, required this.child, this.borderRadius});

  final Widget child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.lagoon, AppColors.lagoonDeep],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: CustomPaint(painter: _BubblePainter(), child: child),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  // (x, y, radius) as fractions of the shortest side, fixed so the
  // backdrop looks the same on every frame.
  static const _bubbles = [
    (0.86, 0.10, 0.30, 0.10),
    (0.08, 0.62, 0.22, 0.08),
    (0.70, 0.78, 0.12, 0.12),
    (0.30, 0.18, 0.06, 0.16),
    (0.95, 0.52, 0.05, 0.18),
    (0.18, 0.92, 0.04, 0.20),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width, size.height);
    for (final (x, y, r, alpha) in _bubbles) {
      final paint = Paint()..color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(
          Offset(x * size.width, y * size.height), r * unit * 1.4, paint);
    }
    final coral = Paint()..color = AppColors.sun.withValues(alpha: 0.85);
    canvas.drawCircle(
        Offset(size.width * 0.14, size.height * 0.24), unit * 0.035, coral);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-width call to action that shows a spinner while [loading].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.accent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  /// Coral instead of iris, for the main action on a screen.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = accent ? scheme.onSecondary : scheme.onPrimary;
    return FilledButton(
      style: accent
          ? FilledButton.styleFrom(
              backgroundColor: scheme.secondary, foregroundColor: fg)
          : null,
      onPressed: loading ? null : onPressed,
      child: loading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: scheme.primary),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, size: 20),
                ],
              ],
            ),
    );
  }
}

/// Outlined "Continue with Google" button.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.label});

  final VoidCallback? onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/google.png', width: 22, height: 22),
          const SizedBox(width: 12),
          Flexible(
            child: Text(label ?? 'Continue with Google',
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// A thin line with a label in the middle, e.g. "or".
class LabeledDivider extends StatelessWidget {
  const LabeledDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Layout shared by log in, sign up and password reset: an iris header
/// with the logo and a title, and the form on a rounded sheet below it.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBack = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.lagoonDeep,
      body: BubbleBackdrop(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            if (showBack)
                              IconButton.filledTonal(
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(Icons.arrow_back_rounded),
                              )
                            else
                              const AppLogo(size: 40, onDark: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      Text(title,
                          style: text.headlineLarge
                              ?.copyWith(color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(subtitle,
                          style: text.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82))),
                    ],
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(36)),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: SafeArea(top: false, child: child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
