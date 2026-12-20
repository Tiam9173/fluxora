import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:win32/win32.dart'
    show ERROR_FILE_NOT_FOUND, HRESULT_FROM_WIN32, WindowsException;
import 'package:win32_registry/win32_registry.dart';

enum NetworkFixStatus { off, applied, recovery, noSnapshot, unknown }

enum NetworkFixResult { verified, denied, externalChange, noSnapshot, failed }

/// This setting is machine-wide and persists across exit. Its originals belong
/// to this machine, not to the user's portable settings or a restored backup.
abstract final class WindowsNetworkFix {
  static const _key =
      r'SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet';
  static const _snapshot = r'SOFTWARE\Fluxora\NetworkFixV1';

  static const targets = <String, Object>{
    'ActiveDnsProbeContent': '131.107.255.255',
    'ActiveDnsProbeContentV6': 'fd3e:4f5a:5b81::1',
    'ActiveDnsProbeHost': 'dns.msftncsi.com',
    'ActiveDnsProbeHostV6': 'dns.msftncsi.com',
    'ActiveWebProbeContent': '',
    'ActiveWebProbeContentV6': '',
    'ActiveWebProbeHost': 'dns.alidns.com',
    'ActiveWebProbeHostV6': 'dns.alidns.com',
    'ActiveWebProbePath': 'dns-query',
    'ActiveWebProbePathV6': 'dns-query',
    'CaptivePortalTimer': 0,
    'CaptivePortalTimerBackOffIncrementsInSeconds': 1,
    'CaptivePortalTimerMaxInSeconds': 30,
    'EnableActiveProbing': 1,
    'PassivePollPeriod': 15,
    'StaleThreshold': 30,
    'WebTimeout': 35,
  };

  static NetworkFixStatus read() {
    RegistryKey? system;
    RegistryKey? saved;
    try {
      system = Registry.openPath(RegistryHive.localMachine, path: _key);
      try {
        saved = Registry.openPath(RegistryHive.localMachine, path: _snapshot);
      } on WindowsException catch (e) {
        if (e.hr != HRESULT_FROM_WIN32(ERROR_FILE_NOT_FOUND)) rethrow;
      }
      return inspect(system.getValue, (name) => saved?.getValue(name));
    } catch (_) {
      return NetworkFixStatus.unknown;
    } finally {
      saved?.close();
      system?.close();
    }
  }

  @visibleForTesting
  static NetworkFixStatus inspect(
    RegistryValue? Function(String) live,
    RegistryValue? Function(String) saved,
  ) {
    final stage = saved('Stage');
    var owned = 0;
    var matches = true;
    for (final entry in targets.entries) {
      final name = entry.key;
      final actual = switch (live(name)) {
        Int32Value(:final value) => value,
        StringValue(:final value) => value,
        _ => null,
      };
      if (actual != entry.value) matches = false;
      final kind = saved('Kind-$name');
      if (kind == null) continue;
      final original = saved(name);
      if (kind is! Int32Value ||
          !const {0, 1, 2, 4}.contains(kind.value) ||
          (kind.value == 0
              ? original != null
              : original?.type.value != kind.value)) {
        return NetworkFixStatus.unknown;
      }
      owned++;
    }
    if (stage == null && owned == 0) {
      return matches ? NetworkFixStatus.noSnapshot : NetworkFixStatus.off;
    }
    if (stage is! Int32Value || (stage.value != 0 && stage.value != owned)) {
      return NetworkFixStatus.unknown;
    }
    return matches && stage.value > 0
        ? NetworkFixStatus.applied
        : NetworkFixStatus.recovery;
  }

  /// Exit alone cannot prove that a change landed. A cancelled elevation never
  /// updates the preference even if a different process changed the values.
  static NetworkFixResult result(
    bool enable,
    int? code,
    NetworkFixStatus live,
  ) {
    if (code == 1223 || code == 5) return NetworkFixResult.denied;
    if (code == 2) return NetworkFixResult.noSnapshot;
    if (!enable && code == 4 && live == NetworkFixStatus.off) {
      return NetworkFixResult.externalChange;
    }
    final expected = enable ? NetworkFixStatus.applied : NetworkFixStatus.off;
    return code == 0 && live == expected
        ? NetworkFixResult.verified
        : NetworkFixResult.failed;
  }

  /// Only fixed product constants enter the command. Neither registry data nor
  /// user-editable files/paths are used as code by the elevated process.
  static String command(bool enable) {
    final action = enable ? r'$true' : r'$false';
    return '''-NoProfile -NonInteractive -Command "
\$ErrorActionPreference = 'Stop'
$transaction
try {
  \$lock = [Threading.Mutex]::new(\$false, 'Global\\Fluxora.Ncsi.V1')
  try { if (-not \$lock.WaitOne(0)) { exit 1 } }
  catch [Threading.AbandonedMutexException] {}
  \$hive = [Microsoft.Win32.Registry]::LocalMachine
  \$net = \$hive.OpenSubKey('$_key', \$true)
  if (\$null -eq \$net) { exit 1 }
  \$saved = if ($action) { \$hive.CreateSubKey('$_snapshot') }
           else { \$hive.OpenSubKey('$_snapshot', \$true) }
  if (\$null -eq \$saved) { exit 2 }
  exit (Invoke-Repair \$net \$saved $action)
} catch [UnauthorizedAccessException] { exit 5 }
catch { exit 1 }
"''';
  }

