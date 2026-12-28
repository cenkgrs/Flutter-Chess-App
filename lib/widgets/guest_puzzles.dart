import 'dart:async';
import 'dart:math' as math;

import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../audio/game_sounds.dart';
import '../l10n/app_language.dart';
import '../theme/board_theme.dart';
import 'board_drag.dart';
import 'board_surface.dart';
import 'move_animation.dart';
import 'rok_style.dart';
import 'sign_in_card.dart';

/// A puzzle that ships with the app: the player's moves at even places, the
/// forced replies between them, ending in mate.
class GuestPuzzle {
  const GuestPuzzle(this.title, this.fen, this.line);
  final String title, fen;
  final List<String> line;
}

const guestPuzzles = [
  GuestPuzzle('Tek hamlede mat. Görebiliyor musun?',
      '6rk/6pp/8/6N1/8/8/8/6K1 w - - 0 1', ['g5f7']),
  GuestPuzzle('Vezirini ver, iki hamlede mat et.',
      'r4r1k/6pp/7N/8/2Q5/8/5PPP/6K1 w - - 0 1', ['c4g8', 'f8g8', 'h6f7']),
  GuestPuzzle(
      'Morphy bu matı operada buldu. Sıra sende.',
      '4kb1r/p2n1ppp/4q3/4p1B1/4P3/1Q6/PPP2PPP/2KR4 w k - 0 1',
      ['b3b8', 'd7b8', 'd1d8']),
];

/// What a guest finds where the rated puzzles would be: three to solve right
/// now, and then a reason to sign in. The rated ones need an account, because
/// the server keeps the score.
class GuestPuzzles extends StatefulWidget {
  const GuestPuzzles({super.key, required this.onSignIn, required this.offer});

  final VoidCallback onSignIn;

  /// What signing in gives on this screen.
  final String offer;

  @override
  State<GuestPuzzles> createState() => _GuestPuzzlesState();
}

