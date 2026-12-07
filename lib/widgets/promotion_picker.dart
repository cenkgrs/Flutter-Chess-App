import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/board_theme.dart';
import 'board_surface.dart';
import 'rok_style.dart';

/// Asks which piece a pawn becomes, in the artwork the player is using.
///
/// The old dialog listed four words right-aligned under a rook icon: you
/// chose "Vezir" without ever seeing a queen, and the icon belonged to no
/// piece on the board. Here each choice is the piece itself, standing on a
/// square of the player's own board.
Future<String?> askPromotion(BuildContext context, c.Color color) =>
    showDialog<String>(
        context: context, builder: (dialog) => _PromotionDialog(color));

const _choices = <String, String>{
  'q': 'Vezir',
  'r': 'Kale',
  'b': 'Fil',
  'n': 'At',
};

const _types = <String, c.PieceType>{
  'q': c.PieceType.QUEEN,
  'r': c.PieceType.ROOK,
  'b': c.PieceType.BISHOP,
  'n': c.PieceType.KNIGHT,
};

class _PromotionDialog extends StatelessWidget {
  const _PromotionDialog(this.color);

  final c.Color color;

  @override
  Widget build(BuildContext context) => RokDialog(
        icon: SizedBox.square(
            dimension: 40,
            child: BoardPiece(c.Piece(c.PieceType.PAWN, color), padding: 0)),
        title: const LText('Piyonunu terfi ettir'),
        // Four tiles plus their gaps outgrow a narrow phone inside a dialog's
        // own margins, so they shrink together rather than overflow.
        content: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, choice) in _choices.entries.indexed)
                Padding(
                  padding: EdgeInsets.only(left: index == 0 ? 0 : 10),
                  child: _Choice(
                    piece: c.Piece(_types[choice.key]!, color),
                    label: choice.value,
                    isLight: index.isEven,
                    seed: index,
                    onTap: () => Navigator.pop(context, choice.key),
                  ),
                ),
            ],
          ),
        ),
      );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.piece,
    required this.label,
    required this.isLight,
    required this.seed,
    required this.onTap,
  });

  final c.Piece piece;
  final String label;
  final bool isLight;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: tr(context, label),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 62,
                child: BoardSquareSurface(
                  skin: boardSkin,
                  isLight: isLight,
                  seed: seed,
                  pieceIsLight: piece.color == c.Color.WHITE,
                  child: BoardPiece(piece),
                ),
              ),
            ),
            const SizedBox(height: 6),
            LText(label,
                style: const TextStyle(color: Color(0xffb9aea5), fontSize: 12)),
          ]),
        ),
      );
}
