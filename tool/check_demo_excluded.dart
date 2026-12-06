// Checks built app files for text from the demo service catalogue.
//
// Usage (from the project root), on an EXTRACTED APK folder:
//   dart run tool/check_demo_excluded.dart --expect=absent <folder>...
//   dart run tool/check_demo_excluded.dart --expect=present <folder>...
//
// Run it with --expect=absent on the extracted files of a release APK: no
// demo text may be found. Run it with --expect=present on an extracted
// demo-enabled debug APK to show that the check can find the text.
//
// The APK itself (or an AAB or ZIP) is refused: its contents are
// compressed, so searching its bytes could miss demo text. A scan is valid
// only if it includes the compiled app code: `libapp.so` (release and
// profile builds) or `kernel_blob.bin` (debug builds).
//
// Exit codes:
//   0  valid scan, and the expectation holds
//   1  valid scan, but the expectation fails (with --expect=absent: demo
//      text was found)
//   2  invalid use: bad arguments, missing path, an archive, no files, or
//      no compiled app code among the files
import 'dart:convert';
import 'dart:io';

/// Texts that exist only in the demo catalogue
/// (lib/features/discovery/data/demo_service_catalog_repository.dart).
/// A test keeps this list in step with that file.
const List<String> demoMarkers = [
  'Demo tractor rental 1',
  'Demo drone spraying 3',
  'Sample provider ',
  'demo-soil-advice-1',
  'Sample text only: weekday mornings',
];

/// File names of compiled Dart app code. A valid scan includes one.
const Set<String> compiledCodeFileNames = {'libapp.so', 'kernel_blob.bin'};

/// Extensions of archives that must be extracted before scanning.
const Set<String> archiveExtensions = {'.apk', '.aab', '.zip'};

const int exitOk = 0;
const int exitExpectationFailed = 1;
const int exitInvalidUse = 2;

void main(List<String> args) {
  exitCode = checkDemoExcluded(args, out: stdout, err: stderr);
}

/// Runs the check and returns the exit code. Messages go to [out] and
/// [err].
int checkDemoExcluded(
  List<String> args, {
  required StringSink out,
  required StringSink err,
}) {
  final expectArgs = args.where((a) => a.startsWith('--expect=')).toList();
  final unknownOptions = args.where(
    (a) => a.startsWith('--') && !a.startsWith('--expect='),
  );
  final paths = args.where((a) => !a.startsWith('--')).toList();
  final expectPresent = expectArgs.length != 1
      ? null
      : switch (expectArgs.single) {
          '--expect=absent' => false,
          '--expect=present' => true,
          _ => null,
        };
  if (expectPresent == null || unknownOptions.isNotEmpty || paths.isEmpty) {
    err.writeln(
      'Usage: dart run tool/check_demo_excluded.dart '
      '--expect=absent|present <extracted-apk-folder>...',
    );
    return exitInvalidUse;
  }

  final files = <File>[];
  for (final path in paths) {
    switch (FileSystemEntity.typeSync(path)) {
      case FileSystemEntityType.directory:
        files.addAll(
          Directory(path).listSync(recursive: true).whereType<File>(),
        );
      case FileSystemEntityType.file:
        files.add(File(path));
      default:
        err.writeln('INVALID: not found: $path');
        return exitInvalidUse;
    }
  }

  for (final file in files) {
    if (isArchive(file)) {
      err.writeln(
        'INVALID: ${file.path} is an archive (APK, AAB or ZIP). Its '
        'contents are compressed, so scanning it directly can miss demo '
        'text. Extract it into a folder first and scan that folder.',
      );
      return exitInvalidUse;
    }
  }

  if (files.isEmpty) {
    err.writeln('INVALID: no files to scan.');
    return exitInvalidUse;
  }
  final compiled = files
      .where((f) => compiledCodeFileNames.contains(_fileName(f)))
      .toList();
  if (compiled.isEmpty) {
    err.writeln(
      'INVALID: no compiled app code found (expected '
      '${compiledCodeFileNames.join(' or ')}). Scan the whole extracted '
      'APK folder.',
    );
    return exitInvalidUse;
  }

  var found = 0;
  var bytesScanned = 0;
  for (final file in files) {
    final bytes = file.readAsBytesSync();
    bytesScanned += bytes.length;
    // Latin-1 maps every byte to one character, so any byte sequence can be
    // searched as text.
    final content = latin1.decode(bytes);
    for (final marker in demoMarkers) {
      for (final (encoding, encoded) in _encodings(marker)) {
        if (content.contains(encoded)) {
          found++;
          out.writeln('FOUND "$marker" ($encoding) in ${file.path}');
        }
      }
    }
  }

  out.writeln(
    'Scanned ${files.length} files ($bytesScanned bytes), including '
    '${compiled.length} compiled app code file(s), for '
    '${demoMarkers.length} demo markers: $found found.',
  );
  final ok = expectPresent ? found > 0 : found == 0;
  out.writeln(
    ok
        ? 'OK: demo text ${expectPresent ? 'present' : 'absent'} as expected.'
        : 'FAILED: demo text ${expectPresent ? 'not found' : 'found'}.',
  );
  return ok ? exitOk : exitExpectationFailed;
}

/// Whether [file] is an archive: by extension, or by a ZIP signature
/// (`PK\x03\x04`, or `PK\x05\x06` for an empty archive).
bool isArchive(File file) {
  final name = _fileName(file).toLowerCase();
  if (archiveExtensions.any(name.endsWith)) return true;
  final RandomAccessFile handle;
  try {
    handle = file.openSync();
  } on FileSystemException {
    return false;
  }
  try {
    final head = handle.readSync(4);
    return head.length == 4 &&
        head[0] == 0x50 &&
        head[1] == 0x4B &&
        ((head[2] == 0x03 && head[3] == 0x04) ||
            (head[2] == 0x05 && head[3] == 0x06));
  } finally {
    handle.closeSync();
  }
}

String _fileName(File file) => file.uri.pathSegments.last;

/// [marker] as it may be stored: UTF-8 / one byte per character (Dart AOT
/// snapshots and kernel files) and UTF-16 little-endian.
List<(String, String)> _encodings(String marker) => [
  ('utf8', latin1.decode(utf8.encode(marker))),
  ('utf16le', marker.split('').map((c) => '$c\u0000').join()),
];
