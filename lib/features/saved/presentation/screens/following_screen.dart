import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:mobile/shared/theme/app_colors.dart";
import "package:mobile/shared/widgets/eyebrow.dart";

/// Followed institutions list - shows empty state until backend supports following.
class FollowingScreen extends StatelessWidget {
  const FollowingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Following', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            MonoLabel('INSTITUTIONS', size: 9, color: AppColors.textMuted, tracking: 0.8),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.favorite_border, size: 36, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              const Display('No institutions followed', size: 20),
              const SizedBox(height: 10),
              const SerifItalic(
                'When you follow event organisers, they will appear here so you can easily find their upcoming events.',
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => context.go("/search"),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderColor),
                    color: AppColors.surface,
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, size: 22, color: AppColors.navy),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Discover events", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
                          Text("Browse events and follow their organisers", style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ]),
                      ),
                      Icon(Icons.arrow_forward, size: 18, color: AppColors.navy),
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
