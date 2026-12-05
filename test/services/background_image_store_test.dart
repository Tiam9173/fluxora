import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/config.dart';
import 'package:fluxora/services/background_image_store.dart';

import '../support/background_fixture.dart';
import '../support/phase_acceptance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  late Directory root;
  late Completer<Directory> previous;
  final store = BackgroundImageStore();
  setUp(() async {
    previous = appPath.dataDir;
    root = await Directory.systemTemp.createTemp('fluxora_background_');
    appPath.dataDir = Completer<Directory>()..complete(root);
  });
  tearDown(() async {
    appPath.dataDir = previous;
    await root.delete(recursive: true);
  });

  test(
    'import copies and downsizes a photo independent of the source',
    () async {
      final source = File('${root.path}/source.png');
      await source.writeAsBytes(
        await backgroundFixturePng(width: 3200, height: 1600),
      );
      final name = await store.importFile(source);
      await source.delete();
      final saved = await store.file(name);
      final codec = await ui.instantiateImageCodec(await saved.readAsBytes());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 2048);
      expect(frame.image.height, 1024);
      expect(codec.frameCount, 1);
      frame.image.dispose();
      codec.dispose();
      await store.remove(name);
      expect(await saved.exists(), isFalse);
    },
  );

  test(
    'invalid or oversized input cannot replace the last valid image',
    () async {
      final name = await store.importBytes(
        await backgroundFixturePng(width: 30, height: 40),
      );
      final saved = await store.file(name);
      final before = await saved.readAsBytes();
      for (final bytes in [
        Uint8List(0),
        Uint8List.fromList([1, 2, 3]),
        Uint8List(BackgroundImageStore.maxInputBytes + 1),
      ]) {
        await expectLater(store.importBytes(bytes), throwsA(anything));
      }
      expect(await saved.readAsBytes(), before);
      expect((await saved.parent.list().toList()).length, 1);
    },
  );

  test(
    'filenames cannot escape app storage, and settings survive serialization',
    () async {
      for (final name in [
        '../secret.png',
        r'C:\secret.png',
        'https://host/image.png',
        'background-1.png/other',
      ]) {
        await expectLater(store.file(name), throwsFormatException);
        expect(
          ThemeProps.fromJson({'backgroundImage': name}).backgroundImage,
          isNull,
        );
      }
      const props = ThemeProps(
        backgroundImage: 'background-123.png',
        backgroundBlur: .4,
        backgroundShade: .6,
        backgroundCardOpacity: .75,
      );
      expect(ThemeProps.fromJson(jsonDecode(jsonEncode(props))), props);
      expect(ThemeProps.fromJson({}).backgroundImage, isNull);
      expect(const FluxoraMaterial(backgroundBlur: -1).imageBlur, 0);
      expect(const FluxoraMaterial(backgroundCardOpacity: 0).cardOpacity, .4);
      expect(FluxoraMaterial(backgroundShade: double.nan).imageShade, .35);
    },
  );
}
