import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/providers/config.dart';
import 'package:fluxora/providers/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/state.dart';

/// RC.9 — `computeHideTimeout` unit tests.
///
/// Covers the behaviours that must be preserved:
///  * a proxy is hidden only when its **last** measurement is negative;
///  * `null` (never tested) and `0` (test in flight) are kept;
///  * the currently selected proxy is never hidden;
///  * unprobeable built-in adapters are never hidden;
///  * a group's own `testUrl` is honoured;
///  * a group whose members would all be hidden falls back to its full list;
///  * nested groups are resolved through the existing resolver.
void main() {
  const defaultUrl = 'http://default.test/';
  const otherUrl = 'http://other.test/';

  Proxy mkProxy(String name, {String type = 'Shadowsocks'}) =>
      Proxy(name: name, type: type);

  Group mkGroup(String name, List<Proxy> all, {String? testUrl}) =>
      Group(type: GroupType.Selector, name: name, all: all, testUrl: testUrl);

  List<String> visibleNames(List<Group> groups) =>
      groups.single.all.map((element) => element.name).toList();

  List<Group> run({
    required List<Group> groups,
    DelayMap delayMap = const {},
    SelectedMap selectedMap = const {},
    List<Group>? allGroups,
    String defaultTestUrl = defaultUrl,
    bool overrideTestUrl = false,
  }) => computeHideTimeout(
    groups: groups,
    allGroups: allGroups ?? groups,
    delayMap: delayMap,
    selectedMap: selectedMap,
    defaultTestUrl: defaultTestUrl,
    overrideTestUrl: overrideTestUrl,
  );

  group('RC.9 computeHideTimeout', () {
    for (final ownDelay in [-1, 80]) {
      test('policy filtering follows its own result $ownDelay', () {
        final parent = mkGroup('Parent', [
          mkProxy('keep'),
          mkProxy('Balance', type: 'LoadBalance'),
        ]);
        final child = Group(
          name: 'Balance',
          type: GroupType.LoadBalance,
          now: 'leaf',
          all: [mkProxy('leaf')],
        );
        expect(
          visibleNames(
            run(
              groups: [parent],
              allGroups: [parent, child],
              delayMap: {
                defaultUrl: {
                  'Balance': ownDelay,
                  'leaf': ownDelay < 0 ? 40 : -1,
                },
              },
            ),
          ),
          ownDelay < 0 ? ['keep'] : ['keep', 'Balance'],
        );
      });
    }

    test('drops the proxies whose last probe timed out (negative)', () {
      final groups = [
        mkGroup('G', [mkProxy('ok'), mkProxy('dead')]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'ok': 120, 'dead': -1},
            },
          ),
        ),
        ['ok'],
      );
    });

    test('keeps a proxy that was never tested (null)', () {
      final groups = [
        mkGroup('G', [mkProxy('tested'), mkProxy('untested')]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'tested': 80},
            },
          ),
        ),
        ['tested', 'untested'],
      );
    });

    test('keeps a proxy whose test is in flight (0) — 0 is not a timeout', () {
      final groups = [
        mkGroup('G', [mkProxy('testing')]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'testing': 0},
            },
          ),
        ),
        ['testing'],
      );
    });

    test('keeps a timed-out proxy while it is the selected one', () {
      final groups = [
        mkGroup('G', [mkProxy('dead'), mkProxy('ok')]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'dead': -1, 'ok': 40},
            },
            selectedMap: const {'G': 'dead'},
          ),
        ),
        ['dead', 'ok'],
      );
    });

    test('keeps built-in adapters a delay probe cannot reach', () {
      final groups = [
        mkGroup('G', [
          mkProxy('reject', type: 'Reject'),
          mkProxy('dns', type: 'Dns'),
          mkProxy('dead'),
        ]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'reject': -1, 'dns': -1, 'dead': -1},
            },
          ),
        ),
        ['reject', 'dns'],
      );
    });

    test("reads a group's own test url", () {
      final groups = [
        mkGroup('G', [mkProxy('a'), mkProxy('b')], testUrl: otherUrl),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              otherUrl: {'a': -1, 'b': 80},
              defaultUrl: {'a': 100, 'b': -1},
            },
          ),
        ),
        ['b'],
      );
    });

    test('filters using the override URL when the group has its own URL', () {
      final groups = [
        mkGroup('G', [mkProxy('a'), mkProxy('b')], testUrl: otherUrl),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            overrideTestUrl: true,
            delayMap: {
              otherUrl: {'a': -1, 'b': 80},
              defaultUrl: {'a': 100, 'b': -1},
            },
          ),
        ),
        ['a'],
      );
    });

    test('falls back to the full member list instead of an empty group', () {
      final groups = [
        mkGroup('G', [mkProxy('a'), mkProxy('b')]),
      ];
      expect(
        visibleNames(
          run(
            groups: groups,
            delayMap: {
              defaultUrl: {'a': -1, 'b': -1},
            },
          ),
        ),
        ['a', 'b'],
      );
    });

    test('resolves a nested group to the proxy it actually selects', () {
      // G1 contains the sub-group G2 (which selects `dead`) plus `ok`.
      final subGroup = Group(
        type: GroupType.Selector,
        name: 'G2',
        all: [mkProxy('dead')],
      );
      final topGroup = mkGroup('G1', [
        mkProxy('G2', type: 'Selector'),
        mkProxy('ok'),
      ]);
      expect(
        visibleNames(
          run(
            groups: [topGroup],
            allGroups: [topGroup, subGroup],
            delayMap: {
              defaultUrl: {'dead': -1, 'ok': 50},
            },
            selectedMap: const {'G2': 'dead'},
          ),
        ),
        ['ok'],
      );
    });

    test('a recursive group selection cannot hang timeout filtering', () {
      final first = mkGroup('first', [mkProxy('second', type: 'Selector')]);
      final second = mkGroup('second', [mkProxy('first', type: 'Selector')]);
      final root = mkGroup('root', [mkProxy('first', type: 'Selector')]);
      expect(
        visibleNames(
          run(
            groups: [root],
            allGroups: [root, first, second],
            selectedMap: const {'first': 'second', 'second': 'first'},
          ),
        ),
        ['first'],
      );
    });

    test(
      'visible group filtering tracks delay changes on an indexed config',
      () {
        globalState.config = const Config(themeProps: ThemeProps());
        globalState.appState = AppState(
          viewSize: Size.zero,
          brightness: Brightness.dark,
          version: 1,
          requests: FixedList(10),
          logs: FixedList(10),
          traffics: FixedList(10),
          totalTraffic: Traffic(),
          systemUiOverlayStyle: const SystemUiOverlayStyle(),
        );
        final group = mkGroup('G', [mkProxy('selected'), mkProxy('candidate')]);
        globalState.appState = globalState.appState.copyWith(groups: [group]);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        container
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(hideTimeoutProxies: true));
        var visibleUpdates = 0;
        final keepAlive = container.listen(
          visibleGroupsStateProvider,
          (_, _) => visibleUpdates++,
        );
        addTearDown(keepAlive.close);

        final originalGroup = container
            .read(visibleGroupsStateProvider)
            .value
            .single;
        expect(originalGroup.all.map((proxy) => proxy.name), [
          'selected',
          'candidate',
        ]);
        final testUrl = globalState.config.appSetting.testUrl;
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(Delay(url: testUrl, name: 'candidate', value: 50));
        expect(
          visibleUpdates,
          0,
          reason: 'successful probes do not change the timeout filter',
        );
        expect(
          identical(
            container.read(visibleGroupsStateProvider).value.single,
            originalGroup,
          ),
          isTrue,
          reason: 'successful probes should keep the visible group cacheable',
        );
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(Delay(url: testUrl, name: 'candidate', value: -1));
        expect(
          container
              .read(visibleGroupsStateProvider)
              .value
              .single
              .all
              .map((proxy) => proxy.name),
          ['selected'],
        );
        expect(visibleUpdates, 1);
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(Delay(url: testUrl, name: 'candidate', value: 50));
        expect(
          container
              .read(visibleGroupsStateProvider)
              .value
              .single
              .all
              .map((proxy) => proxy.name),
          ['selected', 'candidate'],
        );
        expect(
          visibleUpdates,
          2,
          reason: 'a timeout becoming reachable restores the filtered node',
        );
        container.read(delayDataSourceProvider.notifier).value = {
          testUrl: {'candidate': -1},
        };
        expect(
          container
              .read(visibleGroupsStateProvider)
              .value
              .single
              .all
              .map((proxy) => proxy.name),
          ['selected'],
        );
        expect(visibleUpdates, 3);
        container.read(groupsProvider.notifier).value = [
          mkGroup('G', [mkProxy('selected'), mkProxy('candidate')]),
        ];
        expect(
          container
              .read(visibleGroupsStateProvider)
              .value
              .single
              .all
              .map((proxy) => proxy.name),
          ['selected'],
        );
      },
    );
  });
}
