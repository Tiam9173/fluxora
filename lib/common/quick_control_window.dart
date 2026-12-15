import 'package:fluxora/common/diagnostic_redaction.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synchronized/synchronized.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/quick_control.dart';

import 'common.dart';

Rect quickPanelBounds(Rect anchor, Rect workArea, Size size) {
  const inset = 8.0;
  final width = math.min(size.width, math.max(1.0, workArea.width - 2 * inset));
  final height = math.min(
    size.height,
    math.max(1.0, workArea.height - 2 * inset),
  );
  final left = (anchor.right - width).clamp(
    workArea.left + inset,
    workArea.right - width - inset,
  );
  final preferredTop = anchor.center.dy > workArea.center.dy
      ? anchor.top - height - inset
      : anchor.bottom + inset;
  final top = preferredTop.clamp(
    workArea.top + inset,
    workArea.bottom - height - inset,
  );
  return Rect.fromLTWH(left, top, width, height);
}

enum QuickControlPage { home, nodes, diagnostics, settings }

/// A second view of the running engine. Only the panel owns its native window.
/// The application can be shown, hidden or minimized independently.
class QuickControlWindow extends ChangeNotifier with WidgetsBindingObserver {
  QuickControlWindow({this.onForeground, this.onBackground});
  final Future<void> Function()? onForeground;
  final Future<void> Function()? onBackground;
  static const _native = MethodChannel('fluxora/quick_control_window');
  final _lock = Lock();
  Future<bool>? _pendingToggle;
  FlutterView? _view;
  FlutterView? get view => _view;
  bool get active => _view != null;
  final navigatorKey = GlobalKey<NavigatorState>();
  QuickControlPage _page = QuickControlPage.home;
  QuickControlPage get page => _page;

  @visibleForTesting
  FlutterView? testView;

  void showPage(QuickControlPage page) {
    if (!active || _page == page) return;
    _page = page;
    notifyListeners();
  }

  Future<bool> open(QuickControlPage page) => _lock.synchronized(() async {
    if (!active && !await _open()) return false;
    showPage(page);
    return true;
  });

  Future<bool> toggle() {
    if (_pendingToggle case final pending?) return pending;
    final operation = _lock.synchronized(() async {
      if (!active) return _open();
      await _dismiss();
      return true;
    });
    _pendingToggle = operation;
    return operation.whenComplete(() => _pendingToggle = null);
  }

  Completer<void>? _metrics;
  @override
  void didChangeMetrics() {
    if (_metrics case final pending? when !pending.isCompleted) {
      pending.complete();
    }
  }

  Future<FlutterView?> _findView(int id) async {
    final binding = WidgetsBinding.instance;
    final dispatcher = binding.platformDispatcher;
    if (id < 0 || id == dispatcher.implicitView?.viewId) return null;
    FlutterView? current() => testView?.viewId == id
        ? testView
        : dispatcher.views.where((v) => v.viewId == id).firstOrNull;
    if (current() case final view?) return view;
    // GTK can deliver the new view's metrics after the method result.
    binding.addObserver(this);
    final deadline = Stopwatch()..start();
    try {
      while (current() == null) {
        _metrics = Completer<void>();
        await _metrics!.future.timeout(
          const Duration(seconds: 2) - deadline.elapsed,
        );
      }
      return current();
    } finally {
      _metrics = null;
      binding.removeObserver(this);
    }
  }

  Future<bool> _open() async {
    if (!system.isDesktop) return false;
    var shown = false;
    try {
      final args = <String, Object?>{
        'engineId': WidgetsBinding.instance.platformDispatcher.engineId,
        'radius': FluxoraRadius.dialog,
      };
      if (system.isWindows) {
        final rects = await _native.invokeListMethod<double>('placement');
        if (rects == null || rects.length != 9 || args['engineId'] == null) {
          return false;
        }
        final scale = rects.first;
        final anchor = Rect.fromLTRB(rects[1], rects[2], rects[3], rects[4]);
        final area = Rect.fromLTRB(rects[5], rects[6], rects[7], rects[8]);
        if (area.width < 336 || area.height < 400 || scale <= 0) return false;
        final bounds = quickPanelBounds(anchor, area, const Size(400, 660));
        args.addAll({
          'x': (bounds.left * scale).round(),
          'y': (bounds.top * scale).round(),
          'width': (bounds.width * scale).round(),
          'height': (bounds.height * scale).round(),
        });
      }
      _native.setMethodCallHandler((call) async {
        if (call.method != 'close') return;
        await _lock.synchronized(() async {
          if (call.arguments == _view?.viewId) await _dismiss();
        });
      });
      final id = await _native.invokeMethod<int>('show', args);
      shown = true;
      _view = id == null ? null : await _findView(id);
      if (!active) throw StateError('Missing secondary Flutter view');
      if (onForeground == null) {
        globalState.handleForeground();
        render?.resume();
      }
      notifyListeners();
      unawaited(
        Future<void>.sync(
          onForeground ?? globalState.resumeForegroundUpdates,
        ).catchError((Object error) {
          commonPrint.log(
            'Quick control refresh: ${redactDiagnosticText(error.toString())}',
          );
        }),
      );
      return true;
    } catch (error) {
      commonPrint.log(
        'Quick control window: ${redactDiagnosticText(error.toString())}',
      );
      if (shown) await _native.invokeMethod<bool>('hide');
      _view = null;
      return false;
    } finally {
      if (!active) _native.setMethodCallHandler(null);
    }
  }

  Future<void> dismiss() => _lock.synchronized(_dismiss);

  Future<void> _dismiss() async {
    if (!active) return;
    if (await _native.invokeMethod<bool>('hide') != true) {
      throw StateError('Could not hide quick control window');
    }
    _native.setMethodCallHandler(null);
    _view = null;
    _page = QuickControlPage.home;
    notifyListeners();
    await (onBackground ?? globalState.handleBackground)();
  }
}

final quickControlWindow = QuickControlWindow();

class QuickControlWindowHost extends StatelessWidget {
  const QuickControlWindowHost({
    super.key,
    required this.child,
    this.controller,
  });
  final Widget child;
  final QuickControlWindow? controller;

  @override
  Widget build(BuildContext context) {
    final window = controller ?? quickControlWindow;
    return ListenableBuilder(
      listenable: window,
      child: child,
      builder: (context, child) => ViewAnchor(
        view: window.view == null
            ? null
            : View(
                view: window.view!,
                child: QuickControlFloatingPanel(controller: window),
              ),
        child: child!,
      ),
    );
  }
}
