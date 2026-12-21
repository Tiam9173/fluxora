import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/hotkey_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/config/network.dart';
import 'package:fluxora/views/hotkey.dart';
import 'package:fluxora/views/profiles/tv_qr_import_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/phase_acceptance.dart';

void main() {
  PhaseAcceptanceBinding();
  setUpAll(initializePhaseAcceptance);
  setUp(resetPhaseAcceptance);
  tearDown(() => System.platformOverride = null);

  for (final width in [320, 1440]) {
    testWidgets(
      'TV pairing fits a scrollable dialog at $width without listening',
      (tester) async {
        const code = 'synthetic-test-code-without-credentials';
        await pumpPhasePage(
          tester,
          const AlertDialog(
            scrollable: true,
            content: TvPairingContent(code: code),
          ),
          size: Size(width.toDouble(), 650),
          scale: 1.3,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(appLocalizations.tvPairInstructions), findsOneWidget);
        expect(find.bySemanticsLabel(code), findsNothing);
        await capturePhasePage(tester, 'tv-pair-$width');
      },
    );
  }

  for (final platform in ['windows', 'macos', 'linux']) {
    testWidgets(
      'stopped desktop controls preserve separate intents on $platform',
      (tester) async {
        System.platformOverride = platform;
        globalState.config = globalState.config.copyWith(
          networkProps: const NetworkProps(systemProxy: true),
        );
        await pumpPhasePage(
          tester,
          const NetworkListView(),
          size: const Size(610, 790),
          scale: 1.15,
          brightness: platform == 'linux' ? Brightness.dark : Brightness.light,
        );
        await tester.pumpAndSettle();
        Switch control(Type type) => tester.widget(
          find.descendant(of: find.byType(type), matching: find.byType(Switch)),
        );
        final windows = platform == 'windows';
        expect(control(SystemProxyItem).onChanged != null, windows);
        expect(control(SystemProxyItem).value, windows);
        expect(
          find.text(appLocalizations.quickControlProxyUnavailable),
          windows ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(appLocalizations.controlNextStart),
          windows ? findsNWidgets(2) : findsOneWidget,
        );
        expect(control(TUNItem).onChanged, isNotNull);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(NetworkListView)),
          listen: false,
        );
        expect(container.read(desktopLocalProxyOnlyProvider), !windows);
        if (!windows) {
          await globalState.appController.setSystemProxy(false);
          expect(container.read(networkSettingProvider).systemProxy, isTrue);
          expect(find.byType(BypassDomainItem), findsNothing);
        }
        await capturePhasePage(tester, 'r10-$platform');
      },
    );
  }

  testWidgets(
    'Linux shortcuts surface a rejected registration, skip unsupported proxy and clear on retry',
    (tester) async {
      System.platformOverride = 'linux';
      const channel = MethodChannel('dev.leanflutter.plugins/hotkey_manager');
      const events = MethodChannel(
        'dev.leanflutter.plugins/hotkey_manager_event',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      var registered = 0;
      messenger.setMockMethodCallHandler(events, (call) async => null);
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'register' && ++registered == 1) {
          throw PlatformException(code: 'binding_failed');
        }
        return true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(events, null);
      });
      HotKeyAction action(HotAction action, PhysicalKeyboardKey key) =>
          HotKeyAction(
            action: action,
            key: key.usbHidUsage,
            modifiers: {KeyboardModifier.control},
          );
      globalState.config = globalState.config.copyWith(
        hotKeyActions: [
          action(HotAction.proxy, PhysicalKeyboardKey.keyP),
          action(HotAction.tun, PhysicalKeyboardKey.keyT),
        ],
      );
      await pumpPhasePage(
        tester,
        const HotKeyManager(child: HotKeyView()),
        size: const Size(780, 720),
        brightness: Brightness.dark,
      );
      await tester.pumpAndSettle();
      expect(registered, 1);
      expect(find.byTooltip(appLocalizations.remove), findsOneWidget);
      expect(
        find.textContaining(appLocalizations.hotkeyBindingFailed),
        findsOneWidget,
      );
      await capturePhasePage(tester, 'r10-binding-failed');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HotKeyView)),
        listen: false,
      );
      container.read(hotKeyActionsProvider.notifier).value = [
        action(HotAction.tun, PhysicalKeyboardKey.keyY),
      ];
      await tester.pumpAndSettle();
      expect(registered, 2);
      expect(
        find.textContaining(appLocalizations.hotkeyBindingFailed),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
