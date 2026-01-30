import 'dart:math' as math;

import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';

/// The AquaTrack mark: a filled drop, followed by the condensed
/// AQUATRACK wordmark when [showName] is true.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 44,
    this.showName = true,
    this.onDark = false,
  });

  final double size;
  final bool showName;

  /// Draw in foam instead of ink, for use on deep water.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color =
        onDark ? AppColors.foam : Theme.of(context).colorScheme.onSurface;
    if (showName) return Wordmark(size: size * 0.5, color: color);
    return VesselGlyph(Vessel.drop,
        width: size * 0.72,
        height: size,
        fill: 1,
        color: color,
        waterColor: AppColors.turquoise,
        strokeWidth: size * 0.05);
  }
}

/// Deep water, darkening towards the bottom, with a faint depth scale
/// down the right edge. Used behind the splash, the setup header and the
/// sign-in header.
class DeepWater extends StatelessWidget {
  const DeepWater({super.key, required this.child, this.scale = true});

  final Widget child;

  /// Draw the depth ticks down the right edge.
  final bool scale;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lagoon, AppColors.lagoonDeep, AppColors.abyss],
          stops: [0, 0.55, 1],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: CustomPaint(
        painter: scale ? _DepthTicks() : null,
        child: child,
      ),
    );
  }
}

class _DepthTicks extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.foam.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    const gap = 14.0;
    for (var i = 1; i * gap < size.height; i++) {
      final long = i % 5 == 0;
      final y = i * gap;
      canvas.drawLine(Offset(size.width - (long ? 22 : 11), y),
          Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Clips a box so its bottom edge is a still wave, like the surface of
/// the water seen from below.
class WaveEdgeClipper extends CustomClipper<Path> {
  const WaveEdgeClipper({this.depth = 18, this.waves = 1.6});

  final double depth;
  final double waves;

  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - depth);
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final y = size.height -
          depth +
          math.sin(i / steps * waves * 2 * math.pi + 0.6) * depth * 0.5 +
          depth * 0.5;
      path.lineTo(x, y);
    }
    return path
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant WaveEdgeClipper oldClipper) =>
      oldClipper.depth != depth || oldClipper.waves != waves;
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

  /// Turquoise water instead of ink, for the one action a screen is for.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = accent
        ? FilledButton.styleFrom(
            backgroundColor: AppColors.turquoise,
            foregroundColor: AppColors.ink)
        : null;
    final fg = accent ? AppColors.ink : scheme.onSecondary;
    return FilledButton(
      style: style,
      onPressed: loading ? null : onPressed,
      child: loading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(label,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 10),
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
          Image.asset('assets/images/google.png', width: 20, height: 20),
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

/// A hairline with a small capitalised label in the middle, e.g. "OR".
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
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label.toUpperCase(),
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Layout shared by log in, sign up and password reset: a band of deep
/// water across the top that ends in a wave, with the title on it, and
/// the form on the page below.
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
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ClipPath(
              clipper: const WaveEdgeClipper(depth: 26),
              child: DeepWater(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 40, 56),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              if (showBack)
                                IconButton(
                                  tooltip: 'Back',
                                  color: AppColors.foam,
                                  onPressed: () => Navigator.maybePop(context),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                )
                              else
                                const AppLogo(size: 40, onDark: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(title.toUpperCase(),
                            style: text.displaySmall?.copyWith(
                                color: AppColors.foam, height: 0.95)),
                        const SizedBox(height: 10),
                        Text(subtitle,
                            style: text.bodyLarge?.copyWith(
                                color: AppColors.foam.withValues(alpha: 0.78))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: SafeArea(top: false, child: child),
            ),
          ),
        ],
      ),
    );
  }
}