class _GuestPuzzlesState extends State<GuestPuzzles>
    with TickerProviderStateMixin {
  int _index = 0, _step = 0, _misses = 0;
  late c.Chess _game = c.Chess.fromFEN(guestPuzzles.first.fen);
  MoveAnimationController _slides = MoveAnimationController();
  String? _selected;
  List<c.Move> _targets = const [];
  Timer? _reply;

  late final _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 380));
  late final _win = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  GuestPuzzle get _puzzle => guestPuzzles[_index];
  bool get _solved => _step >= _puzzle.line.length;
  bool get _last => _index == guestPuzzles.length - 1;
  bool get _mayMove => !_solved && _step.isEven;

  @override
  void dispose() {
    _reply?.cancel();
    _shake.dispose();
    _win.dispose();
    super.dispose();
  }

  void _play(String uci) {
    final before = c.Chess.fromFEN(_game.fen);
    _game.move({'from': uci.substring(0, 2), 'to': uci.substring(2, 4)});
    _step++;
    _selected = null;
    _targets = const [];
    GameSounds.instance.playMove(
        capture: capturedBetween(before, _game), check: _game.in_check);
  }

  void _tap(String square) {
    if (!_mayMove) return;
    if (!_targets.any((m) => m.toAlgebraic == square)) {
      setState(() {
        _selected = _game.get(square)?.color == _game.turn ? square : null;
        _targets = _selected == null
            ? const []
            : _game.generate_moves({'square': _selected});
      });
      return;
    }
    if ('$_selected$square' != _puzzle.line[_step]) {
      _slides.clearSkip();
      setState(() {
        _misses++;
        _selected = null;
        _targets = const [];
      });
      _shake.forward(from: 0);
      return;
    }
    setState(() {
      _misses = 0;
      _play('$_selected$square');
    });
    if (_solved) {
      GameSounds.instance.playVictory();
      _win.forward(from: 0);
      return;
    }
    _reply = Timer(const Duration(milliseconds: 550), () {
      if (mounted) setState(() => _play(_puzzle.line[_step]));
    });
  }

  void _next() => setState(() {
        _index++;
        _step = _misses = 0;
        _game = c.Chess.fromFEN(_puzzle.fen);
        _slides = MoveAnimationController();
      });

  /// After two misses the piece to move lights up, so nobody is stuck here.
  String? get _hint =>
      _mayMove && _misses >= 2 ? _puzzle.line[_step].substring(0, 2) : null;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // A short phone keeps the board and lets go of the trimmings.
            final short = box.maxHeight < 500;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              // The board takes what the words leave over.
              child: SizedBox(
                  height: math.max(box.maxHeight - 8, 430),
                  child: Column(children: [
                    if (!short)
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < guestPuzzles.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: i == _index ? 26 : 9,
                                height: 9,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                    color:
                                        i < _index || (i == _index && _solved)
                                            ? rokBrass
                                            : i == _index
                                                ? rokBrass
                                                : const Color(0x55d8cec5),
                                    borderRadius: BorderRadius.circular(9)),
                              ),
                          ]),
                    if (!short) const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints.tightFor(
                          width: double.infinity, height: short ? 44 : 54),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: LText(
                            _solved ? 'Şah mat!' : _puzzle.title,
                            key: ValueKey('$_index-$_solved'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _solved ? rokBrass : rokBone,
                                fontSize: _solved
                                    ? 30
                                    : short
                                        ? 17.5
                                        : 21,
                                height: 1.2,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                        child: AnimatedBuilder(
                      animation: Listenable.merge([_shake, _win]),
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                            math.sin(_shake.value * math.pi * 6) *
                                9 *
                                (1 - _shake.value),
                            0),
                        child: Transform.scale(
                            scale: 1 + math.sin(_win.value * math.pi) * .035,
                            child: child),
                      ),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: RokBoardFrame(child: _board()),
                        ),
                      ),
                    )),
                    const SizedBox(height: 10),
                    SizedBox(
                        height: 42,
                        child: Center(
                            child: _solved && !_last
                                ? FilledButton(
                                    key: const ValueKey('guest-next'),
                                    onPressed: _next,
                                    child: const LText('Sonraki bulmaca'))
                                : _solved
                                    ? null
                                    : LText(
                                        _misses == 0
                                            ? 'Beyaz oynar'
                                            : _misses == 1
                                                ? 'Bu değil. Bir daha bak.'
                                                : 'İpucu: işaretli taşla oyna.',
                                        style: const TextStyle(
                                            color: Color(0xffd2c8be),
                                            fontSize: 15)))),
                    const SizedBox(height: 10),
                    SignInCard(offer: widget.offer, onSignIn: widget.onSignIn),
                  ])),
            );
          },
        ),
      );

  Widget _board() => BoardDragInput(
        flipped: false,
        canDrag: (square) => _mayMove && _game.get(square)?.color == _game.turn,
        onPress: _slides.clearSkip,
        onDrop: (from, to) {
          _selected = from;
          _targets = _game.generate_moves({'square': from});
          _slides.skipNextTo(to);
          _tap(to);
        },
        pieceBuilder: (square) => BoardPiece(_game.get(square)!),
        builder: (context, dragging) => AnimatedBoardPieces(
          key: ValueKey(_index),
          position: boardPosition(_game),
          flipped: false,
          controller: _slides,
          pieceBuilder: (square) => BoardPiece(_game.get(square)!),
          capturedPieceBuilder: (piece) => BoardPiece(piece),
          builder: (context, hidden) => GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 64,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8),
            itemBuilder: (_, i) {
              final square = '${'abcdefgh'[i % 8]}${8 - i ~/ 8}';
              final light = (i ~/ 8 + i % 8).isEven;
              final piece = _game.get(square);
              final shown = piece != null &&
                  !hidden.contains(square) &&
                  dragging != square;
              return GestureDetector(
                key: ValueKey('guest-$square'),
                onTap: () => _tap(square),
                child: BoardSquareSurface(
                  skin: boardSkin,
                  isLight: light,
                  seed: i + (light ? 100 : 200),
                  base: _selected == square || _hint == square
                      ? boardSkin.selected
                      : null,
                  overlay: _slides.lastMove.contains(square)
                      ? boardSkin.lastMove
                      : Colors.transparent,
                  pieceIsLight: shown ? piece.color == c.Color.WHITE : null,
                  child: Stack(
                      alignment: Alignment.center,
                      fit: StackFit.expand,
                      children: [
                        if (shown) BoardPiece(piece),
                        if (_targets.any((m) => m.toAlgebraic == square))
                          Center(
                              child: LegalMoveMarker(capture: piece != null)),
                      ]),
                ),
              );
            },
          ),
        ),
      );
}
