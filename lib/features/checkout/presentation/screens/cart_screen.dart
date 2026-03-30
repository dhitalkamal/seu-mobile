import "dart:async";

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/intl.dart";
import "package:mobile/features/checkout/presentation/providers/checkout_provider.dart";
import "package:mobile/features/checkout/presentation/screens/payment_screen.dart";
import "package:mobile/features/events/presentation/providers/events_provider.dart";
import "package:mobile/shared/theme/app_colors.dart";
import "package:mobile/shared/widgets/eyebrow.dart";
import "package:mobile/shared/widgets/loading_widget.dart";
import "package:mobile/shared/widgets/primary_button.dart";

/// Cart: review order, promo code, total. Step 1 of 3 checkout.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key, required this.eventTitle, required this.eventId});
  final String eventTitle;
  final String eventId;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();
  PromoState _promo = const PromoState();
  bool _validatingPromo = false;
  int _qty = 1;

  // uses real price from the event once loaded; falls back to 0 before fetch
  double _basePrice = 0.0;

  // 10-minute reservation countdown
  static const _reservationSeconds = 10 * 60;
  int _secondsLeft = _reservationSeconds;
  Timer? _countdownTimer;

  double get _subtotal => _basePrice * _qty;
  double get _discount => _promo.discountFor(_subtotal);
  bool get _promoApplied => _promo.isValid;
  double get _fee => (_subtotal - _discount) * 0.05;
  double get _total => _subtotal - _discount + _fee;

  /// formats seconds as MM:SS
  String get _timerLabel {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return "${m.toString().padLeft(2, "0")}:${s.toString().padLeft(2, "0")}";
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  /// starts a 1-second periodic tick counting down from 10:00
  void _startTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        _countdownTimer?.cancel();
        _showExpiredDialog();
      }
    });
  }

  /// show the reservation-expired dialog and pop when dismissed
  void _showExpiredDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          "Reservation expired",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        content: const Text(
          "Your spot was released. Please start again.",
          style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // pop cart screen
            },
            child: const Text(
              "OK",
              style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _promoCtrl.dispose();
    super.dispose();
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
        actions: [_StepIndicator(step: 1)],
      ),
      body: eventAsync.when(
        loading: () => const LoadingWidget(),
        error: (_, _) => _buildBody(context),
        data: (event) {
          final price = double.tryParse(event.price) ?? 0.0;
          if (_basePrice != price) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _basePrice = price);
            });
          }
          return _buildBody(
            context,
            eventLocation: event.location,
            eventDate: DateFormat('MMM d').format(event.startDate).toUpperCase(),
            eventType: event.status.toUpperCase(),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Continue to payment',
          icon: const Icon(Icons.lock_outline, size: 16, color: Colors.white),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PaymentScreen(
              total: _total,
              subtotal: _subtotal,
              eventTitle: widget.eventTitle,
              eventId: widget.eventId,
              quantity: _qty,
              promo: _promo,
            ),
          )),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {
    String? eventLocation,
    String? eventDate,
    String? eventType,
  }) {
    final dateLabel = eventDate ?? '';
    final locationLabel = eventLocation ?? 'Event venue';
    final priceLabel = 'NPR ${_basePrice.toStringAsFixed(0)}';

    return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Display('Review order', size: 28),
            const SizedBox(height: 18),

            // event card
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Container(width: 78, height: 78, color: AppColors.navy,
                            child: const Icon(Icons.event, color: Colors.white, size: 32)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Eyebrow('● $dateLabel · ${eventType ?? "EVENT"}', color: AppColors.coral, dot: false),
                              const SizedBox(height: 4),
                              Text(widget.eventTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: AppColors.textPrimary)),
                              const SizedBox(height: 3),
                              Text(locationLabel, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.low,
                      border: Border(top: BorderSide(color: AppColors.borderColor)),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(17)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('General admission', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          const SizedBox(height: 2),
                          Text(priceLabel, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                        ]),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.borderColor)),
                          child: Row(
                            children: [
                              GestureDetector(onTap: () { if (_qty > 1) setState(() => _qty--); }, child: const Icon(Icons.remove, size: 18, color: AppColors.textMuted)),
                              Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$_qty', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                              GestureDetector(onTap: () => setState(() => _qty++), child: const Icon(Icons.add, size: 18, color: AppColors.deep)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // promo code
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('● PROMO CODE', color: AppColors.textMuted, dot: false),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
                          child: TextField(
                            controller: _promoCtrl,
                            style: TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2, color: _promoApplied ? AppColors.coral : AppColors.textPrimary),
                            decoration: const InputDecoration(hintText: 'ENTER CODE', hintStyle: TextStyle(color: AppColors.textHint, letterSpacing: 1, fontSize: 12), border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          if (_promo.isValid) {
                            setState(() => _promo = const PromoState());
                            _promoCtrl.clear();
                            return;
                          }
                          final code = _promoCtrl.text.trim();
                          if (code.isEmpty) return;
                          setState(() => _validatingPromo = true);
                          final notifier = ref.read(checkoutProvider.notifier);
                          final result = await notifier.validatePromo(code);
                          if (!context.mounted) return;
                          setState(() {
                            _promo = result;
                            _validatingPromo = false;
                          });
                          if (!result.isValid) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invalid or expired promo code.')),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(10)),
                          child: _validatingPromo
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Text(_promoApplied ? 'Remove' : 'Apply', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                  if (_promoApplied) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.success.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 16, color: AppColors.success),
                          const SizedBox(width: 6),
                          Text(
                            '${_promo.code ?? "Promo"} applied · NPR ${_discount.toStringAsFixed(0)} off',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.success),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // price breakdown
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                children: [
                  _PriceRow(label: 'Subtotal · $_qty × $priceLabel', value: 'NPR ${_subtotal.toStringAsFixed(0)}', valueColor: AppColors.textSecondary),
                  if (_promoApplied) _PriceRow(label: '${_promo.code ?? "Promo"} discount', value: '−NPR ${_discount.toStringAsFixed(0)}', valueColor: AppColors.coral),
                  _PriceRow(label: 'Platform fee · 5%', value: 'NPR ${_fee.toStringAsFixed(0)}', valueColor: AppColors.textSecondary),
                  const Divider(height: 20, color: AppColors.borderColor),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      Text('NPR ${_total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.8, color: AppColors.textPrimary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // reservation timer - counts down from 10:00, pops on expiry
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.coral.withAlpha(16), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.schedule_outlined, size: 18, color: AppColors.coral),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                        children: [
                          const TextSpan(text: "Reserved for "),
                          TextSpan(text: _timerLabel, style: const TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700)),
                          const TextSpan(text: " - spots release if checkout times out."),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value, required this.valueColor});
  final String label, value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: valueColor)),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: List.generate(3, (i) => Container(
          width: i == step - 1 ? 20 : 8,
          height: 8,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            color: i < step ? AppColors.deep : AppColors.borderColor,
            borderRadius: BorderRadius.circular(4),
          ),
        )),
      ),
    );
  }
}
