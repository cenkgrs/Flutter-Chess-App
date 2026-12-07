@Tags(['preview'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:chess_puzzle_app/share/match_image.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a shared game actually looks like. Run it with `--tags preview`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('paints the card a player sends', () async {
    final image = await renderMatchImage(
      fen: 'r1b1kb1r/pppp1ppp/2n5/4N3/2B1P3/8/PPPP1qPP/RNBQK2R w KQkq - 0 1',
      headline: 'Kazandın!',
      detail: 'Şah mat · 23 hamle',
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final out = File('build/match_card.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    expect(out.lengthSync(), greaterThan(0));
  });
}
