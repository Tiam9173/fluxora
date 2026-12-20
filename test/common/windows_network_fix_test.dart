import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/windows_network_fix.dart';
import 'package:win32_registry/win32_registry.dart';

void main() {
  final live = <String, RegistryValue>{};
  final saved = <String, RegistryValue>{};
  NetworkFixStatus read() =>
      WindowsNetworkFix.inspect((name) => live[name], (name) => saved[name]);
  void applyTargets() {
    for (final e in WindowsNetworkFix.targets.entries) {
      live[e.key] = switch (e.value) {
        int n => Int32Value(e.key, n),
        String s => StringValue(e.key, s),
        _ => throw StateError(e.key),
      };
    }
  }

  setUp(() {
    live.clear();
    saved.clear();
  });

  test('matches alone never establish ownership after restart', () {
    expect(read(), NetworkFixStatus.off);
    applyTargets();
    expect(read(), NetworkFixStatus.noSnapshot);
    saved['Stage'] = const Int32Value('Stage', 0);
    saved['Kind-WebTimeout'] = const Int32Value('Kind-WebTimeout', 0);
    expect(read(), NetworkFixStatus.recovery);
    saved['Stage'] = const Int32Value('Stage', 1);
    expect(read(), NetworkFixStatus.applied);
    live['WebTimeout'] = const StringValue('WebTimeout', '35');
    expect(read(), NetworkFixStatus.recovery);
    live.remove('WebTimeout');
    expect(read(), NetworkFixStatus.recovery);
  });

  test('missing or mistyped originals cannot signal success', () {
    applyTargets();
    saved['Stage'] = const Int32Value('Stage', 1);
    expect(read(), NetworkFixStatus.unknown);
    saved['Kind-WebTimeout'] = const Int32Value('Kind-WebTimeout', 4);
    expect(read(), NetworkFixStatus.unknown);
    saved['WebTimeout'] = const StringValue('WebTimeout', '30');
    expect(read(), NetworkFixStatus.unknown);
    saved['WebTimeout'] = const Int32Value('WebTimeout', 30);
    expect(read(), NetworkFixStatus.applied);
    saved['Kind-WebTimeout'] = const Int32Value('Kind-WebTimeout', 0);
    expect(read(), NetworkFixStatus.unknown);
  });

  test('both elevation outcome and independent live state are required', () {
    final classify = WindowsNetworkFix.result;
    for (final enable in [false, true]) {
      final expected = enable ? NetworkFixStatus.applied : NetworkFixStatus.off;
      for (final status in NetworkFixStatus.values) {
        expect(
          classify(enable, 0, status),
          status == expected
              ? NetworkFixResult.verified
              : NetworkFixResult.failed,
        );
      }
      for (final denied in [1223, 5]) {
        expect(classify(enable, denied, expected), NetworkFixResult.denied);
      }
      for (final error in [1, null]) {
        expect(classify(enable, error, expected), NetworkFixResult.failed);
      }
    }
    expect(
      classify(false, 4, NetworkFixStatus.off),
      NetworkFixResult.externalChange,
    );
    expect(
      classify(false, 4, NetworkFixStatus.recovery),
      NetworkFixResult.failed,
    );
    expect(
      classify(false, 2, NetworkFixStatus.off),
      NetworkFixResult.noSnapshot,
    );
  });

  if (Platform.isWindows) {
    test(
      'Windows PowerShell parses both commands; only in-memory keys are exercised',
      () async {
        final transaction = WindowsNetworkFix.transaction;
        expect(transaction, isNot(contains('::LocalMachine')));
        expect(transaction, isNot(contains('OpenSubKey')));
        final script = StringBuffer(r"$ErrorActionPreference = 'Stop'")
          ..writeln();
        for (final enable in [false, true]) {
          final command = WindowsNetworkFix.command(enable);
          const prefix = '-NoProfile -NonInteractive -Command "';
          expect(command, startsWith(prefix));
          expect(command, endsWith('"'));
          final body = command.substring(prefix.length, command.length - 1);
          expect(body, isNot(contains('"')));
          // Here-strings are literals, so the privileged entry point is never run.
          script
            ..writeln(r"$body = @'")
            ..writeln(body)
            ..writeln("'@")
            ..writeln(r'''$errors = $null
$null = [System.Management.Automation.Language.Parser]::ParseInput($body,[ref]$null,[ref]$errors)
if ($errors.Count) { throw $errors[0] }''');
        }
        script
          ..writeln(transaction)
          ..writeln(_simulation);
        final result = await Process.run(r'powershell.exe', [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          script.toString(),
        ]);
        expect(result.exitCode, 0, reason: result.stderr.toString());
        expect(result.stdout.toString().trim(), 'verified');
      },
    );
  }
}

