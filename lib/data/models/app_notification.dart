import 'json_helpers.dart';

/// One message waiting for the reader.
///
/// Named AppNotification because Flutter already has a Notification class and
/// a screen importing both would have to alias one of them.
class AppNotification {
  final String notificationId;
  final String kind;
  final String title;
  final String body;

  /// What the message is about, when it is about something the app can open.
  final String resourceType;
  final String resourceId;

  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.notificationId,
    this.kind = '',
    this.title = '',
    this.body = '',
    this.resourceType = '',
    this.resourceId = '',
    this.read = false,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, Object?> json) =>
      AppNotification(
        notificationId: json['notificationId'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        resourceType: json['resourceType'] as String? ?? '',
        resourceId: json['resourceId'] as String? ?? '',
        read: json['read'] as bool? ?? false,
        createdAt: optionalDateTime(json['createdAt']),
      );

  AppNotification copyWith({bool? read}) => AppNotification(
    notificationId: notificationId,
    kind: kind,
    title: title,
    body: body,
    resourceType: resourceType,
    resourceId: resourceId,
    read: read ?? this.read,
    createdAt: createdAt,
  );
}
