import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/features/scanner/data/offline_check_in_service.dart';
import 'package:mobile/features/scanner/presentation/screens/manual_code_screen.dart';
import 'package:mobile/shared/theme/app_colors.dart';

/// QR code scanner for volunteer check-in at event entrances.
/// Falls back to manual code entry when camera is unavailable (e.g. simulator).
/// Falls back to local QR cache validation when the device is offline.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  MobileScannerController? _ctrl;
  bool _scanned = false;
  bool _isChecking = false;
  bool _cameraFailed = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
    // sync any pending offline check-ins in the background on screen open
    _syncOfflineCheckIns();
  }

  Future<void> _initCamera() async {
    try {
      final controller = MobileScannerController();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() => _ctrl = controller);
    } catch (_) {
      if (mounted) setState(() => _cameraFailed = true);
    }
  }

  /// Attempt to flush any locally-stored offline check-ins to the server.
  /// Errors are swallowed here - this is a best-effort background sync.
  Future<void> _syncOfflineCheckIns() async {
    try {
      final service = ref.read(offlineCheckInServiceProvider);
      await service.syncPendingCheckIns();
    } catch (_) {
      // no-op: offline sync is best-effort
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_scanned) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return;

    setState(() {
      _scanned = true;
      _isChecking = true;
    });
    _ctrl?.stop();

    Map<String, dynamic>? result;
    String? errorMsg;
    bool wasOffline = false;

    try {
      result = await ref
          .read(registrationRepositoryProvider)
          .checkIn(registrationCode: code, method: 'qr_code');
    } catch (networkError) {
      // api call failed - try offline cache validation
      try {
        final offlineService = ref.read(offlineCheckInServiceProvider);
        final isValid = await offlineService.isValidOffline(code);
        if (isValid) {
          await offlineService.recordOfflineCheckIn(code);
          wasOffline = true;
          result = {
            'registration_id': code,
            'checked_in_at': DateTime.now().toIso8601String(),
          };
        } else {
          errorMsg = 'Registration code not found in cache. '
              'Check connectivity and try again.';
        }
      } catch (cacheError) {
        errorMsg = networkError.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          errorMsg != null
              ? 'Check-in failed'
              : wasOffline
                  ? 'Checked in (offline)'
                  : 'Checked in!',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w700,
            color: errorMsg != null
                ? Colors.red
                : wasOffline
                    ? AppColors.gold
                    : AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (errorMsg != null)
              Text(errorMsg,
                  style: const TextStyle(
                      fontSize: 13,
                      fontFamily: 'Manrope',
                      color: Colors.red))
            else ...[
              if (wasOffline)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off,
                          size: 14, color: Color(0xFF856404)),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Checked in offline - will sync when online',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF856404),
                              fontFamily: 'Manrope',
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              const Text('Registration code:',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      fontFamily: 'Manrope')),
              const SizedBox(height: 4),
              SelectableText(
                result?['registration_id']?.toString() ?? code,
                style: const TextStyle(
                    fontSize: 13,
                    fontFamily: 'monospace',
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Checked in at: ${result?['checked_in_at'] ?? 'now'}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _scanned = false);
              _ctrl?.start();
            },
            child: const Text('Scan another',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child:
                const Text('Done', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _goManual() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ManualCodeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Scan ticket',
          style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_ctrl != null && !_cameraFailed) ...[
            IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () => _ctrl?.toggleTorch(),
              tooltip: 'Toggle torch',
            ),
            IconButton(
              icon: const Icon(Icons.flip_camera_ios),
              onPressed: () => _ctrl?.switchCamera(),
              tooltip: 'Flip camera',
            ),
          ],
        ],
      ),
      body: _cameraFailed || _ctrl == null
          ? _CameraFallback(onManualEntry: _goManual)
          : Stack(
              children: [
                MobileScanner(
                  controller: _ctrl!,
                  onDetect: _onDetect,
                  errorBuilder: (_, error) {
                    return _CameraFallback(onManualEntry: _goManual);
                  },
                ),
                CustomPaint(
                    painter: _ScanOverlayPainter(), size: Size.infinite),
                if (_isChecking)
                  const Center(
                      child:
                          CircularProgressIndicator(color: Colors.white)),
                Positioned(
                  bottom: 80,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Point at attendee QR code',
                      style: TextStyle(
                        color: Colors.white.withAlpha(200),
                        fontSize: 14,
                        fontFamily: 'Manrope',
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 36,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: TextButton(
                      onPressed: _goManual,
                      child: Text(
                        'Enter code manually',
                        style: TextStyle(
                          color: Colors.white.withAlpha(180),
                          fontSize: 13,
                          fontFamily: 'Manrope',
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white.withAlpha(180),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CameraFallback extends StatelessWidget {
  const _CameraFallback({required this.onManualEntry});
  final VoidCallback onManualEntry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined,
                  size: 64, color: Colors.white38),
              const SizedBox(height: 16),
              const Text(
                'Camera not available',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Manrope'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Use manual code entry instead, or test on a physical device.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                    fontFamily: 'Manrope'),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onManualEntry,
                icon: const Icon(Icons.keyboard, color: Colors.white),
                label: const Text('Enter code manually',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints a semi-transparent overlay with a clear scanning window in the center.
class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintDark = Paint()..color = Colors.black.withAlpha(140);
    final windowSize = size.width * 0.65;
    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final rect = Rect.fromCenter(
        center: Offset(cx, cy), width: windowSize, height: windowSize);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintDark);
    canvas.drawRect(rect, Paint()..blendMode = BlendMode.clear);

    final bracket = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    const bLen = 20.0;
    final corners = <(Offset, Offset, Offset)>[
      (rect.topLeft, Offset(rect.left + bLen, rect.top),
          Offset(rect.left, rect.top + bLen)),
      (rect.topRight, Offset(rect.right - bLen, rect.top),
          Offset(rect.right, rect.top + bLen)),
      (rect.bottomLeft, Offset(rect.left + bLen, rect.bottom),
          Offset(rect.left, rect.bottom - bLen)),
      (rect.bottomRight, Offset(rect.right - bLen, rect.bottom),
          Offset(rect.right, rect.bottom - bLen)),
    ];
    for (final (origin, h, v) in corners) {
      canvas.drawLine(origin, h, bracket);
      canvas.drawLine(origin, v, bracket);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
