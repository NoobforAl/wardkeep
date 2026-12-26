import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_zxing/flutter_zxing.dart';

import '../../l10n/l10n.dart';

/// The camera part of [QrScanScreen]: shows the preview and reports what it reads.
///
/// [onCode] gets the text of a QR code, [onError] a short code for a camera that
/// cannot be used (no permission, no camera), and [onTorch] a function that
/// switches the torch once the camera is open. Tests pass a fake.
typedef QrCameraBuilder =
    Widget Function(
      BuildContext context, {
      required ValueChanged<String> onCode,
      required ValueChanged<String> onError,
      required ValueChanged<Future<void> Function()> onTorch,
    });

/// Scans a QR code and pops with its text (a share link or subscription URL).
///
/// The decoder is zxing-cpp (flutter_zxing) on the camera plugin's CameraX
/// backend: no Google ML Kit or Play services in the app.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key, this.camera = zxingCamera});

  final QrCameraBuilder camera;

  /// Whether the camera scanner works on this platform. The camera plugin has
  /// no macOS or desktop backend.
  static bool get supported => const [TargetPlatform.android, TargetPlatform.iOS].contains(defaultTargetPlatform);

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;
  String? _error;
  Future<void> Function()? _toggleTorch;

  void _onCode(String text) {
    final value = text.trim();
    if (_done || !mounted || value.isEmpty) return;
    _done = true;
    Navigator.of(context).pop(value);
  }

  void _onError(String code) {
    if (mounted) setState(() => _error = code);
  }

  void _onTorch(Future<void> Function() toggle) {
    if (mounted) setState(() => _toggleTorch = toggle);
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.scanTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.scanTorch,
            onPressed: error == null ? _toggleTorch : null,
            icon: const Icon(Icons.flashlight_on_outlined),
          ),
        ],
      ),
      body: error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(context.l10n.scanCameraUnavailable(error), textAlign: TextAlign.center),
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                widget.camera(context, onCode: _onCode, onError: _onError, onTorch: _onTorch),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 48,
                  child: Text(
                    context.l10n.scanPoint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16, shadows: [Shadow(blurRadius: 4)]),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The real camera: flutter_zxing's [BarcodeScanner] without its own buttons and overlay.
Widget zxingCamera(
  BuildContext context, {
  required ValueChanged<String> onCode,
  required ValueChanged<String> onError,
  required ValueChanged<Future<void> Function()> onTorch,
}) => _ZxingCamera(onCode: onCode, onError: onError, onTorch: onTorch);

class _ZxingCamera extends StatefulWidget {
  const _ZxingCamera({required this.onCode, required this.onError, required this.onTorch});

  final ValueChanged<String> onCode;
  final ValueChanged<String> onError;
  final ValueChanged<Future<void> Function()> onTorch;

  @override
  State<_ZxingCamera> createState() => _ZxingCameraState();
}

class _ZxingCameraState extends State<_ZxingCamera> {
  final ScannerController _controller = ScannerController(
    formats: const {BarcodeFormat.qrCode},
    // The whole frame is scanned; the white square on top is only a guide.
    scanWindow: const ScanWindow.full(),
  );
  bool _torchOffered = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onState);
  }

  @override
  void dispose() {
    _controller.removeListener(_onState);
    _controller.dispose();
    super.dispose();
  }

  /// The code the error text shows, one per kind of camera problem.
  static String _errorCode(ScannerException e) => switch (e) {
    CameraPermissionException() => 'CameraAccessDenied',
    CameraNotFoundException() => 'noCamera',
    CameraInUseException() => 'cameraInUse',
    CameraUnsupportedException() => 'unsupported',
    CameraFailureException() => 'cameraFailure',
  };

  void _onState() {
    final state = _controller.value;
    final error = state.error;
    if (state.status == ScannerStatus.error && error != null) {
      widget.onError(_errorCode(error));
    } else if (!_torchOffered && state.torch != TorchState.unavailable) {
      _torchOffered = true;
      widget.onTorch(_controller.toggleTorch);
    }
  }

  @override
  Widget build(BuildContext context) => BarcodeScanner(
    controller: _controller,
    onDetect: (capture) {
      final code = capture.barcode;
      if (code.isValid) widget.onCode(code.text);
    },
    overlayBuilder: (_, _) => const SizedBox.shrink(),
    placeholderBuilder: (_) => const ColoredBox(color: Colors.black),
    // The screen shows the problem in the app's own words (onError).
    errorBuilder: (_, _) => const ColoredBox(color: Colors.black),
  );
}
