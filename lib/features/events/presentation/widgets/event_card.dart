import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

const _fallbackImages = [
  'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600&q=75',
  'https://images.unsplash.com/photo-1519671482749-fd09be7ccebf?w=600&q=75',
  'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?w=600&q=75',
  'https://images.unsplash.com/photo-1505373877841-8d25f7d46678?w=600&q=75',
  'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=600&q=75',
];

/// Horizontal event card used in search results and list views.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, this.index = 0});

  final Event event;
  final int index;

  String get _imageUrl => _fallbackImages[index % _fallbackImages.length];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail(event.id)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Row(
          children: [
            // photo
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: _imageUrl,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(width: 72, height: 72, color: AppColors.low),
                errorWidget: (_, __, ___) => Container(width: 72, height: 72, color: AppColors.low),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    '${DateFormat('MMM d').format(event.startDate).toUpperCase()} · ${event.status.toUpperCase()}',
                    color: AppColors.coral,
                    dot: false,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 11, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          event.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _PriceBadge(event: event),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    final free = event.isFree;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: free ? AppColors.mint : AppColors.peach,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        event.priceDisplay,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: free ? const Color(0xFF166534) : const Color(0xFF92400E),
        ),
      ),
    );
  }
}
