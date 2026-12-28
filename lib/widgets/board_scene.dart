import 'dart:math' as math;

import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../theme/board_theme.dart';

/// A piece on its way between two squares, [t] of the way there.
class SceneMove {
  const SceneMove(this.from, this.to, this.t, [this.captured]);
  final String from, to;
  final double t;

  /// Stands on [to] until the mover has nearly arrived.
  final c.Piece? captured;
}

/// The player's own board seen from the chair: the squares run away from you
/// and the pieces stand up on them.
class BoardScene extends StatelessWidget {
  const BoardScene({super.key, required this.game, this.move});

  final c.Chess game;
  final SceneMove? move;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: LayoutBuilder(builder: (context, box) {
            final view = _View(box.biggest);
            return ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                    child:
                        CustomPaint(painter: _BoardPainter(view, boardSkin))),
                ..._pieces(view),
              ]),
            );
          }),
        ),
      );

  List<Widget> _pieces(_View view) {
    final standing = <(double, double, c.Piece)>[];
    for (var rank = 1; rank <= 8; rank++) {
      for (var file = 0; file < 8; file++) {
        final square = '${'abcdefgh'[file]}$rank';
        final piece = game.get(square);
        final slide = move;
        if (slide != null && slide.to == square && slide.t < 1) {
          final fromFile = slide.from.codeUnitAt(0) - 97;
          final fromRank = int.parse(slide.from[1]);
          if (piece != null) {
            standing.add((
              fromFile + (file - fromFile) * slide.t,
              fromRank + (rank - fromRank) * slide.t,
              piece
            ));
          }
          if (slide.captured != null && slide.t < .8) {
            standing.add((file.toDouble(), rank.toDouble(), slide.captured!));
          }
        } else if (piece != null) {
          standing.add((file.toDouble(), rank.toDouble(), piece));
        }
      }
    }
    // Far pieces first, so near ones stand in front of them.
    standing.sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (file, rank, piece) in standing)
        _piece(view, file, rank, piece),
    ];
  }

  Widget _piece(_View view, double file, double rank, c.Piece piece) {
    final foot = view.at(file - 3.5, rank - .62);
    final size = view.scale(rank - .62) * 1.42;
    return Positioned(
      left: foot.dx - size / 2,
      top: foot.dy - size * .97,
      width: size,
      height: size,
      child: Stack(children: [
        Positioned(
          left: size * .2,
          right: size * .12,
          bottom: 0,
          height: size * .13,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.all(Radius.elliptical(size * .34, size * .065)),
              color: const Color(0x59000000),
            ),
          ),
        ),
        Positioned.fill(child: BoardPiece(piece, padding: 0)),
      ]),
    );
  }
}

/// Where a point of the board lands on the picture.
class _View {
  _View(this.size) : unit = math.min(size.width, size.height * 1.72);

  final Size size;
  final double unit;

  static const _near = 5.0, _height = 4.6;

  /// Pixels per square, [depth] squares up the board from its near edge.
  double scale(double depth) => unit * .84 / (_near + depth);

  Offset at(double x, double depth) => Offset(size.width / 2 + x * scale(depth),
      size.height + unit * .02 + _height * (scale(depth) - scale(0)));
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.view, this.skin);

  final _View view;
  final BoardSkin skin;

  Path _quad(double left, double right, double near, double far) => Path()
    ..addPolygon([
      view.at(left, near),
      view.at(right, near),
      view.at(right, far),
      view.at(left, far),
    ], true);

  @override
  void paint(Canvas canvas, Size size) {
    // Lamplight on the wall behind the far side, so the dark pieces there
    // stand out from it.
    final far = view.at(0, 8);
    final wide = view.scale(8) * 7;
    final wall = Rect.fromCenter(center: far, width: wide * 2, height: wide);
    canvas.drawOval(
        wall,
        Paint()
          ..shader = const RadialGradient(
                  colors: [Color(0x8cb98552), Color(0x00b98552)])
              .createShader(wall));
    canvas.drawPath(_quad(-4.35, 4.35, -.35, 8.4),
        Paint()..color = const Color(0xff2a170c));
    for (var rank = 0; rank < 8; rank++) {
      // Light falls off towards the far side of the table.
      final dim = Color.fromRGBO(18, 9, 4, rank * .022);
      for (var file = 0; file < 8; file++) {
        final light = (rank + file).isOdd;
        canvas.drawPath(_quad(file - 4, file - 3, rank.toDouble(), rank + 1),
            Paint()..color = Color.alphaBlend(dim, skin.base(light)));
      }
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.view.size != view.size || old.skin != skin;
}
