import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mobile/features/payment/data/payment_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

/// preferred gateway stored locally
final preferredGatewayProvider = StateProvider<String>((ref) => 'khalti');

/// fetch payment history
final paymentHistoryProvider = FutureProvider<List<PaymentOrder>>((ref) {
  return ref.read(paymentRepositoryProvider).listMyOrders();
});

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gateway = ref.watch(preferredGatewayProvider);
    final historyAsync = ref.watch(paymentHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Payment methods', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // preferred gateway
            _SectionHeader(title: 'Preferred gateway'),
            const SizedBox(height: 10),
            _GatewayCard(
              icon: Icons.account_balance_wallet,
              name: 'Khalti',
              subtitle: 'Digital wallet',
              selected: gateway == 'khalti',
              onTap: () => ref.read(preferredGatewayProvider.notifier).state = 'khalti',
              color: const Color(0xFF5C2D91),
            ),
            const SizedBox(height: 8),
            _GatewayCard(
              icon: Icons.account_balance,
              name: 'eSewa',
              subtitle: 'Digital wallet',
              selected: gateway == 'esewa',
              onTap: () => ref.read(preferredGatewayProvider.notifier).state = 'esewa',
              color: const Color(0xFF60BB46),
            ),
            const SizedBox(height: 8),
            _GatewayCard(
              icon: Icons.credit_card,
              name: 'Stripe',
              subtitle: 'Credit / Debit card',
              selected: gateway == 'stripe',
              onTap: () => ref.read(preferredGatewayProvider.notifier).state = 'stripe',
              color: const Color(0xFF635BFF),
            ),
            const SizedBox(height: 8),
            _GatewayCard(
              icon: Icons.paypal_outlined,
              name: 'PayPal',
              subtitle: 'International payments',
              selected: gateway == 'paypal',
              onTap: () => ref.read(preferredGatewayProvider.notifier).state = 'paypal',
              color: const Color(0xFF003087),
            ),

            const SizedBox(height: 28),

            // payment history
            _SectionHeader(title: 'Payment history'),
            const SizedBox(height: 10),

            historyAsync.when(
              loading: () => const Center(child: LoadingWidget()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Failed to load payment history', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                ),
              ),
              data: (orders) {
                if (orders.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 36, color: AppColors.textMuted.withValues(alpha: 0.3)),
                        const SizedBox(height: 12),
                        Text('No payments yet', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text('Your payment history will appear here.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  );
                }

                return Column(
                  children: orders.map((order) => _OrderCard(order: order)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _GatewayCard extends StatelessWidget {
  const _GatewayCard({
    required this.icon,
    required this.name,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String name;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: color, size: 22)
            else
              Icon(Icons.radio_button_unchecked, color: AppColors.border, size: 22),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final PaymentOrder order;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(order.createdAt);
    final dateStr = date != null ? DateFormat('MMM d, yyyy').format(date) : order.createdAt;
    final statusColor = switch (order.status) {
      'completed' => const Color(0xFF16a34a),
      'failed' => const Color(0xFFe83151),
      'pending' || 'created' => const Color(0xFFdba13d),
      'refunded' => const Color(0xFF6b7280),
      _ => AppColors.textMuted,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              order.status == 'completed' ? Icons.check_circle_outline : Icons.receipt_outlined,
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.currency} ${order.totalAmount}',
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.gateway.toUpperCase()} - $dateStr',
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              order.status,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
            ),
          ),
        ],
      ),
    );
  }
}
