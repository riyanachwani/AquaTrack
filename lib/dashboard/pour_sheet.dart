import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';

/// What the user chose in the pour sheet.
class PourRequest {
  const PourRequest({required this.ml, required this.size});

  final int ml;

  /// The container that holds [ml], used for the drawing and the name.
  final DrinkSize size;
}

/// Opens a sheet for logging an amount that isn't on the shelf, starting
/// from [start] when one of the containers was long-pressed.
Future<PourRequest?> showPourSheet(BuildContext context, {DrinkSize? start}) {
  return showModalBottomSheet<PourRequest>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PourSheet(startMl: start?.ml ?? 300),
  );
}

class _PourSheet extends StatefulWidget {
  const _PourSheet({required this.startMl});

  final int startMl;

  @override
  State<_PourSheet> createState() => _PourSheetState();
}

class _PourSheetState extends State<_PourSheet> {
  static const minMl = 50.0;
  static const maxMl = 2000.0;

  late double _ml = widget.startMl.toDouble().clamp(minMl, maxMl);

  void _nudge(int by) =>
      setState(() => _ml = (_ml + by).clamp(minMl, maxMl).toDouble());

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final ml = _ml.round();
    final size = DrinkSize.closest(ml);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('POUR A CUSTOM AMOUNT',
                style:
                    text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 60,
                  height: 84,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: VesselGlyph(size.vessel,
                        width: size.vessel == Vessel.jug ? 60 : 50,
                        height: 76,
                        fill: (ml / size.ml).clamp(0.08, 1.0),
                        color: scheme.onSurface,
                        strokeWidth: 2),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text.rich(TextSpan(
                    text: '$ml',
                    style: text.displayLarge?.copyWith(fontSize: 80, height: 1),
                    children: [
                      TextSpan(text: ' ml', style: text.headlineSmall)
                    ],
                  )),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Less',
                  onPressed: () => _nudge(-10),
                  icon: const Icon(Icons.remove_rounded),
                ),
                Expanded(
                  child: Slider(
                    value: _ml,
                    min: minMl,
                    max: maxMl,
                    divisions: ((maxMl - minMl) / 10).round(),
                    onChanged: (v) => setState(() => _ml = v),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'More',
                  onPressed: () => _nudge(10),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Pour $ml ml',
              onPressed: () =>
                  Navigator.pop(context, PourRequest(ml: ml, size: size)),
            ),
          ],
        ),
      ),
    );
  }
}
