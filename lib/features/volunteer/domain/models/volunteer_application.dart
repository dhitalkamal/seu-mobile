/// A volunteer application (from management-service).
class VolunteerApplication {
  const VolunteerApplication({
    required this.id,
    required this.volunteerRoleId,
    required this.userId,
    required this.eventId,
    required this.status,
    this.checkInAt,
    this.checkOutAt,
    this.rating,
    this.certificateIssued = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String volunteerRoleId;
  final String userId;
  final String eventId;
  final String status; // pending | approved | rejected | cancelled
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final int? rating;
  final bool certificateIssued;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  factory VolunteerApplication.fromJson(Map<String, dynamic> json) =>
      VolunteerApplication(
        id: json['id'] as String,
        volunteerRoleId: json['volunteer_role_id'] as String,
        userId: json['user_id'] as String,
        eventId: json['event_id'] as String,
        status: json['status'] as String,
        checkInAt: json['check_in_at'] != null
            ? DateTime.parse(json['check_in_at'] as String)
            : null,
        checkOutAt: json['check_out_at'] != null
            ? DateTime.parse(json['check_out_at'] as String)
            : null,
        rating: json['rating'] as int?,
        certificateIssued: (json['certificate_issued'] as bool?) ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}
