/// A volunteer role attached to an event (from management-service).
class VolunteerRole {
  const VolunteerRole({
    required this.id,
    required this.eventId,
    required this.name,
    this.organizationId,
    this.description = '',
    this.capacity = 1,
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String eventId;
  final String? organizationId;
  final String name;
  final String description;
  final int capacity;
  final bool isActive;
  final DateTime createdAt;

  factory VolunteerRole.fromJson(Map<String, dynamic> json) => VolunteerRole(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        organizationId: json['organization_id'] as String?,
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        capacity: (json['capacity'] as int?) ?? 1,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
