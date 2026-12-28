import '../widgets/puzzle_frame.dart';
import '../theme/board_theme.dart';
import '../l10n/app_language.dart';
import '../widgets/rok_kit.dart';
import 'dart:async';
import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../widgets/turn_king.dart';
import '../backend/app_backend.dart';
import 'auth_screen.dart';
import 'puzzle_leaderboard_screen.dart';
import '../audio/game_sounds.dart';
import '../widgets/board_drag.dart';
import '../widgets/guest_puzzles.dart';
import '../widgets/move_animation.dart';

/// Stands in for the server in tests.
typedef PuzzleRequest = Future<Map<String, dynamic>> Function(
    String, Map<String, dynamic>);

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key, this.request});
  final PuzzleRequest? request;
  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  Map<String, dynamic>? attempt;
  c.Chess game = c.Chess();
  bool busy = false, flipped = false;
  String? selected, hint;
  String message = '';
  List<c.Move> targets = [];
  final elapsed = ValueNotifier<int>(0);
  final moveAnimation = MoveAnimationController();
  Timer? timer;

  bool get signedIn => widget.request != null || AppBackend.currentUser != null;

  Future<Map<String, dynamic>> _call(String name,
          [Map<String, dynamic> params = const {}]) async =>
      widget.request != null
          ? await widget.request!(name, params)
          : Map<String, dynamic>.from(
              await AppBackend.client.rpc(name, params: params) as Map);

  @override
  void initState() {
    super.initState();
    if (signedIn) load();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final start = attempt?['started_at'];
      if (start is String && attempt?['status'] == 'active') {
        elapsed.value = DateTime.now()
            .difference(DateTime.parse(start))
            .inSeconds
            .clamp(0, 864000);
      }
    });
  }

  Future<void> load() async {
    if (busy) return;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final row = await _call('start_puzzle');
      if (!mounted) return;
      setState(() {
        attempt = row;
        selected = hint = null;
        targets = [];
        elapsed.value = 0;
        if (row['empty'] != true) {
          game = c.Chess.fromFEN(row['fen'] as String);
          flipped = game.turn == c.Color.BLACK;
          message = '${flipped ? 'Siyah' : 'Beyaz'} oynar · Matı bul';
        }
      });
      if (row['empty'] != true) GameSounds.instance.playStart();
    } catch (_) {
      if (mounted) {
        setState(() => message =
            'Bulmacalar yüklenemedi. Bağlantını kontrol edip tekrar dene.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Lets the player's own slide finish before the reply starts moving.
  static const _replyDelay = Duration(milliseconds: 420);

  Future<void> action(String kind,
      [String? move, c.Chess? rollback, DateTime? movedAt]) async {
    if (busy || attempt == null) return;
    setState(() => busy = true);
    try {
      final response = await _call('puzzle_action', {
        'p_attempt_id': attempt!['attempt_id'],
        'p_action': kind,
        'p_move': move,
        'p_step': attempt!['step'],
      });
      if (!mounted) return;
      final acceptedMove = kind == 'move' && response['correct'] != false;
      final solved = response['status'] == 'solved';
      if (movedAt != null) {
        final wait = _replyDelay - DateTime.now().difference(movedAt);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
        if (!mounted) return;
      }
      final previous = game;
      setState(() {
        attempt = {...attempt!, ...response};
        selected = null;
        targets = [];
        if (response['fen'] is String) {
          game = c.Chess.fromFEN(response['fen'] as String);
        } else if (rollback != null && response['correct'] == false) {
          game = rollback;
        }
        if (response['resynced'] == true) {
          message = 'Konum güncellendi. Buradan devam et.';
        } else if (kind == 'hint' && response['status'] == 'active') {
          hint = response['hint'] as String?;
          message = 'İşaretli taşla oyna · Yardımlı çözüm puan kazandırmaz';
        } else if (response['correct'] == false) {
          message = 'Bu çözüm değil. Tekrar dene; yanlış deneme puanı azaltır.';
        } else if (response['status'] == 'solved') {
          message =
              'Çözüldü! +${response['awarded_points']} puan · Rating ${response['rating_delta']}';
        } else if (kind == 'skip') {
          message = 'Bulmaca geçildi · Rating ${response['rating_delta']}';
        } else if (kind == 'reveal') {
          final replay = c.Chess.fromFEN(response['initial_fen'] as String);
          for (final uci in (response['solution'] as List)) {
            replay.move({
              'from': uci.substring(0, 2),
              'to': uci.substring(2, 4),
              if (uci.length > 4) 'promotion': uci.substring(4)
            });
          }
          message = 'Çözüm: ${replay.getHistory().join(' ')} · Puan verilmedi';
        } else {
          hint = null;
          message = 'Doğru! Rakip yanıtladı, devamını bul.';
        }
      });
      // The player's move already sounded when it was shown; this is the
      // opponent's reply.
      final replied =
          previous.fen.split(' ').first != game.fen.split(' ').first;
      if (acceptedMove && replied) {
        GameSounds.instance.playMove(
            capture: capturedBetween(previous, game), check: game.in_check);
      }
      if (solved) GameSounds.instance.playVictory();
    } catch (_) {
      if (mounted) {
        setState(() {
          if (rollback != null) game = rollback;
          message = 'İşlem doğrulanamadı. Tekrar dene.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> tap(String square) async {
    if (busy || attempt?['status'] != 'active') return;
    final moves = targets.where((m) => m.toAlgebraic == square).toList();
    if (moves.isNotEmpty) {
      var move = moves.first;
      if (move.promotion != null) {
        final promotion = await showDialog<String>(
            context: context,
            builder: (ctx) => SimpleDialog(
                title: const LText('Terfi'),
                children: ['q', 'r', 'b', 'n']
                    .map((p) => SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, p),
                          child: LText({
                            'q': 'Vezir',
                            'r': 'Kale',
                            'b': 'Fil',
                            'n': 'At'
                          }[p]!),
                        ))
                    .toList()));
        if (!mounted || promotion == null) return;
        move = moves.firstWhere((m) => m.promotion?.name == promotion);
      }
      if (busy) return;
      // Show the player's move right away; the server answers with the
      // position after the opponent's reply, or the move is rolled back.
      final rollback = c.Chess.fromFEN(game.fen);
      setState(() {
        game.move(move);
        selected = null;
        targets = [];
      });
      GameSounds.instance
          .playMove(capture: move.captured != null, check: game.in_check);
      await action(
          'move',
          '${move.fromAlgebraic}${move.toAlgebraic}${move.promotion?.name ?? ''}',
          rollback,
          DateTime.now());
    } else {
      setState(() {
        selected = game.get(square)?.color == game.turn ? square : null;
        targets =
            selected == null ? [] : game.generate_moves({'square': selected});
      });
    }
  }

  bool get canMove => !busy && attempt?['status'] == 'active';

  Widget _board() => BoardDragInput(
        flipped: flipped,
        canDrag: (square) => canMove && game.get(square)?.color == game.turn,
        onPress: moveAnimation.clearSkip,
        onDrop: (from, to) {
          setState(() {
            selected = from;
            targets = game.generate_moves({'square': from});
          });
          moveAnimation.skipNextTo(to);
          tap(to);
        },
        pieceBuilder: (square) => _piece(game.get(square)!),
        builder: (context, dragging) => AnimatedBoardPieces(
          position: boardPosition(game),
          flipped: flipped,
          controller: moveAnimation,
          pieceBuilder: (square) => _piece(game.get(square)!),
          capturedPieceBuilder: _piece,
          builder: (context, hidden) => GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 64,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8),
            itemBuilder: (_, display) {
              final index = flipped ? 63 - display : display;
              final square = '${'abcdefgh'[index % 8]}${8 - index ~/ 8}';
              final piece = game.get(square);
              final base = boardSkin.base((index ~/ 8 + index % 8).isEven);
              return GestureDetector(
                  onTap: () => tap(square),
                  child: ColoredBox(
                    color: selected == square || hint == square
                        ? boardSkin.selected
                        : moveAnimation.lastMove.contains(square)
                            ? Color.alphaBlend(lastMoveTint, base)
                            : base,
                    child: Stack(alignment: Alignment.center, children: [
                      if (piece != null &&
                          !hidden.contains(square) &&
                          dragging != square)
                        _piece(piece),
                      if (targets.any((m) => m.toAlgebraic == square))
                        LegalMoveMarker(capture: piece != null),
                    ]),
                  ));
            },
          ),
        ),
      );

  Widget _piece(c.Piece piece) => BoardPiece(piece);

  @override
  void dispose() {
    timer?.cancel();
    elapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RokScaffold(
        backgroundColor: const Color(0xff2a1a10),
        appBar: AppBar(
          title: const LText('Bulmacalar'),
          actions: [
            if (signedIn)
              IconButton(
                tooltip: tr(context, 'Bulmaca sıralaması'),
                icon: const Icon(Icons.emoji_events_outlined),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PuzzleLeaderboardScreen())),
              )
          ],
        ),
        body: !signedIn
            ? GuestPuzzles(
                offer:
                    'Giriş yap, seviyene göre bulmacalar gelsin, çözdükçe puanın artsın.',
                onSignIn: () async {
                  await Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()));
                  if (mounted && AppBackend.currentUser != null) load();
                })
            : _signedIn(),
      );

  Widget _signedIn() {
    final row = attempt;
    final shown = row != null && row['empty'] != true;
    return PuzzleFrame(
      above: [
        Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              RokStatChip(
                  icon: Icons.trending_up_rounded,
                  label: 'Seviyen',
                  value: '${row?['rating'] ?? 1200}'),
              const SizedBox(width: 8),
              RokStatChip(
                  icon: Icons.star_outline_rounded,
                  label: 'Puan',
                  value: '${row?['points'] ?? 0}'),
            ]),
          ),
        ),
        if (shown) ...[
          const SizedBox(height: 8),
          // Whose move it is, beside the board rather than over it: on the
          // board it covered a square, and the corner square is often the
          // one the puzzle turns on.
          Row(children: [
            ValueListenableBuilder<int>(
                valueListenable: elapsed,
                builder: (_, seconds, __) => RokStatChip(
                    icon: Icons.timer_outlined,
                    value:
                        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}')),
            const SizedBox(width: 8),
            Expanded(
              child: LText('Bulmaca zorluğu: ${row['difficulty']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RokText.caption.copyWith(color: rokFaint)),
            ),
            const SizedBox(width: 8),
            TurnKing(game.turn, size: 44),
          ]),
        ],
      ],
      board: shown ? RokBoardFrame(child: _board()) : null,
      below: [
        SizedBox(
            height: 3, child: busy ? const LinearProgressIndicator() : null),
        SizedBox(
          height: 44,
          child: Center(
            child: LText(
                row?['empty'] == true
                    ? 'Bu seviyede yeni bulmaca havuzu hazırlanıyor. Daha sonra tekrar gel.'
                    : message,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RokText.body.copyWith(color: rokBone)),
          ),
        ),
        const SizedBox(height: 4),
        if (row?['status'] == 'active')
          Row(children: [
            Expanded(
              child: TextButton(
                  onPressed: busy ? null : () => action('hint'),
                  child: const _Fit('İpucu')),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: OutlinedButton(
                  onPressed: busy ? null : () => action('reveal'),
                  child: const _Fit('Çözümü göster')),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextButton(
                  onPressed: busy ? null : () => action('skip'),
                  child: const _Fit('Geç')),
            ),
          ])
        else
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: busy ? null : load,
                child: const LText('Sonraki bulmaca')),
          ),
      ],
    );
  }
}

/// A button's word, made smaller before it is ever cut short.
class _Fit extends StatelessWidget {
  const _Fit(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => FittedBox(
      fit: BoxFit.scaleDown, child: LText(text, maxLines: 1, softWrap: false));
}
