class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.payload,
    this.readAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final DateTime createdAt;
  final Map<String, dynamic> payload;
  final DateTime? readAt;

  bool get isRead => readAt != null;
  String? get boardingSecret => payload['code_secret'] as String?;
}
