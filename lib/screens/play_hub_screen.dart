import 'dart:math' as math;

import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../online/time_control.dart';
import '../prototype/engine_strength.dart';
import '../prototype/play_screen.dart';
import '../theme/board_theme.dart';
import '../widgets/board_scene.dart';
import '../widgets/rok_kit.dart';
import 'play_modes.dart';
import 'puzzle_duel_screen.dart';

/// The page behind the middle tab: a board that plays on by itself, and under
/// it every way to start a game of your own.
class PlayHubScreen extends StatelessWidget {
  const PlayHubScreen({super.key});

  static const _quick = [
    TimeControl(1, 0, SpeedPool.bullet),
    TimeControl(3, 2, SpeedPool.blitz),
    TimeControl(10, 0, SpeedPool.rapid),
    TimeControl(30, 0, SpeedPool.classical),
  ];

  @override
  Widget build(BuildContext context) => RokScaffold(
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: SafeArea(
            child: LayoutBuilder(builder: (context, box) {
              // Everything is on screen at once. The ways to play get their
              // room first and the board what they leave.
              final compact = box.maxHeight < 600;
              final gap = compact ? 8.0 : 12.0;
              final clocks = compact ? 58.0 : 66.0;
              final mode = compact ? 60.0 : 70.0;
              final opponents = compact ? 104.0 : 128.0;
              final board = (box.maxHeight -
                      30 * 3 -
                      clocks -
                      mode * 2 -
                      opponents -
                      gap * 4 -
                      8)
                  .clamp(84.0, 150.0);
              return SingleChildScrollView(
                child: Column(children: [
                  SizedBox(
                      height: board,
                      width: double.infinity,
                      child: const _LiveBoard()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: gap),
                          RokOverline('Çevrimiçi oyna',
                              action: 'Tüm süreler',
                              actionKey: const ValueKey('hub-online'),
                              onAction: () => PlayModes.choose(context,
                                  only: PlayStep.clocks)),
                          RokCard(
                            height: clocks,
                            padding: EdgeInsets.zero,
                            child: Row(children: [
                              for (final (i, control) in _quick.indexed) ...[
                                if (i > 0)
                                  const SizedBox(
                                      height: 28,
                                      child: VerticalDivider(
                                          width: 1, color: rokBorder)),
                                Expanded(
                                  child: InkWell(
                                    key: ValueKey('hub-time-${control.label}'),
                                    onTap: () =>
                                        PlayModes.online(context, control),
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(control.label,
                                              style: RokText.number),
                                          LText(control.pool.label,
                                              maxLines: 1,
                                              style: RokText.caption
                                                  .copyWith(color: rokFaint)),
                                        ]),
                                  ),
                                ),
                              ],
                            ]),
                          ),
                          SizedBox(height: gap),
                          const RokOverline('Diğer modlar'),
                          RokCard(
                            key: const ValueKey('hub-assistant'),
                            accent: true,
                            height: mode,
                            padding: EdgeInsets.zero,
                            onTap: () => PlayScreen.launchAssistant(context),
                            child: const IgnorePointer(
                              child: RokRow(
                                  icon: Icons.auto_awesome_outlined,
                                  title: 'Asistan',
                                  subtitle: 'Hamlelerini stratejistinle planla',
                                  subtitleLines: 1),
                            ),
                          ),
                          SizedBox(height: gap),
                          Row(children: [
                            Expanded(
                              child: _Way(
                                  key: const ValueKey('hub-friend'),
                                  height: mode,
                                  icon: Icons.group_outlined,
                                  title: 'Arkadaşla oyna',
                                  onTap: () => PlayModes.friend(context)),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: _Way(
                                  key: const ValueKey('hub-duel'),
                                  height: mode,
                                  icon: Icons.bolt_outlined,
                                  title: 'Bulmaca Düellosu',
                                  onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const PuzzleDuelScreen()))),
                            ),
                          ]),
                          SizedBox(height: gap),
                          const RokOverline('Bilgisayara karşı oyna'),
                          RokCard(
                              height: opponents,
                              padding: EdgeInsets.zero,
                              child: const _Opponents()),
                        ]),
                  ),
                ]),
              );
            }),
          ),
        ),
      );
}

/// Half a line: a mark and a name.
class _Way extends StatelessWidget {
  const _Way(
      {super.key,
      required this.icon,
      required this.title,
      required this.onTap,
      required this.height});

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) => RokCard(
        height: height,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          RokIconBox(icon, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: LText(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RokText.label.copyWith(fontSize: 14.5, height: 1.2)),
          ),
        ]),
      );
}

