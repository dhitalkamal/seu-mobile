import 'package:intl/intl.dart';

/// A single event on the Sansaar platform.
class Event {
  const Event({
    required this.id,
    required this.organizerId,
    required this.title,
    required this.description,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.capacity,
    required this.registeredCount,
    required this.status,
    required this.visibility,
    required this.isFree,
    required this.price,
    required this.createdAt,
    this.deletedAt,
    this.coverImage,
    this.isOnline = false,
    this.onlineUrl,
    this.categoryId,
    this.tagIds = const [],
    this.latitude,
    this.longitude,
  });

  final String id;
  final String organizerId;
  final String title;
  final String description;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final int capacity;
  final int registeredCount;
  final String status;
  final String visibility;
  final bool isFree;
  final String price;
  final String createdAt;
  final String? deletedAt;
  final String? coverImage;
  final bool isOnline;
  final String? onlineUrl;
  final String? categoryId;
  final List<String> tagIds;
  // geographic coordinates - null when the event has no pinned location
  final double? latitude;
  final double? longitude;

  int get spotsLeft => capacity - registeredCount;
  bool get isAtCapacity => registeredCount >= capacity;
  bool get isPublished => status == 'published';

  String get priceDisplay => isFree ? 'Free' : 'NPR ${double.tryParse(price)?.toStringAsFixed(0) ?? price}';

  /// Human-readable date like "Oct 12" or "Oct 12 · 9:00 AM"
  String get dateDisplay {
    final fmt = DateFormat('MMM d');
    return fmt.format(startDate).toUpperCase();
  }

  String get dateTimeDisplay {
    final fmt = DateFormat('MMM d · h:mm a');
    return fmt.format(startDate);
  }

  /// "IN 3 DAYS", "TODAY", "YESTERDAY", "2 DAYS AGO", etc.
  String get countdownDisplay {
    final now = DateTime.now();
    final diff = startDate.difference(now).inDays;
    if (diff > 1) return 'IN $diff DAYS';
    if (diff == 1) return 'TOMORROW';
    if (diff == 0) return 'TODAY';
    if (diff == -1) return 'YESTERDAY';
    return '${diff.abs()} DAYS AGO';
  }

  /// Derive a short type label from the title (e.g. "SUMMIT", "GALA", "EVENT")
  String get typeLabel {
    final lower = title.toLowerCase();
    if (lower.contains('summit')) return 'SUMMIT';
    if (lower.contains('gala')) return 'GALA';
    if (lower.contains('workshop')) return 'WORKSHOP';
    if (lower.contains('lecture')) return 'LECTURE';
    if (lower.contains('symposium')) return 'SYMPOSIUM';
    if (lower.contains('conference')) return 'CONFERENCE';
    if (lower.contains('seminar')) return 'SEMINAR';
    if (lower.contains('meetup')) return 'MEETUP';
    return 'EVENT';
  }

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        organizerId: json['organizer_id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        location: json['location'] as String,
        startDate: DateTime.parse(json['start_date'] as String),
        endDate: DateTime.parse(json['end_date'] as String),
        capacity: json['capacity'] as int,
        registeredCount: json['registered_count'] as int,
        status: json['status'] as String,
        visibility: json['visibility'] as String,
        isFree: json['is_free'] as bool,
        price: json['price']?.toString() ?? '0',
        createdAt: json['created_at'] as String,
        deletedAt: json['deleted_at'] as String?,
        coverImage: json['cover_image'] as String?,
        isOnline: json['is_online'] as bool? ?? false,
        onlineUrl: json['online_url'] as String?,
        categoryId: json['category_id'] as String?,
        tagIds: (json['tag_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        latitude: _parseDouble(json['latitude']),
        longitude: _parseDouble(json['longitude']),
      );

  // backend returns decimals as strings ("27.700000"), nums, or null
  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
