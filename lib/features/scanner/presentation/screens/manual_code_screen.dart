import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/registration/data/registration_repository.dart';
import 'package:sansaar_mobile/features/scanner/presentation/screens/scan_success_screen.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

/// Manual code entry - 8-character fallback when QR can't be scanned.
class ManualCodeScreen extends ConsumerStatefulWidget {
  const ManualCodeScreen({super.key});

  @override
  ConsumerState<ManualCodeScreen> createState() => _ManualCodeScreenState();
}

class _ManualCodeScreenState extends ConsumerState<ManualCodeScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.length != 8) {
      setState(() => _error = 'Code must be 8 characters');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final result = await ref.read(registrationRepositoryProvider).checkIn(
        registrationCode: code,
        method: 'manual',
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ScanSuccessScreen(
            attendeeName: (result['user_id'] ?? '').toString().substring(0, 8),
            ticketCode: code,
            tier: 'General',
            addOns: '',
            checkedInCount: 1,
            onScanNext: () => Navigator.of(context).pop(),
          ),
        ),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Manual code', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
        actions: [
          IconButton(
            icon: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.qr_code_scanner, size: 18, color: Colors.white70),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: MonoLabel('8-CHARACTER CODE FALLBACK', size: 10.5, color: AppColors.gold, tracking: 1.2)),
            const SizedBox(height: 14),
            const Center(
              child: Text('From the attendee\'s email.', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white, letterSpacing: -0.4)),
            ),
            const SizedBox(height: 32),

            // code display boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(8, (i) {
                final char = _ctrl.text.length > i ? _ctrl.text[i].toUpperCase() : '';
                final isActive = _ctrl.text.length == i;
                return Row(
                  children: [
                    if (i == 4) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('--', style: TextStyle(fontSize: 22, color: Colors.white.withAlpha(100))),
                    ),
                    Container(
                      width: 34, height: 50,
                      decoration: BoxDecoration(
                        color: char.isNotEmpty ? Colors.white.withAlpha(20) : Colors.white.withAlpha(10),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isActive ? Colors.white.withAlpha(200) : Colors.white.withAlpha(50),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: char.isNotEmpty
                            ? Text(char, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 22, color: Colors.white))
                            : isActive
                                ? Container(width: 1, height: 24, color: Colors.white)
                                : null,
                      ),
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 20),

            if (_error != null) Center(
              child: Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
            ),

            // hidden text field driving the display
            SizedBox(
              height: 0,
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.transparent),
                cursorColor: Colors.transparent,
                maxLength: 8,
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
              ),
            ),
            const SizedBox(height: 16),

            Center(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).requestFocus(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.keyboard_outlined, size: 18, color: Colors.white70),
                    SizedBox(width: 8),
                    Text('Tap to type code', style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500)),
                  ]),
                ),
              ),
            ),
            const Spacer(),

            // confirm button
            GestureDetector(
              onTap: _loading ? null : _submit,
              child: Container(
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.coral, AppColors.gold]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: AppColors.coral.withAlpha(80), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: Center(
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      : const Text('Confirm check-in', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 24),
          ],
        ),
      ),
    );
  }
}
