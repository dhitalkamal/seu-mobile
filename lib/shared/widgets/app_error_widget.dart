import 'package:flutter/material.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/shared/theme/app_colors.dart';

/// Centered error message with optional retry button.
/// Accepts either a pre-formatted [message] or a raw [error] object.
class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({
    super.key,
    this.message,
    this.error,
    this.onRetry,
  });

  final String? message;
  final Object? error;
  final VoidCallback? onRetry;

  String get _displayMessage {
    if (message != null && message!.isNotEmpty) return message!;
    if (error is ApiException) return (error as ApiException).userMessage;
    if (error != null) return error.toString();
    return 'Something went wrong.';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.coral.withAlpha(18),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded, size: 28, color: AppColors.coral),
            ),
            const SizedBox(height: 20),
            Text(
              _displayMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                fontFamily: 'Manrope',
                height: 1.5,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Try again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Manrope'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
