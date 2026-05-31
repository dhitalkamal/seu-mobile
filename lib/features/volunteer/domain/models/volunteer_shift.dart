/// A volunteer shift for a specific role.
class VolunteerShift {
  const VolunteerShift({
    required this.id,
    required this.eventId,
    required this.startsAt,
    required this.endsAt,
    required this.capacity,
    required this.createdAt,
    this.location,
    this.description,
    this.roleId,
  });

  final String id;
  final String eventId;
  final DateTime startsAt;
  final DateTime endsAt;
  final int capacity;
  final String? location;
  final String? description;
  final String? roleId;
  final DateTime createdAt;

  bool get isToday {
    final now = DateTime.now();
    return startsAt.year == now.year &&
        startsAt.month == now.month &&
        startsAt.day == now.day;
  }

  bool get isPast => endsAt.isBefore(DateTime.now());

  factory VolunteerShift.fromJson(Map<String, dynamic> json) => VolunteerShift(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        capacity: (json['capacity'] as int?) ?? 1,
        location: json['location'] as String?,
        description: json['description'] as String?,
        roleId: json['role_id'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

/// Live check-in stats for the volunteer event dashboard.
class CheckInStats {
  const CheckInStats({
    required this.eventId,
    required this.total,
    required this.checkedIn,
    required this.remaining,
  });

  final String eventId;
  final int total;
  final int checkedIn;
  final int remaining;

  double get progress => total == 0 ? 0 : checkedIn / total;

  factory CheckInStats.fromJson(Map<String, dynamic> json) => CheckInStats(
        eventId: json['event_id'] as String,
        total: json['total'] as int,
        checkedIn: json['checked_in'] as int,
        remaining: json['remaining'] as int,
      );
}
