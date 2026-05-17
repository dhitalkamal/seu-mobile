import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

/// Full-area centered loading indicator.
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.navy),
        strokeWidth: 2.5,
      ),
    );
  }
}

/// Inline shimmer-style placeholder for card lists.
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key, this.height = 120});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F2EF),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
