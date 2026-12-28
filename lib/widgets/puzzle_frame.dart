import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A puzzle page that stays on one screen: what is known above the board,
/// what can be done below it, and the board in whatever height is left.
class PuzzleFrame extends StatelessWidget {
  const PuzzleFrame(
      {super.key,
      required this.above,
      required this.board,
      required this.below});

  final List<Widget> above, below;

  /// Null while there is no position to show.
  final Widget? board;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            // Only a very short screen scrolls: the board keeps a size worth
            // playing on.
            child: SizedBox(
              height: math.max(box.maxHeight - 12, 420),
              child: Column(children: [
                ...above,
                if (board == null)
                  const Spacer()
                else
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                          child: AspectRatio(aspectRatio: 1, child: board)),
                    ),
                  ),
                ...below,
              ]),
            ),
          ),
        ),
      );
}
