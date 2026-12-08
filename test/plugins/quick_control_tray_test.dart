import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/models/quick_control.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/providers/quick_control.dart';
import 'package:fluxora/services/tun_readback.dart';
import '../support/phase_acceptance.dart';
import '../support/recording_app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  tearDown(() {
    System.platformOverride = null;
    TunReadbackService.instance.lastReadback.value = null;
  });
  testWidgets(
    'native menus are bounded, mode aware and obey display preferences',
    (tester) async {
      const channel = MethodChannel('tray_manager');
      Map? menu;
      final methods = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        methods.add(call.method);
        if (call.method == 'setContextMenu') {
          menu = call.arguments['menu'] as Map;
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      late WidgetRef viewRef;
      final source = Tray();
      addTearDown(source.dispose);
      globalState.config = globalState.config.copyWith(
        profiles: [
          const Profile(
            id: 'p',
            autoUpdateDuration: Duration(days: 1),
            currentGroupName: 'Main',
            selectedMap: {'Main': 'n9999'},
          ),
        ],
        currentProfileId: 'p',
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                viewRef = ref;
                globalState.appController = RecordingAppController(
                  context,
                  ref,
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      viewRef.read(initProvider.notifier).value = true;
      viewRef.read(groupsProvider.notifier).value = [
        Group(
          name: 'GLOBAL',
          type: GroupType.Selector,
          all: [Proxy(name: 'Global-only', type: 'vless')],
        ),
        Group(
          name: 'Main',
          type: GroupType.Selector,
          now: 'n9999',
          all: List.generate(10000, (i) => Proxy(name: 'n$i', type: 'vless')),
        ),
      ];
      List<Map> entries(Map value) => [
        for (final entry in value['items'] as List) entry as Map,
      ];
      for (final platform in ['windows', 'macos', 'linux']) {
        System.platformOverride = platform;
        await source.update(
          trayState: viewRef.read(trayStateProvider),
          force: true,
        );
        final items = entries(menu!);
        expect(items.first['disabled'], isTrue);
        final nodes = items.firstWhere((e) => e['key'] == 'quick-nodes');
        final children = entries(nodes['submenu'] as Map);
        expect(
          children
              .where(
                (e) =>
                    (e['key'] as String?)?.startsWith('proxy-item:') ?? false,
              )
              .length,
          8,
        );
        expect(children.any((e) => e['label'] == 'n9999'), isTrue);
        expect(menu.toString(), isNot(contains('Global-only')));
        final proxy = items.firstWhere((e) => e['key'] == 'quick-system-proxy');
        expect(
          proxy['disabled'],
          platform != 'windows',
          reason: 'stopped Windows controls edit the next-start preference',
        );
      }
      System.platformOverride = 'windows';
      Future<void> refreshMenu() => source.update(
        trayState: viewRef.read(trayStateProvider),
        force: true,
      );
      Map item(String key) => entries(menu!).firstWhere((e) => e['key'] == key);
      Future<void> click(String key) async {
        final done = Completer<void>();
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('onTrayMenuItemClick', {'id': item(key)['id']}),
          ),
          (_) => done.complete(),
        );
        await done.future;
        await tester.pumpAndSettle();
      }

      viewRef
          .read(networkSettingProvider.notifier)
          .updateState((state) => state.copyWith(systemProxy: false));
      viewRef
          .read(patchClashConfigProvider.notifier)
          .updateState((state) => state.copyWith.tun(enable: false));
      await refreshMenu();
      for (final key in ['quick-system-proxy', 'quick-tun']) {
        expect(item(key)['checked'], isFalse);
        for (final enabled in [true, false]) {
          await click(key);
          expect(
            key == 'quick-tun'
                ? viewRef.read(patchClashConfigProvider).tun.enable
                : viewRef.read(networkSettingProvider).systemProxy,
            enabled,
          );
          expect(viewRef.read(runTimeProvider), isNull);
          expect(viewRef.read(quickActionActivityProvider).error, isNull);
          await refreshMenu();
          expect(item(key)['checked'], enabled);
        }
      }
      viewRef.read(connectionTargetProvider.notifier).state = true;
      await refreshMenu();
      for (final key in ['quick-system-proxy', 'quick-tun']) {
        expect(item(key)['disabled'], isTrue);
        await click(key);
        expect(item(key)['checked'], isFalse);
      }
      expect(viewRef.read(networkSettingProvider).systemProxy, isFalse);
      expect(viewRef.read(patchClashConfigProvider).tun.enable, isFalse);
      viewRef.read(connectionTargetProvider.notifier).state = null;
      System.platformOverride = 'linux';
      viewRef.read(runTimeProvider.notifier).value = 100;
      viewRef.read(realTunEnableProvider.notifier).value = true;
      TunReadbackService.instance.lastReadback.value = TunReadback.unknown(
        'linux',
      );
      await source.update(
        trayState: viewRef.read(trayStateProvider),
        force: true,
      );
      final tun = entries(menu!).firstWhere((e) => e['key'] == 'quick-tun');
      expect(tun['checked'], isFalse);
      expect(tun['sublabel'], appLocalizations.quickControlUnknown);
      viewRef
          .read(appSettingProvider.notifier)
          .updateState(
            (s) => s.copyWith(
              quickControl: const QuickControlPreferences(
                showNode: false,
                showMode: false,
                showTun: false,
                showSystemProxy: false,
                showDiagnostics: false,
              ),
            ),
          );
      await source.update(
        trayState: viewRef.read(trayStateProvider),
        force: true,
      );
      final keys = entries(menu!).map((e) => e['key']);
      expect(keys, isNot(contains('quick-nodes')));
      expect(keys, isNot(contains('quick-tun')));
      expect(
        keys,
        containsAll(['quick-power', 'quick-settings', 'quick-control']),
      );
      expect(methods, isNot(contains('popUpContextMenu')));
    },
  );
}
