import 'package:chess/chess.dart' as c;
import 'package:chess_puzzle_app/theme/board_theme.dart';
import 'package:chess_puzzle_app/widgets/promotion_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the pawn is promoted to the piece the player sees',
      (tester) async {
    String? chosen;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
          builder: (context) => TextButton(
              onPressed: () async =>
                  chosen = await askPromotion(context, c.Color.WHITE),
              child: const Text('promote'))),
    ));
    await tester.tap(find.text('promote'));
    await tester.pumpAndSettle();

    // Four choices, each drawn as a piece rather than named in words alone.
    expect(find.byType(BoardPiece), findsNWidgets(5)); // four plus the pawn
    for (final label in ['Vezir', 'Kale', 'Fil', 'At']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }

    await tester.tap(find.text('Kale'));
    await tester.pumpAndSettle();
    expect(chosen, 'r');
  });
}
