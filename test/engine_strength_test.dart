import 'package:chess_puzzle_app/prototype/engine_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Iterable<EngineStrength> weak() =>
      engineStrengths.where((s) => !s.isRated);

  test('the rungs run weakest to strongest', () {
    final below = weak().toList();
    final rated = engineStrengths.where((s) => s.isRated).toList();

    // Every unrated rung comes before every rated one.
    expect(engineStrengths.take(below.length), below);

    for (var i = 1; i < rated.length; i++) {
      expect(rated[i].id, greaterThan(rated[i - 1].id));
    }
    // Among the weak rungs, playing nearer the top of the ranking is playing
    // better, so each rung reaches no further down than the one before it.
    for (var i = 1; i < below.length; i++) {
      expect(below[i].bestRank!, lessThanOrEqualTo(below[i - 1].bestRank!));
      expect(below[i].worstRank!, lessThanOrEqualTo(below[i - 1].worstRank!));
    }
  });

  // The point of the change: Stockfish will not go below 1320 by rating, and
  // a shallow search does not help because it still resolves captures. What
  // is left is choosing a worse move on purpose.
  test('the rungs below the floor play a ranked-down move', () {
    expect(weak(), isNotEmpty);
    for (final strength in weak()) {
      expect(strength.choices, isNotNull);
      expect(strength.bestRank, isNotNull);
      expect(strength.worstRank, isNotNull);
      expect(strength.id, lessThan(1320));
    }
  });

  test('a rank is always inside the list the engine was asked for', () {
    for (final strength in weak()) {
      expect(strength.bestRank, greaterThanOrEqualTo(1));
      expect(strength.worstRank, lessThanOrEqualTo(strength.choices!));
      expect(strength.bestRank, lessThanOrEqualTo(strength.worstRank!));
    }
  });

  // A list is only worth choosing from if it was ranked properly; too shallow
  // a search and the "fifth best" move is not meaningfully fifth.
  test('the ranking search is deep enough to mean something', () {
    for (final strength in weak()) {
      expect(strength.depth, greaterThanOrEqualTo(8));
      expect(strength.moveTime, greaterThan(0));
    }
  });

  test('the weakest rung always takes the worst move it looked at', () {
    final weakest = engineStrengths.first;
    expect(weakest.bestRank, weakest.worstRank);
    expect(weakest.worstRank, weakest.choices);
  });

  test('the rungs that existed before are untouched', () {
    expect(engineStrengths.where((s) => s.isRated).map((s) => s.id),
        [1320, 1500, 1800, 2100, 2400, 2800, 3190]);
  });

  test('a rated rung shows its rating and an unrated one does not', () {
    expect(strengthBadge(strengthFor(1800)), '1800');
    expect(strengthBadge(strengthFor(10)), isNot(contains('10')));
  });

  test('every rung has its own id', () {
    final ids = engineStrengths.map((s) => s.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
  });

  // A preference saved by a build with different rungs must not stop a game.
  test('an unknown id falls back to the engine floor', () {
    expect(strengthFor(999999).id, 1320);
    expect(strengthFor(-1).id, 1320);
  });

  test('a rated rung asks the engine for its best move and nothing else', () {
    for (final strength in engineStrengths.where((s) => s.isRated)) {
      expect(strength.choices, isNull);
      expect(strength.bestRank, isNull);
      expect(strength.worstRank, isNull);
    }
  });
}
