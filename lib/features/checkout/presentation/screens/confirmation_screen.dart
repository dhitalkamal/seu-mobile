import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:url_launcher/url_launcher.dart';

/// Confirmation: success state with real QR ticket. Step 3 of 3.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({
    super.key,
    required this.eventTitle,
    required this.registrationCode,
    required this.orderId,
    this.startDate,
    this.endDate,
  });

  final String eventTitle;
  final String registrationCode;
  final String orderId;

  /// Optional event start/end for calendar integration.
  final DateTime? startDate;
  final DateTime? endDate;

  /// Open Google Calendar with the event pre-filled.
  /// Falls back to a toast if dates are not available.
  Future<void> _addToCalendar(BuildContext context) async {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Open your tickets to add to calendar')),
      );
      return;
    }

    final calUrl = Uri.parse(
      'https://calendar.google.com/calendar/render?action=TEMPLATE'
      '&text=${Uri.encodeComponent(eventTitle)}'
      '&dates=${_fmtGcal(startDate!)}/${_fmtGcal(endDate!)}',
    );

    await launchUrl(calUrl, mode: LaunchMode.externalApplication);
  }

  /// Format a DateTime as YYYYMMDDTHHmmssZ for Google Calendar query params.
  static String _fmtGcal(DateTime dt) {
    final u = dt.toUtc();
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${u.year}${pad(u.month)}${pad(u.day)}T${pad(u.hour)}${pad(u.minute)}${pad(u.second)}Z';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textMuted),
            onPressed: () => context.go(Routes.home),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
        child: Column(
          children: [
            // step dots - all filled on the final step
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Container(
                width: i == 2 ? 20 : 8,
                height: 8,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: AppColors.deep,
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
            const SizedBox(height: 24),

            // success circle
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF16A34A).withAlpha(60), width: 2),
                    shape: BoxShape.circle,
                  ),
                ),
                const Icon(Icons.check, size: 52, color: Color(0xFF166634)),
              ],
            ),
            const SizedBox(height: 22),

            RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
                children: [
                  TextSpan(text: "You're "),
                  TextSpan(
                    text: 'confirmed.',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.success,
                      fontFamily: 'serif',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'QR ticket lives in My Tickets.\nConfirmation email is on its way.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.5),
            ),
            const SizedBox(height: 24),

            // ticket card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderColor),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 30, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  // gradient notch
                  Container(
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.coral, AppColors.gold]),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  MonoLabel('ORDER $orderId', size: 9.5, color: AppColors.textMuted),
                  const SizedBox(height: 8),
                  Text(
                    eventTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // QR code
                  Container(
                    width: 170,
                    height: 170,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.deep, width: 2.5),
                    ),
                    child: QrImageView(
                      data: registrationCode,
                      version: QrVersions.auto,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.deep),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.deep,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    registrationCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Show at the door - works offline',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // action buttons
            Row(
              children: [
                Expanded(
                  child: _ActionBtn(
                    icon: Icons.calendar_month_outlined,
                    label: 'Add to calendar',
                    onTap: () => _addToCalendar(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionBtn(
                    icon: Icons.confirmation_number_outlined,
                    label: 'My tickets',
                    onTap: () => context.go(Routes.tickets),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // share nudge
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.lavender, Color(0xFFEEF0FF)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.celebration_outlined, size: 20, color: AppColors.navy),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bring a friend!',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navy),
                        ),
                        Text(
                          'Share the event with your network',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: AppColors.navy),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => context.go(Routes.home),
                child: const Text('Done', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.navy),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
