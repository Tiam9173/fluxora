import 'dart:io';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart' as native;

import 'package:flutter_test/flutter_test.dart';
import 'package:tray_manager/src/tray_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'a native menu click runs its action once with multiple listeners',
    () async {
      const channel = MethodChannel('tray_manager');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      var actions = 0;
      final a = _Listener();
      final b = _Listener();
      native.trayManager.addListener(a);
      native.trayManager.addListener(b);
      addTearDown(() {
        native.trayManager.removeListener(a);
        native.trayManager.removeListener(b);
        messenger.setMockMethodCallHandler(channel, null);
      });
      final item = native.MenuItem(
        label: 'Synthetic',
        onClick: (_) {
          actions++;
        },
      );
      await native.trayManager.setContextMenu(native.Menu(items: [item]));
      final done = Completer<void>();
      messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('onTrayMenuItemClick', {'id': item.id}),
        ),
        (_) => done.complete(),
      );
      await done.future;
      expect(actions, 1);
      expect(a.events, 1);
      expect(b.events, 1);
    },
  );
  test('keeps root menu open while a submenu closes', () {
    final state = TrayMenuOpenState();

    state.open();
    state.open();
    state.close();

    expect(state.isOpen, isTrue);
    expect(state.depth, 1);

    state.close();
    expect(state.isOpen, isFalse);
    expect(state.depth, 0);
  });

  test('an open menu refresh updates its action and disabled state', () async {
    const channel = MethodChannel('tray_manager');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    Future<void> event(String method, [Object? args]) async {
      final done = Completer<void>();
      messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
        (_) => done.complete(),
      );
      await done.future;
    }

    var oldCalls = 0;
    var newCalls = 0;
    final old = native.MenuItem(
      key: 'node',
      label: 'Node',
      onClick: (_) {
        oldCalls++;
      },
    );
    await native.trayManager.setContextMenu(native.Menu(items: [old]));
    await event('onMenuOpen');
    final replacement = native.MenuItem(
      key: 'node',
      label: 'Node',
      onClick: (_) {
        newCalls++;
      },
    );
    await native.trayManager.setContextMenu(
      native.Menu(items: [replacement]),
      keepMenuOpen: true,
    );
    await event('onTrayMenuItemClick', {'id': old.id});
    expect(oldCalls, 0);
    expect(newCalls, 1);
    await native.trayManager.setContextMenu(
      native.Menu(
        items: [
          native.MenuItem(
            key: 'node',
            label: 'Node',
            disabled: true,
            onClick: (_) {
              newCalls++;
            },
          ),
        ],
      ),
      keepMenuOpen: true,
    );
    await event('onTrayMenuItemClick', {'id': old.id});
    expect(newCalls, 1);
    await event('onMenuClose');
  });

  test('does not underflow on an unmatched close event', () {
    final state = TrayMenuOpenState();

    state.close();

    expect(state.isOpen, isFalse);
    expect(state.depth, 0);
  });

  test(
    'structural refresh waits for root close and destroy rejects stale clicks',
    () async {
      const channel = MethodChannel('tray_manager');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var updates = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'setContextMenu') updates++;
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      Future<void> event(String method, [Object? args]) async {
        final done = Completer<void>();
        messenger.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, args),
          ),
          (_) => done.complete(),
        );
        await done.future;
      }

      var oldCalls = 0;
      var newCalls = 0;
      final old = native.MenuItem(
        key: 'old',
        label: 'Old',
        onClick: (_) {
          oldCalls++;
        },
      );
      final next = native.MenuItem(
        key: 'new',
        label: 'New',
        onClick: (_) {
          newCalls++;
        },
      );
      await native.trayManager.setContextMenu(native.Menu(items: [old]));
      await event('onMenuOpen');
      await event('onMenuOpen');
      await native.trayManager.setContextMenu(
        native.Menu(items: [next, native.MenuItem.separator()]),
        keepMenuOpen: true,
      );
      expect(updates, 1);
      await event('onMenuClose');
      expect(updates, 1);
      await event('onMenuClose');
      expect(updates, 2);
      await event('onTrayMenuItemClick', {'id': old.id});
      expect(oldCalls, 0);
      await event('onTrayMenuItemClick', {'id': next.id});
      expect(newCalls, 1);
      await native.trayManager.destroy();
      await event('onTrayMenuItemClick', {'id': next.id});
      expect(newCalls, 1);
    },
  );

  test(
    'quick node switching stays in the tray and does not show the window',
    () {
      final tray = File('lib/common/tray.dart').readAsStringSync();
      final manager = File('lib/manager/tray_manager.dart').readAsStringSync();

      expect(tray, contains('appLocalizations.quickSwitch'));
      expect(tray, contains('MenuItem.submenu'));
      expect(manager, contains('popUpContextMenu(bringAppToFront: false)'));
    },
  );
}

class _Listener with native.TrayListener {
  int events = 0;
  @override
  void onTrayMenuItemClick(native.MenuItem menuItem) {
    events++;
  }
}
