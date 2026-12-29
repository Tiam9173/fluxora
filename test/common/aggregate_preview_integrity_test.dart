import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/aggregate_plan.dart';
import 'package:fluxora/common/provider_script.dart';
import 'package:fluxora/views/profiles/aggregate_view.dart'
    show isAggregatePreviewRequestCurrent;

void main() {
  test('provider completeness keeps missing distinct from an empty result', () {
    expect(ProviderReadStatus.missing, isNot(ProviderReadStatus.empty));
    expect(ProviderReadStatus.missing, isNot(ProviderReadStatus.loaded));
    expect(
      providerReadStatusForError(const FormatException('invalid snapshot')),
      ProviderReadStatus.parseFailure,
    );
    expect(
      providerReadStatusForError(StateError('unreadable snapshot')),
      ProviderReadStatus.unreadable,
    );
  });

  test('a late preview cannot publish over the newer request', () async {
    final aggregate = Object();
    final sourceA = Object();
    final sourceB = Object();
    var currentGeneration = 1;
    Object? currentSource = sourceA;
    var published = <String>[];
    final a = Completer<String>();
    final b = Completer<String>();

    Future<void> publish(
      Completer<String> result, {
      required int requestGeneration,
      required Object requestSource,
    }) async {
      final value = await result.future;
      if (isAggregatePreviewRequestCurrent(
        requestGeneration: requestGeneration,
        currentGeneration: currentGeneration,
        requestAggregateId: 'aggregate',
        currentAggregateId: 'aggregate',
        requestAggregateIdentity: aggregate,
        currentAggregateIdentity: aggregate,
        requestSourceIdentity: requestSource,
        currentSourceIdentity: currentSource,
      )) {
        published = [...published, value];
      }
    }

    final pendingA = publish(a, requestGeneration: 1, requestSource: sourceA);
    currentGeneration = 2;
    currentSource = sourceB;
    final pendingB = publish(b, requestGeneration: 2, requestSource: sourceB);
    b.complete('B');
    await pendingB;
    a.complete('A');
    await pendingA;

    expect(published, ['B']);
  });

  test('aggregate selections never bind across source identities', () {
    const selected = {'Main': '[A] HK'};

    expect(
      remapAggregateNodeSelections(selected, [
        'HK',
      ], allowLegacyUnprefixed: false),
      selected,
    );
    expect(
      remapAggregateNodeSelections(selected, [
        '[B] HK',
      ], allowLegacyUnprefixed: false),
      selected,
    );
  });
}
