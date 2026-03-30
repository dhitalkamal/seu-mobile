import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/shared/theme/app_colors.dart';

/// Deterministic placeholder colors based on event ID hash.
const _placeholderColors = [
  AppColors.deep,
  AppColors.navy,
  AppColors.coral,
  AppColors.gold,
  Color(0xFF5C6BC0),
  Color(0xFF26A69A),
  Color(0xFFAB47BC),
  Color(0xFF8D6E63),
];

Color _colorForId(String id) {
  final hash = id.hashCode.abs();
  return _placeholderColors[hash % _placeholderColors.length];
}

/// Displays an event cover image with a deterministic color placeholder fallback.
/// Use this everywhere an event image is shown to avoid hardcoded Unsplash URLs.
class EventImage extends StatelessWidget {
  const EventImage({
    super.key,
    required this.eventId,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.eventTitle,
  });

  final String eventId;
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? eventTitle;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _colorForId(eventId),
        borderRadius: borderRadius,
      ),
      child: Center(
        child: eventTitle != null
            ? Text(
                eventTitle!.isNotEmpty ? eventTitle![0].toUpperCase() : 'E',
                style: TextStyle(
                  fontSize: (height ?? 64) * 0.35,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withAlpha(180),
                  letterSpacing: -1,
                ),
              )
            : Icon(
                Icons.event_outlined,
                size: (height ?? 64) * 0.35,
                color: Colors.white.withAlpha(180),
              ),
      ),
    );

    if (imageUrl == null || imageUrl!.isEmpty) return placeholder;

    final image = CachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
