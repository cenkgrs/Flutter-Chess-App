import 'package:chess_puzzle_app/prototype/engine_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the rungs run weakest to strongest', () {
    final weak = engineStrengths.where((s) => !s.isRated).toList();
    final rated = engineStrengths.where((s) => s.isRated).toList();

    // Every unrated rung comes before every rated one.
    expect(engineStrengths.take(weak.length), weak);

    for (var i = 1; i < rated.length; i++) {
      expect(rated[i].id, greaterThan(rated[i - 1].id));
    }
    // Among the weak rungs, deeper and less wrong means stronger.
    for (var i = 1; i < weak.length; i++) {
      expect(weak[i].depth!, greaterThanOrEqualTo(weak[i - 1].depth!));
      expect(weak[i].skill!, greaterThanOrEqualTo(weak[i - 1].skill!));
    }
  });

  // The point of the change: Stockfish will not go below 1320 by rating, so
  // anything meant for a beginner has to be weakened another way.
  test('there are rungs below the engine rating floor', () {
    final below = engineStrengths.where((s) => !s.isRated);
    expect(below, isNotEmpty);
    for (final strength in below) {
      expect(strength.skill, isNotNull);
      expect(strength.depth, isNotNull);
      expect(strength.id, lessThan(1320));
    }
  });

  test('the rungs that existed before are untouched', () {
    expect(engineStrengths.where((s) => s.isRated).map((s) => s.id),
        [1320, 1500, 1800, 2100, 2400, 2800, 3190]);
  });

  test('a rated rung shows its rating and an unrated one does not', () {
    expect(strengthBadge(strengthFor(1800)), '1800');
    expect(strengthBadge(strengthFor(10)), isNot(contains('10')));
  });

  test('skill stays inside the scale Stockfish accepts', () {
    for (final strength in engineStrengths) {
      if (strength.skill != null) {
        expect(strength.skill, inInclusiveRange(0, 20));
      }
      expect(strength.moveTime, greaterThan(0));
    }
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

  test('a rated rung asks the engine for nothing but a rating', () {
    for (final strength in engineStrengths.where((s) => s.isRated)) {
      expect(strength.skill, isNull);
      expect(strength.depth, isNull);
    }
  });
}
