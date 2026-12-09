import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

List<File> libFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .where((f) => !f.path.endsWith('.g.dart'))
    .where((f) => !f.path.endsWith('.freezed.dart'))
    .toList();

List<String> offenders(bool Function(File file, String line) isBad) => [
  for (final file in libFiles())
    for (final line in file.readAsLinesSync())
      if (isBad(file, line)) '${file.path}: ${line.trim()}',
];

void main() {
  test('lib has no comments', () {
    final found = offenders(
      (_, line) => RegExp(r'(^|\s)//').hasMatch(line) && !line.contains('://'),
    );
    expect(found, isEmpty);
  });

  test('no method other than build returns a Widget', () {
    final found = offenders(
      (_, line) =>
          RegExp(r'^\s+(static\s+)?Widget\s+(?!build\()\w+\(').hasMatch(line),
    );
    expect(found, isEmpty);
  });

  test('presentation and domain never import the data layer', () {
    final found = offenders(
      (file, line) =>
          (file.path.contains('/presentation/') ||
              file.path.contains('/domain/')) &&
          line.startsWith('import') &&
          RegExp(r"/data/").hasMatch(line),
    );
    expect(found, isEmpty);
  });

  test('only the composition root and router import features from core', () {
    final found = offenders(
      (file, line) =>
          file.path.startsWith('lib/core/') &&
          !file.path.endsWith('app_providers.dart') &&
          !file.path.endsWith('app_router.dart') &&
          line.startsWith('import') &&
          line.contains('features/'),
    );
    expect(found, isEmpty);
  });

  test('no print or debugPrint calls', () {
    final found = offenders(
      (_, line) => RegExp(r'\b(debugPrint|print)\(').hasMatch(line),
    );
    expect(found, isEmpty);
  });
}
