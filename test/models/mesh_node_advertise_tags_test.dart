import 'dart:convert';

import 'package:fluxora/models/mesh_node.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tailscale advertise tags are optional, validated and round-trip', () {
    final node = MeshNode.create('Home').copyWith(
      protocolConfig: const {
        'advertise-tags': ['tag:infra', 'tag:Remote-Access2'],
      },
    );

    final restored = MeshNode.fromJson(
      jsonDecode(jsonEncode(node.toJson())) as Map<String, dynamic>,
    );

    expect(restored.protocolConfig['advertise-tags'], [
      'tag:infra',
      'tag:Remote-Access2',
    ]);
    expect(MeshNode.create('No tags').protocolConfig, isEmpty);
  });

  test('Tailscale advertise tags reject invalid shape and tag syntax', () {
    for (final tags in [
      'tag:infra',
      ['tag:infra', ''],
      ['infra'],
      ['tag:two words'],
      ['tag:équipe'],
      ['tag:${'a' * 129}'],
      List<String>.filled(129, 'tag:infra'),
    ]) {
      expect(
        () => MeshNode.create(
          'Home',
        ).copyWith(protocolConfig: {'advertise-tags': tags}),
        throwsFormatException,
        reason: 'invalid tags: $tags',
      );
    }
  });

  test('public config and new identity preserve tags without credentials', () {
    final node = MeshNode.create('Home').copyWith(
      credentialRef: '00000000-0000-4000-8000-000000000001',
      protocolConfig: const {
        'auth-key': 'synthetic-secret',
        'advertise-tags': ['tag:infra'],
      },
    );

    expect(node.publicConfig['advertise-tags'], ['tag:infra']);
    expect(node.publicConfig.containsKey('auth-key'), isFalse);
    expect(node.newIdentity().protocolConfig['advertise-tags'], ['tag:infra']);
  });
}
