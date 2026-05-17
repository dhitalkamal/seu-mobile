import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontFamily: 'Manrope',
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_outlined, size: 30, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              const Text(
                'In-app notifications coming soon',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFamily: 'Manrope',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Security alerts and account updates are already sent to your email. In-app push notifications will appear here in a future release.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.6, fontFamily: 'Manrope'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
