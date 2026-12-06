import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_demo_excluded.dart';

/// Builds folders laid out like extracted APKs in a temporary directory.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('demo_check_'));
  tearDown(() => temp.deleteSync(recursive: true));

  File write(String relative, List<int> bytes) {
    final file = File('${temp.path}/$relative')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    return file;
  }

  String folder(String relative) {
    final dir = Directory('${temp.path}/$relative')
      ..createSync(recursive: true);
    return dir.path;
  }

  /// Bytes standing in for compiled app code, with [text] inside.
  List<int> compiled(String text) => [
    0x7F, 0x45, 0x4C, 0x46, 0, 1, // ELF-like header
    ...latin1.encode('app code '),
    ...utf8.encode(text),
    0, 0, 0,
  ];

  /// An extracted release APK: three ABIs, other files, no demo text.
  String releaseFolder() {
    for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']) {
      write('release/lib/$abi/libapp.so', compiled('Price decided'));
    }
    write('release/AndroidManifest.xml', [1, 2, 3]);
    write('release/classes.dex', latin1.encode('dex\n035'));
    write(
      'release/assets/flutter_assets/assets/locations/locations.json',
      utf8.encode('{"formatVersion": 1}'),
    );
    return '${temp.path}/release';
  }

  /// An extracted demo debug APK: demo text in the kernel.
  String debugDemoFolder() {
    write(
      'debug/assets/flutter_assets/kernel_blob.bin',
      compiled('x Demo tractor rental 1 y'),
    );
    write('debug/classes.dex', [9, 9, 9]);
    return '${temp.path}/debug';
  }

  /// Runs the check; returns the exit code and everything printed.
  (int, String) run(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = checkDemoExcluded(args, out: out, err: err);
    return (code, '$out$err');
  }

  /// The start of a real ZIP entry ("local file header").
  final zipBytes = [0x50, 0x4B, 0x03, 0x04, 20, 0, 0, 0, 8, 0];

  group('valid scans', () {
    test('1. extracted release folder without demo text -> 0', () {
      final (code, output) = run(['--expect=absent', releaseFolder()]);
      expect(code, exitOk, reason: output);
      expect(output, contains('3 compiled app code file(s)'));
      expect(output, contains('OK: demo text absent'));
    });

    test('2. extracted debug folder with demo text -> 1', () {
      final (code, output) = run(['--expect=absent', debugDemoFolder()]);
      expect(code, exitExpectationFailed, reason: output);
      expect(output, contains('FOUND "Demo tractor rental 1" (utf8)'));
      expect(output, contains('FAILED'));
    });

    test('the same debug folder with --expect=present -> 0', () {
      final (code, _) = run(['--expect=present', debugDemoFolder()]);
      expect(code, exitOk);
    });

    test('a release folder with --expect=present -> 1', () {
      final (code, _) = run(['--expect=present', releaseFolder()]);
      expect(code, exitExpectationFailed);
    });

    test('demo text stored as UTF-16 is found', () {
      write('utf16/lib/x86_64/libapp.so', [
        ...compiled(''),
        for (final c in 'Sample provider G'.codeUnits) ...[c, 0],
      ]);
      final (code, output) = run(['--expect=absent', '${temp.path}/utf16']);
      expect(code, exitExpectationFailed, reason: output);
      expect(output, contains('(utf16le)'));
    });

    test('demo text in a non-code file of a valid folder is found', () {
      final dir = releaseFolder();
      write(
        'release/assets/flutter_assets/extra.txt',
        utf8.encode('demo-soil-advice-1'),
      );
      final (code, _) = run(['--expect=absent', dir]);
      expect(code, exitExpectationFailed);
    });

    test('a single compiled code file may be scanned', () {
      final file = write('one/libapp.so', compiled('nothing here'));
      final (code, _) = run(['--expect=absent', file.path]);
      expect(code, exitOk);
    });
  });

  group('invalid input -> 2, never success', () {
    test('3. an APK supplied directly', () {
      final apk = write('app-release.apk', zipBytes);
      final (code, output) = run(['--expect=absent', apk.path]);
      expect(code, exitInvalidUse);
      expect(output, contains('is an archive'));
      expect(output, contains('Extract it into a folder first'));
    });

    test('3b. an APK without ZIP bytes is refused by its extension', () {
      final apk = write('odd.APK', [1, 2, 3, 4]);
      expect(run(['--expect=absent', apk.path]).$1, exitInvalidUse);
    });

    test('4. a ZIP file supplied directly', () {
      final zip = write('bundle.zip', zipBytes);
      expect(run(['--expect=absent', zip.path]).$1, exitInvalidUse);
    });

    test('4b. an AAB supplied directly', () {
      final aab = write('app-release.aab', zipBytes);
      expect(run(['--expect=absent', aab.path]).$1, exitInvalidUse);
    });

    test('4c. a ZIP detected by its signature, whatever its name', () {
      final renamed = write('app-release.bin', zipBytes);
      expect(run(['--expect=absent', renamed.path]).$1, exitInvalidUse);
      final empty = write('empty.dat', [0x50, 0x4B, 0x05, 0x06, 0, 0]);
      expect(run(['--expect=absent', empty.path]).$1, exitInvalidUse);
    });

    test('4d. an archive inside the scanned folder', () {
      final dir = releaseFolder();
      write('release/assets/nested.zip', zipBytes);
      expect(run(['--expect=absent', dir]).$1, exitInvalidUse);
    });

    test('5. an empty folder', () {
      final (code, output) = run(['--expect=absent', folder('empty')]);
      expect(code, exitInvalidUse);
      expect(output, contains('no files to scan'));
    });

    test('6. a folder without libapp.so or kernel_blob.bin', () {
      write('partial/classes.dex', [1, 2, 3]);
      write('partial/assets/flutter_assets/AssetManifest.bin', [4, 5, 6]);
      final (code, output) = run(['--expect=absent', '${temp.path}/partial']);
      expect(code, exitInvalidUse);
      expect(output, contains('no compiled app code found'));
    });

    test('6b. a similarly named file is not compiled code', () {
      write('similar/lib/libapp.so.txt', [1]);
      write('similar/kernel_blob.bin.bak', [1]);
      expect(
        run(['--expect=absent', '${temp.path}/similar']).$1,
        exitInvalidUse,
      );
    });

    test('7. a missing path', () {
      final (code, output) = run([
        '--expect=absent',
        '${temp.path}/does-not-exist',
      ]);
      expect(code, exitInvalidUse);
      expect(output, contains('not found'));
    });

    test('7b. one missing path among valid ones', () {
      final dir = releaseFolder();
      expect(
        run(['--expect=absent', dir, '${temp.path}/nope']).$1,
        exitInvalidUse,
      );
    });

    test('7c. bad or missing arguments', () {
      final dir = releaseFolder();
      for (final args in [
        <String>[],
        ['--expect=absent'],
        [dir],
        ['--expect=maybe', dir],
        ['--expect=absent', '--expect=present', dir],
        ['--expect=absent', '--fast', dir],
      ]) {
        expect(run(args).$1, exitInvalidUse, reason: '$args');
      }
    });

    test('8. success is never reported without scanning compiled code', () {
      // Every invalid case above prints no "OK" line.
      write('nocode/readme.txt', utf8.encode('hello'));
      for (final args in [
        ['--expect=absent', folder('empty2')],
        ['--expect=absent', '${temp.path}/nocode'],
        ['--expect=absent', write('x.apk', zipBytes).path],
      ]) {
        final (code, output) = run(args);
        expect(code, isNot(exitOk), reason: '$args');
        expect(output, isNot(contains('OK:')), reason: '$args');
      }
    });
  });

  test('the command line sets the process exit code', () async {
    // End to end through `dart run`, as CONTRIBUTING.md documents it.
    Future<int> exitOf(List<String> paths) async {
      final result = await Process.run('dart', [
        'run',
        'tool/check_demo_excluded.dart',
        '--expect=absent',
        ...paths,
      ], runInShell: true);
      return result.exitCode;
    }

    expect(await exitOf([releaseFolder()]), exitOk);
    expect(await exitOf([debugDemoFolder()]), exitExpectationFailed);
    expect(await exitOf([write('a.apk', zipBytes).path]), exitInvalidUse);
    expect(await exitOf([folder('empty3')]), exitInvalidUse);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
