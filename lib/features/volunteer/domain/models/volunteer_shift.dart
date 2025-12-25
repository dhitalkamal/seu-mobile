/// A volunteer's assigned shift for a specific event.
class VolunteerShift {
  const VolunteerShift({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.role,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.coordinatorName,
    required this.coordinatorPhone,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  final String id;
  final String eventId;
  final String userId;
  final String role;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String coordinatorName;
  final String coordinatorPhone;
  final String status;
  final String? notes;
  final DateTime createdAt;

  bool get isConfirmed => status == 'confirmed';
  bool get isToday {
    final now = DateTime.now();
    return startTime.year == now.year &&
        startTime.month == now.month &&
        startTime.day == now.day;
  }

  factory VolunteerShift.fromJson(Map<String, dynamic> json) => VolunteerShift(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        userId: json['user_id'] as String,
        role: json['role'] as String,
        startTime: DateTime.parse(json['start_time'] as String),
        endTime: DateTime.parse(json['end_time'] as String),
        location: json['location'] as String,
        coordinatorName: json['coordinator_name'] as String,
        coordinatorPhone: json['coordinator_phone'] as String,
        status: json['status'] as String,
        notes: json['notes'] as String?,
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
