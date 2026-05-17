/// A user's registration for an event.
class Registration {
  const Registration({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.status,
    required this.registrationCode,
    required this.quantity,
    required this.createdAt,
    this.notes,
    this.checkedInAt,
    this.cancelledAt,
  });

  final String id;
  final String eventId;
  final String userId;
  final String status;
  final String registrationCode;
  final int quantity;
  final String createdAt;
  final String? notes;
  final String? checkedInAt;
  final String? cancelledAt;

  bool get isCancellable =>
      status == 'confirmed' || status == 'pending' || status == 'waitlisted';

  factory Registration.fromJson(Map<String, dynamic> json) => Registration(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        userId: json['user_id'] as String,
        status: json['status'] as String,
        registrationCode: json['registration_code'] as String,
        quantity: json['quantity'] as int,
        createdAt: json['created_at'] as String,
        notes: json['notes'] as String?,
        checkedInAt: json['checked_in_at'] as String?,
        cancelledAt: json['cancelled_at'] as String?,
      );
}

/// A waitlist entry returned when an event is at capacity.
class WaitlistEntry {
  const WaitlistEntry({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.position,
    required this.createdAt,
    this.expiresAt,
  });

  final String id;
  final String eventId;
  final String userId;
  final int position;
  final String createdAt;
  final String? expiresAt;

  factory WaitlistEntry.fromJson(Map<String, dynamic> json) => WaitlistEntry(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        userId: json['user_id'] as String,
        position: json['position'] as int,
        createdAt: json['created_at'] as String,
        expiresAt: json['expires_at'] as String?,
      );
}
