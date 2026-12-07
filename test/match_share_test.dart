import 'package:chess_puzzle_app/share/match_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a shared game reads back as PGN', () {
    final pgn = buildPgn(
      moves: ['e4', 'e5', 'Nf3', 'Nc6', 'Bb5'],
      result: '1-0',
      white: 'Cenk',
      played: DateTime(2026, 3, 7),
    );

    expect(pgn, contains('[Event "ROK Chess"]'));
    expect(pgn, contains('[Date "2026.03.07"]'));
    expect(pgn, contains('[White "Cenk"]'));
    // An unknown player is the specification's question mark, not an
    // empty string: a reader that sees "" treats the tag as malformed.
    expect(pgn, contains('[Black "?"]'));
    expect(pgn, contains('[Result "1-0"]'));
    expect(pgn, contains('1. e4 e5 2. Nf3 Nc6 3. Bb5 1-0'));
  });

  test('a game from a set-up position carries that position', () {
    final pgn = buildPgn(
        moves: ['Qh5'], result: '*', startingFen: '8/8/8/8/8/8/8/K6k w - - 0 1');
    expect(pgn, contains('[SetUp "1"]'));
    expect(pgn, contains('[FEN "8/8/8/8/8/8/8/K6k w - - 0 1"]'));
  });

  test('a long game wraps at the export width', () {
    final pgn = buildPgn(
        moves: List.generate(120, (i) => i.isEven ? 'Nf3' : 'Nf6'),
        result: '1/2-1/2');
    final movetext = pgn.split('\n\n').last;
    expect(movetext.split('\n').length, greaterThan(1));
    for (final line in movetext.split('\n')) {
      expect(line.length, lessThanOrEqualTo(80), reason: line);
    }
  });
}
