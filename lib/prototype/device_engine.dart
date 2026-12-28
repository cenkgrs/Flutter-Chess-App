import 'dart:async';
import 'dart:math';

import 'package:patricia/patricia.dart';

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
  Patricia? _engine;
  Future<void> _queue = Future.value();

  /// Whether this engine offers `MultiPV`. Read from the handshake rather than
  /// assumed: every rung below full strength is chosen from that ranking, so a
  /// build without it would quietly serve a beginner the strongest engine.
  bool hasMultiPv = false;

  Future<Patricia> _ready() async {
    final running = _engine;
    if (running != null) return running;
    final engine = Patricia.instance;
    final handshake = Completer<void>();
    final sub = engine.lines.listen((line) {
      if (line.startsWith('option name MultiPV ')) hasMultiPv = true;
      if (line == 'uciok' && !handshake.isCompleted) handshake.complete();
    });
    try {
      engine.send('uci');
      await handshake.future.timeout(const Duration(seconds: 10));
      engine.send('setoption name Hash value 32');
    } finally {
      await sub.cancel();
    }
    // Kept only once it has answered, so a start that failed is tried again.
    return _engine = engine;
  }

  /// [strength] weakens the engine for a game; leaving it null asks for the
  /// engine's best move, which is what analysis and the assistant want.
  ///
  /// `MultiPV` is written on every search. The engine keeps what it was last
  /// told, and this one engine serves the game, the assistant and the review
  /// in turn.
  Future<EngineEvaluation> evaluate(String fen,
      {EngineStrength? strength, int milliseconds = 650}) {
    final result = Completer<EngineEvaluation>();
    _queue = _queue.then((_) async {
      try {
        final engine = await _ready();
        final done = Completer<EngineEvaluation>();
        int? cp, mate;
        var pv = const <String>[];
        // Rank to line, for a search that was asked for more than one. The
        // engine reports each rank repeatedly as it deepens, so later lines
        // replace earlier ones and what is left at `bestmove` is the final
        // ordering.
        final ranked = <int, _Ranked>{};
        final sub = engine.lines.listen((line) {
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
            done.complete(EngineEvaluation(_isMove(move) ? move : null,
                choice?.cp ?? cp, choice?.mate ?? mate,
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
          // The engine ranks at full strength even for a beginner's game: a
          // badly ranked list would make the chosen move random instead of
          // merely weak. The weakening is in which move we take, below.
          engine.send('setoption name MultiPV value ${strength?.choices ?? 1}');
          engine.send('position fen $fen');
          final time = strength?.moveTime ?? milliseconds;
          final depth = strength?.depth;
          engine.send(depth == null
              ? 'go movetime $time'
              : 'go depth $depth movetime $time');
          try {
            result.complete(
                await done.future.timeout(const Duration(seconds: 15)));
          } on TimeoutException {
            engine.send('stop');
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

  /// Centipawns, with a nearer mate worth more than a distant one.
  int get value => mate == null
      ? cp ?? 0
      : mate! > 0
          ? 20000 - mate!
          : -20000 - mate!;
}

/// Picks which of the ranked moves to play, or null to take the engine's own
/// best move.
_Ranked? _choose(Map<int, _Ranked> ranked, EngineStrength? strength) {
  if (strength == null || strength.choices == null || ranked.isEmpty) {
    return null;
  }
  final available = ranked.keys.reduce(max);
  final noise = strength.noise;
  if (noise != null) {
    final lines = [
      for (var rank = 1; rank <= available; rank++)
        if (ranked[rank] != null) ranked[rank]!
    ];
    return lines[
        noisyBest([for (final line in lines) line.value], noise, _random)];
  }
  // The range is clamped to what the position offers: in a position with three
  // legal moves, a rung that wanted the eighth best takes the third. That is
  // the weakest it can be, which is the intent.
  final best = (strength.bestRank ?? 1).clamp(1, available);
  final worst = (strength.worstRank ?? best).clamp(best, available);
  final rank = best + _random.nextInt(worst - best + 1);
  return ranked[rank] ?? ranked[available];
}

/// The index of the best score after each one is misjudged by a normally
/// distributed error of [noise] centipawns.
///
/// Two moves of similar worth trade places often and a blunder is picked
/// rarely, which is how a weaker player errs. A forced mate is worth far more
/// than any error, so it is never overlooked.
int noisyBest(List<int> scores, double noise, Random random) {
  var best = 0;
  var bestValue = double.negativeInfinity;
  for (var i = 0; i < scores.length; i++) {
    final error = sqrt(-2 * log(1 - random.nextDouble())) *
        cos(2 * pi * random.nextDouble());
    final value = scores[i] + noise * error;
    if (value > bestValue) {
      best = i;
      bestValue = value;
    }
  }
  return best;
}

/// With no legal move the engine answers with a move from a square to itself.
bool _isMove(String move) =>
    move.length >= 4 && move.substring(0, 2) != move.substring(2, 4);

/// Shared so a game is not the same game twice. Not seeded: a beginner facing
/// the identical reply every time would learn the script rather than chess.
final _random = Random();
