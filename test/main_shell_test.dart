import 'package:chess_puzzle_app/main.dart';
import 'package:chess_puzzle_app/screens/profile_screen.dart';
import 'package:chess_puzzle_app/screens/puzzle_screen.dart';
import 'package:chess_puzzle_app/widgets/rok_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, [Size size = const Size(390, 844)]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The play page never holds still, so nothing on it would settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Finder tab(int i) => find.byKey(ValueKey('tab-$i'));

  testWidgets('each tab opens its screen and the menu keeps its button',
      (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('menu-drawer')), findsOneWidget);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    expect(find.byType(PuzzleScreen), findsOneWidget);
    // A guest is told why the rankings are empty, not that they failed.
    await tester.tap(tab(3));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guest-sign-in')), findsOneWidget);
    expect(find.byType(PuzzleScreen), findsNothing);
    await tester.tap(tab(4));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    // Main screens have nowhere to go back to.
    expect(find.byType(BackButton), findsNothing);
    await tester.tap(tab(0));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('online-play')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the middle tab is a page of its own that starts a game',
      (tester) async {
    await open(tester);
    await tester.tap(tab(2));
    await tester.pumpAndSettle();
    for (final way in ['online', 'time-3+2', 'elo-40']) {
      expect(find.byKey(ValueKey('hub-$way')), findsOneWidget, reason: way);
    }
    for (final way in ['assistant', 'friend', 'duel']) {
      await tester.scrollUntilVisible(find.byKey(ValueKey('hub-$way')), 80,
          scrollable: find.byType(Scrollable).last);
    }
    // One tap reaches the clocks; there is no list of modes to go back to.
    await tester.tap(find.byKey(const ValueKey('hub-online')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('time-3+2')), findsOneWidget);
    expect(find.byKey(const ValueKey('mode-online')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a system back from a tab returns to the first one',
      (tester) async {
    await open(tester);
    await tester.tap(tab(4));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byKey(const ValueKey('online-play')), findsOneWidget);
  });

  testWidgets('the bar leaves the screen while the menu panel is open',
      (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('menu-drawer')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(RokNavBar)).dy, greaterThan(844));
    // The last row of the panel can be reached.
    expect(find.byKey(const ValueKey('login')).hitTestable(), findsOneWidget);
  });

  // The phones people hold, with the notch and the home bar counted in. A
  // screen that only fitted the big simulator has shipped to a hand before.
  for (final (size, top, bottom) in const [
    (Size(393, 852), 59.0, 34.0),
    (Size(390, 844), 47.0, 34.0),
    (Size(375, 667), 20.0, 0.0),
    (Size(440, 956), 62.0, 34.0),
  ]) {
    testWidgets('home, puzzles and play fit $size without scrolling',
        (tester) async {
      tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
      tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await open(tester, size);
      await tester.pumpAndSettle();
      final bar = tester.getTopLeft(find.byType(RokNavBar)).dy;
      for (final (index, last) in [
        (0, 'assistant-play'),
        (1, 'guest-sign-in'),
        (2, 'hub-duel'),
      ]) {
        await tester.tap(tab(index));
        await tester.pumpAndSettle();
        expect(tester.getBottomLeft(find.byKey(ValueKey(last))).dy,
            lessThanOrEqualTo(bar),
            reason: last);
        final scroll = tester
            .state<ScrollableState>(find
                .ancestor(
                    of: find.byKey(ValueKey(last)),
                    matching: find.byType(Scrollable))
                .first)
            .position;
        expect(scroll.maxScrollExtent, 0, reason: '$last at $size');
        expect(tester.takeException(), isNull, reason: last);
      }
    });
  }

  testWidgets('the board on the play page plays to the mate and starts over',
      (tester) async {
    await open(tester);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    await tester.tap(tab(2));
    // 33 moves, a pause and the new round, at one move a beat.
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    }
    await tester.tap(tab(0));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
