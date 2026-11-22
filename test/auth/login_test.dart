import 'package:aquatrack/auth/login.dart';
import 'package:aquatrack/auth/signup.dart';
import 'package:aquatrack/widgets/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Builder(
    builder: (context) =>
        MaterialApp(theme: MyTheme.lightTheme(context), home: page),
  ));
}

void main() {
  // Validation runs before any Firebase call, so these need no backend.
  testWidgets('log in checks the email and password first', (tester) async {
    await pump(tester, const LoginPage());

    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Please enter a valid email'), findsOneWidget);
  });

  testWidgets('the password can be shown and hidden', (tester) async {
    await pump(tester, const LoginPage());
    EditableText password() =>
        tester.widget<EditableText>(find.byType(EditableText).at(1));

    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(password().obscureText, isFalse);
  });

  testWidgets('sign up asks for a stronger password', (tester) async {
    await pump(tester, const SignupPage());
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Riya');
    await tester.enterText(fields.at(1), 'riya@example.com');
    await tester.enterText(fields.at(2), 'short');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });
}
