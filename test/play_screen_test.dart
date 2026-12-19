import 'dart:async';
import 'package:chess/chess.dart' as c;
import 'package:chess_puzzle_app/widgets/rok_style.dart';
import 'package:chess_puzzle_app/prototype/engine_strength.dart';
import 'package:chess_puzzle_app/prototype/play_screen.dart';
import 'package:chess_puzzle_app/prototype/stockfish_engine.dart';
import 'package:chess_puzzle_app/prototype/engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<EngineEvaluation> fakeEngine(String fen, EngineStrength strength) async {
  final move = c.Chess.fromFEN(fen).generate_moves().first;
  return EngineEvaluation(
      '${move.fromAlgebraic}${move.toAlgebraic}${move.promotion?.name ?? ''}',
      0,
      null);
}

Widget playApp() => const MaterialApp(home: PlayScreen(evaluate: fakeEngine));

Future<void> startNewGame(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('inspection')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('new-game')));
  await tester.pumpAndSettle();
}

Future<void> move(WidgetTester tester, String from, String to) async {
  await tester.tap(find.byKey(ValueKey('square-$from')));
  await tester.pump();
  await tester.tap(find.byKey(ValueKey('square-$to')));
  await tester.pump();
}

void main() {
  testWidgets('Queued premove executes only after the opponent replies',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    await move(tester, 'e2', 'e4');
    await move(tester, 'g1', 'f3');
    final dynamic state = tester.state(find.byType(PlayScreen));
    expect(state.game.get('g1'), isNotNull);
    expect(state.premove, isNotNull);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.game.get('f3')?.type, c.PieceType.KNIGHT);
    expect(state.premove, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('queued premove uses the board header and can be cancelled',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    await move(tester, 'e2', 'e4');
    await move(tester, 'g1', 'f3');
    final dynamic state = tester.state(find.byType(PlayScreen));
    expect(state.premove, isNotNull);
    expect(find.byKey(const ValueKey('premove-indicator')), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(
        tester
            .getBottomLeft(find.byKey(const ValueKey('premove-indicator')))
            .dy,
        lessThanOrEqualTo(
            tester.getTopLeft(find.byKey(const ValueKey('square-a8'))).dy));
    await tester.tap(find.byTooltip('İptal'));
    await tester.pump();
    expect(state.premove, isNull);
    expect(find.byKey(const ValueKey('premove-indicator')), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Assistant stays below a full-size board without a modal',
      (tester) async {
    usePhoneViewport(tester);
    await tester
        .pumpWidget(const MaterialApp(home: PlayScreen(assistantMode: true)));
    final dynamic state = tester.state(find.byType(PlayScreen));
    final before = tester.getRect(find.byKey(const ValueKey('square-a8')));
    state.setState(() {
      state.assistantAdvice =
          const ChessAdvice('Nc3', 'b1', 'c3', ['Nc3'], 'Öneri', 'Açıklama');
    });
    await tester.pump();
    final after = tester.getRect(find.byKey(const ValueKey('square-a8')));
    expect(after, before);
    expect(find.byType(BottomSheet), findsNothing);
    // The balloon reports the move in its headline and the reasoning below.
    expect(find.text('Şimdi Nc3 oyna.'), findsOneWidget);
    expect(
        tester.getTopLeft(find.text('Açıklama')).dy,
        greaterThan(
            tester.getBottomLeft(find.byKey(const ValueKey('square-a1'))).dy));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Checkmate shows a result and keeps an exit after dismissal',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    final dynamic state = tester.state(find.byType(PlayScreen));
    state.game = c.Chess.fromFEN('8/8/8/8/8/5k2/6q1/7K w - - 0 1');
    state.setState(() {});
    state.announceResult();
    await tester.pumpAndSettle();
    expect(find.text('Kaybettin'), findsOneWidget);
    await tester.tap(find.text('Tahtayı incele'));
    await tester.pumpAndSettle();
    expect(find.text('Menüye dön'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('A silent engine offers a retry, over a queued premove',
      (tester) async {
    usePhoneViewport(tester);
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
        home: PlayScreen(evaluate: (fen, strength) async {
      if (++calls == 1) throw TimeoutException('engine');
      return const EngineEvaluation('e7e5', 0, null);
    })));
    await tester.pump();
    await move(tester, 'e2', 'e4');
    await move(tester, 'g1', 'f3');
    await tester.pump(const Duration(milliseconds: 300));
    final dynamic state = tester.state(find.byType(PlayScreen));
    expect(state.premove, isNotNull);
    expect(find.text('Hamle hesaplanamadı. Tekrar deneyin.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('engine-retry')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byKey(const ValueKey('engine-retry')), findsNothing);
    expect(state.game.get('e5'), isNotNull);
    // The move queued before the failure is still played.
    expect(state.game.get('f3')?.type, c.PieceType.KNIGHT);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('A loss offers the mistakes and a win does not', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    await move(tester, 'e2', 'e4');
    final dynamic state = tester.state(find.byType(PlayScreen));
    final human = state.human;
    for (final lost in [true, false]) {
      // Fool's mate: the side to move has been mated.
      final mated = c.Chess();
      for (final san in ['f3', 'e5', 'g4', 'Qh4#']) {
        mated.move(san);
      }
      expect(mated.in_checkmate, isTrue);
      state.game = mated;
      state.human = lost ? c.Color.WHITE : c.Color.BLACK;
      state.resultShown = false;
      state.announceResult();
      await tester.pumpAndSettle();
      expect(find.text('Hatalarımı göster'),
          lost ? findsOneWidget : findsNothing);
      expect(find.text('Motor analizi'), lost ? findsNothing : findsOneWidget);
      // The board behind offers the same way out once a result was dismissed.
      expect(
          find.descendant(
              of: find.byType(RokResultDialog),
              matching: find.text('Menüye dön')),
          findsOneWidget);
      await tester.tap(find.text('Tahtayı incele'));
      await tester.pumpAndSettle();
    }
    state.human = human;
    expect(tester.takeException(), isNull);
  });

  testWidgets('A drawn game says why it was drawn', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    final dynamic state = tester.state(find.byType(PlayScreen));
    state.human = c.Color.WHITE;
    // Black to move, no move, not in check: White gave the stalemate.
    state.game = c.Chess.fromFEN('7k/5Q2/6K1/8/8/8/8/8 b - - 0 1');
    expect(state.drawDetail, {'reason': 'stalemate', 'by': 'player'});
    state.human = c.Color.BLACK;
    expect(state.drawDetail, {'reason': 'stalemate', 'by': 'computer'});
    state.game = c.Chess.fromFEN('7k/8/6K1/8/8/8/8/8 w - - 0 1');
    expect(state.drawDetail, {'reason': 'material'});
    final repeated = c.Chess();
    for (var i = 0; i < 2; i++) {
      for (final san in ['Nf3', 'Nf6', 'Ng1', 'Ng8']) {
        repeated.move(san);
      }
    }
    state.game = repeated;
    expect(state.drawDetail, {'reason': 'repetition'});
    state.game = c.Chess.fromFEN('7k/8/6K1/8/8/8/8/R7 w - - 100 90');
    expect(state.drawDetail, {'reason': 'fifty_moves'});
  });

  testWidgets('Finished game trades resign for analysis in the sheet',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    await move(tester, 'e2', 'e4');
    final dynamic state = tester.state(find.byType(PlayScreen));
    state.game = c.Chess.fromFEN('8/8/8/8/8/5k2/6q1/7K w - - 0 1');
    state.setState(() {});
    state.announceResult();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tahtayı incele'));
    await tester.pumpAndSettle();
    // The result dialog never comes back, so the engine's reading has to
    // live somewhere the player can still reach.
    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Motor analizi'), findsOneWidget);
    expect(find.text('Teslim ol'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Assistant mode opens with the commentary balloon',
      (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PlayScreen(assistantMode: true)),
    );

    expect(find.byKey(const ValueKey('assistant-strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('assistant-toggle')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Board and new-game dialog fit a narrow screen', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());

    expect(find.text('Sıra sende'), findsOneWidget);
    expect(find.text('İNCELEME'), findsOneWidget);
    expect(find.text('Hamle geçmişi'), findsNothing);
    expect(find.byType(Image), findsNWidgets(32));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Hamle geçmişi'), findsOneWidget);
    expect(find.text('Henüz hamle yapılmadı'), findsOneWidget);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();

    await startNewGame(tester);
    expect(find.text('Rakibin seviyesi'), findsOneWidget);
    await tester.tap(find.text('Oyuna başla'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Human can select and play a legal move', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());

    await tester.tap(find.byKey(const ValueKey('square-e2')));
    await tester.pump();
    expect(find.byKey(const ValueKey('square-e4')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('square-e4')));
    await tester.pump();

    expect(find.text('Sıra sende'), findsNothing);
    expect(find.text('e4'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('e4'), findsOneWidget);
  });

  testWidgets('Human can drag a piece to play a legal move', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('square-e2'))),
    );
    await gesture.moveTo(
      tester.getCenter(find.byKey(const ValueKey('square-e4'))),
      timeStamp: const Duration(milliseconds: 300),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('dragged-piece')), findsOneWidget);
    await gesture.up();
    await tester.pump();

    expect(find.text('Sıra sende'), findsNothing);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('e4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Undo cancels an in-flight computer move', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());

    await move(tester, 'e2', 'e4');
    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    final undo = find.text('Geri al');
    await tester.tap(undo);
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Henüz hamle yapılmadı'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Restart cancels an in-flight computer move', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());

    await move(tester, 'e2', 'e4');
    await startNewGame(tester);
    await tester.tap(find.text('Oyuna başla'));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Henüz hamle yapılmadı'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Computer opens when human chooses black', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(playApp());
    await startNewGame(tester);

    await tester.tap(find.byType(DropdownButton<c.Color>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siyah · Bilgisayar başlar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oyuna başla'));
    await tester.pumpAndSettle();

    expect(find.text('Sıra sende'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(32));
    await tester.tap(find.byKey(const ValueKey('inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Henüz hamle yapılmadı'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
