import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

class VolunteerTrainingScreen extends StatelessWidget {
  const VolunteerTrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('GROW', color: AppColors.coral),
              const SizedBox(height: 6),
              const Display('Training & Certs', size: 26),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.lavender,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.school_outlined, size: 32, color: AppColors.navy),
                      ),
                      const SizedBox(height: 18),
                      const Display('Coming soon', size: 20),
                      const SizedBox(height: 8),
                      const SerifItalic(
                        'Training modules and certification tracking will appear here.',
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