  /// The transaction is also exercised against in-memory keys. Kind 0 means
  /// absent. Stage 0 means interrupted; only a verified full apply commits the
  /// number of changed values. Never claim an already matching value.
  @visibleForTesting
  static final transaction =
      r'''
function Read-Entry($key, $name) {
  if ($key.GetValueNames() -notcontains $name) { return @{Kind=0; Data=$null} }
  $kind = [int]$key.GetValueKind($name)
  if ($kind -notin 1,2,4) { return @{Kind=-1; Data=$null} }
  $data = $key.GetValue($name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
  if ($null -eq $data) { throw 'Missing value' }
  return @{Kind=$kind; Data=$data}
}
function Equal-Entry($a, $b) {
  return ($a.Kind -eq $b.Kind -and [object]::Equals($a.Data, $b.Data))
}
function Restore-Entries($net, $saved, $target) {
  $external = $false
  foreach ($name in $target.Keys) {
    $kind = $saved.GetValue('Kind-' + $name)
    if ($null -eq $kind) { continue }
    $old = Read-Entry $saved $name
    if ($old.Kind -ne $kind) { throw 'Missing snapshot' }
    $current = Read-Entry $net $name
    if (Equal-Entry $current $target[$name]) {
      if ($kind -eq 0) { $net.DeleteValue($name) }
      else { $net.SetValue($name, $old.Data, $old.Kind) }
      if (-not (Equal-Entry (Read-Entry $net $name) $old)) { throw 'Restore failed' }
    } elseif (-not (Equal-Entry $current $old)) {
      $external = $true
    }
    $saved.DeleteValue('Kind-' + $name)
    $saved.DeleteValue($name, $false)
  }
  $saved.DeleteValue('Stage')
  if ($external) { return 4 }
  return 0
}
function Invoke-Repair($net, $saved, $enable) {
  $target = [ordered]@{
''' +
      targets.entries
          .map((entry) {
            final value = entry.value;
            final data = value is String ? "'$value'" : value;
            return "    '${entry.key}' = @{Kind=${value is String ? 1 : 4}; Data=$data}";
          })
          .join('\n') +
      r'''
  }
  $stage = $saved.GetValue('Stage')
  if ($null -ne $stage -and $stage -isnot [int]) { throw 'Invalid stage' }
  $count = 0
  foreach ($name in $target.Keys) {
    $kind = $saved.GetValue('Kind-' + $name)
    if ($null -eq $kind) { continue }
    if ($kind -isnot [int] -or $kind -notin 0,1,2,4 -or
        (Read-Entry $saved $name).Kind -ne $kind) { throw 'Invalid snapshot' }
    $count++
  }
  if ($null -ne $stage -and $stage -ne 0 -and $stage -ne $count) { throw 'Incomplete snapshot' }
  if (-not $enable) {
    if ($null -eq $stage) { return 2 }
    $saved.SetValue('Stage', 0, 4)
    return Restore-Entries $net $saved $target
  }
  if ($stage -gt 0) {
    foreach ($name in $target.Keys) {
      if (-not (Equal-Entry (Read-Entry $net $name) $target[$name])) { throw 'External change' }
    }
    return 0
  }
  if ($null -ne $stage -or $count -ne 0) { throw 'Snapshot already exists' }
  $saved.SetValue('Stage', 0, 4)
  try {
    foreach ($name in $target.Keys) {
      $old = Read-Entry $net $name
      if ($old.Kind -lt 0) { throw 'Unsupported value type' }
      $next = $target[$name]
      if (Equal-Entry $old $next) { continue }
      if ($old.Kind -eq 0) { $saved.DeleteValue($name, $false) }
      else { $saved.SetValue($name, $old.Data, $old.Kind) }
      if (-not (Equal-Entry (Read-Entry $saved $name) $old)) { throw 'Snapshot failed' }
      if (-not (Equal-Entry (Read-Entry $net $name) $old)) { throw 'External change' }
      $saved.SetValue('Kind-' + $name, $old.Kind, 4)
      if ($saved.GetValue('Kind-' + $name) -ne $old.Kind) { throw 'Missing original type' }
      $count++
      $net.SetValue($name, $next.Data, $next.Kind)
      if (-not (Equal-Entry (Read-Entry $net $name) $next)) { throw 'Write failed' }
    }
    foreach ($name in $target.Keys) {
      if (-not (Equal-Entry (Read-Entry $net $name) $target[$name])) { throw 'External change' }
    }
    if ($count -eq 0) { $saved.DeleteValue('Stage'); return 2 }
    $saved.SetValue('Stage', $count, 4)
    return 0
  } catch {
    $null = Restore-Entries $net $saved $target
    throw
  }
}
''';
}
