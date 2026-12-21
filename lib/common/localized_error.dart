import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fluxora/l10n/l10n.dart';

import 'backup_archive.dart';

/// Translates only complete, application-owned diagnostics at the UI boundary.
/// Unknown messages and technical payloads are never searched or rewritten.
/// Logs must continue to use the original error instead of this function.
String? localizedOwnedError(Object error, AppLocalizations l10n) {
  if (error case PlatformException()) {
    final summary = switch (error.code) {
      'ICON_CHANGE_FAILED' => l10n.uiErrorChangeLauncherIcon,
      'ICON_QUERY_FAILED' => l10n.uiErrorLauncherIconResponse,
      'NOTIFICATION_ICON_FAILED' => l10n.uiErrorUpdateNotificationIcon,
      _ => null,
    };
    if (summary == null) return null;
    return error.message == null && error.details == null
        ? summary
        : '$summary\n$error';
  }

  final message = switch (error) {
    StateError value => value.message,
    TimeoutException value => value.message,
    HttpException value => value.message,
    FormatException value => value.message,
    BackupValidationException value => value.message,
    String() => error,
    _ => null,
  };
  if (message == null) {
    // Dart's plain Exception exposes no message field. Match this one complete
    // application-owned exception; do not strip prefixes from arbitrary data.
    return error is Exception &&
            error.toString() == 'Exception: Empty delay response'
        ? l10n.uiErrorDelayEmpty
        : null;
  }

  final translated = switch (message) {
    'Invalid subscription document' => l10n.formatError,
    'Existing profile must be a configuration map' ||
    'Existing profile is not valid YAML; no nodes were saved' =>
      l10n.uiErrorProfileYaml,
    'Invalid node overrides' => l10n.uiErrorNodeOverrides,
    'Unable to persist node overrides' => l10n.uiErrorSaveNodeOverrides,
    'Unable to save quick control settings' ||
    'Unable to save tile long-press preference' ||
    'Failed to save script selection' ||
    'Cannot save background settings' =>
      l10n.uiSettingsCouldNotBeSavedPleaseRetry,
    'Invalid User-Agent header' => l10n.profileUserAgentInvalid,
    'Decompressed response exceeds 64 MiB' ||
    'HTTP response body exceeds 64 MiB' => l10n.uiErrorResponseTooLarge,
    'Empty HTTP response body' => l10n.uiErrorResponseEmpty,
    'Invalid gzip response' ||
    'Truncated gzip response' => l10n.uiErrorCompressedResponse,
    'Invalid local controller endpoint' ||
    'Invalid local dashboard endpoint' => l10n.uiErrorControllerEndpoint,
    'WARP registration unavailable' => l10n.domainWarpApplyFailed,
    'Invalid Android Private DNS hostname' =>
      l10n.uiErrorPrivateDnsHostnameInvalid,
    'Android service is unavailable' ||
    'Android service IPC is not connected' ||
    'Android service IPC failed after 3 attempts' ||
    'Unable to reconnect to the VPN service' =>
      l10n.uiAndroidServiceUnavailable,
    'Android service initialization was not acknowledged' =>
      l10n.uiAndroidServiceInitFailed,
    'Could not initialize the core configuration directory' =>
      l10n.uiCoreDirectoryUnavailable,
    'Invalid provider' ||
    'Unnamed provider node' ||
    'Duplicate provider node name' ||
    'Unknown group provider' => '${l10n.uiProviderInvalid}\n$message',
    'WARP response too large' ||
    'Invalid WARP response' => l10n.domainWarpRegistrationInvalid,
    'Android VPN stop was not acknowledged' =>
      l10n.uiErrorAndroidStopUnconfirmed,
    'Invalid launcher icon response' => l10n.uiErrorLauncherIconResponse,
    'Unable to save icon selection' ||
    'Unable to save notification icon' => l10n.uiErrorSaveIconSettings,
    'Icon rollback failed' => l10n.uiErrorRestoreIconSettings,
    'Notification icon update failed' => l10n.uiErrorUpdateNotificationIcon,
    'Icon collection exceeds 2 MiB' => l10n.uiErrorIconCollectionTooLarge,
    'Resolve the stored icon-set error before importing' =>
      l10n.uiErrorIconCollectionStorage,
    'Expected {name, icons: [{name, url}]}' => l10n.uiErrorIconCollectionFormat,
    'Expected 1–10000 icons' => l10n.uiErrorIconCount,
    'Each icon needs a name and URL' ||
    'Invalid icon name or HTTP(S) URL' => l10n.uiErrorIconEntry,
    'Expected an HTTP(S) URL' => l10n.uiErrorIconUrl,
    'Expected at most 8 imported icon collections' ||
    'At most 8 imported collections' => l10n.uiErrorIconCollectionCount,
    'Collection names must be unique' => l10n.uiASetWithThisNameAlreadyExists,
    'Imported collections exceed 8 MiB' => l10n.uiErrorIconCollectionTotal,
    'Invalid url' => l10n.profileUrlInvalidValidationDesc,
    'Unsafe path in backup.' => l10n.uiErrorBackupUnsafePath,
    'Backup is empty or exceeds 128 MiB.' => l10n.uiErrorBackupEmptyOrTooLarge,
    'Invalid backup entry count.' => l10n.uiErrorBackupEntryCount,
    'Invalid ZIP entry.' => l10n.uiErrorBackupInvalidZipEntry,
    'Ambiguous or unsupported ZIP entry.' => l10n.uiErrorBackupAmbiguousEntry,
    'Backup expanded size exceeds limits.' => l10n.uiErrorBackupExpandedLimit,
    'Backup file checksum mismatch.' => l10n.uiErrorBackupChecksum,
    'Backup config.json is missing.' ||
    'Missing backup config.json' => l10n.uiErrorBackupMissingConfig,
    'Backup settings must be a JSON object.' =>
      l10n.uiErrorBackupSettingsObject,
    'Unsupported backup format or schema version.' =>
      l10n.uiErrorBackupUnsupportedFormat,
    'Backup manifest does not match its files.' => l10n.uiErrorBackupManifest,
    'Backup integrity verification failed.' => l10n.uiErrorBackupIntegrity,
    'Invalid manual source identity.' ||
    'Invalid local manual node data.' ||
    'Invalid manual node source.' => l10n.uiErrorBackupMetadata(l10n.proxies),
    'The backup cannot be restored.' => l10n.uiErrorRestoreFailed,
    'Conflicting local node sources.' => l10n.backupManualConflict,
    'Invalid profile metadata.' => l10n.uiErrorBackupMetadata(l10n.profiles),
    'Invalid aggregate metadata.' => l10n.uiErrorBackupMetadata(
      l10n.aggregateProfiles,
    ),
    'Invalid script metadata.' => l10n.uiErrorBackupMetadata(l10n.script),
    'Invalid profile chain metadata.' => l10n.uiErrorBackupMetadata(
      l10n.proxyChains,
    ),
    'Invalid or duplicate profile identity.' => l10n.uiErrorBackupIdentity(
      l10n.profiles,
    ),
    'Invalid or duplicate aggregate identity.' => l10n.uiErrorBackupIdentity(
      l10n.aggregateProfiles,
    ),
    'Invalid or duplicate script identity.' => l10n.uiErrorBackupIdentity(
      l10n.script,
    ),
    'Multiple bodies for one profile.' => l10n.uiErrorBackupMultipleProfiles,
    'Invalid script list.' => l10n.uiErrorBackupInvalidScriptList,
    'Backup is damaged or has invalid structure.' ||
    'Backup file is empty or corrupted' => l10n.uiErrorBackupDamaged,
    'Backup entry exceeds its declared size.' => l10n.uiErrorBackupEntrySize,
    'Restore path leaves the data directory.' => l10n.uiErrorRestoreOutsideRoot,
    'Restore destination contains a symbolic link.' =>
      l10n.uiErrorRestoreSymbolicLink,
    'Restore destination contains a redirected path.' =>
      l10n.uiErrorRestoreRedirectedPath,
    'Restore destination is not a directory.' =>
      l10n.uiErrorRestoreNotDirectory,
    'Local restore snapshot exceeds 256 MiB.' =>
      l10n.uiErrorRestoreSnapshotLimit,
    'Restore failed and rollback could not finish. The recovery snapshot was retained in the data directory.' =>
      l10n.uiErrorRestoreRollbackIncomplete,
    'Restore failed. Previous files and settings were restored.' =>
      l10n.uiErrorRestoreRolledBack,
    'Backup contents exceed the supported size limit.' =>
      l10n.uiErrorBackupContentsLimit,
    'Background exceeds 32 MiB.' => l10n.uiErrorBackupItemLimit(
      l10n.uiPageBackground,
      '32 MiB',
    ),
    'A profile exceeds 32 MiB.' => l10n.uiErrorBackupItemLimit(
      l10n.profile,
      '32 MiB',
    ),
    'A provider cache exceeds 32 MiB.' => l10n.uiErrorBackupItemLimit(
      '${l10n.providers} · ${l10n.uiCache}',
      '32 MiB',
    ),
    'Backup exceeds 128 MiB.' => l10n.uiErrorBackupLimit('128 MiB'),
    'Cannot prepare a reliable restore preview. Check the backup format and local storage.' =>
      l10n.uiErrorRestorePreviewFailed,
    'Settings changed while the preview was open. Preview the backup again.' =>
      l10n.uiErrorRestorePreviewStale,
    'Backup is incomplete or contains invalid references. Nothing was restored.' =>
      l10n.uiErrorBackupIncomplete,
    'Backup restore failed. No unverified error details are displayed.' =>
      l10n.uiErrorRestoreFailed,
    'A required script body is missing.' => l10n.uiErrorBackupRequiredScript,
    'Failed to save restored settings' => l10n.uiErrorRestoreSaveFailed,
    'Rollback persistence failed.' => l10n.uiErrorRollbackSaveFailed,
    'Legacy database metadata could not be read.' =>
      l10n.uiErrorLegacyBackupMetadata,
    'Legacy backup is missing a required profile.' =>
      l10n.uiErrorLegacyBackupMissingProfile,
    'A profile body is missing.' => l10n.extraBackupMissingProfile,
    'The custom page background is missing.' =>
      l10n.extraBackupMissingBackground,
    'An encrypted profile has no saved decryption key.' =>
      l10n.extraBackupMissingDecryptionKey,
    'A profile failed configuration preflight.' =>
      l10n.extraBackupInvalidProfile,
    'A script body is missing; full restore is unavailable.' =>
      l10n.extraBackupMissingScript,
    'The selected script is missing.' => l10n.extraBackupMissingCurrentScript,
    'The selected profile is not in this backup.' =>
      l10n.extraBackupMissingCurrentProfile,
    'An aggregate source profile is missing.' =>
      l10n.extraBackupMissingAggregateSource,
    'The selected aggregate is missing.' =>
      l10n.extraBackupMissingCurrentAggregate,
    'A chain refers to a missing profile.' =>
      l10n.extraBackupMissingChainProfile,
    'A local file provider is not included at its required path.' =>
      l10n.extraBackupMissingLocalProvider,
    'Saved settings do not match a supported schema.' =>
      l10n.extraBackupInvalidSettingsSchema,
    'Local node overrides refer to a missing profile.' =>
      l10n.extraBackupMissingOverrideProfile,
    'Android Private DNS is unavailable. Reconnect the network and retry; keep Private DNS enabled.' =>
      l10n.uiErrorPrivateDnsUnavailable,
    'Core configuration was not applied' => l10n.uiErrorCoreConfigNotApplied,
    'Core proxy groups are unavailable' => l10n.uiErrorCoreGroupsUnavailable,
    'Android VPN service did not confirm shutdown' =>
      l10n.uiErrorAndroidStopUnconfirmed,
    'Core did not acknowledge initialization' =>
      l10n.uiErrorCoreInitUnconfirmed,
    'Core did not acknowledge state synchronization' =>
      l10n.uiErrorCoreSyncUnconfirmed,
    'Previous helper core not confirmed stopped; refusing to start another' ||
    'Previous core process not confirmed exited; refusing to start another' =>
      '${l10n.uiErrorPreviousCoreRunning}\n$message',
    'ClashService was destroyed' => l10n.uiErrorCoreDestroyed,
    'ClashService destroyed while binding' =>
      '${l10n.uiErrorCoreDestroyed}\n$message',
    'Core transport is shutting down' => l10n.uiErrorCoreTransportStopping,
    'Core transport is disconnected' ||
    'Core transport changed before the request was sent' =>
      l10n.uiErrorCoreTransportDisconnected,
    'Helper core shutdown was not confirmed' ||
    'Core process shutdown was not confirmed' ||
    'Core did not acknowledge shutdown' =>
      '${l10n.uiErrorCoreStopUnconfirmed}\n$message',
    'Core did not acknowledge listener shutdown' =>
      l10n.uiErrorCoreListenerStop,
    'Core did not acknowledge configuration update' =>
      l10n.uiErrorCoreConfigUpdate,
    'Core did not return subscription configuration' =>
      l10n.uiErrorCoreSubscriptionRead,
    'Core did not acknowledge configuration setup' =>
      l10n.uiErrorCoreConfigSetup,
    'Core did not acknowledge node selection' => l10n.uiErrorCoreNodeSelection,
    'Provider node read timed out' => l10n.uiErrorProviderReadTimeout,
    'WARP probe timed out' => l10n.uiErrorWarpProbeTimeout,
    'mesh timeout' => l10n.meshTimeout,
    'WARP probe unavailable' => l10n.uiErrorWarpProbeUnavailable,
    'Empty connections reply' ||
    'Invalid connection count reply' ||
    'Missing connections snapshot' =>
      '${l10n.uiConnectionsUnavailable}\n$message',
    'Empty delay response' => l10n.uiErrorDelayEmpty,
    'Start the service before running a speed test' =>
      l10n.uiErrorSpeedTestStartService,
    'Speed test unavailable' => l10n.uiErrorSpeedTestUnavailable,
    'Speed test status timed out' ||
    'Speed test did not start' => '${l10n.uiSpeedTestUnanswered}\n$message',
    'MRS rules are not cached. Connect to the Internet and download MRS in Settings > Resources, then retry.' =>
      l10n.uiErrorMrsNotCached(l10n.resources, l10n.settings),
    _ => null,
  };
  if (translated != null) {
    // FormatException may carry a source/offset and TimeoutException a duration.
    // Keep that technical evidence without substituting inside its contents.
    if ((error is FormatException &&
            (error.source != null || error.offset != null)) ||
        (error is TimeoutException && error.duration != null)) {
      return '$translated\n$error';
    }
    return translated;
  }

  if (error is FormatException &&
      (message.startsWith('Invalid gzip response: ') ||
          message.startsWith('Invalid deflate response: '))) {
    return '${l10n.uiErrorCompressedResponse}\n$message';
  }

  // These wrappers contain a user-supplied label. Translate only typed,
  // complete application errors and preserve the label verbatim.
  if (error is StateError) {
    const aggregatePrefix = 'Aggregate "';
    const aggregateSuffix = '" has no source subscription';
    if (message.startsWith(aggregatePrefix) &&
        message.endsWith(aggregateSuffix)) {
      final name = message.substring(
        aggregatePrefix.length,
        message.length - aggregateSuffix.length,
      );
      return '${l10n.aggregateSourceMissing}: $name';
    }
    const scriptPrefix = 'Script "';
    const scriptSuffix = '" has no saved content';
    if (message.startsWith(scriptPrefix) && message.endsWith(scriptSuffix)) {
      return l10n.uiScriptContentMissing(
        message.substring(
          scriptPrefix.length,
          message.length - scriptSuffix.length,
        ),
      );
    }
  }
  const dialerPrefix = 'Unknown aggregate dialer target: ';
  if (error is FormatException && message.startsWith(dialerPrefix)) {
    return l10n.domainNodeMissing(message.substring(dialerPrefix.length));
  }

  final exited = RegExp(
    r'^Core exited before readiness \(code -?[0-9]+\)$',
  ).firstMatch(message);
  if (error is StateError && exited != null && exited.end == message.length) {
    return l10n.uiErrorCoreInitUnconfirmed;
  }

  // Anchor numeric diagnostics to avoid rewriting surrounding user data.
  final ready = RegExp(
    r'^Core did not become ready within ([0-9]+) ms$',
  ).firstMatch(message);
  if (ready != null && ready.end == message.length) {
    return l10n.uiErrorCoreReadyTimeout(ready.group(1)!);
  }
  return null;
}
