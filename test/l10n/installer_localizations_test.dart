import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_engine/liquid_engine.dart';
import 'package:yaml/yaml.dart';

import '../../tool/l10n_audit.dart' as audit;
import '../../windows/packaging/exe/installer_localizations.dart';

void main() {
  final root = Directory.current;
  final config =
      loadYaml(
            File('windows/packaging/exe/make_config.yaml').readAsStringSync(),
          )
          as Map;
  test(
    'installer renders all seven ARB locales and preserves safety commands',
    () async {
      expect(audit.auditWindowsInstaller(root), isEmpty);
      for (final helper in [
        'FluxoraHelperService',
        'FluxoraDevHelperService',
      ]) {
        final variables = installerLocaleVariables(
          root,
          config,
          helperServiceName: helper,
        );
        final messages = variables['INSTALLER_CUSTOM_MESSAGES']!;
        expect(messages.split('\n'), hasLength(35));
        for (final name in installerLanguageNames.values) {
          expect(variables['INSTALLER_LANGUAGES'], contains('Name: "$name";'));
          for (final key in installerMessageKeys.keys) {
            expect(messages, contains('$name.$key='));
          }
        }
        expect(RegExp('sc stop $helper').allMatches(messages), hasLength(7));
        expect(RegExp('sc delete $helper').allMatches(messages), hasLength(7));
        expect(messages, isNot(contains('{helperServiceName}')));
        expect(messages, isNot(contains('{displayName}')));
        expect(
          File('windows/packaging/exe/Farsi.isl').readAsStringSync(),
          contains('RightToLeft=yes'),
        );
      }
      // Optional compiler fixture: no real application, helper or installer runs.
      final output = Platform.environment['FLUXORA_INSTALLER_ACCEPTANCE'];
      if (output == null) return;
      final source = Directory('$output/fixture')..createSync(recursive: true);
      File(
        '${source.path}/LICENSE',
      ).writeAsStringSync('Compiler-only fixture; not a product installer.');
      File(
        '${source.path}/Fluxora.exe',
      ).writeAsStringSync('Non-executable test fixture.');
      final context = Context.create();
      context.variables = {
        'APP_ID': 'FluxoraL10nCompilerFixture',
        'APP_VERSION': '0.0.0',
        'DISPLAY_NAME': 'Fluxora L10n Fixture',
        'PUBLISHER_NAME': 'Fluxora',
        'PUBLISHER_URL': 'https://github.com/Tiam9173/fluxora',
        'SOURCE_DIR': source.absolute.path,
        'INSTALL_DIR_NAME': '{autopf64}\\Fluxora L10n Fixture',
        'OUTPUT_BASE_FILENAME': 'DO-NOT-INSTALL-l10n-fixture',
        'SETUP_ICON_FILE': File(
          'windows/runner/resources/app_icon.ico',
        ).absolute.path,
        'EXECUTABLE_NAME': 'Fluxora.exe',
        'CORE_EXECUTABLE_NAME': 'FluxoraCore.exe',
        'HELPER_EXECUTABLE_NAME': 'FluxoraHelperService.exe',
        'HELPER_SERVICE_NAME': 'FluxoraHelperService',
        'TASK_NAME': 'Fluxora L10n Fixture',
        'PRIVILEGES_REQUIRED': 'admin',
        'ARCH': 'x64',
        'CREATE_DESKTOP_ICON': true,
        ...installerLocaleVariables(
          root,
          config,
          helperServiceName: 'FluxoraHelperService',
        ),
      };
      final template = Template.parse(
        context,
        Source.fromString(
          File('windows/packaging/exe/inno_setup.iss').readAsStringSync(),
        ),
      );
      final rendered = await template.render(context);
      expect(rendered, isNot(contains('{{')));
      File(
        '$output/compiler-fixture.iss',
      ).writeAsBytesSync(utf8.encode('\uFEFF$rendered'));
    },
  );

  test(
    'installer rejects missing languages instead of silently using English',
    () {
      expect(
        () => installerLocaleVariables(root, {
          ...config,
          'locales': (config['locales'] as List).take(2).toList(),
        }, helperServiceName: 'FluxoraHelperService'),
        throwsFormatException,
      );
      expect(
        () => installerLocaleVariables(root, {
          ...config,
          'locales': [...config['locales'] as List, config['locales'][0]],
        }, helperServiceName: 'FluxoraHelperService'),
        throwsFormatException,
      );
    },
  );
}
