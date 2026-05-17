/// A single event on the Sansaar platform.
class Event {
  const Event({
    required this.id,
    required this.organiserId,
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
  });

  final String id;
  final String organiserId;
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

  int get spotsLeft => capacity - registeredCount;
  bool get isAtCapacity => registeredCount >= capacity;
  bool get isPublished => status == 'published';

  String get priceDisplay => isFree ? 'Free' : 'NPR ${double.tryParse(price)?.toStringAsFixed(0) ?? price}';

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        organiserId: json['organiser_id'] as String,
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
        price: json['price'] as String,
        createdAt: json['created_at'] as String,
        deletedAt: json['deleted_at'] as String?,
      );
}
