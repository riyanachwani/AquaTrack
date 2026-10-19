import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:intl/intl.dart';

/// Turns logged drinks into a CSV file a spreadsheet can open: one row per
/// drink, oldest first, with the date, time, container and amount.
class HistoryCsv {
  static const header = 'date,time,container,ml';

  static String build(Iterable<Item> items) {
    final dated = items.where((i) => i.loggedAt != null).toList()
      ..sort((a, b) => a.loggedAt!.compareTo(b.loggedAt!));
    final date = DateFormat('yyyy-MM-dd');
    final time = DateFormat('HH:mm');
    final rows = [
      header,
      for (final item in dated)
        [
          date.format(item.loggedAt!),
          time.format(item.loggedAt!),
          _cell(DrinkSize.labelFor(item.image)),
          item.ml.round().toString(),
        ].join(','),
    ];
    return '${rows.join('\n')}\n';
  }

  /// Quotes a value when it holds a comma, quote or line break.
  static String _cell(String value) {
    if (!value.contains(RegExp(r'[",\n]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
