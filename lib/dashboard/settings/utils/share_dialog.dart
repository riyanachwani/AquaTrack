import 'dart:developer';

import 'package:aquatrack/widgets/brand.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareDialog extends StatelessWidget {
  const ShareDialog({super.key});

  static const message =
      'I track my water with AquaTrack. It works out a daily goal for you '
      'and reminds you when to drink. Give it a try!';

  Future<void> _share(BuildContext context) async {
    // Grab what we need before the await, so nothing touches a context
    // that may be gone by the time the share sheet closes.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Share.share(message);
      navigator.pop();
    } catch (e) {
      log('Error sharing: $e');
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
            content: Text("Couldn't open sharing. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (v, w, h) in const [
                  (Vessel.glass, 22.0, 30.0),
                  (Vessel.bottle, 20.0, 42.0),
                  (Vessel.jug, 38.0, 46.0),
                ]) ...[
                  VesselGlyph(v,
                      width: w,
                      height: h,
                      fill: 0.65,
                      strokeWidth: 1.8,
                      color: scheme.onSurface),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 18),
            Text('PASS IT ON', style: text.headlineMedium),
            const SizedBox(height: 6),
            Text('Know someone who forgets to drink water? Send them the app.',
                style:
                    text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Share',
              icon: Icons.ios_share_rounded,
              onPressed: () => _share(context),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}
