import 'dart:math';
import 'package:chess/chess.dart';

enum Difficulty { easy, medium, hard }

extension DifficultyLabel on Difficulty {
  String get label => ['Başlangıç', 'Orta', 'İleri'][index];
}

/// Bounded local alpha-beta search; levels are not calibrated Elo ratings.
class ChessEngine {
  final Random random;
  ChessEngine({Random? random}) : random = random ?? Random();
  int _nodes = 0;
  static const values = {
    'p': 100,
    'n': 320,
    'b': 330,
    'r': 500,
    'q': 900,
    'k': 0
  };

  Future<Move?> choose(Chess position, Difficulty difficulty) async {
    final game = position.copy();
    final moves = game.generate_moves()..shuffle(random);
    if (moves.isEmpty || game.game_over) return null;
    if (difficulty == Difficulty.easy) {
      return moves[random.nextInt(moves.length)];
    }
    _nodes = 0;
    moves.sort((a, b) => _priority(b).compareTo(_priority(a)));
    var best = moves.first;
    var bestScore = -1000000;
    final depth = difficulty == Difficulty.hard ? 3 : 2;
    for (final move in moves) {
      await Future<void>.delayed(Duration.zero);
      game.make_move(move);
      final score = -_search(game, depth - 1, -1000000, -bestScore, 1);
      game.undo_move();
      if (score > bestScore) {
        bestScore = score;
        best = move;
      }
    }
    return best;
  }

  /// Advice for the player.
  ///
  /// [line] is the real engine: given a FEN it returns the line it intends
  /// to play, in coordinates, best move first. One search already works the
  /// whole line out, so the continuation shown to the player costs nothing
  /// extra — asking the engine again for each ply used to make the advice
  /// take three searches instead of one.
  ///
  /// The local search below is a fallback for tests and for a device whose
  /// engine will not start; it is far weaker than the opponent the player is
  /// facing, so advice from it would lose games.
  Future<ChessAdvice?> explain(
    Chess position, {
    Future<List<String>> Function(String fen)? line,
  }) async {
    final engineLine =
        line == null ? const <String>[] : await _line(line, position);
    final move =
        _fromUci(position, engineLine.isEmpty ? null : engineLine.first) ??
            await choose(position, Difficulty.hard);
    if (move == null) return null;
    final before = position.get(move.toAlgebraic);
    final copy = position.copy()..move(move);
    final san = copy.getHistory().cast<String>().last;
    final variation = <String>[san];
    for (var ply = 0; ply < 2 && !copy.game_over; ply++) {
      final next = ply + 1 < engineLine.length
          ? _fromUci(copy, engineLine[ply + 1])
          : null;
      final reply = next ?? await choose(copy, Difficulty.medium);
      if (reply == null) break;
      copy.move(reply);
      variation.add(copy.getHistory().cast<String>().last);
    }
    final reasons = <String>[];
    if (before != null) {
      reasons.add('rakibin ${_pieceName(before.type.name)} taşını kazanıyor');
    }
    if (copy.in_check) reasons.add('şah çekerek rakibi cevap vermeye zorluyor');
    if ('d4e4d5e5'.contains(move.toAlgebraic)) {
      reasons.add('merkez kontrolünü güçlendiriyor');
    }
    if (move.promotion != null) {
      reasons.add('piyonu güçlü bir taşa dönüştürüyor');
    }
    final mainReason = reasons.isEmpty
        ? 'taşlarının etkinliğini artırıp konumunu daha dengeli hale getiriyor'
        : reasons.join(' ve ');
    return ChessAdvice(
      san,
      move.fromAlgebraic,
      move.toAlgebraic,
      variation,
      '${move.fromAlgebraic} karesindeki taşı ${move.toAlgebraic} karesine götürmeni öneriyorum.',
      '$san hamlesi $mainReason. Bu hamleden sonra rakibin tehdidini kontrol edip taşlarını güvenli karelerde tut.',
    );
  }

  Future<List<String>> _line(
      Future<List<String>> Function(String fen) ask, Chess position) async {
    try {
      return await ask(position.fen);
    } catch (_) {
      return const [];
    }
  }

  /// The move [uci] names, or null when it is missing or does not apply.
  Move? _fromUci(Chess position, String? uci) {
    if (uci == null || uci.length < 4) return null;
    final probe = position.copy();
    final played = probe.move({
      'from': uci.substring(0, 2),
      'to': uci.substring(2, 4),
      if (uci.length > 4) 'promotion': uci.substring(4),
    });
    return played == true ? probe.history.last.move : null;
  }

  int _priority(Move m) =>
      (values[m.captured?.name] ?? 0) * 10 + (values[m.promotion?.name] ?? 0);

  int _search(Chess game, int depth, int alpha, int beta, int ply) {
    _nodes++;
    final moves = game.generate_moves();
    if (moves.isEmpty) return game.in_check ? -100000 + ply : 0;
    if (game.in_draw) return 0;
    if (depth == 0 || _nodes > 10000) return _evaluate(game);
    moves.sort((a, b) => _priority(b).compareTo(_priority(a)));
    for (final move in moves) {
      game.make_move(move);
      final score = -_search(game, depth - 1, -beta, -alpha, ply + 1);
      game.undo_move();
      if (score >= beta) return beta;
      alpha = max(alpha, score);
    }
    return alpha;
  }

  int _evaluate(Chess game) {
    var score = 0;
    for (var rank = 0; rank < 8; rank++) {
      for (var file = 0; file < 8; file++) {
        final piece = game.get('${'abcdefgh'[file]}${rank + 1}');
        if (piece == null) continue;
        final centrality =
            (7 - ((file - 3.5).abs() + (rank - 3.5).abs())).round();
        final advance = piece.color == Color.WHITE ? rank : 7 - rank;
        final bonus = piece.type == PieceType.PAWN
            ? advance * 8
            : piece.type == PieceType.KING
                ? 0
                : centrality * 6;
        score += ((values[piece.type.name] ?? 0) + bonus) *
            (piece.color == Color.WHITE ? 1 : -1);
      }
    }
    return game.turn == Color.WHITE ? score : -score;
  }
}

class ChessAdvice {
  const ChessAdvice(
    this.move,
    this.from,
    this.to,
    this.variation,
    this.firstSentence,
    this.secondSentence,
  );
  final String move;
  final String from;
  final String to;
  final List<String> variation;
  final String firstSentence;
  final String secondSentence;
}

/// `PieceType.name` is the single letter the engine speaks in, so the advice
/// read "wins the opponent's b". The player gets the piece's own name.
String _pieceName(String letter) => switch (letter) {
      'p' => 'piyon',
      'n' => 'at',
      'b' => 'fil',
      'r' => 'kale',
      'q' => 'vezir',
      _ => 'şah',
    };
