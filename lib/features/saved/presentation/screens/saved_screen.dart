import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Display('Saved', size: 26),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.add, color: AppColors.navy, size: 22),
          ),
        ],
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
                decoration: BoxDecoration(color: AppColors.low, shape: BoxShape.circle),
                child: const Icon(Icons.bookmark_outline, size: 28, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              const Display('Nothing saved yet', size: 18),
              const SizedBox(height: 8),
              const SerifItalic(
                'Tap the bookmark on any event to save it here for later.',
                size: 14,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
