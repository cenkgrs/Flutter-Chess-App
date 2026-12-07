import 'dart:ui' as ui;

import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../theme/board_theme.dart';
import '../theme/piece_geometry.dart';
import '../widgets/board_surface.dart';

/// A picture of the finished game, in the board and pieces its player chose.
///
/// It paints onto a canvas rather than through the widget tree: the board a
/// screenshot would catch is cropped by the phone it ran on, and half of
/// what ROK draws would be missing from it.
Future<ui.Image> renderMatchImage({
  required String fen,
  required String headline,
  required String detail,
  double width = 1080,
}) async {
  final position = c.Chess.fromFEN(fen);
  final skin = boardSkin;
  final set = boardPieces;

  final margin = width * .07;
  final board = width - margin * 2;
  final square = board / 8;
  final boardTop = width * .22;
  final height = boardTop + board + width * .17;

  final art = <String, ui.Image>{};
  for (var i = 0; i < 64; i++) {
    final piece = position.get(_squareName(i));
    if (piece == null) continue;
    final asset = set.assetFor(piece);
    art[asset] ??= await _load(asset);
  }

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final frame = Rect.fromLTWH(0, 0, width, height);

  canvas.drawRect(
      frame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff3a2518), Color(0xff1d120a)],
        ).createShader(frame));

  _text(canvas, headline,
      at: Offset(width / 2, margin * .9),
      size: width * .058,
      color: const Color(0xfff3eee7),
      weight: FontWeight.w700);
  _text(canvas, detail,
      at: Offset(width / 2, margin * .9 + width * .075),
      size: width * .032,
      color: const Color(0xffb9aea5));

  for (var i = 0; i < 64; i++) {
    final file = i % 8, rank = 8 - i ~/ 8;
    final light = (i ~/ 8 + file).isEven;
    final piece = position.get(_squareName(i));
    final at = Offset(margin + file * square, boardTop + (8 - rank) * square);

    canvas.save();
    canvas.translate(at.dx, at.dy);
    BoardSquarePainter(
      texture: skin.texture,
      base: skin.base(light),
      overlay: Colors.transparent,
      seed: i + (light ? 100 : 200),
      isLight: light,
      pieceIsLight: piece == null ? null : piece.color == c.Color.WHITE,
    ).paint(canvas, Size(square, square));

    if (piece != null) {
      final asset = set.assetFor(piece);
      final image = art[asset]!;
      // The same crop the board does: a product shot carries air around the
      // piece that a square cannot afford.
      final painted =
          set.art == PieceArt.painted && paintedPieceBounds.containsKey(asset);
      final bounds = painted
          ? paintedPieceBounds[asset]!
          : const Rect.fromLTWH(0, 0, 1, 1);
      final source = Rect.fromLTWH(
          bounds.left * image.width,
          bounds.top * image.height,
          bounds.width * image.width,
          bounds.height * image.height);
      final destination = painted
          ? paintedPieceFrame(piece.type)
          : const Rect.fromLTWH(.07, .07, .86, .86);
      final paint = Paint()..filterQuality = FilterQuality.high;
      final tint = set.tintFor(piece);
      if (tint != null) {
        paint.colorFilter = ColorFilter.mode(tint, BlendMode.srcIn);
      }
      canvas.drawImageRect(
          image,
          source,
          Rect.fromLTWH(destination.left * square, destination.top * square,
              destination.width * square, destination.height * square),
          paint);
    }
    canvas.restore();
  }

  canvas.drawRect(
      Rect.fromLTWH(margin, boardTop, board, board),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * .004
        ..color = const Color(0x66d9b77e));

  _text(canvas, 'ROK Chess',
      at: Offset(width / 2, boardTop + board + width * .055),
      size: width * .036,
      color: const Color(0xffe2b75f),
      weight: FontWeight.w700,
      spacing: width * .006);

  return recorder.endRecording().toImage(width.toInt(), height.toInt());
}

String _squareName(int index) =>
    '${'abcdefgh'[index % 8]}${8 - index ~/ 8}';

Future<ui.Image> _load(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}

/// Centred on [at] horizontally, drawn downwards from it.
void _text(
  Canvas canvas,
  String value, {
  required Offset at,
  required double size,
  required Color color,
  FontWeight weight = FontWeight.w400,
  double spacing = 0,
}) {
  final painter = TextPainter(
    text: TextSpan(
        text: value,
        style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: weight,
            letterSpacing: spacing)),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
  )..layout();
  painter.paint(canvas, Offset(at.dx - painter.width / 2, at.dy));
}
