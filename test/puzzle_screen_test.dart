import 'package:chess/chess.dart' as c;
import 'package:chess_puzzle_app/screens/puzzle_screen.dart';
import 'package:chess_puzzle_app/widgets/guest_puzzles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> tap(WidgetTester tester, String square) async {
    await tester.tap(find.byKey(ValueKey('guest-$square')));
    await tester.pumpAndSettle();
  }

  test('every sample puzzle has one line and it mates', () {
    for (final puzzle in guestPuzzles) {
      final game = c.Chess.fromFEN(puzzle.fen);
      for (var i = 0; i < puzzle.line.length; i++) {
        final uci = puzzle.line[i];
        if (i.isOdd) {
          expect(game.moves(), hasLength(1), reason: 'the reply is forced');
        } else {
          // No other move may mate, or a right answer would be refused.
          for (final move in game.generate_moves()) {
            final tried = c.Chess.fromFEN(game.fen)
              ..move({'from': move.fromAlgebraic, 'to': move.toAlgebraic});
            expect(
                tried.in_checkmate,
                i == puzzle.line.length - 1 &&
                    '${move.fromAlgebraic}${move.toAlgebraic}' == uci,
                reason: '${puzzle.fen} ${move.toAlgebraic}');
          }
        }
        expect(
            game.move({'from': uci.substring(0, 2), 'to': uci.substring(2)}),
            isTrue);
      }
      expect(game.in_checkmate, isTrue, reason: puzzle.fen);
    }
  });

  testWidgets('a guest solves three puzzles and is then asked to sign in',
      (tester) async {
    // The glint on the sign-in button never rests.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MaterialApp(home: PuzzleScreen()));
    expect(find.text('Tek hamlede mat. Görebiliyor musun?'), findsOneWidget);
    // Rated puzzles stay on the server.
    expect(find.text('Çözümü göster'), findsNothing);

    // A wrong try says so and leaves the position as it was.
    await tap(tester, 'g5');
    await tap(tester, 'e6');
    expect(find.text('Bu değil. Bir daha bak.'), findsOneWidget);

    for (var i = 0; i < guestPuzzles.length; i++) {
      final line = guestPuzzles[i].line;
      for (var step = 0; step < line.length; step += 2) {
        await tap(tester, line[step].substring(0, 2));
        await tap(tester, line[step].substring(2));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
      }
      expect(find.text('Şah mat!'), findsOneWidget, reason: 'puzzle $i');
      if (i < guestPuzzles.length - 1) {
        await tester.tap(find.byKey(const ValueKey('guest-next')));
        await tester.pumpAndSettle();
      }
    }
    expect(find.byKey(const ValueKey('guest-next')), findsNothing);
    expect(find.byKey(const ValueKey('guest-sign-in')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
