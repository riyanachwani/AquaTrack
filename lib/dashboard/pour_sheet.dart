import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';

/// What the user chose in the pour sheet.
class PourRequest {
  const PourRequest({required this.ml, required this.size, this.at});

  final int ml;

  /// When it was drunk, or `null` for now.
  final DateTime? at;

  /// The container that holds [ml], used for the drawing and the name.
  final DrinkSize size;
}

/// Opens a sheet for logging an amount that isn't on the shelf, starting
/// from [start] when one of the containers was long-pressed.
///
/// To change a drink already logged, pass its amount as [startMl] and its
/// time as [startAt].
Future<PourRequest?> showPourSheet(BuildContext context,
    {DrinkSize? start, int? startMl, DateTime? startAt}) {
  return showModalBottomSheet<PourRequest>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PourSheet(
      startMl: startMl ?? start?.ml ?? 300,
      startAt: startAt,
      editing: startMl != null,
    ),
  );
}

class _PourSheet extends StatefulWidget {
  const _PourSheet({required this.startMl, this.startAt, this.editing = false});

  final int startMl;
  final DateTime? startAt;
  final bool editing;

  @override
  State<_PourSheet> createState() => _PourSheetState();
}

class _PourSheetState extends State<_PourSheet> {
  static const minMl = 50.0;
  static const maxMl = 2000.0;

  late double _ml = widget.startMl.toDouble().clamp(minMl, maxMl);

  /// Minutes before now that the drink was had. 0 is now.
  int _minutesAgo = 0;

  /// A time picked from the clock, which wins over [_minutesAgo].
  late TimeOfDay? _picked =
      widget.startAt == null ? null : TimeOfDay.fromDateTime(widget.startAt!);

  static const _agoOptions = [0, 30, 60, 120];

  DateTime? get _at {
    final now = DateTime.now();
    final picked = _picked;
    if (picked != null) {
      return DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    }
    if (_minutesAgo == 0) return null;
    final at = now.subtract(Duration(minutes: _minutesAgo));
    // Never step back into yesterday from just after midnight.
    final midnight = DateTime(now.year, now.month, now.day);
    return at.isBefore(midnight) ? midnight : at;
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _picked ?? now,
      helpText: 'WHEN DID YOU DRINK IT?',
    );
    if (picked == null || !mounted) return;
    // Today only, and not later than now.
    final minutes = picked.hour * 60 + picked.minute;
    final nowMinutes = now.hour * 60 + now.minute;
    setState(() => _picked = minutes > nowMinutes ? now : picked);
  }

  String _agoLabel(int minutes) => minutes == 0
      ? 'Now'
      : minutes < 60
          ? '$minutes min ago'
          : '${minutes ~/ 60} h ago';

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
            Text(widget.editing ? 'CHANGE THIS DRINK' : 'POUR A CUSTOM AMOUNT',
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
            const SizedBox(height: 12),
            Text('WHEN',
                style:
                    text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _agoOptions)
                  ChoiceChip(
                    label: Text(_agoLabel(m)),
                    selected: _picked == null && _minutesAgo == m,
                    onSelected: (_) => setState(() {
                      _picked = null;
                      _minutesAgo = m;
                    }),
                  ),
                ChoiceChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(_picked == null
                      ? 'Pick a time'
                      : _picked!.format(context)),
                  selected: _picked != null,
                  onSelected: (_) => _pickTime(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: widget.editing ? 'Save $ml ml' : 'Pour $ml ml',
              onPressed: () => Navigator.pop(
                  context, PourRequest(ml: ml, size: size, at: _at)),
            ),
          ],
        ),
      ),
    );
  }
}
