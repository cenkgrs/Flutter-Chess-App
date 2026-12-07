import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import 'match_image.dart';

/// The standard header seven, in the order the PGN specification lists them.
/// A date is what makes a shared game findable again later, so it is the one
/// field filled in even when the players are not known.
String buildPgn({
  required List<String> moves,
  required String result,
  String? white,
  String? black,
  String? startingFen,
  DateTime? played,
}) {
  final date = played ?? DateTime.now();
  String two(int value) => value.toString().padLeft(2, '0');
  final headers = <String, String>{
    'Event': 'ROK Chess',
    'Site': 'ROK Chess',
    'Date': '${date.year}.${two(date.month)}.${two(date.day)}',
    'Round': '-',
    'White': white ?? '?',
    'Black': black ?? '?',
    'Result': result,
    if (startingFen != null) ...{'SetUp': '1', 'FEN': startingFen},
  };

  final movetext = StringBuffer();
  for (var i = 0; i < moves.length; i++) {
    if (i.isEven) movetext.write('${i ~/ 2 + 1}. ');
    movetext.write('${moves[i]} ');
  }
  movetext.write(result);

  return [
    for (final header in headers.entries)
      '[${header.key} "${header.value}"]',
    '',
    _wrap(movetext.toString()),
  ].join('\n');
}

/// PGN export lines stop at eighty columns; a reader that re-imports the game
/// should not have to cope with one line a thousand characters long.
String _wrap(String movetext) {
  final lines = <String>[];
  var line = StringBuffer();
  for (final token in movetext.trim().split(' ')) {
    if (line.isNotEmpty && line.length + token.length + 1 > 80) {
      lines.add(line.toString());
      line = StringBuffer();
    }
    if (line.isNotEmpty) line.write(' ');
    line.write(token);
  }
  if (line.isNotEmpty) lines.add(line.toString());
  return lines.join('\n');
}

/// Sends the finished game out as a picture with its moves attached.
///
/// The picture is what a chat shows; the PGN is what another chess program
/// can read back. Sharing one without the other would lose half of it.
Future<void> shareMatch(
  BuildContext context, {
  required String fen,
  required String headline,
  required String detail,
  required String pgn,
  Future<void> Function(ShareParams params)? send,
}) async {
  // Every translation is read before the first await: the context must not
  // be touched again once the picture starts rendering.
  final title = tr(context, headline);
  final line = tr(context, detail);
  final subject = tr(context, 'ROK Chess');
  final caption = '$title · $line';
  final image = await renderMatchImage(fen: fen, headline: title, detail: line);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = await File(
          '${Directory.systemTemp.path}/rok-match-${DateTime.now().millisecondsSinceEpoch}.png')
      .writeAsBytes(bytes!.buffer.asUint8List());

  final params = ShareParams(
    text: '$caption\n\n$pgn',
    subject: subject,
    files: [XFile(file.path, mimeType: 'image/png')],
  );
  await (send ?? (params) => SharePlus.instance.share(params).then((_) {}))(
      params);
}
