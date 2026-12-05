import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../windows/packaging/exe/portable_zip.dart';

void main() {
  group('Windows portable archive', () {
    late Directory temporary;
    late Directory source;
    late File target;

    setUp(() async {
      temporary = await Directory.systemTemp.createTemp('fluxora_zip_test_');
      source = await Directory("${temporary.path}/source's 中文").create();
      target = File("${temporary.path}/portable's 中文.zip");
    });

    tearDown(() async {
      await temporary.delete(recursive: true);
    });

    test(
      'preserves the portable marker, nested paths and every byte',
      () async {
        final files = <String, List<int>>{
          '.portable': '# Fluxora Portable Mode\n'.codeUnits,
          'LICENSE': 'license fixture'.codeUnits,
          'data/flutter_assets/中文.bin': List.generate(4096, (i) => i % 256),
        };
        for (final entry in files.entries) {
          final file = File('${source.path}/${entry.key}');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(entry.value);
        }
        await createPortableZip(source, target);
        final archive = ZipDecoder().decodeBytes(await target.readAsBytes());
        final actual = {
          for (final file in archive)
            if (file.isFile) file.name.replaceAll('\\', '/'): file.content,
        };
        expect(actual, files);
      },
    );

    test('rebuilding does not retain files from a previous archive', () async {
      final old = await File('${source.path}/old.txt').writeAsString('old');
      await createPortableZip(source, target);
      await old.delete();
      await File('${source.path}/new.txt').writeAsString('new');
      await createPortableZip(source, target);
      final archive = ZipDecoder().decodeBytes(await target.readAsBytes());
      expect(
        archive.files.where((file) => file.isFile).map((file) => file.name),
        ['new.txt'],
      );
    });

    test('failure never leaves a stale package reported as success', () async {
      await target.writeAsString('stale partial archive');
      await expectLater(
        createPortableZip(Directory('${temporary.path}/missing'), target),
        throwsA(isA<ProcessException>()),
      );
      expect(await target.exists(), isFalse);
    });
  }, skip: !Platform.isWindows);
}
