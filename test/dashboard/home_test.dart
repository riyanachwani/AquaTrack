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

    expect(find.textContaining('Riya'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1,000 ml to go'), findsOneWidget);
    expect(find.text('Bottle'), findsOneWidget);
  });

  testWidgets('shows an empty state with no drinks', (tester) async {
    await pumpHome(tester, FakeHydrationRepository());
    expect(find.text('No drinks yet today'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('adding a drink from the sheet saves it and updates the total',
      (tester) async {
    final repo = FakeHydrationRepository();
    await pumpHome(tester, repo);

    await tester.tap(find.text('Add drink'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('250 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.today, hasLength(1));
    expect(repo.today.single.ml, 250);
    expect(find.text('1,750 ml to go'), findsOneWidget);
    expect(find.text('Glass'), findsWidgets);
  });

  testWidgets('a failed save takes the drink back off the list',
      (tester) async {
    final repo = FakeHydrationRepository(failWrites: true);
    await pumpHome(tester, repo);

    await tester.tap(find.text('Add drink'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('500 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('No drinks yet today'), findsOneWidget);
    expect(find.textContaining("Couldn't save that drink"), findsOneWidget);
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

    await tester.drag(find.text('Bottle'), const Offset(-600, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.today, isEmpty);
    expect(find.text('Removed 500 ml'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });
}
