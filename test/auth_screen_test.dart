import 'package:chess_puzzle_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Signing in now lives behind the menu button rather than in the header.
Future<void> openSignIn(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('menu-drawer')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('login')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guest can open login and switch to registration',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await openSignIn(tester);

    expect(find.text('Giriş yap'), findsWidgets);
    expect(find.byKey(const ValueKey('email-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('password-field')), findsOneWidget);
    final input = tester.widget<TextField>(find.descendant(
        of: find.byKey(const ValueKey('email-field')),
        matching: find.byType(TextField)));
    // The fields are dark wood, so what is typed into them has to be light.
    expect(input.style!.color!.computeLuminance(), greaterThan(.7));
    final theme =
        Theme.of(tester.element(find.byKey(const ValueKey('email-field'))))
            .inputDecorationTheme;
    expect(theme.labelStyle!.color!.computeLuminance(), greaterThan(.4));
    expect(theme.prefixIconColor!.computeLuminance(), greaterThan(.4));

    await tester.tap(find.byKey(const ValueKey('auth-mode-toggle')));
    await tester.pump();

    expect(find.text('Hesap oluştur'), findsOneWidget);
    expect(find.byKey(const ValueKey('username-field')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unconfigured backend is explained instead of crashing',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await openSignIn(tester);
    await tester.enterText(
        find.byKey(const ValueKey('email-field')), 'oyuncu@example.com');
    await tester.enterText(
        find.byKey(const ValueKey('password-field')), 'guclu-sifre');
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pump();

    expect(find.byKey(const ValueKey('auth-error')), findsOneWidget);
    expect(find.textContaining('Supabase bağlantısı'), findsOneWidget);
  });

  testWidgets('registration waits for the cross-border consent',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await openSignIn(tester);
    await tester.tap(find.byKey(const ValueKey('auth-mode-toggle')));
    await tester.pump();

    await tester.enterText(
        find.byKey(const ValueKey('username-field')), 'oyuncu');
    await tester.enterText(
        find.byKey(const ValueKey('email-field')), 'oyuncu@example.com');
    await tester.enterText(
        find.byKey(const ValueKey('password-field')), 'guclu-sifre');

    // The box is untouched, so the form must not go anywhere: without the
    // consent the sign-up has no basis for sending the data to Frankfurt.
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pump();
    expect(find.textContaining('onayı vermen gerekiyor'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('consent-box')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pump();

    // Past the consent, the backend is the only thing left to complain.
    expect(find.textContaining('onayı vermen gerekiyor'), findsNothing);
  });
}
