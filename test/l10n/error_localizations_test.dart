import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/backup_archive.dart';
import 'package:fluxora/common/dav_client.dart';
import 'package:fluxora/common/localized_error.dart';
import 'package:fluxora/common/string.dart';
import 'package:fluxora/l10n/l10n.dart';

const _locales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('zh', 'TC'),
  Locale('ja'),
  Locale('ko'),
  Locale('ru'),
  Locale('fa'),
];

Set<String> _literalExceptions(String path, String type) {
  final source = File(path).readAsStringSync();
  return RegExp(
    "(?:throw\\s+)?(?:const\\s+)?$type\\(\\s*'([^']*)'\\s*,?\\s*\\)",
  ).allMatches(source).map((match) {
    // The exit diagnostic has a numeric runtime argument. Instantiate it for
    // this source-derived fixture; other unknown templates still fail coverage.
    return match[1]!.replaceAll(r'$code', '23');
  }).toSet();
}

BackupValidationException _backupFailure(void Function() action) {
  try {
    action();
  } on BackupValidationException catch (error) {
    return error;
  }
  throw TestFailure('The invalid backup was accepted.');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'profile, network and settings failures have localized summaries',
    () async {
      const messages = [
        'Existing profile must be a configuration map',
        'Existing profile is not valid YAML; no nodes were saved',
        'Invalid node overrides',
        'Unable to persist node overrides',
        'Unable to save quick control settings',
        'Unable to save tile long-press preference',
        'Failed to save script selection',
        'Invalid User-Agent header',
        'Decompressed response exceeds 64 MiB',
        'HTTP response body exceeds 64 MiB',
        'Empty HTTP response body',
        'Invalid gzip response',
        'Invalid gzip response: fixture decoder detail',
        'Invalid deflate response: fixture decoder detail',
        'Truncated gzip response',
        'Invalid local controller endpoint',
        'Invalid local dashboard endpoint',
        'WARP registration unavailable',
        'Invalid Android Private DNS hostname',
        'Cannot save background settings',
        'Android VPN stop was not acknowledged',
        'Android service is unavailable',
        'Android service IPC is not connected',
        'Android service IPC failed after 3 attempts',
        'Unable to reconnect to the VPN service',
        'Android service initialization was not acknowledged',
        'Could not initialize the core configuration directory',
        'Invalid provider',
        'Unnamed provider node',
        'Duplicate provider node name',
        'Unknown group provider',
      ];
      final english = <String, String?>{};
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        for (final message in messages) {
          final error = FormatException(message);
          final text = localizedOwnedError(error, AppLocalizations.current);
          expect(text, isNotNull, reason: '$locale: $message');
          if (message.startsWith('Invalid gzip response: ') ||
              message.startsWith('Invalid deflate response: ')) {
            expect(text, contains('fixture decoder detail'));
            expect(
              text,
              contains(AppLocalizations.current.uiErrorCompressedResponse),
            );
          }
          expect(error.formatErrorLog, error.toString());
          if (locale.languageCode == 'en') {
            english[message] = text;
          } else {
            expect(text, isNot(english[message]), reason: '$locale: $message');
          }
        }
        expect(
          localizedOwnedError(
            const HttpException('WARP registration unavailable'),
            AppLocalizations.current,
          ),
          AppLocalizations.current.domainWarpApplyFailed,
        );
      }
    },
  );

  test(
    'WebDAV errors follow the current locale without altering raw errors',
    () async {
      final errors = [
        const SocketException('fixture offline'),
        Exception('401 Unauthorized'),
        Exception('403 Forbidden'),
        Exception('404 Not Found'),
        TimeoutException('fixture timeout'),
        Exception('507 Insufficient Storage'),
        Exception('Could not store a new backup after 3 attempts'),
      ];
      final original = errors.map((error) => error.toString()).toList();
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        final reasons = [
          l10n.uiErrorDavNetwork,
          l10n.uiErrorDavAuthentication,
          l10n.uiErrorDavPermission,
          l10n.uiErrorDavMissingBackup,
          l10n.uiErrorDavTimeout,
          l10n.uiErrorDavStorage,
          l10n.uiErrorDavStoreUnconfirmed('3'),
        ];
        for (final operation in {
          'backup': l10n.backup,
          'recovery': l10n.recovery,
          'list': l10n.list,
          'delete': l10n.delete,
        }.entries) {
          for (var i = 0; i < errors.length; i++) {
            expect(
              localizedWebDavFailure(operation.key, errors[i], l10n),
              l10n.uiErrorDavOperation(reasons[i], operation.value),
            );
            expect(errors[i].toString(), original[i]);
          }
        }
        final unknown = StateError('fixture unrecognized server response');
        expect(
          localizedWebDavFailure('backup', unknown, l10n),
          l10n.uiErrorDavOperation(unknown.toString(), l10n.backup),
        );
      }
    },
  );

  test(
    'offline MRS failure translates its navigation while retaining diagnostics',
    () async {
      const raw =
          'MRS rules are not cached. Connect to the Internet and download MRS in Settings > Resources, then retry.';
      const error = FormatException(raw);
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        expect(
          error.formatError,
          l10n.uiErrorMrsNotCached(l10n.resources, l10n.settings),
        );
        expect(error.formatErrorLog, error.toString());
        expect(
          localizedOwnedError(const FormatException('$raw (fixture)'), l10n),
          isNull,
        );
      }
    },
  );

  test(
    'all owned backup failures and inspection findings translate in seven locales',
    () async {
      final messages = {
        for (final path in [
          'lib/common/backup_archive.dart',
          'lib/common/backup_transaction.dart',
          'lib/controller.dart',
        ])
          ..._literalExceptions(path, 'BackupValidationException'),
        for (final match in RegExp(
          r"problem\(\s*'[^']+',\s*'([^']+)'",
        ).allMatches(File('lib/common/backup_archive.dart').readAsStringSync()))
          match[1]!,
      };
      // Coverage is read from the throw sites, so adding a validation failure
      // requires giving it a UI translation without changing its raw contract.
      expect(messages.length, greaterThan(50));
      await AppLocalizations.load(_locales.first);
      final english = {
        for (final message in messages)
          message: localizedOwnedError(
            BackupValidationException(message),
            AppLocalizations.current,
          ),
      };
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        for (final message in messages) {
          final error = BackupValidationException(message);
          final translated = localizedOwnedError(error, l10n);
          expect(translated, isNotNull, reason: '$locale: $message');
          expect(error.formatError, translated, reason: '$locale: $message');
          expect(error.toString(), message);
          expect(error.formatErrorLog, message);
          if (locale != _locales.first) {
            expect(
              translated,
              isNot(english[message]),
              reason: '$locale: $message',
            );
          }
        }
      }
    },
  );

  test(
    'real malformed backups expose a localized failure without changing validation',
    () async {
      final noConfig = Archive()
        ..addFile(ArchiveFile.bytes('.fluxora_marker', utf8.encode('fluxora')));
      final damagedConfig = Archive()
        ..addFile(ArchiveFile.bytes('config.json', utf8.encode('{')));
      final failures = [
        _backupFailure(() => inspectBackup([])),
        _backupFailure(() => inspectBackup([0, 1, 2, 3])),
        _backupFailure(() => inspectBackup(ZipEncoder().encode(noConfig))),
        _backupFailure(() => inspectBackup(ZipEncoder().encode(damagedConfig))),
        _backupFailure(() => safeBackupPath('../config.json')),
        _backupFailure(() => safeBackupPath('profiles/CON.yaml')),
      ];
      expect(failures.map((error) => error.message), [
        'Backup is empty or exceeds 128 MiB.',
        'Invalid backup entry count.',
        'Backup config.json is missing.',
        'Backup is damaged or has invalid structure.',
        'Unsafe path in backup.',
        'Unsafe path in backup.',
      ]);
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        expect(failures.map((error) => error.formatError), [
          l10n.uiErrorBackupEmptyOrTooLarge,
          l10n.uiErrorBackupEntryCount,
          l10n.uiErrorBackupMissingConfig,
          l10n.uiErrorBackupDamaged,
          l10n.uiErrorBackupUnsafePath,
          l10n.uiErrorBackupUnsafePath,
        ]);
      }
    },
  );

  test('owned core failures translate without changing log evidence', () async {
    final errors = <Object>[
      for (final path in [
        'lib/clash/core.dart',
        'lib/clash/service.dart',
        'lib/clash/interface.dart',
      ]) ...[
        for (final message in _literalExceptions(path, 'StateError'))
          StateError(message),
        for (final message in _literalExceptions(path, 'TimeoutException'))
          TimeoutException(message),
        for (final message in _literalExceptions(path, 'FormatException'))
          FormatException(message),
      ],
      StateError('Core configuration was not applied'),
      StateError('Core proxy groups are unavailable'),
      StateError('Android VPN service did not confirm shutdown'),
      StateError('Core did not acknowledge initialization'),
      StateError('Core did not acknowledge state synchronization'),
      StateError('Core did not become ready within 5000 ms'),
      StateError('Core exited before readiness (code 23)'),
      StateError('Core exited before readiness (code -9)'),
      StateError('Speed test unavailable'),
      StateError(
        'Android Private DNS is unavailable. Reconnect the network and retry; '
        'keep Private DNS enabled.',
      ),
      Exception('Empty delay response'),
    ];
    expect(errors.length, greaterThan(25));
    await AppLocalizations.load(_locales.first);
    final english = [
      for (final error in errors)
        localizedOwnedError(error, AppLocalizations.current),
    ];
    for (final locale in _locales) {
      await AppLocalizations.load(locale);
      for (var i = 0; i < errors.length; i++) {
        final error = errors[i];
        final translated = localizedOwnedError(error, AppLocalizations.current);
        expect(translated, isNotNull, reason: '$locale: $error');
        expect(error.formatError, translated, reason: '$locale: $error');
        expect(error.formatErrorLog, error.toString());
        if (locale != _locales.first) {
          expect(translated, isNot(english[i]), reason: '$locale: $error');
        }
      }
    }
  });

  test(
    'icon and resource validation errors are localized in every locale',
    () async {
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        final cases = <(Object, String)>[
          (
            const FormatException('Invalid launcher icon response'),
            l10n.uiErrorLauncherIconResponse,
          ),
          (
            StateError('Unable to save icon selection'),
            l10n.uiErrorSaveIconSettings,
          ),
          (StateError('Icon rollback failed'), l10n.uiErrorRestoreIconSettings),
          (
            PlatformException(code: 'ICON_CHANGE_FAILED'),
            l10n.uiErrorChangeLauncherIcon,
          ),
          (
            PlatformException(code: 'NOTIFICATION_ICON_FAILED'),
            l10n.uiErrorUpdateNotificationIcon,
          ),
          (
            StateError('Notification icon update failed'),
            l10n.uiErrorUpdateNotificationIcon,
          ),
          (
            StateError('Unable to save notification icon'),
            l10n.uiErrorSaveIconSettings,
          ),
          (
            const FormatException('Icon collection exceeds 2 MiB'),
            l10n.uiErrorIconCollectionTooLarge,
          ),
          (
            const FormatException('Invalid url'),
            l10n.profileUrlInvalidValidationDesc,
          ),
        ];

        for (final (error, expected) in cases) {
          expect(
            localizedOwnedError(error, l10n),
            expected,
            reason: '$locale: $error',
          );
          expect(error.formatError, expected, reason: '$locale: $error');
          expect(error.formatErrorLog, error.toString());
        }
      }
    },
  );

  test(
    'all icon collection parser diagnostics have translations and retain raw logs',
    () async {
      final messages = _literalExceptions(
        'lib/common/icon_collection.dart',
        'FormatException',
      );
      expect(messages.length, greaterThanOrEqualTo(9));
      final english = <String, String?>{};
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        for (final message in messages) {
          final error = FormatException(message);
          final translated = localizedOwnedError(
            error,
            AppLocalizations.current,
          );
          expect(translated, isNotNull, reason: '$locale: $message');
          expect(error.formatErrorLog, error.toString());
          if (locale == _locales.first) {
            english[message] = translated;
          } else {
            expect(
              translated,
              isNot(english[message]),
              reason: '$locale: $message',
            );
          }
        }
      }
    },
  );

  test(
    'technical payloads and uncertainty remain visible after translation',
    () async {
      final timeout = TimeoutException(
        'Core did not acknowledge configuration update',
        const Duration(seconds: 9),
      );
      const format = FormatException(
        'Missing backup config.json',
        'fixture',
        2,
      );
      const previous =
          'Previous helper core not confirmed stopped; refusing to start another';
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        expect(
          timeout.formatError,
          '${l10n.uiErrorCoreConfigUpdate}\n$timeout',
        );
        expect(
          format.formatError,
          '${l10n.uiErrorBackupMissingConfig}\n$format',
        );
        expect(
          StateError(previous).formatError,
          '${l10n.uiErrorPreviousCoreRunning}\n$previous',
        );
        expect(timeout.formatErrorLog, timeout.toString());
        expect(format.formatErrorLog, format.toString());
        expect(
          StateError('Core did not become ready within 12345 ms').formatError,
          l10n.uiErrorCoreReadyTimeout('12345'),
        );
        expect(
          const BackupValidationException(
            'A profile exceeds 32 MiB.',
          ).formatError,
          l10n.uiErrorBackupItemLimit(l10n.profile, '32 MiB'),
        );
        expect(
          const BackupValidationException(
            'A provider cache exceeds 32 MiB.',
          ).formatError,
          l10n.uiErrorBackupItemLimit(
            '${l10n.providers} · ${l10n.uiCache}',
            '32 MiB',
          ),
        );
      }
    },
  );

  test(
    'macOS authorization recovery hint is localized in every locale',
    () async {
      await AppLocalizations.load(_locales.first);
      final english = AppLocalizations.current.uiErrorMacCoreAuthorization(
        'mihomo',
        'Fluxora',
      );
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final message = AppLocalizations.current.uiErrorMacCoreAuthorization(
          'mihomo',
          'Fluxora',
        );
        expect(message, contains('mihomo'), reason: '$locale');
        expect(message, contains('Fluxora'), reason: '$locale');
        expect(
          message,
          contains('xattr -dr com.apple.quarantine'),
          reason: '$locale',
        );
        if (locale != _locales.first) {
          expect(message, isNot(english), reason: '$locale');
        }
      }
    },
  );

  test(
    'unknown errors, user text and near matches are not rewritten',
    () async {
      const messages = [
        'User node: Core proxy groups are unavailable',
        'Core proxy groups are unavailable for my node',
        'Bad state: Core proxy groups are unavailable',
        'Core did not become ready within -1 ms',
        'Core did not become ready within 5.0 ms',
        'Core did not become ready within 5000 ms\n',
        'Core did not become ready within 5000 ms; token=fixture',
        'Core exited before readiness (code 23); token=fixture',
        'Core exited before readiness (code 23)\n',
        'Backup config.json is missing. token=fixture',
        '恢复失败：用户命名的节点',
        'https://example.test/Core%20proxy%20groups%20are%20unavailable',
      ];
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        for (final message in messages) {
          expect(localizedOwnedError(message, l10n), isNull);
          expect(localizedOwnedError(StateError(message), l10n), isNull);
          expect(message.formatError, message);
          expect(StateError(message).formatError, message);
        }
        final unrelatedException = Exception(
          'Core proxy groups are unavailable',
        );
        expect(localizedOwnedError(unrelatedException, l10n), isNull);
        expect(unrelatedException.formatError, unrelatedException.toString());
      }
    },
  );

  test(
    'dynamic startup failures preserve user labels and follow current locale',
    () async {
      const name = 'Example "node"\n東京';
      final aggregate = StateError(
        'Aggregate "$name" has no source subscription',
      );
      final script = StateError('Script "$name" has no saved content');
      const dialer = FormatException('Unknown aggregate dialer target: $name');
      for (final locale in _locales) {
        await AppLocalizations.load(locale);
        final l10n = AppLocalizations.current;
        expect(aggregate.formatError, '${l10n.aggregateSourceMissing}: $name');
        expect(script.formatError, l10n.uiScriptContentMissing(name));
        expect(dialer.formatError, l10n.domainNodeMissing(name));
        for (final error in [aggregate, script, dialer]) {
          expect(error.formatErrorLog, error.toString());
        }
        expect(localizedOwnedError(aggregate.message, l10n), isNull);
        expect(
          localizedOwnedError(StateError('${script.message} extra'), l10n),
          isNull,
        );
      }
    },
  );
}
