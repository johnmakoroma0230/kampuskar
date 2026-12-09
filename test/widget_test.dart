import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampuskar/main.dart';
import 'package:kampuskar/state/app_state.dart';

void main() {
  testWidgets('Splash → onboarding → login flow', (tester) async {
    await tester.pumpWidget(KampusKarApp(state: AppState()));
    expect(find.text('Safe, fair rides for campus life'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Verified campus drivers'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login form shows validation errors when empty', (tester) async {
    await tester.pumpWidget(KampusKarApp(state: AppState()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final loginButton = find.widgetWithText(FilledButton, 'Log in');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
