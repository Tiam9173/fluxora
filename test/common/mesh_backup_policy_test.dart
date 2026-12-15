import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  test(
    'Android cloud and device transfer cannot include mesh secrets or transaction copies',
    () {
      final manifest = XmlDocument.parse(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      );
      final app = manifest.findAllElements('application').single;
      expect(
        app.getAttribute('android:fullBackupContent'),
        '@xml/backup_rules',
      );
      expect(
        app.getAttribute('android:dataExtractionRules'),
        '@xml/data_extraction_rules',
      );
      final legacy = XmlDocument.parse(
        File(
          'android/app/src/main/res/xml/backup_rules.xml',
        ).readAsStringSync(),
      );
      final modern = XmlDocument.parse(
        File(
          'android/app/src/main/res/xml/data_extraction_rules.xml',
        ).readAsStringSync(),
      );
      for (final scope in [
        legacy.rootElement,
        ...modern.rootElement.childElements,
      ]) {
        final excludes = scope.findElements('exclude').toList();
        for (final file in [
          'FluxoraMesh.xml',
          'FlutterSecureKeyStorage:FluxoraMesh.xml',
        ]) {
          expect(
            excludes.any(
              (e) =>
                  e.getAttribute('domain') == 'sharedpref' &&
                  e.getAttribute('path') == file,
            ),
            isTrue,
          );
        }
        // Atomic writes and crash rollback snapshots have unpredictable names.
        for (final domain in ['file', 'root']) {
          expect(
            excludes.any(
              (e) =>
                  e.getAttribute('domain') == domain &&
                  e.getAttribute('path') == '.',
            ),
            true,
          );
        }
      }
    },
  );
}
