/// An in-app notification from the notification service.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.notificationType,
    required this.channel,
    required this.title,
    required this.message,
    required this.status,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    this.data = const {},
  });

  final String id;
  final String notificationType;
  final String channel;
  final String title;
  final String message;
  final String status;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final Map<String, dynamic> data;

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'] as String,
        notificationType: json['notification_type'] as String,
        channel: json['channel'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        status: json['status'] as String,
        isRead: json['is_read'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
        readAt: json['read_at'] != null ? DateTime.parse(json['read_at'] as String) : null,
        data: (json['data'] as Map<String, dynamic>?) ?? {},
      );
}
