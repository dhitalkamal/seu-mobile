import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:sansaar_mobile/features/checkout/presentation/screens/confirmation_screen.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

/// Payment gateway - Khalti, eSewa, PayPal, Stripe. Step 2 of 3 checkout.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({
    super.key,
    required this.total,
    required this.subtotal,
    required this.eventTitle,
    required this.eventId,
    required this.quantity,
    required this.promo,
  });

  final double total;
  final double subtotal;
  final String eventTitle;
  final String eventId;
  final int quantity;
  final PromoState promo;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _selected = 'khalti';
  bool _loading = false;

  // Payment method definitions
  static const _methods = [
    _PaymentMethod(
      id: 'khalti',
      name: 'Khalti',
      subtitle: 'Wallet - Mobile banking - IPS',
      letter: 'K',
      color: Color(0xFF5C2D91),
      shadowColor: Color(0x4D5C2D91),
      chips: ['INSTANT', 'NO FEE'],
      region: 'Nepal',
      regionFlag: 'NP',
    ),
    _PaymentMethod(
      id: 'esewa',
      name: 'eSewa',
      subtitle: 'Wallet - Bank transfer - QR pay',
      letter: 'e',
      color: Color(0xFF60BB46),
      shadowColor: Color(0x4D60BB46),
      chips: ['POPULAR', 'FAST'],
      region: 'Nepal',
      regionFlag: 'NP',
    ),
    _PaymentMethod(
      id: 'paypal',
      name: 'PayPal',
      subtitle: 'Card - Balance - Buy now pay later',
      letter: 'P',
      color: Color(0xFF003087),
      shadowColor: Color(0x4D003087),
      chips: ['GLOBAL', 'BUYER PROTECTION'],
      region: 'International',
      regionFlag: 'INT',
    ),
    _PaymentMethod(
      id: 'stripe',
      name: 'Stripe',
      subtitle: 'Visa - Mastercard - Apple Pay',
      letter: 'S',
      color: Color(0xFF635BFF),
      shadowColor: Color(0x4D635BFF),
      chips: ['3D SECURE', 'AUTO RETRY'],
      region: 'International',
      regionFlag: 'INT',
    ),
  ];

  String get _selectedName =>
      _methods.firstWhere((m) => m.id == _selected).name;

  @override
  Widget build(BuildContext context) {
    // Group methods by region
    final nepal = _methods.where((m) => m.region == 'Nepal').toList();
    final intl = _methods.where((m) => m.region == 'International').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        actions: [_StepDots(step: 2)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Display('Payment', size: 28),
            const SerifItalic(
              'Choose your preferred payment method.',
              size: 15,
            ),
            const SizedBox(height: 24),

            // Nepal wallets
            const Eyebrow('NP  NEPAL WALLETS', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 10),
            ...nepal.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PaymentOption(
                  method: m,
                  selected: _selected,
                  onSelect: (v) => setState(() => _selected = v),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // International
            const Eyebrow('INT  INTERNATIONAL', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 10),
            ...intl.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PaymentOption(
                  method: m,
                  selected: _selected,
                  onSelect: (v) => setState(() => _selected = v),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Security note
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navy.withAlpha(10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_outlined, size: 20, color: AppColors.navy),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PCI-DSS secured',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12.5)),
                        SizedBox(height: 3),
                        Text(
                            'SEU never stores your card or wallet credentials. All transactions are encrypted end-to-end.',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                                height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Summary card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const MonoLabel("YOU'LL PAY",
                          size: 10, color: AppColors.textMuted),
                      Text(
                        '\$${widget.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(color: AppColors.borderColor),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _MethodBadge(method: _methods.firstWhere((m) => m.id == _selected)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_selectedName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary)),
                            const Text('Selected payment method',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: const Text('Change',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
            22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Pay \$${widget.total.toStringAsFixed(2)} via $_selectedName',
          icon: const Icon(Icons.lock_outline, size: 16, color: Colors.white),
          loading: _loading,
          onPressed: () async {
            setState(() => _loading = true);
            try {
              final order = await ref.read(checkoutProvider.notifier).checkout(
                    eventId: widget.eventId,
                    subtotal: widget.subtotal,
                    gateway: _selected,
                    quantity: widget.quantity,
                    promo: widget.promo,
                  );
              if (!mounted) return;
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ConfirmationScreen(
                  eventTitle: widget.eventTitle,
                  registrationCode: order.registrationCode,
                  orderId: order.orderId,
                ),
              ));
            } on Exception catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
              );
            } finally {
              if (mounted) setState(() => _loading = false);
            }
          },
        ),
      ),
    );
  }
}

// * Payment option card

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onSelect,
  });

  final _PaymentMethod method;
  final String selected;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    final on = method.id == selected;
    return GestureDetector(
      onTap: () => onSelect(method.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: on ? AppColors.low : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: on ? AppColors.deep : AppColors.borderColor,
              width: on ? 2 : 1),
        ),
        child: Row(
          children: [
            _MethodBadge(method: method),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(method.subtitle,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textMuted)),
                  if (method.chips.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: method.chips
                          .map((c) => Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                    color: on
                                        ? AppColors.deep.withAlpha(16)
                                        : AppColors.low,
                                    borderRadius: BorderRadius.circular(4)),
                                child: Text(c,
                                    style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                        color: on
                                            ? AppColors.deep
                                            : AppColors.textSecondary)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? AppColors.deep : Colors.transparent,
                border: Border.all(
                    color: on ? AppColors.deep : AppColors.borderColor,
                    width: 2),
              ),
              child: on
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// * Coloured method badge

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.method});
  final _PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: method.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: method.shadowColor, blurRadius: 14, offset: const Offset(0, 5))
        ],
      ),
      child: Center(
        child: Text(method.letter,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5)),
      ),
    );
  }
}

// * Step dots

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: List.generate(
          3,
          (i) => Container(
            width: i == step - 1 ? 20 : 8,
            height: 8,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: i < step ? AppColors.deep : AppColors.borderColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

// * Data class

class _PaymentMethod {
  const _PaymentMethod({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.letter,
    required this.color,
    required this.shadowColor,
    required this.chips,
    required this.region,
    required this.regionFlag,
  });

  final String id, name, subtitle, letter, region, regionFlag;
  final Color color, shadowColor;
  final List<String> chips;
}
