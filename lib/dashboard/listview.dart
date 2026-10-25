import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:flutter/material.dart';

/// Today's drinks as a list of tiles. It doesn't scroll by itself, so it
/// can sit inside the home screen's scroll view.
class ItemListView extends StatelessWidget {
  final List<Item> items;

  /// Called when a saved drink is swiped away. Drinks that are still
  /// being saved can't be removed yet.
  final ValueChanged<Item>? onDelete;

  const ItemListView({super.key, required this.items, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Icon(Icons.local_drink_outlined,
                size: 36, color: scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text('No drinks yet today', style: text.titleMedium),
            const SizedBox(height: 4),
            Text('Tap Add drink to log your first glass.',
                style: text.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: onDelete == null || item.id == null
                ? _DrinkTile(item: item)
                : Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => onDelete!(item),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('Remove',
                              style: text.labelLarge
                                  ?.copyWith(color: scheme.onErrorContainer)),
                          const SizedBox(width: 8),
                          Icon(Icons.delete_outline_rounded,
                              color: scheme.onErrorContainer),
                        ],
                      ),
                    ),
                    child: _DrinkTile(item: item),
                  ),
          ),
      ],
    );
  }
}

class _DrinkTile extends StatelessWidget {
  const _DrinkTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 20, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(item.image,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.water_drop_rounded, color: scheme.primary)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DrinkSize.labelFor(item.image), style: text.titleSmall),
                Text(item.time,
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Text('+${item.ml.round()} ml',
              style: text.titleMedium?.copyWith(color: scheme.primary)),
        ],
      ),
    );
  }
}
