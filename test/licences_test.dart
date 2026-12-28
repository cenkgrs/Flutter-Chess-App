import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // An ad SDK and a GPL component cannot ship in one binary, and 1.4 ships
  // the SDK. A dependency that brings the licence back has to fail here.
  test('no dependency is under the GPL', () {
    final config = File('.dart_tool/package_config.json').readAsStringSync();
    final roots = RegExp(r'"rootUri": "([^"]+)"').allMatches(config);
    final base = Directory('.dart_tool').absolute.uri;
    final offenders = <String>[];
    for (final match in roots) {
      final root = base.resolve('${match[1]!}/');
      final licence = File.fromUri(root.resolve('LICENSE'));
      if (!licence.existsSync()) continue;
      if (licence.readAsStringSync().contains('GNU GENERAL PUBLIC LICENSE')) {
        offenders.add(match[1]!);
      }
    }
    expect(roots, isNotEmpty);
    expect(offenders, isEmpty);
  });
}
