import 'dart:async';
import 'dart:math';

import 'package:stockfish/stockfish.dart';

import 'engine_strength.dart';

class EngineEvaluation {
  const EngineEvaluation(this.move, this.cp, this.mate, {this.pv = const []});
  final String? move;
  final int? cp, mate;

  /// The line the engine intends to play, in coordinates, best move first.
  /// A search already works this out, so asking for it costs nothing — and
  /// saves asking the engine again for every further move of a variation.
  final List<String> pv;
  int get score => mate == null ? cp ?? 0 : (mate! > 0 ? 100000 : -100000);
}

/// One native instance and one UCI search at a time, shared by play and review.
class DeviceEngine {
  static final instance = DeviceEngine();
  Stockfish? _engine;
  Future<void> _queue = Future.value();
  int minElo = 1320, maxElo = 3190;

  /// Whether this engine offers `MultiPV`. Read from the handshake rather than
  /// assumed, so a build without it can be caught instead of quietly serving a
  /// beginner the full-strength engine.
  bool hasMultiPv = false;

  Future<void> _ready() async {
    if (_engine?.state.value == StockfishState.ready) return;
    // An engine that stopped never starts again. Holding on to it would fail
    // every later move until the app is closed.
    if (const [StockfishState.error, StockfishState.disposed]
        .contains(_engine?.state.value)) {
      _engine = null;
    }
    final engine = _engine ??= Stockfish();
    final ready = Completer<void>();
    void changed() {
      if (engine.state.value == StockfishState.ready && !ready.isCompleted) {
        ready.complete();
      } else if (engine.state.value == StockfishState.error &&
          !ready.isCompleted) {
        ready.completeError(StateError('Motor başlatılamadı'));
      }
    }

    engine.state.addListener(changed);
    changed();
    try {
      await ready.future.timeout(const Duration(seconds: 20));
    } finally {
      engine.state.removeListener(changed);
    }
    final handshake = Completer<void>();
    final sub = engine.stdout.listen((line) {
      final range = RegExp(r'option name UCI_Elo .* min (\d+) max (\d+)')
          .firstMatch(line);
      if (range != null) {
        minElo = int.parse(range[1]!);
        maxElo = int.parse(range[2]!);
      }
      // The rungs below the rating floor are nothing but this option: without
      // it the engine reports one move instead of a ranking, every rung takes
      // that one move, and a beginner silently faces the full-strength engine.
      if (line.startsWith('option name MultiPV ')) hasMultiPv = true;
      if (line == 'uciok' && !handshake.isCompleted) handshake.complete();
    });
    try {
      engine.stdin = 'uci';
      await handshake.future.timeout(const Duration(seconds: 10));
      engine.stdin = 'setoption name Threads value 1';
      engine.stdin = 'setoption name Hash value 32';
    } finally {
      await sub.cancel();
    }
  }

