import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/user_info/profile_setup.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/widgets/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../support/fake_hydration_repository.dart';

Future<void> pumpSetup(
    WidgetTester tester, FakeHydrationRepository repo) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Provider<HydrationRepository>.value(
    value: repo,
    child: Builder(
      builder: (context) => MaterialApp(
        theme: MyTheme.lightTheme(context),
        home: const ProfileSetupPage(),
        routes: {
          MyRoutes.dashboardRoute: (_) => const Text('Dashboard'),
        },
      ),
    ),
  ));
}

Future<void> fillPersonalInfo(WidgetTester tester,
    {String age = '24',
    String weight = '55',
    String height = '162',
    String exercise = '45'}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), age);
  await tester.enterText(fields.at(1), weight);
  await tester.enterText(fields.at(2), height);
  await tester.enterText(fields.at(3), exercise);
}

Future<void> tapContinue(WidgetTester tester) async {
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('step one will not continue until the fields are valid',
      (tester) async {
    final repo = FakeHydrationRepository();
    await pumpSetup(tester, repo);

    await tapContinue(tester);
    expect(find.text('Tell us about you'), findsOneWidget);
    expect(repo.updates, isEmpty);

    await fillPersonalInfo(tester, age: '2');
    await tapContinue(tester);
    expect(find.text('Tell us about you'), findsOneWidget);
    expect(repo.updates, isEmpty);
  });

  testWidgets('the whole setup saves each step and finishes on the dashboard',
      (tester) async {
    final repo = FakeHydrationRepository();
    await pumpSetup(tester, repo);

    await tester.tap(find.text('Male'));
    await fillPersonalInfo(tester, weight: '70', height: '180', exercise: '40');
    await tapContinue(tester);

    expect(find.text('Your daily rhythm'), findsOneWidget);
    expect(repo.updates['Gender'], 'Male');
    expect(repo.updates['Age'], 24);
    expect(repo.updates['Weight'], 70.0);
    // 70 kg x 30 = 2100, +300 tall, x1.2 for men, +300 for 40 min.
    expect(repo.updates['Recommended Water Intake'], 3180.0);

    await tapContinue(tester);
    expect(find.text('Set your daily goal'), findsOneWidget);
    expect(repo.updates['Wake-up Time'], '06:30');
    expect(repo.updates['Bedtime'], '22:00');
    expect(find.textContaining('3,180', findRichText: true), findsWidgets);

    await tester.tap(find.text('Start tracking'));
    await tester.pumpAndSettle();
    expect(repo.completedTarget, 3180.0);
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('a failed save keeps the user on the same step', (tester) async {
    final repo = FakeHydrationRepository(failWrites: true);
    await pumpSetup(tester, repo);

    await fillPersonalInfo(tester);
    await tapContinue(tester);

    expect(find.text('Tell us about you'), findsOneWidget);
    expect(find.textContaining("Couldn't save your details"), findsOneWidget);
  });

  testWidgets('back returns to the previous step', (tester) async {
    await pumpSetup(tester, FakeHydrationRepository());
    await fillPersonalInfo(tester);
    await tapContinue(tester);
    expect(find.text('2 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3'), findsOneWidget);
    // The answers are kept.
    expect(find.text('24'), findsOneWidget);
  });
}
