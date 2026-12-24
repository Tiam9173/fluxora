import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/config_provenance.dart';
import 'package:fluxora/common/connection_rule.dart';
import 'package:fluxora/models/models.dart';

AppliedConfig _receipt(String id) {
  final trace = ConfigTrace()..observe(ConfigStage.user, {'rules': []});
  trace.written('accepted');
  return trace.accepted(id, 4);
}

void main() {
  test(
    'process path rules preserve absolute paths and reject unsafe input',
    () {
      expect(
        exactProcessPathRule(r'C:\Program Files\Fluxora\fluxora.exe', 'Proxy'),
        r'PROCESS-PATH,C:\Program Files\Fluxora\fluxora.exe,Proxy',
      );
      expect(
        exactProcessPathRule('/usr/local/bin/fluxora', 'Proxy'),
        'PROCESS-PATH,/usr/local/bin/fluxora,Proxy',
      );
      expect(
        exactProcessPathRule(r'\\server\share\fluxora.exe', 'Proxy'),
        r'PROCESS-PATH,\\server\share\fluxora.exe,Proxy',
      );

      for (final path in [
        '',
        'fluxora.exe',
        r'C:fluxora.exe',
        '/opt/fluxora,REJECT',
        '/opt/fluxora\nMATCH',
        '/opt/fluxora*',
        ' /opt/fluxora',
        '/opt/fluxora ',
      ]) {
        expect(exactProcessPathRule(path, 'Proxy'), isNull, reason: path);
      }
      expect(exactProcessPathRule('/opt/fluxora', 'Proxy,REJECT'), isNull);
    },
  );

  test(
    'direct and reject are accepted targets without proxy group entries',
    () {
      final profile = Profile.normal(label: 'Process rule fixture');
      final receipt = _receipt(profile.id);

      for (final target in ['DIRECT', 'REJECT']) {
        final rule = Rule.value('PROCESS-PATH,/opt/fluxora,$target');
        final edit = ConnectionRuleEdit(
          receipt: receipt,
          profile: profile,
          next: const OverrideData(),
          rule: rule,
          target: target,
        );
        expect(edit.isBuiltinTarget, isTrue);
        expect(edit.targetIsAvailable(const []), isTrue);
        expect(
          () => edit.verify({
            'rules': [rule.value],
            'proxy-groups': const [],
          }),
          returnsNormally,
        );
      }
    },
  );

  test('non-built-in targets require a currently available proxy group', () {
    final profile = Profile.normal(label: 'Process rule fixture');
    final edit = ConnectionRuleEdit(
      receipt: _receipt(profile.id),
      profile: profile,
      next: const OverrideData(),
      rule: Rule.value('PROCESS-PATH,/opt/fluxora,Proxy'),
      target: 'Proxy',
    );

    expect(edit.isBuiltinTarget, isFalse);
    expect(edit.targetIsAvailable(const ['Proxy']), isTrue);
    expect(edit.targetIsAvailable(const []), isFalse);
  });

  test('rule target must match the target checked by the transaction', () {
    final profile = Profile.normal(label: 'Process rule fixture');
    final rule = Rule.value('PROCESS-PATH,/opt/fluxora,Missing group');
    final edit = ConnectionRuleEdit(
      receipt: _receipt(profile.id),
      profile: profile,
      next: const OverrideData(),
      rule: rule,
      target: 'DIRECT',
    );

    expect(
      () => edit.verify({
        'rules': [rule.value],
        'proxy-groups': const [],
      }),
      throwsStateError,
    );
  });

  test('process path duplicate detection matches Core case-insensitively', () {
    expect(
      ruleConflict(r'PROCESS-PATH,C:\Apps\Demo.exe,Proxy', [
        r'PROCESS-PATH,c:\apps\demo.EXE,DIRECT',
      ], 1),
      isTrue,
    );
    expect(
      ruleConflict('PROCESS-PATH,/opt/Apps/Demo,DIRECT', [
        'PROCESS-PATH,/opt/apps/demo,REJECT',
      ], 1),
      isTrue,
      reason: 'Core uses case-insensitive matching on Linux as well',
    );
    expect(
      ruleConflict('PROCESS-PATH,/opt/ς,Proxy', [
        'PROCESS-PATH,/opt/Σ,DIRECT',
      ], 1),
      isTrue,
      reason: 'Core follows Unicode simple case folding',
    );
  });

  test('undo observation requires the accepted exact process path rule', () {
    const path = r'C:\Apps\Fluxora\fluxora.exe';
    final receipt = _receipt('profile');
    final undo = RuleUndo(
      receipt,
      const OverrideData(),
      const OverrideData(),
      Rule.value('PROCESS-PATH,$path,Proxy'),
      'Proxy',
    );
    final connection = TrackerInfo(
      id: 'process-rule-observation',
      start: receipt.at.add(const Duration(seconds: 1)),
      metadata: const Metadata(processPath: path),
      chains: const ['Proxy'],
      rule: 'ProcessPath',
      rulePayload: path,
    );

    expect(undo.observed(connection), isTrue);
    expect(undo.observed(connection.copyWith(rule: 'ProcessName')), isFalse);
    expect(
      undo.observed(connection.copyWith(rulePayload: r'C:\Apps\Other.exe')),
      isFalse,
    );
    expect(
      undo.observed(
        connection.copyWith(
          start: receipt.at.subtract(const Duration(seconds: 1)),
        ),
      ),
      isFalse,
    );
  });
}