/// Morphy's game at the Paris opera, 1858, played out on the player's own
/// board. It starts over after the mate.
class _LiveBoard extends StatefulWidget {
  const _LiveBoard();

  @override
  State<_LiveBoard> createState() => _LiveBoardState();
}

class _LiveBoardState extends State<_LiveBoard>
    with SingleTickerProviderStateMixin {
  static const _moves = [
    'e4', 'e5', 'Nf3', 'd6', 'd4', 'Bg4', 'dxe5', 'Bxf3', 'Qxf3', 'dxe5', //
    'Bc4', 'Nf6', 'Qb3', 'Qe7', 'Nc3', 'c6', 'Bg5', 'b5', 'Nxb5', 'cxb5', //
    'Bxb5+', 'Nbd7', 'O-O-O', 'Rd8', 'Rxd7', 'Rxd7', 'Rd1', 'Qe6', 'Bxd7+',
    'Nxd7', 'Qb8+', 'Nxb8', 'Rd8#',
  ];

  /// Beats the finished position is left standing.
  static const _pause = 3;

  // A ticker stops by itself when a game covers this page, which a Timer
  // would not.
  late final _beat = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1700))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _advance();
    });
  // The piece is under way for the first part of the beat, then rests.
  late final _slide = CurvedAnimation(
      parent: _beat, curve: const Interval(0, .38, curve: Curves.easeInOut));

  c.Chess _game = c.Chess();
  String? _from, _to;
  c.Piece? _captured;
  int _ply = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _beat.stop();
      _from = _to = null;
      // Something worth looking at, since it will not move.
      for (; _ply < 24; _ply++) {
        _game.move(_moves[_ply]);
      }
    } else if (!_beat.isAnimating) {
      _beat.forward(from: 0);
    }
  }

  void _advance() {
    if (!mounted) return;
    setState(() {
      _from = _to = _captured = null;
      if (_ply < _moves.length) {
        final before = c.Chess.fromFEN(_game.fen);
        _game.move(_moves[_ply]);
        final move = _game.history.last.move;
        _from = move.fromAlgebraic;
        _to = move.toAlgebraic;
        _captured = before.get(_to!);
      } else if (_ply >= _moves.length + _pause) {
        _game = c.Chess();
        _ply = -1;
      }
      _ply++;
    });
    _beat.forward(from: 0);
  }

  @override
  void dispose() {
    _slide.dispose();
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _slide,
        builder: (context, _) => BoardScene(
            game: _game,
            move: _from == null
                ? null
                : SceneMove(_from!, _to!, _slide.value, _captured)),
      );
}

/// The engine's rungs as opponents to leaf through, from pawn to king.
class _Opponents extends StatefulWidget {
  const _Opponents();

  @override
  State<_Opponents> createState() => _OpponentsState();
}

class _OpponentsState extends State<_Opponents> {
  static const _first = 3;
  final _pages = PageController(viewportFraction: .3, initialPage: _first);

  static const _faces = [
    c.PieceType.PAWN,
    c.PieceType.PAWN,
    c.PieceType.KNIGHT,
    c.PieceType.KNIGHT,
    c.PieceType.BISHOP,
    c.PieceType.BISHOP,
    c.PieceType.ROOK,
    c.PieceType.ROOK,
    c.PieceType.QUEEN,
    c.PieceType.QUEEN,
    c.PieceType.KING,
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
        controller: _pages,
        itemCount: engineStrengths.length,
        itemBuilder: (context, i) {
          final card = _card(context, i);
          return AnimatedBuilder(
            animation: _pages,
            child: card,
            builder: (context, child) {
              final page = _pages.position.hasContentDimensions
                  ? _pages.page!
                  : _first.toDouble();
              final off = (page - i).abs().clamp(0.0, 1.0);
              return Opacity(
                  opacity: 1 - off * .35,
                  child: Transform.scale(scale: 1 - off * .14, child: child));
            },
          );
        },
      );

  Widget _card(BuildContext context, int i) {
    final strength = engineStrengths[i];
    final face = _faces[math.min(i, _faces.length - 1)];
    return InkWell(
      key: ValueKey('hub-elo-${strength.id}'),
      onTap: () => PlayScreen.launch(context, elo: strength.id),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Flexible(
          child: AspectRatio(
              aspectRatio: 1,
              child: BoardPiece(c.Piece(face, c.Color.WHITE), padding: 0)),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LText(strength.name, maxLines: 1, style: RokText.label),
        ),
        LText(strengthBadge(strength),
            style: RokText.caption.copyWith(color: rokFaint)),
        const SizedBox(height: 8),
      ]),
    );
  }
}
