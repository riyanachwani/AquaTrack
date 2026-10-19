import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/utils/history_csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('writes one row per drink, oldest first', () {
    final csv = HistoryCsv.build([
      Item(
          time: '',
          image: 'assets/images/bottle.png',
          ml: 500,
          loggedAt: DateTime(2026, 12, 14, 15, 5)),
      Item(
          time: '',
          image: 'assets/images/glass1.png',
          ml: 250,
          loggedAt: DateTime(2026, 12, 13, 8, 30)),
      const Item(time: '', image: 'x', ml: 100),
    ]);
    expect(
        csv,
        'date,time,container,ml\n'
        '2026-12-13,08:30,Glass,250\n'
        '2026-12-14,15:05,Bottle,500\n');
  });

  test('an empty history is just the header', () {
    expect(HistoryCsv.build([]), 'date,time,container,ml\n');
  });
}
