import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/checkout/presentation/screens/confirmation_screen.dart';
import 'package:mobile/features/events/domain/models/event.dart';
import 'package:mobile/features/events/presentation/providers/events_provider.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/app_error_widget.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

/// Attendee registration flow: review event, pick quantity, add notes, confirm.
/// Paid events hand off to cart; free events call the API directly.
class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  final String eventId;
  final String eventTitle;

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _notesCtrl = TextEditingController();
  int _quantity = 1;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool isFree}) async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    if (!isFree) {
      // paid event: delegate to cart for payment
      if (mounted) context.push(Routes.cart(widget.eventId, widget.eventTitle));
      setState(() => _submitting = false);
      return;
    }

    try {
      final repo = ref.read(registrationRepositoryProvider);
      final result = await repo.register(
        eventId: widget.eventId,
        quantity: _quantity,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (!mounted) return;

      // server returns { "type": "waitlist", "position": N } when at capacity
      final isWaitlisted = result['type'] == 'waitlist';
      if (isWaitlisted) {
        _showWaitlistDialog(result['position'] as int? ?? 0);
        return;
      }

      final code = result['registration_code'] as String? ?? '';
      final id = result['id'] as String? ?? '';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(
            eventTitle: widget.eventTitle,
            registrationCode: code,
            orderId: id,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showWaitlistDialog(int position) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Added to waitlist',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'The event is at capacity. You are number $position on the waitlist. '
          'We will notify you if a spot opens up.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go(Routes.tickets);
            },
            child: const Text('View my tickets'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        title: const Text(
          'Register',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: eventAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(error: e),
        data: (event) => _buildBody(context, event),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Event event) {
    final dateStr = DateFormat('MMM d, y').format(event.startDate);
    final timeStr = DateFormat('h:mm a').format(event.startDate);
    final priceLabel = event.isFree
        ? 'Free entry'
        : 'NPR ${(double.tryParse(event.price) ?? 0.0).toStringAsFixed(0)} per ticket';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Display('Confirm registration', size: 26),
                const SizedBox(height: 18),

                // event summary card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        '- $dateStr - ${timeStr.toUpperCase()}',
                        color: AppColors.coral,
                        dot: false,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.location,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: AppColors.borderColor),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 15,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            priceLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          if (event.spotsLeft > 0 && event.spotsLeft <= 10)
                            Text(
                              '${event.spotsLeft} spots left',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.coral,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else if (event.isAtCapacity)
                            const Text(
                              'Full - waitlist only',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.coral,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // quantity selector
                const Text(
                  'Tickets',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Quantity',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_quantity > 1) setState(() => _quantity--);
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.low,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.borderColor,
                                ),
                              ),
                              child: const Icon(
                                Icons.remove,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Text(
                              '$_quantity',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (_quantity < 10) setState(() => _quantity++);
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.deep,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // notes field
                const Text(
                  'Notes (optional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Dietary requirements, accessibility needs...',
                      hintStyle: TextStyle(
                        color: AppColors.textHint,
                        fontSize: 13,
                      ),
                      contentPadding: EdgeInsets.all(14),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.coral.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 16,
                          color: AppColors.coral,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // sticky bottom submit
        Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            12,
            22,
            MediaQuery.of(context).padding.bottom + 16,
          ),
          child: PrimaryButton(
            label: event.isFree
                ? 'Confirm registration'
                : 'Continue to payment',
            loading: _submitting,
            icon: event.isFree
                ? const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: Colors.white,
                  )
                : const Icon(Icons.lock_outline, size: 16, color: Colors.white),
            onPressed: _submitting ? null : () => _submit(isFree: event.isFree),
          ),
        ),
      ],
    );
  }
}
