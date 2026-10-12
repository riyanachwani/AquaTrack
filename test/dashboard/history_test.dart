import 'package:aquatrack/dashboard/history.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/widgets/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../support/fake_hydration_repository.dart';

Item drink(DateTime at, double ml, String image) =>
    Item(id: '$at', time: '', image: image, ml: ml, loggedAt: at);

Future<void> pumpHistory(
    WidgetTester tester, FakeHydrationRepository repo) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Provider<HydrationRepository>.value(
    value: repo,
    child: Builder(
      builder: (context) => MaterialApp(
        theme: MyTheme.lightTheme(context),
        home: const Scaffold(body: HistoryPage()),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 0, 30);
  final yesterday = today.subtract(const Duration(days: 1));

  testWidgets('counts the days at goal and the drinks of the week',
      (tester) async {
    await pumpHistory(
        tester,
        FakeHydrationRepository(recent: [
          drink(yesterday.add(const Duration(hours: 9)), 2000,
              'assets/images/large.png'),
          drink(today, 250, 'assets/images/glass1.png'),
        ]));

    expect(find.text('1'), findsWidgets); // days at goal
    expect(find.text('2'), findsWidgets); // drinks logged
    expect(find.text('2.0'), findsOneWidget);
  });

  testWidgets('tapping a day lists its drinks', (tester) async {
    await pumpHistory(
        tester,
        FakeHydrationRepository(recent: [
          drink(yesterday.add(const Duration(hours: 9)), 1500,
              'assets/images/water-bottle.png'),
          drink(yesterday.add(const Duration(hours: 13)), 250,
              'assets/images/glass1.png'),
        ]));

    await tester.tap(find.text('1.8'));
    await tester.pumpAndSettle();

    expect(find.text('Big bottle'), findsOneWidget);
    expect(find.text('Glass'), findsOneWidget);
    expect(find.text('250 ml short of the goal.'), findsOneWidget);
  });
}
