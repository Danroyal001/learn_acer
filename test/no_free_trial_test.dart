// Owner rule (30 Dec 2026): no free trial anywhere, and no page names a person as the owner.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp trialWording = RegExp(
  r'free trial|\btrials?\b|months? (is |are )?free|days? free|weeks? free|free month|start free|try (it )?free|free for (\d|one|two|three)\b',
  caseSensitive: false,
);
final RegExp personAsOwner = RegExp(r'(©|copyright|made by)[^\n]{0,40}daniel', caseSensitive: false);

void main() {
  test('no free trial wording and no personal copyright in shipped sources', () {
    final List<String> offenders = <String>[];
    for (final String folder in <String>['lib', 'web', 'assets']) {
      final Directory directory = Directory(folder);
      if (!directory.existsSync()) continue;
      for (final FileSystemEntity entity in directory.listSync(recursive: true)) {
        if (entity is! File || !RegExp(r'\.(dart|html|json|md|yaml)$').hasMatch(entity.path)) continue;
        for (final (int index, String line) in entity.readAsLinesSync().indexed) {
          if (trialWording.hasMatch(line) || personAsOwner.hasMatch(line)) offenders.add('${entity.path}:${index + 1}: ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
