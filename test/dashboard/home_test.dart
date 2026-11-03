import 'package:aquatrack/dashboard/home.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/widgets/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hydration_repository.dart';

Future<void> pumpHome(WidgetTester tester, FakeHydrationRepository repo) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Provider<HydrationRepository>.value(
    value: repo,
    child: Builder(
      builder: (context) => MaterialApp(
        theme: MyTheme.lightTheme(context),
        home: const Scaffold(body: HomePage()),
      ),
    ),
  ));
  // Let the profile and drinks load; the wave keeps animating, so pump a
  // fixed time rather than pumpAndSettle.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Scrolls past the glass and the shelf to today's log.
Future<void> showLog(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Taps a container on the shelf, by its name.
Future<void> pour(WidgetTester tester, String label) async {
  await tester.tap(find.text(label.toUpperCase()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the greeting and progress from today\'s drinks',
      (tester) async {
    final repo = FakeHydrationRepository(today: [
      Item(
          id: 'a',
          time: '9:00 AM',
          image: 'assets/images/bottle.png',
          ml: 500,
          loggedAt: DateTime.now()),
      Item(
          id: 'b',
          time: '8:00 AM',
          image: 'assets/images/glass1.png',
          ml: 500,
          loggedAt: DateTime.now()),
    ]);
    await pumpHome(tester, repo);

    // Text under the water is drawn twice: once above it, once under it.
    expect(find.textContaining('Riya'), findsWidgets);
    expect(find.text('1,000'), findsWidgets);
    expect(find.textContaining('50%'), findsWidgets);
    expect(find.textContaining('1,000 ml to go'), findsWidgets);
    await showLog(tester);
    expect(find.text('Bottle'), findsOneWidget);
  });

  testWidgets('shows an empty state with no drinks', (tester) async {
    await pumpHome(tester, FakeHydrationRepository());
    expect(find.textContaining('0%'), findsWidgets);
    await showLog(tester);
    expect(find.text('No drinks yet today'), findsOneWidget);
  });

  testWidgets('tapping a container on the shelf logs it', (tester) async {
    final repo = FakeHydrationRepository();
    await pumpHome(tester, repo);

    await pour(tester, 'Glass');

    expect(repo.today, hasLength(1));
    expect(repo.today.single.ml, 250);
    expect(find.textContaining('1,750 ml to go'), findsWidgets);
    await showLog(tester);
    expect(find.text('Glass'), findsOneWidget);
  });

  testWidgets('a failed save takes the drink back off the list',
      (tester) async {
    final repo = FakeHydrationRepository(failWrites: true);
    await pumpHome(tester, repo);

    await pour(tester, 'Bottle');

    expect(find.textContaining("Couldn't save that drink"), findsOneWidget);
    await showLog(tester);
    expect(find.text('No drinks yet today'), findsOneWidget);
  });

  testWidgets('swiping a drink away deletes it', (tester) async {
    final repo = FakeHydrationRepository(today: [
      Item(
          id: 'a',
          time: '9:00 AM',
          image: 'assets/images/bottle.png',
          ml: 500,
          loggedAt: DateTime.now()),
    ]);
    await pumpHome(tester, repo);
    await showLog(tester);

    await tester.drag(find.text('Bottle'), const Offset(-600, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.today, isEmpty);
    expect(find.text('Removed 500 ml'), findsOneWidget);
    expect(find.text('No drinks yet today'), findsOneWidget);
  });

  testWidgets('a custom amount can be poured from the sheet', (tester) async {
    final repo = FakeHydrationRepository();
    await pumpHome(tester, repo);

    await tester.tap(find.text('Other amount'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('More'));
      await tester.pump();
    }
    await tester.tap(find.text('Pour 330 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.today.single.ml, 330);
    expect(find.textContaining('1,670 ml to go'), findsWidgets);
  });

  testWidgets('a drink can be logged for earlier in the day', (tester) async {
    final repo = FakeHydrationRepository();
    await pumpHome(tester, repo);

    await tester.tap(find.text('Other amount'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('30 min ago'));
    await tester.pump();
    await tester.tap(find.text('Pour 300 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final at = repo.today.single.loggedAt!;
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final expected = now.subtract(const Duration(minutes: 30));
    expect(
        at
            .difference(expected.isBefore(midnight) ? midnight : expected)
            .inMinutes
            .abs(),
        lessThan(2));
  });

  testWidgets('crossing the goal is celebrated once', (tester) async {
    final repo = FakeHydrationRepository(today: [
      Item(
          id: 'a',
          time: '9:00 AM',
          image: 'assets/images/water-bottle.png',
          ml: 1900,
          loggedAt: DateTime.now()),
    ]);
    await pumpHome(tester, repo);

    await pour(tester, 'Sip');
    expect(find.textContaining('Goal reached. 2,000 ml today'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(HomePage)))
        .removeCurrentSnackBar();
    await tester.pump();
    await pour(tester, 'Sip');
    expect(find.textContaining('well done'), findsNothing);
  });

  testWidgets('tapping a drink in the log changes its amount', (tester) async {
    final repo = FakeHydrationRepository(today: [
      Item(
          id: 'a',
          time: '9:00 AM',
          image: 'assets/images/bottle.png',
          ml: 500,
          loggedAt: DateTime.now()),
    ]);
    await pumpHome(tester, repo);
    await showLog(tester);

    await tester.tap(find.text('Bottle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('CHANGE THIS DRINK'), findsOneWidget);
    await tester.tap(find.byTooltip('Less'));
    await tester.pump();
    await tester.tap(find.text('Save 490 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.today.single.ml, 490);
    expect(repo.today.single.id, isNot('a'));
  });
}
