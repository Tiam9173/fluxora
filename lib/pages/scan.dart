import 'dart:async';
import 'dart:math';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/plugins/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/services/tv_pairing.dart' show tvPairPrefix;
import 'package:fluxora/widgets/activate_box.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with WidgetsBindingObserver {
  MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
    autoStart: false, // Disable autoStart to manually control initialization
  );

  StreamSubscription<Object?>? _subscription;
  bool _permissionDenied = false;
  bool _permissionChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscription = controller.barcodes.listen(_handleBarcode);
    // Check permission and start camera
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The camera start used to run straight out of the post-frame callback,
      // which races the route push: the page is still animating in and the
      // preview surface is not ready yet, so on desktop the start failed and the
      // scanner never produced a code. Wait for the transition, and re-check
      // `mounted` because the user can pop before it finishes.
      if (!mounted) return;
      context.afterRouteTransition(() {
        if (!mounted) return;
        _checkCameraPermission();
      });
    });
  }

  bool _handled = false;
  void _handleBarcode(BarcodeCapture barcodeCapture) {
    if (!mounted || _handled || barcodeCapture.barcodes.isEmpty) return;
    _handled = true;
    final barcode = barcodeCapture.barcodes.first;
    if (barcode.type == BarcodeType.url ||
        barcode.rawValue?.startsWith(tvPairPrefix) == true) {
      Navigator.pop<String>(context, barcode.rawValue);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        _subscription ??= controller.barcodes.listen(_handleBarcode);
        // Recheck permission when returning from settings
        _checkCameraPermission();
        return;
      case AppLifecycleState.inactive:
        unawaited(_subscription?.cancel());
        _subscription = null;
        if (controller.value.isRunning) {
          unawaited(controller.stop());
        }
        return;
    }
  }

  Future<void> _checkCameraPermission() async {
    if (_permissionChecking) return; // Prevent concurrent checks

    setState(() {
      _permissionChecking = true;
    });

    final granted = await app.hasCameraPermission();
    if (!mounted) return;

    setState(() {
      _permissionDenied = !granted;
      _permissionChecking = false;
    });

    if (!granted) {
      if (controller.value.isRunning) {
        await controller.stop();
      }
    } else {
      // Start camera only if not already running
      if (!controller.value.isRunning && !controller.value.isInitialized) {
        try {
          await controller.start();
        } catch (e) {
          // Handle start error silently
          commonPrint.log('Camera start error: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double sideLength = min(400, MediaQuery.of(context).size.width * 0.67);
    final scanWindow = Rect.fromCenter(
      center: MediaQuery.sizeOf(context).center(Offset.zero),
      width: sideLength,
      height: sideLength,
    );
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: _permissionChecking
                ? Container(color: Colors.black)
                : (_permissionDenied
                      ? _buildPermissionDeniedView(context)
                      : MobileScanner(
                          controller: controller,
                          scanWindow: scanWindow,
                          errorBuilder: (context, error) {
                            if (error.errorCode ==
                                MobileScannerErrorCode.permissionDenied) {
                              if (!_permissionDenied && mounted) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (!mounted) return;
                                  setState(() {
                                    _permissionDenied = true;
                                  });
                                });
                              }
                              unawaited(controller.stop());
                              return _buildPermissionDeniedView(context);
                            }
                            return _buildErrorView(context, error);
                          },
                        )),
          ),
          if (!_permissionDenied)
            CustomPaint(painter: ScannerOverlay(scanWindow: scanWindow)),
          AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading: IconButton(
              style: const ButtonStyle(
                iconSize: WidgetStatePropertyAll(32),
                foregroundColor: WidgetStatePropertyAll(Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.close),
            ),
            actions: [
              if (!_permissionDenied)
                ValueListenableBuilder<MobileScannerState>(
                  valueListenable: controller,
                  builder: (context, state, _) {
                    var icon = const Icon(Icons.flash_off);
                    var backgroundColor = Colors.black12;
                    switch (state.torchState) {
                      case TorchState.off:
                        icon = const Icon(Icons.flash_off);
                        backgroundColor = Colors.black12;
                      case TorchState.on:
                        icon = const Icon(Icons.flash_on);
                        backgroundColor = Colors.orange;
                      case TorchState.unavailable:
                        icon = const Icon(Icons.flash_off);
                        backgroundColor = Colors.transparent;
                      case TorchState.auto:
                        icon = const Icon(Icons.flash_auto);
                        backgroundColor = Colors.orange;
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: ActivateBox(
                        active: state.torchState != TorchState.unavailable,
                        child: IconButton(
                          color: Colors.white,
                          icon: icon,
                          style: ButtonStyle(
                            foregroundColor: const WidgetStatePropertyAll(
                              Colors.white,
                            ),
                            backgroundColor: WidgetStatePropertyAll(
                              backgroundColor,
                            ),
                          ),
                          onPressed: () => controller.toggleTorch(),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          if (!_permissionDenied)
            Container(
              margin: const EdgeInsets.only(bottom: 32),
              alignment: Alignment.bottomCenter,
              child: IconButton(
                color: Colors.white,
                style: const ButtonStyle(
                  foregroundColor: WidgetStatePropertyAll(Colors.white),
                  backgroundColor: WidgetStatePropertyAll(Colors.grey),
                ),
                padding: const EdgeInsets.all(FluxoraSpacing.lg),
                iconSize: 32.0,
                onPressed: globalState.appController.addProfileFormQrCode,
                icon: const Icon(Icons.photo_camera_back),
              ),
            ),
        ],
      ),
    );
  }

  /// 构建权限被拒绝的视图
  Widget _buildPermissionDeniedView(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(FluxoraSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 80,
                color: Colors.white54,
              ),
              const SizedBox(height: 24),
              Text(
                appLocalizations.cameraPermissionDenied,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                appLocalizations.cameraPermissionDesc,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build error view
  Widget _buildErrorView(BuildContext context, MobileScannerException error) {
    String errorMessage = context.l10n.uiCameraUnavailable;
    switch (error.errorCode) {
      case MobileScannerErrorCode.controllerUninitialized:
        errorMessage = context.l10n.uiCameraUnavailable;
        break;
      case MobileScannerErrorCode.genericError:
        errorMessage = context.l10n.uiCameraError;
        break;
      case MobileScannerErrorCode.unsupported:
        errorMessage = context.l10n.uiScanUnsupported;
        break;
      default:
        errorMessage =
            error.errorDetails?.message ?? context.l10n.uiCameraError;
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(FluxoraSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 24),
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(controller.dispose());
    super.dispose();
  }
}

class ScannerOverlay extends CustomPainter {
  const ScannerOverlay({required this.scanWindow, this.borderRadius = 12.0});

  final Rect scanWindow;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()..addRect(Rect.largest);

    final cutoutPath = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          scanWindow,
          topLeft: Radius.circular(borderRadius),
          topRight: Radius.circular(borderRadius),
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      );

    final backgroundPaint = Paint()
      ..color = Colors.black.opacity50
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.dstOut;

    final backgroundWithCutout = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final borderRect = RRect.fromRectAndCorners(
      scanWindow,
      topLeft: Radius.circular(borderRadius),
      topRight: Radius.circular(borderRadius),
      bottomLeft: Radius.circular(borderRadius),
      bottomRight: Radius.circular(borderRadius),
    );

    canvas.drawPath(backgroundWithCutout, backgroundPaint);
    canvas.drawRRect(borderRect, borderPaint);
  }

  @override
  bool shouldRepaint(ScannerOverlay oldDelegate) {
    return scanWindow != oldDelegate.scanWindow ||
        borderRadius != oldDelegate.borderRadius;
  }
}
