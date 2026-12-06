import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';

class _Batch {
  _Batch(this.platforms, this.onProgress);

  final List<MediaPlatform> platforms;
  final void Function(MediaUnlockResult)? onProgress;
  final done = Completer<Map<MediaPlatform, MediaUnlockResult>>();

  void finish(MediaUnlockStatus status) {
    final results = {
      for (final platform in platforms)
        platform: MediaUnlockResult(platform: platform, status: status),
    };
    for (final result in results.values) {
      onProgress?.call(result);
    }
    done.complete(results);
  }
}

class _Checker extends MediaUnlockChecker {
  final batches = <_Batch>[];
  int cancellations = 0;

  @override
  Future<Map<MediaPlatform, MediaUnlockResult>> checkAll({
    List<MediaPlatform>? platforms,
    void Function(MediaUnlockResult)? onProgress,
  }) {
    final batch = _Batch(platforms!, onProgress);
    batches.add(batch);
    return batch.done.future;
  }

  @override
  void cancel() => cancellations++;
}

const _success = MediaUnlockResult(
  platform: MediaPlatform.openai,
  status: MediaUnlockStatus.unlocked,
  latency: 40,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    globalState.appState = AppState(
      viewSize: const Size(400, 800),
      brightness: Brightness.dark,
      requests: FixedList(10),
      version: 1,
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final previous = globalState.config;
    globalState.config = previous.copyWith(
      appSetting: previous.appSetting.copyWith(
        desktopDashboardWidgets: [],
        mobileDashboardWidgets: [],
      ),
    );
    addTearDown(() => globalState.config = previous);
  });

  test(
    'overlapping entry points queue and deduplicate unfinished platforms',
    () async {
      final checker = _Checker();
      final notifier = MediaUnlockStateNotifier.withChecker(checker);
      notifier.checkPlatforms([MediaPlatform.openai], force: true);
      notifier.checkPlatforms([
        MediaPlatform.openai,
        MediaPlatform.netflix,
        MediaPlatform.netflix,
      ], force: true);
      expect(checker.batches, hasLength(1));
      expect(notifier.state.value.testingPlatforms, {
        MediaPlatform.openai,
        MediaPlatform.netflix,
      });
      checker.batches.first.finish(MediaUnlockStatus.unlocked);
      await Future<void>.delayed(Duration.zero);
      expect(checker.batches, hasLength(2));
      expect(checker.batches.last.platforms, [MediaPlatform.netflix]);
      checker.batches.last.finish(MediaUnlockStatus.failed);
      await Future<void>.delayed(Duration.zero);
      expect(notifier.state.value.testingPlatforms, isEmpty);
      expect(
        notifier.state.value.results[MediaPlatform.openai]?.status,
        MediaUnlockStatus.unlocked,
      );
      expect(
        notifier.state.value.results[MediaPlatform.netflix]?.status,
        MediaUnlockStatus.failed,
      );
    },
  );

  test('a failed refresh replaces an earlier success', () async {
    final checker = _Checker();
    final notifier = MediaUnlockStateNotifier.withChecker(checker);
    notifier.state.value = const MediaUnlockState(
      results: {MediaPlatform.openai: _success},
    );
    notifier.checkPlatforms([MediaPlatform.openai], force: true);
    checker.batches.single.done.completeError(StateError('fixture failure'));
    await Future<void>.delayed(Duration.zero);
    expect(
      notifier.state.value.results[MediaPlatform.openai]?.status,
      MediaUnlockStatus.failed,
    );
    expect(notifier.state.value.testingPlatforms, isEmpty);
  });

  test('route changes invalidate results without a dashboard widget', () async {
    final checker = _Checker();
    final notifier = MediaUnlockStateNotifier.withChecker(checker);
    notifier.state.value = const MediaUnlockState(
      results: {MediaPlatform.openai: _success},
    );
    notifier.checkPlatforms([MediaPlatform.openai], force: true);
    notifier.startCheckOnNodeChange();
    expect(notifier.state.value.results, isEmpty);
    expect(notifier.state.value.testingPlatforms, isEmpty);
    expect(notifier.state.value.lastChecked, isNull);
    checker.batches.single.finish(MediaUnlockStatus.unlocked);
    await Future<void>.delayed(Duration.zero);
    expect(
      notifier.state.value.results,
      isEmpty,
      reason: 'a late response must not restore the previous route result',
    );
  });

  test(
    'a single retry joins a full scan and finishes its loading state',
    () async {
      final checker = _Checker();
      final notifier = MediaUnlockStateNotifier.withChecker(checker);
      final scan = notifier.checkPlatforms(
        [MediaPlatform.openai],
        force: true,
        isFullCheck: true,
      );
      final single = notifier.checkSingle(MediaPlatform.github);
      expect(checker.batches, hasLength(1));
      checker.batches.first.finish(MediaUnlockStatus.unlocked);
      await Future<void>.delayed(Duration.zero);
      expect(notifier.state.value.isLoading, isTrue);
      expect(checker.batches.last.platforms, [MediaPlatform.github]);
      checker.batches.last.finish(MediaUnlockStatus.blocked);
      await Future.wait([scan, single]);
      expect(notifier.state.value.testingPlatforms, isEmpty);
      expect(notifier.state.value.isLoading, isFalse);
    },
  );

  testWidgets(
    'retry after progress stays busy until its queued probe completes',
    (tester) async {
      final checker = _Checker();
      final notifier = MediaUnlockStateNotifier.withChecker(checker);
      notifier.checkPlatforms([
        MediaPlatform.openai,
        MediaPlatform.github,
      ], force: true);
      checker.batches.single.onProgress!(_success);
      await tester.pump(const Duration(milliseconds: 100));
      notifier.checkSingle(MediaPlatform.openai);
      expect(
        notifier.state.value.testingPlatforms,
        contains(MediaPlatform.openai),
      );
      checker.batches.first.done.complete({MediaPlatform.openai: _success});
      await tester.pump();
      expect(
        notifier.state.value.testingPlatforms,
        contains(MediaPlatform.openai),
      );
      checker.batches.last.finish(MediaUnlockStatus.failed);
      await tester.pump();
      expect(notifier.state.value.testingPlatforms, isEmpty);
      expect(
        notifier.state.value.results[MediaPlatform.openai]?.status,
        MediaUnlockStatus.failed,
      );
    },
  );

  testWidgets('an obsolete timeout cannot cancel the new route scan', (
    tester,
  ) async {
    final checker = _Checker();
    final notifier = MediaUnlockStateNotifier.withChecker(checker);
    notifier.checkSingle(MediaPlatform.openai);
    await tester.pump(const Duration(seconds: 10));
    notifier.invalidate();
    notifier.checkSingle(MediaPlatform.github);
    await tester.pump(const Duration(seconds: 3));
    expect(checker.cancellations, 1);
    expect(notifier.state.value.testingPlatforms, {MediaPlatform.github});
    expect(notifier.state.value.results, isEmpty);
    checker.batches.last.finish(MediaUnlockStatus.unlocked);
    await tester.pump();
    expect(notifier.state.value.results.keys, [MediaPlatform.github]);
  });

  testWidgets('timeout retains this scan progress but never an older success', (
    tester,
  ) async {
    final checker = _Checker();
    final notifier = MediaUnlockStateNotifier.withChecker(checker);
    notifier.state.value = const MediaUnlockState(
      results: {MediaPlatform.openai: _success},
    );
    notifier.checkPlatforms([
      MediaPlatform.openai,
      MediaPlatform.github,
    ], force: true);
    checker.batches.single.onProgress!(
      const MediaUnlockResult(
        platform: MediaPlatform.github,
        status: MediaUnlockStatus.unlocked,
      ),
    );
    await tester.pump(const Duration(seconds: 13));
    expect(
      notifier.state.value.results[MediaPlatform.openai]?.status,
      MediaUnlockStatus.failed,
    );
    expect(
      notifier.state.value.results[MediaPlatform.github]?.status,
      MediaUnlockStatus.unlocked,
    );
    expect(notifier.state.value.testingPlatforms, isEmpty);
    checker.batches.single.finish(MediaUnlockStatus.unlocked);
    await tester.pump();
    expect(
      notifier.state.value.results[MediaPlatform.openai]?.status,
      MediaUnlockStatus.failed,
    );
  });
}