// No hive, files or elevated operations in the transaction fixture. Use the
// real .NET enum signatures so Windows PowerShell's type conversions are tested.
const _simulation = r'''
class MemoryKey {
  [hashtable] $entries = @{}
  [string] $failOnce
  [string] $ignoreOnce
  [string[]] GetValueNames() { return [string[]]$this.entries.Keys }
  [object] GetValue([string]$name) { return $this.entries[$name].Data }
  [object] GetValue([string]$name,[object]$default,[Microsoft.Win32.RegistryValueOptions]$flags) {
    return $this.GetValue($name)
  }
  [Microsoft.Win32.RegistryValueKind] GetValueKind([string]$name) {
    return $this.entries[$name].Kind
  }
  [void] SetValue([string]$name,[object]$value,[Microsoft.Win32.RegistryValueKind]$kind) {
    if ($name -eq $this.failOnce) { $this.failOnce = ''; throw 'write failed' }
    if ($name -eq $this.ignoreOnce) { $this.ignoreOnce = ''; return }
    $this.entries[$name] = @{Kind=$kind;Data=$value}
  }
  [void] DeleteValue([string]$name,[bool]$strict) {
    if ($strict -and !$this.entries.ContainsKey($name)) { throw 'absent' }
    $this.entries.Remove($name)
  }
  [void] DeleteValue([string]$name) { $this.DeleteValue($name,$true) }
}
$net = [MemoryKey]::new()
$saved = [MemoryKey]::new()
$net.SetValue('ActiveDnsProbeContent', '%ORIGINAL%', 2)
$net.SetValue('ActiveWebProbeHost', 'Original', 1)
$net.SetValue('WebTimeout', 15, 4)
$net.SetValue('EnableActiveProbing', 1, 4)
if ((Invoke-Repair $net $saved $false) -ne 2) { throw 'restore without snapshot' }
$saved.ignoreOnce = 'Kind-WebTimeout'
$failed = $false
try { $null = Invoke-Repair $net $saved $true } catch { $failed = $true }
if (!$failed -or $net.GetValue('WebTimeout') -ne 15 -or $net.entries.Count -ne 4) { throw 'untracked write' }
foreach ($fault in 'failOnce','ignoreOnce') {
  $net.$fault = 'WebTimeout'
  $failed = $false
  try { $null = Invoke-Repair $net $saved $true } catch { $failed = $true }
  if (!$failed -or $net.entries.Count -ne 4 -or $saved.entries.Count) { throw 'partial write' }
  if ($net.GetValue('ActiveWebProbeHost') -cne 'Original') { throw 'rollback' }
}
if ((Invoke-Repair $net $saved $true) -ne 0) { throw 'enable' }
if ((Invoke-Repair $net $saved $true) -ne 0) { throw 'duplicate enable' }
if ($saved.entries.ContainsKey('Kind-EnableActiveProbing')) { throw 'unowned' }
if ($net.GetValue('WebTimeout') -ne 35) { throw 'not applied' }
$net.SetValue('ActiveWebProbeHost', 'External', 1)
$net.SetValue('EnableActiveProbing', 0, 4)
$net.failOnce = 'ActiveDnsProbeContent'
$failed = $false
try { $null = Invoke-Repair $net $saved $false } catch { $failed = $true }
if (!$failed -or $saved.GetValue('Stage') -ne 0) { throw 'restore interruption' }
if ((Invoke-Repair $net $saved $false) -ne 4) { throw 'external' }
if ($net.GetValue('ActiveWebProbeHost') -cne 'External' -or $net.GetValue('EnableActiveProbing') -ne 0) { throw 'overwritten' }
if ($net.GetValue('ActiveDnsProbeContent') -cne '%ORIGINAL%' -or [int]$net.GetValueKind('ActiveDnsProbeContent') -ne 2) { throw 'wrong type' }
if ($net.GetValue('WebTimeout') -ne 15 -or $net.entries.Count -ne 4 -or $saved.entries.Count) { throw 'restore' }
if ((Invoke-Repair $net $saved $false) -ne 2) { throw 'duplicate restore' }
if ((Invoke-Repair $net $saved $true) -ne 0) { throw 'enable again' }
$net.SetValue('ActiveWebProbeHost', [byte[]](1,2), 3)
if ((Invoke-Repair $net $saved $false) -ne 4) { throw 'external type change' }
if ([int]$net.GetValueKind('ActiveWebProbeHost') -ne 3 -or $net.GetValue('WebTimeout') -ne 15) { throw 'external type overwritten' }
'verified'
''';
