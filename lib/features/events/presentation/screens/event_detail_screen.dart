import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: eventAsync.when(
        loading: () => const Scaffold(body: LoadingWidget()),
        error: (e, _) => Scaffold(
          appBar: AppBar(title: const Text('Event')),
          body: AppErrorWidget(message: e.toString().replaceFirst('Exception: ', '')),
        ),
        data: (event) {
          final dateStr = DateFormat('EEEE, MMMM d, y').format(event.startDate);
          final startTime = DateFormat('h:mm a').format(event.startDate);
          final endTime = DateFormat('h:mm a').format(event.endDate);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 160,
                pinned: true,
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontFamily: 'Manrope', fontWeight: FontWeight.w700),
                  ),
                  background: Container(color: AppColors.navy),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // date/time row
                      _InfoRow(icon: Icons.calendar_today_outlined, text: dateStr),
                      const SizedBox(height: 8),
                      _InfoRow(icon: Icons.access_time_outlined, text: '$startTime - $endTime'),
                      const SizedBox(height: 8),
                      _InfoRow(icon: Icons.location_on_outlined, text: event.location),
                      const SizedBox(height: 24),

                      // price + spots
                      Row(
                        children: [
                          _Chip(
                            label: event.priceDisplay,
                            color: event.isFree ? Colors.green : AppColors.gold,
                          ),
                          const SizedBox(width: 8),
                          _Chip(
                            label: event.isAtCapacity ? 'Sold out' : '${event.spotsLeft} spots left',
                            color: event.isAtCapacity ? AppColors.error : AppColors.navy,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'About',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontFamily: 'Manrope',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          height: 1.6,
                          fontFamily: 'Manrope',
                        ),
                      ),
                      const SizedBox(height: 40),
                      PrimaryButton(
                        label: event.isAtCapacity ? 'Sold out' : 'Register',
                        onPressed: event.isAtCapacity ? null : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Registration coming soon')),
                          );
                        },
                        color: event.isAtCapacity ? AppColors.textMuted : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontFamily: 'Manrope'),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
          fontFamily: 'Manrope',
        ),
      ),
    );
  }
}