  /// [strength] weakens the engine for a game; leaving it null asks for the
  /// engine's best move, which is what analysis and the assistant want.
  ///
  /// Every option is written on every search. Stockfish keeps what it was last
  /// told, and this one engine serves the game, the assistant and the review in
  /// turn: a `Skill Level` left behind by a beginner's game would otherwise
  /// make the review grade moves against an engine playing badly on purpose.
  Future<EngineEvaluation> evaluate(String fen,
      {EngineStrength? strength, int milliseconds = 650}) {
    final result = Completer<EngineEvaluation>();
    _queue = _queue.then((_) async {
      try {
        await _ready();
        final engine = _engine!;
        final done = Completer<EngineEvaluation>();
        int? cp, mate;
        var pv = const <String>[];
        // Rank to line, for a search that was asked for more than one. The
        // engine reports each rank repeatedly as it deepens, so later lines
        // replace earlier ones and what is left at `bestmove` is the final
        // ordering.
        final ranked = <int, _Ranked>{};
        final sub = engine.stdout.listen((line) {
          final score = RegExp(r' score (cp|mate) (-?\d+)').firstMatch(line);
          if (score != null && !line.contains('bound')) {
            cp = score[1] == 'cp' ? int.parse(score[2]!) : null;
            mate = score[1] == 'mate' ? int.parse(score[2]!) : null;
          }
          final variation = RegExp(r' pv ([a-h1-8qrbn ]+)$').firstMatch(line);
          if (variation != null && !line.contains('bound')) {
            pv = variation[1]!.trim().split(' ');
          }
          final rank = RegExp(r' multipv (\d+) ').firstMatch(line);
          if (rank != null && variation != null && !line.contains('bound')) {
            ranked[int.parse(rank[1]!)] =
                _Ranked(variation[1]!.trim().split(' '), cp, mate);
          }
          if (line.startsWith('bestmove ') && !done.isCompleted) {
            final best = line.split(' ')[1];
            final choice = _choose(ranked, strength);
            final move = choice?.pv.first ?? best;
            done.complete(EngineEvaluation(
                move == '(none)' || move == '0000' ? null : move,
                choice?.cp ?? cp,
                choice?.mate ?? mate,
                pv: choice?.pv ?? pv));
          }
        }, onError: (Object e) {
          if (!done.isCompleted) done.completeError(e);
        }, onDone: () {
          if (!done.isCompleted) {
            done.completeError(StateError('Motor kapandı'));
          }
        });
        try {
          final rated = strength != null && strength.isRated;
          engine.stdin = 'setoption name UCI_LimitStrength value $rated';
          if (rated) {
            engine.stdin = 'setoption name UCI_Elo value '
                '${strength.id.clamp(minElo, maxElo)}';
          }
          // The engine ranks at full strength even for a beginner's game: a
          // badly ranked list would make the chosen move random instead of
          // merely weak. The weakening is in which rank we take, below.
          engine.stdin = 'setoption name Skill Level value 20';
          engine.stdin =
              'setoption name MultiPV value ${strength?.choices ?? 1}';
          engine.stdin = 'position fen $fen';
          final time = strength?.moveTime ?? milliseconds;
          final depth = strength?.depth;
          engine.stdin = depth == null
              ? 'go movetime $time'
              : 'go depth $depth movetime $time';
          try {
            result.complete(
                await done.future.timeout(const Duration(seconds: 15)));
          } on TimeoutException {
            engine.stdin = 'stop';
            // Drain bestmove before another queued search can start.
            await done.future.timeout(const Duration(seconds: 5));
            throw TimeoutException('Motor yanıt vermedi');
          }
        } finally {
          await sub.cancel();
        }
      } catch (e, st) {
        if (!result.isCompleted) result.completeError(e, st);
      }
    });
    return result.future;
  }
}

String moveQuality(int loss, {required bool best}) {
  if (best) return 'En iyi';
  if (loss <= 30) return 'İyi';
  if (loss <= 100) return 'İsabetsizlik';
  if (loss <= 250) return 'Hata';
  return 'Büyük hata';
}


class _Ranked {
  const _Ranked(this.pv, this.cp, this.mate);
  final List<String> pv;
  final int? cp, mate;
}

/// Picks which of the ranked moves to play, or null to take the engine's own
/// best move.
///
/// The range is clamped to what the position offers: in a position with three
/// legal moves, a rung that wanted the eighth best takes the third. That is
/// the weakest it can be, which is the intent.
_Ranked? _choose(Map<int, _Ranked> ranked, EngineStrength? strength) {
  if (strength == null || strength.choices == null || ranked.isEmpty) {
    return null;
  }
  final available = ranked.keys.reduce(max);
  final best = (strength.bestRank ?? 1).clamp(1, available);
  final worst = (strength.worstRank ?? best).clamp(best, available);
  final rank = best + _random.nextInt(worst - best + 1);
  return ranked[rank] ?? ranked[available];
}

/// Shared so a game is not the same game twice. Not seeded: a beginner facing
/// the identical reply every time would learn the script rather than chess.
final _random = Random();
