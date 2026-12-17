// Run on Android/iOS: flutter run -d emulator-5554 -t tools/stockfish_smoke.dart
import 'package:chess/chess.dart';
import 'package:flutter/material.dart';
import 'package:chess_puzzle_app/prototype/engine_strength.dart';
import 'package:chess_puzzle_app/prototype/stockfish_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
      home: Scaffold(body: Center(child: Text('Native Stockfish test…')))));
  try {
    final board = Chess();
    for (final strength in [
      strengthFor(10),
      strengthFor(1320),
      strengthFor(3190)
    ]) {
      final result =
          await DeviceEngine.instance.evaluate(board.fen, strength: strength);
      final move = result.move!;
      if (!board.move({
        'from': move.substring(0, 2),
        'to': move.substring(2, 4),
        if (move.length > 4) 'promotion': move[4]
      })) {
        throw StateError('Illegal engine move: $move');
      }
    }
    final result = await DeviceEngine.instance.evaluate(board.fen);
    if (result.cp == null && result.mate == null) {
      throw StateError('No evaluation');
    }
    // Without this option every rung below 1320 is the full-strength engine
    // wearing a beginner's name.
    if (!DeviceEngine.instance.hasMultiPv) {
      throw StateError('Engine has no MultiPV option');
    }
    // The question is not whether the weakest rung loses to the full-strength
    // engine — the old one did that too and still beat a person. It is whether
    // it is weaker than 1320, the floor it was added underneath. Two games,
    // each colour once, because one game decides nothing.
    for (final weakPlaysWhite in [true, false]) {
      final duel = Chess();
      var plies = 0;
      while (!duel.game_over && plies < 200) {
        final weakToMove = (plies.isEven) == weakPlaysWhite;
        final move = (await DeviceEngine.instance.evaluate(duel.fen,
                strength: weakToMove ? strengthFor(10) : strengthFor(1320)))
            .move;
        if (move == null) break;
        duel.move({
          'from': move.substring(0, 2),
          'to': move.substring(2, 4),
          if (move.length > 4) 'promotion': move[4]
        });
        plies++;
      }
      final weakColour = weakPlaysWhite ? Color.WHITE : Color.BLACK;
      final verdict = duel.in_checkmate
          ? (duel.turn == weakColour ? 'weakest lost' : 'weakest won')
          : (duel.game_over ? 'drawn' : 'unfinished');
      debugPrint('ROK_STOCKFISH_DUEL: weakest as '
          '${weakPlaysWhite ? 'white' : 'black'} vs 1320 — $verdict '
          'after $plies plies');
    }
    debugPrint('ROK_STOCKFISH_SMOKE_PASS');
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Text('Stockfish PASS: legal moves + evaluation')))));
  } catch (e) {
    debugPrint('ROK_STOCKFISH_SMOKE_FAIL: $e');
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text('FAIL: $e')))));
  }
}
