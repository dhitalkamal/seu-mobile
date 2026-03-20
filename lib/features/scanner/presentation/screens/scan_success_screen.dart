import 'package:flutter/material.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';

/// Full-screen check-in success: shown after a volunteer scans a valid QR.
class ScanSuccessScreen extends StatelessWidget {
  const ScanSuccessScreen({
    super.key,
    required this.attendeeName,
    required this.ticketCode,
    required this.tier,
    required this.addOns,
    this.checkedInCount,
    required this.onScanNext,
  });

  final String attendeeName;
  final String ticketCode;
  final String tier;
  final String addOns;
  final int? checkedInCount;
  final VoidCallback onScanNext;

  /// Show a toast-style snack bar message.
  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  /// Show a confirmation dialog before flagging; show a toast on confirmation.
  Future<void> _flagCheckin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Flag check-in',
          style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Flag this check-in for review?',
          style: TextStyle(fontFamily: 'Manrope', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, flag', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      _showToast(context, 'Flagged for review');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
          child: Column(
            children: [
              // top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(20),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.close, size: 20, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 7, color: Colors.white),
                        const SizedBox(width: 5),
                        Text(
                          checkedInCount != null ? 'CHECKED IN - #$checkedInCount' : 'CHECKED IN',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
              const SizedBox(height: 28),

              // success animation
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withAlpha(38),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF16A34A).withAlpha(76), width: 1.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Icon(Icons.check_circle_rounded, size: 72, color: Color(0xFF22C55E)),
                ],
              ),
              const SizedBox(height: 24),

              // attendee name
              Text(
                'Welcome, $attendeeName.',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '$attendeeName - $tier',
                style: const TextStyle(fontSize: 14, color: Colors.white54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // ticket details card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withAlpha(20)),
                ),
                child: Column(
                  children: [
                    _DetailRow(icon: Icons.confirmation_number_outlined, label: 'TICKET', value: ticketCode),
                    _DetailRow(icon: Icons.workspace_premium_outlined, label: 'TIER', value: tier),
                    _DetailRow(icon: Icons.restaurant_outlined, label: 'ADD-ONS', value: addOns),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // action row
              Row(
                children: [
                  Expanded(
                    child: _ActionBtn(
                      icon: Icons.badge_outlined,
                      label: 'Print badge',
                      // badge printing requires hardware integration; show informational toast
                      onTap: () => _showToast(context, 'Badge printing coming soon'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionBtn(
                      icon: Icons.flag_outlined,
                      label: 'Flag',
                      onTap: () => _flagCheckin(context),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // scan next CTA
              GestureDetector(
                onTap: onScanNext,
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.coral, AppColors.gold],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: AppColors.coral.withAlpha(90), blurRadius: 30, offset: const Offset(0, 12)),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_scanner, size: 20, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'Scan next',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const MonoLabel('AVG 4.2s PER GUEST - KEEP IT MOVING', size: 10, color: Colors.white38, tracking: 0.8),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.gold),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MonoLabel(label, size: 9.5, color: Colors.white38, tracking: 0.8),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
