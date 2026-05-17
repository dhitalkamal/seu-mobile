import 'package:flutter/material.dart';
import 'package:sansaar_mobile/features/checkout/presentation/screens/confirmation_screen.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

/// Payment gateway — Khalti / eSewa selection. Step 2 of 3 checkout.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.total, required this.eventTitle, required this.eventId});
  final double total;
  final String eventTitle;
  final String eventId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selected = 'khalti';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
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
            const SerifItalic('Pay with local wallets — Khalti or eSewa.', size: 15),
            const SizedBox(height: 22),

            const Eyebrow('PAYMENT METHOD', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 12),

            _PaymentOption(
              id: 'khalti',
              selected: _selected,
              onSelect: (v) => setState(() => _selected = v),
              color: const Color(0xFF5C2D91),
              letter: 'K',
              name: 'Khalti',
              subtitle: 'Wallet · Mobile banking · IPS',
              chips: const ['INSTANT', 'NO FEE'],
            ),
            const SizedBox(height: 10),
            _PaymentOption(
              id: 'esewa',
              selected: _selected,
              onSelect: (v) => setState(() => _selected = v),
              color: const Color(0xFF60BB46),
              letter: 'e',
              name: 'eSewa',
              subtitle: 'Wallet · Bank transfer',
              chips: const [],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.navy.withAlpha(10), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.shield_outlined, size: 20, color: AppColors.navy),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Secured by Khalti', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                        SizedBox(height: 3),
                        Text('SEU never sees or stores your wallet credentials.', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const MonoLabel("YOU'LL PAY", size: 10, color: AppColors.textMuted),
                    const SizedBox(height: 4),
                    Text('\$${widget.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.8, color: AppColors.textPrimary)),
                  ]),
                  const MonoLabel('NPR EQUIV', size: 9.5, color: AppColors.textMuted),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Pay \$${widget.total.toStringAsFixed(2)} with ${_selected == 'khalti' ? 'Khalti' : 'eSewa'}',
          icon: const Icon(Icons.lock_outline, size: 16, color: Colors.white),
          loading: _loading,
          onPressed: () async {
            setState(() => _loading = true);
            await Future.delayed(const Duration(seconds: 1));
            if (!mounted) return;
            setState(() => _loading = false);
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ConfirmationScreen(eventTitle: widget.eventTitle, eventId: widget.eventId),
            ));
          },
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({required this.id, required this.selected, required this.onSelect, required this.color, required this.letter, required this.name, required this.subtitle, required this.chips});
  final String id, selected, name, subtitle, letter;
  final Color color;
  final List<String> chips;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    final on = id == selected;
    return GestureDetector(
      onTap: () => onSelect(id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: on ? AppColors.low : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: on ? AppColors.deep : AppColors.borderColor, width: on ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: color.withAlpha(76), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Center(child: Text(letter, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  if (chips.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(children: chips.map((c) => Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(4)),
                      child: Text(c, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: AppColors.textSecondary)),
                    )).toList()),
                  ],
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? AppColors.deep : Colors.transparent,
                border: Border.all(color: on ? AppColors.deep : AppColors.borderColor, width: 2),
              ),
              child: on ? const Icon(Icons.check, size: 13, color: Colors.white) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});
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
