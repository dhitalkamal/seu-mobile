import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/features/scanner/presentation/screens/manual_code_screen.dart';
import 'package:mobile/shared/theme/app_colors.dart';

/// QR code scanner for volunteer check-in at event entrances.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _ctrl = MobileScannerController();
  bool _scanned = false;
  bool _isChecking = false;

  @override
  void dispose() {
    _ctrl.dispose();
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
    _ctrl.stop();

    Map<String, dynamic>? result;
    String? errorMsg;

    try {
      result = await ref
          .read(registrationRepositoryProvider)
          .checkIn(registrationCode: code, method: 'qr_code');
    } catch (e) {
      errorMsg = e.toString().replaceFirst('Exception: ', '');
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
          errorMsg != null ? 'Check-in failed' : 'Checked in!',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w700,
            color: errorMsg != null ? Colors.red : AppColors.textPrimary,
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
              _ctrl.start();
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
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _ctrl.toggleTorch(),
            tooltip: 'Toggle torch',
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () => _ctrl.switchCamera(),
            tooltip: 'Flip camera',
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _ctrl, onDetect: _onDetect),
          // overlay: darkened corners, bright center
          CustomPaint(painter: _ScanOverlayPainter(), size: Size.infinite),
          // checking indicator: shown while the API call is in flight
          if (_isChecking)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          // label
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
          // fallback: enter the 8-character code manually
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ManualCodeScreen()),
                ),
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

/// Paints a semi-transparent overlay with a clear scanning window in the center.
class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintDark = Paint()..color = Colors.black.withAlpha(140);
    final windowSize = size.width * 0.65;
    final cx = size.width / 2;
    final cy = size.height * 0.44;
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: windowSize, height: windowSize);

    // draw dark overlay everywhere
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintDark);

    // cut out the clear window
    canvas.drawRect(rect, Paint()..blendMode = BlendMode.clear);

    // draw corner brackets
    final bracket = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    const bLen = 20.0;
    final corners = <(Offset, Offset, Offset)>[
      (rect.topLeft, Offset(rect.left + bLen, rect.top), Offset(rect.left, rect.top + bLen)),
      (rect.topRight, Offset(rect.right - bLen, rect.top), Offset(rect.right, rect.top + bLen)),
      (rect.bottomLeft, Offset(rect.left + bLen, rect.bottom), Offset(rect.left, rect.bottom - bLen)),
      (rect.bottomRight, Offset(rect.right - bLen, rect.bottom), Offset(rect.right, rect.bottom - bLen)),
    ];
    for (final (origin, h, v) in corners) {
      canvas.drawLine(origin, h, bracket);
      canvas.drawLine(origin, v, bracket);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
