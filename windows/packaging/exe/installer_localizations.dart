import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

const installerMessageKeys = {
  'ShuttingDownRunningApp': 'installerShuttingDownRunningApp',
  'ManagedHelperDetected': 'installerManagedHelperDetected',
  'HelperStateUnknown': 'installerHelperStateUnknown',
  'LegacyHelperDetected': 'installerLegacyHelperDetected',
  'RemoveUserDataPrompt': 'installerRemoveUserDataPrompt',
};

const installerLanguageNames = {
  'en': 'english',
  'zh_CN': 'chineseSimplified',
  'zh_TC': 'chineseTraditional',
  'ja': 'japanese',
  'ko': 'korean',
  'ru': 'russian',
  'fa': 'farsi',
};

/// The installer uses the same editable ARB messages as Flutter. Standard
/// wizard messages remain owned by Inno Setup's language files.
Map<String, String> installerLocaleVariables(
  Directory root,
  Map config, {
  required String helperServiceName,
}) {
  final languages = <String>[];
  final messages = <String>[];
  final seen = <String>{};
  for (final locale in config['locales'] as List) {
    final code = locale['lang'] as String;
    final name = installerLanguageNames[code];
    if (name == null || !seen.add(code)) {
      throw FormatException('Unknown or duplicate installer locale: $code');
    }
    final source = locale['file'] as String;
    final file = source.startsWith('compiler:')
        ? source
        : path.absolute(root.path, 'windows', 'packaging', 'exe', source);
    if (!source.startsWith('compiler:') && !File(file).existsSync()) {
      throw FileSystemException('Installer language file is missing', file);
    }
    languages.add('Name: "$name"; MessagesFile: "$file"');
    final arb =
        jsonDecode(
              File(
                path.join(root.path, 'arb', 'intl_$code.arb'),
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    for (final entry in installerMessageKeys.entries) {
      final value = arb[entry.value];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
          'Missing $code installer message: ${entry.value}',
        );
      }
      final rendered = value
          .replaceAll('{displayName}', config['display_name'] as String)
          .replaceAll('{helperServiceName}', helperServiceName);
      // These five messages only use plain text and named build-time values.
      // Reject leftover ICU/unknown placeholders rather than shipping raw keys.
      if (RegExp(r'[{}]').hasMatch(rendered)) {
        throw FormatException(
          'Unsupported installer placeholder: ${entry.value}',
        );
      }
      messages.add(
        '$name.${entry.key}=${rendered.replaceAll('\r\n', '\n').replaceAll('\n', '%n')}',
      );
    }
  }
  if (seen.length != installerLanguageNames.length) {
    throw const FormatException('Every supported installer locale is required');
  }
  return {
    'INSTALLER_LANGUAGES': languages.join('\n'),
    'INSTALLER_CUSTOM_MESSAGES': messages.join('\n'),
  };
}
