import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Today's drinks as a timeline running down the page, newest at the top.
/// Each drink shows its time, its container and the running total after
/// it. It doesn't scroll by itself, so it can sit inside the home screen's
/// scroll view.
class ItemListView extends StatelessWidget {
  final List<Item> items;

  /// Called when a saved drink is swiped away. Drinks that are still
  /// being saved can't be removed yet.
  final ValueChanged<Item>? onDelete;

  /// Called when a drink is tapped, to change its amount or time.
  final ValueChanged<Item>? onEdit;

  const ItemListView(
      {super.key, required this.items, this.onDelete, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              child: Center(
                child: VesselGlyph(Vessel.glass,
                    width: 30,
                    height: 40,
                    fill: 0,
                    color: scheme.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No drinks yet today', style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text('Tap a container above to log your first one.',
                      style: text.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    // Running total after each drink. Items are newest first, so add up
    // from the oldest.
    final totals = List<double>.filled(items.length, 0);
    var sum = 0.0;
    for (var i = items.length - 1; i >= 0; i--) {
      sum += items[i].ml;
      totals[i] = sum;
    }
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _row(context, items[i], totals[i],
              first: i == 0, last: i == items.length - 1),
      ],
    );
  }

  Widget _row(BuildContext context, Item item, double total,
      {required bool first, required bool last}) {
    Widget tile = _TimelineEntry(
        item: item, runningTotal: total, first: first, last: last);
    if (onEdit != null && item.id != null) {
      tile = InkWell(onTap: () => onEdit!(item), child: tile);
    }
    if (onDelete == null || item.id == null) return tile;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete!(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: scheme.errorContainer,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('REMOVE',
                style:
                    text.labelLarge?.copyWith(color: scheme.onErrorContainer)),
            const SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
          ],
        ),
      ),
      child: tile,
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.item,
    required this.runningTotal,
    required this.first,
    required this.last,
  });

  final Item item;
  final double runningTotal;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final parts = item.time.split(' ');
    final clock = parts.first;
    final suffix = parts.length > 1 ? parts[1] : '';
    final ml = NumberFormat.decimalPattern();
    return ColoredBox(
      color: scheme.surface,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 56,
              child: Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(clock, style: text.titleLarge?.copyWith(height: 1)),
                    Text(suffix,
                        style: text.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 56,
              child: CustomPaint(
                painter: _LinePainter(
                  color: scheme.outline,
                  first: first,
                  last: last,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 40,
                      height: 44,
                      color: scheme.surface,
                      alignment: Alignment.center,
                      child: VesselGlyph(DrinkSize.vesselFor(item.image),
                          width: 22,
                          height: 30,
                          fill: 0.7,
                          color: scheme.onSurface,
                          strokeWidth: 1.6),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 8, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(DrinkSize.labelFor(item.image),
                              style: text.titleMedium),
                          Text(
                              '${ml.format(runningTotal.round())} ml '
                              'by then',
                              style: text.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Text('+${item.ml.round()}',
                        style: text.headlineSmall
                            ?.copyWith(color: scheme.primary, height: 1)),
                    Padding(
                      padding: const EdgeInsets.only(left: 3, top: 9),
                      child: Text('ML',
                          style:
                              text.labelSmall?.copyWith(color: scheme.primary)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The line that joins the drinks, from the first to the last.
class _LinePainter extends CustomPainter {
  _LinePainter({required this.color, required this.first, required this.last});

  final Color color;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final x = size.width / 2;
    final top = first ? 34.0 : 0.0;
    final bottom = last ? 34.0 : size.height;
    if (bottom > top) {
      canvas.drawLine(Offset(x, top), Offset(x, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.color != color || old.first != first || old.last != last;
}
