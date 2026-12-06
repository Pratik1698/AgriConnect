import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Fails if anything that looks like a secret key is in the app source,
/// the Android project or the committed example configuration.
void main() {
  final patterns = <String, RegExp>{
    'Supabase secret key': RegExp(r'sb_secret_[A-Za-z0-9_-]{8,}'),
    'service_role reference': RegExp('service_role'),
    'JWT': RegExp(r'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.'),
  };

  const textExtensions = {
    '.dart',
    '.kt',
    '.kts',
    '.java',
    '.xml',
    '.json',
    '.properties',
    '.yaml',
    '.gradle',
  };

  bool isGenerated(String path) {
    final p = path.replaceAll(r'\', '/');
    return p.contains('/build/') ||
        p.contains('/.gradle/') ||
        p.contains('/.cxx/') ||
        p.contains('/.kotlin/');
  }

  Iterable<File> filesUnder(String dir) =>
      Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => !isGenerated(f.path))
          .where((f) => textExtensions.any(f.path.endsWith));

  final files = [
    ...filesUnder('lib'),
    ...filesUnder('android'),
    ...Directory('config')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.example.json')),
  ];

  test('there are files to scan', () {
    expect(files.length, greaterThan(10));
    expect(
      files.map((f) => f.path.replaceAll(r'\', '/')),
      contains('config/supabase.example.json'),
    );
  });

  test('no secret keys, service_role or JWTs in committed sources', () {
    final findings = <String>[];
    for (final file in files) {
      final text = file.readAsStringSync();
      patterns.forEach((name, pattern) {
        if (pattern.hasMatch(text)) findings.add('$name in ${file.path}');
      });
    }
    expect(findings, isEmpty);
  });
}
